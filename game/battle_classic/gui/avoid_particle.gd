extends CPUParticles2D
class_name AvoidGUIPArticle

var value:float = 0

var real_val:float

var size:int
var radius:float = 100

@onready var text:Label = $"../../../Label"
signal value_changed(val:float)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			value -= 2
			upd()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			value += 2
			upd()

func _ready() -> void:
	position = get_parent().size/2
	radius = get_parent().size.x/2.3
	set_size(16)

func upd() -> void:
	value = clampf(value,0,12)
	text.text = str(value)
	value_changed.emit(value)
	
	real_val = value/12 + 0.0005
	
	initial_velocity_max = 200 * real_val
	
	for i in size:
		emission_points[i] = (Vector2.UP * radius * real_val).rotated(i * TAU/size)
		emission_normals[i] = -emission_points[i].normalized()

func set_size(val:int) -> void:
	size = val
	var p = PackedVector2Array()
	p.resize(size)
	emission_points = p
	emission_normals = p
	spread = rad_to_deg(PI/float(size))
	upd()
