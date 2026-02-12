@abstract
extends Area2D
class_name Unit

static var index:int = 0

var sound:AudioStream

var speed:float = 140.0

var max_hp:float = 8
var hp:float

var mng:BattleField
var size:Vector2
var half_size_x:float
var epsilon:float = 0.0005

var dbg_label:Label

var nom:String

var cs:CollisionShape2D
var visual:Visual

var velocity:Vector2
var vel_avg:Vector2

var threshold:float = 1

var targeters:Array[Node2D]

#[0,1]
signal hp_modified(val:float)

signal died(who:Unit)

func _init(_mng:BattleField) -> void:
	mng = _mng
	index += 1
	
	z_index = 1
	
	cs = CollisionShape2D.new()
	cs.shape = CircleShape2D.new()
	cs.shape.radius = 1.0
	add_child(cs)
	
	dbg_label = Label.new()
	dbg_label.z_index = 100
	add_child(dbg_label)
	
	#0 is blood and vfx
	
	visual = Visual.new()
	add_child(visual)



func _ready() -> void:
	size = mng.size
	size -= Vector2.ONE * epsilon
	half_size_x = size.x/2.0
	dbg_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	
func _process(delta: float) -> void:
	process_velocity()
	process_velocity_average()
	
	position += velocity * delta
	
	position.y = clampf(position.y,epsilon,size.y)
	position.x = clampf(position.x,epsilon,size.x)
	
	#very bad
	if vel_avg.length_squared() > 1700:
		visual.calc_dir(vel_avg)
	visual.set_pos(position)
	queue_redraw()

@abstract
func process_velocity() -> void

func process_velocity_average() -> void:
	vel_avg = vel_avg.lerp(velocity,0.1)

func add_targeters(p:Projectile) -> void:
	targeters.append(p)

##return real applied damage
func apply_dmg(val:float) -> float:
	val = clampf(val,0,hp)
	hp -= val
	if hp == 0:
		die()
		
	else:
		var p:float = val/max_hp
		speed -= speed * p
		mng.add_blood(position)
		hp_modified.emit(hp/max_hp)

	return val
	
func heal(val:float) -> void:
	val = clampf(val,0,max_hp - hp)
	hp += val
	var p:float = val/max_hp
	speed /= (1 - p)
	hp_modified.emit(hp/max_hp)

@abstract
func die() -> void

func on() -> void: 
	set_process(1)
	process_mode = Node.PROCESS_MODE_INHERIT

## process frame may be called when process_mode is disabled
## so set process 0
func off() -> void: 
	set_process(0)
	process_mode = Node.PROCESS_MODE_DISABLED
