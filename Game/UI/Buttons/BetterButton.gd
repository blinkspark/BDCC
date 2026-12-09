extends Button
class_name BetterButton

@export var myButtonText:String = ""
@export var myTooltipName:String = ""
@export var myTooltipDesc:String = ""

@export var shouldScaleToUIButtonSize:bool = true
@export var shouldShowShortcut:bool = true
@export var allowDoubleTabSetting:bool = false
@export var instantTooltip:bool = false

# Optional overrides for the main game-screen choice buttons. These are set by
# GameUI before the button enters the tree so the bottom choices stay readable
# without changing the main menu / options buttons.
@export var forceMinHeight:float = 0.0
@export var forceFontSize:int = 0

@export var myShortcutKey:String = ""
@export var myShortcutCtrl:bool = false

@onready var key_label = $"%KeyLabel"
@onready var button_label = $"%ButtonLabel"

var showingDescription:bool = false

signal pressedActually

func _ready():
	#if(false):
	#	KEY_1
	
	if(shouldShowShortcut && OPTIONS.shouldShowShortcuts()):
		key_label.visible = true
	else:
		key_label.visible = false
	
	updateButtonSize()
	
	if(!text.is_empty() && myButtonText.is_empty()):
		myButtonText = text
	text = " "
	
	if(!tooltip_text.is_empty() && myTooltipDesc.is_empty()):
		myTooltipDesc = tooltip_text
	tooltip_text = ""
	updateButtonText()
	
	if(!myShortcutKey.is_empty()):
		setShortcutPhysicalScancode(OS.find_keycode_from_string(myShortcutKey), myShortcutCtrl)
	checkDisabled()

	# The initial Control size is not reliable inside containers (it can be the
	# unlaid-out scene rect). Re-evaluate the text/label mode after layout.
	resized.connect(updateButtonText)
	updateButtonText.call_deferred()
	
	OPTIONS.connect("onLayoutChange", Callable(self, "updateButtonSize"))

func updateButtonSize():
	var minButtonSize:float = OPTIONS.getUiButtonSize()
	if(shouldScaleToUIButtonSize):
		if(minButtonSize > 0):
			custom_minimum_size = Vector2(0, 20 + minButtonSize * 16)
		else:
			custom_minimum_size = Vector2(0.0, 0.0)
	else:
		custom_minimum_size = Vector2(0.0, 0.0)
	if(forceMinHeight > 0.0):
		custom_minimum_size.y = max(custom_minimum_size.y, forceMinHeight)
	if(OPTIONS.isTouchFriendlyUI()):
		custom_minimum_size.y = max(custom_minimum_size.y, 68.0)

	if(forceFontSize > 0):
		add_theme_font_size_override("font_size", forceFontSize)
		if(button_label != null):
			button_label.add_theme_font_size_override("font_size", forceFontSize)
		
	
func setButtonText(_text:String):
	myButtonText = _text
	updateButtonText()

func updateButtonText():
	var useLabelMode:bool = size.y >= 45.0 or forceMinHeight >= 45.0
	if(!useLabelMode):
		text = myButtonText
		button_label.text = ""
	else:
		text = ""
		button_label.text = myButtonText

func setShortcutPhysicalScancode(code:int, reqControl:bool = false):
	var newShortcut = Shortcut.new()
	var inputKey = InputEventKey.new()
	inputKey.physical_keycode = code
	inputKey.ctrl_pressed = reqControl
	newShortcut.events = [inputKey]
	shortcut = newShortcut

	key_label.text = ("ctrl+" if reqControl else "")+OS.get_keycode_string(code)

func _on_BetterButton_mouse_entered():
	showTooltip()
	
func _on_BetterButton_mouse_exited():
	hideTooltip()

func showTooltip():
	if(myTooltipName.is_empty() && myTooltipDesc.is_empty()):
		return
	GlobalTooltip.showTooltip(self, myTooltipName if !myTooltipName.is_empty() else myButtonText, myTooltipDesc, false, !instantTooltip)

func hideTooltip():
	GlobalTooltip.hideTooltip(self)

func setTooltipText(_name:String, _desc:String):
	myTooltipName = _name
	myTooltipDesc = _name
	GlobalTooltip.setTooltipText(self, myTooltipName if !myTooltipName.is_empty() else myButtonText, myTooltipDesc)


func _on_BetterButton_pressed():
	if(DisplayServer.is_touchscreen_available() && OPTIONS.shouldRequireDoubleTapOnMobile() && allowDoubleTabSetting):
		if(!showingDescription):
			showingDescription = true
			emit_signal("mouse_entered")
		else:
			showingDescription = false
			emit_signal("pressedActually")
	else:
		emit_signal("pressedActually")

func setIsDisabled(_dis:bool):
	if(_dis == disabled):
		return
	disabled = _dis
	checkDisabled()

func checkDisabled():
	if(disabled):
		button_label["theme_override_colors/font_color"] = Color(0.44, 0.44, 0.44)
	else:
		button_label["theme_override_colors/font_color"] = Color.WHITE
