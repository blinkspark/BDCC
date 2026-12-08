extends Node3D

func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.15, 0.2, 0.35)
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var cam := Camera3D.new()
	cam.position = Vector3(0, 0, 5)
	add_child(cam)
	cam.current = true

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-45, -30, 0)
	add_child(light)

	var cube := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1, 1, 1)
	cube.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.RED
	cube.material_override = mat
	add_child(cube)

	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	var svc := SubViewportContainer.new()
	svc.position = Vector2(20, 20)
	svc.size = Vector2(320, 240)
	svc.stretch = true
	root.add_child(svc)

	var sv := SubViewport.new()
	sv.size = Vector2i(320, 240)
	sv.own_world_3d = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	svc.add_child(sv)

	var cam2 := Camera3D.new()
	cam2.position = Vector3(0, 0, 5)
	sv.add_child(cam2)
	cam2.current = true

	var light2 := DirectionalLight3D.new()
	light2.rotation_degrees = Vector3(-45, -30, 0)
	sv.add_child(light2)

	var cube2 := MeshInstance3D.new()
	var mesh2 := BoxMesh.new()
	mesh2.size = Vector3(1, 1, 1)
	cube2.mesh = mesh2
	var mat2 := StandardMaterial3D.new()
	mat2.albedo_color = Color.BLUE
	cube2.material_override = mat2
	sv.add_child(cube2)

	var label := Label.new()
	label.text = "MAIN 3D = RED / SUBVIEWPORT 3D = BLUE"
	label.position = Vector2(20, 280)
	root.add_child(label)
