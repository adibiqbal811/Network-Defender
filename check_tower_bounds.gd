extends SceneTree

func _init() -> void:
	var slot_sc = load("res://scenes/objek/SlotTower.tscn") as PackedScene
	var slot = slot_sc.instantiate()
	var bantalan = slot.get_node_or_null("Bantalan") as Sprite2D
	if bantalan and bantalan.texture:
		var tex_sz = bantalan.texture.get_size()
		var bottom_y = bantalan.position.y + (tex_sz.y * 0.5 * bantalan.scale.y)
		print("Slot Bantalan -> size: ", tex_sz, " scale: ", bantalan.scale, " bottom_y: ", bottom_y)
	slot.free()
	quit(0)
