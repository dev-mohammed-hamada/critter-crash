# Feature Specification: Core Brick-Breaking Physics Engine

**Feature Branch**: `001-core-physics-engine`
**Created**: 2026-03-25
**Status**: Draft
**Input**: User description: "Build the core brick-breaking physics engine for Critter Crash — slingshot launcher, ball physics, brick grid, turn system, and win/lose conditions."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Aim and Launch a Ball (Priority: P1)

A player touches and drags backward on the slingshot at the bottom-center of the screen to set the angle and power of the shot. While dragging, a dotted trajectory prediction line shows the projected path including up to 3 bounces. On release, a ball launches upward along the aimed trajectory. The ball bounces off the left, right, and top walls and is pulled downward by gravity. When the ball falls below the bottom boundary, the turn ends.

**Why this priority**: The slingshot and ball physics are the foundational interaction — without them, no other gameplay can exist. This is the minimum playable input loop.

**Independent Test**: Can be fully tested by loading a scene with only the slingshot, walls, and no bricks. Player drags, sees trajectory, releases, and watches the ball bounce and fall. Delivers a tactile, satisfying input mechanic.

**Acceptance Scenarios**:

1. **Given** the game is in the aiming state, **When** the player drags backward on the slingshot, **Then** a dotted trajectory line appears showing the projected path with up to 3 predicted bounces.
2. **Given** the player is dragging the slingshot, **When** they release, **Then** a ball launches in the aimed direction at a speed proportional to the drag distance.
3. **Given** a ball is in flight, **When** it contacts the left, right, or top wall, **Then** it bounces off with realistic ricochet physics.
4. **Given** a ball is in flight, **When** it falls below the bottom screen boundary, **Then** it is removed from play and the turn ends.
5. **Given** a ball is in flight, **When** its velocity exceeds the maximum cap, **Then** velocity is clamped to the cap to prevent tunneling through objects.

---

### User Story 2 - Destroy Bricks with the Ball (Priority: P1)

A grid of bricks occupies the upper portion of the screen. Each brick has hit points (HP 1-5). When the ball collides with a brick, the brick loses 1 HP. A visual indicator (color change or number label) reflects the remaining HP. When a brick reaches 0 HP, it plays a destruction animation (scale-to-zero with particles) and is removed. Unbreakable bricks (infinite HP) act as permanent walls and deflect the ball without taking damage.

**Why this priority**: Bricks are the core obstacle — without them, there is nothing to aim at. This story is co-equal with P1 because aiming and brick destruction together form the minimum gameplay loop.

**Independent Test**: Can be tested by loading a scene with the slingshot, ball, and a grid of bricks. Player launches ball, sees bricks take damage, and watches them break. Delivers the core "destroy things" satisfaction.

**Acceptance Scenarios**:

1. **Given** a brick with HP 3, **When** the ball collides with it, **Then** the brick's HP decreases to 2 and the visual indicator updates.
2. **Given** a brick with HP 1, **When** the ball collides with it, **Then** the brick plays a destruction animation (scale-to-zero + particles) and is removed from the board.
3. **Given** an unbreakable brick, **When** the ball collides with it, **Then** the ball bounces off and the brick remains undamaged with no HP change.
4. **Given** a grid of ~30 bricks arranged in 12 columns and up to 10 rows, **When** the level loads, **Then** all bricks render in the upper 60% of the screen with correct positions.

---

### User Story 3 - Win or Lose a Level (Priority: P2)

The player has a limited number of shots per level displayed as a counter (e.g., "Shots: 8/10"). Each launch consumes one shot. The player wins when all breakable bricks are destroyed. The player loses when all shots are exhausted with breakable bricks remaining. A popup displays the result with Retry and Next Level buttons.

**Why this priority**: Win/lose conditions transform the prototype from a sandbox into an actual game. Without them the player has no goal, but the core loop (aim + destroy) can be demonstrated without this story.

**Independent Test**: Can be tested by loading a level with bricks and a limited shot count. Complete the level by clearing all bricks or exhaust shots. Verify the correct popup appears and buttons function.

**Acceptance Scenarios**:

1. **Given** the player has 10 shots, **When** they launch a ball, **Then** the shot counter decreases by 1 and displays "Shots: 9/10".
2. **Given** all breakable bricks are destroyed, **When** the last brick's destruction animation completes, **Then** a win popup appears with Retry and Next Level buttons.
3. **Given** the player has 1 shot remaining and breakable bricks still exist, **When** the ball exits the bottom boundary, **Then** a lose popup appears with a Retry button.
4. **Given** the win or lose popup is showing, **When** the player taps Retry, **Then** the level reloads from its initial state.

---

### User Story 4 - Tap-to-Launch Simplified Mode (Priority: P3)

As an alternative to dragging the slingshot, the player can tap anywhere above the slingshot to launch the ball toward the tap point at a fixed power level. This provides a simpler control scheme for younger or less dexterous players.

**Why this priority**: This is a convenience/accessibility alternative to the primary drag mechanic. The game is fully playable without it, making it a lower priority enhancement.

**Independent Test**: Can be tested by tapping various points above the slingshot and verifying the ball launches toward each tap point at consistent fixed power. Verify it functions independently of drag-to-aim.

**Acceptance Scenarios**:

1. **Given** the game is in the aiming state, **When** the player taps a point above the slingshot, **Then** the ball launches toward the tap point at a fixed power level.
2. **Given** the player uses tap-to-launch, **When** the ball is in flight, **Then** it behaves identically to a drag-launched ball (bouncing, gravity, brick damage).
3. **Given** the player taps below or directly on the slingshot, **When** processing the input, **Then** the tap is ignored and no ball is launched.

---

### Edge Cases

- What happens when the ball gets stuck bouncing horizontally between walls? A maximum flight duration timer (e.g., 10 seconds) forces the ball to despawn and ends the turn.
- What happens when the ball hits the exact corner where two walls meet? The ball bounces using the combined surface normal of the corner, preventing it from getting stuck.
- What happens when the ball hits two bricks simultaneously? Each brick receives 1 damage independently; the ball does not lose extra damage or speed.
- What happens when the player tries to launch while a ball is already in flight? Input is ignored during the BALL_IN_FLIGHT state; launching is only allowed during the AIMING state.
- What happens when the only remaining bricks are unbreakable? The level is treated as won since all breakable bricks are cleared (zero breakable bricks remaining).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The slingshot MUST be anchored at the bottom-center of the screen and accept drag-backward input to set launch angle and power.
- **FR-002**: A dotted trajectory prediction line MUST render during aiming, showing the projected ball path including up to 3 bounces off walls.
- **FR-003**: The ball MUST use rigid body physics with a circular collider, bouncing off left, right, and top wall boundaries.
- **FR-004**: Gravity MUST pull the ball downward during flight. The ball MUST be removed from play when it falls below the bottom screen boundary.
- **FR-005**: Ball velocity MUST be capped at a defined maximum to prevent the ball from passing through objects (tunneling).
- **FR-006**: The ball MUST emit a signal on each collision with a brick.
- **FR-007**: Bricks MUST be arranged in a grid of 12 columns by up to 10 rows, positioned in the upper 60% of the screen.
- **FR-008**: Each standard brick MUST have an HP value between 1 and 5. A ball collision MUST reduce HP by 1.
- **FR-009**: Brick appearance (color or number label) MUST update to reflect current remaining HP.
- **FR-010**: When a brick's HP reaches 0, a destruction animation (scale-to-zero + particle effect) MUST play and the brick MUST be removed from the scene.
- **FR-011**: Unbreakable bricks MUST have a distinct visual appearance (gray) and MUST NOT take damage from ball collisions.
- **FR-012**: A shot counter MUST display in the top-left corner showing "Shots: X/Y" format.
- **FR-013**: Each ball launch MUST consume one shot from the counter.
- **FR-014**: The game MUST declare a win when all breakable bricks are destroyed.
- **FR-015**: The game MUST declare a loss when all shots are exhausted with breakable bricks remaining.
- **FR-016**: A win/lose popup MUST display with Retry and Next Level buttons (Next Level on win only).
- **FR-017**: A restart button MUST be available in the top-right corner at all times during gameplay.
- **FR-018**: A tap-to-launch mode MUST allow the player to tap above the slingshot to launch the ball toward the tap point at fixed power.
- **FR-019**: A single test level MUST be provided with approximately 30 bricks (HP 1-3), 2 unbreakable bricks, and 10 shots.
- **FR-020**: A maximum ball flight duration (10 seconds) MUST auto-end the turn if the ball has not exited the screen bottom.

### Key Entities

- **Ball**: The player's projectile. Attributes: position, velocity, maximum speed cap, active/inactive state. Launched from the slingshot, affected by gravity, bounces off walls and bricks, removed on exiting the bottom boundary.
- **Brick**: A destructible or indestructible obstacle on the grid. Attributes: grid position (column, row), hit points (1-5 or infinite for unbreakable), type (standard or unbreakable), visual state reflecting HP. Takes 1 damage per ball collision. Removed with animation at 0 HP.
- **Slingshot**: The player's input device for aiming and launching. Attributes: anchor position (bottom-center), current aim direction, current power level. Accepts drag and tap input.
- **Level**: A complete game board configuration. Attributes: shot count, brick layout (positions, HPs, types). Defines win/lose conditions.
- **Game State**: The current phase of play. States: AIMING (waiting for input), BALL_IN_FLIGHT (ball active, input locked), TURN_OVER (transitioning to next shot), WIN (all breakable bricks destroyed), LOSE (shots exhausted).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Players can aim, launch, and observe ball physics within 2 seconds of first interaction (intuitive controls).
- **SC-002**: The trajectory prediction line accurately predicts the ball's actual path within a margin of 5% of screen width at the first bounce point.
- **SC-003**: Ball bounces appear physically natural — no visible teleporting, clipping through walls, or erratic direction changes.
- **SC-004**: All bricks in the test level can be reached and destroyed using the available shots (level is completable).
- **SC-005**: Brick destruction feedback (animation + particle effect) plays within one frame of HP reaching zero — no visible delay.
- **SC-006**: The complete shot cycle (aim, launch, ball flight, turn transition) completes in under 8 seconds on average, maintaining responsive pacing.
- **SC-007**: The game runs at 60 frames per second on mid-range mobile devices with 30+ bricks on screen.
- **SC-008**: 100% of unit tests pass covering brick damage, unbreakable immunity, shot counting, and win/lose conditions.

## Assumptions

- The game screen is in portrait orientation, designed for a standard mobile aspect ratio (9:16 or similar).
- Touch input is the only supported input method. Mouse/keyboard support is not required but may work incidentally on desktop during development.
- The "Next Level" button on the win popup reloads the same test level in this phase (multi-level progression is out of scope).
- Placeholder art (solid colored rectangles for bricks, a circle for the ball, simple lines for the slingshot) is acceptable for this phase.
- No audio, music, or haptic feedback is included in this phase.
- No save/load functionality is needed — the level resets on restart or app relaunch.
- The ball deals exactly 1 damage per collision regardless of speed or angle.
- Wall boundaries are invisible (screen edges act as walls) rather than visible wall sprites.
- Particle effects for brick destruction use simple colored particles (no custom art required).
