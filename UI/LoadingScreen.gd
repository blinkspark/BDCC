extends Control

func _ready():
	if(GlobalRegistry.isInitialized):
		var _ok = get_tree().change_scene_to_file("res://UI/MainMenu/MainMenu.tscn")
		return
	OPTIONS.setSupportsVertical(true)
	var _ok = GlobalRegistry.connect("loadingUpdate", Callable(self, "onGlobalRegistryUpdate"))
	var _ok2 = GlobalRegistry.connect("loadingFinished", Callable(self, "onGlobalRegistryFinishedUpdate"))
	GlobalRegistry.registerEverything()

func onGlobalRegistryUpdate(percent, whatnext):
	$ProgressBar.value = percent * 100.0
	$ProgressBar/Label.text = str(whatnext) #str(Util.roundF(percent*100.0, 1))+"% " + 

func onGlobalRegistryFinishedUpdate():
	var _ok = get_tree().change_scene_to_file("res://UI/MainMenu/MainMenu.tscn")
	#var _ok = get_tree().change_scene("res://Game/Datapacks/UI/CrotchCode/UI/AnimPickerWidget.tscn")
