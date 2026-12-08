extends Node2D

var id:String
var loc
var floorid

@onready var icon = $Icon

func moveToPos(thePos:Vector2, _customOffset:bool = false, _theOffset:Vector2 = Vector2(0.0, 0.0)):
	
	var move_tween = create_tween()
	var target = thePos + (Vector2(RNG.randi_range(-16, 16), RNG.randi_range(-16, 16)) if !_customOffset else _theOffset)
	move_tween.set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN_OUT)
	move_tween.tween_property(self, "position", target, 0.5).from(global_position)

func setTexture(theTexture:Texture2D):
	icon.texture = theTexture

func setColor(theColor:Color):
	icon.self_modulate = theColor
