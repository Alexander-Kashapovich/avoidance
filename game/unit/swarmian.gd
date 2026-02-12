extends Unit
class_name Swarmian

var agr_cd:float = 0.8
var _reagr_timer:Timer

var is_chase_princess:bool = 0
var _prediction_mistake_timer:Timer
var relalc_mistake_time:float = 0.5
var vision_mistake:Vector2
var predict_mistake:Vector2

var target:Unit

var princess:Princess

var swarm_mng:SwarmMng
var hash_cell:Vector2i

var swarm_affect_k: float = 1

var attack_icon:TextureRect

var attack_comp:IAttackComp

func _init(_mng) -> void:
	super._init(_mng)
	
	_reagr_timer = Timer.new()
	add_child(_reagr_timer)
	_reagr_timer.wait_time = agr_cd
	_reagr_timer.one_shot = true
	_reagr_timer.timeout.connect(reagr_to_princess)
	
	_prediction_mistake_timer = Timer.new()
	add_child(_prediction_mistake_timer)
	_prediction_mistake_timer.wait_time = relalc_mistake_time
	_prediction_mistake_timer.timeout.connect(update_prediction_mistake)

	attack_icon = TextureRect.new()
	attack_icon.texture = load("res://assets/attack_icon.png")
	add_child(attack_icon)
	attack_icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	attack_icon.position.y -= 32
	attack_icon.visible = 0
	attack_icon.z_index = 1

	set_collision_layer_value(1,1)
	
	set_collision_mask_value(1,0)
	set_collision_mask_value(2,1)
	set_collision_mask_value(3,1)
	
	
func set_data(d:UnitData,mms:MMsMng) -> void:
	nom = d.nom + str(index)
	name = nom

	visual.init(d.nom,mms)
	died.connect(visual.i_am_died)
	hp_modified.connect(visual.update_hp)

	max_hp = d.max_hp
	hp = max_hp
	
	speed = d.speed * randfn(1,0.05)
	
	
	if d.projectile:
		attack_comp = RangeAttack.new()
		attack_comp.projectile_scene = d.projectile
	else:
		attack_comp = MeleeAttack.new()
		
	attack_comp.caster = self
	attack_comp.awake.connect(awake_from_attack)
	add_child(attack_comp)
	
	attack_comp.set_range(d.attack_range)
	attack_comp.set_cooldown(d.cd)

func _ready() -> void:
	super._ready()
	
	swarm_mng = mng.swarm_mng
	
	princess = mng.princess
	princess.died.connect(win)
	
	chase_princess()

func handle_spawner(t:Swarmian) -> void:
	t.position = position
	t.swarm_affect_k = swarm_affect_k
	swarm_mng.add_swarmian(t)

##only dbg
var _predicted_vec:Vector2
var _choosen_vec:Vector2
var _swarm_vec:Vector2
var _encircle_vec:Vector2

func process_velocity() -> void:
	var dir:Vector2 = Vector2.ZERO
		
	var target_vec:Vector2 = target.position - position

	if attack_comp.try_exec(target,target_vec):
		set_process(0)
		return
	
	if swarm_affect_k > 0.0005:
		dir += avoid_swarm()
	
	if is_chase_princess:
		dir += pursuit(target_vec)
		assert(is_finite(dir.x))
		assert(is_finite(dir.y))
	
		dir += encircle_target(target_vec)
		assert(is_finite(dir.x))
		assert(is_finite(dir.y))
	else:
		dir += target_vec
	
	assert(is_finite(dir.x))
	assert(is_finite(dir.y))
	#without threshold, tentacle always move
	velocity = dir.normalized() * speed
	
func pursuit(target_vec:Vector2) -> Vector2:
	_predicted_vec = (
		target_vec * vision_mistake + 
		princess.vel_avg * predict_mistake
		) * speed/princess.speed
	
	#var k1 := (cos(target_vec.angle_to(target.vel_avg)) + 1) * 0.5
	#dot x2 faster
	var k := (target_vec.normalized().dot(target.vel_avg.normalized()) + 1.0) * 0.5
	
	_choosen_vec = k *_predicted_vec + (1-k) * target_vec
	return _choosen_vec

func avoid_swarm() -> Vector2:
	var dir:Vector2 = Vector2.ZERO
	_swarm_vec *= 0
	hash_cell = swarm_mng.process_swarmian(self,hash_cell)
	var around:Array = swarm_mng.get_swarmian_around(hash_cell,1)
	for i in around.size():
		var s:Swarmian = around[i]
		if s == self: continue
		var diff:Vector2 = position - s.position
		var dist_sq:float = diff.length_squared() + 1.0
		dir += diff.normalized() * (swarm_affect_k/dist_sq)
		
		_swarm_vec += diff.normalized() * (swarm_affect_k/dist_sq) * 4
#
		assert(is_finite(dir.x))
		assert(is_finite(dir.y))
	return dir

func encircle_target(target_vec:Vector2) -> Vector2:
	var dir:Vector2 = Vector2.ZERO
	var t_diff_predicted = target_vec - princess.vel_avg
	var t_dist = t_diff_predicted.length_squared()
	#govno
	var r = attack_comp.range_sq
	t_dist  = (t_dist - r) * 0.01 + 1.0
	dir -= t_diff_predicted.normalized() * (swarm_affect_k/ t_dist)
	_encircle_vec = dir
	return dir

func attack() -> void:
	attack_comp.exec(target)
	set_process(0)

func awake_from_attack() -> void:
	set_process(1)
	
func provoked_from_solider(who:Solider,is_recursive:bool = true) -> void:
	if is_chase_princess:
		is_chase_princess = 0
		_prediction_mistake_timer.stop()
	else:
		target.died.disconnect(handle_target_die)
	
	target = who
	target.died.connect(handle_target_die)
	
	if _reagr_timer.is_stopped():
		_reagr_timer.start()
	
	attack_icon.visible = 1
	
	if is_recursive:
		var around:Array  = swarm_mng.get_swarmian_around(hash_cell,2)
		for s:Swarmian in around:
			s.provoked(who,false)


##from solider to princess
func reagr_to_princess() -> void:
	attack_icon.visible = 0
	target.died.disconnect(handle_target_die)
	chase_princess()

##solider die and go to princess
func handle_target_die(_who:Unit) -> void:
	reagr_to_princess()

func chase_princess() -> void:
	if not is_chase_princess:
		is_chase_princess = 1
		
		target = princess

		_prediction_mistake_timer.start()
		update_prediction_mistake()
		_reagr_timer.stop()

func update_prediction_mistake() -> void:
	#field 1440x1080
	#max dist sq sqrt(2) * 1000 ^ 2 = 2 000 000
	#one line 1000 ^ 2 = 1 000 000
	#half 500 ^ 2 = 250 000
	#thresold what > sqrt que may will negative mistake and full miss predict
	var fail_factor:float = 1000000
	var vec:Vector2 = princess.position - position
	var slength:float = vec.length_squared()
	var dist_fail:float = slength/fail_factor * 0
	vision_mistake = Vector2(randfn(1,dist_fail),randfn(1,dist_fail))
	predict_mistake = Vector2(randfn(1,dist_fail),randfn(1,dist_fail))
	
##only dbg
#func _draw() -> void:
	#draw_line(Vector2.ZERO,_predicted_vec,Color.RED,0.5)
	#draw_line(Vector2.ZERO,_choosen_vec,Color.BLUE,0.5)
	#draw_line(Vector2.ZERO,_swarm_vec,Color.AQUA,0.5)
	#draw_line(Vector2.ZERO,_encircle_vec,Color.MISTY_ROSE,0.5)

func die() -> void:
	for t in targeters:t.queue_free()
	died.emit(self)
	off()
	queue_free()
	
func win(_princess:Princess) -> void:
	attack_comp.stop()
	_reagr_timer.timeout.disconnect(reagr_to_princess)
	_prediction_mistake_timer.timeout.disconnect(update_prediction_mistake)
	off()
