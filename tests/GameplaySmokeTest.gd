extends Node
## Headless gameplay smoke test: stage scenes + combat.

func _ready() -> void:
	await get_tree().process_frame
	await GlobalRegistry.registerEverything()
	var main = load("res://Game/MainScene.tscn").instantiate()
	add_child(main)
	for i in range(120):
		await get_tree().process_frame
	print("GAMEPLAY: main=", GM.main != null, " pc=", GM.pc != null)

	var stage = GM.ui.getStage3d()
	stage.play(StageScene.Solo, "stand", {"pc": GM.pc.getID()})
	for i in range(90):
		await get_tree().process_frame
	print("GAMEPLAY: stage=", stage.currentScene)

	stage.play(StageScene.Solo, "walk", {"pc": GM.pc.getID()})
	for i in range(60):
		await get_tree().process_frame
	print("GAMEPLAY: walk stage=", stage.currentScene)

	var fight = GM.main.runScene("FightScene", ["testchar"])
	for i in range(180):
		await get_tree().process_frame
	print("GAMEPLAY: fight=", fight != null)
	if fight != null:
		print("GAMEPLAY: battle_state=", fight.battleState)

	print("GAMEPLAY: done")
	get_tree().quit()
