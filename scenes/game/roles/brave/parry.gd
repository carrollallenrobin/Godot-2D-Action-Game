extends State

enum BlockState { BLOCK_START, BLOCKING, BLOCK_END }
var current_state: BlockState = BlockState.BLOCK_START
var current_direction = 0
var is_block_atk = false
var is_try_block_atk = false # 是否尝试进行铁山靠

func preMethod():
	#return TalentUtils.player_talents.has("block_02")
	return true

func enter(params = {}):
	player.anim_player.flip_h = true
	player.setAnimOffset(Vector2(0,-10))
	is_block_atk = false
	player.velocity.x = 0  # 停止角色移动
	player.changeAnim("parry_start", func():
		if state_machine.current_state == self:
			state_machine.change_state("Idle"))
	player.anim_player.frame_changed.connect(self.frame_changed)

func frame_changed():
	# 盾牌猛击
	if player.anim_player.animation == 'block_atk' and player.anim_player.frame == 8:
		var enemies = player.checkHit('block_atk')
		if enemies.size() > 0:
			playAudios('atk_2_hit')
			for enemy in enemies:
				EffectUtils.addSwordEffect(enemy.global_position)
				enemy.take_hit(HitData.new(1,player))
				Game.knockback(player,enemy,150)

func playAudios(anim_name):
	Game.camera.start_shake(3.6)
	Game.time_scale_frame(0.1,0.15)
	player.playAudios(anim_name)

# 弹反成功：反击攻击者（原先写在 Player.take_damage 里）
# 注意：状态机下目前没有 Parry / ParryAtk 节点，这段逻辑暂时不会被触发
func handle_hit(hit: HitData) -> bool:
	Game.time_scale_frame(0.5,0.05)
	state_machine.change_state("ParryAtk")
	if hit.attacker.has_method("take_hit"):
		hit.attacker.take_hit(HitData.new(10,player))
	Game.knockback(player,hit.attacker,120,-25)
	return true

func exit():
	if player.anim_player.frame_changed.is_connected(self.frame_changed):
		player.anim_player.frame_changed.disconnect(self.frame_changed)
	is_block_atk = false
	player.setAnimOffset(Vector2.ZERO)
	player.anim_player.flip_h = false
	current_direction = 0


func _on_timer_timeout() -> void:
	player.changeShieldHp(1)
