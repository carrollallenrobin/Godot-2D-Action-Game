extends Node2D

@onready var effect_nodes = $EffectNodes
@onready var ground_shape: CollisionShape2D = $StaticBody2D/CollisionShape2D

func _ready() -> void:
	EffectUtils.effect_nodes = effect_nodes
	_setup_map_bounds()

# 地图边界：以地面碰撞形状的左右两端为准
# - 两端各放一面隐形墙（无限高），角色和敌人都走不出去，也不会掉下去
# - 相机左右边界设到同样位置，看不到地图外的空白
func _setup_map_bounds() -> void:
	var rect: Rect2 = ground_shape.shape.get_rect()
	var xform := ground_shape.global_transform
	var left := (xform * rect.position).x
	var right := (xform * rect.end).x

	var walls := StaticBody2D.new()
	walls.name = "MapBounds"
	walls.collision_layer = ground_shape.get_parent().collision_layer # 和地面同一层
	walls.add_child(_make_wall(left, Vector2.RIGHT))
	walls.add_child(_make_wall(right, Vector2.LEFT))
	add_child(walls)

	Game.camera.limit_left = floori(left)
	Game.camera.limit_right = ceili(right)

# 一面朝向地图内侧的无限墙
func _make_wall(x: float, inward: Vector2) -> CollisionShape2D:
	var boundary := WorldBoundaryShape2D.new()
	boundary.normal = inward
	var shape := CollisionShape2D.new()
	shape.shape = boundary
	shape.position = Vector2(x, 0)
	return shape
