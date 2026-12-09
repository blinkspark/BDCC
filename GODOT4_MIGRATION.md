# Godot 4 migration status

Branch: `godot4-migration`  
Engine: **Godot 4.7.2 stable**

The `main` branch remains on Godot 3.6.x. This branch is the Godot 4 port and is a
one-way fork of the upstream 3.x codebase.

Accepted platforms: Windows, Linux, Web and Android, each run with rendered 3D.
macOS builds and smoke tests are kept green, but macOS hardware 3D is out of
scope by project decision. 3.x mod compatibility is also out of scope.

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
godot --headless --path . --export-release "Windows Desktop" \
  build/windows/BDCC.exe
```

Result: `build/windows/BDCC.exe` (105 MB) + `BDCC.pck` (101 MB).

The exported build was then launched as a real window and driven through the
main menu into `IntroScene`. Verified visually and via an in-game debug probe:

- Main menu title, warning banner, patron list and all button labels render.
- `New game` creates the player and starts `IntroScene`.
- The intro dialogue renders with bold/italic BBCode and the actor name.
- The map, stat panel, status effects and action buttons render.
- The `Options` screen and the `Load game` screen (save list, action buttons and
  the import-save popup) render correctly.
- The 3D doll viewport renders the standing player and, after `Take a seat`,
  switches to the sitting animation in the interrogation room.
- No script errors and no `stage scene ... wasn't found` messages in the export
  log; stage scene registration completed in ~1.5 s from the packed build.

The same flow was verified with both the default Vulkan Forward+ renderer and
`--rendering-method gl_compatibility`.

The touch-friendly horizontal layout was also verified in the exported build
(Options → Interface → Touch-friendly layout). Its compact map/time label was
clipped at the 200 px map panel width; the label font is now 12 px so the full
location name fits.

### 6. Exported gameplay regression

`tests/ExportGameplayTest.tscn` runs quests, an old save, a combat win and
fullscreen switching inside a real exported build. To run it, temporarily set
`run/main_scene="res://tests/ExportGameplayTest.tscn"` in `project.godot`,
export and launch; results are written to `user://export_gameplay_test.txt`.
Restore the main scene afterwards.

Result from the Windows release export:

```text
EXPORTTEST registry init=true ms=21993 quests=21
EXPORTTEST main main=true pc=true ui=true qs=true
EXPORTTEST quests=["EscapeQuest", "TestQuest", "WorkInMinesQuest", ...]
EXPORTTEST quest escape_active=true mines_done_before=false mines_done_after=true
EXPORTTEST quest_scene id=TaviTalkScene scene=true completed=true
EXPORTTEST quest_scene2 id=TaviQuest2Start scene=true started=true
EXPORTTEST quest_scene_chain id=FirstTimeInMinesScene scene=true steps=4 applied=4 completed=true ended=true
EXPORTTEST quest_scene_chain id=VionSolvesRush scene=true steps=7 applied=7 completed=true ended=true
EXPORTTEST quest_scene_chain id=articaLastQuest2Scene scene=true steps=7 applied=7 completed=true ended=true
EXPORTTEST quest_scene_chain id=AlexRynardPantiesQuestGivePanties scene=true steps=5 applied=5 completed=true ended=true
EXPORTTEST quest_scene_chain id=DrugDenKidlat8Scene scene=true steps=4 applied=4 completed=true ended=true
EXPORTTEST quest_scene_chain id=DomM0RahiBreakAfterScene scene=true steps=4 applied=4 completed=true ended=true
EXPORTTEST quest_scene_chain id=rahiMilestone8Scene scene=true steps=9 applied=9 completed=true ended=true
EXPORTTEST quest_scene_chain id=AlexCh2s5FinalScene scene=true steps=14 applied=14 completed=true ended=true
EXPORTTEST quest_scene_chain id=Eliza7EndingScene scene=true steps=6 applied=6 completed=true ended=true
EXPORTTEST quest_scene_chain id=PSElizaTentaclesGiveEgg scene=true steps=1 applied=1 completed=true ended=true
EXPORTTEST quest_scene_chain id=AvyFinalArenaBattleScene scene=true steps=9 applied=9 completed=true ended=true
EXPORTTEST quest_scene_chain id=MirriRank6Scene scene=true steps=14 applied=14 completed=true ended=true
EXPORTTEST blacktail_rep_level=6
EXPORTTEST quest_scene_chain id=Ch2e1MedicalCheckup scene=true steps=10 applied=10 completed=true ended=true
EXPORTTEST quest_scene_chain id=Ch2a2CorridorScene scene=true steps=6 applied=6 completed=true ended=true
EXPORTTEST quest_scene_chain id=Ch5s1PlanningScene scene=true steps=6 applied=6 completed=true ended=true
EXPORTTEST quest_scene_chain id=Ch5s6TaviCaptainScene scene=true steps=27 applied=27 completed=true ended=true
EXPORTTEST quest_scene_chain id=Ch7s2aAloneScene scene=true steps=18 applied=18 completed=true ended=true
EXPORTTEST quest_scene_followup id=Ch7s3CaptainScene scene=true steps=7 applied=7 completed=true ended=true
EXPORTTEST quest_chain_all_completed=true
EXPORTTEST multi_save_created i=0 day=1 path=user://saves/ci_long_0.save
EXPORTTEST multi_save_created i=1 day=2 path=user://saves/ci_long_1.save
EXPORTTEST multi_save_created i=2 day=3 path=user://saves/ci_long_2.save
EXPORTTEST multi_save_created i=3..59 day=4..60
EXPORTTEST multi_save_loaded i=0 day=1 expected_day=1 quests_ok=true
EXPORTTEST multi_save_loaded i=1 day=2 expected_day=2 quests_ok=true
EXPORTTEST multi_save_loaded i=2 day=3 expected_day=3 quests_ok=true
EXPORTTEST multi_save_loaded i=3..59 day=4..60 expected_day=4..60 quests_ok=true
EXPORTTEST multi_save_all_ok=true
EXPORTTEST save_loaded source=legacy name=Neal loc=cellblock_pink_playercell day=1 version=2.0
EXPORTTEST daily_cycle i=0 day_before=1 day_after=2 pawns_before=25 pawns_after=24
EXPORTTEST daily_cycle i=1 day_before=2 day_after=3 pawns_before=24 pawns_after=24
EXPORTTEST daily_cycle i=2 day_before=3 day_after=4 pawns_before=24 pawns_after=28
EXPORTTEST daily_cycle i=3..59 day_before=4..60 day_after=5..61
EXPORTTEST daily_cycle_all_ok=true
EXPORTTEST fight scene=true state= battle=
EXPORTTEST fight_after_attack state=playerMustDodge battle= enemy_pain=15 enemy_lust=0 pc_stamina=100
EXPORTTEST fight_after_instantwin state=win battle=win ended=lust
EXPORTTEST display_modes skipped headless
EXPORTTEST PASS=true
```

The real-attack turn exposed a bad test-character attack ID (`simplelustattack`, which
does not exist in the registry). `Characters/TestCharacter.gd` now uses the existing
`slapTitsAttack`; the test log above has no script errors.

The test uses `user://saves/quicksave.save` when present (Godot 3-era, version 2).
Otherwise it creates `user://saves/ci_e2e.save` and loads that. Display-mode
switching is skipped when `DisplayServer.get_name()` is `headless`.

Every one of the 21 registered quests is now completed by playing its real
scene instead of only setting its flag:

- `TaviTalkScene` (`TaviAppleQuest`) and `TaviQuest2Start` (`Tavi_Quest2Started`)
- `FirstTimeInMinesScene` (`WorkInMinesQuest`)
- `VionSolvesRush` (`DealingWithRush`)
- `articaLastQuest2Scene` (`ArticaLastQuest`)
- `AlexRynardPantiesQuestGivePanties` (`PortalPantiesQuest`)
- `DrugDenKidlat8Scene` (`KidlatQuest`)
- `DomM0RahiBreakAfterScene` (`DomRouteIntroQuest`)
- `rahiMilestone8Scene` (`RahiSlaveryQuest`)
- `AlexCh2s5FinalScene` (`SaveAlexQuest`)
- `Eliza7EndingScene` (`ElizaQuest`)
- `PSElizaTentaclesGiveEgg` (`PSElizaTentaclesQuest`)
- `AvyFinalArenaBattleScene` (`AvyArenaQuest`)
- `MirriRank6Scene` (`BlacktailQuest`, `repLevel` reaches 6)
- `Ch2e1MedicalCheckup` (`Ch2ElizaQuest`)
- `Ch2a2CorridorScene` (`Ch2AlexQuest`)
- `Ch5s1PlanningScene` (`Ch3TaviQuest`)
- `Ch5s6TaviCaptainScene` (`Ch5TaviQuest`)
- `Ch7s2aAloneScene` plus `Ch7s3CaptainScene` (`EscapeQuest` and `Ch6TaviQuest`)

The test now verifies both the completion flag and that the target scene
actually reached `endScene()`. It auto-resolves nested combat, loot and parade
scenes by instant-winning fights, taking loot and skipping leashed walks. The
scripted 21-quest chain remains as a fallback check. It creates sixty saves on
days 1-60, reloads each and checks the day plus the completed quest chain.
After loading the legacy cellblock save, it runs sixty real `startNewDay()`
cycles and checks that the day advances and the morning pawn wave produces
pawns.

During this export run the following Godot 4-specific issues were found and
fixed:

- Godot 4 does not automatically call a base `_init()` when an item subclass
  overrides `_init()`. All 129 item constructors now call `super._init()`, so
  `ItemBase` generates `itemState`, `restraintData` and `fluids`. Loading the
  Godot 3-era save exposed this on the inmate uniform/collar; before the fix
  the uniform doll rig and collar `canStruggle` checks received null state.
- `EngineerGenerator`, `GuardGenerator` and `NurseGenerator` called their own
  `pickSmallDescription()` recursively instead of `super.pickSmallDescription()`.
  This caused a 1024-frame GDScript stack overflow during the morning pawn wave;
  fixed in all three generators.
- Custom stage animation state machine keys had a `-loop` suffix while the scene
  scripts, transitions and `start_node` used the unsuffixed names. Removed the
  suffix from 128 stage scene files, fixing `Beg_1 is not found current state`
  and related animation errors.
- `BuffArms.tscn` and `CanineHead.tscn` still referenced Godot 3
  `res://.import/*.stex` texture subresources. Replaced them with the source
  PNG `ExtResource` textures.
- `OrificeTightness` now returns 0 when a bodypart exists but its orifice is
  null; this was exposed after ~24 simulated days.
- `Bodypart.clearOrificeFluids()` no longer asserts when a bodypart (for
  example the head) has no orifice; the public API is now a no-op instead of
  aborting the shower goal during long simulations.
- The fast breastfeed goals null-check the breasts bodypart's fluid container,
  which can be null for characters that have breasts but no lactation fluid.
- `CombatDollInstance` used the removed Godot 3 `AnimationNodeTransition.current`
  property. It now sets `transition_request` to the input name
  (`Standing-loop`, `StandingCombat-loop`, `state N`), matching Godot 4's
  animation tree API.
- Godot 3 `Viewport.UPDATE_ALWAYS` was enum value 3. In Godot 4 that value is
  `UPDATE_WHEN_PARENT_VISIBLE`, while `UPDATE_ALWAYS` is 4. The player panel,
  map/time panel and five editor viewports now use 4. This is the correct
  always-update semantics; it did not by itself make the 3D doll visible on
  the Apple Software Renderer runner.

- `RichTextLabel.fit_content_height` is a Godot 3 property. Godot 4 uses
  `fit_content`; without it the label height stayed at 0 and all dialogue text
  was invisible. Replaced in all 22 affected scenes.
- Godot 4 `Window` nodes default to `visible = true`. Popup windows inherited
  from Godot 3 therefore appeared at startup (e.g. `FlagEditWindow`, the
  troubleshooting alert and the CrotchCode editors). They now start hidden.
- `BetterButton` decided between plain button text and its internal `Label`
  based on `size.y` during `_ready`. In exported builds the initial size was the
  unlaid-out scene rect, so the label mode was chosen and then clipped to 8 px.
  The button now re-evaluates after layout via the `resized` signal.
- Main game-screen choice buttons were only 26 px tall with the default 16 px
  font, which made the character-creator and pronoun choices hard to read on
  large windows. `GameUI` now forces a 64 px height and 20 px font for the
  bottom choice and extra buttons; long labels wrap to two lines. The main menu
  and options screens keep their original button sizing.
- Binary scene export loses the inherited anchors of instanced `Control` roots
  (the `CustomViewportControl` in `PlayerPanel` became 0×0, collapsing the doll
  SubViewport to 2×2). `CustomViewportControl` now fills a non-container parent
  and keeps the SubViewport size in sync in code, which survives export.
- `LaunchScreen` called `change_scene_to_file()` directly from `_ready`, which
  produced `remove_child()` "parent node is busy" errors. It is now deferred.

Linux, Web and macOS exports were also verified:

```bash
godot --headless --path . --export-release "Linux/X11" build/linux/BDCC.x86_64
godot --headless --path . --export-release "Web" build/web/index.html
godot --headless --path . --export-release "macOS" build/mac/BDCC.zip
```

All three produced complete build outputs. The macOS preset required
`application/bundle_identifier` and ETC2/ASTC import enabled; both are now set.
The Web build was loaded in a Chrome app window with real WebGL and a separate
headless Chrome run; the main menu, New Game, `IntroScene` dialogue/3D doll and
the `Take a seat` keyboard action were verified in the browser.

### 7. Android export

An Android release APK was built with the local debug keystore (temporary
`x86_64=true` in the preset so it runs on the emulator):

```bash
godot --headless --path . --export-release "Android" build/android/BDCC.apk
```

Result: signed with APK Signature Scheme v2/v3, containing
`arm64-v8a`, `armeabi-v7a` and `x86_64`. Installed and launched on a fresh
Android 15 x86_64 emulator:

- Main menu and touch layout render correctly; no startup tooltip or stray popup.
- New game → `IntroScene`: dialogue, 3D doll, map, stats and compact map/time
  label all render; the stage scene registers without errors.
- Take a seat → interrogation room, sitting doll and character-name input.
- `Q.save` writes a save; after force-stop and relaunch, `Resume` reloads it.
- No script errors or fatal errors. The first launch recompiles the shader cache
  (expected). The optional external `custom_skins` folder is now skipped
  silently when it does not exist instead of logging a path error.

### 8. GitHub Actions CI

The updated workflow runs the four exports plus headless runtime smoke tests:

- Linux: exports the normal retail binary plus `SmokeTest`, `GameplaySmokeTest`
  and `ExportGameplayTest` smoke builds. The normal binary is launched headless
  and logs both `LaunchScreen: No mod order is found` and `GlobalRegistry fully
  initialized`; the smoke logs end with `SMOKE: done` / `GAMEPLAY: done` /
  `EXPORTTEST PASS=true`.
- macOS: the Linux container exports the normal `.app` and a `SmokeTest`-main
  `.app`; a `macos-15-intel` job downloads both and launches the normal app
  headless, checking the LaunchScreen and registry markers, then runs the smoke
  app to `SMOKE: done`.
- `-skip-launcher` is a user command-line argument that forces the normal
  LaunchScreen through LoadingScreen for headless checks.
- Windows and Web exports are built and uploaded as artifacts; the Web Pages
  deployment is gated to the upstream `dev` branch, so fork runs only upload the
  Web artifact.

Run `48192176722` (commit `c6f4592ff`) completed successfully with all five
jobs green, including the macOS GUI session. The Linux job covers all 21 quests via
real-scene playthrough, sixty-day multi-save/load, sixty `startNewDay()`
morning-wave cycles and the Xvfb GUI screenshot; the macOS job additionally
launches the normal `.app` without `--headless`.

### 9. Linux interactive GUI

The Linux CI job also launches the normal retail binary under Xvfb with Mesa
software GL and sends New game input. It waits for the menu, then captures the
root window. The artifact `bdcc-linux-interactive` contains the screenshot and
runtime log.

```text
INTERACTIVE window=...
INTERACTIVE screenshot_colors=...
GlobalRegistry fully initialized in: 18.025689 seconds
Starting scene id=IntroScene Args=[]
```

The screenshot shows the actual IntroScene with dialogue, map and stats.
The container falls back to the dummy audio driver (no audio device), which is
expected in CI.

### 10. macOS interactive GUI

The macOS job launches the normal `.app` without `--headless`, sends a New game
CGEvent and captures the screen with `screencapture`. Because the GitHub runner
uses Apple Software Renderer and has no Vulkan device, the GUI run uses
`--rendering-method gl_compatibility`; the default Vulkan GUI crashes on this
runner.

```text
GlobalRegistry fully initialized in: 78.944004 seconds
Starting scene id=IntroScene Args=[]
```

The artifact `bdcc-macos-interactive` contains the menu and IntroScene
screenshots. The macOS GUI reached the real IntroScene and rendered the
dialogue, map and stats. Under the Apple Software Renderer the 3D doll
SubViewport is black.

**macOS hardware 3D is explicitly out of scope for this branch by project
decision.** The macOS build and runtime smoke are kept green so the port does
not regress, but acceptance does not depend on a real Mac with a hardware
Vulkan/Metal device. The macOS CI runner is an Apple Software Renderer VM with
no Vulkan device; the fork cannot use the arm64 macOS runner configuration, so
the Intel `macos-15-intel` label is used for the smoke job. If macOS hardware
3D is revisited later, launch the normal `.app` without `--rendering-method`
and check the IntroScene doll on real hardware.

### 11. New Solace sandbox

The default new-game flow is now a single-player life-simulation sandbox while
keeping the original grid-map interface and scene presentation:

- `SandboxStartScene` collects a name and reuses `CharacterCreatorScene`.
- `SandboxTown` is a 32×32 walkable grid with residential, commercial, work,
  park, plaza and club districts. Interiors are separate small grids.
- `SandboxState` owns hunger, energy, hygiene, mood and social needs, persistent
  sandbox flags and the five resident NPC schedules.
- `SandboxPawnType` prevents the old prison encounter AI from taking over the
  sandbox residents; they follow time-of-day schedules instead.
- Work, shopping, rest, NPC conversation, one-time exploration encounters and one
  consensual adult interaction are available through the existing scene stack.
- Save version 3 stores the sandbox state. Classic story scenes remain registered
  and are used by `ExportGameplayTest` through `classicModeForTests`, but normal
  new games no longer auto-start `IntroScene`.

Sandbox acceptance is Web-only: headless sandbox E2E plus a real Web export and
browser smoke. Windows, Linux, Android and macOS runtime validation are not part
of sandbox acceptance.

Verification completed on branch `neo`:

```text
SANDBOXTEST PASS=true
SANDBOXTEST thirty_day_cycle=true
SANDBOXTEST sandbox_pawn_count=true
SMOKE: done
GAMEPLAY: done
EXPORTTEST PASS=true
```

The exported Web sandbox test printed `SANDBOXTEST PASS=true` in Chromium with
zero console errors. The browser run covered character creation, town navigation,
work, shopping, sleep, NPC schedules, conversation, an exploration encounter, the
adult interaction return path, save/load and thirty simulated days.

## Notes and remaining work

- **Mod compatibility is intentionally out of scope** for this branch. Existing
  3.x `.pck` mods are not expected to load.
- **macOS hardware 3D is intentionally out of scope.** Windows, Linux, Web and
  Android were run with rendered 3D; the macOS `.app` is built and smoke-tested
  but the CI software renderer cannot validate hardware Vulkan/Metal.
- `.godot/imported` is tracked in Git so a fresh clone can boot without a manual
  asset-import pass. This can be replaced by a CI import step later.
- `File`/`Directory` compatibility shims live in `Util/Compat/`; they are
  deliberately temporary and can be replaced with native `FileAccess`/`DirAccess`
  calls incrementally. Exported packs list converted resources as
  `Name.tscn.remap`; `Directory.get_next()` strips the suffix so the original
  folder scans (stage scenes, map floors, datapacks) keep working.
- The 3D doll's 3.x `set_bone_custom_pose` behavior is now implemented as a
  persistent `SkeletonModifier3D` layer. It applies
  `rest * custom * (rest^-1 * animation_pose)` after the animation mixer, so the
  custom scales/offsets persist while the animation continues. The regression
  test above verifies this over 30 frames and after unfreezing the animation.
- `godot-notes` and `bone_editor` were Godot 3 editor plugins. They are formally
  dropped from this branch: both were disabled, no game code references them,
  and porting editor-only tooling is out of scope. They remain available in the
  upstream 3.x history.
- `BDSMMachine.glb` contains an embedded texture whose UID does not match the
  extracted PNG; Godot falls back to the text path with a harmless warning.
- Export presets were renamed for Godot 4 (`Web`, `macOS`) and the GitHub
  Actions workflow uses Godot 4.7.2. Linux and macOS exported builds now run
  the headless smoke tests in CI, and the latest run is green.
