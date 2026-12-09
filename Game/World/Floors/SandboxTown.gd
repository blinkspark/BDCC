extends SubGameWorld

const ROOM_SCENE = preload("res://Game/World/GameRoom.tscn")
const TOWN_SIZE := 32
const CELL_SIZE := 64

const BUILDINGS := [
	Rect2i(3, 3, 6, 6),
	Rect2i(23, 3, 6, 6),
	Rect2i(3, 23, 6, 6),
	Rect2i(23, 23, 6, 6),
	Rect2i(10, 10, 5, 5),
]
const WATER := Rect2i(18, 3, 4, 4)
const DOORS := {
	Vector2i(6, 9): {"id": "sb_home_door", "name": "Home", "key": "home", "destination": "sb_home_4_6"},
	Vector2i(24, 9): {"id": "sb_shop_door", "name": "Shop", "key": "shop", "destination": "sb_shop_4_6"},
	Vector2i(9, 24): {"id": "sb_work_door", "name": "Work", "key": "work", "destination": "sb_work_4_6"},
	Vector2i(24, 24): {"id": "sb_club_door", "name": "Club", "key": "club", "destination": "sb_club_4_6"},
}

var rooms: Dictionary = {}

func _ready():
	_buildTown()

func _buildTown():
	for y in range(TOWN_SIZE):
		for x in range(TOWN_SIZE):
			var cell := Vector2i(x, y)
			if WATER.has_point(cell) or _isBuildingCell(cell):
				continue
			if x == 15 or x == 16 or y == 15 or y == 16:
				_createRoom(cell, "sb_%d_%d" % [x, y], "Town road", RoomStuff.RoomColor.Grey)
			else:
				_createRoom(cell, "sb_%d_%d" % [x, y], "Town grass", RoomStuff.RoomColor.Green)

	_createRoom(Vector2i(6, 9), "sb_home_door", "Home entrance", RoomStuff.RoomColor.Pink)
	_createRoom(Vector2i(24, 9), "sb_shop_door", "Shop entrance", RoomStuff.RoomColor.Orange)
	_createRoom(Vector2i(9, 24), "sb_work_door", "Work entrance", RoomStuff.RoomColor.Yellow)
	_createRoom(Vector2i(24, 24), "sb_club_door", "Club entrance", RoomStuff.RoomColor.Pink)
	_createRoom(Vector2i(16, 16), "sb_plaza", "Central plaza", RoomStuff.RoomColor.LightGrey)
	_createRoom(Vector2i(12, 12), "sb_park", "Park", RoomStuff.RoomColor.Green)

	for cell: Vector2i in rooms:
		var room: GameRoom = rooms[cell]
		room.canWest = rooms.has(cell + Vector2i.LEFT)
		room.canNorth = rooms.has(cell + Vector2i.UP)
		room.canEast = rooms.has(cell + Vector2i.RIGHT)
		room.canSouth = rooms.has(cell + Vector2i.DOWN)
		if DOORS.has(cell):
			room.roomSprite = RoomStuff.RoomSprite.PERSON
			room.roomName = DOORS[cell]["name"] + " entrance"
			room.gridColor = RoomStuff.RoomColor.LightGrey
		elif cell == Vector2i(16, 16) or cell == Vector2i(12, 12):
			room.roomSprite = RoomStuff.RoomSprite.IMPORTANT

func _isBuildingCell(cell: Vector2i) -> bool:
	for building: Rect2i in BUILDINGS:
		if building.has_point(cell):
			return true
	return false

func _createRoom(cell: Vector2i, id: String, description: String, color: int) -> GameRoom:
	if(rooms.has(cell)):
		var oldRoom:GameRoom = rooms[cell]
		remove_child(oldRoom)
		oldRoom.queue_free()
		rooms.erase(cell)
	var room: GameRoom = ROOM_SCENE.instantiate()
	room.position = Vector2(cell) * CELL_SIZE
	room.roomID = id
	room.roomName = description
	room.roomDescription = description
	room.onEnter.connect(_onRoomEnter)
	room.onReact.connect(_onRoomReact)
	add_child(room)
	room.roomColor = color
	rooms[cell] = room
	return room

func _onRoomEnter(room: GameRoom):
	for cell: Vector2i in DOORS:
		if room.roomID == DOORS[cell]["id"]:
			room.addButton("Enter " + DOORS[cell]["key"], "Go inside", DOORS[cell]["key"])

func _onRoomReact(room: GameRoom, key: String):
	for cell: Vector2i in DOORS:
		if room.roomID == DOORS[cell]["id"] and key == DOORS[cell]["key"]:
			GM.pc.setLocation(DOORS[cell]["destination"])
			GM.main.reRun()
