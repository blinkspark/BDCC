extends HBoxContainer

var id

func setArgs(_args):
	if("value" in _args):
		$CheckBox.button_pressed = _args["value"]
	if("name" in _args):
		$Label.text = _args["name"]

func getResult():
	return $CheckBox.pressed
