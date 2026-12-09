extends "res://Scenes/SceneBase.gd"

func _init():
	sceneID = "SandboxStartScene"

func _run():
	if(state == ""):
		saynn("[b]Welcome to New Solace.[b]")
		saynn("The old life is behind you. For now, you have a small apartment, a pocket full of credits, and a whole town to figure out.")
		say("Enter your character's name:")
		var textBox:LineEdit = addTextbox("player_name")
		var _ok = textBox.connect("text_submitted", Callable(self, "onNameSubmitted"))
		addButton("Continue", "Use this name", "confirmname")
		addButton("Use default name", "Continue as Alex", "confirmdefault")

func onNameSubmitted(_new_text:String):
	GM.main.pickOption("confirmname", [])

func _react(_action:String, _args):
	if(_action == "confirmname"):
		var chosenName:String = str(getTextboxData("player_name")).strip_edges()
		if(chosenName == ""):
			return
		GM.pc.setName(chosenName)
		beginCreation()
		return
	if(_action == "confirmdefault"):
		GM.pc.setName("Alex")
		beginCreation()
		return

func beginCreation():
	setState("creating")
	runScene("CharacterCreatorScene", [], "creator")

func _react_scene_end(_tag, _result):
	if(_tag != "creator"):
		return
	setFlag("Game_PickedStartingPerks", true)
	GM.pc.setLocation(SandboxState.HOME_SPAWN)
	GM.pc.updateAppearance()
	GM.pc.updateNonBattleEffects()
	GM.main.sandbox.setupNPCs()
	runScene("WorldScene")
	endScene()
