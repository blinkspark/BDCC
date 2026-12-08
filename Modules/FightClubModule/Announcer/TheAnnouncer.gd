extends Character

func _init():
	id = "announcer"
	
	pickedSkin="HumanSkin"
	pickedSkinRColor=Color("#593737ff")
	pickedSkinGColor=Color("#423028ff")
	pickedSkinBColor=Color("#a87d57ff")
	npcSkinData={
	"hair": {"r": Color("#000000ff"),"g": Color("#322727ff"),"b": Color("#090909ff"),},
	"ears": {"b": Color("#413937ff"),},
	"penis": {"g": Color("#5e3c3cff"),"b": Color("#412a2aff"),},
	}
	
	npcLevel = 1
	npcBasePain = 100
	npcBaseLust = 100
	npcCharacterType = CharacterType.Inmate
	
	npcLustInterests = {

	}
	
func _getName():
	return "The Announcer"

func getGender():
	return Gender.Male
	
func getSmallDescription() -> String:
	return "Lilac inmate. Pure human with a black skin and a very smooth voice"

func getChatColor():
	return "#EE3EFF"

func getSpecies():
	return ["human"]

func _getAttacks():
	return ["biteattack", "simplekickattack", "shoveattack", "trygetupattack"]

func getFightIntro(_battleName):
	return getName() + " gets into the combat stance and prepares for a fight."

func getThickness() -> int:
	return 60

func getFemininity() -> int:
	return 25

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	var breasts = GlobalRegistry.createBodypart("malebreasts")
	breasts.size = -1
	giveBodypartUnlessSame(breasts)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anus"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("plantilegs"))
	var penis = GlobalRegistry.createBodypart("humanpenis")
	penis.lengthCM = 15
	penis.ballsScale = 1
	giveBodypartUnlessSame(penis)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthroarms"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("humanears"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("coolhair"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("humanoldhead"))

func getLootTable(_battleName):
	return InmateLoot.new()

func getDefaultEquipment():
	return ["inmatecollar", "inmateuniformSexDeviant"]
