extends IAttackComp
class_name RangeAttack

var projectile_scene:PackedScene

func try_exec(target:Unit,target_vec:Vector2) -> bool:
	if target_vec.length_squared() < range_sq:
		var projectile:Projectile = projectile_scene.instantiate()
		caster.mng.add_child(projectile)
		projectile.launch(target,damage,caster.position)
		
		_cd_timer.start()
		#Main.sfx.play(sound)
		return true
	return false
