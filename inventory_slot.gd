extends Panel
class_name InventorySlot

## One inventory cell. Supports click-to-equip and drag-and-drop.

signal item_changed(slot: InventorySlot)
signal slot_clicked(slot: InventorySlot)

@export var is_weapon_slot: bool = false
@export var slot_title: String = ""

var item: Dictionary = {}

@onready var icon: TextureRect = $Icon
@onready var label: Label = $Label
@onready var title_label: Label = $Title


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(_on_gui_input)
	_apply_slot_style()
	if title_label:
		title_label.text = slot_title
	_refresh()


func _apply_slot_style() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.13, 0.16, 0.95)
	style.set_border_width_all(2)
	style.border_color = Color(0.4, 0.85, 0.45) if is_weapon_slot else Color(0.45, 0.48, 0.55)
	style.set_corner_radius_all(4)
	add_theme_stylebox_override("panel", style)


func has_item() -> bool:
	return not item.is_empty()


func get_item() -> Dictionary:
	return item.duplicate(true)


func set_item(new_item: Dictionary) -> void:
	item = new_item.duplicate(true) if not new_item.is_empty() else {}
	_refresh()
	item_changed.emit(self)


func clear_item() -> void:
	set_item({})


func accepts(candidate: Dictionary) -> bool:
	if candidate.is_empty():
		return true
	if is_weapon_slot:
		return candidate.get("type", "") == "weapon"
	return true


func _refresh() -> void:
	if icon:
		icon.texture = ItemDB.load_icon(item) if has_item() else null
	if label:
		label.text = str(item.get("name", "")) if has_item() else ""


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		slot_clicked.emit(self)


func _get_drag_data(_at_position: Vector2) -> Variant:
	if not has_item():
		return null

	var preview := TextureRect.new()
	preview.texture = ItemDB.load_icon(item)
	preview.custom_minimum_size = Vector2(32, 32)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	set_drag_preview(preview)

	return {
		"source_slot": self,
		"item": get_item(),
	}


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	if not data.has("item") or not data.has("source_slot"):
		return false
	var incoming: Dictionary = data["item"]
	return accepts(incoming)


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var source: InventorySlot = data["source_slot"]
	if source == self:
		return

	var incoming: Dictionary = data["item"]
	if not accepts(incoming):
		return
	if not source.accepts(item):
		return

	var my_item := get_item()
	set_item(incoming)
	source.set_item(my_item)
