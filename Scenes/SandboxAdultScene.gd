extends "res://Scenes/SceneBase.gd"

func _init():
	sceneID = "SandboxAdultScene"

func _run():
	saynn("This is a private moment between consenting adults.")
	saynn("You and Tavi both agree to spend some time together. The room is private, and either of you can stop at any time.")
	addButton("Continue", "Spend time together", "continue")
	addButton("Leave", "Leave things here", "endthescene")

func _react(_action: String, _args):
	if(_action == "continue"):
		runScene("GenericSexScene", ["pc", "tavi"], "sex")
		return
	if(_action == "endthescene"):
		endScene()
		return

func _react_scene_end(_tag, _result):
	if(_tag != "sex"):
		return
	GM.main.sandbox.completeAdultEncounter()
	GM.main.sandbox.addAffection("tavi", 0.05)
	GM.main.processTime(60 * 60)
	endScene()
