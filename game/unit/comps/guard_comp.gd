extends Node
class_name GuardComp

var _guard:Dictionary[Unit,Vector2]

var _regroup_timer:Timer
var regroup_cd:float = 4.0

func _ready() -> void:
	_regroup_timer = Timer.new()
	add_child(_regroup_timer)
	_regroup_timer.wait_time = regroup_cd
	_regroup_timer.timeout.connect(regroup)

func get_slot(s:Unit) -> Vector2:
	return _guard[s]

func join(s:Unit) -> void:
	if _guard.is_empty():
		_guard[s] = (Vector2.ONE * 32)
		_regroup_timer.start()
	else:
		_guard[s] = (
			_guard[_guard.keys().back()].normalized() * (_guard.keys().size()*12 + 32)
			).rotated(_guard.keys().size() * PI/12)
		
	s.died.connect(leave)

func leave(s:Unit) -> void:
	s.died.disconnect(leave)
	_guard.erase(s)
	if _guard.size() == 0:
		_regroup_timer.stop()

var _body_d:int = 32
var _base:int = 4

func regroup() -> void:
	var count:int = _guard.keys().size()

	var ring:int = 0
	var pow_a:int = 2
	
	var sectors:int = _base * int(pow(pow_a,ring))
	var pass_circles:int = sectors
	var radius:float = (ring+1) * _body_d * sqrt(ring+1)
	
	for i in count:
		if i+1 > pass_circles:
			ring += 1
			
			sectors = _base * int(pow(pow_a,ring))
			radius = (ring+1) * _body_d * sqrt(ring+1)
			pass_circles += sectors
			
			if count - i < sectors:
				sectors = count - i

		var slot = (Vector2.UP * radius).rotated(
			i * TAU/sectors + ring * PI/6
			)
		
		_guard[_guard.keys()[i]] = slot
