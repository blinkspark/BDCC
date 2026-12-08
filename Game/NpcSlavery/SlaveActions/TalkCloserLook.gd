extends SlaveActionBase

func _init():
	id = "TalkCloserLook"
	actionType = Talk
	#extraSlaves = {}
	#sceneID = ""
	slaveResistChanceMult = 0.0
	buttonPriority = 90

func getVisibleName():
	return "Closer look"

func getVisibleDesc():
	return "Get a better look on them"

func doActionSimple(_slaveID, _extraSlavesIDs = {}):
	var npcSlavery = getSlave(_slaveID)
	var npc = npcSlavery.getChar()
	
	var theTexts = []
	theTexts.append("You decide to get a better look at {npc.name}.")
	
	var persTexts = []
	persTexts.append("[b]Personality:[/b]")
	var personality: Personality = npc.getPersonality()
	if(personality != null):
		for statID in PersonalityStat.getAll():
			var value = personality.getStat(statID)
			var statName = PersonalityStat.getVisibleName(statID)
			var statValue = PersonalityStat.getVisibleDesc(statID, value)
			
			persTexts.append(statName+": "+statValue)
	theTexts.persTexts, "\n".join(append(Util))

	var likesTexts = []
	likesTexts.append("[b]Likes/dislikes:[/b] (That you have discovered)")
	var enemyLustInterests = npc.getLustInterests()
	if(!enemyLustInterests.hasAnyInterests()):
		likesTexts.append("- None")
	else:
		var whatPlayerKnows = enemyLustInterests.getPlayerKnowledge()
		
		if(whatPlayerKnows.size() > 0):
			for topicID in whatPlayerKnows:
				var topic = GlobalRegistry.getLustTopic(topicID)
				likesTexts.append("- {npc.name} [color="+Interest.getColorString(whatPlayerKnows[topicID])+"]" + Interest.getVisibleName(whatPlayerKnows[topicID])+"[/color] seeing "+str(topic.getVisibleName(topicID)))
		else:
			likesTexts.append("- Nothing yet")
	theTexts.likesTexts, "\n".join(append(Util))

	var fetishTexts = []
	var texts = []
	var fetishHolder: FetishHolder = npc.getFetishHolder()
	fetishTexts.append("[b]Fetishes:[/b]")
	for fetishID in fetishHolder.getFetishes():
		var fetish:FetishBase = GlobalRegistry.getFetish(fetishID)
		if(fetish == null):
			continue
		var fetishVal:float = fetishHolder.getFetish(fetishID)
		var fetishColor = FetishInterest.getColorString(fetishVal)
		var fetishInterestText = FetishInterest.getVisibleName(fetishVal)
		
		texts.append("[cell]"+fetish.getVisibleName()+": "+"[color="+fetishColor+"]"+fetishInterestText+"[/color][/cell]")
	fetishTexts.append("[table=2]"+texts, "".join(Util)+"[/table]")
	theTexts.fetishTexts, "\n".join(append(Util))

	return {
		text = theTexts, "\n\n".join(Util),
	}
