extends Node

## Soft vision fog without shaders: lerps object brightness in/out of the cone.
## Outside the cone objects stay visible as a dim silhouette (never fully hidden).

@export var lit_brightness: float = 1.0
@export var dim_brightness: float = 0.82 ## ~18% darker outside cone
@export var silhouette_brightness: float = 0.45 ## weapons / special silhouettes
@export var fade_speed: float = 10.0

var _player: Node2D = null


func _process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node2D
		if _player == null:
			return

	if not _player.has_method("get_vision_factor"):
		return

	var t := 1.0 - exp(-fade_speed * delta)

	for node in get_tree().get_nodes_in_group("vision_sensitive"):
		if not is_instance_valid(node) or not (node is CanvasItem):
			continue

		var canvas := node as CanvasItem
		canvas.visible = true

		var factor: float = float(_player.get_vision_factor(canvas.global_position))
		var outside_brightness := silhouette_brightness if bool(canvas.get_meta("silhouette_outside_vision", false)) else dim_brightness
		var target_b: float = lerpf(outside_brightness, lit_brightness, factor)
		var target := Color(target_b, target_b, target_b, 1.0)
		canvas.modulate = canvas.modulate.lerp(target, t)
