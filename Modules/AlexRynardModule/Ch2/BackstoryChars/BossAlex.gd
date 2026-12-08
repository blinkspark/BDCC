extends Character

func _init():
	id = "boss_alex"
	
	npcCharacterType = CharacterType.Generic
	
	pickedSkin="VerySpiky"
	pickedSkinRColor=Color("#c78006ff")
	pickedSkinGColor=Color("#3d1717ff")
	pickedSkinBColor=Color("#904141ff")
	npcSkinData={
	"hair": {"r": Color("#361840ff"),"g": Color("#8b2d2dff"),"b": Color("#090909ff"),},
	"ears": {"b": Color("#ffffffff"),},
	"arms": {"g": Color("#070707ff"),},
	"legs": {"g": Color("#070707ff"),},
	}
	
	disableSerialization = true
	
func _getName():
	return "Boss"

func getGender():
	return Gender.Male
	
func getSmallDescription() -> String:
	return "Alex's boss."

func getSpecies():
	return ["canine"]

func getChatColor():
	return '#947CFF'

func getThickness() -> int:
	return 80

func getFemininity() -> int:
	return 50

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("foxhead"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("simplehair"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("canineears"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthroarms"))
	var breasts = GlobalRegistry.createBodypart("malebreasts")
	breasts.size = -1
	giveBodypartUnlessSame(breasts)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("foxtail"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("digilegs"))

func getDefaultEquipment():
	return ["OfficialClothes"]
