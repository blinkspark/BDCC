# Godot 4 migration status

Branch: `godot4-migration`  
Engine: **Godot 4.7.2 stable**

The `main` branch remains on Godot 3.6.x. This branch is the Godot 4 port and is a
one-way fork of the upstream 3.x codebase.

## What was migrated

- GDScript 2.0 syntax, class names, signals, `await`, property setters.
- `File`/`Directory` compatibility shims backed by `FileAccess`/`DirAccess`.
- JSON parsing (`JSON.parse`/`JSONParseResult` semantics replaced with `JSON.new()`
  + `parse()` + `get_data()`).
- `Tween` nodes replaced with `create_tween()`.
- `ImmediateGeometry`/`ImmediateMesh` chain renderer replaced with
  `MeshInstance3D` + `ImmediateMesh`.
- Persistent `SkeletonModifier3D` custom-pose layer (`Player/Player3D/DollBonePoseModifier.gd`).
- `WebSocketClient` replaced with `WebSocketPeer` (Buttplug.IO backend).
- `HTTPRequest.request()` signature, `OS`/`Time`/`DisplayServer` APIs.
- Material property names (`shading_mode`, `cull_mode`, `depth_draw_mode`,
  `transparency`, ...), `surface_material_override`, label autowrap, progress bar
  percentages.
- Animation state names (`Standing-loop`, `KnockedDown-loop`, ...).
- Resource imports regenerated for Godot 4 (images, fonts, audio, GLB).

## Verification

All commands below were run from the repository root with Godot 4.7.2.

### 1. Editor import

```bash
godot --headless --path . --import
```

Result: 0 script/parse errors and 0 asset import errors. The only remaining
messages are environment warnings (Blender path, editor plugin debugger).

### 2. Core smoke test

```bash
godot --headless --path . res://tests/SmokeTest.tscn
```

Covers:

- `GlobalRegistry.registerEverything()`
- Main menu
- Options screen
- `MainScene` + `IntroScene`
- player creation, bodyparts, inventory, skills, 3D doll
- `SAVE.saveData()` / `SAVE.loadData()`
- writing a save file and reading its metadata
- 60 seconds of world time

Result: 0 errors. Output includes:

```text
SMOKE: initialized=true
SMOKE: MainMenu loaded
SMOKE: OptionsScreen loaded
SMOKE: GM.main=true
SMOKE: GM.pc=true
SMOKE: GM.ui=true
SMOKE: GM.world=true
SMOKE: current_scene=IntroScene
SMOKE: loadData done
SMOKE: save_file_exists=true
SMOKE: raw_save_info=true
SMOKE: processTime done
```

The same test also passes in a real window with Vulkan Forward+ rendering.

### 3. Gameplay smoke test

```bash
godot --headless --path . res://tests/GameplaySmokeTest.tscn
```

Covers:

- `StageScene.Solo` with `stand` and `walk`
- `FightScene` startup with `testchar`

Result: 0 errors, both stage states and the fight scene are created.

### 4. Doll bone custom-pose regression

```bash
godot --path . res://tests/DollBonePoseTest.tscn
```

This windowed test freezes the standing animation, applies breast/butt/pregnancy/
thigh/penis/balls proportions, captures the doll viewport before and after, then
unfreezes the animation and checks that the custom layer persists.

Result:

```text
BONE_TEST: modified_DeformBreasts=(2.0, 2.0, 1.0)
BONE_TEST: modified_DeformButt=(2.4, 2.4, 1.0)
BONE_TEST: modified_Penis=(2.0, 2.0, 2.0)
BONE_TEST: stable_modified_breasts=(2.0, 2.0, 1.0)
BONE_TEST: animated_modified_breasts=(2.0, 2.0, 1.0)
BONE_TEST: belly_offset=0.70632386207581
BONE_TEST: diff_bytes=22769 same_size=true
BONE_TEST: pass_breasts=true pass_butt=true pass_penis=true pass_belly=true pass_image=true
BONE_TEST: PASS=true
```

Screenshots are written to `user://doll_bone_before.png` and
`user://doll_bone_after.png`. An independent PIL comparison reports 7,827 changed
pixels out of 115,180 (6.80%) while the animation is frozen, confirming the custom
pose is visible rather than just stored in a dictionary.

### 5. Windows export

Export templates 4.7.2 were installed and this command was run:

```bash
godot --headless --path . --export-debug "Windows Desktop" \
  build/windows/BDCC.exe
```

Result: `build/windows/BDCC.exe` (99 MB) + `BDCC.pck` (101 MB) were produced,
and the exported build ran headless for 1200 frames without errors.

Linux, Web and macOS exports were also verified:

```bash
godot --headless --path . --export-release "Linux/X11" build/linux/BDCC.x86_64
godot --headless --path . --export-release "Web" build/web/index.html
godot --headless --path . --export-release "macOS" build/mac/BDCC.zip
```

All three produced complete build outputs. The macOS preset required
`application/bundle_identifier` and ETC2/ASTC import enabled; both are now set.
Android export was not validated because the local Android SDK is not installed.

## Notes and remaining work

- **Mod compatibility is intentionally out of scope** for this branch. Existing
  3.x `.pck` mods are not expected to load.
- `.godot/imported` is tracked in Git so a fresh clone can boot without a manual
  asset-import pass. This can be replaced by a CI import step later.
- `File`/`Directory` compatibility shims live in `Util/Compat/`; they are
  deliberately temporary and can be replaced with native `FileAccess`/`DirAccess`
  calls incrementally.
- The 3D doll's 3.x `set_bone_custom_pose` behavior is now implemented as a
  persistent `SkeletonModifier3D` layer. It applies
  `rest * custom * (rest^-1 * animation_pose)` after the animation mixer, so the
  custom scales/offsets persist while the animation continues. The regression
  test above verifies this over 30 frames and after unfreezing the animation.
- The `godot-notes` editor plugin is disabled because it is a Godot 3 plugin.
  The `bone_editor` addon was not validated.
- `BDSMMachine.glb` contains an embedded texture whose UID does not match the
  extracted PNG; Godot falls back to the text path with a harmless warning.
- Export presets were renamed for Godot 4 (`Web`, `macOS`) and the GitHub
  Actions workflow now uses Godot 4.7.2, but CI has not been run in this
  environment.
