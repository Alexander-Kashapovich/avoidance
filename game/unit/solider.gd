extends Unit
class_name Solider

var vis:float = 240.0

static var retarget_time:float = 1.2

var _retarget_timer:Timer

var is_ready_to_attack:bool = 1

var in_guard:bool = 0

var target:Unit

var princess:Princess

var tents:Array[Swarmian]


func _init(_mng) -> void:
	super._init(_mng)
	
	area_entered.connect(tentacle_observed)
	area_exited.connect(tentacle_exited)
	
	_retarget_timer = Timer.new()
	add_child(_retarget_timer)
	_retarget_timer.wait_time = retarget_time
	_retarget_timer.timeout.connect(find_closer_target)
	
	cs.shape.radius = vis

	set_collision_layer_value(1,0)
	set_collision_layer_value(2,1)
	
	set_collision_mask_value(1,1)
	
func _ready() -> void:
	super._ready()
	princess = mng.princess
	to_guard()
	
func tentacle_observed(b:Swarmian) -> void:
	if tents.is_empty():
		set_target(b)
		to_chase()
	
	tents.append(b)
	
func tentacle_exited(b:Swarmian) -> void:
	tents.erase(b)
	
	if not tents.is_empty():
		if b == target:
			find_closer_target()
	else:
		to_guard()

func process_velocity() -> void:
	var dir:Vector2
	if in_guard:
		var guard_point = (princess.get_slot(self) - position)
		if guard_point.length_squared() > 128:
			dir = guard_point.normalized()
	else:
		var vec:Vector2 = target.position - position
		var dist:float = vec.length_squared()
		#if dist > attack_range*attack_range:
			#dir = vec.normalized()
			#velocity = dir * speed
		#else:
			#attack()

	velocity = velocity.lerp(dir.normalized() * speed,0.5)

func attack() -> void:
	if is_ready_to_attack:
		target.provoked(self)
		#target.apply_dmg(damage)
		velocity *= 0

func to_chase() -> void:
	princess.guard.leave(self)
	in_guard = 0
	_retarget_timer.start()

func to_guard() -> void:
	in_guard = 1
	princess.guard.join(self)
	_retarget_timer.stop()

func set_target(t:Unit) -> void:
	assert(t is Swarmian)
	target = t

func find_closer_target() -> void:
	var min_l:float = INF
	var min_t:Swarmian
	for t in tents:
		var l := (position - t.position).length_squared()
		if l < min_l:
			min_t = t
			min_l = l
	
	set_target(min_t)

func die() -> void:
	for t in targeters:t.queue_free()

	area_entered.disconnect(tentacle_observed)
	area_exited.disconnect(tentacle_exited)
	died.emit(self)
	set_process(0)
	off()
	queue_free()
