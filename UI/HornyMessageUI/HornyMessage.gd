extends Control

@onready var richTextLabel = $CanvasLayer/RichTextLabel
var tween: Tween = null

func _ready():
	visible = false

func showMessageOnScreen(msg: String) -> void: #do not spam with messages only intended to work with occasional ones for now
	visible = true
	if(tween != null && tween.is_running()):
		richTextLabel.append_text(msg)
	else:
		richTextLabel.append_text(msg)
		tween = create_tween()
		tween.set_parallel(true)
		tween.tween_property(richTextLabel, "visible_ratio", 1.0, 4.0).from(0.0).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN)
		tween.tween_property(richTextLabel, "scale", Vector2(1.8, 1.6), 6.0).from(Vector2(1.0, 1.0)).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(richTextLabel, "modulate:a", 1.0, 5.0).from(0.0).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(richTextLabel, "modulate:a", 0.0, 5.0).from(1.0).set_delay(5.0).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN_OUT)
		tween.finished.connect(_on_Tween_tween_all_completed)

func _on_Tween_tween_all_completed():
	richTextLabel.clear()
	visible = false
