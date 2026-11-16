extends EnemyState

## 敌人死亡：播放死亡动画（没有则跳过），然后淡出并移除

@export var fade_time = 0.6 ## 淡出时长（秒）

func enter(params = {}):
	player.velocity.x = 0
	player.anim_player.offset = Vector2.ZERO
	if player.anim_player.sprite_frames.has_animation("death"):
		player.anim_player.play("death")
		await player.anim_player.animation_finished
	var tween = create_tween()
	tween.tween_property(player, "modulate:a", 0.0, fade_time)
	await tween.finished
	player.queue_free()
