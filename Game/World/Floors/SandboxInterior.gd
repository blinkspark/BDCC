extends SubGameWorld

const ROOM_SCENE = preload("res://Game/World/GameRoom.tscn")
const INTERIOR_WIDTH := 9
const INTERIOR_HEIGHT := 7
const CELL_SIZE := 64

@export var interior_type: String = "home"

const TYPE_COLORS := {
	"home": RoomStuff.RoomColor.Yellow,
	"shop": RoomStuff.RoomColor.Orange,
	"work": RoomStuff.RoomColor.Grey,
	"club": RoomStuff.RoomColor.Pink,
}
const TOWN_ENTRANCES := {
	"home": "sb_home_door",
	"shop": "sb_shop_door",
	"work": "sb_work_door",
	"club": "sb_club_door",
}

var rooms: Dictionary = {}

func _ready():
	_buildInterior()

func _buildInterior():
	var color: int = TYPE_COLORS.get(interior_type, RoomStuff.RoomColor.White)
	for y in range(INTERIOR_HEIGHT):
		for x in range(INTERIOR_WIDTH):
			var cell := Vector2i(x, y)
			var roomID := "sb_%s_%d_%d" % [interior_type, x, y]
			_createRoom(cell, roomID, "Interior", color)

	var exitRoom: GameRoom = rooms[Vector2i(4, 0)]
	exitRoom.roomName = "Exit"
	exitRoom.roomDescription = "Leave the " + interior_type
	exitRoom.roomSprite = RoomStuff.RoomSprite.STAIRS
	exitRoom.gridColor = color

	for cell: Vector2i in rooms:
		var room: GameRoom = rooms[cell]
		room.canWest = cell.x > 0
		room.canNorth = cell.y > 0
		room.canEast = cell.x < INTERIOR_WIDTH - 1
		room.canSouth = cell.y < INTERIOR_HEIGHT - 1

	_setupInteriorActions()

func _createRoom(cell: Vector2i, id: String, description: String, color: int) -> GameRoom:
	var room: GameRoom = ROOM_SCENE.instantiate()
	room.position = Vector2(cell) * CELL_SIZE
	room.roomID = id
	room.roomName = id
	room.roomDescription = description
	room.onEnter.connect(_onRoomEnter)
	room.onReact.connect(_onRoomReact)
	add_child(room)
	room.roomColor = color
	rooms[cell] = room
	return room

func _getRoom(x: int, y: int) -> GameRoom:
	return rooms.get(Vector2i(x, y))

func _setupInteriorActions():
	var bed: GameRoom = _getRoom(2, 2)
	if bed:
		bed.roomName = "Bed"
		bed.roomDescription = "A place to sleep and clean up"
		bed.roomSprite = RoomStuff.RoomSprite.BED
		bed.gridColor = RoomStuff.RoomColor.LightGrey

	var stash: GameRoom = _getRoom(6, 3)
	if stash:
		stash.roomName = "Stash"
		stash.roomDescription = "Store your belongings"
		stash.roomSprite = RoomStuff.RoomSprite.IMPORTANT
		stash.gridColor = RoomStuff.RoomColor.LightGrey

	var counter: GameRoom = _getRoom(4, 3)
	if counter:
		counter.roomSprite = RoomStuff.RoomSprite.VENDOMAT if interior_type == "shop" else RoomStuff.RoomSprite.COMPUTER
		counter.gridColor = RoomStuff.RoomColor.LightGrey
		if interior_type == "shop":
			counter.roomName = "Counter"
			counter.roomDescription = "Browse the shop's wares"
		elif interior_type == "work":
			counter.roomName = "Desk"
			counter.roomDescription = "Get some work done"
		elif interior_type == "club":
			counter.roomName = "Bar"
			counter.roomDescription = "Have a drink and chat"

	var tavi: GameRoom = _getRoom(6, 3)
	if interior_type == "club" and tavi:
		tavi.roomName = "Tavi"
		tavi.roomDescription = "Approach Tavi"
		tavi.roomSprite = RoomStuff.RoomSprite.PERSON
		tavi.gridColor = RoomStuff.RoomColor.LightGrey

func _onRoomEnter(room: GameRoom):
	match room.roomID:
		"sb_home_2_2":
			room.addButton("Sleep", "Get some rest", "sleep")
			room.addButton("Shower", "Clean up", "shower")
		"sb_home_6_3":
			room.addButton("Stash", "Open your stash", "stash")
		"sb_shop_4_3":
			room.addButton("Shop", "Browse the shop", "shop")
		"sb_work_4_3":
			room.addButton("Work", "Do some work", "work")
		"sb_club_4_3":
			room.addButton("Talk", "Chat at the bar", "talk")
			room.addButton("Relax", "Take it easy", "relax")
		"sb_club_6_3":
			room.addButton("Approach Tavi", "Spend time with Tavi", "tavi")
		_:
			if room.roomID == "sb_%s_4_0" % interior_type:
				room.addButton("Leave", "Return to town", "leave")

func _onRoomReact(room: GameRoom, key: String):
	match key:
		"sleep":
			room.runScene("SandboxRestScene", ["sleep"])
		"shower":
			room.runScene("SandboxRestScene", ["shower"])
		"stash":
			room.runScene("PlayerStashScene")
		"shop":
			room.runScene("SandboxShopScene")
		"work":
			room.runScene("SandboxWorkScene")
		"talk", "relax":
			room.runScene("SandboxNPCMenuScene")
		"tavi":
			room.runScene("SandboxAdultScene")
		"leave":
			GM.pc.setLocation(TOWN_ENTRANCES.get(interior_type, "sb_plaza"))
			GM.main.reRun()
