# Tasks: Core Brick-Breaking Physics Engine

**Input**: Design documents from `/specs/001-core-physics-engine/`
**Prerequisites**: plan.md (required), spec.md (required), research.md, data-model.md

**Tests**: Required by Constitution Principle III (Testing Discipline). GUT unit tests for brick damage, state machine, and level loading. Integration test for full game flow.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- Godot project at repository root
- Scenes: `scenes/`
- Scripts: `scripts/`
- Data: `data/levels/`
- UI: `ui/`
- Tests: `tests/unit/`, `tests/integration/`

---

## Phase 1: Setup

**Purpose**: Godot project initialization and directory structure

- [x] T001 Initialize Godot 4.3+ project with `project.godot` configured for portrait orientation (1080×1920), 2D renderer, and touch input at project root
- [x] T002 Create directory structure: `scenes/`, `scripts/autoload/`, `data/levels/`, `ui/`, `tests/unit/`, `tests/integration/`
- [x] T003 Install GUT addon into `addons/gut/` and enable it in Project Settings → Plugins
- [x] T004 Register `scripts/autoload/game_manager.gd` as autoload named `GameManager` in project.godot

**Checkpoint**: Godot project opens, GUT runs (empty), GameManager autoload registered.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

**CRITICAL**: No user story work can begin until this phase is complete

- [x] T005 Implement GameManager state machine in `scripts/autoload/game_manager.gd` with enum GameState {AIMING, BALL_IN_FLIGHT, TURN_OVER, WIN, LOSE}, `set_state()` method, `state_changed` signal, `shots_remaining`/`total_shots`/`breakable_brick_count` fields, and `shots_updated` signal
- [x] T006 [P] Create `scenes/GameBoard.tscn` with Node2D root containing: WallBoundaries (3 StaticBody2D for left, right, top edges with CollisionShape2D), BottomZone (Area2D below screen bottom to detect ball exit), BrickGrid (Node2D container), and placeholder positions for Slingshot and Ball child scenes
- [x] T007 [P] Create test level JSON at `data/levels/test_level.json` with ~30 standard bricks (HP 1–3 across 12 columns × 4 rows), 2 unbreakable bricks, and 10 shots per the schema in research.md
- [x] T008 [P] Implement LevelLoader in `scripts/level_loader.gd` with `load_level(path: String) -> Dictionary` that reads JSON via FileAccess + JSON.parse_string(), validates entries (col 0–11, row 0–9, hp 1–5 or -1, type standard/unbreakable), logs warnings and skips invalid entries, returns parsed level data

**Checkpoint**: Foundation ready — GameBoard scene loads, level JSON parses, GameManager state machine transitions work.

---

## Phase 3: User Story 1 — Aim and Launch a Ball (Priority: P1) MVP

**Goal**: Player can drag the slingshot to aim, see trajectory preview, and launch a ball that bounces off walls with gravity.

**Independent Test**: Load GameBoard with walls only (no bricks). Drag slingshot, see dotted trajectory, release, watch ball bounce and fall.

### Tests for User Story 1

- [x] T009 [P] [US1] Write GUT unit test in `tests/unit/test_ball.gd`: verify ball velocity is clamped to MAX_SPEED (1200.0) when set higher, verify `exited_screen` signal emits when ball position falls below bottom boundary, verify `is_active` toggles correctly on launch/reset

### Implementation for User Story 1

- [x] T010 [P] [US1] Create `scenes/Ball.tscn` as RigidBody2D with CircleShape2D collider, PhysicsMaterial (bounce=1.0, friction=0.0), gravity_scale=1.0, contact_monitor=true, max_contacts_reported=4, continuous_cd=CAST_RAY
- [x] T011 [P] [US1] Implement `scripts/ball.gd` with: MAX_SPEED constant (1200.0), `_integrate_forces()` velocity clamping via `limit_length()`, `is_active` flag, `brick_hit` and `exited_screen` signals, `launch(direction: Vector2, power: float)` method, and `reset(position: Vector2)` method
- [x] T012 [US1] Create `scenes/Slingshot.tscn` as Node2D with: child Line2D (TrajectoryLine) for dotted path rendering with dashed draw material, child RayCast2D (AimRayCast) for trajectory prediction, and a touch-area ColorRect or Area2D for drag detection
- [x] T013 [US1] Implement `scripts/slingshot.gd` with: `_handle_drag()` processing InputEventScreenDrag to calculate aim_direction and aim_power from drag vector, `update_trajectory()` using RayCast2D to simulate up to 3 bounces and render points to Line2D, `launch_ball()` that calls Ball.launch() and emits `ball_launched` signal, input gated by GameManager.current_state == AIMING
- [x] T014 [US1] Wire Ball and Slingshot into `scenes/GameBoard.tscn`: add Ball and Slingshot as child instances, connect BottomZone `body_entered` signal to detect ball exit, connect ball exit to GameManager.set_state(TURN_OVER), connect GameManager state_changed to transition TURN_OVER → AIMING (reset ball position), add 10-second flight timeout Timer that forces TURN_OVER on timeout

**Checkpoint**: Player can drag-aim, see trajectory, launch ball. Ball bounces off walls, falls with gravity, exits bottom, turn cycles back to AIMING.

---

## Phase 4: User Story 2 — Destroy Bricks with the Ball (Priority: P1)

**Goal**: Brick grid loads from JSON, bricks take damage on ball collision, show HP visually, and play destruction animation at 0 HP.

**Independent Test**: Load GameBoard with test level. Launch ball into bricks. Bricks change color on hit, explode with particles at 0 HP. Unbreakable bricks deflect ball.

### Tests for User Story 2

- [x] T015 [P] [US2] Write GUT unit test in `tests/unit/test_brick.gd`: verify standard brick `take_damage(1)` reduces hp by 1, verify brick emits `brick_destroyed` at hp 0, verify `update_visual()` changes color per HP-to-Color mapping, verify unbreakable brick `take_damage()` is no-op (hp stays -1), verify `destroy()` calls `queue_free()` after tween
- [x] T016 [P] [US2] Write GUT unit test in `tests/unit/test_level_loader.gd`: verify `load_level()` returns correct shots count and brick array length for test_level.json, verify invalid entries (col=99, negative hp, bad type) are skipped with warnings, verify missing file returns empty/default data

### Implementation for User Story 2

- [x] T017 [P] [US2] Create `scenes/Brick.tscn` as StaticBody2D with: RectangleShape2D collider sized to grid cell, ColorRect or Sprite2D for visual, Label child for HP number display
- [x] T018 [US2] Implement `scripts/brick.gd` with: @export hp (int), type (String), grid_col/grid_row (int), is_unbreakable (bool derived from type), `take_damage(amount: int)` that decrements hp and calls `update_visual()` or `destroy()`, `update_visual()` that sets color per HP-to-Color mapping (1=Green, 2=Yellow, 3=Orange, 4=Red, 5=DarkRed, -1=Gray) and updates label, `destroy()` that disables collision, tweens scale to zero over 0.2s, emits one-shot GPUParticles2D (20 particles, brick color), then queue_free(), and `brick_destroyed`/`brick_damaged` signals
- [x] T019 [US2] Integrate brick grid into GameBoard: update `scenes/GameBoard.tscn` script to call LevelLoader.load_level() on _ready(), instantiate Brick scenes into BrickGrid Node2D at calculated world positions (screen_width/12 cell size, upper 60% origin), set each brick's hp/type/col/row from JSON data, count breakable bricks into GameManager.breakable_brick_count
- [x] T020 [US2] Connect Ball-to-Brick collision: in `scripts/ball.gd` connect `body_entered` signal, detect if collider is a Brick, call `brick.take_damage(1)` and emit `brick_hit`, connect each brick's `brick_destroyed` signal to decrement GameManager.breakable_brick_count

**Checkpoint**: Bricks load from JSON, take damage from ball, show HP changes, play destruction animation. Unbreakable bricks are indestructible. Ball bounces off all brick types.

---

## Phase 5: User Story 3 — Win or Lose a Level (Priority: P2)

**Goal**: Shot counter tracks and displays remaining shots. Game detects win (all breakable bricks gone) and loss (shots exhausted). Popup with Retry/Next Level buttons.

**Independent Test**: Play the test level to completion. Win by clearing all bricks — see win popup. Lose by exhausting shots — see lose popup. Retry reloads level.

### Tests for User Story 3

- [x] T021 [P] [US3] Write GUT unit test in `tests/unit/test_game_manager.gd`: verify `consume_shot()` decrements shots_remaining and emits `shots_updated`, verify state transitions to WIN when breakable_brick_count reaches 0, verify state transitions to LOSE when shots_remaining reaches 0 and breakable_brick_count > 0, verify TURN_OVER transitions to AIMING when shots remain and bricks remain

### Implementation for User Story 3

- [x] T022 [US3] Add shot tracking to GameManager in `scripts/autoload/game_manager.gd`: `initialize_level(total: int, breakable: int)` method, `consume_shot()` method that decrements shots_remaining and emits `shots_updated`, update TURN_OVER logic to check win (breakable_brick_count == 0) or lose (shots_remaining == 0) conditions before transitioning
- [x] T023 [P] [US3] Create `ui/HUD.tscn` as CanvasLayer with: Label for shot counter "Shots: X/Y" positioned top-left (font size ≥ 14sp), TextureButton or Button for restart positioned top-right (min 48×48dp touch target)
- [x] T024 [US3] Implement `scripts/hud.gd`: connect to GameManager.shots_updated to update counter label, connect restart button pressed signal to reload current scene via `get_tree().reload_current_scene()`
- [x] T025 [P] [US3] Create `ui/ResultPopup.tscn` as CenterContainer with PanelContainer: title Label ("Victory!" or "Out of Shots!"), Retry Button and Next Level Button (both ≥ 48×48dp), popup hidden by default
- [x] T026 [US3] Implement result popup script in `scripts/result_popup.gd`: connect to GameManager.state_changed, show popup on WIN (both buttons visible) or LOSE (only Retry visible), Retry reloads scene, Next Level reloads same scene (multi-level deferred to Phase 4)
- [x] T027 [US3] Wire HUD and ResultPopup into `scenes/GameBoard.tscn`: add HUD and ResultPopup as child instances, connect Slingshot ball_launched signal to GameManager.consume_shot(), call GameManager.initialize_level() with level data on scene ready

**Checkpoint**: Shot counter displays and decrements. Win popup appears on clearing all breakable bricks. Lose popup appears on exhausting shots. Retry reloads level.

---

## Phase 6: User Story 4 — Tap-to-Launch Simplified Mode (Priority: P3)

**Goal**: Player can tap above the slingshot to launch at fixed power, as an alternative to drag-aim.

**Independent Test**: Tap various points above the slingshot. Ball launches toward each tap point at fixed speed. Taps below slingshot are ignored.

### Implementation for User Story 4

- [x] T028 [US4] Add tap-to-launch to `scripts/slingshot.gd`: in `_unhandled_input()` detect InputEventScreenTouch, check if tap position is above slingshot anchor_position.y, calculate direction from anchor to tap point, call `launch_ball()` with FIXED_TAP_POWER constant, ignore taps below or on the slingshot
- [x] T029 [US4] Ensure tap-to-launch and drag-aim coexist in `scripts/slingshot.gd`: tap fires immediately (no trajectory preview), drag shows trajectory then fires on release, both gated by GameManager.current_state == AIMING, both consume shots identically

**Checkpoint**: Tap-to-launch works alongside drag-aim. Both modes produce identical ball behavior after launch.

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Integration test, edge case handling, and final verification

- [x] T030 [P] Write GUT integration test in `tests/integration/test_game_flow.gd`: verify full level load → launch ball → brick destroyed → shot counter decrements → all bricks cleared → WIN state reached, verify shots exhausted with bricks remaining → LOSE state reached
- [x] T031 Verify edge cases in GameBoard: confirm ball timeout (10s Timer) forces TURN_OVER, confirm level with only unbreakable bricks triggers immediate WIN (0 breakable bricks), confirm input is blocked during BALL_IN_FLIGHT state, confirm multiple rapid taps don't launch multiple balls
- [x] T032 Run quickstart.md verification checklist: game launches without errors, all visual elements render correctly, all GUT tests pass (unit + integration), shot cycle pacing feels responsive
- [x] T033 Code cleanup: remove any TODO/placeholder comments, verify GDScript style guide compliance (snake_case, type hints, tab indentation), ensure no unused scripts or scenes remain

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion — BLOCKS all user stories
- **US1 (Phase 3)**: Depends on Foundational (Phase 2) — Ball + Slingshot + Wall bouncing
- **US2 (Phase 4)**: Depends on Foundational (Phase 2) + US1 (needs Ball for collision)
- **US3 (Phase 5)**: Depends on US1 + US2 (needs ball launching + brick destruction for win/lose)
- **US4 (Phase 6)**: Depends on US1 (extends Slingshot with tap input)
- **Polish (Phase 7)**: Depends on all user stories being complete

### User Story Dependencies

- **US1 (P1)**: Ball + Slingshot — foundational, no story dependencies
- **US2 (P1)**: Bricks — requires US1 (ball must exist to collide with bricks)
- **US3 (P2)**: Win/Lose — requires US1 + US2 (needs full gameplay loop)
- **US4 (P3)**: Tap-to-Launch — requires US1 only (extends slingshot input)

### Within Each User Story

- Tests written FIRST, verified to FAIL before implementation
- Scenes before scripts (need .tscn structure to attach .gd)
- Entity scripts before integration scripts
- Core implementation before signal wiring
- Story complete before moving to next priority

### Parallel Opportunities

- T006, T007, T008 can run in parallel (GameBoard scene, JSON data, LevelLoader)
- T009, T010, T011 can run in parallel (Ball test, Ball scene, Ball script)
- T015, T016, T017 can run in parallel (Brick tests, LevelLoader test, Brick scene)
- T021, T023, T025 can run in parallel (GameManager test, HUD scene, ResultPopup scene)

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (GameManager, GameBoard, JSON, LevelLoader)
3. Complete Phase 3: User Story 1 (Ball + Slingshot + Walls)
4. **STOP and VALIDATE**: Ball launches, bounces, and returns. Satisfying physics loop.

### Incremental Delivery

1. Setup + Foundational → Project skeleton ready
2. Add US1 → Ball physics loop (aim, launch, bounce, fall) — MVP demo
3. Add US2 → Bricks load, take damage, break — core gameplay
4. Add US3 → Win/lose, shot counter, popups — complete game
5. Add US4 → Tap-to-launch accessibility — polish
6. Polish → Integration tests, edge cases, cleanup — merge-ready

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Constitution Principle III requires all GUT tests pass before merge
- Ball is reused per shot (reset position/velocity), not re-instantiated
- GPUParticles2D for brick destruction: one-shot mode, 20 particles max, 0.3s lifetime
- GameBoard wall boundaries use screen edges; BottomZone Area2D is below visible screen
