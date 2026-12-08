extends Node
## Exported-build end-to-end regression test: new game, quests, combat, save
## loading and display modes. Run by temporarily setting this scene as the
## project main scene, exporting, and launching the export. Results are written
## to user://export_gameplay_test.txt. A PASS line and exit code are emitted for
## CI use.

var _log_file: FileAccess

func _log(line: String) -> void:
	print(line)
	if _log_file != null:
		_log_file.store_line(line)
		_log_file.flush()

func _frames(count: int) -> void:
	for _i in range(count):
		await get_tree().process_frame

func _ready() -> void:
	_log_file = FileAccess.open("user://export_gameplay_test.txt", FileAccess.WRITE)
	_log("EXPORTTEST start")
	await get_tree().process_frame
	var passed := true

	var started := Time.get_ticks_msec()
	await GlobalRegistry.registerEverything()
	_log("EXPORTTEST registry init=%s ms=%d quests=%d" % [
		GlobalRegistry.isInitialized, Time.get_ticks_msec() - started,
		GlobalRegistry.getQuests().size()])
	if not GlobalRegistry.isInitialized:
		passed = false

	var main = load("res://Game/MainScene.tscn").instantiate()
	add_child(main)
	await _frames(120)
	_log("EXPORTTEST main main=%s pc=%s ui=%s qs=%s" % [
		GM.main != null, GM.pc != null, GM.ui != null, GM.QS != null])
	if GM.main == null or GM.pc == null or GM.ui == null or GM.QS == null:
		passed = false

	if GM.QS != null:
		_log("EXPORTTEST quests=%s" % [GM.QS.getQuests().keys()])
		var escape_active: bool = GM.QS.isActive("EscapeQuest")
		var mines_done_before: bool = GM.QS.isCompleted("WorkInMinesQuest")
		GM.main.setFlag("Mining_IntroducedToMinning", true)
		var mines_done_after: bool = GM.QS.isCompleted("WorkInMinesQuest")
		_log("EXPORTTEST quest escape_active=%s mines_done_before=%s mines_done_after=%s" % [
			escape_active, mines_done_before, mines_done_after])
		GM.main.setFlag("Mining_IntroducedToMinning", false)
		if not escape_active or not mines_done_after:
			passed = false
	else:
		passed = false

	var save_path := "user://saves/quicksave.save"
	var using_fallback := false
	if not FileAccess.file_exists(save_path):
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://saves"))
		save_path = "user://saves/ci_e2e.save"
		var save_file := FileAccess.open(save_path, FileAccess.WRITE)
		if save_file != null:
			save_file.store_line(JSON.stringify(SAVE.saveData(), "\t", true))
			save_file.close()
			using_fallback = true
			_log("EXPORTTEST save_created path=%s" % save_path)
		else:
			_log("EXPORTTEST save_create_failed path=%s" % save_path)
			passed = false

	if FileAccess.file_exists(save_path):
		SAVE.loadGame(save_path)
		await _frames(60)
		_log("EXPORTTEST save_loaded source=%s name=%s loc=%s day=%s version=%s" % [
			"created" if using_fallback else "legacy",
			GM.pc.getName(), GM.pc.getLocation(), GM.main.getDays(),
			SAVE.getLoadedSavefileVersion()])
		if GM.pc == null or GM.pc.getName().is_empty():
			passed = false
	else:
		_log("EXPORTTEST save_missing path=%s" % save_path)
		passed = false

	var fight = GM.main.runScene("FightScene", ["testchar"])
	await _frames(120)
	_log("EXPORTTEST fight scene=%s state=%s battle=%s" % [
		fight != null, fight.state if fight != null else "null",
		fight.battleState if fight != null else "null"])
	if fight != null:
		var usable_attack = null
		for entry in GM.pc.getAttacks(fight.battleName):
			var attack_data: Dictionary = entry if entry is Dictionary else {"attackID": entry}
			var attack = GlobalRegistry.getAttack(attack_data["attackID"])
			if attack != null and attack.category == Attack.Category.Physical and attack.canUse(GM.pc, fight.enemyCharacter, attack_data):
				usable_attack = attack_data
				break
		if usable_attack != null:
			fight._react("doattack", [usable_attack])
			await _frames(120)
			_log("EXPORTTEST fight_after_attack state=%s battle=%s enemy_pain=%s enemy_lust=%s pc_stamina=%s" % [
				fight.state, fight.battleState, fight.enemyCharacter.pain,
				fight.enemyCharacter.lust, GM.pc.stamina])
		else:
			_log("EXPORTTEST fight_no_usable_physical_attack")
			passed = false
		fight.doDebugAction("instantWin")
		await _frames(120)
		_log("EXPORTTEST fight_after_instantwin state=%s battle=%s ended=%s" % [
			fight.state, fight.battleState, fight.battleEndedHow])
		if fight.battleState != "win":
			passed = false
	else:
		passed = false

	if DisplayServer.get_name() != "headless":
		var old_mode := DisplayServer.window_get_mode()
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		await _frames(10)
		_log("EXPORTTEST fullscreen mode=%s size=%s window=%s" % [
			DisplayServer.window_get_mode(), DisplayServer.window_get_size(), get_window().size])
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		await _frames(10)
		_log("EXPORTTEST windowed mode=%s size=%s old_mode=%s" % [
			DisplayServer.window_get_mode(), DisplayServer.window_get_size(), old_mode])
	else:
		_log("EXPORTTEST display_modes skipped headless")

	_log("EXPORTTEST PASS=%s" % passed)
	if _log_file != null:
		_log_file.close()
		_log_file = null
	get_tree().quit(0 if passed else 1)
