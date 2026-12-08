extends Character

func _init():
	id = "rush"
	
	npcLevel = 10
	npcBasePain = 150
	npcBaseLust = 75
	npcBaseStamina = 200
	npcCharacterType = CharacterType.Inmate
	
	
	pickedSkin="EmptySkin"
	pickedSkinRColor=Color("#3c3c3cff")
	pickedSkinGColor=Color("#5356a0ff")
	pickedSkinBColor=Color("#00377eff")
	npcSkinData={
	"head": {"skin": "SoftSpikySkin",},
	"hair": {"r": Color("#56c0c2ff"),"g": Color("#202d96ff"),"b": Color("#b75129ff"),},
	"ears": {"r": Color("#3c3c3cff"),"g": Color("#936c86ff"),"b": Color("#5356a0ff"),},
	"horns": {"r": Color("#5a4444ff"),"g": Color("#e4e4e4ff"),"b": Color("#b75129ff"),},
	"body": {"skin": "SoftSpikySkin",},
	"arms": {"skin": "WoonaSkin","r": Color("#5054baff"),"g": Color("#3c3c3cff"),"b": Color("#3c3c3cff"),},
	"penis": {"r": Color("#4b4fbcff"),"g": Color("#9d1818ff"),"b": Color("#dd3b61ff"),},
	"tail": {"skin": "SoftSpikySkin","r": Color("#3c3c3cff"),"g": Color("#56c0c2ff"),"b": Color("#5356a0ff"),},
	"legs": {"skin": "StripesSkin","g": Color("#432d23ff"),"b": Color("#5458c2ff"),},
	}
	npcPersonality = {
		PersonalityStat.Brat: 0.0,
		PersonalityStat.Mean: -0.3,
		PersonalityStat.Subby: -0.2,
		PersonalityStat.Impatient: -0.3,
		PersonalityStat.Naive: 0.6,
		PersonalityStat.Coward: -0.8,
	}
	npcFetishes = {
		Fetish.AnalSexReceiving : FetishInterest.Hates,
		Fetish.AnalSexGiving : FetishInterest.Loves,
		Fetish.VaginalSexGiving : FetishInterest.Hates,
		Fetish.OralSexReceiving : FetishInterest.Likes,
		Fetish.OralSexGiving : FetishInterest.Dislikes,
		Fetish.Sadism : FetishInterest.Dislikes,
		Fetish.Masochism : FetishInterest.Likes,
		Fetish.UnconsciousSex : FetishInterest.Hates,
		Fetish.BeingBred : FetishInterest.SlightlyDislikes,
		Fetish.Bondage : FetishInterest.SlightlyLikes,
		Fetish.Condoms : FetishInterest.Neutral,
		Fetish.DrugUse : FetishInterest.SlightlyDislikes,
		Fetish.Exhibitionism : FetishInterest.Dislikes,
		Fetish.HypnosisHypnotist : FetishInterest.Dislikes,
		Fetish.HypnosisSubject : FetishInterest.Loves
	}
	
	npcLustInterests = {
		InterestTopic.TallyMarks: Interest.SlightlyDislikes,
		InterestTopic.Bodywritings: Interest.Dislikes,
		InterestTopic.Gags: Interest.Likes,
		InterestTopic.Blindfolds: Interest.Likes,
		InterestTopic.BDSMRestraints: Interest.KindaLikes,
		InterestTopic.ButtPlugs: Interest.Dislikes,
		InterestTopic.VaginalPlugs: Interest.Dislikes,
		InterestTopic.FeminineBody: Interest.KindaLikes,
		InterestTopic.AndroBody: Interest.Likes,
		InterestTopic.MasculineBody: Interest.KindaLikes,
		InterestTopic.ThickBody: Interest.KindaLikes,
		InterestTopic.AverageMassBody: Interest.Likes,
		InterestTopic.SlimBody: Interest.ReallyLikes,
		InterestTopic.ThickButt: Interest.ReallyLikes,
		InterestTopic.AverageButt: Interest.Likes,
		InterestTopic.SlimButt: Interest.KindaLikes,
		InterestTopic.NoBreasts: Interest.Likes,
		InterestTopic.MediumBreasts: Interest.Dislikes,
		InterestTopic.BigBreasts: Interest.ReallyDislikes,
		InterestTopic.LactatingBreasts: Interest.ReallyDislikes,
		InterestTopic.StuffedPussy: Interest.Dislikes,
		InterestTopic.StuffedAss: Interest.Likes,
		InterestTopic.Pregnant: Interest.Dislikes,
		InterestTopic.StuffedThroat: Interest.KindaLikes,
		InterestTopic.CoveredInCum: Interest.KindaLikes,
		InterestTopic.CoveredInLotsOfCum: Interest.SlightlyDislikes,
		InterestTopic.FullyNaked: Interest.Likes,
		InterestTopic.ExposedPussy: Interest.Dislikes,
		InterestTopic.ExposedAnus: Interest.Loves,
		InterestTopic.ExposedCock: Interest.ReallyLikes,
		InterestTopic.ExposedPanties: Interest.KindaLikes,
		InterestTopic.ExposedBra: Interest.Dislikes,
		InterestTopic.LooseAnus: Interest.Loves,
		InterestTopic.LoosePussy: Interest.SlightlyDislikes,
		InterestTopic.TightAnus: Interest.KindaLikes,
		InterestTopic.TightPussy: Interest.SlightlyDislikes,
		InterestTopic.NoVagina: Interest.Loves,
		InterestTopic.HasVaginaOnly: Interest.Hates,
		InterestTopic.BigCock: Interest.SlightlyDislikes,
		InterestTopic.AverageCock: Interest.KindaLikes,
		InterestTopic.SmallCock: Interest.ReallyLikes,
		InterestTopic.NoCock: Interest.Hates,
		InterestTopic.HasCockOnly: Interest.Loves,
	}
	
func _getName():
	return "Rush"

func getGender():
	return Gender.Male

func getChatColor():
	return '#F46670'
	
func getSmallDescription() -> String:
	return "A towering stallion."
	
func getFightIntro(_battleName):
	return "Rush towers over you in a textbook boxing stance."

func getSpecies():
	return ["equine", "dragon"]
	
func _getAttacks():
	return ["biteattack", "simplekickattack", "AttackFury", "DestroyRestraintsAttack", "EvasiveManeuver", "FeralAssault", "trygetupattack"]
	
func getThickness() -> int:
	return 25

func getFemininity() -> int:
	return 0

func createBodyparts():
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("horseheadbig"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("mohawkhair"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("horseears"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("dragonhorns2"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anthrobody"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("buffarms"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("hoofs"))
	var penis = GlobalRegistry.createBodypart("equinepenis")
	penis.lengthCM = 25
	penis.ballsScale = 1.1
	giveBodypartUnlessSame(penis)
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("anus"))
	giveBodypartUnlessSame(GlobalRegistry.createBodypart("dragontail"))
	
func getLootTable(_battleName):
	if(_battleName == "boxing_serious"):
		return InmateLoot.new()
	else:
		return null

func getDefaultEquipment():
	return ["inmatecollar", "inmateuniformHighsec"]

func getCombatStance() -> int:
	return CombatStance.STANCE_COMBAT_RAISED
