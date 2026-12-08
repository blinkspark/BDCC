extends Character

func _init():
	id = "rahiBarGuy"
	disableSerialization = true
	
	pickedSkin="MonsterGirl"
	pickedSkinRColor=Color("#e8e5e2ff")
	pickedSkinGColor=Color("#111017ff")
	pickedSkinBColor=Color("#e07841ff")
	npcSkinData={
	"hair": {"r": Color("#ffffffff"),"g": Color("#d3d3d3ff"),"b": Color("#a9a9a9ff"),},
	}
	
func _getName():
	return "Cat"

func getGender():
	return Gender.Male
	
func getSmallDescription() -> String:
	return "One of the bar visitors. A tall tough cat."

func getSpecies():
	return ["feline"]
	
func getThickness() -> int:
	return 70

func getFemininity() -> int:
	return 50

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("felinehead"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("messyhair"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("lynxears2"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("buffarms"))
	var breasts = GlobalRegistry.createBodypart("malebreasts")
	breasts.size = -1
	giveBodypartUnlessSame(breasts)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("shorttail"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("digilegs"))

func getDefaultEquipment():
	return ["CasualClothes"]
