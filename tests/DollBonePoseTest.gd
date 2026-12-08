extends Node
## Windowed regression test for the persistent bone custom-pose modifier.

const BONES := [
	"DeformBreasts",
	"DeformButt",
	"DeformBelly",
	"DeformThigh.L",
	"DeformThigh.R",
	"Tail1",
	"Penis",
	"Balls",
]

func _bone_scale(skeleton: Skeleton3D, bone_name: String) -> Vector3:
	var bone_id = skeleton.find_bone(bone_name)
	if bone_id < 0:
		return Vector3.ZERO
	return skeleton.get_bone_pose(bone_id).basis.get_scale()

func _print_scales(label: String, skeleton: Skeleton3D) -> void:
	for bone_name in BONES:
		print("BONE_TEST: ", label, " ", bone_name, "=", _bone_scale(skeleton, bone_name))

func _print_origins(label: String, skeleton: Skeleton3D) -> void:
	for bone_name in BONES:
		var bone_id = skeleton.find_bone(bone_name)
		if bone_id >= 0:
			print("BONE_TEST: ", label, "_origin ", bone_name, "=", skeleton.get_bone_pose(bone_id).origin)

func _ready() -> void:
	await get_tree().process_frame
	await GlobalRegistry.registerEverything()
	var main = load("res://Game/MainScene.tscn").instantiate()
	add_child(main)
	for i in range(120):
		await get_tree().process_frame

	var stage = GM.ui.getStage3d()
	stage.play(StageScene.Solo, "stand", {"pc": GM.pc.getID()})
	for i in range(90):
		await get_tree().process_frame

	var doll = stage.currentScene.doll
	var skeleton: Skeleton3D = doll.getDollSkeleton().getSkeleton()
	var modifier = doll.getBonePoseModifier()
	var modifier_scales: Dictionary = {}
	var modifier_origins: Dictionary = {}
	modifier.modification_processed.connect(func():
		for bone_name in BONES:
			var bone_id = skeleton.find_bone(bone_name)
			if bone_id >= 0:
				modifier_scales[bone_name] = _bone_scale(skeleton, bone_name)
				modifier_origins[bone_name] = skeleton.get_bone_pose(bone_id).origin
	)
	for bone_idx in range(skeleton.get_bone_count()):
		var bone_name: String = skeleton.get_bone_name(bone_idx)
		if bone_name.contains("Deform") or bone_name.contains("Breast") or bone_name.contains("Butt") or bone_name.contains("Belly"):
			print("BONE_TEST: bone=", bone_name)
	_print_scales("before", skeleton)
	_print_origins("before", skeleton)
	var before_origins: Dictionary = {}
	for bone_name in BONES:
		var before_bone_id = skeleton.find_bone(bone_name)
		if before_bone_id >= 0:
			before_origins[bone_name] = skeleton.get_bone_pose(before_bone_id).origin

	var viewport = GM.ui.playerPanel.viewport
	var anim_player = doll.getAnimPlayer()
	anim_player.speed_scale = 0.0
	await get_tree().process_frame
	await get_tree().process_frame
	var before_image = viewport.get_texture().get_image()
	before_image.save_png("user://doll_bone_before.png")

	doll.setBreastsScale(2.0)
	doll.setButtScale(2.0)
	doll.setPregnancy(1.0)
	doll.setThighThickness(1.0)
	doll.setPenisScale(2.0)
	doll.setBallsScale(2.0)
	for i in range(5):
		await get_tree().process_frame
	_print_scales("after", skeleton)
	var modified_breasts: Vector3 = modifier_scales.get("DeformBreasts", Vector3.ZERO)
	var modified_butt: Vector3 = modifier_scales.get("DeformButt", Vector3.ZERO)
	var modified_penis: Vector3 = modifier_scales.get("Penis", Vector3.ZERO)
	for bone_name in BONES:
		var bone_id = skeleton.find_bone(bone_name)
		print("BONE_TEST: custom_", bone_name, "=", modifier.has_custom_pose(bone_id))
		print("BONE_TEST: modified_", bone_name, "=", modifier_scales.get(bone_name, Vector3.ZERO))
		print("BONE_TEST: origin_", bone_name, "=", modifier_origins.get(bone_name, Vector3.ZERO))

	# Same animation frame: the image difference isolates the custom pose effect.
	await get_tree().process_frame
	await get_tree().process_frame
	var after_image = viewport.get_texture().get_image()
	after_image.save_png("user://doll_bone_after.png")

	# Stability: the modifier must not compound the custom scale every frame.
	for i in range(30):
		await get_tree().process_frame
	_print_scales("stable", skeleton)
	var stable_breasts: Vector3 = modifier_scales.get("DeformBreasts", Vector3.ZERO)
	var stable_butt: Vector3 = modifier_scales.get("DeformButt", Vector3.ZERO)
	var stable_penis: Vector3 = modifier_scales.get("Penis", Vector3.ZERO)
	print("BONE_TEST: stable_modified_breasts=", stable_breasts)
	print("BONE_TEST: stable_modified_butt=", stable_butt)
	print("BONE_TEST: stable_modified_penis=", stable_penis)

	# Unfreeze the standing animation without re-preparing the character.
	# The custom poses must survive while animation bones change every frame.
	anim_player.speed_scale = 1.0
	for i in range(30):
		await get_tree().process_frame
	_print_scales("animated", skeleton)
	var animated_breasts: Vector3 = modifier_scales.get("DeformBreasts", Vector3.ZERO)
	var animated_butt: Vector3 = modifier_scales.get("DeformButt", Vector3.ZERO)
	var animated_penis: Vector3 = modifier_scales.get("Penis", Vector3.ZERO)
	print("BONE_TEST: animated_modified_breasts=", animated_breasts)
	print("BONE_TEST: animated_modified_butt=", animated_butt)
	print("BONE_TEST: animated_modified_penis=", animated_penis)
	var belly_before: Vector3 = before_origins.get("DeformBelly", Vector3.ZERO)
	var belly_modified: Vector3 = modifier_origins.get("DeformBelly", Vector3.ZERO)
	var belly_offset: float = belly_before.distance_to(belly_modified)
	print("BONE_TEST: belly_offset=", belly_offset)

	var b = before_image.get_data()
	var a = after_image.get_data()
	var diff := 0
	var same_size: bool = b.size() == a.size()
	if same_size:
		for i in range(b.size()):
			if b[i] != a[i]:
				diff += 1
	print("BONE_TEST: before_size=", before_image.get_size(), " after_size=", after_image.get_size())
	print("BONE_TEST: diff_bytes=", diff, " same_size=", same_size)
	var pass_breasts := modified_breasts.x >= 1.9 and animated_breasts.x >= 1.9 and stable_breasts.x >= 1.9
	var pass_butt := modified_butt.x >= 2.3 and animated_butt.x >= 2.3 and stable_butt.x >= 2.3
	var pass_penis := modified_penis.x >= 1.9 and animated_penis.x >= 1.9 and stable_penis.x >= 1.9
	var pass_belly := belly_offset > 0.1
	var pass_image: bool = diff > 1000
	var passed: bool = pass_breasts and pass_butt and pass_penis and pass_belly and pass_image and same_size
	print("BONE_TEST: pass_breasts=", pass_breasts, " pass_butt=", pass_butt, " pass_penis=", pass_penis, " pass_belly=", pass_belly, " pass_image=", pass_image)
	print("BONE_TEST: PASS=", passed)

	print("BONE_TEST: modifier_active=", modifier.active, " parent=", modifier.get_parent())
	print("BONE_TEST: done")
	if passed:
		get_tree().quit(0)
	else:
		get_tree().quit(1)
