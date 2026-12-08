extends TextureRect


# Declare member variables here. Examples:
# var a = 2
# var b = "text"
@export var viewportPath: NodePath
var viewport:SubViewport

var ignoreEvents:bool = false

# Called when the node enters the scene tree for the first time.
func _ready():
	viewport = get_node(viewportPath)
	_fill_parent()
	call_deferred("init_texture")

func _fill_parent() -> void:
	var p := get_parent()
	if p is Control and not p is Container:
		if anchor_right != 1.0:
			anchor_right = 1.0
		if anchor_bottom != 1.0:
			anchor_bottom = 1.0
		offset_left = 0.0
		offset_top = 0.0
		offset_right = 0.0
		offset_bottom = 0.0


func init_texture():
	if(viewport == null):
		return
	#var renderTexture = ViewportTexture.new()
	#renderTexture.viewport_path = viewportPath
	#texture = renderTexture
	
	
	texture = viewport.get_texture()
	viewport.size = getPixelSize()
	# The first deferred call can run before container layout finishes (e.g. in
	# exported builds), so refresh once more after a frame.
	await get_tree().process_frame
	if(is_inside_tree() && viewport != null):
		viewport.size = getPixelSize()
	#var camera:Camera2D = viewport.get_node("Camera2D")
	#camera.custom_viewport = viewport
	#viewport.size = rect_size
	#texture.viewport_path = get_path_to($Viewport)

func _process(_delta: float) -> void:
	if(viewport == null || !is_inside_tree()):
		return
	var p := get_parent()
	if p is Control and not p is Container and size != p.size:
		size = p.size
	var target_size: Vector2i = getPixelSize()
	if(target_size.x > 1 && target_size.y > 1 && viewport.size != target_size):
		viewport.size = target_size

func getPixelSize():
	var globalRect = get_global_rect()
	var newSize
	
	if(is_nan(globalRect.position.x) || is_nan(globalRect.position.y) || is_nan(globalRect.size.x) || is_nan(globalRect.size.y)):
		if(viewport == null):
			return Vector2i(32, 32)
		return viewport.size
	
	newSize = globalRect.size
	return Vector2i(roundi(newSize.x), roundi(newSize.y))
	#return Vector2(round(currentWindowSize.x/2), round(currentWindowSize.y))

# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	print(str(viewport.get_node("Camera2D").get_camera_screen_center()))
	#var currentWindowSize = OS.window_size

	#print(get_viewport().is_size_override_enabled()," ", currentWindowSize)
	#print(get_global_rect()," ",getPixelSize()," curWin:",currentWindowSize)

func _notification(what):
	if(viewport == null):
		return
	
	if what == NOTIFICATION_RESIZED:
		viewport.size = getPixelSize()#size

func _input(event):
	if(ignoreEvents):
		return
	if(viewport != null):
		var globalTrans = get_global_transform().affine_inverse()
		
		#var newevent = event.xformed_by(globalTrans.affine_inverse())
		
		var scale_xf:Transform2D = Transform2D.IDENTITY
		scale_xf = globalTrans
		#scale_xf = scale_xf.translated(camera.get_camera_screen_center())
		
		var newevent = event.xformed_by(scale_xf)
		
		viewport.push_input(newevent)

