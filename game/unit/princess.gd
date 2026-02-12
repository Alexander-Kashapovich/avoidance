extends Unit
class_name Princess
## See all [member swarm], avoid him and walls.

var swarm:Array[Swarmian]

#for burn
var _query:PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
var max_burn_target:int = 15

var guard:GuardComp

var skills:Dictionary[Callable,int] = {
	self_heal: 2
}
var _skills_sum:int = 0

var spawner:SpawnerComp

func _init(_mng) -> void:
	super._init(_mng)
	
	set_collision_layer_value(1,0)
	set_collision_layer_value(3,1)
	
	set_collision_mask_value(1,1)
	
	guard = GuardComp.new()
	add_child(guard)

	_query.collide_with_bodies = 0
	_query.collide_with_areas = 1
	var s = CircleShape2D.new()
	#s.radius = attack_range
	_query.shape = s
	_query.collision_mask = collision_mask
	
	for i in skills.keys().size():
		_skills_sum += skills[skills.keys()[i]]
		if i == 0:continue
		skills[skills.keys()[i]] += skills[skills.keys()[i-1]]
	
	#spawner = SpawnerComp.new(self,
	#load('res://battle/unit/solider.gd'),
	#load("res://res_units/default.tres"))
	#add_child(spawner)

func set_data(d:UnitData,mms:MMsMng) -> void:
	max_hp = d.max_hp
	hp = max_hp
	
	speed = d.speed
	nom = d.nom
	name = nom

	visual.init(d.nom,mms)
	died.connect(visual.i_am_died)
	hp_modified.connect(visual.update_hp)

func _ready() -> void:
	super._ready()
	swarm = mng.swarm_mng.all
	#spawner.start()

func process_velocity() -> void:
	var dir:Vector2 = swarm_avoid()
	
	dir += border_avoid()
	
	velocity = velocity.lerp(dir.normalized() * speed,0.7)
	
	#dbg_label.text = "b " + str(sum_for_border.length()).pad_decimals(1) + "\n" 
	#dbg_label.text += "s " + str(sum_for_swarm.length()).pad_decimals(1) + "\n" 
	#queue_redraw()

var _swarm_affect:float = 70 * 1000
var fa:float = 0.1
var fn:float = 18.0

func swarm_avoid() -> Vector2:
	var dir = Vector2.ZERO
	
	var count:float = swarm.size()
	for t in swarm:
		var diff:Vector2 = position - t.position
		
		var dist:float = max(1.0,diff.length() - sqrt(t.attack_comp.range_sq))
		#disis hypebola
		var affect:Vector2 = diff.normalized() * (_swarm_affect/(dist * fa + fn)) * t.speed/speed
		
		dir += affect
		
		assert(is_finite(dir.x))
		assert(is_finite(dir.y))
	
	if count:
		dir /= count
	
	sum_for_swarm = dir
	return dir

var a = 0.05
var f = 1.6
func border_avoid() -> Vector2:
	var dir:Vector2 = Vector2.ZERO
	
	var diff:Vector2 = (position - size * 0.5) * a;
	var dist:float = (diff * size.x/size.y).length_squared()
	
	dir = -diff.normalized() * dist
	sum_for_border = dir * f * speed/145
	return dir * f

##dbg
var sum_for_swarm:Vector2
var sum_for_border:Vector2
#func _draw() -> void:
	#var l:float = 0.3
	#
	#for t in swarm:
		#var diff:Vector2 = position - t.position
		#
		#var dist:float = max(1.0,diff.length() - sqrt(t.attack_comp.range_sq))
		#var affect:Vector2 = diff.normalized() * (_swarm_affect/(dist * fa + fn))
		#
		#draw_line(Vector2.ZERO,affect * l,Color.RED,0.5)
		#
	#draw_line(Vector2.ZERO,sum_for_swarm * l,Color.PALE_VIOLET_RED,2)
	#draw_line(Vector2.ZERO,sum_for_border * l,Color.WHEAT,2)

var web:int = 0
var web_K:float = 2
func apply_web() -> void:
	mng.add_web(position)
	if web == 0:
		speed /= web_K
	web += 1

func decrease_web() -> void:
	web -= 1
	if web == 0:
		speed *= web_K

func execute_skill() -> void:
	return
	var r = randi_range(0,_skills_sum)
	dbg_label.text = str(r)
	for skill in skills:
		if r <= skills[skill]:
			skill.call()
			dbg_label.text = str(skill)
			return

func get_slot(s:Solider) -> Vector2:
	return position + guard.get_slot(s)

#func burn() -> void:
	#_query.transform = global_transform
	#var w:PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	#var res = w.intersect_shape(_query,max_burn_target)
	#for r in res:
		#var unit = r["collider"]
		#if unit is Swarmian:
			#unit.apply_dmg(damage)
	#var b := Burn.new()
	#mng.add_child(b)
	#b.init(position,attack_range,cd/2)

func self_heal() -> void:
	var lost = max_hp - hp
	heal(lost/4.0)

func die() -> void:
	for t in targeters:t.queue_free()
	died.emit(self)
	off()
	queue_free()
