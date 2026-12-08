extends RefCounted
class_name MyProjectSettings

# Persists only the renderer choice in user://override.cfg.

const settingsPath = "user://override.cfg"

var driverName:String = "forward_plus"
var forceSoftwareSkinning:bool = false
var depthPrepass:bool = true

func setDriverName(newDriverName:String):
	if(!(newDriverName in ["forward_plus", "mobile", "gl_compatibility"])):
		return false
	driverName = newDriverName
	return true

func setForceSoftwareSkinning(newForce:bool):
	forceSoftwareSkinning = newForce

func _init():
	driverName = ProjectSettings.get_setting("rendering/renderer/rendering_method", "forward_plus")

func save():
	var text = "config_version=5
"
	text += "[rendering]
"
	text += "renderer/rendering_method=\""+driverName+"\"
"
	
	var file = File.new()
	file.open(settingsPath, file.WRITE_READ)
	file.store_string(text)
	file.close()

func resetToDefault():
	var dir = Directory.new()
	if(dir.file_exists(settingsPath)):
		dir.remove(settingsPath)
