extends CharacterBody2D

## Top-down player: WASD/arrows move, mouse aims, vision cone follows facing.

@export var speed: float = 200.0
@export_range(30.0, 120.0, 1.0) var vision_angle_degrees: float = 70.0
@export var vision_length: float = 350.0

@onready var vision_cone: Polygon2D = $VisionCone


func _ready() -> void:
	_build_vision_cone()


func _physics_process(_delta: float) -> void:
	_move_from_input()
	look_at(get_global_mouse_position())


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


func _build_vision_cone() -> void:
	## Cone opens along local +X, which is the facing axis used by look_at().
	var half_angle := deg_to_rad(vision_angle_degrees * 0.5)
	var points := PackedVector2Array()
	points.append(Vector2.ZERO)

	const ARC_STEPS := 16
	for i in range(ARC_STEPS + 1):
		var t := float(i) / float(ARC_STEPS)
		var angle := lerpf(-half_angle, half_angle, t)
		points.append(Vector2(cos(angle), sin(angle)) * vision_length)

	vision_cone.polygon = points
