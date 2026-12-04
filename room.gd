extends Node2D

## Builds a simple rectangular room: floor, walls, and decorative props.

@export var room_size: Vector2 = Vector2(1400, 900)
@export var wall_thickness: float = 36.0


func _ready() -> void:
	_build_floor()
	_build_walls()
	_build_props()


func _build_floor() -> void:
	var floor_poly := Polygon2D.new()
	floor_poly.name = "Floor"
	floor_poly.z_index = -5
	floor_poly.color = Color(0.16, 0.15, 0.14, 1)
	var half := room_size * 0.5
	floor_poly.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y),
		Vector2(half.x, -half.y),
		Vector2(half.x, half.y),
		Vector2(-half.x, half.y),
	])
	add_child(floor_poly)


func _build_walls() -> void:
	var half := room_size * 0.5
	var t := wall_thickness
	# x, y, w, h in room-local space (centered)
	var walls := [
		Vector4(0.0, -half.y - t * 0.5, room_size.x + t * 2.0, t), # top
		Vector4(0.0, half.y + t * 0.5, room_size.x + t * 2.0, t), # bottom
		Vector4(-half.x - t * 0.5, 0.0, t, room_size.y), # left
		Vector4(half.x + t * 0.5, 0.0, t, room_size.y), # right
	]
	var i := 0
	for wall in walls:
		_add_wall("Wall%d" % i, Vector2(wall.x, wall.y), Vector2(wall.z, wall.w))
		i += 1


func _add_wall(wall_name: String, center: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.name = wall_name
	body.position = center
	body.collision_layer = 1
	body.collision_mask = 1

	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	body.add_child(collision)

	var visual := Polygon2D.new()
	visual.color = Color(0.28, 0.26, 0.24, 1)
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	visual.polygon = PackedVector2Array([
		Vector2(-hx, -hy),
		Vector2(hx, -hy),
		Vector2(hx, hy),
		Vector2(-hx, hy),
	])
	body.add_child(visual)
	add_child(body)


func _build_props() -> void:
	_add_box("CrateA", Vector2(-420, -220), Vector2(64, 64), Color(0.45, 0.32, 0.18))
	_add_box("CrateB", Vector2(-340, -200), Vector2(48, 48), Color(0.4, 0.28, 0.16))
	_add_barrel("BarrelA", Vector2(380, -250), 28.0, Color(0.35, 0.38, 0.22))
	_add_barrel("BarrelB", Vector2(430, -230), 24.0, Color(0.32, 0.34, 0.2))
	_add_box("Table", Vector2(120, 260), Vector2(160, 60), Color(0.38, 0.25, 0.15))


func _add_box(prop_name: String, pos: Vector2, size: Vector2, color: Color) -> void:
	var body := StaticBody2D.new()
	body.name = prop_name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 1

	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	body.add_child(collision)

	var visual := Polygon2D.new()
	visual.color = color
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	visual.polygon = PackedVector2Array([
		Vector2(-hx, -hy),
		Vector2(hx, -hy),
		Vector2(hx, hy),
		Vector2(-hx, hy),
	])
	body.add_child(visual)
	add_child(body)


func _add_barrel(prop_name: String, pos: Vector2, radius: float, color: Color) -> void:
	var body := StaticBody2D.new()
	body.name = prop_name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 1

	var shape := CircleShape2D.new()
	shape.radius = radius
	var collision := CollisionShape2D.new()
	collision.shape = shape
	body.add_child(collision)

	var visual := Polygon2D.new()
	visual.color = color
	var points := PackedVector2Array()
	const STEPS := 16
	for i in range(STEPS):
		var a := TAU * float(i) / float(STEPS)
		points.append(Vector2(cos(a), sin(a)) * radius)
	visual.polygon = points
	body.add_child(visual)
	add_child(body)
