@abstract
extends Node
class_name IAttackComp

var damage:float = 1
var range_sq:float
var _cd_timer:Timer


var caster:Unit

signal awake

func _init() -> void:
	_cd_timer = Timer.new()
	add_child(_cd_timer)
	_cd_timer.wait_time = 2.0
	_cd_timer.timeout.connect(func():awake.emit())

func set_cooldown(val:float) -> void:
	_cd_timer.wait_time = val

func set_range(val:float) -> void:
	range_sq = val * val
@abstract
func try_exec(target:Unit,target_vec:Vector2) -> bool

func stop() -> void:
	_cd_timer.stop()
