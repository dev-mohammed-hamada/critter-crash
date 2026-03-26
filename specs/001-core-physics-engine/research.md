# Research: Core Brick-Breaking Physics Engine

**Branch**: `001-core-physics-engine`
**Date**: 2026-03-25

## R1: Ball Physics — RigidBody2D Configuration

**Decision**: Use RigidBody2D with `contact_monitor = true` and `max_contacts_reported >= 4` for the ball. Set PhysicsMaterial with `bounce = 1.0` and `friction = 0.0` for perfect elastic bounces off walls. Apply gravity via Godot's built-in `gravity_scale`.

**Rationale**: RigidBody2D handles bounce physics natively via PhysicsMaterial. Setting bounce to 1.0 ensures energy-preserving reflections off StaticBody2D walls and bricks. Contact monitoring enables the `body_entered` signal for brick collision detection. Godot's physics engine handles corner cases (simultaneous collisions, corner bounces) automatically.

**Alternatives considered**:
- CharacterBody2D with manual velocity reflection: More control but requires reimplementing collision response. Unnecessary complexity when RigidBody2D handles it.
- Area2D with manual movement: No physics engine support, would need to code all bounce math. Rejected for high effort and bug risk.

## R2: Velocity Capping — Tunneling Prevention

**Decision**: Clamp velocity in `_integrate_forces()` using `state.linear_velocity = state.linear_velocity.limit_length(MAX_SPEED)`. Set `MAX_SPEED = 1200.0` pixels/second. Additionally, set `continuous_cd` (continuous collision detection) to `CAST_RAY` on the RigidBody2D.

**Rationale**: At 60 FPS, a ball moving at 1200 px/s travels 20 px/frame. With bricks at ~50px wide, this prevents tunneling. CCD adds a safety net for edge cases. Clamping in `_integrate_forces()` runs every physics frame and has direct access to the physics state.

**Alternatives considered**:
- Clamping in `_physics_process()`: Works but `_integrate_forces()` is the canonical place to modify RigidBody2D velocity.
- Reducing physics timestep: Hurts performance. Unnecessary with CCD + velocity cap.

## R3: Trajectory Prediction — RayCast2D Approach

**Decision**: Use a series of RayCast2D queries (up to 3 bounces) during `_process()` while aiming. For each segment: cast ray from current point in current direction, find collision point, reflect direction off surface normal, repeat. Render via Line2D with dotted pattern (dash material).

**Rationale**: RayCast2D gives exact collision points against the physics world (walls + bricks). Reflecting the direction vector off the collision normal (`direction.bounce(normal)`) accurately predicts ricochet paths. This matches the actual physics the ball will experience. Line2D with a dashed texture creates the dotted-line visual.

**Alternatives considered**:
- Simulating ball physics forward in time: More accurate (accounts for gravity arc) but expensive and complex. Overkill for a prediction line that only needs to show approximate direction.
- Pre-computed lookup table: Inflexible, doesn't adapt to brick positions changing.

**Note on gravity**: The trajectory line shows straight-line segments (raycasts ignore gravity). This is a deliberate simplification — the line indicates aim direction and bounce angles. The actual ball path curves due to gravity, which the player learns through play. This matches industry standard for slingshot-style mobile games.

## R4: Brick Grid Layout — Coordinate System

**Decision**: Define grid constants: `GRID_COLS = 12`, `GRID_MAX_ROWS = 10`, `GRID_ORIGIN` at top-left of the brick area (upper 60% of screen). Brick size calculated as `screen_width / GRID_COLS` for width, with height equal to width (square bricks). World position: `Vector2(GRID_ORIGIN.x + col * brick_width + brick_width/2, GRID_ORIGIN.y + row * brick_height + brick_height/2)`.

**Rationale**: Dividing screen width by 12 columns auto-scales to any portrait resolution. Square bricks simplify collision and visual layout. Centering bricks in their cells prevents alignment gaps.

**Alternatives considered**:
- Fixed pixel sizes: Breaks on different screen resolutions.
- Rectangular bricks (wider than tall): Common in Breakout-style games but the spec says "grid" implying uniform cells.

## R5: Game State Machine — GameManager Autoload

**Decision**: GameManager as autoload with enum `GameState { AIMING, BALL_IN_FLIGHT, TURN_OVER, WIN, LOSE }`. Transitions via `set_state(new_state)` method that emits `state_changed(old, new)` signal. Other nodes connect to this signal to react (e.g., Slingshot enables input only in AIMING, HUD shows popup in WIN/LOSE).

**Rationale**: Centralized state prevents conflicting behaviors (e.g., launching while ball is in flight). Signal-based notification decouples GameManager from scene nodes — it doesn't need references to them. Enum states are explicit and exhaustive.

**Alternatives considered**:
- State pattern (separate State objects): Overkill for 5 states with simple transitions.
- Distributed state (each node tracks its own): Risk of desynchronization between nodes.

## R6: Level Data — JSON Schema and Loading

**Decision**: JSON at `res://data/levels/test_level.json`. Schema:
```json
{
  "shots": 10,
  "bricks": [
    { "col": 0, "row": 0, "hp": 2, "type": "standard" },
    { "col": 5, "row": 3, "hp": -1, "type": "unbreakable" }
  ]
}
```
Unbreakable bricks use `hp: -1` as sentinel value. LevelLoader reads via `FileAccess.open()` + `JSON.parse_string()`, validates each entry, logs warnings for invalid entries and skips them.

**Rationale**: JSON is human-readable and editable. FileAccess + JSON.parse_string() is the standard Godot 4.x approach. Sentinel `hp: -1` clearly distinguishes unbreakable from standard bricks. Graceful skip on invalid entries prevents crashes from malformed data.

**Alternatives considered**:
- GDScript dictionary hardcoded: Violates Constitution Principle II (no hardcoded level data).
- Godot Resource files (.tres): Less portable, harder to edit by hand, no advantage at this stage.

## R7: Brick Destruction — Animation and Particles

**Decision**: On `hp == 0`: (1) Disable collision immediately, (2) Tween scale from `Vector2(1,1)` to `Vector2(0,0)` over 0.2 seconds with `EASE_IN`, (3) Simultaneously emit GPUParticles2D (one-shot, 20 particles, 0.3s lifetime, brick color), (4) `queue_free()` on Tween completion.

**Rationale**: Disabling collision first prevents the ball from hitting a "dead" brick. Scale-to-zero is cheap (single transform) and visually clear. GPUParticles2D is GPU-accelerated and handles 20 particles trivially. One-shot mode auto-stops emission.

**Alternatives considered**:
- CPUParticles2D: Works but GPUParticles2D is more performant on Android.
- AnimationPlayer: More setup for a simple scale tween. Tween is simpler for one-off procedural animations.

## R8: Ball Timeout — Flight Duration Cap

**Decision**: Start a 10-second Timer when ball launches. On timeout, remove ball from play and transition to TURN_OVER. Timer stops/resets when ball exits bottom boundary normally.

**Rationale**: Prevents infinite bouncing scenarios (e.g., ball trapped in horizontal ricochet between walls). 10 seconds is generous enough for normal play but prevents stalling. Timer node is lightweight.

**Alternatives considered**:
- Tracking bounce count: Doesn't handle the case where the ball is simply moving slowly.
- Gradual gravity increase: Unpredictable behavior, may confuse players.
