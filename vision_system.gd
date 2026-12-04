extends Node

## Simple vision fog without shaders: dims or hides CanvasItems outside the cone.

const LIT_MODULATE := Color(1, 1, 1, 1)
const DIM_MODULATE := Color(0.95, 0.95, 0.95, 1)

var _player: Node2D = null


func _process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node2D
		if _player == null:
			return

	if not _player.has_method("is_world_point_visible"):
		return

	for node in get_tree().get_nodes_in_group("vision_sensitive"):
		if not is_instance_valid(node) or not (node is CanvasItem):
			continue

		var canvas := node as CanvasItem
		var in_cone: bool = _player.is_world_point_visible(canvas.global_position)
		var hide_outside: bool = bool(canvas.get_meta("hide_outside_vision", false))

		if hide_outside:
			canvas.visible = in_cone
			canvas.modulate = LIT_MODULATE
		else:
			canvas.visible = true
			canvas.modulate = LIT_MODULATE if in_cone else DIM_MODULATE
