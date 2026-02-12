extends Node
class_name Visual

var mm:MMInst

var dir:int = 0.0
var hp_val:float = 1.0
var id:int = -1

## L LB B RB R RT T LT
func calc_dir(vel:Vector2) -> void:
	var angle := (vel * Vector2(1,-1)).angle()
	angle = fmod(angle + PI + TAU, TAU)
	
	dir = int(round(angle / (PI / 4.0))) % 8
	_setup_mm_inst()

func init(nom:String,mms:MMsMng) -> void:
	mm = mms.get_node(nom)
	id = mm.register_and_get_id(self)
	_setup_mm_inst()

func i_am_died(_s) -> void:
	mm.erase(self)
	
## to grayscale [0,1]
func update_hp(val:float) -> void:
	hp_val = val
	_setup_mm_inst()

func set_pos(pos:Vector2) -> void:
	mm.multimesh.set_instance_transform_2d(id,Transform2D(0,pos))

func _setup_mm_inst() -> void:
	mm.multimesh.set_instance_custom_data(id,Color(hp_val,dir,0,0))
