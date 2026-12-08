extends Character

func _init():
	id = "slave_guard"
	
	pickedSkin="DappledSkin"
	pickedSkinRColor=Color("#4d3327ff")
	pickedSkinGColor=Color("#a07e6eff")
	pickedSkinBColor=Color("#6a4d40ff")
	npcSkinData={
	"hair": {"r": Color("#d7c2b0ff"),"g": Color("#a19183ff"),"b": Color("#ffffffff"),},
	}
	
	npcCharacterType = CharacterType.Generic
	disableSerialization = true
	
func _getName():
	return "Uknown Guard"

func getGender():
	return Gender.Female
	
func getSmallDescription() -> String:
	return "A guard that you have never seen before"

func getSpecies():
	return ["canine"]

func getThickness() -> int:
	return 50

func getFemininity() -> int:
	return 50

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("caninehead"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("overeyehair2"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("canineears2"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthroarms"))
	var breasts = GlobalRegistry.createBodypart("humanbreasts")
	breasts.size = 3
	giveBodypartUnlessSame(breasts)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anus"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("vagina"))
	var tail = GlobalRegistry.createBodypart("caninetail")
	tail.tailScale = 1
	giveBodypartUnlessSame(tail)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("digilegs"))

func getDefaultEquipment():
	return ["ropeharness"]
