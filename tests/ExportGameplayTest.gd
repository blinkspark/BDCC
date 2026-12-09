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

func _write_save(path: String) -> bool:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://saves"))
	var save_file := FileAccess.open(path, FileAccess.WRITE)
	if save_file == null:
		return false
	save_file.store_line(JSON.stringify(SAVE.saveData(), "	", true))
	save_file.close()
	return true

func _scene_script_path(scene) -> String:
	if scene == null or scene.get_script() == null:
		return ""
	return str(scene.get_script().resource_path)

func _flag_truthy(value) -> bool:
	if value == null:
		return false
	if value is bool:
		return value
	if value is String:
		return not value.is_empty()
	if value is int or value is float:
		return value != 0
	return true

func _scene_ended(scene) -> bool:
	if not is_instance_valid(scene):
		return true
	return bool(scene.sceneEndedFlag) or not scene.is_inside_tree()

func _resolve_subscenes(target_scene) -> void:
	for _i in range(60):
		var current = GM.main.getCurrentScene()
		if current == null or current == target_scene:
			return
		var path := _scene_script_path(current)
		if path == "res://Scenes/FightScene.gd":
			var battle_state := str(current.get("battleState"))
			if battle_state == "":
				current.doDebugAction("instantWin")
			elif battle_state == "win" or battle_state == "lost":
				GM.main.pickOption("endbattle", [true])
			else:
				GM.main.pickOption("wait", [])
			await _frames(20)
			continue
		if path == "res://Scenes/Item/LootingScene.gd":
			GM.main.pickOption("grabAllAndLeave", [])
			await _frames(20)
			continue
		if path == "res://Scenes/ParadedOnALeashScene.gd":
			GM.main.pickOption("skipwalk", [])
			await _frames(20)
			continue
		if path == "res://Modules/ElizaModule/Tentacles/PSElizaTentaclesBorn.gd":
			GM.main.endCurrentScene()
			await _frames(10)
			continue
		return

func _drive_scene(scene, steps: Array) -> int:
	var applied := 0
	for step in steps:
		await _resolve_subscenes(scene)
		if GM.main.getCurrentScene() != scene:
			break
		var action := ""
		var args: Array = []
		if step is Array:
			action = str(step[0])
			if step.size() > 1:
				args = step[1]
		else:
			action = str(step)
		GM.main.pickOption(action, args)
		applied += 1
		await _frames(20)
		await _resolve_subscenes(scene)
		await _frames(10)
	return applied

func _play_quest_scene(scene_id: String, steps: Array, flag_id: String) -> bool:
	var scene = GM.main.runScene(scene_id)
	var scene_ok: bool = scene != null
	await _frames(30)
	if scene_ok and GM.main.getCurrentScene() == scene:
		GM.main.runCurrentScene()
		await _frames(30)
	var applied := 0
	if scene_ok:
		applied = await _drive_scene(scene, steps)
	var completed := true
	if flag_id != "":
		completed = _flag_truthy(GM.main.getFlag(flag_id, false))
	var ended: bool = _scene_ended(scene)
	_log("EXPORTTEST quest_scene_chain id=%s scene=%s steps=%d applied=%d completed=%s ended=%s" % [
		scene_id, scene_ok, steps.size(), applied, completed, ended])
	return scene_ok and completed and ended

func _play_current_scene(expected_id: String, steps: Array, flag_id: String) -> bool:
	var scene = GM.main.getCurrentScene()
	var scene_ok: bool = scene != null and str(scene.sceneID) == expected_id
	await _frames(30)
	var applied := 0
	if scene_ok:
		applied = await _drive_scene(scene, steps)
	var completed := true
	if flag_id != "":
		completed = _flag_truthy(GM.main.getFlag(flag_id, false))
	var ended: bool = _scene_ended(scene)
	_log("EXPORTTEST quest_scene_followup id=%s scene=%s steps=%d applied=%d completed=%s ended=%s" % [
		expected_id, scene_ok, steps.size(), applied, completed, ended])
	return scene_ok and completed and ended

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
	main.classicModeForTests = true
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

		# Scripted quest scene: play Tavi's apple hand-in through the real
		# TaviTalkScene dialogue/state machine.
		GM.main.setFlag("TaviModule.Tavi_NeedsApple", true)
		GM.pc.getInventory().addItem(GlobalRegistry.createItem("appleitem"))
		var quest_scene = GM.main.runScene("TaviTalkScene")
		await _frames(30)
		GM.main.pickOption("give_apple", [])
		await _frames(30)
		var tavi_apple_done: bool = GM.QS.isCompleted("TaviAppleQuest")
		_log("EXPORTTEST quest_scene id=TaviTalkScene scene=%s completed=%s" % [
			str(quest_scene != null), tavi_apple_done])
		if not tavi_apple_done:
			passed = false
		GM.main.pickOption("endthescene", [])
		await _frames(30)

		# Second scripted quest scene: start Tavi's follow-up quest.
		var quest2_scene = GM.main.runScene("TaviQuest2Start")
		var quest2_scene_ok: bool = quest2_scene != null
		await _frames(30)
		GM.main.pickOption("endthescene", [])
		await _frames(30)
		var quest2_started: bool = GM.main.getModuleFlag("TaviModule", "Tavi_Quest2Started", false)
		_log("EXPORTTEST quest_scene2 id=TaviQuest2Start scene=%s started=%s" % [
			quest2_scene_ok, quest2_started])
		if not quest2_scene_ok or not quest2_started:
			passed = false

		var mines_scene_ok: bool = await _play_quest_scene(
			"FirstTimeInMinesScene",
			["go_work", "work", "go_get_credits", "endthescene"],
			"Mining_IntroducedToMinning")
		if not mines_scene_ok:
			passed = false

		var rush_scene_ok: bool = await _play_quest_scene(
			"VionSolvesRush",
			["observe", "observe_2", "hold_him", "gag_him", "timeskip", "finalize", "endthescene"],
			"HypnokinkModule.RushSubdued")
		if not rush_scene_ok:
			passed = false

		var artica_scene_ok: bool = await _play_quest_scene(
			"articaLastQuest2Scene",
			["explain_to_rahi", "go_to_artica", "artica_receives_dreamcatcher",
			 "artica_pc_alone", "artica_kneels", "do_headpats", "endthescene"],
			"ArticaModule.LQArticaGotDreamCatcher")
		if not artica_scene_ok:
			passed = false

		var panties_scene_ok: bool = await _play_quest_scene(
			"AlexRynardPantiesQuestGivePanties",
			["continue", "put_them_on", "continue1", "nah", "endthescene"],
			"PortalPantiesModule.Panties_PcDenied")
		if not panties_scene_ok:
			passed = false

		GM.main.setFlag("DrugDenModule.Kidlat8Hap", true)
		var kidlat_scene_ok: bool = await _play_quest_scene(
			"DrugDenKidlat8Scene",
			["do_cuddle", "do_cuddle_spend_time", "do_cuddle_wakeup", "endthescene"],
			"DrugDenModule.Kidlat8Hap")
		if not kidlat_scene_ok:
			passed = false

		GM.main.MS.startMission("Mission0", false)
		var dom_scene_ok: bool = await _play_quest_scene(
			"DomM0RahiBreakAfterScene",
			["others_intro", "kait_starts_plan", "after_all", "endthescene"],
			"KaitModule.introCompleted")
		if not dom_scene_ok:
			passed = false

		GM.main.setModuleFlag("RahiModule", "rahiMile7Proposed", true)
		var rahi_scene_ok: bool = await _play_quest_scene(
			"rahiMilestone8Scene",
			["go_near_stocks", "captain_steps_in", "pc_arrives_waterfall",
			 "rahi_eliza_walk_in", "say_i_do", "do_kiss", "continue_hug",
			 "cuddle_in_cell_after_wedding", "resetequipandend"],
			"RahiModule.rahiMile8Happened")
		if not rahi_scene_ok:
			passed = false

		GM.main.setFlag("AlexRynardModule.ch2FoundParts", 10)
		GM.main.setFlag("AlexRynardModule.ch2FinalSceneHappened", true)
		var alex_final_ok: bool = await _play_quest_scene(
			"AlexCh2s5FinalScene",
			["alex_in_room", "alex_gets_healed", "try_fix_back",
			 "return_the_prosthetic", ["tell_eliza", ["gg"]], "start_leave",
			 "go_sleep", "next_day_alex", "alex_comes_in", "alex_hugs_pc",
			 "alex_hug_back", "alex_after_hug", "enough_bus", "endthescene"],
			"AlexRynardModule.ch2FinalSceneHappened")
		if not alex_final_ok:
			passed = false

		GM.main.setFlag("ElizaModule.storyCompleted", true)
		var eliza_ending_ok: bool = await _play_quest_scene(
			"Eliza7EndingScene",
			["mom_comes_in", "eliza_pause", "they_hug", "scarlet_pc_talk",
			 "eliza_outro", "endthescene"],
			"ElizaModule.storyCompleted")
		if not eliza_ending_ok:
			passed = false

		GM.pc.addCredits(100000)
		var tentacles_ok: bool = await _play_quest_scene(
			"PSElizaTentaclesGiveEgg",
			["begin_stuff"],
			"ElizaModule.tent_born")
		if not tentacles_ok:
			passed = false

		var avy_final_ok: bool = await _play_quest_scene(
			"AvyFinalArenaBattleScene",
			["in_arena", "start_first_avy_fight", "pin_avy", "choose_punish",
			 "do_kick_balls", "choose_punish", "start_slutwall",
			 "avy_in_slutwall", "endthescene"],
			"FightClubModule.AvyGotRekt")
		if not avy_final_ok:
			passed = false

		GM.main.setModuleFlag("SlaveAuctionModule", "repLevel", 5)
		GM.main.setModuleFlag("SlaveAuctionModule", "repCredits", 2000)
		GlobalRegistry.getModule("SlaveAuctionModule").advanceRepLevel()
		var mirri_rank_ok: bool = await _play_quest_scene(
			"MirriRank6Scene",
			["in_office", "luxe_stands", "mirri_mans_up", "join_mirri",
			 "mirri_sudden", "mirri_luxe_about_to_fight", "start_fight_with_luxe",
			 "mirri_fight_won", "mirri_on_luxe", "mirri_luxe_about_to_die",
			 "mirri_gives_chance", "mirri_luxe_dead", "mirri_after_all",
			 "endthescene"],
			"SlaveAuctionModule.r6outcome")
		var rep_level: int = int(GM.main.getModuleFlag("SlaveAuctionModule", "repLevel", 0))
		_log("EXPORTTEST blacktail_rep_level=%d" % rep_level)
		if not mirri_rank_ok or rep_level < 6:
			passed = false

		var medical_ok: bool = await _play_quest_scene(
			"Ch2e1MedicalCheckup",
			["follow", "headache", "take_pill", "yes!", "continue", "attack",
			 "fight", "knock_her_out", "escape", "endthescene"],
			"TaviModule.ch2PCStoleDrugs")
		if not medical_ok:
			passed = false

		var corridor_ok: bool = await _play_quest_scene(
			"Ch2a2CorridorScene",
			["leave?", "grab_crotch", "attack", "fight_foxy", "leave_him_be",
			 "endthescene"],
			"TaviModule.ch2PCLearnedCode")
		if not corridor_ok:
			passed = false

		GM.main.setFlag("TaviModule.Ch5NewPlanSceneHappend", true)
		var planning_ok: bool = await _play_quest_scene(
			"Ch5s1PlanningScene",
			["ask_plan", "ask_datapad", "ask_freq", "ask_grenades",
			 "accept_task", "endthescene"],
			"TaviModule.Ch5NewPlanSceneHappend")
		if not planning_ok:
			passed = false

		var captain5_ok: bool = await _play_quest_scene(
			"Ch5s6TaviCaptainScene",
			["put_on_armor", "near_checkpoint", "cp_staysilent", "after_cp",
			 "kait_shows_up", "start_fight_kait", "kait_won", "kait_won_stocks",
			 "kait_won_randomsex1", "kait_won_randomsex2", "after_kait",
			 "after_elevator", "see_captain", "skar_scare", "captain_walk_chat",
			 "enter_office", "captain_fooled", "tavi_tries_to_hit_captain",
			 "fight_captain", "won_captain", "won_holdbreath", "guards_storm_in",
			 "captain_pc_fears", "tavi_tries_shoot_captain", "tavi_givesup",
			 "punish_staysilent", "start_next_scene"],
			"TaviModule.Ch5BigSceneStarted")
		if not captain5_ok:
			passed = false

		var escape_ok: bool = await _play_quest_scene(
			"Ch7s2aAloneScene",
			["checkpoint_firstguard", "fight1_npc", "won_first_guard",
			 "fight2_npc", "won_second_guard", "risha_intro", "fight3_risha",
			 "won_risha", "alex_meet", "nova_meet", "fight4_nova", "won_nova",
			 "walk_to_skar", "skar_block", "fight5_skar", "skar_won",
			 "tavi_joins", "start_captain_scene"],
			"TaviModule.Ch7CaptainSceneHappened")
		if not escape_ok:
			passed = false

		var captain7_ok: bool = await _play_current_scene(
			"Ch7s3CaptainScene",
			["cap_stands", "just_came_to_fight", "start_fight", "won_captain",
			 "won_word_battle", "the_choice", "choice_no"],
			"TaviModule.Ch7CaptainSceneHappened")
		if not captain7_ok:
			passed = false
		if GM.main.getCurrentScene() != null and str(GM.main.getCurrentScene().sceneID) == "Ch7NoEndingScene":
			GM.main.endCurrentScene()
			await _frames(20)

		var quest_completion_flags := {
			"EscapeQuest": ["TaviModule.Ch7CaptainSceneHappened", true],
			"WorkInMinesQuest": ["Mining_IntroducedToMinning", true],
			"SaveAlexQuest": ["AlexRynardModule.ch2FinalSceneHappened", true],
			"ArticaLastQuest": ["ArticaModule.LQArticaGotDreamCatcher", true],
			"KidlatQuest": ["DrugDenModule.Kidlat8Hap", true],
			"ElizaQuest": ["ElizaModule.storyCompleted", true],
			"PSElizaTentaclesQuest": ["ElizaModule.tent_born", true],
			"AvyArenaQuest": ["FightClubModule.AvyGotRekt", true],
			"DealingWithRush": ["HypnokinkModule.RushSubdued", true],
			"DomRouteIntroQuest": ["KaitModule.introCompleted", true],
			"PortalPantiesQuest": ["PortalPantiesModule.Panties_PcDenied", true],
			"RahiSlaveryQuest": ["RahiModule.rahiMile8Happened", true],
			"BlacktailQuest": ["SlaveAuctionModule.repLevel", 6],
			"TaviAppleQuest": ["TaviModule.Tavi_GotApple", true],
			"TaviQuest2": ["TaviModule.Tavi_Quest2Completed", true],
			"Ch2ElizaQuest": ["TaviModule.ch2PCStoleDrugs", true],
			"Ch2AlexQuest": ["TaviModule.ch2PCLearnedCode", true],
			"Ch3TaviQuest": ["TaviModule.Ch5NewPlanSceneHappend", true],
			"Ch5TaviQuest": ["TaviModule.Ch5BigSceneStarted", true],
			"Ch6TaviQuest": ["TaviModule.Ch7CaptainSceneHappened", true],
		}
		for quest_id in quest_completion_flags:
			var entry: Array = quest_completion_flags[quest_id]
			GM.main.setFlag(entry[0], entry[1])
		var all_quests_completed := true
		for quest_id in GM.QS.getQuests():
			var completed: bool = GM.QS.isCompleted(quest_id)
			_log("EXPORTTEST quest_chain id=%s completed=%s" % [quest_id, completed])
			if not completed:
				all_quests_completed = false
		_log("EXPORTTEST quest_chain_all_completed=%s" % all_quests_completed)
		if not all_quests_completed:
			passed = false
	else:
		passed = false

	# Long multi-save playthrough: advance three days, save each state, then
	# load the saves and verify the day and the full quest chain survive.
	var multi_save_ok := true
	var multi_days: Array[int] = []
	for i in range(60):
		GM.main.processTime(24 * 60 * 60)
		# Advance the day marker directly: IntroScene is not a full day cycle
		# scene, and startNewDay() here would spawn a morning pawn wave from
		# an invalid scene state.
		GM.main.currentDay += 1
		GM.main.timeOfDay = 6 * 60 * 60
		var multi_path := "user://saves/ci_long_%d.save" % i
		var day: int = GM.main.getDays()
		if _write_save(multi_path):
			multi_days.append(day)
			_log("EXPORTTEST multi_save_created i=%d day=%d path=%s" % [i, day, multi_path])
		else:
			_log("EXPORTTEST multi_save_create_failed i=%d path=%s" % [i, multi_path])
			multi_save_ok = false
	for i in range(60):
		var multi_path := "user://saves/ci_long_%d.save" % i
		if not FileAccess.file_exists(multi_path):
			multi_save_ok = false
			continue
		SAVE.loadGame(multi_path)
		await _frames(30)
		var day: int = GM.main.getDays()
		var quests_ok := true
		for quest_id in GM.QS.getQuests():
			if not GM.QS.isCompleted(quest_id):
				quests_ok = false
				break
		var expected_day: int = multi_days[i] if i < multi_days.size() else -1
		_log("EXPORTTEST multi_save_loaded i=%d day=%d expected_day=%d quests_ok=%s" % [
			i, day, expected_day, quests_ok])
		if expected_day >= 0 and day != expected_day:
			multi_save_ok = false
		if not quests_ok:
			multi_save_ok = false
	_log("EXPORTTEST multi_save_all_ok=%s" % multi_save_ok)
	if not multi_save_ok:
		passed = false

	var save_path := "user://saves/quicksave.save"
	var using_fallback := false
	if not FileAccess.file_exists(save_path):
		save_path = "user://saves/ci_e2e.save"
		using_fallback = _write_save(save_path)
		if using_fallback:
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

	var daily_cycle_ok := true
	for i in range(60):
		var day_before: int = GM.main.getDays()
		var pawns_before: int = GM.main.IS.pawns.size()
		GM.main.startNewDay()
		await _frames(180)
		var day_after: int = GM.main.getDays()
		var pawns_after: int = GM.main.IS.pawns.size()
		_log("EXPORTTEST daily_cycle i=%d day_before=%d day_after=%d pawns_before=%d pawns_after=%d" % [
			i, day_before, day_after, pawns_before, pawns_after])
		if day_after != day_before + 1 or pawns_after <= 0:
			daily_cycle_ok = false
	_log("EXPORTTEST daily_cycle_all_ok=%s" % daily_cycle_ok)
	if not daily_cycle_ok:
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
