extends Node

func _ready() -> void:
	var skeleton := Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	add_child(skeleton)
	skeleton.add_bone("Bone")
	skeleton.set_bone_rest(0, Transform3D.IDENTITY)
	var modifier := DollBonePoseModifier.new()
	modifier.name = "Modifier"
	skeleton.add_child(modifier)
	await get_tree().process_frame
	modifier.set_custom_pose(0, Transform3D.IDENTITY.scaled(Vector3(2.0, 2.0, 2.0)))
	for i in range(5):
		await get_tree().process_frame
		print("MOD_TEST: scale=", skeleton.get_bone_pose(0).basis.get_scale())
	modifier.modification_processed.connect(func():
		print("MOD_TEST: signal_scale=", skeleton.get_bone_pose(0).basis.get_scale())
	)
	await get_tree().process_frame
	await get_tree().process_frame
	print("MOD_TEST: done")
	get_tree().quit()
