extends Character

func _init():
	id = "alexrynardyp"
	
	npcCharacterType = CharacterType.Generic
	
	pickedSkin="CunningSkin"
	pickedSkinRColor=Color("#e07a35ff")
	pickedSkinGColor=Color("#e7e7e7ff")
	pickedSkinBColor=Color("#512c13ff")
	npcSkinData={
	"hair": {"r": Color("#1f1f1fff"),"g": Color("#090909ff"),"b": Color("#b8542dff"),},
	"ears": {"b": Color("#ffffffff"),},
	"arms": {"g": Color("#070707ff"),},
	"penis": {"g": Color("#d2160cff"),"b": Color("#8b0000ff"),},
	"legs": {"g": Color("#070707ff"),},
	}
	
	disableSerialization = true
	
func _getName():
	return "Alex Rynard"

func getGender():
	return Gender.Male
	
func getSmallDescription() -> String:
	return "Male fox with a cold stare."

func getSpecies():
	return ["canine"]

func getChatColor():
	return '#FFF60C'

func getThickness() -> int:
	return 70

func getFemininity() -> int:
	return 0

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("foxhead"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("ponytailhair"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("canineears"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthroarms"))
	var breasts = GlobalRegistry.createBodypart("malebreasts")
	breasts.size = -1
	giveBodypartUnlessSame(breasts)
	var penis = GlobalRegistry.createBodypart("caninepenis")
	penis.lengthCM = 18
	penis.ballsScale = 1
	giveBodypartUnlessSame(penis)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anus"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("foxtail"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("digilegs"))

func getDefaultEquipment():
	return ["EngineerClothes", "plainBriefs"]
