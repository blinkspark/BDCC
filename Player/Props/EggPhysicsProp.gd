extends RigidBody3D

@onready var tentacle_egg:MeshInstance3D = $TentacleEgg/TentacleEgg

const matPlant := preload("res://Player/Props/EggPlantMatCustom.tres")
const matWhite := preload("res://Player/Props/EggWhiteMatCustom.tres")
const matLatex := preload("res://Player/Props/LatexTentacles.tres")

func setPlant():
	tentacle_egg.set_surface_override_material(0, matPlant)

func setWhite(_color:Color = Color.WHITE):
	var theMat := matWhite.duplicate()
	theMat.set_shader_parameter("albedo", _color)
	#theMat.albedo_color = _color
	tentacle_egg.set_surface_override_material(0, theMat)

func setLatex():
	tentacle_egg.set_surface_override_material(0, matLatex)
