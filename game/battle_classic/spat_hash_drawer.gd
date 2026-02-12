extends Node2D

@export var spat_hash:SwarmMng


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_focus_next"):
		visible = !visible

func _ready() -> void:
	spat_hash.changed.connect(queue_redraw)
	visible = 0

func _draw() -> void:
	var _cell_size = spat_hash._cell_size
	var potrogano = spat_hash.potrogano
	
	for cell:Vector2i in spat_hash._spatial_hash.keys():
		var rect:Rect2 = Rect2(cell*Vector2i(_cell_size),Vector2.ONE * _cell_size)
		
		if potrogano[cell]:
			potrogano[cell] = false
			var prect:Rect2
			prect.position = rect.position + Vector2.ONE * 3
			prect.end = rect.end -  Vector2.ONE * 3
			draw_rect(prect,Color(Color.SKY_BLUE,0.2),1)

		draw_rect(rect,Color.WEB_MAROON,0)
