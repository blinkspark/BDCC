extends MarginContainer

var is_active := false
@export var showBelow = false

var _tween: Tween = null
@onready var _title := $VBoxContainer/Title
@onready var _body := $VBoxContainer/Body


func _ready() -> void:
	modulate = Color.TRANSPARENT
	set_is_active(false)


func _process(_delta: float) -> void:
	if(showBelow):
		global_position = get_global_mouse_position() - Vector2(size.x/2.0, 0) + pivot_offset
	else:
		global_position = get_global_mouse_position() - Vector2(size.x/2.0, size.y) - pivot_offset
	global_position.x = max(10, global_position.x)
	global_position.x = min(get_viewport_rect().size.x - 10 - size.x, global_position.x)
	global_position.y = max(10, global_position.y)
	global_position.y = min(get_viewport_rect().size.y - 10 - size.y, global_position.y)
	#rect_global_position.x = clamp(rect_global_position.x, 0, ProjectSettings.get("display/window/size/width") - rect_size.x)
	#rect_global_position.y = clamp(rect_global_position.y, 0, ProjectSettings.get("display/window/size/height") - rect_size.y)

func setIsWide(newWide: bool):
	if(newWide):
		custom_minimum_size.x = 500
	else:
		custom_minimum_size.x = 250

func set_is_active(value: bool, delayShow = false):
	is_active = value
	set_process(is_active)

	if _tween != null and _tween.is_valid():
		_tween.kill()
	if is_active:
		if(delayShow):
			_tween = create_tween()
			_tween.tween_property(self, "modulate", Color.WHITE, 0.6).from(Color(0.0, 0.0, 0.0, -6.0))
		else:
			modulate = Color.WHITE
	else:
		_tween = create_tween()
		_tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.2)

func is_tooltip_active():
	return is_active

func set_text(title: String, body: String):
	_title.text = title.capitalize()
	_body.text = body
	#yield(get_tree(), "idle_frame")
	#_body.set_size(Vector2(_body.get_size().x, _body.get_v_scroll().get_max()))
	await get_tree().process_frame
	size.y = 0
	size.x = 0
	#_body.set_size(Vector2(_body.get_size().x, _body.get_v_scroll().get_max()))
	#yield(get_tree(), "idle_frame")
	
	#rect_size = Vector2(0,0)
	#_body.rect_size = Vector2(0,0)
	#$VBoxContainer.rect_size = Vector2(250,0)

func setShowBelow(shbelow):
	showBelow = shbelow
