extends Character

func _init():
	id = "luxedad"
	
	pickedSkin="SoftSpikySkin"
	pickedSkinRColor=Color("#171717ff")
	pickedSkinGColor=Color("#353535ff")
	pickedSkinBColor=Color("#7c7c7cff")
	npcSkinData={
	"hair": {"r": Color("#171717ff"),"g": Color("#828282ff"),"b": Color("#232323ff"),},
	"penis": {"skin": "Weiny",},
	"tail": {"g": Color("#141414ff"),"b": Color("#343434ff"),},
	}
	disableSerialization = true
	
func _getName():
	return "Father"

func getGender():
	return Gender.Male
	
func getSmallDescription() -> String:
	return "Your father."

func getChatColor():
	return "#999999"

func getSpecies():
	return ["canine"]

func getThickness() -> int:
	return 60

func getFemininity() -> int:
	return 50

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("wolfhead"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("manehair"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("wolfears"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("buffarms"))
	var breasts = GlobalRegistry.createBodypart("malebreasts")
	breasts.size = 0
	giveBodypartUnlessSame(breasts)
	var penis = GlobalRegistry.createBodypart("caninepenis")
	penis.lengthCM = 30
	penis.ballsScale = 1
	giveBodypartUnlessSame(penis)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anus"))
	var tail = GlobalRegistry.createBodypart("caninetail")
	tail.tailScale = 1
	giveBodypartUnlessSame(tail)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("digilegs"))

func getDefaultEquipment():
	return ["OfficialClothesRed", "plainBriefs"]
