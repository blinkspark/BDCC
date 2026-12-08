extends Node3D

func setDildosVisible(isVis):
	if(isVis):
		$BDSMMachine/Skeleton3D/Plane.set_surface_override_material(0, preload("res://Player/Props/BDSMMachine.tres"))
	else:
		$BDSMMachine/Skeleton3D/Plane.set_surface_override_material(0, preload("res://Player/Props/BDSMMachineNoDildos.tres"))
