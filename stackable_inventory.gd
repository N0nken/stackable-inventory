class_name StackableInventory
extends Node

# can stack same items
# can place items in any open spot
# can limit which types of items can be stored (only potions, only plants, etc)

@export var size : int
@export var allow_stacking : bool = false
@export var filter_items : bool = false
@export var item_filter : Dictionary = {
	"potion" : false,
	"resources" : false,
}

@export var item_slots : Array[Dictionary] = []
var item_slot_template : Dictionary = {
	"item":null,
	"item_count":0,
}


func init() -> void:
	for i in size:
		item_slots.append(item_slot_template.duplicate())


func add_item(item : InventoryItem, idx : int=-1) -> int:
	if filter_items:
		if not item_filter[item.type]:
			return -2 # Item type not allowed
	if idx == -1:
		idx = _get_earliest_empty_space(item)
		if idx == -1:
			return -1 # Inventory full
		item_slots[idx]["item"] = item
		item_slots[idx]["item_count"] += 1
		return 0 # Success
	
	if not allow_stacking:
		if item_slots[idx]["item"]:
			return -3 # Slot occupied
		item_slots[idx]["item"] = item
		item_slots[idx]["item_count"] = 1
		return 0 # Success
	
	if item_slots[idx]["item"]:
		if item_slots[idx]["item"].name != item.name:
			return -3 # Slot occupied
		if item_slots[idx]["item_count"] >= item_slots[idx]["item"].stack_size:
			return -3 # Slot occupied
		item_slots[idx]["item_count"] += 1
		return 0 # Success
	item_slots[idx]["item"] = item
	item_slots[idx]["item_count"] = 1
	return 0 # Success


func remove_item(idx : int) -> int:
	var item_slot := item_slots[idx]
	if not item_slot["item"]:
		return -1 # Slot empty
	item_slot["item_count"] -= 1
	if item_slot["item_count"] <= 0:
		item_slot["item_count"] = 0
		item_slot["item"] = null
	return 0 # Success


func _get_earliest_empty_space(item : InventoryItem = null) -> int:
	if not allow_stacking:
		for i in range(size):
			var item_slot = item_slots[i]
			if not item_slot["item"]:
				return i
		return -1 # inventory full
	
	var earliest_empty_slot_stackable := size
	var earliest_empty_slot := size
	for i in range(size):
		var item_slot := item_slots[i]
		if not item_slot["item"]:
			if i < earliest_empty_slot:
				earliest_empty_slot = i
			continue 
		if item_slot["item"].name == item.name:
			if item_slot["item_count"] >= item.stack_size:
				continue
			if i < earliest_empty_slot_stackable:
				earliest_empty_slot_stackable = i
	
	if earliest_empty_slot_stackable < size:
		return earliest_empty_slot_stackable
	if earliest_empty_slot < size:
		return earliest_empty_slot
	return -1 # inventory full
