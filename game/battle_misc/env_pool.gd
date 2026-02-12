extends Node2D
class_name EnvPool


var _env:Dictionary[int,Node2D]
var _max_env:int = 256
var _i_min:int = 0

func reset() -> void:
	for b in _env:
		_env[b].queue_free()
	_env.clear()
	_i_min = 0

func add_env(e:Node2D) -> void:
	_env[_env.size() + _i_min] = e
	
	if _env.size() > _max_env:
		_env[_i_min].queue_free()
		_env.erase(_i_min)
		_i_min += 1
	
	add_child(e)
