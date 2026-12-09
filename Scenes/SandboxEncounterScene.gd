extends "res://Scenes/SceneBase.gd"

var encounterType: String = "plaza"
var resultText: String = ""

func _init():
	sceneID = "SandboxEncounterScene"

func _initScene(_args = []):
	if(_args.size() > 0):
		encounterType = str(_args[0])
	if(!(encounterType in ["plaza", "park", "club"])):
		encounterType = "plaza"

func _getClubNPC() -> String:
	var npcIDs := GM.main.IS.getPawnIDsAt(GM.pc.getLocation())
	if(npcIDs.has("tavi")):
		return "tavi"
	for npcID in npcIDs:
		if(npcID != "pc"):
			return str(npcID)
	return "nova"

func _finishChoice(text: String, minutes: int):
	resultText = text
	GM.main.processTime(minutes * 60)
	setState("result")

func _run():
	if(state == "result"):
		saynn(resultText)
		addButton("Continue", "Move on", "endthescene")
		return

	if(encounterType == "plaza"):
		saynn("A stranger in the plaza looks lost and studies the signs.")
		addButton("Help the stranger", "Point them in the right direction", "plaza_help")
		addButton("Apologize and move on", "Do not get involved", "plaza_leave")
	elif(encounterType == "park"):
		saynn("Something small catches your eye near a park bench.")
		addButton("Search the bushes", "Take a closer look", "park_search")
		addButton("Leave it be", "Continue walking", "park_leave")
	elif(encounterType == "club"):
		saynn("The music is low enough for a conversation at the club.")
		addButton("Chat for a while", "Talk with someone here", "club_chat")
		addButton("Get some water instead", "Take a quiet break", "club_leave")

func _react(_action: String, _args):
	if(_action == "endthescene"):
		endScene()
		return
	if(state != ""):
		return

	if(encounterType == "plaza"):
		if(_action == "plaza_help"):
			GM.main.sandbox.setNeed("mood", GM.main.sandbox.getNeed("mood") + 4.0)
			GM.main.sandbox.socialize(4)
			_finishChoice("You give the stranger clear directions. They thank you, and the small act of kindness lifts your mood.", 20)
		elif(_action == "plaza_leave"):
			_finishChoice("You wish the stranger luck and continue through the plaza.", 20)
	elif(encounterType == "park"):
		if(_action == "park_search"):
			if(RNG.chance(50.0)):
				var apple = GlobalRegistry.createItem("appleitem")
				GM.pc.getInventory().addItem(apple)
				_finishChoice("You find a fresh apple tucked beside the bench and pocket it.", 25)
			else:
				GM.pc.addCredits(5)
				_finishChoice("You find 5 credits on the ground and pick them up.", 25)
		elif(_action == "park_leave"):
			_finishChoice("You leave the mysterious spot alone and enjoy a quiet walk.", 20)
	elif(encounterType == "club"):
		if(_action == "club_chat"):
			GM.main.sandbox.socialize(8)
			var npcID := _getClubNPC()
			if(npcID != ""):
				GM.main.sandbox.addAffection(npcID, 0.03)
			_finishChoice("You talk with someone for a while. The conversation is relaxed, and you leave feeling more social.", 40)
		elif(_action == "club_leave"):
			_finishChoice("You get some water and take a quiet break from the music.", 20)

func saveData():
	var data = super.saveData()
	data["encounterType"] = encounterType
	data["resultText"] = resultText
	return data

func loadData(data):
	super.loadData(data)
	encounterType = SAVE.loadVar(data, "encounterType", "plaza")
	resultText = SAVE.loadVar(data, "resultText", "")
