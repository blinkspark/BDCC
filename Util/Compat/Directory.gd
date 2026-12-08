class_name Directory
extends RefCounted
## Temporary Godot 3.x Directory compatibility shim.
## Bridges the removed `Directory` class to Godot 4's `DirAccess`.
## TODO: replace call sites with `DirAccess` and remove this shim.

var _dir: DirAccess = null
var _path: String = ""

func open(path: String) -> Error:
	_path = path
	_dir = DirAccess.open(path)
	return OK if _dir != null else DirAccess.get_open_error()

func list_dir_begin() -> Error:
	return _dir.list_dir_begin() if _dir != null else ERR_UNCONFIGURED

func list_dir_end() -> void:
	if _dir != null:
		_dir.list_dir_end()

func get_next() -> String:
	var entry := _dir.get_next() if _dir != null else ""
	# In exported packs, Godot 4 lists converted resources as "<name>.<ext>.remap"
	# (the original path still loads through ResourceLoader). Godot 3's Directory
	# exposed the source name, so strip the suffix to keep folder scans working.
	if entry.ends_with(".remap"):
		entry = entry.trim_suffix(".remap")
	return entry

func current_is_dir() -> bool:
	return _dir.current_is_dir() if _dir != null else false

func file_exists(path: String) -> bool:
	return FileAccess.file_exists(path)

func dir_exists(path: String) -> bool:
	return DirAccess.dir_exists_absolute(path)

func make_dir(path: String) -> Error:
	return DirAccess.make_dir_absolute(path)

func make_dir_recursive(path: String) -> Error:
	return DirAccess.make_dir_recursive_absolute(path)

func remove(path: String) -> Error:
	return DirAccess.remove_absolute(path)

func rename(from: String, to: String) -> Error:
	return DirAccess.rename_absolute(from, to)

func copy(from: String, to: String) -> Error:
	return DirAccess.copy_absolute(from, to)

func change_dir(path: String) -> Error:
	return _dir.change_dir(path) if _dir != null else ERR_UNCONFIGURED

func get_files() -> Array:
	return Array(_dir.get_files()) if _dir != null else []

func get_directories() -> Array:
	return Array(_dir.get_directories()) if _dir != null else []

func get_current_dir() -> String:
	return _dir.get_current_dir() if _dir != null else _path

func get_space_left() -> int:
	return _dir.get_space_left() if _dir != null else 0
