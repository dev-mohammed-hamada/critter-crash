# Data Model: Core Brick-Breaking Physics Engine

**Branch**: `001-core-physics-engine`
**Date**: 2026-03-25

## Entities

### Ball

The player's projectile, launched from the slingshot.

| Field | Type | Description |
|-------|------|-------------|
| position | Vector2 | Current world position (managed by RigidBody2D) |
| linear_velocity | Vector2 | Current velocity vector (managed by RigidBody2D) |
| MAX_SPEED | float | Maximum velocity magnitude (1200.0 px/s). Clamped in `_integrate_forces()`. |
| is_active | bool | Whether the ball is currently in play. False when idle at slingshot or after exiting screen. |

**Signals**:
- `brick_hit(brick: Node)` — Emitted on collision with a Brick node.
- `exited_screen()` — Emitted when ball falls below bottom boundary.

**State transitions**: Idle → Launched (on slingshot release) → In-flight (bouncing) → Exited (below screen bottom) → Idle (reset for next shot).

---

### Brick

A destructible or indestructible obstacle on the grid.

| Field | Type | Description |
|-------|------|-------------|
| hp | int | Hit points (1–5 for standard, -1 for unbreakable). Exported for editor. |
| type | String | `"standard"` or `"unbreakable"` |
| grid_col | int | Column position in the brick grid (0–11) |
| grid_row | int | Row position in the brick grid (0–9) |
| is_unbreakable | bool | Derived from `type == "unbreakable"`. If true, `take_damage()` is no-op. |

**Methods**:
- `take_damage(amount: int) -> void` — Reduces HP by amount. If HP reaches 0, triggers destruction.
- `update_visual() -> void` — Updates color/label to reflect current HP.
- `destroy() -> void` — Plays scale-to-zero tween + particles, then `queue_free()`.

**Signals**:
- `brick_destroyed(brick: Node)` — Emitted when HP reaches 0, before destruction animation.
- `brick_damaged(brick: Node, remaining_hp: int)` — Emitted on each damage event.

**HP-to-Color mapping**:
| HP | Color |
|----|-------|
| 1 | Green |
| 2 | Yellow |
| 3 | Orange |
| 4 | Red |
| 5 | Dark Red |
| -1 (unbreakable) | Gray |

---

### Slingshot

The player's input device for aiming and launching.

| Field | Type | Description |
|-------|------|-------------|
| anchor_position | Vector2 | Fixed position at bottom-center of screen |
| aim_direction | Vector2 | Normalized direction vector from drag |
| aim_power | float | Launch power derived from drag distance (clamped to min/max) |
| is_dragging | bool | Whether player is currently in a drag gesture |
| MIN_POWER | float | Minimum launch power threshold |
| MAX_POWER | float | Maximum launch power cap |
| FIXED_TAP_POWER | float | Power used for tap-to-launch mode |

**Methods**:
- `_handle_drag(event: InputEvent) -> void` — Processes drag input, updates aim direction/power.
- `_handle_tap(event: InputEvent) -> void` — Processes tap-to-launch, calculates direction to tap point.
- `update_trajectory() -> void` — Raycasts from launch point along aim direction, renders Line2D path with up to 3 bounces.
- `launch_ball() -> void` — Instantiates/resets ball at launch point with calculated velocity.

**Signals**:
- `ball_launched(direction: Vector2, power: float)` — Emitted on launch.

---

### Level (Data Structure)

A complete game board configuration loaded from JSON.

| Field | Type | Description |
|-------|------|-------------|
| shots | int | Total shots available for this level |
| bricks | Array[Dictionary] | Array of brick definitions: `{ col, row, hp, type }` |

**JSON Schema**:
```json
{
  "shots": 10,
  "bricks": [
    { "col": 0, "row": 0, "hp": 2, "type": "standard" },
    { "col": 5, "row": 3, "hp": -1, "type": "unbreakable" }
  ]
}
```

**Validation rules**:
- `shots` MUST be a positive integer.
- Each brick: `col` in [0, 11], `row` in [0, 9], `hp` in [1, 5] or -1, `type` in `["standard", "unbreakable"]`.
- Invalid entries are logged as warnings and skipped.

---

### GameState (State Machine)

Managed by the GameManager autoload.

| State | Description | Allowed Transitions |
|-------|-------------|-------------------|
| AIMING | Waiting for player input. Slingshot enabled. | → BALL_IN_FLIGHT (on launch) |
| BALL_IN_FLIGHT | Ball is active. Input locked. | → TURN_OVER (ball exits screen or timeout) |
| TURN_OVER | Transitioning between shots. Checks win/lose. | → AIMING (shots remaining, bricks remaining) |
| | | → WIN (all breakable bricks destroyed) |
| | | → LOSE (no shots remaining, bricks remain) |
| WIN | Victory state. Popup shown. | → AIMING (on Retry/Next Level) |
| LOSE | Defeat state. Popup shown. | → AIMING (on Retry) |

**GameManager fields**:
| Field | Type | Description |
|-------|------|-------------|
| current_state | GameState | Current state enum value |
| shots_remaining | int | Shots left for current level |
| total_shots | int | Total shots for current level (for display) |
| breakable_brick_count | int | Count of remaining breakable bricks |

**Signals**:
- `state_changed(old_state: GameState, new_state: GameState)` — Emitted on every state transition.
- `shots_updated(remaining: int, total: int)` — Emitted when shot count changes.

## Relationships

```text
GameManager (autoload)
├── owns: GameState (enum state machine)
├── tracks: shots_remaining, breakable_brick_count
├── listens to: Ball.exited_screen, Brick.brick_destroyed
└── emits: state_changed → Slingshot, HUD, ResultPopup

GameBoard (main scene)
├── contains: Slingshot (child scene)
├── contains: Ball (child scene, reused per shot)
├── contains: BrickGrid (Node2D container for Brick instances)
├── contains: WallBoundaries (StaticBody2D × 3: left, right, top)
├── contains: BottomZone (Area2D — detects ball exit)
├── contains: HUD (CanvasLayer)
└── uses: LevelLoader to populate BrickGrid from JSON

Slingshot
├── references: Ball (to position and launch)
├── contains: TrajectoryLine (Line2D)
└── contains: AimRayCast (RayCast2D, repositioned per frame during aim)

Ball
├── collides with: WallBoundaries, Bricks
└── detected by: BottomZone (triggers turn end)

Brick
├── receives damage from: Ball collision
└── on destruction: decrements GameManager.breakable_brick_count
```
