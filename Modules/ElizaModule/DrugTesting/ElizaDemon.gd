extends Character

func _init():
	id = "elizaDemon"

	disableSerialization = true

	pickedSkin="ArconSkin"
	pickedSkinRColor=Color("#fee5c2ff")
	pickedSkinGColor=Color("#fff4f5ff")
	pickedSkinBColor=Color("#d39666ff")
	npcSkinData={
	"head": {"skin": "LynxSkin",},
	"hair": {"r": Color("#ce74afff"),"g": Color("#f1c0e0ff"),"b": Color("#46460dff"),},
	"ears": {"g": Color("#db6b74ff"),},
	"horns": {"r": Color("#bd64a5ff"),"g": Color("#ebc57dff"),"b": Color("#9e0081ff"),},
	"tail": {"g": Color("#eb7dbbff"),},
	"legs": {"skin": "LuxeSkin","g": Color("#eb7dbbff"),},
	}
	
func _getName():
	return "Eliza Quinn"

func getGender():
	return Gender.Female
	
func getSmallDescription() -> String:
	return "An elegant feline with pastel yellow fur. Wears a lab coat and carries quite a few medical tools on her belt"

func getSpecies():
	return ["feline"]

func getThickness() -> int:
	return 90

func getFemininity() -> int:
	return 100

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("felinehead"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("ponytailhair2"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("felineears"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("demonhorns2"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthroarms"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("vagina"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anus"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("demontail"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("hoofs"))
	var breasts = GlobalRegistry.createBodypart("humanbreasts")
	breasts.size = 6
	giveBodypartUnlessSame(breasts)

func getDefaultEquipment():
	return ["LabcoatOutfit", "LaceBra", "LacePanties", "ElizaNecklace"]
	#return []
