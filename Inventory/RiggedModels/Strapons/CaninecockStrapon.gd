extends "res://Player/Player3D/Parts/Part3D.gd"

func setColor(newColor):
	for mesh in [$bodywidepng, $PenisRigged]:
		var theMat1:StandardMaterial3D = mesh.get_surface_override_material(0)
		var newMat:StandardMaterial3D = theMat1.duplicate()
		newMat.albedo_color = newColor
		mesh.set_surface_override_material(0, newMat)
