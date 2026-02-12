extends GridContainer
class_name UnitsPanel

var _cur_active:int = 0

func set_count(i:int,count:int) -> void:
	get_child(i).get_child(1).text = str(count)
	
func set_active(i:int) -> void:
	get_child(_cur_active).color = Color(0.408, 0.267, 0.353)
	_cur_active = i
	get_child(_cur_active).color = Color(1.0, 0.086, 0.298)
