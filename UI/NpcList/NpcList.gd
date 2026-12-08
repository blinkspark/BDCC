extends Control

@onready var npcRow = load("res://UI/NpcList/NPCRow.tscn")
@onready var container = $PanelContainer/VBoxC/ScrollC/VboxC2
@onready var nameButton = $PanelContainer/VBoxC/UpperPanel/HBoxContainer/Name
@onready var genderButton = $PanelContainer/VBoxC/UpperPanel/HBoxContainer/Gender
@onready var personalityButton = $PanelContainer/VBoxC/UpperPanel/HBoxContainer/Personality
@onready var childrenButton = $PanelContainer/VBoxC/UpperPanel/HBoxContainer/ChildrenAmount
@onready var popupWindow = $CenterContainer/Notification
@onready var popupWindowLabel = $CenterContainer/Notification/NotificationLabel
@onready var popupForgetButton = $CenterContainer/Notification/HBoxC/Forget
@onready var popupOkButton = $CenterContainer/Notification/HBoxC/Ok
@onready var popupCancelButton = $CenterContainer/Notification/HBoxC/Cancel
@onready var relationship = $PanelContainer/VBoxC/UpperPanel/HBoxContainer/Relationship

var _nameBtnState: bool = true
var _genderBtnState: bool = true
var _personalityBtnState: bool = true
var _childrenBtnState: bool = true
var _IDtoForget
var nodeToFree
signal onMeetNpcButton(ID, occupation)

func addRow(name: String, gender: String, subbyStat: float, ID: String, occupation: String, children: int = 0, canForget: bool = true, canMeet: bool = true):
	var newRow = npcRow.instantiate()
	container.add_child(newRow)
	newRow.initData(name, gender, subbyStat, ID, occupation, children, canForget, canMeet)
	newRow.setRelationShipData(GM.main.RS.getAffection("pc", ID), GM.main.RS.getLust("pc", ID))
	if(GM.main && GM.main.RS):
		var theSpecial:Array = GM.main.RS.getSpecialTextAndColor(ID)
		if(theSpecial.size() >= 2):
			newRow.setSpecialRelationship(theSpecial[0], theSpecial[1])
	newRow.connect("onForgetButtonPressed", Callable(self, "forgetNPC"))
	newRow.connect("onMeetButtonPressed", Callable(self, "meetNPC"))
	

var showedForgetPopup = false
func forgetNPC(ID, name, node):
	_IDtoForget = ID
	nodeToFree = node
	if(showedForgetPopup):
		_on_Forget_pressed()
		return
	sendPopupMessage("Are you sure you want to forget "+name+"? This will permanently remove "+name+" from the game. Keep in mind that if this character is pregnant, their pregnancy will be forgotten too. But any kids you had together will stay.", true)
	showedForgetPopup = true

func _on_Forget_pressed():
	GM.ui.clearCharactersPanel()
	nodeToFree.queue_free()
	nodeToFree = null
	GM.main.removeDynamicCharacter(_IDtoForget)
	resetNotificationWindow()


func _on_Cancel_pressed():
	resetNotificationWindow()


func meetNPC(ID, occupation):
	emit_signal("onMeetNpcButton", ID, occupation)


func sendPopupMessage(msgText: String = "", isForgetWindow: bool = false):
	if(isForgetWindow):
		popupForgetButton.visible = true
		popupCancelButton.visible = true
		popupWindowLabel.text = msgText
		popupWindow.popup_centered_ratio(0.3)
	else:
		popupOkButton.visible = true
		popupWindowLabel.text = msgText
		popupWindow.popup_centered_ratio(0.3)


func _on_Ok_pressed():
	resetNotificationWindow()


func resetNotificationWindow():
	popupForgetButton.visible = false
	popupOkButton.visible = false
	popupCancelButton.visible = false
	popupWindow.visible = false


func _on_Name_pressed():
	unpressAllButtons()
	nameButton.button_pressed = true
	
	var nodesSortedArr = container.get_children()
	
	if(_nameBtnState):
		nodesSortedArr.sort_custom(Callable(self, "sortNameAscending"))
	else:
		nodesSortedArr.sort_custom(Callable(self, "sortNameDescending"))
		
	for nodeNum in nodesSortedArr.size():
		container.move_child(nodesSortedArr[nodeNum], nodeNum)
	
	_nameBtnState = !_nameBtnState


func sortNameAscending(a: Node, b: Node):
	return a.getNpcName().naturalnocasecmp_to(b.getNpcName()) < 0


func sortNameDescending(a: Node, b: Node):
	return a.getNpcName().naturalnocasecmp_to(b.getNpcName()) > 0


func _on_Gender_pressed():
	unpressAllButtons()
	genderButton.button_pressed = true
	
	var nodesSortedArr = container.get_children()
	
	if(_genderBtnState):
		nodesSortedArr.sort_custom(Callable(self, "sortGenderAscending"))
	else:
		nodesSortedArr.sort_custom(Callable(self, "sortGenderDescending"))
		
	for nodeNum in nodesSortedArr.size():
		container.move_child(nodesSortedArr[nodeNum], nodeNum)
	
	_genderBtnState = !_genderBtnState


func sortGenderAscending(a: Node, b: Node):
	return a.getNpcGender().naturalnocasecmp_to(b.getNpcGender()) < 0
	
	
func sortGenderDescending(a: Node, b: Node):
	return a.getNpcGender().naturalnocasecmp_to(b.getNpcGender()) > 0


func _on_Personality_pressed():
	unpressAllButtons()
	personalityButton.button_pressed = true
	
	var nodesSortedArr = container.get_children()
	
	if(_personalityBtnState):
		nodesSortedArr.sort_custom(Callable(self, "sortPersonalityAscending"))
	else:
		nodesSortedArr.sort_custom(Callable(self, "sortPersonalityDescending"))
		
	for nodeNum in nodesSortedArr.size():
		container.move_child(nodesSortedArr[nodeNum], nodeNum)
	
	_personalityBtnState = !_personalityBtnState


func sortPersonalityAscending(a: Node, b: Node):
	return a.getSubbyStatRaw() < b.getSubbyStatRaw()
	
	
func sortPersonalityDescending(a: Node, b: Node):
	return a.getSubbyStatRaw() > b.getSubbyStatRaw()


func _on_ChildrenAmount_pressed():
	unpressAllButtons()
	childrenButton.button_pressed = true
	
	var nodesSortedArr = container.get_children()
	
	if(_childrenBtnState):
		nodesSortedArr.sort_custom(Callable(self, "sortChildrenAmountAscending"))
	else:
		nodesSortedArr.sort_custom(Callable(self, "sortChildrenAmountDescending"))
		
	for nodeNum in nodesSortedArr.size():
		container.move_child(nodesSortedArr[nodeNum], nodeNum)
	
	_childrenBtnState = !_childrenBtnState


func sortChildrenAmountAscending(a: Node, b: Node):
	return a.getAmountOfChildren() < b.getAmountOfChildren()
	
	
func sortChildrenAmountDescending(a: Node, b: Node):
	return a.getAmountOfChildren() > b.getAmountOfChildren()


func unpressAllButtons():
	nameButton.button_pressed = false
	genderButton.button_pressed = false
	personalityButton.button_pressed = false
	childrenButton.button_pressed = false
	relationship.button_pressed = false


func _on_Relationship_pressed():
	unpressAllButtons()
	relationship.button_pressed = true
	
	var nodesSortedArr = container.get_children()
	
	if(_childrenBtnState):
		nodesSortedArr.sort_custom(Callable(self, "sortRelationship"))
	else:
		nodesSortedArr.sort_custom(Callable(self, "sortRelationshipDescending"))
		
	for nodeNum in nodesSortedArr.size():
		container.move_child(nodesSortedArr[nodeNum], nodeNum)
	
	_childrenBtnState = !_childrenBtnState

func sortRelationship(a: Node, b: Node):
	return a.affection < b.affection
	
	
func sortRelationshipDescending(a: Node, b: Node):
	return a.affection > b.affection
