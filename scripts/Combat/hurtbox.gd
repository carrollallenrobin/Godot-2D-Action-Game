extends Area2D
class_name Hurtbox

## 受击框：只负责被对方的攻击范围检测到，本身不检测别人。
## 攻击方查到受击框后，对 target 调用 take_hit(HitData)。
## 碰撞层：玩家受击框在第 5 层，怪物受击框在第 6 层。

@export var target: Node2D ## 所属角色，不填则使用父节点

func _ready() -> void:
	if target == null:
		target = get_parent()
