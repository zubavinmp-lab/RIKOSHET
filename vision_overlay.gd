extends Polygon2D

## Full-room dark overlay with a transparent cutout matching the player vision cone.

@export var darkness_alpha: float = 0.05
@export var cover_margin: float = 200.0

var _player: Node2D = null
var _material: ShaderMaterial = null


func _ready() -> void:
	z_index = 50
	color = Color.WHITE
	_setup_material()
	_build_cover_polygon()
	call_deferred("_find_player")


func _setup_material() -> void:
	var shader := load("res://vision_overlay.gdshader") as Shader
	_material = ShaderMaterial.new()
	_material.shader = shader
	_material.set_shader_parameter("darkness_alpha", darkness_alpha)
	material = _material


func _build_cover_polygon() -> void:
	## Large world quad so the fog covers the playable room and a bit beyond.
	var half := 1600.0 + cover_margin
	polygon = PackedVector2Array([
		Vector2(-half, -half),
		Vector2(half, -half),
		Vector2(half, half),
		Vector2(-half, half),
	])


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Node2D


func _process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_find_player()
		return
	if _material == null:
		return

	_material.set_shader_parameter("player_world", _player.global_position)
	_material.set_shader_parameter("cone_rotation", _player.global_rotation)

	var half_angle := deg_to_rad(35.0)
	var cone_length := 1000.0
	if _player.has_method("get_vision_half_angle"):
		half_angle = _player.get_vision_half_angle()
	if _player.has_method("get_vision_length"):
		cone_length = _player.get_vision_length()

	_material.set_shader_parameter("half_angle", half_angle)
	_material.set_shader_parameter("cone_length", cone_length)
	_material.set_shader_parameter("darkness_alpha", darkness_alpha)
