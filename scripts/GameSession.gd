extends Node2D

@export var biaya_tower: int = 3
@export var biaya_prajurit: int = 5
@export var scene_tower: PackedScene = preload("res://scenes/objek/Tower.tscn")
@export var scene_prajurit: PackedScene = preload("res://scenes/objek/Prajurit.tscn")
@export var scene_menu_slot: PackedScene = preload("res://scenes/ui/MenuSlot.tscn")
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
@onready var wadah_prajurit: Node2D = find_child("Prajurit", true, false)
@onready var lapis_objek: Node2D = find_child("LapisObjek", true, false)

var menu_slot: Node2D = null

func _ready() -> void:
	if GameState:
		GameState.reset()
		
	_siapkan_menu_slot()
	call_deferred("_sambungkan_slot_tower")

func _siapkan_menu_slot() -> void:
	menu_slot = find_child("MenuSlot", true, false) as Node2D
	if not menu_slot and scene_menu_slot:
		menu_slot = scene_menu_slot.instantiate() as Node2D
		add_child(menu_slot)
		
	if menu_slot:
		menu_slot.biaya_tower = biaya_tower
		menu_slot.biaya_prajurit = biaya_prajurit
		if not menu_slot.bangun_tower_diminta.is_connected(_on_bangun_tower_diminta):
			menu_slot.bangun_tower_diminta.connect(_on_bangun_tower_diminta)
		if not menu_slot.panggil_prajurit_diminta.is_connected(_on_panggil_prajurit_diminta):
			menu_slot.panggil_prajurit_diminta.connect(_on_panggil_prajurit_diminta)

func _sambungkan_slot_tower() -> void:
	var slots = get_tree().get_nodes_in_group("slot_tower")
	for s in slots:
		if s.has_signal("slot_diklik"):
			if not s.slot_diklik.is_connected(_on_slot_diklik):
				s.slot_diklik.connect(_on_slot_diklik)

func _on_slot_diklik(slot: Node2D) -> void:
	if not menu_slot or not slot:
		return
		
	var punya_t = bool(slot.get("punya_tower")) or bool(slot.get("terisi"))
	var punya_p = bool(slot.get("punya_prajurit"))
	if punya_t and punya_p:
		return
		
	menu_slot.buka_pada_slot(slot)

func _on_bangun_tower_diminta(slot: Node2D) -> void:
	if not slot or not scene_tower:
		return
		
	var tower = scene_tower.instantiate() as Node2D
	tower.global_position = slot.global_position
	if wadah_towers:
		wadah_towers.add_child(tower)
	else:
		add_child(tower)
		
	slot.terisi = true
	if "punya_tower" in slot:
		slot.punya_tower = true

func _on_panggil_prajurit_diminta(slot: Node2D) -> void:
	if not slot or not scene_prajurit:
		return
		
	var prajurit = scene_prajurit.instantiate() as Node2D
	prajurit.global_position = slot.global_position
	
	if wadah_prajurit:
		wadah_prajurit.add_child(prajurit)
	elif lapis_objek:
		lapis_objek.add_child(prajurit)
	else:
		add_child(prajurit)
		
	if "punya_prajurit" in slot:
		slot.punya_prajurit = true
		
	var titik_jaga = _hitung_titik_jaga(slot.global_position)
	if prajurit.has_method("atur_titik_jaga"):
		prajurit.atur_titik_jaga(titik_jaga, slot)

func _hitung_titik_jaga(slot_pos: Vector2) -> Vector2:
	var nodes = get_tree().get_nodes_in_group("jalur_musuh")
	var jalur: Path2D = null
	if nodes.size() > 0:
		jalur = nodes[0] as Path2D
	else:
		jalur = find_child("JalurMusuh", true, false) as Path2D
		
	if jalur and jalur.curve:
		var pos_lokal = jalur.to_local(slot_pos)
		var titik_terdekat_lokal = jalur.curve.get_closest_point(pos_lokal)
		var titik_terdekat_global = jalur.to_global(titik_terdekat_lokal)
		
		var diff = slot_pos - titik_terdekat_global
		if diff.length_squared() > 0.001:
			var arah_ke_slot = diff.normalized()
			return titik_terdekat_global + (arah_ke_slot * 18.0)
		return titik_terdekat_global
		
	return slot_pos + Vector2(0, 40)
