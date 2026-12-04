extends Area2D

## Simple projectile that flies forward and despawns on lifetime or hit.

@export var speed: float = 2200.0
@export var lifetime: float = 1.2

var direction: Vector2 = Vector2.RIGHT
var _age: float = 0.0
var _spent: bool = false


func _ready() -> void:
	z_index = 60
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


func setup(spawn_global: Vector2, dir: Vector2, bullet_speed: float = 2200.0) -> void:
	global_position = spawn_global
	direction = dir.normalized() if dir.length_squared() > 0.0 else Vector2.RIGHT
	speed = bullet_speed
	rotation = direction.angle()


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	_age += delta
	if _age >= lifetime:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _spent:
		return
	if body.is_in_group("player"):
		return
	_spent = true
	if body.has_method("take_hit"):
		body.take_hit(direction)
	queue_free()


func _on_area_entered(area: Area2D) -> void:
	if _spent:
		return
	if area.is_in_group("weapon_pickup"):
		return
	if area == self:
		return
	if area.is_in_group("bullet"):
		return
	_spent = true
	if area.has_method("take_hit"):
		area.take_hit(direction)
	queue_free()
