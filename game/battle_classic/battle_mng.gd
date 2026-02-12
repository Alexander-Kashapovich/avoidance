extends TextureRect
class_name BattleField


var princess:Princess

@onready var swarm_mng:SwarmMng = %SwarmMng
@onready var player:PlayerController = $PlayerController
@onready var battle_timer:BattleClock = %Clock
@onready var env_pool:EnvPool = $"../EnvPool"
@onready var units:Control = $Units

@onready var _penalty_timer:Timer = $"../PenaltyTImer"
var time_over:bool = 0

signal battle_win
signal battle_lose

func _ready() -> void:
	battle_timer.timeout.connect(battle_time_over)
	
	player.mng = self
	player.swarm_mng = swarm_mng
	
	swarm_mng.mng = self
	swarm_mng.build_grid()
	swarm_mng.out.connect(check_lose)

	%Surrender.pressed.connect(lose)
	%SwarmAvoidBar.value_changed.connect(swarm_mng.set_swarm_avoid)

func _start(time:float) -> void:
	time_over = 0
	player.on()
	battle_timer.start(time)
	
func _stop() -> void:
	battle_timer.stop()
	_penalty_timer.stop()
	player.off()

func reset_and_go(l:Level) -> void:
	env_pool.reset()
	swarm_mng.reset()
	
	for u in units.get_children(): u.queue_free()
	
	_add_princess(l.princess)
	_add_env(l.enveroment)
	_add_swarm(l.swarmians)
	_start(l.time)

func _add_princess(d:UnitData) -> void:
	princess = Princess.new(self)
	units.add_child(princess)
	princess.set_data(d,$"../Mms")
	princess.position = size/2
	princess.died.connect(win)

func _add_env(env:Dictionary) -> void:
	for pos in env.keys():
		var s:Script = env[pos]
		var o = s.new(self,pos)
		add_child(o)

func _add_swarm(d:Dictionary) -> void:
	player.reset_units(d)

func add_blood(p:Vector2) -> void: env_pool.add_env(Blood.new(p))
func add_web(p:Vector2) -> void: env_pool.add_env(Web.new(p))

func battle_time_over() -> void:
	time_over = true
	player.off()
	apply_overtime_penalty()
	_penalty_timer.timeout.connect(apply_overtime_penalty)
	_penalty_timer.start()

func apply_overtime_penalty() -> void: for s in swarm_mng.all: s.apply_dmg(5)

func win(_p) -> void:
	_stop()
	battle_win.emit()

func check_lose() -> void:
	if player.is_empty():
		lose()

func lose() -> void:
	_stop()
	battle_lose.emit()
