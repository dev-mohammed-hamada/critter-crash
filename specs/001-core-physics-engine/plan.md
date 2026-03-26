# Implementation Plan: Core Brick-Breaking Physics Engine

**Branch**: `001-core-physics-engine` | **Date**: 2026-03-25 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/001-core-physics-engine/spec.md`

## Summary

Build a single-screen brick-breaking prototype with slingshot launcher (drag-aim + tap-to-launch), ball ricochet physics, a destructible brick grid, turn-based shot system, and win/lose conditions. Uses Godot 4.3+ with GDScript, RigidBody2D for ball physics, StaticBody2D for bricks, and a GameManager autoload state machine. Level data loaded from JSON. All core systems covered by GUT unit tests.

## Technical Context

**Language/Version**: GDScript (Godot 4.3+)
**Primary Dependencies**: Godot Engine built-in nodes (RigidBody2D, StaticBody2D, Area2D, CollisionShape2D, Line2D, RayCast2D, GPUParticles2D)
**Storage**: JSON files at `res://data/levels/` via FileAccess + JSON.parse_string()
**Testing**: GUT (Godot Unit Testing) — `res://addons/gut/`
**Target Platform**: Android (Google Play), portrait orientation, touch input. Desktop for dev testing.
**Project Type**: Mobile game (Godot project)
**Performance Goals**: 60 FPS on mid-range Android (Snapdragon 600-series, 3 GB RAM)
**Constraints**: Scene tree < 500 nodes, object pooling for particles, single ball instance reused per shot
**Scale/Scope**: 1 screen, ~32 bricks, 1 test level, ~10 source files

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| # | Principle | Status | Notes |
|---|-----------|--------|-------|
| I | Code Quality | PASS | GDScript style guide followed. Only GameManager autoload used (AudioManager and SaveManager not needed this phase). Signals for inter-node communication. |
| II | Component-Based Architecture | PASS | Self-contained scenes: Ball.tscn, Brick.tscn, Slingshot.tscn, GameBoard.tscn. Level data in JSON at `res://data/levels/`. Built-in 2D physics only. GameManager state machine with AIMING, BALL_IN_FLIGHT, TURN_OVER, WIN, LOSE. |
| III | Testing Discipline | PASS | GUT tests for brick damage, unbreakable immunity, shot counter, win/lose conditions. Tests under `res://tests/`. |
| IV | Child Safety & COPPA | PASS | No data collection, no purchases, no ads, no social features in this phase. Content is non-violent (breaking colorful blocks). |
| V | Performance | PASS | Single ball reused per shot. GPUParticles2D with max 20 particles per brick. ~32 bricks + slingshot + ball + walls + UI = well under 500 nodes. Placeholder art (no texture atlas needed yet — deferred to Phase 9 when real art arrives). |
| VI | Accessibility | PASS | Slingshot drag area > 48×48dp. Bricks show HP as number label (not color-only). Tap-to-launch as simplified alternative. Font size ≥ 14sp for shot counter. Auto-aim assist deferred to Phase 5 (critter abilities). |
| VII | Offline-First | PASS | Fully offline. No network features. Level data bundled at `res://`. |
| VIII | Monetization Ethics | N/A | No monetization in this phase. |

**Constitution Check: PASS** — No violations. One deferred item noted:
- Texture atlases (Principle V): Placeholder art uses individual sprites. Atlas requirement applies at release (Phase 9/12).
- Auto-aim assist (Principle VI): Planned for Phase 5 with critter abilities.

## Project Structure

### Documentation (this feature)

```text
specs/001-core-physics-engine/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
└── tasks.md             # Phase 2 output (/speckit.tasks)
```

### Source Code (repository root)

```text
project.godot                          # Godot project config
data/
└── levels/
    └── test_level.json                # Test level JSON

scenes/
├── GameBoard.tscn                     # Main game scene
├── Ball.tscn                          # Ball projectile (RigidBody2D)
├── Brick.tscn                         # Brick obstacle (StaticBody2D)
└── Slingshot.tscn                     # Slingshot launcher

scripts/
├── autoload/
│   └── game_manager.gd                # GameManager autoload (state machine)
├── ball.gd                            # Ball physics + velocity cap
├── brick.gd                           # Brick HP, damage, destruction
├── slingshot.gd                       # Drag input, trajectory, launch
├── level_loader.gd                    # JSON parsing + brick instantiation
└── hud.gd                             # Shot counter, restart, popups

ui/
├── HUD.tscn                           # Shot counter + restart button
└── ResultPopup.tscn                   # Win/lose popup

tests/
├── unit/
│   ├── test_brick.gd                  # Brick damage, destruction, unbreakable
│   ├── test_game_manager.gd           # State transitions, win/lose
│   └── test_level_loader.gd           # JSON parsing, validation
└── integration/
    └── test_game_flow.gd              # Full shot cycle, level completion
```

**Structure Decision**: Godot project structure with `scenes/`, `scripts/`, `data/`, `ui/`, and `tests/` directories at project root. Each game object is a self-contained scene with a co-located script. This follows Godot conventions and Constitution Principle II.

## Complexity Tracking

> No violations found. Table intentionally empty.

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| — | — | — |
