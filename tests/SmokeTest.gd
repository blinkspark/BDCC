extends Node
## Headless smoke test for the Godot 4 migration.
## Run with:
##   godot --headless --path <repo> res://tests/SmokeTest.tscn

func _ready() -> void:
	print("SMOKE: start")
	await get_tree().process_frame
	print("SMOKE: registering registry")
	await GlobalRegistry.registerEverything()
	print("SMOKE: initialized=", GlobalRegistry.isInitialized)

	var menu := load("res://UI/MainMenu/MainMenu.tscn") as PackedScene
	assert(menu != null, "MainMenu did not load")
	var menuInstance = menu.instantiate()
	add_child(menuInstance)
	for i in range(30):
		await get_tree().process_frame
	print("SMOKE: MainMenu loaded")
	menuInstance.queue_free()

	var optionsScene := load("res://UI/Options/OptionsScreen.tscn") as PackedScene
	assert(optionsScene != null, "OptionsScreen did not load")
	var optionsInstance = optionsScene.instantiate()
	add_child(optionsInstance)
	for i in range(30):
		await get_tree().process_frame
	print("SMOKE: OptionsScreen loaded")
	optionsInstance.queue_free()

	var creatorScene := load("res://UI/QuickCharacterCreator/QuickCharacterCreator.tscn") as PackedScene
	assert(creatorScene != null, "QuickCharacterCreator did not load")
	var creatorInstance = creatorScene.instantiate()
	add_child(creatorInstance)
	for i in range(45):
		await get_tree().process_frame
	print("SMOKE: QuickCharacterCreator loaded")
	creatorInstance.queue_free()

	var loadScreenScene := load("res://UI/MainMenu/LoadGameScreen.tscn") as PackedScene
	assert(loadScreenScene != null, "LoadGameScreen did not load")
	var loadScreenInstance = loadScreenScene.instantiate()
	add_child(loadScreenInstance)
	for i in range(30):
		await get_tree().process_frame
	print("SMOKE: LoadGameScreen loaded")
	loadScreenInstance.queue_free()

	var packed := load("res://Game/MainScene.tscn") as PackedScene
	assert(packed != null, "MainScene did not load")
	var main = packed.instantiate()
	add_child(main)
	print("SMOKE: MainScene added")

	for i in range(120):
		await get_tree().process_frame

	print("SMOKE: GM.main=", GM.main != null)
	print("SMOKE: GM.pc=", GM.pc != null)
	print("SMOKE: GM.ui=", GM.ui != null)
	print("SMOKE: GM.world=", GM.world != null)
	if GM.main != null:
		var current = GM.main.getCurrentScene()
		print("SMOKE: current_scene=", current)
	if GM.pc != null:
		print("SMOKE: pc_name=", GM.pc.getName())

	var data = SAVE.saveData()
	print("SMOKE: save_keys=", data.keys())
	print("SMOKE: player_keys=", data.get("player", {}).keys())
	SAVE.loadData(data)
	print("SMOKE: loadData done")
	var testSavePath = "user://saves/smoke_test.save"
	SAVE.saveGame(testSavePath)
	print("SMOKE: save_file_exists=", FileAccess.file_exists(testSavePath))
	var rawInfo = SAVE.loadGameInformationFromSaveRaw(testSavePath)
	print("SMOKE: raw_save_info=", rawInfo != null)
	GM.main.processTime(60)
	for i in range(30):
		await get_tree().process_frame
	print("SMOKE: processTime done")

	print("SMOKE: done")
	get_tree().quit()
