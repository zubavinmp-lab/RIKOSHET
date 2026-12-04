extends CanvasLayer

## Toggleable inventory panel with one weapon slot and several general slots.

signal inventory_toggled(is_open: bool)
signal weapon_equipped(item: Dictionary)

@onready var panel: Panel = $Panel
@onready var weapon_slot: InventorySlot = $Panel/WeaponSlot

var general_slots: Array[InventorySlot] = []


func _ready() -> void:
	_ensure_toggle_action()
	panel.visible = false
	general_slots = [
		$Panel/Slots/Slot1,
		$Panel/Slots/Slot2,
		$Panel/Slots/Slot3,
		$Panel/Slots/Slot4,
		$Panel/Slots/Slot5,
	]
	weapon_slot.item_changed.connect(_on_weapon_slot_changed)
	weapon_slot.slot_clicked.connect(_on_slot_clicked)
	for slot in general_slots:
		slot.slot_clicked.connect(_on_slot_clicked)


func _ensure_toggle_action() -> void:
	if InputMap.has_action("toggle_inventory"):
		return
	InputMap.add_action("toggle_inventory")
	var tab := InputEventKey.new()
	tab.physical_keycode = KEY_TAB
	InputMap.action_add_event("toggle_inventory", tab)
	var i_key := InputEventKey.new()
	i_key.physical_keycode = KEY_I
	InputMap.action_add_event("toggle_inventory", i_key)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		toggle()
		get_viewport().set_input_as_handled()


func is_open() -> bool:
	return panel.visible


func toggle() -> void:
	panel.visible = not panel.visible
	inventory_toggled.emit(panel.visible)


func try_add_item(item: Dictionary) -> bool:
	for slot in general_slots:
		if not slot.has_item():
			slot.set_item(item)
			return true
	# If bag full but weapon slot empty and item is a weapon, put it there.
	if item.get("type", "") == "weapon" and not weapon_slot.has_item():
		weapon_slot.set_item(item)
		return true
	return false


func _on_weapon_slot_changed(_slot: InventorySlot) -> void:
	weapon_equipped.emit(weapon_slot.get_item())


func _on_slot_clicked(slot: InventorySlot) -> void:
	## Click a weapon in a bag slot to equip it; click weapon slot to unequip into bag.
	if slot == weapon_slot:
		if not weapon_slot.has_item():
			return
		if _move_to_first_empty(weapon_slot.get_item()):
			weapon_slot.clear_item()
		return

	if not slot.has_item():
		return
	var clicked := slot.get_item()
	if clicked.get("type", "") != "weapon":
		return

	if weapon_slot.has_item():
		var currently_equipped := weapon_slot.get_item()
		if slot.accepts(currently_equipped):
			weapon_slot.set_item(clicked)
			slot.set_item(currently_equipped)
	else:
		weapon_slot.set_item(clicked)
		slot.clear_item()


func _move_to_first_empty(item: Dictionary) -> bool:
	for slot in general_slots:
		if not slot.has_item():
			slot.set_item(item)
			return true
	return false
