extends Character

func _init():
	id = "luxecatgirl"
	
	pickedSkin="MonsterGirl"
	pickedSkinRColor=Color("#b37162ff")
	pickedSkinGColor=Color("#b20b29ff")
	pickedSkinBColor=Color("#690d0dff")
	npcSkinData={
	"hair": {"r": Color("#9d0202ff"),"g": Color("#9b0b8fff"),"b": Color("#7226b6ff"),},
	"ears": {"r": Color("#891917ff"),"g": Color("#cca2a2ff"),"b": Color("#f3e9e9ff"),},
	"tail": {"r": Color("#891917ff"),"g": Color("#790402ff"),"b": Color("#891917ff"),},
	}
	disableSerialization = true
	
func _getName():
	return "Catgirl"

func getGender():
	return Gender.Female
	
func getSmallDescription() -> String:
	return "A cute slave with a naive stare"

#func getChatColor():
#	return "#E24F4D"

func getSpecies():
	return ["feline", "human"]

func getThickness() -> int:
	return 50

func getFemininity() -> int:
	return 0

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	var breasts = GlobalRegistry.createBodypart("humanbreasts")
	breasts.size = BreastsSize.B
	giveBodypartUnlessSame(breasts)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anus"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("vagina"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("digilegs"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthroarms"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("felineears2"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("sockethair"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("felinetail"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("humanhead"))

func getDefaultEquipment():
	return ["oldcollar"]
