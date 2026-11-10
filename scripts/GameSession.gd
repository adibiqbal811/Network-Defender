extends Node2D

@export var biaya_tower: int = 3
@export var scene_tower: PackedScene = preload("res://scenes/objek/Tower.tscn")
@export var scene_teks_melayang: PackedScene = preload("res://scenes/ui/TeksMelayang.tscn")

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

@onready var wadah_towers: Node2D = find_child("Towers", true, false)

func _ready() -> void:
	if GameState:
		GameState.reset()
		
	call_deferred("_sambungkan_slot_tower")

func _sambungkan_slot_tower() -> void:
	var slots = get_tree().get_nodes_in_group("slot_tower")
	for s in slots:
		if s.has_signal("slot_diklik"):
			if not s.slot_diklik.is_connected(_on_slot_diklik):
				s.slot_diklik.connect(_on_slot_diklik)

func _on_slot_diklik(slot: Node2D) -> void:
	if "terisi" in slot and slot.terisi:
		return
		
	if GameState.pakai_packet(biaya_tower):
		# Bangun Tower
		if scene_tower:
			var tower = scene_tower.instantiate() as Node2D
			tower.global_position = slot.global_position
			if wadah_towers:
				wadah_towers.add_child(tower)
			else:
				add_child(tower)
			slot.terisi = true
	else:
		# Tampilkan teks melayang "Data packet kurang (butuh 3)"
		if scene_teks_melayang:
			var teks_node = scene_teks_melayang.instantiate() as Node2D
			teks_node.global_position = slot.global_position + Vector2(0, -35)
			add_child(teks_node)
			if teks_node.has_method("set_teks"):
				teks_node.set_teks("Data packet kurang (butuh %d)" % biaya_tower)
