extends RefCounted
class_name ItemDB

## Static item definitions used by pickups and inventory.

const ASSAULT_RIFLE := "assault_rifle"

static func make_assault_rifle() -> Dictionary:
	return {
		"id": ASSAULT_RIFLE,
		"type": "weapon",
		"name": "Автомат",
		"icon_path": "res://icon_assault.png",
		"world_sprite_path": "res://weapon_assault.png",
		"fire_rate": 0.12,
		"bullet_speed": 2200.0,
	}


static func load_icon(item: Dictionary) -> Texture2D:
	var path: String = item.get("icon_path", "")
	if path.is_empty():
		return null
	return load(path) as Texture2D
