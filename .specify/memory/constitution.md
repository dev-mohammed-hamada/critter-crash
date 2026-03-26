<!--
  ============================================================
  Sync Impact Report
  ============================================================
  Version change: 0.0.0 (template) → 1.0.0
  Modified principles: N/A (initial ratification)
  Added sections:
    - 8 Core Principles (Code Quality, Architecture, Testing,
      Child Safety, Performance, Accessibility, Offline-First,
      Monetization Ethics)
    - Technology & Platform Constraints
    - Development Workflow
    - Governance
  Removed sections: None
  Templates requiring updates:
    - .specify/templates/plan-template.md — ✅ no changes needed
      (Constitution Check section is generic; filled at plan time)
    - .specify/templates/spec-template.md — ✅ no changes needed
      (user-story structure is compatible)
    - .specify/templates/tasks-template.md — ✅ no changes needed
      (task phases align with constitution workflow)
  Follow-up TODOs: None
  ============================================================
-->

# Critter Crash Constitution

## Core Principles

### I. Code Quality

- All GDScript MUST follow the official Godot GDScript style guide
  (snake_case functions/variables, PascalCase classes/nodes, tabs for
  indentation, type hints on function signatures).
- Scenes MUST use a clear, shallow node hierarchy. Deeply nested trees
  indicate missing decomposition.
- Singletons are prohibited unless strictly necessary. Prefer
  dependency injection via signals and `@export` NodePath references.
- Permitted autoloads are limited to exactly three: **GameManager**,
  **AudioManager**, **SaveManager**. Any additional autoload requires
  a constitution amendment.

### II. Component-Based Architecture

- Game objects (critters, bricks, bubbles, cages, obstacles) MUST be
  self-contained `.tscn` scenes with co-located scripts.
- Level data MUST be stored as JSON resource files under
  `res://data/levels/`. Hardcoded level data is prohibited.
- Physics MUST use Godot's built-in 2D physics engine (RigidBody2D,
  Area2D, StaticBody2D, CollisionShape2D). Third-party physics
  libraries are not permitted.
- Game state MUST be managed through explicit state machines with
  named states: Menu, Playing, Paused, GameOver, Victory (and
  feature-specific sub-states as needed).

### III. Testing Discipline (NON-NEGOTIABLE)

- Every core system (physics, scoring, level loading, save/load,
  grid logic, critter abilities) MUST have unit tests using GUT
  (Godot Unit Testing framework).
- Integration tests MUST validate full level-completion flows
  (launch → destroy all targets → win screen).
- No phase branch may merge into main without all GUT tests passing.
- Test files live under `res://tests/` mirroring the source structure.

### IV. Child Safety & COPPA Compliance

- The game MUST NOT collect, store, or transmit personal data from
  children. No accounts, no analytics with PII, no social features.
- Real-money randomized loot boxes are strictly prohibited. All
  purchasable items MUST have known, deterministic contents.
- A parental gate (two-digit math problem) MUST appear before any
  purchase flow or ad interaction.
- Rewarded ads MUST be capped at 5 per calendar day. The cap resets
  at midnight local time.
- All content (art, text, audio) MUST be non-violent,
  non-frightening, and inclusive.

### V. Performance

- Target: 60 FPS on mid-range Android devices (Snapdragon 600-series,
  3 GB RAM).
- Scene tree MUST NOT exceed 500 nodes during gameplay. Profile and
  cull before adding nodes.
- Object pooling is required for projectiles, particles, and bricks
  that are frequently created/destroyed.
- All sprites MUST use texture atlases. Individual loose PNGs are
  prohibited in release builds.
- APK/AAB MUST remain under 50 MB. Cold start MUST be under 3 s.

### VI. Accessibility

- All interactive touch targets MUST be at least 48×48 dp.
- Color-coded gameplay elements (bubble colors, brick HP) MUST also
  use shape or pattern differentiation so colorblind players can
  distinguish them.
- An optional auto-aim assist MUST be available for younger players,
  togglable in settings.
- UI MUST be icon-driven with minimal text dependency. Where text is
  used, font size MUST be at least 14 sp.

### VII. Offline-First

- All single-player gameplay (Rescue Quest, Endless Flood, Daily
  Challenge) MUST function fully offline with zero network access.
- Online features (future leaderboards, community levels, multiplayer)
  MUST degrade gracefully: show cached data or a friendly
  "offline" message — never crash or block progression.
- Save data MUST be stored locally via Godot's `FileAccess` (JSON) or
  `ConfigFile` at the `user://` path.

### VIII. Monetization Ethics

- No pay-to-win mechanics. Purchased or ad-rewarded items MUST NOT
  grant gameplay power advantages over non-paying players.
- No energy, lives, or timer systems that gate or throttle play.
- No dark patterns: no fake close buttons, no misleading countdowns,
  no UI tricks that lead to accidental purchases.
- All real-money purchases MUST be cosmetic-only.
- An ad-free premium one-time purchase MUST be available as an
  alternative to ad-supported play.

## Technology & Platform Constraints

- **Engine**: Godot 4.3+ with GDScript exclusively.
- **Target platform**: Android (Google Play), portrait orientation,
  touch input only.
- **Testing framework**: GUT (Godot Unit Testing).
- **Methodology**: Spec-Driven Development via Spec Kit. Each phase
  follows: specify → clarify → plan → tasks → implement.
- **Branching**: One feature branch per phase (`001-…`, `002-…`, etc.).
  Merges into `main` only after all tests pass.
- **Asset formats**: Sprites as `.png` in atlases, audio as `.ogg`,
  level data as `.json`.

## Development Workflow

- **Phase gating**: Each of the 12 MVP phases maps to a single Spec
  Kit feature branch. A phase is complete only when all acceptance
  criteria are met and all GUT tests pass.
- **Constitution compliance**: Every `/speckit.plan` output MUST
  include a Constitution Check section verifying alignment with these
  principles before implementation begins.
- **Code review**: All merges MUST be reviewed against this
  constitution. Reviewers MUST flag violations of any principle.
- **Commit discipline**: Commit after each logical task. Commit
  messages follow conventional format (`feat:`, `fix:`, `test:`,
  `docs:`, `refactor:`).
- **No dead code**: Unused scripts, scenes, and assets MUST be
  removed before merge. No commented-out code blocks.

## Governance

- This constitution is the supreme governing document for Critter
  Crash development. It supersedes ad-hoc decisions, verbal
  agreements, and conflicting documentation.
- **Amendments** require: (1) a written proposal describing the
  change and rationale, (2) an updated constitution file with
  incremented version, (3) a propagation check across all Spec Kit
  templates.
- **Versioning** follows semantic versioning:
  - MAJOR: Principle removed or fundamentally redefined.
  - MINOR: New principle or section added, or material expansion.
  - PATCH: Wording clarification, typo fix, non-semantic refinement.
- **Compliance review**: At each phase merge, verify that the
  delivered code satisfies every applicable principle. Log any
  granted exceptions in the phase's plan.md under Complexity Tracking.

**Version**: 1.0.0 | **Ratified**: 2026-03-25 | **Last Amended**: 2026-03-25
