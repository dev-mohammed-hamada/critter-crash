# PLAN.md — Critter Crash Development Roadmap

> **Project:** Critter Crash: Bounce, Pop & Rescue!
> **Engine:** Godot 4.3+ · GDScript
> **Platform:** Android (Google Play)
> **Target:** Children aged 5–14 and families
> **Methodology:** Spec-Driven Development ([Spec Kit](https://github.com/github/spec-kit))

---

## Overview

This plan breaks the full Critter Crash MVP into **12 sequential phases**. Each phase maps to a single Spec Kit feature branch (`001-…`, `002-…`, etc.) and follows the standard workflow:

```
/speckit.specify → /speckit.clarify → /speckit.plan → /speckit.tasks → /speckit.implement
```

Estimated total effort: **12–13 weeks** (solo developer).

---

## Dependency Graph

```
P1 ──→ P2 ──→ P3 ──→ P4 ──┬──→ P5
							├──→ P6 ──┐
							│         ├──→ P7 ──┬──→ P9
							│         │         └──→ P8 ──→ P11
							└──→ P10  │
									  │
						All phases ──→ P12
```

---

## Phase Summary

| #   | Branch                     | Feature                                  | Depends On | Est.   |
| --- | -------------------------- | ---------------------------------------- | ---------- | ------ |
| 1   | `001-core-physics-engine`  | Slingshot, ball physics, brick breaking  | —          | 1 wk   |
| 2   | `002-bubble-mechanics`     | Bubble grid, color-matching, chain pops  | P1         | 1 wk   |
| 3   | `003-hybrid-dual-phase`    | Shape-shifting critter, unified board    | P1, P2     | 1 wk   |
| 4   | `004-level-system`         | JSON level format, loader, stars, save   | P3         | 1 wk   |
| 5   | `005-critter-collection`   | 10 critters, abilities, album, unlocks   | P3, P4     | 1 wk   |
| 6   | `006-living-levels`        | Crawlers, breeders, shields, Combo Echo  | P3, P4     | 1.5 wk |
| 7   | `007-world1-candy-caverns` | 20 levels, tutorial, boss battle         | P4, P5, P6 | 1.5 wk |
| 8   | `008-meta-progression`     | World map, coins, streaks, achievements  | P4, P5, P7 | 1 wk   |
| 9   | `009-audio-visual-polish`  | Art, Pip mascot, SFX, adaptive music     | P7         | 1.5 wk |
| 10  | `010-endless-and-daily`    | Endless Flood mode, Daily Challenge mode | P4         | 1 wk   |
| 11  | `011-monetization`         | AdMob, IAP, cosmetic shop, parental gate | P8         | 1 wk   |
| 12  | `012-release-prep`         | COPPA audit, optimization, store assets  | All        | 0.5 wk |

---

## Phase Details

---

### Phase 1 · Core Physics Engine

**Branch:** `001-core-physics-engine`
**Depends on:** —

#### What it delivers

A playable single-screen prototype: slingshot launcher, ball ricochet physics, a grid of bricks with HP, turn-based shot system, and basic win/lose conditions.

#### Spec prompt

```
/speckit.specify

Build the core brick-breaking physics engine for "Critter Crash," a casual mobile game built with Godot 4.x. This phase delivers a single-screen prototype with the following functionality:

SLINGSHOT LAUNCHER:
- A slingshot anchored at the bottom-center of the screen.
- Player drags backward to set angle and power.
- Dotted trajectory prediction line showing the first bounce path (max 3 bounces predicted).
- On release, a ball (placeholder circle sprite) launches upward.
- Touch input only (mobile-first).
- "Tap-to-launch" simplified mode also available: tap anywhere above the slingshot and the ball launches toward the tap point at fixed power.

BALL PHYSICS:
- RigidBody2D with CircleShape2D collider.
- Bounces off left, right, and top walls with realistic ricochet physics.
- Gravity pulls the ball downward. Removed from play when it falls below the bottom boundary; turn ends.
- Velocity capped at a maximum speed to prevent tunneling.
- Emits a signal on each collision with a brick.

BRICKS:
- StaticBody2D nodes arranged in a grid (12 columns × up to 10 rows in the upper 60% of the screen).
- Each brick has HP (1–5). Hit by ball → HP decreases by 1.
- Color or number label reflects remaining HP.
- At 0 HP: destruction animation (scale-to-zero + particles), removed from scene tree.
- Types: Standard (HP 1–5), Unbreakable (infinite HP, gray, acts as wall).

TURN SYSTEM:
- Limited shots per level (counter: "Shots: 8/10").
- Each launch consumes one shot.
- After ball exits screen bottom, next shot begins.
- WIN: all breakable bricks destroyed.
- LOSE: out of shots with bricks remaining.

UI (MINIMAL):
- Shot counter top-left.
- Restart button top-right.
- Win/lose popup with Retry and Next Level buttons.

LEVEL DATA:
- Single hardcoded test level (GDScript dictionary or simple JSON).
- ~30 bricks (HP 1–3), 2 unbreakable bricks, 10 shots.

Does NOT include: bubbles, critter characters, color-matching, menus, sound, saving, or progression.
```

#### Plan prompt

```
/speckit.plan

Godot 4.3+ with GDScript. Targets Android but tested on desktop during development.

ARCHITECTURE:
- Main scene: "GameBoard.tscn" — contains slingshot, ball spawn point, brick grid, wall boundaries.
- "Slingshot.tscn" — own scene with script for drag input, trajectory rendering (Line2D + RayCast2D), ball spawning.
- "Ball.tscn" — RigidBody2D with velocity capping and collision signal emission.
- "Brick.tscn" — StaticBody2D, exported HP var, visual update method, take_damage() function.
- Trajectory prediction via Line2D + raycasting to simulate bounce path.
- Level data: JSON at "res://data/levels/test_level.json". Schema: { "shots": 10, "bricks": [{"col": 0, "row": 0, "hp": 2, "type": "standard"}, ...] }.
- LevelLoader script reads JSON and instantiates bricks.
- GameManager autoload: enum state machine (AIMING, BALL_IN_FLIGHT, TURN_OVER, WIN, LOSE).

TESTING (GUT):
- Brick takes damage correctly, freed at 0 HP.
- Unbreakable brick does not take damage.
- Shot counter decrements.
- Win triggers when all breakable bricks gone.
- Lose triggers when shots exhausted.

PERFORMANCE:
- Single ball instance reused per shot.
- Brick destruction: GPUParticles2D, max 20 particles per brick.
```

#### Acceptance criteria

- [ ] Drag-aim and launch ball from slingshot
- [ ] Trajectory prediction shows first bounce
- [ ] Ball bounces off walls and bricks correctly
- [ ] Bricks display HP and decrement on hit
- [ ] Destruction animation plays, brick removed at 0 HP
- [ ] Unbreakable bricks immune to damage
- [ ] Win condition on all breakable bricks destroyed
- [ ] Lose condition on shots exhausted
- [ ] Shot counter updates correctly
- [ ] Restart button reloads the level
- [ ] All GUT tests pass

---

### Phase 2 · Bubble Mechanics

**Branch:** `002-bubble-mechanics`
**Depends on:** Phase 1

#### What it delivers

A standalone bubble test screen with hex-grid layout, color-matching, chain-pop reactions, orphan detection, and falling-bubble physics. Not yet integrated with bricks.

#### Spec prompt

```
/speckit.specify

Build the bubble-shooter mechanics for "Critter Crash." This phase creates a standalone bubble test screen separate from the brick-breaking board in Phase 1. Integration happens in Phase 3.

BUBBLE GRID:
- Hex-offset grid in the upper screen (12 columns, up to 14 rows).
- Each bubble is a circular Area2D with a color property (6 colors: Red, Blue, Green, Yellow, Purple, Orange).
- Odd rows shifted right by half a bubble width.
- Launched bubbles snap to the nearest valid empty grid cell on collision with an existing bubble or the ceiling.

BUBBLE LAUNCHING:
- Same slingshot mechanic from Phase 1 but bubble travels in a straight line (no gravity).
- Bounces off left/right walls, sticks on contact with another bubble or ceiling.
- Next bubble shown in slingshot; "next up" preview beside it.

COLOR MATCHING & POPPING:
- On snap, if 3+ same-colored bubbles are connected (adjacent in hex grid), all pop simultaneously.
- Animation: scale up, flash white, burst into colored particles.
- After popping, orphaned bubbles (no longer connected to ceiling) detach and fall.

FALLING BUBBLES:
- Transition from static grid to falling RigidBody2D (or Tween).
- Destroyed on exiting screen bottom.
- Earn bonus points.

SCORING:
- Popped bubble = 10 pts. Falling orphan = 20 pts.
- Chain multiplier: ×2, ×3, etc. for cascading reactions.

WIN/LOSE:
- WIN: all bubbles cleared.
- LOSE: any bubble reaches danger line (80% down screen).
- Grid starts with ~60 randomized bubbles across 5 rows.

Does NOT include: brick-bubble interaction, critters, living bricks, power-ups, sound, or progression.
```

#### Plan prompt

```
/speckit.plan

Godot 4.3+ and GDScript, extending Phase 1 project.

ARCHITECTURE:
- "BubbleTestBoard.tscn" — standalone test scene, separate from GameBoard.tscn.
- "Bubble.tscn" — Area2D with Sprite2D, CollisionShape2D (circle), script with: color (enum), grid_position (Vector2i), is_attached (bool).
- "BubbleGrid.gd" — manages hex grid as Dictionary[Vector2i, Bubble]. Handles: coordinate conversion (grid ↔ world), snapping, flood-fill for color clusters, connectivity check for orphans, removal/falling.
- "BubbleLauncher.gd" — mirrors Slingshot but straight-line trajectory (no gravity). RayCast2D for wall-bounce preview.
- Falling bubbles: Tween animation downward + queue_free() on screen exit.
- ScoreManager as local node (not autoload per constitution).

TESTING (GUT):
- Hex grid coordinate conversion correct.
- Snapping places bubble in nearest empty cell.
- Flood-fill identifies clusters of 3+.
- Orphan detection finds disconnected groups.
- Scoring: 10 per pop, 20 per orphan, multiplier on chain.

PERFORMANCE:
- Max 168 bubbles (12×14). Direct instantiation fine at this scale.
- GPUParticles2D for pop effects, max 15 particles per bubble, one-shot.
```

#### Acceptance criteria

- [ ] Hex-offset bubble grid renders correctly
- [ ] Aim and launch colored bubble from slingshot
- [ ] Bubble bounces off walls and sticks to grid
- [ ] Color-match clusters of 3+ pop with animation
- [ ] Orphaned bubbles detach and fall
- [ ] Score tracks pops, orphans, and chain multipliers
- [ ] Win on all bubbles cleared
- [ ] Lose on bubbles crossing danger line
- [ ] All GUT tests pass

---

### Phase 3 · Hybrid Dual-Phase System

**Branch:** `003-hybrid-dual-phase`
**Depends on:** Phases 1, 2

#### What it delivers

The signature mechanic — bricks and bubbles coexist on one board. The critter projectile shape-shifts between ball mode (vs. bricks) and blob mode (vs. bubbles). Cross-system chain reactions connect both systems. Cages and rescue mechanic introduced.

#### Spec prompt

```
/speckit.specify

Build the hybrid dual-phase system that merges brick-breaking (Phase 1) and bubble-popping (Phase 2) into a single unified game board.

UNIFIED GAME BOARD:
- "HybridBoard.tscn" replaces separate test scenes.
- Bricks and bubbles coexist. Bricks in lower-mid section (rows 5–10), bubbles in upper section (rows 0–5). Some levels may interleave.

SHAPE-SHIFTING CRITTER PROJECTILE:
- Replaces the plain ball. Placeholder sprite: circle with eyes.
- TWO automatic physics modes:
  - BALL MODE (vs. bricks): RigidBody2D with bounce physics.
  - BLOB MODE (vs. bubbles): sticks to grid, triggers color-matching.
- Mode switch: Area2D "detection zone" around critter. Overlap with bubble → BLOB MODE. Otherwise → BALL MODE.
- Critter has a COLOR property (random per launch, shown in slingshot). Relevant only for blob mode.
- Visual feedback: ball mode = hard/outlined/bouncy. Blob mode = soft/gooey/wobble.

CROSS-SYSTEM CHAIN REACTIONS:
- Popped orphan bubbles fall and deal 1 damage to the first brick they hit.
- Destroyed bricks emit debris (max 3 particles) that travel upward and pop 1 random bubble each on contact.
- Feedback loop: brick destruction → debris → bubble pops → orphan falls → brick damage.

CAGED CRITTERS (RESCUE):
- "Cage" nodes on the grid hold trapped critters.
- Freed when all directly adjacent bricks/bubbles (4-directional) are cleared.
- Celebration animation on rescue.
- WIN: all cages freed. LOSE: out of shots with cages remaining.

TEST LEVEL:
- ~15 bricks (HP 1–3), ~30 bubbles, 2 cages, 12 shots.

Does NOT include: living bricks, Combo Echo, critter abilities, real art, sound, or progression.
```

#### Plan prompt

```
/speckit.plan

Godot 4.3+ and GDScript, extending Phases 1–2.

ARCHITECTURE:
- "HybridBoard.tscn" — unified board with: Slingshot, CritterSpawnPoint, BrickGridArea, BubbleGridArea, WallBoundaries, CageContainer, HUD.
- "Critter.tscn" — replaces Ball.tscn. CharacterBody2D or RigidBody2D with two CollisionShape2D children (toggle enabled/disabled per mode). Outer Area2D child for bubble detection.
- "Critter.gd" — state machine: BALL_MODE, BLOB_MODE. On Area2D overlap with Bubble → switch to BLOB_MODE.
- "Cage.tscn" — StaticBody2D. Script checks adjacent cells on brick/bubble removal. All adjacent clear → emit "critter_freed" signal.
- Cross-system: BubbleGrid emits "bubbles_fell" signal. HybridBoard spawns FallingBubbleDamager Area2D nodes that damage bricks. Brick emits "brick_destroyed" signal; HybridBoard spawns DebrisParticle nodes that pop bubbles.
- GameManager: new PLAYING_HYBRID state. Win listens for all Cage "critter_freed" signals.

TESTING (GUT):
- Critter mode switches on bubble proximity.
- Falling bubbles damage bricks.
- Brick debris pops bubbles.
- Cage frees when adjacent obstacles cleared.
- Win on all cages freed. Lose on shots exhausted.
```

#### Acceptance criteria

- [ ] Bricks and bubbles render on same board
- [ ] Critter switches between ball/blob mode on contact
- [ ] Ball mode: ricochet off bricks and walls
- [ ] Blob mode: stick to grid, trigger color-matching
- [ ] Falling orphan bubbles damage bricks
- [ ] Brick debris pops bubbles above
- [ ] Cages free when adjacent obstacles cleared
- [ ] Win/lose conditions work with rescue mechanic
- [ ] All GUT tests pass

---

### Phase 4 · Level System & Data Pipeline

**Branch:** `004-level-system`
**Depends on:** Phase 3

#### What it delivers

JSON level format, dynamic level loader, 1–3 star rating, level select screen, and persistent save system.

#### Spec prompt

```
/speckit.specify

Build the level data system for "Critter Crash."

LEVEL DATA FORMAT:
- JSON files at "res://data/levels/world_XX/level_XXX.json".
- Schema: { "id": "w01_l001", "world": 1, "name": "Sugar Start", "shots": 10, "star_thresholds": [1, 5, 8], "bricks": [...], "bubbles": [...], "cages": [...], "obstacles": [...] }.
- "star_thresholds" = remaining shots needed for 1, 2, 3 stars.
- Brick entries: { "col": int, "row": int, "hp": int, "type": "standard"|"unbreakable" }.
- Bubble entries: { "col": int, "row": int, "color": "red"|"blue"|"green"|"yellow"|"purple"|"orange" }.
- Cage entries: { "col": int, "row": int }.
- Obstacle entries: { "col": int, "row": int, "type": "wall"|"rail"|"gravity_well" }.

LEVEL LOADER:
- Reads JSON, populates HybridBoard. Validates schema, logs errors, skips invalid entries.
- LevelManager (extend GameManager or new): tracks current_world, current_level, unlocked levels, star counts.

STAR RATING:
- Calculated after win based on remaining shots vs. thresholds.
- Results screen: animated stars, score, Retry/Next Level buttons.

LEVEL SELECT SCREEN:
- Scrollable grid of level buttons (number, stars 0–3, lock icon).
- Sequential unlock: completing N unlocks N+1.

SAVE SYSTEM:
- SaveManager autoload: "user://save_data.json".
- Stores: unlocked levels, star ratings, total stars.
- Saves after level completion. Loads on startup.

CONTENT:
- 5 test levels (w01_l001–w01_l005) with increasing difficulty.

Does NOT include: world map, critters, coins, achievements, or visual polish.
```

#### Plan prompt

```
/speckit.plan

Godot 4.3+ and GDScript.

ARCHITECTURE:
- "LevelLoader.gd" — reads JSON via FileAccess + JSON.parse_string(). Returns LevelData instance.
- "LevelData.gd" — Resource or RefCounted class with typed properties.
- SaveManager autoload: ConfigFile or raw JSON via FileAccess. Path: "user://save_data.json". Methods: save_level_result(), get_level_stars(), is_level_unlocked(), get_total_stars().
- "LevelSelect.tscn" — Control with GridContainer of LevelButton instances. LevelButton.tscn: Label, star icons, lock overlay.
- "ResultsScreen.tscn" — popup with Tween star animations (scale 0→1.2→1.0, 0.3s delay per star), score, buttons.
- Navigation: MainMenu → LevelSelect → HybridBoard → ResultsScreen → LevelSelect.

TESTING (GUT):
- LevelLoader parses valid JSON correctly.
- Handles malformed JSON gracefully.
- Star calculation correct for various remaining-shot counts.
- SaveManager round-trips data.
- Sequential unlock logic correct.
```

#### Acceptance criteria

- [ ] Levels load from JSON and render correctly
- [ ] Star rating calculates from remaining shots
- [ ] Results screen shows animated stars
- [ ] Level select shows grid with stars and locks
- [ ] Save data persists across restarts
- [ ] 5 test levels playable in sequence
- [ ] Invalid JSON handled without crashes
- [ ] All GUT tests pass

---

### Phase 5 · Critter Collection & Abilities

**Branch:** `005-critter-collection`
**Depends on:** Phases 3, 4

#### What it delivers

10 playable critters with unique abilities, unlock-via-rescue, pre-level selection screen, and a collection album.

#### Spec prompt

```
/speckit.specify

Build the critter collection and ability system for "Critter Crash."

CRITTER ROSTER (10 for MVP):
1. Pip (Green) — STARTER. "Lucky Bounce": first wall bounce redirects slightly toward nearest brick.
2. Blaze (Red) — "Fireball": on 3rd consecutive brick hit, deals 2 damage for remaining hits.
3. Splash (Blue) — "Tidal Pop": bubble matches extend to 1 extra adjacent bubble of any color.
4. Sunny (Yellow) — "Glow Burst": 2-match bubble pops allowed (instead of requiring 3).
5. Flora (Purple) — "Vine Grip": falling orphan bubbles deal 2 brick damage instead of 1.
6. Rocky (Orange) — "Earthquake": hitting an unbreakable brick damages all bricks in that row by 1.
7. Breeze (Cyan) — "Updraft": brick debris pops up to 5 bubbles instead of 3.
8. Nibble (Pink) — "Nibble Chain": at 5+ brick chain in one shot, next shot launches 2 critters.
9. Shade (Gray) — "Shadow Pass": passes through first unbreakable brick (one pass per shot).
10. Shimmer (Rainbow) — "Wild Color": blob mode acts as wildcard, matches any color.

UNLOCK: Pip starts unlocked. Others locked in cages at specific levels. First rescue = permanent unlock. Level JSON gains optional "cage_critter" field.

SELECTION: Before each level, player picks an unlocked critter. Determines projectile appearance and ability. Color affinity sets blob-mode bubble color.

ALBUM: Collection screen from main menu. Grid: unlocked = vibrant, locked = silhouette. Tap for name, ability, Select button.

Does NOT include: skins, cosmetic shop, real art, or animations beyond placeholders.
```

#### Plan prompt

```
/speckit.plan

Godot 4.3+ and GDScript.

ARCHITECTURE:
- "CritterData.gd" — Resource: id, name, color, ability_id, is_unlocked. Registry at "res://data/critters/critter_registry.json".
- "CritterAbility.gd" — base class, virtual apply(critter, context). Subclasses per ability (FireballAbility.gd, TidalPopAbility.gd, etc.). Attached to Critter node on selection.
- Critter.tscn updated: loads selected critter visual, attaches ability script as child.
- SaveManager extended: unlocked_critters array, selected_critter_id.
- LevelData extended: cage entries include optional "cage_critter" field.
- "CritterSelectScreen.tscn" — horizontal scroll of unlocked critter portraits. Tap to select, Play to start.
- "CritterAlbum.tscn" — GridContainer of CritterCard nodes: portrait, name, ability text, lock state.

TESTING (GUT):
- Each ability triggers under correct condition.
- Unlock persists in save data.
- Selection carries through to gameplay.
- Locked critters cannot be selected.
```

#### Acceptance criteria

- [ ] 10 critters defined with unique abilities
- [ ] Pip unlocked by default, others locked
- [ ] Rescuing a caged critter unlocks it permanently
- [ ] Pre-level critter selection functional
- [ ] Selected critter's ability works in gameplay
- [ ] Album displays all critters with lock/unlock states
- [ ] Unlock persists across restarts
- [ ] All GUT tests pass

---

### Phase 6 · Living Levels & Combo Echo

**Branch:** `006-living-levels`
**Depends on:** Phases 3, 4

#### What it delivers

Dynamic brick/bubble types that change the board between turns, plus the Combo Echo slow-motion tactical mechanic.

#### Spec prompt

```
/speckit.specify

Build "Living Levels" and "Combo Echo" for "Critter Crash."

LIVING TYPES:
1. Crawler Brick — Moves 1 cell along a predefined rail after each turn. Loops back and forth. Rail defined in JSON as position array.
2. Bubble Breeder — Spawns a same-color bubble in a random adjacent empty cell every 3 turns. Max 3 spawns, then becomes normal.
3. Shield Brick — Rotating 90° shield arc. Rotates 90° clockwise per turn. Shielded side = 0 damage. Unshielded = normal.
4. Mimic Bubble — Appears as one color, reveals true color on first contact. Disrupts planned chains.
5. Gravity Brick — Pulls critter when within 2 cells. Bends trajectory. Standard HP.

TURN UPDATES:
- After shot resolves, "turn_end" signal fires. All living entities update simultaneously with 0.3s animation. Player sees board shift before next shot.

COMBO ECHO:
- Triggers on 5+ bubbles popped OR 8+ bricks destroyed in one shot.
- 2-second slow-motion: screen dims, shimmer particles, "ECHO!" text.
- During Echo, player taps to place a "Phantom Bounce Point" — invisible wall (~1 cell wide) that persists for next shot only.
- Shown as glowing translucent line. Consumed after one critter bounce. 1 per Echo.

LEVEL DATA: New types: "crawler" (+ "rail"), "breeder", "shield", "mimic" (+ "true_color"), "gravity". 3 test levels.

Does NOT include: boss battles, visual polish, sound, or multiplayer.
```

#### Plan prompt

```
/speckit.plan

Godot 4.3+ and GDScript.

ARCHITECTURE:
- Subtypes: CrawlerBrick.tscn (rail movement), ShieldBrick.tscn (rotating Area2D shield), GravityBrick.tscn (Area2D pull zone).
- BreederBubble.gd (spawn_count, spawn_timer), MimicBubble.gd (displayed_color, true_color, reveal on contact).
- "TurnManager.gd" — on HybridBoard. Emits "turn_ended". Living entities connect. Orchestrates: wait for resolution → emit → 0.3s animation → enable next shot.
- "ComboTracker.gd" — tracks pops + bricks per shot. Threshold met → triggers ComboEcho.
- "ComboEcho.gd" — sets Engine.time_scale = 0.3, shows overlay, waits for tap, creates PhantomBouncePoint, restores time_scale.
- "PhantomBouncePoint.tscn" — StaticBody2D, RectangleShape2D, Line2D with glow. Self-destructs after one critter collision.
- GravityBrick: Area2D child applies force toward brick while critter in range.

TESTING (GUT):
- Crawler moves correctly and loops.
- Breeder spawns every 3 turns, stops at 3.
- Shield blocks from shielded side.
- Mimic reveals on contact.
- Gravity deflects critter.
- Combo Echo triggers at thresholds.
- Phantom Bounce Point works then disappears.
```

#### Acceptance criteria

- [ ] All 5 living types function correctly
- [ ] Living elements animate after each turn
- [ ] Combo Echo activates at 5+ pops or 8+ bricks
- [ ] Slow-motion and phantom bounce point work
- [ ] Phantom point disappears after one use
- [ ] 3 test levels demonstrate living mechanics
- [ ] All GUT tests pass

---

### Phase 7 · World 1: Candy Caverns

**Branch:** `007-world1-candy-caverns`
**Depends on:** Phases 4, 5, 6

#### What it delivers

20 playable levels: tutorial sequence (L1–10), challenge levels (L11–19), and the Candy Golem boss battle (L20). Critter unlocks for Blaze and Splash. Hint system for onboarding.

#### Spec prompt

```
/speckit.specify

Build World 1: Candy Caverns — 20 levels serving as tutorial and first content world.

TUTORIAL (Levels 1–10):
- L1: Bricks only, 5 bricks HP 1, 5 shots. Teaches aiming.
- L2: Bricks only, 10 bricks HP 1–2, 8 shots. Teaches ricochet.
- L3: Bubbles only, 20 bubbles, 8 shots. Teaches color-matching.
- L4: Bubbles only, 30 bubbles with orphan setup. Teaches chains.
- L5: Hybrid board, 8 bricks + 15 bubbles + 1 cage, 10 shots. First rescue.
- L6: Hybrid with falling-bubble-damages-brick chain. 1 cage.
- L7: Introduces Crawler Brick. 1 cage.
- L8: Introduces Breeder Bubble. 1 cage.
- L9: Introduces Shield Brick. 2 cages.
- L10: All mechanics combined. 2 cages. Blaze unlocked here.

CHALLENGE (Levels 11–19):
- Increasing difficulty, all elements mixed. 2–3 cages each.
- L13: introduces Mimic Bubbles. L15: unlocks Splash. L16: introduces Gravity Bricks.

BOSS (Level 20 — Candy Golem):
- 3×3 HP-5 brick body, 2 HP-3 arms, bubble shield ring.
- Every 2 turns: alternates spawning brick row at bottom / shooting 3 random bubbles at ceiling.
- Core brick (center) only damageable after surrounding bricks + shield cleared. 5 hits to destroy.
- Defeat → celebration, unlocks World 2 stub, awards placeholder rare cosmetic.

TUTORIAL HINTS:
- Levels 1–5: non-intrusive overlays (animated hand icon + text).
- Defined in level JSON: "hints": [{ "trigger": "level_start", "text": "Drag the slingshot!", "position": "center" }].
- Dismissible. Only shown on first playthrough.

THEME: Warm-toned cave background, candy-stripe brick patterns (placeholder art OK).

Does NOT include: real audio, polished art, world map, monetization, or other modes.
```

#### Plan prompt

```
/speckit.plan

Godot 4.3+ and GDScript.

ARCHITECTURE:
- 20 JSON files at "res://data/levels/world_01/".
- "BossLevel.tscn" — extends HybridBoard. BossController.gd: manages phases, HP, per-turn actions, weak point exposure.
- Boss brick group: Node2D parent with 9 bricks in 3×3. Center flagged "is_core": true, 5 HP, invulnerable until surrounding cleared.
- BossController: subscribes to turn_ended, fires action every 2nd turn (alternating brick_spawn / bubble_shoot).
- "HintSystem.gd" — UI overlay. Reads "hints" from JSON. Shows on trigger, dismissed on tap. Tracks shown hints in SaveManager.
- LevelSelect updated for World 1 levels.

TESTING (GUT):
- All 20 levels load and are completable.
- Boss: actions fire every 2 turns, core invulnerable until surround cleared, defeat triggers win.
- Hints show once, don't repeat.
- Critter unlocks persist.
```

#### Acceptance criteria

- [ ] 20 levels playable with escalating difficulty
- [ ] Tutorial hints display on first play (L1–5)
- [ ] Boss battle has multi-phase mechanics
- [ ] Boss core only vulnerable after clearing surround
- [ ] Victory screen and World 2 stub unlock on boss defeat
- [ ] Blaze (L10) and Splash (L15) unlock correctly
- [ ] Star thresholds appropriate per level
- [ ] All GUT tests pass

---

### Phase 8 · Meta-Progression & Economy

**Branch:** `008-meta-progression`
**Depends on:** Phases 4, 5, 7

#### What it delivers

World map, coin economy, daily login streak (forgiving), weekly missions, 20 achievement badges, and player profile.

#### Spec prompt

```
/speckit.specify

Build meta-progression for "Critter Crash."

WORLD MAP: Horizontal scrollable map with world nodes (islands). World 1 accessible, others locked (show star requirement). Each node: name, thumbnail, star count, lock state. Tap → LevelSelect.

COINS: Soft currency. Earn: level completion (50 base + 20 per star), daily login, missions, achievements. Spend: cosmetic shop (Phase 11). Balance shown on all menu screens.

DAILY LOGIN STREAK (7-day cycle):
- D1: 50 coins → D2: 100 → D3: sticker (placeholder) → D4: 200 → D5: rare skin (placeholder) → D6: 300 → D7: legendary egg (random cosmetic from known pool, NOT lootbox).
- Missing a day reduces streak by 1 (not full reset). Forgiving for children.
- Popup on game start showing 7-day calendar with today highlighted.

WEEKLY MISSIONS: 5 missions, refresh Monday 00:00 UTC. Types: "Pop X bubbles," "Destroy X bricks," "Complete X levels," "Earn X stars," "Rescue X critters." Each rewards 50–200 coins. All 5 done → Weekly Chest (500 coins + known cosmetic).

ACHIEVEMENTS (20): Examples: "First Rescue," "Combo King" (10 Echoes), "Brick Buster" (1000 bricks), "Bubble Master" (500 bubbles), "Perfect Shot" (3-star first try), "World Champion" (complete W1), "Collector" (5 critters). Each awards coins + badge.

PROFILE: Player name (default "Player"), total stars, coins, badges grid.

Does NOT include: cosmetic shop, IAP, multiplayer, or additional worlds.
```

#### Plan prompt

```
/speckit.plan

Godot 4.3+ and GDScript.

ARCHITECTURE:
- "WorldMap.tscn" — Control with scrollable HBoxContainer of WorldNode instances.
- "DailyLoginPopup.tscn" — shown if current date ≠ last login date. 7-day reward row, Claim button.
- "WeeklyMissions.tscn" — panel with 5 ProgressBar missions. MissionManager.gd listens for gameplay signals, increments counters. Reset checks DateTime vs saved timestamp.
- "AchievementManager.gd" — listens for cumulative stats. Definitions in "res://data/achievements.json". Toast notification on unlock.
- "PlayerProfile.tscn" — name, stats, badge grid.
- SaveManager extended: coins, login_streak, last_login_date, mission_progress, mission_reset_date, achievement_unlocked, cumulative_stats (bricks_destroyed, bubbles_popped, critters_rescued, levels_completed, combo_echoes_triggered, etc.).

TESTING (GUT):
- Streak increments, reduces by 1 on miss, caps at 7.
- Coins update on level completion.
- Missions track and reset correctly.
- Achievements unlock at thresholds.
- Save/load round-trips all data.
```

#### Acceptance criteria

- [ ] World map with W1 unlocked, others locked
- [ ] Coin balance updates across all menus
- [ ] Daily login streak and rewards correct
- [ ] Missing day reduces streak by 1 (not reset)
- [ ] Weekly missions track in real-time
- [ ] Treasure chest awarded on all 5 missions complete
- [ ] 20 achievements unlock correctly with toast notification
- [ ] Player profile displays stats and badges
- [ ] All data persists via SaveManager
- [ ] All GUT tests pass

---

### Phase 9 · Audio-Visual Polish

**Branch:** `009-audio-visual-polish`
**Depends on:** Phase 7

#### What it delivers

Pip mascot with animations, themed art for Candy Caverns, complete SFX suite, adaptive two-layer music, and juice effects (screen shake, squash-stretch, haptics).

#### Spec prompt

```
/speckit.specify

Build the audio-visual polish layer for "Critter Crash."

ART: Bright rounded 2D cartoon, soft edges, saturated colors. Pip mascot: round, green, big eyes, stub limbs, goofy grin. 4 states: Idle (bounce), Aiming (lean back), Celebrate (spin), Sad (droop). Sprite sheets via AnimationPlayer. Each of 10 critters gets unique face sprite. Candy Caverns: candy-block bricks, chocolate unbreakables, glossy bubbles, 3-layer parallax background. Rounded UI buttons, playful sans-serif font (Fredoka One or similar).

SFX: Slingshot pull (creak), launch (FWIP), brick hit (thwack, pitch rises on combos), brick destroy (crunch + glass), bubble pop (bloop-POP, chain = ascending scale), rescue (fanfare + cheer), Combo Echo (rumble + shimmer), star (ascending chimes), fail (sympathetic trombone), button (click), coin (clink).

MUSIC: Menu: ukulele-led, upbeat, 30–60s loop. Candy Caverns: music-box tones, light percussion, two layers (calm during aim, energetic during action) crossfading on game state. Boss: faster tempo + bass. Victory: 5s jingle. All seamless loops.

JUICE: Screen shake on big combos. Squash-stretch on launch/impact. 8–12 debris particles per brick, 6–10 droplets per bubble (GPUParticles2D). Haptic feedback: 20ms brick hit, 30ms pop, 50ms combo.

Does NOT include: additional worlds, new mechanics, multiplayer, or monetization UI.
```

#### Plan prompt

```
/speckit.plan

Godot 4.3+ and GDScript.

ARCHITECTURE:
- AudioManager autoload: play_sfx(name), play_music(track), set_music_layer(layer). Pooled AudioStreamPlayers (4–6 for SFX, 2 for music crossfade). All audio .ogg.
- Assets organized: "res://assets/sprites/{critters,bricks,bubbles,ui}/", "res://assets/audio/{sfx,music}/".
- ParallaxBackground with 3 ParallaxLayer children.
- "JuiceManager.gd" — static methods: screen_shake(intensity, duration), slow_motion(scale, duration), spawn_particles(pos, type).
- Haptic via Input.vibrate_handheld(ms).
- AnimationPlayer on critter scenes for state animations.
- Import .ttf font, set as global theme.

TESTING: Manual focus — verify SFX play without clipping, music layers crossfade, particles within budget, 60 FPS on test device.
```

#### Acceptance criteria

- [ ] Pip mascot renders with 4 animation states
- [ ] 10 critters have unique visuals
- [ ] Candy Caverns themed bricks, bubbles, background
- [ ] All SFX play correctly without clipping
- [ ] Music layers crossfade on game state
- [ ] Screen shake, squash-stretch, particles fire on combos
- [ ] Haptic feedback on mobile
- [ ] Themed UI with rounded buttons and playful font
- [ ] 60 FPS on mid-range Android device

---

### Phase 10 · Endless Flood & Daily Challenge

**Branch:** `010-endless-and-daily`
**Depends on:** Phase 4

#### What it delivers

Two additional game modes: Endless Flood (infinite survival with rising rows and power-ups) and Daily Critter Challenge (one deterministic level per day, one attempt).

#### Spec prompt

```
/speckit.specify

Build Endless Flood and Daily Critter Challenge modes for "Critter Crash."

ENDLESS FLOOD:
- Infinite vertically-scrolling board. New row of random bricks/bubbles rises from bottom every 3 seconds. Rows shift up.
- Speed increases 10% every 60 seconds.
- Unlimited shots, no turn-based pacing — fire as fast as you can aim.
- Combos slow flood (1s pause per 3+ combo).
- Game ends when any element reaches ceiling.
- Score: 10 per brick, 10 per pop, 20 per orphan, combo multipliers.
- High score saved locally.
- Power-ups spawn at top every 30s: "Clear Row" (destroys one row), "Slow Down" (halves speed 10s), "Multi-Shot" (next shot = 3 critters in spread).

DAILY CHALLENGE:
- One level per day, deterministic from date seed (year×10000 + month×100 + day).
- Seeded RNG generates: 20–40 bricks, 20–40 bubbles, 2–3 cages, 10 shots.
- 1 attempt per day. Retry via rewarded ad placeholder (1 max).
- Score = (stars × 1000) + (remaining shots × 100) + combo bonuses.
- History screen: last 30 days of scores.

MODE SELECTION: Main menu gains mode selector: Rescue Quest, Endless Flood, Daily Challenge.

Does NOT include: online leaderboards, multiplayer, or additional content.
```

#### Plan prompt

```
/speckit.plan

Godot 4.3+ and GDScript.

ARCHITECTURE:
- "EndlessFloodBoard.tscn" — no turn system. Timer (3s) adds rows. FloodController.gd: random row gen (~60% bricks, ~40% bubbles), row shifting (Tween), speed escalation (Timer.wait_time *= 0.9 every 60s), ceiling detection.
- "PowerUpSpawner.gd" — spawns Area2D PowerUp every 30s at random top position. On critter collision → emit signal. ClearRow destroys row, SlowDown halves timer, MultiShot sets slingshot flag for 3-fan spread.
- "DailyChallengeBoard.tscn" — standard HybridBoard with seeded generation. "DailyLevelGenerator.gd": takes date seed, creates RandomNumberGenerator, produces deterministic LevelData.
- SaveManager extended: endless_high_score, daily_challenge_history (Dictionary: date → { score, stars }).
- "ModeSelect.tscn" — 3 mode cards on main menu.

TESTING (GUT):
- Rows generate and shift correctly. Ceiling ends game.
- Speed escalation works. Power-ups apply effects.
- Daily generator: same date → same output. Different date → different.
- Daily attempt tracking prevents replays.
```

#### Acceptance criteria

- [ ] Endless Flood plays with continuous rising rows
- [ ] Speed increases over time
- [ ] Power-ups spawn and function (Clear Row, Slow Down, Multi-Shot)
- [ ] High score saves for Endless mode
- [ ] Daily Challenge identical for same date
- [ ] Daily limited to 1 attempt + 1 retry
- [ ] Score history tracks last 30 days
- [ ] Mode selector navigates to all 3 modes
- [ ] All GUT tests pass

---

### Phase 11 · Monetization & Store Integration

**Branch:** `011-monetization`
**Depends on:** Phase 8

#### What it delivers

Parental gate, AdMob rewarded video ads, banner ads, ad-free premium IAP, and a coin-based cosmetic shop (15 items).

#### Spec prompt

```
/speckit.specify

Build monetization for "Critter Crash." COPPA-compliant, child-safe, no pay-to-win.

PARENTAL GATE: Math problem popup (two-digit multiplication/addition) before any purchase or ad action. Number keypad input. Correct = proceed. Wrong = dismiss. 5-minute bypass after correct answer.

REWARDED ADS (Google AdMob, all optional):
- Lose screen: "Watch ad for +3 shots."
- Daily challenge: "Watch ad for 1 retry."
- Main menu: "Watch ad for 50 coins" (max 5/day total).
- Clearly labeled, intentional tap required.
- Small banner ad (320×50) on menu screens only, never during gameplay.

AD-FREE PREMIUM ($3.99 one-time IAP):
- Removes all ads. Awards "Premium Pip" golden skin.
- Google Play Billing. Receipt validation (local for MVP).
- "Remove Ads" button in Settings, not aggressively promoted.

COSMETIC SHOP:
- Categories: Critter Skins, Slingshot Skins, Trail Effects.
- 15 items, all purchasable with coins only (no real-money cosmetics in MVP).
- Examples: "Pirate Pip" (500 coins), "Rainbow Slingshot" (300), "Sparkle Trail" (200).
- Equipped cosmetics visible in gameplay.

No real-money randomized loot anywhere.
```

#### Plan prompt

```
/speckit.plan

Godot 4.3+ and GDScript.

ARCHITECTURE:
- "ParentalGate.tscn" — modal with Label (problem), number keypad GridContainer, answer display. Generates random numbers + operation. 5-minute bypass timer (in-memory).
- AdMob: godot-admob-plugin. "AdManager.gd" (child of GameManager): show_rewarded_ad(callback), show_banner(), hide_banner(), is_premium(). Daily count in SaveManager.
- IAP: Godot Play Billing plugin. "IAPManager.gd": purchase flow, local receipt check, premium state.
- "CosmeticShop.tscn" — tabs (Skins, Slingshots, Trails). ScrollContainer of ShopItem cards: preview, name, price, Buy/Equipped button.
- "CosmeticData.gd" — Resource: id, name, type, critter_id, price, sprite_path. Definitions: "res://data/cosmetics.json".
- SaveManager extended: owned_cosmetics, equipped_skin, equipped_slingshot, equipped_trail, is_premium, daily_ad_count, daily_ad_date.
- "TrailEffect.tscn" — GPUParticles2D child of Critter during flight.

TESTING (GUT):
- Parental gate: correct accepted, wrong rejected, bypass timer works.
- Ad counter caps at 5/day, resets on new day.
- Cosmetic purchase deducts coins.
- Equipped cosmetics persist.
- Premium flag disables all ads.
```

#### Acceptance criteria

- [ ] Parental gate blocks purchases/ads with math problem
- [ ] Rewarded ads play and deliver rewards
- [ ] Banner ads on menus only, never during gameplay
- [ ] Daily ad cap of 5 enforced
- [ ] Ad-free premium removes all ads + grants golden Pip
- [ ] Cosmetic shop: 15 items, coin-purchasable
- [ ] Equipped cosmetics visible in gameplay
- [ ] No real-money randomized loot
- [ ] All GUT tests pass

---

### Phase 12 · Release Preparation

**Branch:** `012-release-prep`
**Depends on:** All previous phases

#### What it delivers

COPPA audit, performance profiling, store listing assets, signed release build, and full QA pass.

#### Spec prompt

```
/speckit.specify

Prepare "Critter Crash" for Google Play release.

COPPA AUDIT: No personal data collection. AdMob configured with Designed for Families + COPPA flag. No social login, user profiles, or chat. Privacy policy HTML (GitHub Pages). Parental gate on all purchase/ad flows.

PERFORMANCE: Target 60 FPS on mid-range Android (Snapdragon 600, 3GB RAM). Scene tree < 500 nodes. APK < 50 MB. Cold start < 3s. Memory < 200 MB.

STORE ASSETS: Icon 512×512, feature graphic 1024×500, 5–8 screenshots 1080×1920. Short desc (80 chars), full desc (4000 chars). IARC rating (PEGI 3 / Everyone). Designed for Families enrollment.

BUILD: Godot Android export (ARM64). Signed AAB with release keystore. Version 1.0.0. Optional GitHub Actions CI.

QA CHECKLIST: All 20 W1 levels completable. Endless + Daily modes functional. Save persists across restarts/reboots. AdMob + IAP work in sandbox. Offline mode works. Back button correct on all screens. Portrait locked. Notch safe areas.

Does NOT include: new features, content, or multiplayer.
```

#### Plan prompt

```
/speckit.plan

Godot 4.3+ and GDScript. Android release.

ARCHITECTURE:
- Export preset: Android ARM64, release mode, custom template with AdMob/IAP plugins. Keystore credentials as env vars.
- "privacy_policy.html" hosted on GitHub Pages.
- Optional ".github/workflows/build.yml" for CI export.
- Performance report: "performance_report.md" in specs dir.
- Store assets in "marketing/" directory.

TESTING: Full manual QA on 2+ Android devices. All GUT tests pass. Monkey testing (10 min random input). Offline mode verified (airplane mode).
```

#### Acceptance criteria

- [ ] No personal data collection; AdMob child-directed flag set
- [ ] Privacy policy live and linked
- [ ] Parental gate on all monetization flows
- [ ] 60 FPS on mid-range Android
- [ ] APK/AAB under 50 MB
- [ ] Cold start under 3 seconds
- [ ] Store assets created (icon, graphic, screenshots, descriptions)
- [ ] Signed release AAB exported
- [ ] Full QA checklist passed
- [ ] Offline mode works for single-player
- [ ] All GUT tests pass

---

## Post-MVP Roadmap

| Phase | Feature                                            |
| ----- | -------------------------------------------------- |
| 013   | World 2: Jungle Jumble (20 levels + boss)          |
| 014   | Critter Workshop (Stage Builder + Community Board) |
| 015   | PvP: Critter Clash (online 1v1)                    |
| 016   | Co-Op: Buddy Rescue                                |
| 017   | Crews (teams) + weekly crew challenges             |
| 018   | Season Pass system                                 |
| 019   | Worlds 3–6 content expansion                       |
| 020   | iOS port + cross-platform play                     |
