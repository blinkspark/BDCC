class_name DollBonePoseModifier
extends SkeletonModifier3D
## Applies the Godot 3.x "bone custom pose" layer on top of animation poses.
##
## In Godot 3.x the final local transform was:
##     rest * (custom_pose * animation_pose)
## Godot 4's Skeleton3D stores absolute local poses, so we recover the
## animation-relative pose and re-apply the custom transform in rest space:
##     rest * custom_pose * (rest^-1 * animation_pose)

var _custom_poses: Dictionary = {}

func set_custom_pose(bone_id: int, custom_pose: Transform3D) -> void:
	if custom_pose.is_equal_approx(Transform3D.IDENTITY):
		_custom_poses.erase(bone_id)
	else:
		_custom_poses[bone_id] = custom_pose

func clear_custom_pose(bone_id: int) -> void:
	_custom_poses.erase(bone_id)

func clear_all_custom_poses() -> void:
	_custom_poses.clear()

func has_custom_pose(bone_id: int) -> bool:
	return _custom_poses.has(bone_id)

func get_custom_pose(bone_id: int) -> Transform3D:
	return _custom_poses.get(bone_id, Transform3D.IDENTITY)

func _process_modification_with_delta(_delta: float) -> void:
	var skeleton := get_skeleton()
	if skeleton == null:
		return
	for bone_id in _custom_poses.keys():
		var rest := skeleton.get_bone_rest(bone_id)
		var current := skeleton.get_bone_pose(bone_id)
		var animation_relative := rest.affine_inverse() * current
		skeleton.set_bone_pose(bone_id, rest * _custom_poses[bone_id] * animation_relative)
