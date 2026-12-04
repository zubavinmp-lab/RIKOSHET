extends Node

## Vision fog + stealth fade.
## - Regular objects: dim outside cone / behind walls.
## - Weapons & enemies (fade_when_unseen): fully fade out when unseen, fade in when seen.

@export var lit_brightness: float = 1.0
@export var dim_brightness: float = 0.82
@export var fade_duration: float = 0.3
@export var seen_threshold: float = 0.45

var _player: Node2D = null


func _physics_process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node2D
		if _player == null:
			return

	if not _player.has_method("get_vision_factor"):
		return

	var fade_step := delta / maxf(fade_duration, 0.05)
	var bright_step := 1.0 - exp(-12.0 * delta)

	for node in get_tree().get_nodes_in_group("vision_sensitive"):
		if not is_instance_valid(node) or not (node is CanvasItem):
			continue

		var canvas := node as CanvasItem
		canvas.visible = true

		var factor: float = float(_player.get_vision_factor(canvas.global_position))
		var fade_unseen := bool(canvas.get_meta("fade_when_unseen", false))

		if fade_unseen:
			var seen := factor >= seen_threshold
			var target_alpha := 1.0 if seen else 0.0
			var target_rgb := lit_brightness if seen else lit_brightness
			var current := canvas.modulate
			var new_a := move_toward(current.a, target_alpha, fade_step)
			var new_rgb := move_toward(current.r, target_rgb, bright_step)
			canvas.modulate = Color(new_rgb, new_rgb, new_rgb, new_a)
		else:
			var target_b: float = lerpf(dim_brightness, lit_brightness, factor)
			var target := Color(target_b, target_b, target_b, 1.0)
			canvas.modulate = canvas.modulate.lerp(target, bright_step)
