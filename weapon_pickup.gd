extends Area2D

## World pickup. Fades out when outside the cone or behind a wall.

@export var weapon_id: String = ItemDB.ASSAULT_RIFLE

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group("weapon_pickup")
	body_entered.connect(_on_body_entered)
	_apply_visual()
	if sprite:
		sprite.add_to_group("vision_sensitive")
		sprite.set_meta("fade_when_unseen", true)
		sprite.modulate = Color(1, 1, 1, 0)


func _apply_visual() -> void:
	var item := _make_item()
	var tex := load(item.get("world_sprite_path", "")) as Texture2D
	if tex:
		sprite.texture = tex


func _make_item() -> Dictionary:
	match weapon_id:
		ItemDB.ASSAULT_RIFLE:
			return ItemDB.make_assault_rifle()
		_:
			return ItemDB.make_assault_rifle()


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if not body.has_method("collect_item"):
		return
	if body.collect_item(_make_item()):
		queue_free()
