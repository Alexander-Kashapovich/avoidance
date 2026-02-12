extends Control
class_name PlayerController

enum UnitID
{
	GLIST,
	NINJA,
	PLEVUN,
	TONK,
	PAUKAN,
	NAGA,
	ZMIY,
	SHIP,
	JUG
}

@export var mms:Dictionary[UnitID,MultiMeshInstance2D]

var unit_data_dict:Dictionary[UnitID,UnitData]

var swarmians:Dictionary[UnitID,int]

var swarmians_remain:int
var _cur_unit_id:UnitID

var swarm_mng:SwarmMng
var mng:BattleField

var _point:Vector2

@onready var spawn_timer:Timer = $SpawnTimer
var spawn_tick_base:float =  0.05

@onready var units_panel:UnitsPanel = %UnitsPanel

func _init() -> void:
	var dir:String = "res://res_units/swarmian/%s.tres"
	for n:String in UnitID.keys():
		unit_data_dict[UnitID[n]] = load(dir % n.to_lower())

func _ready() -> void:
	gui_input.connect(handle_mouse)
	spawn_timer.timeout.connect(spawn)
	off()

#func _unhandled_key_input(event: InputEvent) -> void:
	#if event.is_action_pressed("Q"):set_current_unit(UnitID.GLIST)
	#elif event.is_action_pressed("Q"):set_current_unit(UnitID.GLIST)
	#elif event.is_action_pressed("Q"):set_current_unit(UnitID.GLIST)
	#elif event.is_action_pressed("Q"):set_current_unit(UnitID.GLIST)
	#elif event.is_action_pressed("Q"):set_current_unit(UnitID.GLIST)
	#elif event.is_action_pressed("Q"):set_current_unit(UnitID.GLIST)
	#elif event.is_action_pressed("Q"):set_current_unit(UnitID.GLIST)
	#elif event.is_action_pressed("Q"):set_current_unit(UnitID.GLIST)
	#elif event.is_action_pressed("Q"):set_current_unit(UnitID.GLIST)

func handle_mouse(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_start_spawn()
			else:
				_stop_spawn()
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			next_unit()

	elif event is InputEventMouseMotion:
		_point = project_point_onto_border(event.position)
		queue_redraw()

func project_point_onto_border(from:Vector2) -> Vector2:
		var center:Vector2 = mng.size/2
		var dist:Vector2 = from - center
		var weight:float = min(
			center.x / abs(dist.x),
			center.y / abs(dist.y)
			)
		return (center + weight*dist).clamp(Vector2.ONE,mng.size - Vector2.ONE)

#func project_point_onto_y_border(from:Vector2) -> Vector2:
	#var res:Vector2 = Vector2.ZERO
	#res.x = clampf(from.x,1,size.x-1)
	#res.y = 1.0 if res.y > (from.y + mng.position.y - mng.size.y/2) else (mng.size.y - 1)
	#return res

func next_unit() -> void:
	set_current_unit(_cur_unit_id + 1)

func set_current_unit(dict_id:UnitID) -> void:
	_cur_unit_id = dict_id
	
	if _cur_unit_id > swarmians.keys().max():
		_cur_unit_id = swarmians.keys().min()
	
	units_panel.set_active(_cur_unit_id)
	
func _start_spawn() -> void:
	spawn()
	spawn_timer.start()

func _stop_spawn() -> void:
	spawn_timer.stop()
	
func spawn() -> void:
	if swarmians[_cur_unit_id] == 0:
		next_unit()
		return
	
	spawn_timer.stop()
	var wait:float = spawn_tick_base / pow(swarmians_remain,2.0)
	spawn_timer.start(wait - spawn_timer.time_left)
	
	swarmians[_cur_unit_id] -= 1
	swarmians_remain -= 1
	units_panel.set_count(_cur_unit_id,swarmians[_cur_unit_id])

	var s:Swarmian = Swarmian.new(mng)
	s.position = _point

	swarm_mng.add_swarmian(s)
	
	s.set_data(unit_data_dict[_cur_unit_id],$"../../Mms")
	
	#%SFX.play(SFX.Sound.SWARM_SPAWN)

func on() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func off() -> void:
	_stop_spawn()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_point = Vector2.ONE * -1000
	queue_redraw()

func reset_units(u:Dictionary[UnitID,int]) -> void:
	swarmians = u.duplicate()
	swarmians_remain = 0
	for id:UnitID in swarmians.keys():
		swarmians_remain += swarmians[id]
		units_panel.set_count(id,swarmians[id])
	
	set_current_unit(swarmians.keys().min())

func is_empty() -> bool: return swarmians_remain == 0

func _draw() -> void:
	draw_circle(_point,5,Color.RED)
