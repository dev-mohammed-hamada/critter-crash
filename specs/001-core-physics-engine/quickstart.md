# Quickstart: Core Brick-Breaking Physics Engine

**Branch**: `001-core-physics-engine`
**Date**: 2026-03-25

## Prerequisites

- Godot 4.3+ installed ([download](https://godotengine.org/download))
- GUT addon installed in `res://addons/gut/` ([GUT repo](https://github.com/bitwes/Gut))

## Setup

1. Clone the repository and checkout the branch:
   ```bash
   git clone <repo-url>
   cd critter-crash
   git checkout 001-core-physics-engine
   ```

2. Open the project in Godot:
   ```bash
   godot --editor project.godot
   ```

3. Install GUT addon:
   - Download GUT from AssetLib (in Godot editor) or clone into `addons/gut/`
   - Enable in Project → Project Settings → Plugins → GUT

## Running the Game

1. Set `scenes/GameBoard.tscn` as the main scene (Project → Project Settings → Application → Run → Main Scene).
2. Press F5 (or the Play button) to run.
3. **Drag-aim**: Touch/click and drag backward on the slingshot at the bottom center. Release to launch.
4. **Tap-to-launch**: Tap/click anywhere above the slingshot to fire at fixed power.
5. Destroy all colored bricks to win. Gray bricks are unbreakable.

## Running Tests

### From Godot Editor
1. Open the GUT panel (bottom dock).
2. Click "Run All" to execute all tests.

### From Command Line
```bash
godot --headless -s addons/gut/gut_cmdln.gd \
  -gdir=res://tests/ \
  -gprefix=test_ \
  -gsuffix=.gd
```

## Project Layout

```
scenes/          # .tscn scene files
scripts/         # .gd script files
  autoload/      # GameManager autoload
data/levels/     # JSON level files
ui/              # UI scenes (HUD, popups)
tests/           # GUT test scripts
  unit/          # Unit tests
  integration/   # Integration tests
```

## Key Configuration

- **GameManager autoload**: Register `scripts/autoload/game_manager.gd` as autoload named `GameManager` in Project Settings → Autoload.
- **Screen size**: Set to 1080×1920 (portrait) in Project Settings → Display → Window.
- **Physics**: Default 2D physics settings. Ball uses `continuous_cd = CAST_RAY`.

## Verification Checklist

- [ ] Game launches without errors
- [ ] Slingshot drag shows trajectory line with dotted path
- [ ] Ball launches and bounces off walls
- [ ] Bricks take damage and show HP change
- [ ] Bricks at 0 HP play destruction animation and disappear
- [ ] Gray unbreakable bricks don't take damage
- [ ] Shot counter decrements on each launch
- [ ] Win popup appears when all breakable bricks destroyed
- [ ] Lose popup appears when shots exhausted
- [ ] Retry button reloads the level
- [ ] All GUT tests pass
