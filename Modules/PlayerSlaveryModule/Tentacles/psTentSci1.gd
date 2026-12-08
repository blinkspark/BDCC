extends Character

func _init():
	id = "psTentSci1"
	
	pickedSkin="SoftSpikySkin"
	pickedSkinRColor=Color("#af9884ff")
	pickedSkinGColor=Color("#6e6053ff")
	pickedSkinBColor=Color("#e1d8d0ff")
	npcSkinData={
	"hair": {"skin": "sockethairoverlap","r": Color("#493a2dff"),"g": Color("#473628ff"),"b": Color("#ad9178ff"),},
	"ears": {"g": Color("#fe6a23ff"),},
	"arms": {"skin": "AngledSkin","b": Color("#fe6a23ff"),},
	"penis": {"skin": "bodymodcanine","g": Color("#fe6a23ff"),"b": Color("#1c00ffff"),},
	"tail": {"skin": "LuxeSkin",},
	"legs": {"skin": "LuxeSkin","b": Color("#fe6a23ff"),},
	}
	
	npcHasMenstrualCycle = true
	
func _getName():
	return "Wolf scientist"

func getGender():
	return Gender.Male
	
func getSmallDescription() -> String:
	return "A wolf scientist."

#func getChatColor():
#	return "#D8D500"

func getSpecies():
	return ["canine"]

func getThickness() -> int:
	return 60

func getFemininity() -> int:
	return 20

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("wolfhead"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("sockethair"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("wolfears"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthroarms"))
	var breasts = GlobalRegistry.createBodypart("malebreasts")
	breasts.size = 0
	giveBodypartUnlessSame(breasts)
	var penis = GlobalRegistry.createBodypart("caninepenis")
	penis.lengthCM = 22
	penis.ballsScale = 1
	giveBodypartUnlessSame(penis)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anus"))
	var tail = GlobalRegistry.createBodypart("caninetail")
	tail.tailScale = 1
	giveBodypartUnlessSame(tail)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("digilegs"))

func getDefaultEquipment():
	return ["LabcoatOutfitMale"]
