extends "res://Scenes/SceneBase.gd"

var talkedNPC: String = ""

func _init():
	sceneID = "SandboxNPCMenuScene"

func _getNPCName(npcID: String) -> String:
	var character = GlobalRegistry.getCharacter(npcID)
	if(character != null):
		return character.getName()
	return npcID

func _run():
	if(state == "talked"):
		saynn("You chat with " + _getNPCName(talkedNPC) + " for a little while. The conversation is easy, and you feel more social.")
		addButton("Back", "Return to the people here", "endthescene")
		return

	var npcIDs := GM.main.IS.getPawnIDsAt(GM.pc.getLocation())
	saynn("Who would you like to talk to?")
	var foundNPC := false
	for npcID in npcIDs:
		if(npcID == "pc"):
			continue
		foundNPC = true
		addButton("Talk to " + _getNPCName(npcID), "Spend some time talking", "talk", [npcID])
		if(npcID == "tavi" && GM.main.sandbox.canAdultEncounter()):
			addButton("Spend time together", "Spend private time with Tavi", "adult")

	if(!foundNPC):
		say("There is nobody else here right now.")
	addButton("Back", "Step away", "endthescene")

func _react(_action: String, _args):
	if(_action == "endthescene"):
		endScene()
		return
	if(_action == "adult"):
		var npcIDs := GM.main.IS.getPawnIDsAt(GM.pc.getLocation())
		if(npcIDs.has("tavi") && GM.main.sandbox.canAdultEncounter()):
			runScene("SandboxAdultScene")
		return
	if(_action == "talk" && _args.size() > 0):
		var npcID := str(_args[0])
		var npcIDs := GM.main.IS.getPawnIDsAt(GM.pc.getLocation())
		if(npcID == "pc" || !npcIDs.has(npcID)):
			return
		GM.main.RS.addAffection("pc", npcID, 0.03, false, false)
		GM.main.sandbox.socialize(8)
		GM.main.processTime(15 * 60)
		talkedNPC = npcID
		setState("talked")
		return

func saveData():
	var data = super.saveData()
	data["talkedNPC"] = talkedNPC
	return data

func loadData(data):
	super.loadData(data)
	talkedNPC = SAVE.loadVar(data, "talkedNPC", "")
