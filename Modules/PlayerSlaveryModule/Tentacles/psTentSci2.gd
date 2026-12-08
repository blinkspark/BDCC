extends Character

func _init():
	id = "psTentSci2"
	npcCharacterType = CharacterType.Generic
	
	pickedSkin="CrystalineSkin"
	pickedSkinRColor=Color("#ebfcfdff")
	pickedSkinGColor=Color("#2d8287ff")
	pickedSkinBColor=Color("#9cc9ccff")
	npcSkinData={
	"hair": {"skin": "ponytail3highlight","r": Color("#28dbd5ff"),"g": Color("#28dbd5ff"),"b": Color("#6924eaff"),},
	"breasts": {"b": Color("#26dbd5ff"),},
	}
	
	npcHasMenstrualCycle = true
	
func _getName():
	return "Cat scientist"

func getGender():
	return Gender.Female
	
#func getChatColor():
#	return "#F26AB5"
	
func getSmallDescription() -> String:
	return "A cat scientist."
	
func getSpecies():
	return ["feline"]

func getThickness() -> int:
	return 80

func getFemininity() -> int:
	return 100

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("felinehead"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("ponytailhair3"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("felineears2"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthroarms"))
	var breasts = GlobalRegistry.createBodypart("humanbreasts")
	breasts.size = 4
	giveBodypartUnlessSame(breasts)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("vagina"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anus"))
	var tail = GlobalRegistry.createBodypart("felinetail")
	tail.tailScale = 1.1
	giveBodypartUnlessSame(tail)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("digilegs"))

func getDefaultEquipment():
	return ["LabcoatOutfitAlt", "LaceBra", "LacePanties"]
