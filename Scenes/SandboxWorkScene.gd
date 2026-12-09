extends "res://Scenes/SceneBase.gd"

const WORK_DATA := {
	"shift": {
		"name": "Warehouse shift",
		"hours": 4,
		"seconds": 4 * 60 * 60,
		"credits": 80,
		"effects": "Energy -22, Hunger +12, Hygiene -10, Mood -4",
	},
	"delivery": {
		"name": "Delivery run",
		"hours": 2,
		"seconds": 2 * 60 * 60,
		"credits": 35,
		"effects": "Energy -12, Hunger +6, Hygiene -5, Mood -2",
	},
}

func _init():
	sceneID = "SandboxWorkScene"

func _canWork() -> bool:
	return GM.main.sandbox.getNeed("energy") >= 15.0 && GM.main.sandbox.getNeed("hunger") <= 90.0

func _addWorkButton(kind: String):
	var workData: Dictionary = WORK_DATA[kind]
	var buttonText := str(workData["name"]) + " - " + str(workData["credits"]) + " credits"
	var tooltip := str(workData["hours"]) + " hours\n" + str(workData["effects"])
	if(_canWork()):
		addButton(buttonText, tooltip, "work", [kind])
	else:
		addDisabledButton(buttonText, tooltip + "\nYou need at least 15 energy and hunger of 90 or less.")

func _run():
	if(state == ""):
		saynn("You look over the available work.")
		say("Energy: " + str(GM.main.sandbox.getNeed("energy")) + " | Hunger: " + str(GM.main.sandbox.getNeed("hunger")))
		_addWorkButton("shift")
		_addWorkButton("delivery")
		addButton("Return", "Do not work right now", "endthescene")
		return

	if(WORK_DATA.has(state)):
		var workData: Dictionary = WORK_DATA[state]
		saynn("You completed the " + str(workData["name"]).to_lower() + " and earned " + str(workData["credits"]) + " credits.")
		addButton("Return", "Finish work", "endthescene")

func _react(_action: String, _args):
	if(_action == "endthescene"):
		endScene()
		return
	if(_action != "work" || state != "" || _args.size() == 0):
		return

	var kind := str(_args[0])
	if(!WORK_DATA.has(kind) || !_canWork()):
		return

	var workData: Dictionary = WORK_DATA[kind]
	GM.main.sandbox.work(kind)
	GM.main.processTime(workData["seconds"])
	GM.pc.addCredits(workData["credits"])
	setState(kind)
