class_name File
extends RefCounted
## Temporary Godot 3.x File compatibility shim.
## Bridges the removed `File` class to Godot 4's `FileAccess`.
## TODO: replace call sites with `FileAccess` and remove this shim.

const READ = FileAccess.READ
const WRITE = FileAccess.WRITE
const READ_WRITE = FileAccess.READ_WRITE
const WRITE_READ = FileAccess.WRITE_READ

const COMPRESSION_FASTLZ = FileAccess.COMPRESSION_FASTLZ
const COMPRESSION_DEFLATE = FileAccess.COMPRESSION_DEFLATE
const COMPRESSION_ZSTD = FileAccess.COMPRESSION_ZSTD
const COMPRESSION_GZIP = FileAccess.COMPRESSION_GZIP
const COMPRESSION_BROTLI = FileAccess.COMPRESSION_BROTLI

var _file: FileAccess = null
var _path: String = ""

static func file_exists(path: String) -> bool:
	return FileAccess.file_exists(path)

static func get_file_as_string(path: String) -> String:
	return FileAccess.get_file_as_string(path)

static func get_md5(path: String) -> String:
	return FileAccess.get_md5(path)

static func get_sha256(path: String) -> String:
	return FileAccess.get_sha256(path)

func open(path: String, flags: int) -> Error:
	_path = path
	_file = FileAccess.open(path, flags)
	return OK if _file != null else FileAccess.get_open_error()

func close() -> void:
	if _file != null:
		_file.close()
		_file = null

func flush() -> void:
	if _file != null:
		_file.flush()

func store_line(line: String) -> void:
	if _file != null:
		_file.store_line(line)

func store_string(string: String) -> void:
	if _file != null:
		_file.store_string(string)

func store_buffer(buffer: PackedByteArray) -> void:
	if _file != null:
		_file.store_buffer(buffer)

func store_var(value: Variant, full_objects: bool = false) -> void:
	if _file != null:
		_file.store_var(value, full_objects)

func get_as_text() -> String:
	return _file.get_as_text() if _file != null else ""

func get_line() -> String:
	return _file.get_line() if _file != null else ""

func get_var(allow_objects: bool = false) -> Variant:
	return _file.get_var(allow_objects) if _file != null else null

func eof_reached() -> bool:
	return _file.eof_reached() if _file != null else true

func get_error() -> Error:
	return _file.get_error() if _file != null else ERR_FILE_CANT_OPEN

func get_position() -> int:
	return _file.get_position() if _file != null else 0

func seek(position: int) -> void:
	if _file != null:
		_file.seek(position)

func get_length() -> int:
	return _file.get_length() if _file != null else 0

func get_path() -> String:
	return _path
