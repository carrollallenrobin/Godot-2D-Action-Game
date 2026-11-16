extends Enemy

var ranged_atk_count = 10

# 只有待机或追击时才能发起新行动；受击硬直中、攻击中不能重新出手
func can_act() -> bool:
	var state = state_machine.current_state
	return state != null and state.name in ["Idle", "Pathfinding"]

func _on_atk_area_area_entered(area: Area2D) -> void:
	if area is Hurtbox and area.target is Player and can_act():
		state_machine.change_state("Atk")


func _on_timer_timeout() -> void:
	ranged_atk_count += 1
	var dis = global_position.distance_to(Game.player.global_position)
	if dis > 100 && ranged_atk_count >= 10:
		ranged_atk_count = 0

	if not can_act():
		return

	var hit_body = checkAtk()
	if hit_body:
		state_machine.change_state("Atk")
		return

	state_machine.change_state("Pathfinding")
