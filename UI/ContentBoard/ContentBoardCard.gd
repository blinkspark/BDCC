@tool
extends PanelContainer

@export var contentID := ""
@export var contentName := "": set = setContentName
@export var contentDesc := "": set = setContentDesc

@onready var name_label = $"%NameLabel"
@onready var desc_label = $"%DescLabel"
@onready var status_label = $"%StatusLabel"

@export var bgColor := Color("#0a2868"): set = setBGColor
@export var borderColor := Color("#12142b"): set = setBorderColor

@export var updateStuff: bool: set = doDebugUpdateStuff
@onready var selection_container = $"%SelectionContainer"

signal onPressed(_contentID, _panel)

func _on_PressButton_pressed():
	emit_signal("onPressed", contentID, self)
	get_parent().triggerCardPress(contentID, self)

func setContentName(_text:String):
	contentName = _text
	if(Engine.is_editor_hint() && name_label):
		$"%NameLabel".text = _text

func setContentDesc(_text:String):
	contentDesc = _text
	if(Engine.is_editor_hint() && desc_label):
		$"%DescLabel".text = _text

func _ready():
	if(!Engine.is_editor_hint()):
		selection_container.visible = false
		name_label.text = contentName
		desc_label.text = contentDesc
		updateColors()

		var theBoardEntry:ContentBoardEntryBase = GlobalRegistry.getContentBoardEntry(contentID)
		if(!theBoardEntry):
			# Fallback
			var theScript = load("res://UI/ContentBoard/Entries/"+contentID+".gd")
			if(theScript):
				theBoardEntry = theScript.new()
		
		if(theBoardEntry):
			var theStatus:int = theBoardEntry.getStatus()
			status_label.text = ContentBoardStatus.getText(theStatus)
			status_label["theme_override_colors/font_color"] = ContentBoardStatus.getColor(theStatus)
			
			name_label.text = theBoardEntry.getName()
			desc_label.text = theBoardEntry.getDesc(false)
			
func updateColors():
	var theStyle := preload("res://UI/ContentBoard/Util/ContentBoardCardStyle.tres").duplicate()
	theStyle.bg_color = bgColor
	theStyle.border_color = borderColor
	
	set("theme_override_styles/panel", theStyle)

func setBGColor(_color:Color):
	bgColor = _color
	updateColors()

func setBorderColor(_color:Color):
	borderColor = _color
	updateColors()

func doDebugUpdateStuff(_u:bool):
	if(!_u):
		return
	$"%NameLabel".text = contentName
	$"%DescLabel".text = contentDesc
	updateColors()

func setSelected(_b:bool):
	selection_container.visible = _b

func getContentID() -> String:
	return contentID
