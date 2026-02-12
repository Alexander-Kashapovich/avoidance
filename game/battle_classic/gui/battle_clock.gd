extends Control
class_name BattleClock
## autostop

## is second
var _cur:float
var _max:float
signal timeout

var top_sand:TextureRect
var bot_sand:TextureRect
var glass:TextureRect
var particle:CPUParticles2D

var top_begin:float
var top_end:float

var bot_begin:float
var bot_end:float

func _ready() -> void:
	top_sand = $MaskTop/Sand
	bot_sand = $MaskBot/Sand
	glass = $Glass
	particle = $CPUParticles2D
	
	top_begin = top_sand.position.y
	top_end = top_sand.position.y + top_sand.size.y
	
	bot_begin = bot_sand.position.y + bot_sand.size.y
	bot_end = bot_sand.position.y
	set_process(0)
	
func start(val:float) -> void:
	_cur = val
	_max = _cur
	
	particle.emitting = 1
	glass.modulate = Color.WHITE
	
	set_process(1)

func _process(delta: float) -> void:
	_cur -= delta
	var p: = _cur/_max
	
	top_sand.position.y = (1-p)*(top_end - top_begin)
	bot_sand.position.y = p*(-bot_end + bot_begin)
	
	if _cur < 0:
		timeout.emit()
		glass.modulate = Color(1,0.5,0.5,1)
		stop()

func stop() -> void:
	particle.emitting = 0
	set_process(0)
	
