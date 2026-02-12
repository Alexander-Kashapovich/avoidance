extends Node2D
class_name Projectile

@export var speed = 450
@export var is_web:bool = 0

var t:Unit
var dmg:float
var half_size_x:float = 1440/2.0

var total_time:float
var time_acc:float


func launch(_t:Unit,_d:float,p:Vector2) -> void:
	t = _t
	t.add_targeters(self)
	dmg = _d
	rotation = (t.position - position).angle()
	z_index = 2
	
	position = p
	
	total_time = (t.position - position).length()/speed

func _process(delta: float) -> void:
	var vec:Vector2 = t.position - position
	rotation = vec.angle()
	if vec.length_squared() < 100:
		t.targeters.erase(self)
		if is_web:
			t.apply_web()
		else:
			t.apply_dmg(dmg)
		queue_free()
	
	else:
		speed += 4 * delta * delta
		position += vec.normalized() * speed * delta
		position.x = wrapf(position.x,0.005,half_size_x*2)
