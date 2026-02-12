extends Node
class_name SpawnerComp
## Spawn [Unit] with [UnitData] while 
##current spawned less [member max_spawned_units] and 
##enough [member spawn_resource]

var _spawn_timer:Timer
var spawn_cd:float = 2.0

var max_spawned_units:int = 3
var _cur_spawned:int = 0

var spawn_resource:int = 9999

var unit:Script
var unit_data:UnitData

var caster:Unit

func _init(_caster:Unit,spawn_unit:Script,data:UnitData) -> void:
	caster = _caster
	unit = spawn_unit
	unit_data = data

func _ready() -> void:
	_spawn_timer = Timer.new()
	add_child(_spawn_timer)
	_spawn_timer.wait_time = spawn_cd
	_spawn_timer.timeout.connect(spawn)

func start() -> void:
	_spawn_timer.start()
	
func stop() -> void:
	_spawn_timer.stop()

func spawn() -> void:
	if _cur_spawned >= max_spawned_units:
		_spawn_timer.stop()
		return

	spawn_resource -= 1
	if spawn_resource < 0:
		stop()
		return

	for i in 1:
		_cur_spawned += 1
		var s:Unit = unit.new(caster.mng)
		s.set_data(unit_data)
		s.position = caster.position
		caster.mng.add_child(s)
		
		s.died.connect(handle_spawned_die)
		
func handle_spawned_die(_who:Unit) -> void:
	_cur_spawned -= 1
	if _cur_spawned < max_spawned_units:
		_spawn_timer.start()
	
