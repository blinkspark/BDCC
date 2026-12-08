extends Character

func _init():
	id = "jacki"
	npcCharacterType = CharacterType.Inmate
	
	pickedSkin="WildSkin"
	pickedSkinRColor=Color("#232323ff")
	pickedSkinGColor=Color("#605f5fff")
	pickedSkinBColor=Color("#d4cfcbff")
	npcSkinData={
	"hair": {"r": Color("#212121ff"),"g": Color("#890000ff"),"b": Color("#7d2b2bff"),},
	"ears": {"b": Color("#636363ff"),},
	"arms": {"g": Color("#473934ff"),},
	"legs": {"g": Color("#473934ff"),},
	}
	npcHasMenstrualCycle = true
	
func _getName():
	return "Jacki Northstar"

func getGender():
	return Gender.Female

func getSmallDescription() -> String:
	return "General pop inmate, medium-height feminine wolfy with dark fur and a fit body."

func getSpecies():
	return ["canine"]
	
func getChatColor():
	return "#E24646"
	
func getThickness() -> int:
	return 40

func getFemininity() -> int:
	return 20

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("caninehead"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("jackihair"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("canineears"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthroarms"))
	var breasts = GlobalRegistry.createBodypart("humanbreasts")
	breasts.size = 2
	giveBodypartUnlessSame(breasts)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("vagina"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anus"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("caninetail"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("digilegs"))

func getDefaultEquipment():
	var jackiModule = GlobalRegistry.getModule("JackiModule")
	
	var defaultStuff = ["inmatecollar", "JackiChastityPiercings"]
	
	if(jackiModule.shouldWearSportsBra()):
		defaultStuff.append("sportyTop")
	if(jackiModule.shouldWearSportsShorts()):
		defaultStuff.append("sportyBriefs")
	if(!jackiModule.shouldUnderwear()):
		defaultStuff.append("inmateuniform")
	
	return defaultStuff

func updateBodyparts():
	var jackiModule = GlobalRegistry.getModule("JackiModule")
	
	if(jackiModule.shouldWearSportsBra() && !getInventory().hasSlotEquipped(InventorySlot.UnderwearTop)):
		getInventory().equipItem(GlobalRegistry.createItemNoID("sportyTop"))
	if(jackiModule.shouldWearSportsShorts() && !getInventory().hasSlotEquipped(InventorySlot.UnderwearBottom)):
		getInventory().equipItem(GlobalRegistry.createItemNoID("sportyBriefs"))
	if(jackiModule.shouldUnderwear() && getInventory().hasSlotEquipped(InventorySlot.Body)):
		getInventory().removeItemFromSlot(InventorySlot.Body)
		
