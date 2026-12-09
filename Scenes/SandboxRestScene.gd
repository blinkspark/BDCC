extends "res://Scenes/SceneBase.gd"

func _init():
	sceneID = "SandboxRestScene"

func _initScene(_args = []):
	var restType := ""
	if(_args.size() > 0):
		restType = str(_args[0])

	if(restType == "sleep"):
		var currentTime := GM.main.getTime()
		var morningTime := 6 * 60 * 60
		if(currentTime > morningTime):
			GM.main.startNewDay()
		else:
			GM.main.processTime(morningTime - currentTime)
		GM.main.sandbox.sleep()
		setState("slept")
	elif(restType == "shower"):
		GM.main.sandbox.shower()
		GM.main.processTime(30 * 60)
		setState("showered")
	else:
		setState("invalid")

func _run():
	if(state == "slept"):
		saynn("You sleep until 06:00 and wake up feeling rested.")
		addButton("Return", "Leave the rest area", "endthescene")
	elif(state == "showered"):
		saynn("You take a shower and feel fresh and clean.")
		addButton("Return", "Leave the washroom", "endthescene")
	else:
		saynn("There is nothing for you to do here.")
		addButton("Return", "Go back", "endthescene")

func _react(_action: String, _args):
	if(_action == "endthescene"):
		endScene()
		return
