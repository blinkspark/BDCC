extends Character

func _init():
	id = "gymbully2"
	
	npcLevel = 10
	npcBasePain = 180
	npcBaseLust = 150
	npcCharacterType = CharacterType.Inmate
	
	pickedSkin="SoftSpikySkin"
	pickedSkinRColor=Color("#de9c71ff")
	pickedSkinGColor=Color("#dcdcdcff")
	pickedSkinBColor=Color("#7f573cff")
	npcSkinData={
	"head": {"skin": "StripesSkin",},
	"hair": {"r": Color("#2c1e14ff"),"g": Color("#1c1c1cff"),"b": Color("#000000ff"),},
	"arms": {"skin": "WoonaSkin",},
	"penis": {"g": Color("#ff0000ff"),"b": Color("#8b0000ff"),},
	"legs": {"skin": "MonsterGirl",},
	}
	
	npcLustInterests = {

	}
	
func _getName():
	return "Quiet Bully"

func getGender():
	return Gender.Male
	
func getSmallDescription() -> String:
	return "Red inmate, has a red band on his head."

func getSpecies():
	return ["canine"]
	
func _getAttacks():
	return ["biteattack", "simplekickattack", "shoveattack", "trygetupattack"]

func getThickness() -> int:
	return 60

func getFemininity() -> int:
	return 0

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("caninehead"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("messyhair"))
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
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("caninetail"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("digilegs"))

func getLootTable(_battleName):
	return InmateLoot.new()

func getDefaultEquipment():
	return ["inmatecollar", "inmateuniformHighsec"]

func getCombatStance() -> int:
	return CombatStance.STANCE_COMBAT_DEFAULT
