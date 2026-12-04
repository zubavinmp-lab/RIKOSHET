extends CharacterBody2D

## Top-down player: move, aim, collect weapons, equip from inventory, shoot.
## Vision cone is blocked by walls on collision layer 2.

const VISION_BLOCKER_MASK := 2

@export var speed: float = 200.0
@export_range(30.0, 120.0, 1.0) var vision_angle_degrees: float = 70.0
@export var vision_length: float = 1000.0
@export var bullet_scene: PackedScene

@onready var vision_cone: Polygon2D = $VisionCone
@onready var held_weapon: Sprite2D = $HeldWeapon
@onready var muzzle: Marker2D = $Muzzle

var inventory_ui: Node = null
var equipped_weapon: Dictionary = {}
var _fire_cooldown: float = 0.0


func _ready() -> void:
	add_to_group("player")
	z_index = 100
	_build_vision_cone()
	held_weapon.visible = false
	_resolve_inventory_ui()


func _resolve_inventory_ui() -> void:
	inventory_ui = get_tree().get_first_node_in_group("inventory_ui")
	if inventory_ui and inventory_ui.has_signal("weapon_equipped"):
		if not inventory_ui.weapon_equipped.is_connected(_on_weapon_equipped):
			inventory_ui.weapon_equipped.connect(_on_weapon_equipped)


func _physics_process(delta: float) -> void:
	_move_from_input()
	look_at(get_global_mouse_position())
	_update_shooting(delta)


func _move_from_input() -> void:
	var direction := Vector2.ZERO

	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		direction.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		direction.y += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		direction.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		direction.x += 1.0

	if direction.length_squared() > 0.0:
		direction = direction.normalized()

	velocity = direction * speed
	move_and_slide()


func collect_item(item: Dictionary) -> bool:
	if inventory_ui == null:
		_resolve_inventory_ui()
	if inventory_ui and inventory_ui.has_method("try_add_item"):
		return inventory_ui.try_add_item(item)
	return false


func get_vision_half_angle() -> float:
	return deg_to_rad(vision_angle_degrees * 0.5)


func get_vision_length() -> float:
	return vision_length


func is_world_point_visible(point: Vector2) -> bool:
	return get_vision_factor(point) > 0.55


func get_vision_factor(point: Vector2) -> float:
	## 1 = fully lit inside cone with clear LOS, 0 = outside cone or behind a wall.
	var to_point := point - global_position
	var distance := to_point.length()
	if distance <= 28.0:
		return 1.0

	var dist_factor := 1.0 - soft_edge_factor(distance, vision_length * 0.82, vision_length)
	var half_angle := get_vision_half_angle()
	var angle_diff := absf(angle_difference(global_rotation, to_point.angle()))
	var soft_edge := deg_to_rad(10.0)
	var angle_factor := 1.0 - soft_edge_factor(angle_diff, half_angle, half_angle + soft_edge)
	var cone_factor := clampf(minf(dist_factor, angle_factor), 0.0, 1.0)
	if cone_factor <= 0.001:
		return 0.0

	if not has_line_of_sight(point):
		return 0.0

	return cone_factor


func soft_edge_factor(value: float, edge_start: float, edge_end: float) -> float:
	## Same idea as smoothstep, without relying on a global helper name clash.
	if value <= edge_start:
		return 0.0
	if value >= edge_end:
		return 1.0
	var t := (value - edge_start) / (edge_end - edge_start)
	return t * t * (3.0 - 2.0 * t)


func has_line_of_sight(point: Vector2) -> bool:
	## Raycast against vision-blocker layer (walls). Door gaps have no collider.
	var space := get_world_2d().direct_space_state
	if space == null:
		return true

	var query := PhysicsRayQueryParameters2D.create(global_position, point)
	query.collision_mask = VISION_BLOCKER_MASK
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.exclude = [get_rid()]

	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return true

	## Seeing the wall surface itself still counts as visible.
	var hit_pos: Vector2 = hit.position
	return hit_pos.distance_to(point) <= 28.0


func _on_weapon_equipped(item: Dictionary) -> void:
	equipped_weapon = item.duplicate(true) if not item.is_empty() else {}
	_refresh_held_weapon_visual()


func _refresh_held_weapon_visual() -> void:
	if equipped_weapon.is_empty():
		held_weapon.visible = false
		held_weapon.texture = null
		return

	var path: String = equipped_weapon.get("world_sprite_path", "")
	held_weapon.texture = load(path) as Texture2D if not path.is_empty() else null
	held_weapon.visible = held_weapon.texture != null


func _inventory_blocks_shooting() -> bool:
	if inventory_ui and inventory_ui.has_method("is_open"):
		return inventory_ui.is_open()
	return false


func _update_shooting(delta: float) -> void:
	_fire_cooldown = maxf(0.0, _fire_cooldown - delta)
	if equipped_weapon.is_empty():
		return
	if _inventory_blocks_shooting():
		return
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return
	if _fire_cooldown > 0.0:
		return

	_shoot()
	_fire_cooldown = float(equipped_weapon.get("fire_rate", 0.12))


func _shoot() -> void:
	if bullet_scene == null:
		return

	var bullet := bullet_scene.instantiate()
	var dir := Vector2.RIGHT.rotated(global_rotation)
	var spawn_pos := muzzle.global_position if muzzle else global_position + dir * 24.0
	var bullet_speed := float(equipped_weapon.get("bullet_speed", 2200.0))

	var bullets_root := get_tree().current_scene.get_node_or_null("Bullets")
	if bullets_root:
		bullets_root.add_child(bullet)
	else:
		get_tree().current_scene.add_child(bullet)

	if bullet.has_method("setup"):
		bullet.setup(spawn_pos, dir, bullet_speed)
	else:
		bullet.global_position = spawn_pos
		bullet.rotation = dir.angle()


func _build_vision_cone() -> void:
	## Keep geometry for tools, but draw fully transparent.
	var half_angle := get_vision_half_angle()
	var points := PackedVector2Array()
	points.append(Vector2.ZERO)

	const ARC_STEPS := 24
	for i in range(ARC_STEPS + 1):
		var t := float(i) / float(ARC_STEPS)
		var angle := lerpf(-half_angle, half_angle, t)
		points.append(Vector2(cos(angle), sin(angle)) * vision_length)

	vision_cone.polygon = points
	vision_cone.color = Color(1, 1, 1, 0)
	vision_cone.visible = false
