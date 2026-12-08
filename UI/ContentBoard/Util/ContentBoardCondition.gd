extends Object
class_name ContentBoardCondition

const Incomplete := 0
const Complete := 1
const InProgress := 2
const Impossible := 3

const StatusToColor:Dictionary = {
	Incomplete: Color.WHITE,
	Complete: Color.GREEN,
	InProgress: Color.YELLOW,
	Impossible: Color.RED,
}

static func getColor(_status:int) -> Color:
	return StatusToColor.get(_status, Color.RED)
