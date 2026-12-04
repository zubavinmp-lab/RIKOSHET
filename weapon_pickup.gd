extends Area2D

## World pickup for a weapon. On player contact, adds the item to inventory and removes itself.
## Hidden when outside the player's vision cone.

@export var weapon_id: String = ItemDB.ASSAULT_RIFLE

@onready var sprite: Sprite2D = $Sprite2D

var _player: Node2D = null


func _ready() -> void:
	add_to_group("weapon_pickup")
	body_entered.connect(_on_body_entered)
	_apply_visual()
	call_deferred("_find_player")


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Node2D


func _process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_find_player()
		return
	if _player.has_method("is_world_point_visible"):
		sprite.visible = _player.is_world_point_visible(global_position)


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
