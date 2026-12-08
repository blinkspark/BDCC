extends Character

func _init():
	id = "elizaMom"
	npcCharacterType = CharacterType.Generic
	
	pickedSkin="LuxeSkin"
	pickedSkinRColor=Color("#edc68fff")
	pickedSkinGColor=Color("#fff1e2ff")
	pickedSkinBColor=Color("#c84977ff")
	npcSkinData={
	"head": {"skin": "TaviSkin",},
	"hair": {"r": Color("#a76762ff"),"g": Color("#ff0054ff"),"b": Color("#ff5bd6ff"),},
	"ears": {"g": Color("#ff727dff"),"b": Color("#cbcbcbff"),},
	}
	
	npcHasMenstrualCycle = true
	
func _getName():
	if(GM.main && !GM.main.getFlag("ElizaModule.s4hap")):
		return "A woman"
	return "Scarlet Quinn"

func getGender():
	return Gender.Female
	
func getChatColor():
	return "#F26AB5"
	
func getSmallDescription() -> String:
	return "An elegant feline with pastel yellow fur and some small purple marks sprinkled around. Has deep eyes of a mature woman. Wears a lab coat"

func getSpecies():
	return ["feline"]

func getThickness() -> int:
	return 130

func getFemininity() -> int:
	return 100

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("felinehead"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("bunhair"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("felineears2"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthroarms"))
	var breasts = GlobalRegistry.createBodypart("humanbreasts")
	breasts.size = 7
	giveBodypartUnlessSame(breasts)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("vagina"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anus"))
	var tail = GlobalRegistry.createBodypart("felinetail")
	tail.tailScale = 1.2
	giveBodypartUnlessSame(tail)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("digilegs"))

func getDefaultEquipment():
	return ["LabcoatOutfitAlt", "LaceBra", "LacePanties"]
