1. Fix color palettes for skins, for some skins there is not a lot of contrast so It is hard to see difference between cells
2. When user is in the red zone and uses magnet boost, magneted cells are barely visible, please fix this contrast
3. There is an error screen over whole screen when user clicks on scan boosts and then activates heal boost without completing scan, please fix this for all combinations
4. There is a bug on the daily challenges, I had a challenge to put 22 flags. It is possible to put flag and remove and put again 22 times on the same spot and it will be considered done, this shouldn't be possible, please fix it. Also check other daily and weekly challenges to avoid this kind of bugs.
5. Opening of the chunks doesnt feel natural. There are a lot of squared opening and shapes and map looks glitchy like something is cut off
6. User is able to open cells far from opened part of the map, this shouldn't be possible. User should always start from grasslands and proceed further by expanding explored cells in the grasslands
7. I want more achievements, please be creative. Also introduce popup dialogs in the gameplay when user completely clear come biome, for example show nice dialog saying Grasslands cleared, or something like that.

---
Status, 2026-11-16 (v1.3.0):
- 3 (boost combination error screen): fixed earlier; a second boost is refused while one is active.
- 4 (flag challenge exploit): fixed in 1.3.0, with a test (test/game/flag_exploit_test.dart).
- 6 (opening far cells): fixed earlier; cells must be reachable from the explored area.
- 7 (more achievements, biome cleared dialog): done earlier (58 achievements, BiomeClearedOverlay).
- 1, 2, 5: not re-checked.
