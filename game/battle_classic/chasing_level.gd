extends Node
class_name BattleClassic

@onready var cycler:Cycler = %Cycler

@export var level:Level

@onready var battlefied:BattleField = %BattleField

func _ready() -> void:
	to_battle()

func setup_level(l:Level) -> void:
	level = l
	battlefied.texture = level.bg

func to_battle() -> void:
	cycler.incr()
	level.current_cycle = cycler.cur
	battlefied.reset_and_go(level)
