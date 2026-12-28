import 'dart:collection';
import 'dart:math';

import '../entities/cell.dart';
import '../entities/chunk.dart';
import '../entities/board.dart';
import '../entities/player_state.dart';
import '../entities/power_up.dart';
import '../entities/biome_config.dart';

class GameEngine {
  static const int chunkSize = 8;

  /// Current generator version. Increment when generation algorithm changes
  /// would produce different chunk output for the same seed.
  /// Version 1 = pre-smoothing (legacy saves without this field default to 1).
  /// Version 2 = with CA smoothing.
  static const int generatorVersion = 2;

  /// Tracks mine positions removed by first-click safety.
  /// Persisted across chunk pruning/regeneration and save/load.
  static final Set<String> _removedMines = {};

  static List<String> get removedMinePositions => _removedMines.toList();

  /// Optional biome resolver override (e.g. HardcoreBiome.forZone).
  /// When set, replaces BiomeConfig.forZone(zone) in chunk generation.
  static BiomeConfig Function(int zone)? _biomeResolver;

  static void setRemovedMinePositions(List<String> positions) {
    _removedMines
      ..clear()
      ..addAll(positions);
  }

  // === CHUNK GENERATION ===

  /// Generate a chunk at (chunkX, chunkY) using a deterministic seed.
  /// Uses seed + chunkX*large_prime + chunkY*another_prime for deterministic per-chunk RNG.
  /// Steps:
  /// 1. Create 8x8 grid of cells
  /// 2. Determine biome zone for each cell based on distance from spawn
  /// 3. Place mines based on biome mine density
  /// 4. Handle mine clusters for Zone 3+ (2-3 adjacent mines)
  /// 5. Handle shadow mines for Zone 5+ (hasMine=true, isShadowMine=true)
  /// 6. Handle hot cells for Zone 4+ (isHot=true on non-mine cells near mines)
  /// 7. Place loot on safe cells based on biome loot spawn rates
  /// 8. Calculate adjacentMines for each cell (shadow mines DON'T count)
  /// 9. Never place mine on spawn cell (row=0,col=0) or its 8 neighbors
  static Chunk generateChunk(
    int chunkX,
    int chunkY,
    int seed,
    int spawnRow,
    int spawnCol,
  ) {
    final (mines, shadowMines, biome, zone) = _generateMineMap(
      chunkX,
      chunkY,
      seed,
      spawnRow,
      spawnCol,
    );

    // Apply first-click mine removals so regenerated chunks stay consistent
    if (_removedMines.isNotEmpty) {
      for (int r = 0; r < chunkSize; r++) {
        for (int c = 0; c < chunkSize; c++) {
          final globalRow = chunkX * chunkSize + r;
          final globalCol = chunkY * chunkSize + c;
          if (_removedMines.contains('$globalRow,$globalCol')) {
            mines[r][c] = false;
            shadowMines[r][c] = false;
          }
        }
      }
    }

    // Calculate adjacent mines using global neighbor lookup
    // This correctly handles cells at chunk edges by checking neighboring chunks
    List<List<int>> adjacent = List.generate(
      chunkSize,
      (_) => List.filled(chunkSize, 0),
    );
    for (int r = 0; r < chunkSize; r++) {
      for (int c = 0; c < chunkSize; c++) {
        int count = 0;
        final globalRow = chunkX * chunkSize + r;
        final globalCol = chunkY * chunkSize + c;
        for (int dr = -1; dr <= 1; dr++) {
          for (int dc = -1; dc <= 1; dc++) {
            if (dr == 0 && dc == 0) continue;
            final nr = globalRow + dr;
            final nc = globalCol + dc;
            final result = _hasMineAtGlobal(nr, nc, seed, spawnRow, spawnCol);
            if (result.$1 && !result.$2) {
              // hasMine && !isShadowMine
              count++;
            }
          }
        }
        adjacent[r][c] = count;
      }
    }

    // Phase 2.5: CA zone smoothing for organic biome boundaries (D-01, D-05)
    // Smoothing affects visual zone assignment only — mine placement is unchanged (D-02)
    final rawZoneMap = _buildZoneMap(chunkX, chunkY, spawnRow, spawnCol);
    final smoothedZoneMap = _smoothZoneMap(
      rawZoneMap, chunkX, chunkY, seed, spawnRow, spawnCol,
    );

    // Use a separate RNG for loot/hot placement to keep it deterministic
    // (must match the original RNG sequence after mine+cluster placement)
    final chunkSeed = seed + chunkX * 73856093 + chunkY * 19349663;
    final rng = Random(chunkSeed);

    // Advance the RNG past the mine placement and cluster phases
    // to keep loot/hot placement deterministic
    for (int r = 0; r < chunkSize; r++) {
      for (int c = 0; c < chunkSize; c++) {
        rng.nextDouble(); // mine density check
        final globalRow = chunkX * chunkSize + r;
        final globalCol = chunkY * chunkSize + c;
        if (_isNearSpawn(globalRow, globalCol, spawnRow, spawnCol)) continue;
        // If this cell got a mine in the original pass, shadow mine check happened
        if (mines[r][c] && biome.shadowMineChance > 0) {
          rng.nextDouble(); // shadow mine check
        }
      }
    }
    // Advance past cluster phase
    if (biome.mineClusterChance > 0) {
      // Re-run the cluster logic with the same RNG to advance it properly
      final clusterRng = Random(chunkSeed);
      // Skip mine placement phase
      for (int r = 0; r < chunkSize; r++) {
        for (int c = 0; c < chunkSize; c++) {
          clusterRng.nextDouble();
          final globalRow = chunkX * chunkSize + r;
          final globalCol = chunkY * chunkSize + c;
          if (!_isNearSpawn(globalRow, globalCol, spawnRow, spawnCol)) {
            // check shadow mine if this was a mine
            // We need to track which cells got mines in base pass
          }
        }
      }
      // The cluster phase advances RNG for each mine cell
      for (int r = 0; r < chunkSize; r++) {
        for (int c = 0; c < chunkSize; c++) {
          if (mines[r][c]) {
            rng.nextDouble(); // cluster chance check
          }
        }
      }
    }

    // Place loot and hot cells, build final cell grid
    // Use a separate deterministic RNG for loot to avoid RNG sequencing issues
    final lootRng = Random(chunkSeed ^ 0xDEADBEEF);
    List<List<Cell>> cells = List.generate(chunkSize, (r) {
      return List.generate(chunkSize, (c) {
        final globalRow = chunkX * chunkSize + r;
        final globalCol = chunkY * chunkSize + c;

        // Use smoothed zone for per-cell biome (visual + loot rates)
        final cellZone = smoothedZoneMap[r][c];
        final cellBiome = BiomeConfig.forZone(cellZone);

        LootType? loot;
        if (!mines[r][c]) {
          for (final entry in cellBiome.lootSpawnRates.entries) {
            if (lootRng.nextDouble() < entry.value) {
              loot = entry.key;
              break;
            }
          }
        }

        bool isHot = false;
        if (!mines[r][c] && cellBiome.hotCellChance > 0) {
          isHot = lootRng.nextDouble() < cellBiome.hotCellChance;
        }

        return Cell(
          row: globalRow,
          col: globalCol,
          hasMine: mines[r][c],
          isShadowMine: shadowMines[r][c],
          adjacentMines: adjacent[r][c],
          loot: loot,
          hasShimmer: false,
          isHot: isHot,
          biomeZone: cellZone,
        );
      });
    });

    return Chunk(chunkX: chunkX, chunkY: chunkY, cells: cells, biomeZone: zone);
  }

  /// Zone boundary distances for density blending.
  static const _zoneBoundaries = [15, 30, 50, 75, 100];

  /// Compute blended mine density for a cell at the given distance from spawn.
  /// Within 4 cells of a zone boundary, density smoothly transitions between
  /// the two zones to eliminate hard edges in mine placement.
  static double _blendedMineDensity(int distance) {
    final resolve = _biomeResolver ?? BiomeConfig.forZone;
    final zone = getZoneForDistance(distance);
    final currentDensity = resolve(zone).mineDensity;

    const blendWidth = 4;

    for (final boundary in _zoneBoundaries) {
      final distToBoundary = boundary - distance;
      // Approaching boundary from inside current zone
      if (distToBoundary > 0 && distToBoundary <= blendWidth) {
        final nextDensity = resolve(zone + 1).mineDensity;
        final t = 1.0 - (distToBoundary / blendWidth);
        return currentDensity + (nextDensity - currentDensity) * t * 0.5;
      }
      // Just crossed boundary into new zone
      final distFromBoundary = distance - boundary;
      if (distFromBoundary >= 0 && distFromBoundary < blendWidth && zone > 1) {
        final prevDensity = resolve(zone - 1).mineDensity;
        final t = 1.0 - (distFromBoundary / blendWidth);
        return currentDensity + (prevDensity - currentDensity) * t * 0.5;
      }
    }

    return currentDensity;
  }

  /// Generate just the mine map for a chunk (no cells, no loot).
  /// Returns (mines, shadowMines, biome, zone).
  /// Uses per-cell blended density for smooth zone transitions.
  static (List<List<bool>>, List<List<bool>>, BiomeConfig, int)
  _generateMineMap(
    int chunkX,
    int chunkY,
    int seed,
    int spawnRow,
    int spawnCol,
  ) {
    final chunkSeed = seed + chunkX * 73856093 + chunkY * 19349663;
    final rng = Random(chunkSeed);

    final centerRow = chunkX * chunkSize + chunkSize ~/ 2;
    final centerCol = chunkY * chunkSize + chunkSize ~/ 2;
    final zone = getZoneForDistance(
      cellDistanceToSpawn(centerRow, centerCol, spawnRow, spawnCol),
    );
    final biome = (_biomeResolver ?? BiomeConfig.forZone)(zone);
    final resolve = _biomeResolver ?? BiomeConfig.forZone;

    List<List<bool>> mines = List.generate(
      chunkSize,
      (_) => List.filled(chunkSize, false),
    );
    List<List<bool>> shadowMines = List.generate(
      chunkSize,
      (_) => List.filled(chunkSize, false),
    );

    // Place mines with per-cell blended density for smooth zone transitions
    for (int r = 0; r < chunkSize; r++) {
      for (int c = 0; c < chunkSize; c++) {
        final globalRow = chunkX * chunkSize + r;
        final globalCol = chunkY * chunkSize + c;

        if (_isNearSpawn(globalRow, globalCol, spawnRow, spawnCol)) continue;

        // Per-cell density: blends at zone boundaries to avoid hard edges
        final cellDist = cellDistanceToSpawn(
            globalRow, globalCol, spawnRow, spawnCol);
        final density = _blendedMineDensity(cellDist);

        if (rng.nextDouble() < density) {
          mines[r][c] = true;

          // Per-cell shadow mine chance from cell's actual zone
          final cellZone = getZoneForDistance(cellDist);
          final cellBiome = resolve(cellZone);
          if (cellBiome.shadowMineChance > 0 &&
              rng.nextDouble() < cellBiome.shadowMineChance) {
            shadowMines[r][c] = true;
          }
        }
      }
    }

    // Mine clusters — use per-cell biome for cluster chance
    for (int r = 0; r < chunkSize; r++) {
      for (int c = 0; c < chunkSize; c++) {
        if (!mines[r][c]) continue;
        final globalRow = chunkX * chunkSize + r;
        final globalCol = chunkY * chunkSize + c;
        final cellDist = cellDistanceToSpawn(
            globalRow, globalCol, spawnRow, spawnCol);
        final cellBiome = resolve(getZoneForDistance(cellDist));
        if (cellBiome.mineClusterChance > 0 &&
            rng.nextDouble() < cellBiome.mineClusterChance) {
          final neighbors = _getNeighborPositions(r, c, chunkSize);
          final shuffled = List.of(neighbors)..shuffle(rng);
          int toAdd = rng.nextInt(2) + 1;
          for (final pos in shuffled) {
            if (toAdd <= 0) break;
            final gr = chunkX * chunkSize + pos.$1;
            final gc = chunkY * chunkSize + pos.$2;
            if (!mines[pos.$1][pos.$2] &&
                !_isNearSpawn(gr, gc, spawnRow, spawnCol)) {
              mines[pos.$1][pos.$2] = true;
              toAdd--;
            }
          }
        }
      }
    }

    return (mines, shadowMines, biome, zone);
  }

  /// Build a per-cell zone map for a chunk (chunkSize x chunkSize grid of zone ints).
  static List<List<int>> _buildZoneMap(
    int chunkX, int chunkY, int spawnRow, int spawnCol,
  ) {
    return List.generate(chunkSize, (r) {
      return List.generate(chunkSize, (c) {
        final globalRow = chunkX * chunkSize + r;
        final globalCol = chunkY * chunkSize + c;
        return getZoneForDistance(
          cellDistanceToSpawn(globalRow, globalCol, spawnRow, spawnCol),
        );
      });
    });
  }

  /// Apply cellular automata majority-rule smoothing to zone boundaries.
  /// Uses Moore neighborhood (8 neighbors + self = 9 cells). A cell takes
  /// the most common zone in its neighborhood; ties keep current zone.
  /// Out-of-chunk neighbors use raw getZoneForDistance (no cross-chunk dependency).
  static List<List<int>> _smoothZoneMap(
    List<List<int>> zoneMap,
    int chunkX,
    int chunkY,
    int seed,
    int spawnRow,
    int spawnCol, {
    int passes = 1,
  }) {
    var current = zoneMap;
    for (int pass = 0; pass < passes; pass++) {
      final next = List.generate(
        chunkSize,
        (r) => List.generate(chunkSize, (c) {
          final counts = <int, int>{};
          for (int dr = -1; dr <= 1; dr++) {
            for (int dc = -1; dc <= 1; dc++) {
              final nr = r + dr;
              final nc = c + dc;
              int z;
              if (nr >= 0 && nr < chunkSize && nc >= 0 && nc < chunkSize) {
                z = current[nr][nc];
              } else {
                // Out-of-chunk: use raw zone formula (no cross-chunk dependency)
                final globalRow = chunkX * chunkSize + nr;
                final globalCol = chunkY * chunkSize + nc;
                z = getZoneForDistance(
                  cellDistanceToSpawn(globalRow, globalCol, spawnRow, spawnCol),
                );
              }
              counts[z] = (counts[z] ?? 0) + 1;
            }
          }
          // Majority vote; ties keep current zone (stable)
          final currentZone = current[r][c];
          int bestZone = currentZone;
          int bestCount = 0;
          for (final entry in counts.entries) {
            if (entry.value > bestCount) {
              bestCount = entry.value;
              bestZone = entry.key;
            }
          }
          return bestZone;
        }),
      );
      current = next;
    }
    return current;
  }

  /// Check if a global position has a mine by generating its chunk's mine map.
  /// Returns (hasMine, isShadowMine).
  /// Uses a cache to avoid regenerating the same chunk multiple times.
  static final Map<String, (List<List<bool>>, List<List<bool>>)> _mineMapCache =
      {};

  static (bool, bool) _hasMineAtGlobal(
    int globalRow,
    int globalCol,
    int seed,
    int spawnRow,
    int spawnCol,
  ) {
    // First-click mine removals override the generated mine map
    if (_removedMines.contains('$globalRow,$globalCol')) {
      return (false, false);
    }

    final cx = globalRow >= 0
        ? globalRow ~/ chunkSize
        : (globalRow - chunkSize + 1) ~/ chunkSize;
    final cy = globalCol >= 0
        ? globalCol ~/ chunkSize
        : (globalCol - chunkSize + 1) ~/ chunkSize;
    final cacheKey = '$seed,$cx,$cy';

    if (!_mineMapCache.containsKey(cacheKey)) {
      final (mines, shadowMines, _, _) = _generateMineMap(
        cx,
        cy,
        seed,
        spawnRow,
        spawnCol,
      );
      _mineMapCache[cacheKey] = (mines, shadowMines);
      // Keep cache bounded
      if (_mineMapCache.length > 50) {
        _mineMapCache.remove(_mineMapCache.keys.first);
      }
    }

    final (mines, shadowMines) = _mineMapCache[cacheKey]!;
    final localR = ((globalRow % chunkSize) + chunkSize) % chunkSize;
    final localC = ((globalCol % chunkSize) + chunkSize) % chunkSize;
    return (mines[localR][localC], shadowMines[localR][localC]);
  }

  static bool _isNearSpawn(int row, int col, int spawnRow, int spawnCol) {
    return (row - spawnRow).abs() <= 3 && (col - spawnCol).abs() <= 3;
  }

  static List<(int, int)> _getNeighborPositions(int r, int c, int size) {
    final neighbors = <(int, int)>[];
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        final nr = r + dr;
        final nc = c + dc;
        if (nr >= 0 && nr < size && nc >= 0 && nc < size) {
          neighbors.add((nr, nc));
        }
      }
    }
    return neighbors;
  }

  // === ZONE DETECTION ===

  static int cellDistanceToSpawn(int row, int col, int spawnRow, int spawnCol) {
    // Use Chebyshev distance (max of dx, dy)
    return max((row - spawnRow).abs(), (col - spawnCol).abs());
  }

  static int getZoneForDistance(int distance) {
    if (distance <= 15) return 1;
    if (distance <= 30) return 2;
    if (distance <= 50) return 3;
    if (distance <= 75) return 4;
    if (distance <= 100) return 5;
    return 6 + (distance - 101) ~/ 25;
  }

  /// Returns the zone at the center of the current viewport.
  /// Uses board's viewport position, zoom, screen dimensions, and cell size.
  static int getViewportCenterZone(Board board, {double cellSize = 42.0}) {
    if (board.screenWidth == 0 || board.screenHeight == 0) {
      // Fallback: use viewport top-left if screen dims unknown
      final col = (board.viewportX / cellSize).floor();
      final row = (board.viewportY / cellSize).floor();
      final dist = cellDistanceToSpawn(row, col, board.spawnRow, board.spawnCol);
      return max(1, getZoneForDistance(dist));
    }
    final centerWorldX = board.viewportX + board.screenWidth / (2 * board.zoomLevel);
    final centerWorldY = board.viewportY + board.screenHeight / (2 * board.zoomLevel);
    final col = (centerWorldX / cellSize).floor();
    final row = (centerWorldY / cellSize).floor();
    final dist = cellDistanceToSpawn(row, col, board.spawnRow, board.spawnCol);
    return max(1, getZoneForDistance(dist));
  }

  // === CELL OPERATIONS ===

  /// Get a cell from the board. If the chunk isn't generated yet, generate it.
  static (Board, Cell) getCell(Board board, int row, int col, int seed) {
    final chunkX = row >= 0
        ? row ~/ chunkSize
        : (row - chunkSize + 1) ~/ chunkSize;
    final chunkY = col >= 0
        ? col ~/ chunkSize
        : (col - chunkSize + 1) ~/ chunkSize;
    final key = '$chunkX,$chunkY';

    Board updatedBoard = board;
    if (!board.chunks.containsKey(key)) {
      final chunk = generateChunk(
        chunkX,
        chunkY,
        seed,
        board.spawnRow,
        board.spawnCol,
      );
      updatedBoard = board.copyWith(chunks: {...board.chunks, key: chunk});
    }

    final chunk = updatedBoard.chunks[key]!;
    final localR = ((row % chunkSize) + chunkSize) % chunkSize;
    final localC = ((col % chunkSize) + chunkSize) % chunkSize;
    return (updatedBoard, chunk.cells[localR][localC]);
  }

  /// Update a cell on the board
  static Board updateCell(Board board, Cell cell) {
    final chunkX = cell.row >= 0
        ? cell.row ~/ chunkSize
        : (cell.row - chunkSize + 1) ~/ chunkSize;
    final chunkY = cell.col >= 0
        ? cell.col ~/ chunkSize
        : (cell.col - chunkSize + 1) ~/ chunkSize;
    final key = '$chunkX,$chunkY';
    final chunk = board.chunks[key];
    if (chunk == null) return board;

    final localR = ((cell.row % chunkSize) + chunkSize) % chunkSize;
    final localC = ((cell.col % chunkSize) + chunkSize) % chunkSize;

    final newCells = [
      for (final row in chunk.cells) [...row],
    ];
    newCells[localR][localC] = cell;

    return board.copyWith(
      chunks: {
        ...board.chunks,
        key: chunk.copyWith(cells: newCells),
      },
    );
  }

  /// Recalculate adjacentMines for a cell and its 8 neighbors.
  /// Used after removing a mine (e.g. first-click safety).
  /// Respects finite board bounds — only counts mines within the board.
  static Board _recalcAdjacentAround(Board board, int row, int col, int seed) {
    var b = board;
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        final nr = row + dr;
        final nc = col + dc;
        // Skip cells outside finite board bounds
        if (!isInBounds(board, nr, nc)) continue;
        final (b2, cell) = getCell(b, nr, nc, seed);
        b = b2;
        // Count mines around (nr, nc), only within board bounds
        int count = 0;
        for (int ddr = -1; ddr <= 1; ddr++) {
          for (int ddc = -1; ddc <= 1; ddc++) {
            if (ddr == 0 && ddc == 0) continue;
            final nnr = nr + ddr;
            final nnc = nc + ddc;
            if (!isInBounds(board, nnr, nnc)) continue;
            final (b3, neighbor) = getCell(b, nnr, nnc, seed);
            b = b3;
            if (neighbor.hasMine && !neighbor.isShadowMine) count++;
          }
        }
        if (cell.adjacentMines != count) {
          b = updateCell(b, cell.copyWith(adjacentMines: count));
        }
      }
    }
    return b;
  }

  // === REVEAL LOGIC ===

  /// Reveal a cell. Returns updated board, player state, and list of newly revealed cells.
  /// If the cell has 0 adjacent mines, cascade reveal.
  /// If the cell has a mine, handle mine hit.
  /// If the cell has loot, mark for pickup.
  static (Board, PlayerState, List<Cell>, LootType?) revealCell(
    Board board,
    PlayerState player,
    int row,
    int col,
    int seed,
  ) {
    var (updatedBoard, cell) = getCell(board, row, col, seed);

    if (cell.state != CellState.unrevealed) {
      return (updatedBoard, player, [], null);
    }

    // First reveal: clear mines in a radius around the click to guarantee
    // a satisfying cascade opening. This ensures the player always starts
    // by revealing a chunk of cells, not a single numbered cell.
    if (player.cellsRevealed == 0) {
      // Use a smaller safe radius for small finite boards
      final firstClickSafeRadius =
          (board.boardRows > 0 && board.boardRows <= 9) ? 1 : 3;
      int removedCount = 0;
      for (int dr = -firstClickSafeRadius; dr <= firstClickSafeRadius; dr++) {
        for (int dc = -firstClickSafeRadius; dc <= firstClickSafeRadius; dc++) {
          final nr = row + dr;
          final nc = col + dc;
          // Skip cells outside finite board bounds
          if (!isInBounds(updatedBoard, nr, nc)) continue;
          var (b, neighbor) = getCell(updatedBoard, nr, nc, seed);
          updatedBoard = b;
          if (neighbor.hasMine) {
            _removedMines.add('$nr,$nc');
            updatedBoard = updateCell(
              updatedBoard,
              neighbor.copyWith(hasMine: false, isShadowMine: false),
            );
            removedCount++;
          }
        }
      }
      if (removedCount > 0) {
        // Track removed mines so win condition can account for them
        updatedBoard = updatedBoard.copyWith(
          minesRemoved: updatedBoard.minesRemoved + removedCount,
        );
        // Recalculate adjacent counts for the entire affected area + border
        for (int dr = -firstClickSafeRadius - 1;
            dr <= firstClickSafeRadius + 1;
            dr++) {
          for (int dc = -firstClickSafeRadius - 1;
              dc <= firstClickSafeRadius + 1;
              dc++) {
            updatedBoard =
                _recalcAdjacentAround(updatedBoard, row + dr, col + dc, seed);
          }
        }
        // Re-fetch the clicked cell after recalculation
        final (b, updatedCell) = getCell(updatedBoard, row, col, seed);
        updatedBoard = b;
        cell = updatedCell;
      }
    }

    // Mine hit
    if (cell.hasMine) {
      // Should not happen on first reveal (cleared above), but keep as safety
      if (player.cellsRevealed == 0) {
        _removedMines.add('$row,$col');
        cell = cell.copyWith(hasMine: false, isShadowMine: false);
        updatedBoard = updateCell(updatedBoard, cell);
        updatedBoard = _recalcAdjacentAround(updatedBoard, row, col, seed);
        final (recalcBoard, recalcCell) = getCell(updatedBoard, row, col, seed);
        updatedBoard = recalcBoard;
        cell = recalcCell;
      } else {
        final detonatedCell = cell.copyWith(state: CellState.detonated);
        updatedBoard = updateCell(updatedBoard, detonatedCell);

        int newHp = player.hp;
        bool shieldAbsorbed = false;

        if (player.shieldActive) {
          shieldAbsorbed = true;
        } else {
          newHp = player.hp - 1;
        }

        final newPlayer = player.copyWith(
          hp: newHp,
          streak: 0,
          minesHit: player.minesHit + 1,
          shieldActive: shieldAbsorbed ? false : player.shieldActive,
        );

        return (updatedBoard, newPlayer, [detonatedCell], null);
      }
    }

    // Safe cell
    final revealedCell = cell.copyWith(
      state: CellState.revealed,
      hasShimmer: false,
    );
    updatedBoard = updateCell(updatedBoard, revealedCell);

    List<Cell> revealedCells = [revealedCell];
    LootType? pickedLoot = cell.loot;

    // Cascade if 0 adjacent mines
    if (cell.adjacentMines == 0 && !cell.isHot) {
      final (cascadeBoard, cascadeCells) = cascadeReveal(
        updatedBoard,
        row,
        col,
        seed,
      );
      updatedBoard = cascadeBoard;
      revealedCells.addAll(cascadeCells);
    }

    // Calculate score using the viewport center zone as multiplier
    final cellDistance = cellDistanceToSpawn(
      row,
      col,
      board.spawnRow,
      board.spawnCol,
    );
    final cellZone = getZoneForDistance(cellDistance);
    final viewportZone = getViewportCenterZone(updatedBoard);
    final newStreak = player.streak + 1;
    final score = calculateRevealScore(
      cell,
      revealedCells.length - 1,
      newStreak,
      viewportZone,
      player.doubleScoreRemaining > 0,
    );

    int doubleScoreRemaining = player.doubleScoreRemaining;
    if (doubleScoreRemaining > 0) doubleScoreRemaining--;

    int lootCollected = player.lootCollected;
    if (pickedLoot != null) lootCollected++;

    final deepestZone = cellZone > player.deepestZone ? cellZone : player.deepestZone;
    final longestStreak = newStreak > player.longestStreak
        ? newStreak
        : player.longestStreak;

    final newPlayer = player.copyWith(
      score: player.score + score,
      streak: newStreak,
      longestStreak: longestStreak,
      deepestZone: deepestZone,
      cellsRevealed: player.cellsRevealed + revealedCells.length,
      lootCollected: lootCollected,
      doubleScoreRemaining: doubleScoreRemaining,
    );

    return (updatedBoard, newPlayer, revealedCells, pickedLoot);
  }

  /// Flood-fill reveal for cells with 0 adjacent mines.
  /// Respects finite board bounds — won't cascade outside the board.
  /// In infinite mode, performs a "scout reveal" at zone boundaries:
  /// numbered cells in a different zone from the cascade start get revealed
  /// and expand one additional ring, giving players a peek into new territory.
  static (Board, List<Cell>) cascadeReveal(
    Board board,
    int startRow,
    int startCol,
    int seed,
  ) {
    List<Cell> revealed = [];
    Set<String> visited = {'$startRow,$startCol'};
    final queue = Queue<(int, int)>();

    // Track the zone where the cascade started (for scout reveal)
    final isInfinite = board.boardRows == 0;
    final startZone = isInfinite
        ? getZoneForDistance(
            cellDistanceToSpawn(startRow, startCol, board.spawnRow, board.spawnCol))
        : 0;
    // Track which zone-transition cells already triggered scout expansion
    final scoutExpanded = <int>{};

    // Add neighbors of the starting cell
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        final nr = startRow + dr;
        final nc = startCol + dc;
        if (!isInBounds(board, nr, nc)) continue;
        queue.add((nr, nc));
      }
    }

    Board updatedBoard = board;

    while (queue.isNotEmpty) {
      final (row, col) = queue.removeFirst();
      final key = '$row,$col';
      if (visited.contains(key)) continue;
      visited.add(key);

      var (newBoard, cell) = getCell(updatedBoard, row, col, seed);
      updatedBoard = newBoard;

      if (cell.state != CellState.unrevealed || cell.hasMine || cell.isHot) {
        continue;
      }

      final revealedCell = cell.copyWith(
        state: CellState.revealed,
        hasShimmer: false,
      );
      updatedBoard = updateCell(updatedBoard, revealedCell);
      revealed.add(revealedCell);

      bool shouldExpand = cell.adjacentMines == 0;

      // Scout reveal: when a numbered cell is at a zone boundary, expand once
      // into the next biome so the player gets a one-ring peek.
      // Only allow one scout expansion per zone transition to prevent
      // chain reactions across the entire map.
      if (!shouldExpand && isInfinite) {
        final cellZone = getZoneForDistance(
            cellDistanceToSpawn(row, col, board.spawnRow, board.spawnCol));
        if (cellZone != startZone && !scoutExpanded.contains(cellZone)) {
          shouldExpand = true;
          scoutExpanded.add(cellZone);
        }
      }

      if (shouldExpand) {
        for (int dr = -1; dr <= 1; dr++) {
          for (int dc = -1; dc <= 1; dc++) {
            if (dr == 0 && dc == 0) continue;
            final nr = row + dr;
            final nc = col + dc;
            if (!isInBounds(board, nr, nc)) continue;
            if (!visited.contains('$nr,$nc')) {
              queue.add((nr, nc));
            }
          }
        }
      }
    }

    return (updatedBoard, revealed);
  }

  // === CHORD REVEAL ===

  /// Chord reveal: when a revealed numbered cell is tapped and the number of
  /// adjacent flags matches adjacentMines, reveal all unrevealed unflagged neighbors.
  /// Returns the same tuple as revealCell. Empty list if chord conditions not met.
  static (Board, PlayerState, List<Cell>, LootType?) chordReveal(
    Board board,
    PlayerState player,
    int row,
    int col,
    int seed,
  ) {
    var (updatedBoard, cell) = getCell(board, row, col, seed);

    // Only works on revealed cells with a number
    if (cell.state != CellState.revealed || cell.adjacentMines == 0) {
      return (updatedBoard, player, [], null);
    }

    // Count adjacent flags (only within board bounds for finite boards)
    int flagCount = 0;
    List<(int, int)> unrevealedNeighbors = [];

    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        final nr = row + dr;
        final nc = col + dc;
        // Skip cells outside finite board bounds
        if (!isInBounds(board, nr, nc)) continue;
        var (newBoard, neighbor) = getCell(updatedBoard, nr, nc, seed);
        updatedBoard = newBoard;

        if (neighbor.state == CellState.flagged ||
            neighbor.state == CellState.detonated) {
          flagCount++;
        } else if (neighbor.state == CellState.unrevealed) {
          unrevealedNeighbors.add((nr, nc));
        }
      }
    }

    // Chord condition: flags must match the number
    if (flagCount != cell.adjacentMines || unrevealedNeighbors.isEmpty) {
      return (updatedBoard, player, [], null);
    }

    // Reveal all unrevealed unflagged neighbors
    List<Cell> allRevealed = [];
    PlayerState currentPlayer = player;
    LootType? firstLoot;

    for (final (nr, nc) in unrevealedNeighbors) {
      final (newBoard, newPlayer, revealed, loot) = revealCell(
        updatedBoard,
        currentPlayer,
        nr,
        nc,
        seed,
      );
      updatedBoard = newBoard;
      currentPlayer = newPlayer;
      allRevealed.addAll(revealed);
      firstLoot ??= loot;
    }

    return (updatedBoard, currentPlayer, allRevealed, firstLoot);
  }

  // === FLAG LOGIC ===

  static (Board, PlayerState) toggleFlag(
    Board board,
    PlayerState player,
    int row,
    int col,
    int seed,
  ) {
    var (updatedBoard, cell) = getCell(board, row, col, seed);

    if (cell.state == CellState.revealed || cell.state == CellState.detonated) {
      return (updatedBoard, player);
    }

    if (cell.state == CellState.flagged) {
      final unflagged = cell.copyWith(state: CellState.unrevealed);
      return (
        updateCell(updatedBoard, unflagged),
        // Removing a flag from a mine takes the credit back, so one mine
        // cannot be flagged over and over to finish a "flag N mines" goal.
        player.copyWith(
          flagsPlaced: player.flagsPlaced > 0 ? player.flagsPlaced - 1 : 0,
          correctFlags: cell.hasMine && player.correctFlags > 0
              ? player.correctFlags - 1
              : player.correctFlags,
        ),
      );
    }

    final flagged = cell.copyWith(state: CellState.flagged);
    int correctFlags = player.correctFlags;
    if (cell.hasMine) correctFlags++;

    return (
      updateCell(updatedBoard, flagged),
      player.copyWith(
        flagsPlaced: player.flagsPlaced + 1,
        correctFlags: correctFlags,
      ),
    );
  }

  // === POWER-UPS ===

  static (Board, PlayerState, List<Cell>) applyScannerPowerUp(
    Board board,
    PlayerState player,
    int centerRow,
    int centerCol,
    int seed,
  ) {
    List<Cell> affectedCells = [];
    Board updatedBoard = board;

    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        final r = centerRow + dr;
        final c = centerCol + dc;
        var (newBoard, cell) = getCell(updatedBoard, r, c, seed);
        updatedBoard = newBoard;

        if (cell.state != CellState.unrevealed) continue;

        if (cell.hasMine) {
          final flagged = cell.copyWith(state: CellState.flagged);
          updatedBoard = updateCell(updatedBoard, flagged);
          affectedCells.add(flagged);
        } else {
          final revealed = cell.copyWith(
            state: CellState.revealed,
            hasShimmer: false,
          );
          updatedBoard = updateCell(updatedBoard, revealed);
          affectedCells.add(revealed);
        }
      }
    }

    // Remove used power-up
    final newPowerUps = _removeUsedPowerUp(
      player.powerUps,
      PowerUpType.scanner,
    );

    return (
      updatedBoard,
      player.copyWith(
        powerUps: newPowerUps,
        cellsRevealed:
            player.cellsRevealed +
            affectedCells.where((c) => c.state == CellState.revealed).length,
      ),
      affectedCells,
    );
  }

  static (Board, PlayerState, List<Cell>) applyMagnetPowerUp(
    Board board,
    PlayerState player,
    int centerRow,
    int centerCol,
    int seed,
  ) {
    List<Cell> shimmerCells = [];
    Board updatedBoard = board;

    for (int dr = -3; dr <= 3; dr++) {
      for (int dc = -3; dc <= 3; dc++) {
        final r = centerRow + dr;
        final c = centerCol + dc;
        var (newBoard, cell) = getCell(updatedBoard, r, c, seed);
        updatedBoard = newBoard;

        if (cell.loot != null && cell.state == CellState.unrevealed) {
          final shimmer = cell.copyWith(hasShimmer: true);
          updatedBoard = updateCell(updatedBoard, shimmer);
          shimmerCells.add(shimmer);
        }
      }
    }

    final newPowerUps = _removeUsedPowerUp(player.powerUps, PowerUpType.magnet);
    return (updatedBoard, player.copyWith(powerUps: newPowerUps), shimmerCells);
  }

  static PlayerState applyMedkit(PlayerState player) {
    if (player.hp >= player.maxHp) return player;
    final newPowerUps = _removeUsedPowerUp(player.powerUps, PowerUpType.medkit);
    return player.copyWith(hp: player.hp + 1, powerUps: newPowerUps);
  }

  static PlayerState activateShield(PlayerState player) {
    final newPowerUps = _removeUsedPowerUp(player.powerUps, PowerUpType.shield);
    return player.copyWith(shieldActive: true, powerUps: newPowerUps);
  }

  static PlayerState activateDoubleScore(PlayerState player) {
    final newPowerUps = _removeUsedPowerUp(
      player.powerUps,
      PowerUpType.doubleScore,
    );
    return player.copyWith(doubleScoreRemaining: 15, powerUps: newPowerUps);
  }

  static List<PowerUp> _removeUsedPowerUp(
    List<PowerUp> powerUps,
    PowerUpType type,
  ) {
    final index = powerUps.indexWhere((p) => p.type == type);
    if (index == -1) return powerUps;
    final pu = powerUps[index];
    if (pu.uses <= 1) {
      return [...powerUps]..removeAt(index);
    }
    return [
      for (int i = 0; i < powerUps.length; i++)
        if (i == index) pu.copyWith(uses: pu.uses - 1) else powerUps[i],
    ];
  }

  /// Add loot to player inventory (max 3 slots, 4 if premium)
  static PlayerState addLootToInventory(
    PlayerState player,
    LootType loot, {
    int maxSlots = 3,
  }) {
    if (loot == LootType.scoreGem) {
      // Score gem gives instant +100 (affected by multipliers)
      final bonus = player.doubleScoreRemaining > 0 ? 200 : 100;
      return player.copyWith(score: player.score + bonus);
    }

    if (loot == LootType.coins) {
      // Coin value scales with deepest zone reached
      final coinValue = BiomeConfig.coinValueForZone(player.deepestZone);
      return player.copyWith(coinsEarned: player.coinsEarned + coinValue);
    }

    final powerUpType = switch (loot) {
      LootType.scanner => PowerUpType.scanner,
      LootType.shield => PowerUpType.shield,
      LootType.medkit => PowerUpType.medkit,
      LootType.magnet => PowerUpType.magnet,
      LootType.doubleScore => PowerUpType.doubleScore,
      LootType.scoreGem => throw StateError('handled above'),
      LootType.coins => throw StateError('handled above'),
    };

    final newPowerUp = PowerUp(type: powerUpType);

    if (player.powerUps.length >= maxSlots) {
      // Override the oldest (first) boost
      return player.copyWith(
        powerUps: [
          ...player.powerUps.sublist(1),
          newPowerUp,
        ],
      );
    }

    return player.copyWith(
      powerUps: [
        ...player.powerUps,
        newPowerUp,
      ],
    );
  }

  // === SCORING ===

  static int calculateRevealScore(
    Cell cell,
    int cascadeCount,
    int streak,
    int zone,
    bool doubleScoreActive,
  ) {
    int base = 10;
    base += cell.adjacentMines * 5;
    base += cascadeCount * 3;

    // Streak multiplier: x(1 + floor(streak/5) * 0.5)
    final streakMultiplier = 1.0 + (streak ~/ 5) * 0.5;

    int score = (base * streakMultiplier * zone).round();

    if (doubleScoreActive) score *= 2;

    return score;
  }

  // === BOARD INITIALIZATION ===

  static Board createBoard(
    int seed, {
    List<String> removedMines = const [],
    BiomeConfig Function(int zone)? overrideBiomeResolver,
  }) {
    // Clear mine map cache for the new game
    _mineMapCache.clear();
    _removedMines
      ..clear()
      ..addAll(removedMines);
    _biomeResolver = overrideBiomeResolver;

    const spawnRow = 0;
    const spawnCol = 0;

    Board board = const Board(
      chunks: {},
      spawnRow: spawnRow,
      spawnCol: spawnCol,
    );

    // Pre-generate chunks around spawn
    for (int cx = -1; cx <= 1; cx++) {
      for (int cy = -1; cy <= 1; cy++) {
        final chunk = generateChunk(cx, cy, seed, spawnRow, spawnCol);
        board = board.copyWith(chunks: {...board.chunks, '$cx,$cy': chunk});
      }
    }

    return board;
  }

  /// Create a finite classic board with an exact number of mines.
  /// The board spans rows [0..rows-1] and cols [0..cols-1].
  /// Mines are placed randomly (avoiding the center safe zone).
  static Board createClassicBoard(int seed, int rows, int cols, int mineCount) {
    _mineMapCache.clear();
    _removedMines.clear();
    _biomeResolver = null; // Clear biome resolver from previous hardcore run

    final spawnRow = rows ~/ 2;
    final spawnCol = cols ~/ 2;
    final rng = Random(seed);

    // Build list of all valid positions (excluding safe zone around spawn)
    // Use a smaller safe zone for small boards so they aren't trivially solved
    final spawnSafeRadius = (rows <= 9 || cols <= 9) ? 1 : 3;
    final candidates = <(int, int)>[];
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if ((r - spawnRow).abs() > spawnSafeRadius ||
            (c - spawnCol).abs() > spawnSafeRadius) {
          candidates.add((r, c));
        }
      }
    }
    candidates.shuffle(rng);

    // Place exactly mineCount mines
    final mineSet = <String>{};
    final effectiveMineCount = mineCount.clamp(0, candidates.length);
    for (int i = 0; i < effectiveMineCount; i++) {
      final (r, c) = candidates[i];
      mineSet.add('$r,$c');
    }

    // Calculate adjacent mine counts for every cell
    Map<String, int> adjacentMap = {};
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        int count = 0;
        for (int dr = -1; dr <= 1; dr++) {
          for (int dc = -1; dc <= 1; dc++) {
            if (dr == 0 && dc == 0) continue;
            final nr = r + dr;
            final nc = c + dc;
            if (nr >= 0 && nr < rows && nc >= 0 && nc < cols) {
              if (mineSet.contains('$nr,$nc')) count++;
            }
          }
        }
        adjacentMap['$r,$c'] = count;
      }
    }

    // Set initial viewport so the board is centered on screen.
    // We use cell center as the anchor; the actual centering offset is
    // applied once screen dimensions are known (see _centerClassicBoard).
    final effectiveSize = chunkSize.toDouble() > 0 ? 42.0 : 42.0; // cellSize + gap
    final boardWorldW = cols * effectiveSize;
    final boardWorldH = rows * effectiveSize;
    // Start viewport at center of the board; screen offset applied later
    final initialVpX = boardWorldW / 2;
    final initialVpY = boardWorldH / 2;

    // Build chunks covering the board
    Board board = Board(
      chunks: const {},
      spawnRow: spawnRow,
      spawnCol: spawnCol,
      boardRows: rows,
      boardCols: cols,
      viewportX: initialVpX,
      viewportY: initialVpY,
    );

    // Determine required chunk range
    final minChunkX = 0;
    final minChunkY = 0;
    final maxChunkX = (rows - 1) ~/ chunkSize;
    final maxChunkY = (cols - 1) ~/ chunkSize;

    for (int cx = minChunkX; cx <= maxChunkX; cx++) {
      for (int cy = minChunkY; cy <= maxChunkY; cy++) {
        final cells = List.generate(chunkSize, (r) {
          return List.generate(chunkSize, (c) {
            final globalRow = cx * chunkSize + r;
            final globalCol = cy * chunkSize + c;

            // Out-of-bounds cells are inert (won't be shown)
            if (globalRow >= rows || globalCol >= cols) {
              return Cell(row: globalRow, col: globalCol);
            }

            final key = '$globalRow,$globalCol';
            return Cell(
              row: globalRow,
              col: globalCol,
              hasMine: mineSet.contains(key),
              adjacentMines: adjacentMap[key] ?? 0,
            );
          });
        });

        final chunk = Chunk(chunkX: cx, chunkY: cy, cells: cells, biomeZone: 1);
        board = board.copyWith(chunks: {...board.chunks, '$cx,$cy': chunk});
      }
    }

    return board;
  }

  /// Check if a cell is within the finite board bounds.
  /// Returns true if the board is infinite (boardRows == 0).
  static bool isInBounds(Board board, int row, int col) {
    if (board.boardRows == 0 && board.boardCols == 0) return true;
    return row >= 0 && row < board.boardRows && col >= 0 && col < board.boardCols;
  }

  /// Generate a daily seed from a date
  static int dailySeed(DateTime date) {
    return date.year * 10000 + date.month * 100 + date.day;
  }

  /// Get visible cell coordinates for current viewport
  static List<(int, int)> getVisibleCellCoords(
    Board board,
    double screenWidth,
    double screenHeight,
    double cellSize,
  ) {
    final cellsWide = (screenWidth / (cellSize * board.zoomLevel)).ceil() + 2;
    final cellsTall = (screenHeight / (cellSize * board.zoomLevel)).ceil() + 2;

    final startRow = (board.viewportY / cellSize).floor() - 1;
    final startCol = (board.viewportX / cellSize).floor() - 1;

    List<(int, int)> coords = [];
    for (int r = startRow; r < startRow + cellsTall; r++) {
      for (int c = startCol; c < startCol + cellsWide; c++) {
        coords.add((r, c));
      }
    }
    return coords;
  }
}
