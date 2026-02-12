extends MultiMeshInstance2D
class_name MMInst

var instanses:Array[Visual]

func _ready() -> void:
	var sz = texture.get_size()
	(multimesh.mesh as QuadMesh).size = sz * Vector2(0.125,-1)
	position.y = sz.y
	multimesh.instance_count = 2048

func register_and_get_id(vis:Visual) -> int:
	var id = multimesh.visible_instance_count
	multimesh.visible_instance_count += 1
	instanses.append(vis)
	return id

func erase(vis:Visual) -> void:
	multimesh.visible_instance_count -= 1
	var id = vis.id
	instanses.remove_at(id)
	for i:int in range(id,instanses.size()):
		instanses[i].id = i
	
