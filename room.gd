extends Node2D

## Builds a simple rectangular room: tiled floor, walls, and decorative props.

@export var room_size: Vector2 = Vector2(1400, 900)
@export var wall_thickness: float = 36.0
@export var floor_cols: int = 14
@export var floor_rows: int = 9


func _ready() -> void:
	_build_floor()
	_build_walls()
	_build_props()
	_build_small_house()


func _mark_vision_sensitive(visual: CanvasItem, _hide_outside: bool = false) -> void:
	visual.add_to_group("vision_sensitive")
	visual.set_meta("silhouette_outside_vision", false)


func _build_floor() -> void:
	## Tile the floor so each cell can dim independently in/out of the cone.
	var half := room_size * 0.5
	var cell := Vector2(room_size.x / float(floor_cols), room_size.y / float(floor_rows))
	var color_a := Color(0.17, 0.16, 0.15, 1)
	var color_b := Color(0.14, 0.13, 0.12, 1)

	for row in range(floor_rows):
		for col in range(floor_cols):
			var tile := Polygon2D.new()
			tile.name = "Floor_%d_%d" % [col, row]
			tile.z_index = -5
			tile.color = color_a if (col + row) % 2 == 0 else color_b
			var center := Vector2(
				-half.x + (float(col) + 0.5) * cell.x,
				-half.y + (float(row) + 0.5) * cell.y
			)
			tile.position = center
			var hx := cell.x * 0.5
			var hy := cell.y * 0.5
			tile.polygon = PackedVector2Array([
				Vector2(-hx, -hy),
				Vector2(hx, -hy),
				Vector2(hx, hy),
				Vector2(-hx, hy),
			])
			_mark_vision_sensitive(tile)
			add_child(tile)


func _build_walls() -> void:
	var half := room_size * 0.5
	var t := wall_thickness
	var walls := [
		Vector4(0.0, -half.y - t * 0.5, room_size.x + t * 2.0, t),
		Vector4(0.0, half.y + t * 0.5, room_size.x + t * 2.0, t),
		Vector4(-half.x - t * 0.5, 0.0, t, room_size.y),
		Vector4(half.x + t * 0.5, 0.0, t, room_size.y),
	]
	var i := 0
	for wall in walls:
		_add_wall("Wall%d" % i, Vector2(wall.x, wall.y), Vector2(wall.z, wall.w))
		i += 1


func _add_wall(wall_name: String, center: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.name = wall_name
	body.position = center
	## Layer 1 = physics, layer 2 = vision blockers (raycast mask).
	body.collision_layer = 1 | 2
	body.collision_mask = 1
	body.add_to_group("vision_blocker")

	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	body.add_child(collision)

	## Segment long walls so vision dimming is not all-or-nothing.
	_add_segmented_visual(body, size, Color(0.28, 0.26, 0.24, 1))
	add_child(body)


func _add_segmented_visual(parent: Node2D, size: Vector2, color: Color) -> void:
	var horizontal := size.x >= size.y
	var segment_len := 100.0
	var total := size.x if horizontal else size.y
	var count := maxi(1, int(ceil(total / segment_len)))
	var seg_size := Vector2(total / float(count), size.y) if horizontal else Vector2(size.x, total / float(count))

	for i in range(count):
		var visual := Polygon2D.new()
		visual.color = color
		var offset := Vector2.ZERO
		if horizontal:
			offset.x = -size.x * 0.5 + (float(i) + 0.5) * seg_size.x
		else:
			offset.y = -size.y * 0.5 + (float(i) + 0.5) * seg_size.y
		visual.position = offset
		var hx := seg_size.x * 0.5
		var hy := seg_size.y * 0.5
		visual.polygon = PackedVector2Array([
			Vector2(-hx, -hy),
			Vector2(hx, -hy),
			Vector2(hx, hy),
			Vector2(-hx, hy),
		])
		_mark_vision_sensitive(visual)
		parent.add_child(visual)


func _build_props() -> void:
	_add_box("CrateA", Vector2(-420, -220), Vector2(64, 64), Color(0.45, 0.32, 0.18))
	_add_box("CrateB", Vector2(-340, -200), Vector2(48, 48), Color(0.4, 0.28, 0.16))
	_add_barrel("BarrelA", Vector2(380, -250), 28.0, Color(0.35, 0.38, 0.22))
	_add_barrel("BarrelB", Vector2(430, -230), 24.0, Color(0.32, 0.34, 0.2))
	_add_box("Table", Vector2(120, 260), Vector2(160, 60), Color(0.38, 0.25, 0.15))


func _build_small_house() -> void:
	## Small shed in the lower-left of the big room, entrance facing south (open gap).
	var house := Node2D.new()
	house.name = "SmallHouse"
	house.position = Vector2(-480, 160)
	add_child(house)

	var house_size := Vector2(260, 200)
	var t := 22.0
	var half := house_size * 0.5
	var door_gap := 70.0

	# Interior floor
	var floor_poly := Polygon2D.new()
	floor_poly.name = "HouseFloor"
	floor_poly.z_index = -4
	floor_poly.color = Color(0.22, 0.18, 0.14, 1)
	floor_poly.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y),
		Vector2(half.x, -half.y),
		Vector2(half.x, half.y),
		Vector2(-half.x, half.y),
	])
	_mark_vision_sensitive(floor_poly)
	house.add_child(floor_poly)

	# Top, left, right full walls; bottom wall split around doorway.
	_add_house_wall(house, "HouseWallTop", Vector2(0.0, -half.y - t * 0.5), Vector2(house_size.x + t * 2.0, t))
	_add_house_wall(house, "HouseWallLeft", Vector2(-half.x - t * 0.5, 0.0), Vector2(t, house_size.y))
	_add_house_wall(house, "HouseWallRight", Vector2(half.x + t * 0.5, 0.0), Vector2(t, house_size.y))

	var bottom_piece := (house_size.x - door_gap) * 0.5
	_add_house_wall(
		house,
		"HouseWallBottomLeft",
		Vector2(-half.x + bottom_piece * 0.5, half.y + t * 0.5),
		Vector2(bottom_piece, t)
	)
	_add_house_wall(
		house,
		"HouseWallBottomRight",
		Vector2(half.x - bottom_piece * 0.5, half.y + t * 0.5),
		Vector2(bottom_piece, t)
	)

	# Door frame markers (visual only)
	_add_box_local(house, "DoorPostL", Vector2(-door_gap * 0.5 - 6.0, half.y + 4.0), Vector2(12, 28), Color(0.2, 0.15, 0.1))
	_add_box_local(house, "DoorPostR", Vector2(door_gap * 0.5 + 6.0, half.y + 4.0), Vector2(12, 28), Color(0.2, 0.15, 0.1))

	var pickup_scene := load("res://WeaponPickup.tscn") as PackedScene
	if pickup_scene:
		var pickup := pickup_scene.instantiate() as Node2D
		pickup.name = "HouseAssaultRifle"
		pickup.position = Vector2(0, -20)
		house.add_child(pickup)


func _add_house_wall(parent: Node2D, wall_name: String, center: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.name = wall_name
	body.position = center
	body.collision_layer = 1 | 2
	body.collision_mask = 1
	body.add_to_group("vision_blocker")

	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	body.add_child(collision)

	var visual := Polygon2D.new()
	visual.color = Color(0.42, 0.3, 0.2, 1)
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	visual.polygon = PackedVector2Array([
		Vector2(-hx, -hy),
		Vector2(hx, -hy),
		Vector2(hx, hy),
		Vector2(-hx, hy),
	])
	_mark_vision_sensitive(visual)
	body.add_child(visual)
	parent.add_child(body)


func _add_box_local(parent: Node2D, prop_name: String, pos: Vector2, size: Vector2, color: Color) -> void:
	var visual := Polygon2D.new()
	visual.name = prop_name
	visual.position = pos
	visual.color = color
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	visual.polygon = PackedVector2Array([
		Vector2(-hx, -hy),
		Vector2(hx, -hy),
		Vector2(hx, hy),
		Vector2(-hx, hy),
	])
	_mark_vision_sensitive(visual)
	parent.add_child(visual)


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
	_mark_vision_sensitive(visual)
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
	_mark_vision_sensitive(visual)
	body.add_child(visual)
	add_child(body)
