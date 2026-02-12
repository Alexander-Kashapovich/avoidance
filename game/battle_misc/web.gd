@tool
extends Node2D
class_name Web

var color:Color = Color.BISQUE
var base_r:float = 8

var rotor:float
var rings:int 
var lines:int

func _init(p:Vector2) -> void:
	position = p + Vector2.ONE * randf_range(-15,15)
	
	base_r *= randfn(1,0.05)
	color *= randfn(1,0.1)
	
	rotor = TAU * randf()
	rings = randi_range(3,6)
	lines = randi_range(rings + 1,rings + 4)

func _ready() -> void:
	queue_redraw()
	
func _draw() -> void:
	for i in rings:
		draw_circle(Vector2.ZERO,i * base_r,color,false,0.5)
	
	for i in lines:
		draw_line(Vector2.ZERO,Vector2.UP.rotated(i * TAU/lines) * base_r * rings,color,0.5)
