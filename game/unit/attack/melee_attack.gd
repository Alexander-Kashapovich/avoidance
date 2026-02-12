extends IAttackComp
class_name MeleeAttack

func try_exec(target:Unit,target_vec:Vector2) -> bool:
	if target_vec.length_squared() < range_sq:
		target.apply_dmg(damage)
		_cd_timer.start()
		#Main.sfx.play(sound)
		return true
	return false
