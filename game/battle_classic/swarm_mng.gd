extends Control
class_name SwarmMng
##Manage spatial-hash neighbors find, swarmian add/die

var mng:BattleField

##all swarmian in Map
var all:Array[Swarmian]

## cell is index, nor real coordinates
var _spatial_hash:Dictionary[Vector2i,Array]
var _cell_size:Vector2
var _grid_size:Vector2i

var _cur_avoid:float = 10

var potrogano:Dictionary[Vector2i,bool]

signal out
signal changed

func build_grid() -> void:
	_cell_size = size/12
	_grid_size = size/_cell_size
	for i in _grid_size.x:
		for j in _grid_size.y:
			_spatial_hash[Vector2i(i,j) ] = []
			potrogano[Vector2i(i,j)] = false

func reset() -> void:
	for arr:Array in _spatial_hash.values():
		arr.clear()
	all.clear()

func swarmian_die(who:Swarmian) -> void:
	all.erase(who)
	if all.is_empty():
		out.emit()
	_spatial_hash[who.hash_cell].erase(who)

func add_swarmian(who:Swarmian) -> void:
	who.swarm_affect_k = _cur_avoid
	all.append(who)
	who.died.connect(swarmian_die)
	mng.add_child(who)

## k [0,4,8,12]
##av
func set_swarm_avoid(k:float) -> void:
	_cur_avoid = pow(k,4.5)
	for s in all:
		s.swarm_affect_k = _cur_avoid

func process_swarmian(s:Swarmian,prev_cell:Vector2i) -> Vector2i:
	var new_cell:Vector2i = s.position/_cell_size
	if new_cell != prev_cell:
		_spatial_hash[prev_cell].erase(s)
		_spatial_hash[new_cell].append(s)
	return new_cell

func get_swarmian_around(cell:Vector2i,cell_around:int) -> Array:
	var res:Array
	
	var x_start = cell.x - cell_around
	var x_end = cell.x + cell_around + 1
	
	x_start = 0 if x_start < 0 else x_start
	x_end = x_end if x_end < _grid_size.x else _grid_size.x

	for x in (range(x_start,x_end)):
	
		var y_start = cell.y - cell_around
		var y_end = cell.y + cell_around + 1
		
		y_start = 0 if y_start < 0 else y_start
		y_end = y_end if y_end < _grid_size.y else _grid_size.y
	
		for y in (range(y_start,y_end)):
			
				res.append_array(_spatial_hash[Vector2i(x,y)])
				potrogano[Vector2i(x,y)] = true
	changed.emit()
	return res
