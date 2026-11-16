extends CharacterBody2D
class_name Enemy

@onready var state_machine = $EnemyStateMachine
@onready var anim_player = $Body/AnimatedSprite2D
@onready var body = $Body
@onready var atk_area = $Body/AtkArea
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hp_bar: ProgressBar = $HpBar

@export var max_hp = 500 ## 最大生命值
var current_hp = 0 # 当前生命值
var is_dead = false # 是否已死亡

var is_invincible_frame = false # 是否是无敌帧
var is_atking = false # 是否处于攻击模式
var is_knocked_back = false  # 是否处于击退状态
@export var friction = 100  # 击退摩擦力

const GRAVITY = 600  # 重力
# 当前朝向，1 表示向右，-1 表示向左
var facing_direction = 0

var speed = 120.0  # 移动速度

func _ready() -> void:
	current_hp = max_hp
	hp_bar.max_value = max_hp
	hp_bar.value = max_hp
	hp_bar.visible = false # 第一次受伤后才显示
	state_machine.change_state("Idle")

func _physics_process(delta):
	if is_knocked_back:
		# 添加摩擦力逐渐减速
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	else:
		state_machine.update(delta)
	
	if not is_on_floor():
		velocity.y += GRAVITY * delta
		
	move_and_slide()

func take_hit(hit: HitData):
	if is_dead:
		return
	current_hp = max(current_hp - hit.damage, 0)
	EffectUtils.show_floating_text('-%s' %hit.damage,global_position)
	hp_bar.value = current_hp
	hp_bar.visible = true
	if current_hp <= 0:
		die()
		return
	if is_invincible_frame == false:
		state_machine.change_state("Hit")

# 死亡：关闭受击框，之后状态机只接受 Death 状态
func die():
	is_dead = true
	hp_bar.visible = false
	hurtbox.set_deferred("monitorable", false)
	state_machine.change_state("Death")

# 处理击退
func apply_knockback(knockback_force: Vector2, duration: float):
	if is_invincible_frame && knockback_force.x < 100:
		return
	is_knocked_back = true
	velocity += knockback_force  # 添加击退速度
	# 设置击退结束计时器
	await get_tree().create_timer(duration).timeout
	is_knocked_back = false  # 结束击退状态
	velocity = Vector2.ZERO  # 停止击退速度

# 修改动画
func changeAnim(_name,callable = null):
	anim_player.play(_name)
	if anim_player.sprite_frames.get_animation_loop(_name) == false && callable:
		await anim_player.animation_finished
		callable.call()

#转向
func flip_h(flip:bool):
	var x_axis = body.global_transform.x
	body.global_transform.x.x = (-1 if flip else 1) * abs(x_axis.x)
	#body.global_transform.x.x = flip * abs(x_axis.x)

#检测攻击目标（通过玩家的受击框）
func checkAtk() -> Player:
	for area in atk_area.get_overlapping_areas():
		if area is Hurtbox and area.target is Player:
			return area.target
	return null

# 获取角色面向的方向（-1 或 1）
func get_facing_direction():
	return Vector2(sign(body.global_transform.x.x), 0)  # 根据角色缩放方向判断
