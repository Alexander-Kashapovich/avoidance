extends Node2D
class_name Blood

var color:Color = Color.BROWN
var base_r:int = 4

func _init(p:Vector2) -> void:
	position = p

func _ready() -> void:
	queue_redraw()
	
func _draw() -> void:
	var center:Vector2 = Vector2(randfn(0,5),randfn(0,5))
	draw_circle(
		center,
		base_r,
		color)
	
	for i in randi_range(2,5):
		draw_circle(
		center + Vector2(randfn(0,5),randfn(0,5)),
		randi_range(1,base_r),
		color * randfn(1,0.05))
