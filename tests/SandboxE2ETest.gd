extends Node
## Headless end-to-end test for the New Solace sandbox.

var _log_file:FileAccess
var _ok:bool = true

func _log(line:String) -> void:
	print(line)
	if(_log_file != null):
		_log_file.store_line(line)
		_log_file.flush()

func _check(condition:bool, label:String) -> void:
	_log("SANDBOXTEST %s=%s" % [label, str(condition).to_lower()])
	if(!condition):
		_ok = false

func _frames(count:int) -> void:
	for _i in range(count):
		await get_tree().process_frame

func _waitForScene(sceneID:String, maxFrames:int = 180) -> bool:
	for _i in range(maxFrames):
		var current = GM.main.getCurrentScene() if GM.main != null else null
		if(current != null and current.sceneID == sceneID):
			return true
		await get_tree().process_frame
	return false

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://saves"))
	_log_file = FileAccess.open("user://sandbox_e2e_test.txt", FileAccess.WRITE)
	await get_tree().process_frame
	await GlobalRegistry.registerEverything()
	var main = load("res://Game/MainScene.tscn").instantiate()
	add_child(main)
	await _frames(180)

	_check(main.sandbox != null, "sandbox_initialized")
	_check(await _waitForScene("SandboxStartScene"), "start_scene")
	GM.main.pickOption("confirmdefault", [])
	_check(await _waitForScene("CharacterCreatorScene"), "character_creator")
	GM.main.pickOption("setgender", [Gender.Female])
	await _frames(5)
	GM.main.pickOption("setpronouns", [null])
	await _frames(5)
	GM.main.pickOption("setspecies", [["feline"]])
	await _frames(5)
	GM.main.pickOption("donecreating", [])
	_check(await _waitForScene("WorldScene"), "world_scene")

	var roomCount:int = GM.world.roomDict.size()
	_check(roomCount > 900, "town_room_count")
	_check(GM.world.hasRoomID(SandboxState.HOME_SPAWN), "home_room")
	_check(GM.world.hasRoomID(SandboxState.SHOP_COUNTER), "shop_room")
	_check(GM.world.hasRoomID(SandboxState.WORK_DESK), "work_room")
	_check(GM.world.hasRoomID(SandboxState.ADULT_LOUNGE), "club_room")
	var townPath:Array = GM.world.calculatePath(SandboxState.HOME_ENTRY, SandboxState.PLAZA)
	_check(townPath.size() > 0, "town_path")

	GM.pc.setLocation(SandboxState.HOME_ENTRY)
	GM.main.reRun()
	GM.main.pickOption("roomCallback", [SandboxState.HOME_ENTRY, "home"])
	await _frames(10)
	_check(GM.pc.getLocation() == SandboxState.HOME_SPAWN, "enter_home")

	var creditsBeforeWork:int = GM.pc.getCredits()
	GM.pc.setLocation(SandboxState.WORK_ENTRY)
	GM.main.reRun()
	GM.main.pickOption("roomCallback", [SandboxState.WORK_ENTRY, "work"])
	await _frames(10)
	_check(GM.pc.getLocation() == "sb_work_4_6", "enter_work")
	GM.pc.setLocation(SandboxState.WORK_DESK)
	GM.main.reRun()
	GM.main.pickOption("roomCallback", [SandboxState.WORK_DESK, "work"])
	_check(await _waitForScene("SandboxWorkScene"), "work_scene")
	GM.main.pickOption("work", ["shift"])
	await _frames(10)
	_check(GM.pc.getCredits() == creditsBeforeWork + 80, "work_pay")
	_check(GM.main.sandbox.getNeed("energy") < 80.0, "work_energy_cost")
	GM.main.pickOption("endthescene", [])
	await _waitForScene("WorldScene")

	var creditsBeforeShop:int = GM.pc.getCredits()
	GM.main.sandbox.setNeed("hunger", 80.0)
	GM.pc.setLocation(SandboxState.SHOP_ENTRY)
	GM.main.reRun()
	GM.main.pickOption("roomCallback", [SandboxState.SHOP_ENTRY, "shop"])
	await _frames(10)
	_check(GM.pc.getLocation() == "sb_shop_4_6", "enter_shop")
	GM.pc.setLocation(SandboxState.SHOP_COUNTER)
	GM.main.reRun()
	GM.main.pickOption("roomCallback", [SandboxState.SHOP_COUNTER, "shop"])
	_check(await _waitForScene("SandboxShopScene"), "shop_scene")
	GM.main.pickOption("buy_meal", [])
	await _frames(10)
	_check(GM.pc.getCredits() == creditsBeforeShop - 15, "shop_cost")
	_check(GM.main.sandbox.getNeed("hunger") < 50.0, "meal_hunger")
	GM.main.pickOption("endthescene", [])
	await _waitForScene("WorldScene")

	var dayBeforeSleep:int = GM.main.getDays()
	GM.pc.setLocation("sb_home_2_2")
	GM.main.reRun()
	GM.main.pickOption("roomCallback", ["sb_home_2_2", "sleep"])
	_check(await _waitForScene("SandboxRestScene"), "rest_scene")
	_check(GM.main.getDays() == dayBeforeSleep + 1, "sleep_next_day")
	_check(GM.main.sandbox.getNeed("energy") >= 99.0, "sleep_energy")
	GM.main.pickOption("endthescene", [])
	await _waitForScene("WorldScene")

	GM.main.timeOfDay = 10 * 60 * 60
	GM.main.sandbox.setupNPCs()
	_check(GM.main.IS.getPawn("eliza").getLocation() == SandboxState.SHOP_COUNTER, "npc_eliza_morning")
	_check(GM.main.IS.getPawn("alexrynard").getLocation() == SandboxState.WORK_DESK, "npc_alex_morning")
	_check(GM.main.IS.getPawn("tavi").getLocation() == SandboxState.PARK, "npc_tavi_morning")
	GM.main.timeOfDay = 20 * 60 * 60
	GM.main.sandbox.setupNPCs()
	_check(GM.main.IS.getPawn("tavi").getLocation() == SandboxState.ADULT_LOUNGE, "npc_tavi_evening")
	_check(GM.main.IS.getPawn("nova").getLocation() == SandboxState.CLUB_LOUNGE, "npc_nova_evening")

	GM.main.timeOfDay = 10 * 60 * 60
	GM.main.sandbox.setupNPCs()
	GM.pc.setLocation(SandboxState.SHOP_COUNTER)
	GM.main.reRun()
	var affectionBefore:float = GM.main.RS.getAffection("pc", "eliza")
	var socialBefore:float = GM.main.sandbox.getNeed("social")
	var talkScene = GM.main.runScene("SandboxNPCMenuScene")
	await _frames(10)
	GM.main.pickOption("talk", ["eliza"])
	await _frames(10)
	_check(GM.main.RS.getAffection("pc", "eliza") > affectionBefore, "npc_talk_affection")
	_check(GM.main.sandbox.getNeed("social") < socialBefore, "npc_talk_social")
	GM.main.pickOption("endthescene", [])
	await _waitForScene("WorldScene")

	GM.pc.setLocation(SandboxState.PLAZA)
	GM.main.reRun()
	var encounterType:String = GM.main.sandbox.maybeGetEncounter()
	_check(encounterType == "plaza", "first_encounter")
	GM.main.runScene("SandboxEncounterScene", [encounterType])
	await _frames(10)
	GM.main.pickOption("plaza_help", [])
	await _frames(10)
	_check(GM.main.getCurrentScene().state == "result", "encounter_result")
	GM.main.pickOption("endthescene", [])
	await _waitForScene("WorldScene")

	GM.main.timeOfDay = 20 * 60 * 60
	GM.main.RS.setAffection("pc", "tavi", 0.5, false, false)
	GM.pc.setLocation(SandboxState.ADULT_LOUNGE)
	GM.main.sandbox.setupNPCs()
	GM.main.reRun()
	GM.main.runScene("SandboxAdultScene")
	await _frames(10)
	GM.main.pickOption("continue", [])
	_check(await _waitForScene("GenericSexScene"), "adult_scene_started")
	var adultScene = GM.main.getCurrentScene()
	adultScene.doDebugAction("forceEnd", [])
	GM.main.pickOption("endthescene", [])
	_check(await _waitForScene("WorldScene"), "adult_scene_returned")
	_check(GM.main.sandbox.adultCompleted, "adult_completed")

	var savedLocation:String = GM.pc.getLocation()
	var savedDay:int = GM.main.getDays()
	var savedCredits:int = GM.pc.getCredits()
	var saveData:Dictionary = SAVE.saveData()
	SAVE.loadData(saveData)
	await _frames(90)
	_check(GM.main.sandbox != null, "save_sandbox")
	_check(GM.pc.getLocation() == savedLocation, "save_location")
	_check(GM.main.getDays() == savedDay, "save_day")
	_check(GM.pc.getCredits() == savedCredits, "save_credits")
	_check(GM.main.sandbox.adultCompleted, "save_adult_flag")

	for _i in range(30):
		GM.main.startNewDay()
	_check(GM.main.getDays() == savedDay + 30, "thirty_day_cycle")
	_check(GM.main.IS.getPawns().size() == SandboxState.NPC_IDS.size() + 1, "sandbox_pawn_count")

	_log("SANDBOXTEST PASS=%s" % str(_ok).to_lower())
	if(_log_file != null):
		_log_file.close()
	get_tree().quit(0 if _ok else 1)
