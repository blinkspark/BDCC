extends PawnTypeBase
class_name SandboxPawnType

func _init():
	id = "Sandbox"

func shouldSpawnPawns() -> bool:
	return false

func getSpawnLocations(_character) -> Array:
	return [SandboxState.PLAZA]

func customCheckAlonePawnInteraction(_pawn) -> bool:
	return true

func onPawnMeetWith(_pawn, _otherPawn, _otherPawnMoved: bool) -> bool:
	return false

func shouldPawnInterruptOtherPawns(_pawn) -> bool:
	return false

func customProcessTimeForPawn(_pawn, seconds: int) -> bool:
	GM.main.sandbox.updateNPCSchedule(_pawn, seconds)
	return true
