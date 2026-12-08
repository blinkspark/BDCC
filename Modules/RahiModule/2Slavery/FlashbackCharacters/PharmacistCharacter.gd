extends Character

func _init():
	id = "rahiPharmGirl"
	disableSerialization = true
	
	pickedSkin="FerriSkin"
	pickedSkinRColor=Color("#f6b57fff")
	pickedSkinGColor=Color("#f7f8faff")
	pickedSkinBColor=Color("#ff8620ff")
	npcSkinData={
	"hair": {"r": Color("#f2f5f8ff"),"g": Color("#e1e1e1ff"),"b": Color("#959cb4ff"),},
	}
	
func _getName():
	return "Pharmacist girl"

func getGender():
	return Gender.Female
	
func getSmallDescription() -> String:
	return "A feline that sells drugs in the drugstore. Light3D brown fur, green eyes, short height."

func getSpecies():
	return ["feline"]
	
func getThickness() -> int:
	return 100

func getFemininity() -> int:
	return 100

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("felinehead"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("felineears"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthroarms"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("felinetail"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("digilegs"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("shorthair2"))
	var breasts = GlobalRegistry.createBodypart("humanbreasts")
	breasts.size = 5
	giveBodypartUnlessSame(breasts)

func getDefaultEquipment():
	return ["CasualClothes"]
