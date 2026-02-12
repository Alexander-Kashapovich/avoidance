extends TextureRect
class_name Cycler

var cur:int 
var _label:Label
var _circle:TextureRect

func _ready() -> void:
	_label = $Cycler/Label
	_circle = $Cycler

func incr() -> void:
	cur += 1
	_label.text = str(cur)
	var tween:Tween = create_tween()
	tween.tween_property(_circle,"rotation",TAU,0.4)
	tween.tween_callback(func():_circle.rotation = 0)
