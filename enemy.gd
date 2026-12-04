extends CharacterBody2D

## Stationary enemy. Visibility fades like weapons; dies when shot.

@onready var sprite: CanvasItem = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

var _dead: bool = false


func _ready() -> void:
	add_to_group("enemy")
	z_index = 40
	if sprite:
		sprite.add_to_group("vision_sensitive")
		sprite.set_meta("fade_when_unseen", true)
		sprite.modulate = Color(1, 1, 1, 0)


func take_hit(hit_direction: Vector2 = Vector2.RIGHT) -> void:
	if _dead:
		return
	_dead = true

	collision_layer = 0
	collision_mask = 0
	if collision:
		collision.set_deferred("disabled", true)
	if sprite and sprite.is_in_group("vision_sensitive"):
		sprite.remove_from_group("vision_sensitive")
		## Keep corpse faintly visible after death.
		sprite.modulate = Color(0.55, 0.15, 0.15, maxf(sprite.modulate.a, 0.85))

	var fall_sign := 1.0 if hit_direction.x >= 0.0 else -1.0
	var fall_rotation := global_rotation + fall_sign * (PI * 0.5)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "rotation", fall_rotation, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "modulate", Color(0.35, 0.08, 0.08, 1.0), 0.35)
	if sprite:
		tween.tween_property(sprite, "modulate", Color(0.55, 0.15, 0.15, 1.0), 0.35)
	tween.chain().tween_property(self, "modulate:a", 0.75, 0.2)
