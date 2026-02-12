extends BattleEnveroment
class_name Tower

var t:Array[Unit]
var timer:Timer

var projectile_scene:PackedScene
var dmg:float = 9.0
var mng:BattleField

var strike_point:Vector2

func _init(_mng:BattleField,pos:Vector2) -> void:
	mng = _mng

	area_entered.connect(enter)
	area_exited.connect(exit)
	
	z_index = 1

	set_collision_layer_value(1,0)
	set_collision_layer_value(4,1)
	
	set_collision_mask_value(1,1)
	var cs = CollisionShape2D.new()
	var s = CircleShape2D.new()
	s.radius = 256
	cs.shape = s
	add_child(cs)
	
	var sp = Sprite2D.new()
	sp.texture = load("res://assets/tower.png")
	sp.position.y = -sp.texture.get_height()/2
	add_child(sp)
	
	position = pos
	strike_point = position - Vector2(0,sp.texture.get_height() * 3/4)
	projectile_scene = load("res://game/unit/attack/arrow.tscn")
	
	timer = Timer.new()
	timer.wait_time = 0.3
	timer.timeout.connect(attack)
	add_child(timer)
	
func start() -> void: timer.start()
func stop() -> void: timer.stop()

func enter(a:Unit) -> void: 
	if t.is_empty():
		start()
	t.append(a)

func exit(a:Unit) -> void:
	t.erase(a)
	if t.is_empty():
		stop()

func attack() -> void:
	var p:Projectile = projectile_scene.instantiate()
	p.launch(t.pick_random(),dmg,strike_point)
	mng.add_child(p)
