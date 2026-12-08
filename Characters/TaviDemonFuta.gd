extends Character

func _init():
	id = "taviDemonFuta"
	
	pickedSkin="TaviSkin"
	pickedSkinRColor=Color("#57197cff")
	pickedSkinGColor=Color("#fedaffff")
	pickedSkinBColor=Color("#00ff1cff")
	npcSkinData={
	"hair": {"r": Color("#7f1b9bff"),"g": Color("#00ff0fff"),"b": Color("#631c89ff"),},
	"horns": {"r": Color("#23142aff"),"g": Color("#0c2d16ff"),},
	"penis": {"g": Color("#44f45dff"),"b": Color("#0c6214ff"),},
	}
	
func _getName():
	return "Tavi"

func getGender():
	return Gender.Female
	
func getSmallDescription() -> String:
	return "A very tall demon-feline with a unique purple and green fur pattern and shining red/green eyes"

func getSpecies():
	return ["feline", "demon"]

func getThickness() -> int:
	return 110

func getFemininity() -> int:
	return 100

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("felinehead"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("tavihair"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("felineears"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("demonhorns2"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthroarms"))
	var penis = GlobalRegistry.createBodypart("equinepenis")
	penis.lengthCM = 25
	penis.ballsScale = 1
	giveBodypartUnlessSame(penis)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("vagina"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anus"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("demontail"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("hoofs"))
	var breasts = GlobalRegistry.createBodypart("humanbreasts")
	breasts.size = 8
	giveBodypartUnlessSame(breasts)
