extends RefCounted
class_name SandboxState

const MOVE_SECONDS: int = 180
const NPC_IDS: Array[String] = ["eliza", "alexrynard", "rahi", "nova", "tavi"]
const HOME_ENTRY: String = "sb_home_door"
const SHOP_ENTRY: String = "sb_shop_door"
const WORK_ENTRY: String = "sb_work_door"
const CLUB_ENTRY: String = "sb_club_door"
const PLAZA: String = "sb_plaza"
const PARK: String = "sb_park"
const HOME_SPAWN: String = "sb_home_4_6"
const SHOP_COUNTER: String = "sb_shop_4_3"
const WORK_DESK: String = "sb_work_4_3"
const CLUB_LOUNGE: String = "sb_club_4_3"
const ADULT_LOUNGE: String = "sb_club_6_3"

var needs: Dictionary = {
	"hunger": 20.0,
	"energy": 80.0,
	"hygiene": 80.0,
	"mood": 70.0,
	"social": 30.0,
}
var flags: Dictionary = {}
var adultCompleted: bool = false
var lastRandomDay: int = -1

func reset() -> void:
	needs = {
		"hunger": 20.0,
		"energy": 80.0,
		"hygiene": 80.0,
		"mood": 70.0,
		"social": 30.0,
	}
	flags = {}
	adultCompleted = false
	lastRandomDay = -1

func getNeed(id: String) -> float:
	return float(needs.get(id, 0.0))

func setNeed(id: String, v: float) -> void:
	if(!needs.has(id)):
		return
	needs[id] = clampf(v, 0.0, 100.0)

func addNeed(id: String, v: float) -> void:
	if(!needs.has(id)):
		return
	setNeed(id, getNeed(id) + v)

func getNeedsText() -> String:
	return "Hunger: %s\nEnergy: %s\nHygiene: %s\nMood: %s\nSocial: %s" % [
		getNeedPercentText("hunger"),
		getNeedPercentText("energy"),
		getNeedPercentText("hygiene"),
		getNeedPercentText("mood"),
		getNeedPercentText("social"),
	]

func getNeedPercentText(id: String) -> String:
	return str(roundi(getNeed(id))) + "%"

func processTime(seconds: int) -> void:
	if(seconds <= 0):
		return

	var hours: float = float(seconds) / 3600.0
	needs["hunger"] = getNeed("hunger") + 3.0 * hours
	needs["energy"] = getNeed("energy") - 2.0 * hours
	needs["hygiene"] = getNeed("hygiene") - 1.5 * hours
	needs["social"] = getNeed("social") + 1.0 * hours

	if(getNeed("hunger") > 80.0 || getNeed("energy") < 15.0):
		addNeed("mood", -3.0 * hours)
	else:
		addNeed("mood", 1.0 * hours)

	for needID in needs:
		needs[needID] = clampf(float(needs[needID]), 0.0, 100.0)

func eat(quality: float = 1.0) -> void:
	addNeed("hunger", -45.0 * quality)
	addNeed("mood", 6.0)

func sleep() -> void:
	setNeed("energy", 100.0)
	addNeed("mood", 8.0)
	addNeed("hygiene", -8.0)

func shower() -> void:
	setNeed("hygiene", 100.0)
	addNeed("mood", 4.0)

func socialize(amount: float = 8.0) -> void:
	addNeed("social", -amount)
	addNeed("mood", amount * 0.4)

func work(kind: String) -> void:
	match kind:
		"shift":
			addNeed("energy", -22.0)
			addNeed("hunger", 12.0)
			addNeed("hygiene", -10.0)
			addNeed("mood", -4.0)
		"delivery":
			addNeed("energy", -12.0)
			addNeed("hunger", 6.0)
			addNeed("hygiene", -5.0)
			addNeed("mood", -2.0)

func getAffection(npcID: String) -> float:
	return GM.main.RS.getAffection("pc", npcID)

func addAffection(npcID: String, amount: float) -> void:
	GM.main.RS.addAffection("pc", npcID, amount, false, false)

func canAdultEncounter() -> bool:
	if(getAffection("tavi") < 0.25):
		return false
	var timeOfDay: int = posmod(GM.main.getTime(), 86400)
	return timeOfDay >= 18 * 3600 || timeOfDay < 2 * 3600

func completeAdultEncounter() -> void:
	adultCompleted = true
	addAffection("tavi", 0.08)

func getScheduleLocation(npcID: String, _day: int, timeSeconds: int) -> String:
	var timeOfDay: int = posmod(timeSeconds, 86400)
	match npcID:
		"eliza":
			if(timeOfDay >= 8 * 3600 && timeOfDay < 18 * 3600):
				return SHOP_COUNTER
			if(timeOfDay >= 18 * 3600 && timeOfDay < 22 * 3600):
				return PLAZA
			return HOME_SPAWN
		"alexrynard":
			if(timeOfDay >= 8 * 3600 && timeOfDay < 16 * 3600):
				return WORK_DESK
			if(timeOfDay >= 16 * 3600 && timeOfDay < 18 * 3600):
				return PLAZA
			return HOME_SPAWN
		"rahi":
			if(timeOfDay >= 10 * 3600 && timeOfDay < 12 * 3600):
				return PARK
			if(timeOfDay >= 12 * 3600 && timeOfDay < 18 * 3600):
				return PLAZA
			if(timeOfDay >= 18 * 3600 && timeOfDay < 23 * 3600):
				return CLUB_LOUNGE
			return HOME_SPAWN
		"nova":
			if(timeOfDay >= 18 * 3600 && timeOfDay < 24 * 3600):
				return CLUB_LOUNGE
			if(timeOfDay >= 12 * 3600 && timeOfDay < 18 * 3600):
				return PLAZA
			return HOME_SPAWN
		"tavi":
			if(timeOfDay >= 18 * 3600 && timeOfDay < 24 * 3600):
				return ADULT_LOUNGE
			if(timeOfDay >= 10 * 3600 && timeOfDay < 16 * 3600):
				return PARK
			if(timeOfDay >= 16 * 3600 && timeOfDay < 18 * 3600):
				return PLAZA
			return HOME_SPAWN
	return PLAZA

func setupNPCs() -> void:
	var day: int = GM.main.getDays()
	var timeOfDay: int = GM.main.getTime()
	for npcIDValue in NPC_IDS:
		var npcID: String = str(npcIDValue)
		var targetLocation: String = getScheduleLocation(npcID, day, timeOfDay)
		var pawn:CharacterPawn = GM.main.IS.spawnPawnIfNeeded(npcID, "Sandbox", targetLocation)
		if(pawn != null and pawn.getLocation() != targetLocation):
			pawn.setLocation(targetLocation)

func updateNPCSchedule(pawn: CharacterPawn, _seconds: int) -> void:
	if(pawn == null):
		return
	var newLocation: String = getScheduleLocation(pawn.getCharID(), GM.main.getDays(), GM.main.getTime())
	if(pawn.getLocation() == newLocation):
		return
	pawn.setLocation(newLocation)

func maybeGetEncounter() -> String:
	var location: String = GM.pc.getLocation()
	var firstEncounter: String = ""
	match location:
		PLAZA:
			firstEncounter = "plaza"
		PARK:
			firstEncounter = "park"
		CLUB_ENTRY:
			firstEncounter = "club"

	if(firstEncounter != "" && !bool(flags.get("seen_" + firstEncounter, false))):
		flags["seen_" + firstEncounter] = true
		return firstEncounter

	var currentDay: int = GM.main.getDays()
	var recordedRandomDay: int = int(flags.get("last_random_day", lastRandomDay))
	if(recordedRandomDay == currentDay):
		return ""

	lastRandomDay = currentDay
	flags["last_random_day"] = currentDay
	# RNG.chance expects a percentage; 0.08 probability is 8%.
	if(!RNG.chance(8.0)):
		return ""

	var encounterTypes: Array[String] = ["plaza", "park", "club"]
	return str(RNG.pick(encounterTypes))

func onNewDay() -> void:
	lastRandomDay = -1
	flags["last_random_day"] = -1

func saveData() -> Dictionary:
	var savedFlags: Dictionary = flags.duplicate()
	savedFlags["last_random_day"] = lastRandomDay
	return {
		"needs": needs.duplicate(),
		"flags": savedFlags,
		"adultCompleted": adultCompleted,
		"lastRandomDay": lastRandomDay,
	}

func loadData(data: Dictionary) -> void:
	reset()
	var rawNeeds = data.get("needs", {})
	if(rawNeeds is Dictionary):
		var loadedNeeds: Dictionary = rawNeeds
		for needID in needs:
			if(loadedNeeds.has(needID)):
				needs[needID] = clampf(float(loadedNeeds[needID]), 0.0, 100.0)

	var rawFlags = data.get("flags", {})
	if(rawFlags is Dictionary):
		var loadedFlags: Dictionary = rawFlags
		flags = loadedFlags.duplicate()
	else:
		flags = {}

	adultCompleted = bool(data.get("adultCompleted", false))
	lastRandomDay = int(data.get("lastRandomDay", flags.get("last_random_day", -1)))
	flags["last_random_day"] = lastRandomDay

func getStatusText() -> String:
	var timeText: String = GM.main.getFormattedTimeFromSeconds(posmod(GM.main.getTime(), 86400))
	return "Day %d, %s\nCredits: %d\n%s\nLocation: %s" % [
		GM.main.getDays(),
		timeText,
		GM.pc.getCredits(),
		getNeedsText(),
		GM.pc.getLocation(),
	]
