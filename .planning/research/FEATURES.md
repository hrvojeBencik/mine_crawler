# Feature Research

**Domain:** Mobile minesweeper-exploration puzzle game (milestone polish)
**Researched:** 2026-03-24
**Confidence:** MEDIUM-HIGH

## Context

This is a feature research file for an existing game (MineCrawler v1.1.0), not a greenfield product. The game already has: achievements (27 defined), biome-cleared overlay with confetti, boost system (scanner, shield, medkit, magnet, doubleScore), daily/weekly challenges, leaderboard, skins, subscriptions, and ads.

The focus is on **what polished games do** for:
1. Achievement systems (expansion and quality)
2. Biome/level completion celebrations (quality bar)
3. Map generation quality (organic edges)
4. Color accessibility (skin contrast, magnet visibility)
5. Boost system UX (feedback clarity)

---

## Feature Landscape

### Table Stakes (Users Expect These)

Features users assume exist. Missing these = product feels incomplete.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Achievement unlock notification | Every mobile game shows a toast/popup on unlock | LOW | MineCrawler has an achievements page but unclear if in-game unlock pop-up exists — needs audit |
| Achievement progress visible before unlock | Users expect to see "7/10 mines flagged" not just locked | LOW | Already tracked via `progressPercentage` field; confirm it renders in achievements UI |
| At least 4 achievements achievable within first hour | Google Play Games requirement; retains new users | LOW | Current set has `first_crawl`, `streak_10`, `on_a_roll` — sufficient |
| Celebration animation on zone/biome clear | Players expect visual punctuation when a major zone clears | MEDIUM | `BiomeClearedOverlay` exists with confetti + scale animations — this is implemented |
| Clear visual distinction between unrevealed/revealed cells | Minesweeper core: cells must be instantly readable | LOW | BiomeConfig defines `cellColor` vs `cellRevealedColor` — contrast bug exists per PROJECT.md |
| Power-up state visible at all times | Players need to know if a boost is active | LOW | `inventory_bar.dart` exists; magnet visibility bug in red zone is known |
| Boost usage confirmation feedback | Sound + visual response when boost activates | LOW | `SoundService` exists; visual feedback audit needed per boost combo bug |
| Valid-only boost activation (no error screens) | Invalid boost combinations should be silently ignored or blocked | MEDIUM | Known bug: scan → heal without completing scan causes error screen |
| Exploration constrained to meaningful adjacency | Opening cells far from progress feels disconnected | MEDIUM | "Max 5 cells from nearest opened cell" is a planned constraint |

### Differentiators (Competitive Advantage)

Features that set the product apart. Not required, but expected to add retention and delight.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| Creative achievement variety (5 category taxonomy) | Bartle's player types — achievers, explorers, skill players, collectors, and challenge seekers each need their category | MEDIUM | Current set is thin: 4 categories, ~27 achievements, mostly grind-style. Expansion to 40-60 achievements across 5+ categories significantly increases retention |
| Hidden/secret achievements | Rewards curiosity and exploration beyond stated goals; drives word-of-mouth ("how did you unlock that?") | LOW | Zero hidden achievements currently. Adding 5-8 that trigger on unusual player behavior (die 3 times in grasslands, open exactly 100 cells, etc.) costs little but elevates mystique |
| Behavior-based achievements (not just grind) | Players who hit 25-streak by playing well feel more accomplished than those who grind to 1000 cells | MEDIUM | Current set is mostly grind/threshold. Add play-style achievements: "Bomb Defuser" (flag a mine before revealing adjacent), "Speed Demon" (clear Dustlands in under 60s), "Paranoid" (flag all visible mines before revealing any) |
| Biome-specific achievement flavor | Achievements that reference specific biome mechanics add thematic depth (shadow mines, hot cells) | LOW | No biome-specific achievements exist — easy wins: "Touched the Fire" (reveal a hot cell and survive), "Shadow Sight" (avoid 5 shadow mines in one run) |
| Biome-cleared popup with run stats summary | Show cells cleared, mines avoided, time, and score for that biome segment — gives the moment more meaning | MEDIUM | Current overlay shows only "CLEARED + biome name". Adding contextual stats (e.g. "12 mines avoided, 47 cells revealed") makes it a milestone, not just a flash |
| Biome-cleared popup with biome lore/flavor text | One-line atmospheric text unique to each biome ("The dust settles. You move on.") adds narrative texture | LOW | Zero implementation cost beyond writing copy; adds identity to each biome |
| Organic biome boundary rendering | Smooth, natural-looking edges between biomes vs. hard grid squares makes exploration feel like discovery | HIGH | Current: squared/chunky edges. Fix: apply cellular automata smoothing or Perlin noise blending at chunk boundaries. Known issue per PROJECT.md |
| Exploration expansion enforcement (outward flow) | Constraining cell reveals to within 5 cells of already-opened area creates authentic frontier sensation | MEDIUM | Planned in PROJECT.md; prevents teleport-style play patterns |
| Boost combo visual state machine | Clear visual indication of "scan in progress — choose target" state prevents invalid combos and confusion | MEDIUM | Root cause of the scan→heal error. A dedicated active-boost overlay with cancel button would eliminate all invalid combo states |
| Skin contrast enforcement via minimum delta | Ensure all cell states (unrevealed, revealed, mine, flagged) meet at least 3:1 contrast ratio within any active skin | MEDIUM | Current "barely distinguishable cells" complaint; use WCAG AA as a floor |

### Anti-Features (Commonly Requested, Often Problematic)

| Feature | Why Requested | Why Problematic | Alternative |
|---------|---------------|-----------------|-------------|
| Time-limited achievements on memorizable boards | "Complete Grasslands in under 45s" sounds skill-based | Daily/weekly challenge boards can be memorized; achievement becomes "memorize and repeat" not skill | Time achievements only on infinite/seeded random boards, never on repeatable daily challenges |
| Multiplayer achievements ("Beat a friend") | Social proof and competition are engaging | Requires opponent cooperation; players exploit bot accounts; creates griefing; high infrastructure cost | Leaderboard competition already achieves this without the coupling |
| "Negative" achievements for failures | "Die 100 times" feels punishing in a casual puzzle game | Casual puzzle audience plays for relaxation; punishing milestones increase churn in this demographic | Hidden achievements can reward unusual failures tastefully (secret, not tracked in UI) |
| Achievement point inflation (400 total) | More achievements = more engagement appears true | 400 achievements is overwhelming for a single-mechanic minesweeper game; creates noise that devalues each unlock | Aim for 50-80 highly varied, meaningful achievements — quality over quantity |
| Unskippable celebration animations | More polish on completion screens seems positive | If animations block gameplay resumption they increase frustration, especially on replays | Cap biome-cleared overlay at 1.8s (already the case) and ensure it is `IgnorePointer` (already the case) |
| Full per-skin color theme for every UI element | Visual richness | Skins already affect cell colors; extending to HUD, popups, and buttons multiplies accessibility audit surface enormously | Skins scope = cell palette only; use neutral palette for all game chrome |
| Boost auto-activation when collected | Reduces friction in boost usage | Removes player agency; auto-scan on loot pickup would reveal cells the player didn't choose, breaking trust | Keep manual activation; improve visual signaling for available vs. active boost states |

---

## Feature Dependencies

```
[Achievement expansion]
    └──requires──> [AchievementCategory enum expansion] (add: challenge, exploration, secret)
    └──requires──> [Achievement trigger wiring in GameBloc] (biome-specific, behavior-based triggers)

[Biome-cleared popup stats]
    └──requires──> [Per-biome stats tracking in run session] (cells revealed per biome, mines avoided)
    └──enhances──> [BiomeClearedOverlay] (inject stats data into existing widget)

[Organic biome edges]
    └──requires──> [Chunk generation refactor in GameEngine] (cellular automata or noise blending)
    └──conflicts──> [Deterministic chunk seeding] (must preserve seed stability for daily challenge reproducibility)

[Boost combo state machine]
    └──requires──> [Active boost enum in GameState] (track which boost is mid-activation)
    └──fixes──> [scan → heal error screen bug]
    └──fixes──> [magnet visibility in red zone] (derive UI color from active boost type, not biome color)

[Skin contrast enforcement]
    └──requires──> [Contrast audit of all BiomeConfig color pairs]
    └──fixes──> [skin color palette contrast bug]

[Exploration distance constraint]
    └──requires──> [Nearest-opened-cell distance check in GameEngine.revealCell]
    └──fixes──> [cell opening distance enforcement requirement]

[Hidden achievements]
    └──requires──> [Achievement trigger points in GameBloc for unusual conditions]
    └──enhances──> [Achievement system overall]
```

### Dependency Notes

- **Achievement expansion requires GameBloc wiring:** New achievement types (biome-specific, behavior-based, hidden) need new trigger points in `GameBloc`. The current `AchievementsBloc` likely receives events from `GameBloc`; this pattern must extend cleanly.
- **Organic edges conflicts with deterministic seeds:** Chunk generation uses a seed+position formula for reproducibility (daily challenges). Any smoothing pass must either be applied post-generation (safe) or use the same deterministic seed (safe), never add randomness that diverges per device.
- **Boost state machine fixes multiple bugs:** The scan→heal error screen and magnet visibility in red zones are symptoms of missing active-boost state. One well-designed fix resolves both.

---

## MVP Definition (for this milestone)

This is milestone polish, not greenfield. "MVP" means: what resolves all active PROJECT.md requirements with minimum acceptable quality.

### Must Fix (Bugs — non-negotiable for release)

- [ ] Skin contrast: all cell states meet 3:1 ratio minimum within each skin
- [ ] Magnet boost visibility: magnetized cells distinguishable in Magma Fields (red zone)
- [ ] Boost combo errors: invalid boost combo sequences blocked or safely no-op; no error screen
- [ ] Daily challenge flag exploit: place/remove/place same spot counts once; audit all challenge types

### Must Add (Features — core of this milestone)

- [ ] Achievement expansion: add 20-35 new achievements across new categories (challenge, exploration, behavior-based, hidden/secret) — see prioritization matrix
- [ ] Biome-cleared popup enhancement: add flavor text per biome; optionally add biome-segment stats
- [ ] Chunk generation organic edges: cellular automata smoothing post-pass on chunk boundaries
- [ ] Exploration distance enforcement: max 5 cells from nearest opened cell, enforced in engine

### Add After Core Is Stable (v1.1.x)

- [ ] Biome-cleared popup run stats: per-biome stats require session tracking refactor; safe to defer one iteration
- [ ] Hidden achievement discovery UI: a "???" entry in the achievements list for locked hidden achievements requires UI work; the triggers can land first

### Future Consideration (v2+)

- [ ] Per-biome atmospheric sound variations on biome clear
- [ ] Achievement share card (like existing `share_card.dart` for runs)
- [ ] Achievement streaks (unlock 5 in one run, unlock 3 in one week)

---

## Feature Prioritization Matrix

| Feature | User Value | Implementation Cost | Priority |
|---------|------------|---------------------|----------|
| Fix skin contrast bugs | HIGH | LOW | P1 |
| Fix magnet visibility (red zone) | HIGH | LOW | P1 |
| Fix boost combo error screen | HIGH | MEDIUM | P1 |
| Fix daily challenge flag exploit | HIGH | MEDIUM | P1 |
| Achievement expansion (20-35 new) | HIGH | MEDIUM | P1 |
| Biome-cleared popup flavor text | MEDIUM | LOW | P1 |
| Chunk generation organic edges | MEDIUM | HIGH | P2 |
| Exploration distance constraint | MEDIUM | MEDIUM | P2 |
| Hidden/secret achievements | MEDIUM | LOW | P2 |
| Behavior-based achievements | HIGH | MEDIUM | P2 |
| Biome-cleared popup run stats | MEDIUM | MEDIUM | P3 |
| Boost combo state machine UI | MEDIUM | MEDIUM | P2 |

**Priority key:**
- P1: Must have for this milestone (bugs and direct requirements)
- P2: Should have in this milestone (quality improvements)
- P3: Nice to have, defer if time-constrained

---

## Achievement Expansion Reference

Current state: 27 achievements, 4 categories (progression, skill, collection, streak).

Recommended expansion target: 50-60 achievements, 6 categories.

### Recommended New Categories

**Challenge** — Complete runs under constraints:
- "Pacifist Crawler" — Complete Grasslands without using any boosts
- "Blind Miner" — Reach Zone 2 with scan boost never used
- "Speed Demon" — Clear a biome within 90 seconds
- "No Flags" — Complete a run flagging zero mines
- "Full Inventory" — Reach Zone 3 with all 5 boost types held simultaneously
- "Hardcore Survivor" — Complete a hardcore mode run (any zone)

**Exploration** — Discoveries within the map:
- "Wide Berth" — Reveal 200 cells in a single run
- "Zone Hopper" — Reach Zone 4 in under 200 cells revealed
- "Perimeter Walker" — Reveal cells in all 8 directions from spawn in one run
- "Deep Dive" — Reach Zone 6 (Deep Abyss) for the first time

**Biome-specific** — Mechanics unique to each zone:
- "Touched the Fire" — Reveal a hot cell (Magma Fields) and survive
- "Shadow Sight" — Avoid 5 shadow mines in a single Zone 5+ run
- "Cluster Buster" — Flag an entire mine cluster (3+ adjacent mines) correctly
- "Dusty Boots" — Clear 50 cells in Dustlands in one run
- "Crystal Hoarder" — Collect 10 loot items in Crystal Caves in one run

**Hidden/Secret** — Undocumented, reward unusual behavior:
- Trigger: die exactly on the first cell of a new zone (secret name: "Dramatic Entrance")
- Trigger: open exactly 100 cells total in a run (secret name: "Centurion")
- Trigger: use all 5 boost types in the same run (non-hidden version also exists as "Full Arsenal" — make the hidden variant reward using them all within 30 seconds)
- Trigger: flag a cell, unflag it, then the cell turns out to be a mine (secret name: "Second Thoughts")
- Trigger: play on a birthday (device date matches a stored date — opt-in via settings) (secret name: "Birthday Crawler")

### Taxonomy for Achievement Count Balance

| Category | Current | Target | Rationale |
|----------|---------|--------|-----------|
| Progression | 6 | 8 | Already well-covered; add zone 6+ milestones |
| Skill | 7 | 12 | Core engagement driver for returning players |
| Collection | 4 | 8 | Long-term grind goals anchor retention |
| Streak | 5 | 7 | Habit formation; daily/weekly already good |
| Challenge | 0 | 10 | Highest differentiation value; missing category |
| Exploration | 0 | 6 | Fits the exploration theme directly |
| Hidden/Secret | 0 | 6 | Low cost, high delight, drives word-of-mouth |
| **Total** | **27** | **57** | Within quality range; well under 400 noise threshold |

---

## Competitor Feature Analysis

| Feature | Microsoft Minesweeper | Minesweeper Online | MineCrawler Current | MineCrawler Target |
|---------|----------------------|-------------------|--------------------|--------------------|
| Achievement categories | Speed, Streak, Adventure | Time-based, Streak | Progression/Skill/Collection/Streak | + Challenge/Exploration/Hidden |
| Achievement count | 20 | Seasonal (~30-50) | 27 | ~57 |
| Hidden achievements | No | No | No | 6 secret achievements |
| Zone clear celebration | Basic screen wipe | N/A | Confetti overlay (good) | + flavor text + optional stats |
| Skin contrast accessibility | System default | N/A | Known bugs | WCAG AA floor enforced |
| Boost UX | N/A | N/A | Inventory bar (basic) | Active-state indicator + cancel |
| Organic map edges | N/A | N/A | Squared chunks (known issue) | Cellular automata smoothing |
| Exploration constraint | Free click | Free click | Free click (bug: unconstrained) | Max 5-cell frontier rule |

---

## Sources

- [Google Play Games Achievement Guidelines](https://developer.android.com/games/pgs/achievements) — quantity requirements, early-achievability rule (HIGH confidence)
- [Game Developer: Achievement Design 101](https://www.gamedeveloper.com/design/achievement-design-101) — Greg McClanahan's framework, fun-vs-grind principle (HIGH confidence)
- [Game Developer: Designing a Robust Achievement System](https://www.gamedeveloper.com/design/designing-and-building-a-robust-comprehensive-achievement-system) — 6-category taxonomy, 256-achievement case study from Cogmind (HIGH confidence)
- [Bartle Player Types](https://www.iabdi.com/designblog/2024/11/2/killers-explorers-and-achievers-the-secret-psychology-models) — Achievers/Explorers/Socializers/Killers framework (MEDIUM confidence)
- [WCAG Color Contrast Guidelines](https://webaim.org/articles/contrast/) — 4.5:1 text, 3:1 large/graphical elements (HIGH confidence)
- [NoisePosti.ng: Fast Biome Blending Without Squareness](https://noiseposti.ng/posts/2021-03-13-Fast-Biome-Blending-Without-Squareness.html) — Voronoi-noise biome border smoothing technique (MEDIUM confidence)
- [Cellular Automata Cave Generation — RogueBasin](https://www.roguebasin.com/index.php/Cellular_Automata_Method_for_Generating_Random_Cave-Like_Levels) — smoothing iteration method for organic map edges (HIGH confidence)
- [Homa Games: Crafting Engaging Puzzle Games](https://www.homagames.com/blog/the-art-and-science-of-crafting-engaging-puzzle-games) — mobile puzzle player behavior (3-min sessions, short bursts) (MEDIUM confidence)
- [Candy Crush boost onboarding pattern](https://adriancrook.com/best-practices-for-mobile-game-onboarding/) — progressive boost introduction, context-sensitive tooltips (MEDIUM confidence)
- [LottieFiles confetti animations](https://lottiefiles.com/30112-level-complete-confetti-effect) — Flutter Lottie vs `confetti` package tradeoffs (LOW confidence — implementation options only)
- MineCrawler codebase analysis (`achievements_local_datasource.dart`, `biome_config.dart`, `biome_cleared_overlay.dart`, `power_up.dart`) — direct observation (HIGH confidence)

---

*Feature research for: MineCrawler v1.1.0 — mobile minesweeper-exploration game polish milestone*
*Researched: 2026-03-24*
