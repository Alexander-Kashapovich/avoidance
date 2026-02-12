extends Resource
class_name Level

enum Id
{
	TEST,
	BLUE
}
@export var is_finished:bool = 0

##background
@export var bg:Texture2D

##seconds for battle
@export var time:float = 120

##?
@export var scene:Texture2D

##many?
@export var princess:UnitData

@export var enveroment:Dictionary[Vector2,Script]
@export var current_cycle:int = 0

##cumulated reses
@export var swarmians:Dictionary[PlayerController.UnitID,int]
@export var free_dna:int = 0

func fill_swarmians() -> void:
	for k in PlayerController.UnitID.values():
		if not swarmians.has(k):
			swarmians[k] = 0
