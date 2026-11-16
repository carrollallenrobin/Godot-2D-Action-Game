extends RefCounted
class_name HitData

## 一次命中的数据：由攻击方创建，交给受击方的 take_hit() 处理

var damage: int ## 伤害数值（未计算防御）
var attacker: Node2D ## 攻击来源（角色、投射物等）

func _init(_damage: int, _attacker: Node2D) -> void:
	damage = _damage
	attacker = _attacker

## 攻击来源在 target 的哪一侧：1 右侧，-1 左侧，0 正上/正下
func side_of(target: Node2D) -> int:
	return int(sign(attacker.global_position.x - target.global_position.x))
