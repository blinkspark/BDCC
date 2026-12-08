extends Character

func _init():
	id = "psmilkofficer"
	npcHasMenstrualCycle = false
	
	pickedSkin="LoyalSkin"
	pickedSkinRColor=Color("#4d2728ff")
	pickedSkinGColor=Color("#26140eff")
	pickedSkinBColor=Color("#803122ff")
	npcSkinData={
	"hair": {"r": Color("#7c5643ff"),"g": Color("#895231ff"),"b": Color("#3f5e9eff"),},
	"ears": {"skin": "wolfearspierced2","g": Color("#2d4eb4ff"),"b": Color("#868cc0ff"),},
	"penis": {"skin": "Weiny","g": Color("#3272faff"),"b": Color("#37197bff"),},
	}
	
	
func _getName():
	return "Officer"

func getGender():
	return Gender.Male
	
func getSmallDescription() -> String:
	return "A strong male wolf."

func getSpecies():
	return [Species.Canine]

func getThickness() -> int:
	return 50

func getFemininity() -> int:
	return 50

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("wolfhead"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("combedbackhair"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("wolfears"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthroarms"))
	var breasts = GlobalRegistry.createBodypart("malebreasts")
	breasts.size = 0
	giveBodypartUnlessSame(breasts)
	var penis = GlobalRegistry.createBodypart("caninepenis")
	penis.lengthCM = 25
	penis.ballsScale = 1
	giveBodypartUnlessSame(penis)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anus"))
	var tail = GlobalRegistry.createBodypart("caninetail")
	tail.tailScale = 1
	giveBodypartUnlessSame(tail)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("digilegs"))

func getDefaultEquipment():
	return ["OfficialClothes"]

#func getLootTable(_battleName):
#	return InmateLoot.new()
