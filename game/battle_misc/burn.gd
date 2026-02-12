extends Node2D
class_name Burn

var color:Color = Color.ORANGE_RED
var base_r:float = 12
var radius:float
var _timer:Timer

func init(p:Vector2,r:float,t:float) -> void:
	position = p
	radius = r

	_timer = Timer.new()
	_timer.wait_time = t
	_timer.timeout.connect(func():queue_free())
	add_child(_timer)
	_timer.start()

func _ready() -> void:
	queue_redraw()
	
func _draw() -> void:
	draw_circle(
		Vector2.ZERO,
		base_r,
		color)
	
	for i in randi_range(8,32):
		draw_circle(
		(Vector2.UP * radius).rotated(randf()*TAU).clamp(-position,get_parent().size-position),
		randf_range(1.0,base_r/2.0),
		color * randfn(1,0.1))
