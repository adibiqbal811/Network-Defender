extends Node2D

signal bangun_tower_diminta(slot: Node2D)
signal panggil_prajurit_diminta(slot: Node2D)
signal menu_ditutup

@export var biaya_tower: int = 3:
	set(val):
		biaya_tower = val
		if tombol_tower:
			tombol_tower.biaya = val

@export var biaya_prajurit: int = 5:
	set(val):
		biaya_prajurit = val
		if tombol_prajurit:
			tombol_prajurit.biaya = val

@export var warna_cincin: Color = Color(0.68, 0.50, 0.24, 0.85)
@export var tebal_cincin: float = 3.0
@export var radius_cincin: float = 58.0

@export var scene_teks_melayang: PackedScene = preload("res://scenes/ui/TeksMelayang.tscn")

var slot_aktif: Node2D = null
var is_open: bool = false

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

@onready var tombol_tower: Control = $TombolTower
@onready var tombol_prajurit: Control = $TombolPrajurit
@onready var palu_tengah: Sprite2D = get_node_or_null("PaluTengah")

func _ready() -> void:
	z_index = 25
	hide()
	if palu_tengah:
		palu_tengah.hide()
	
	if tombol_tower:
		tombol_tower.nama_pilihan = "Tower"
		tombol_tower.biaya = biaya_tower
		tombol_tower.ikon = load("res://resources/menu/ikon_tower.png")
		if not tombol_tower.tombol_diklik.is_connected(_on_tombol_tower_diklik):
			tombol_tower.tombol_diklik.connect(_on_tombol_tower_diklik)
		
	if tombol_prajurit:
		tombol_prajurit.nama_pilihan = "Prajurit"
		tombol_prajurit.biaya = biaya_prajurit
		tombol_prajurit.ikon = load("res://resources/texture_ikon_prajurit.tres")
		if not tombol_prajurit.tombol_diklik.is_connected(_on_tombol_prajurit_diklik):
			tombol_prajurit.tombol_diklik.connect(_on_tombol_prajurit_diklik)
		
	if GameState:
		if not GameState.packet_berubah.is_connected(_on_packet_berubah):
			GameState.packet_berubah.connect(_on_packet_berubah)

func _draw() -> void:
	if not is_open:
		return
		
	# 1. Lingkaran jangkauan pucat di sekitar bantalan (radius jangkauan tower 200 px)
	draw_arc(Vector2.ZERO, 200.0, 0.0, TAU, 64, Color(0.85, 0.75, 0.50, 0.12), 1.0, true)
	
	# 2. Cincin melingkar perunggu/emas gelap menghubungkan kedua tombol di sekitar bantalan
	var warna_dasar_cincin = Color(0.25, 0.18, 0.12, 0.70)
	draw_arc(Vector2.ZERO, radius_cincin + 1.0, 0.0, TAU, 48, warna_dasar_cincin, tebal_cincin + 1.5, true)
	draw_arc(Vector2.ZERO, radius_cincin, 0.0, TAU, 48, warna_cincin, tebal_cincin, true)
	
	# 3. Highlight busur atas cincin (kilap keemasan)
	var warna_kilap = Color(0.95, 0.85, 0.50, 0.65)
	draw_arc(Vector2.ZERO, radius_cincin, -PI * 0.80, -PI * 0.20, 24, warna_kilap, 1.5, true)
	
	# 4. Batang radial perunggu ke tombol yang aktif
	var warna_batang = Color(0.60, 0.44, 0.22, 0.80)
	var warna_rivet = Color(0.90, 0.75, 0.40, 0.90)
	
	for btn in [tombol_tower, tombol_prajurit]:
		if btn and btn.visible:
			var pos_pusat = btn.position + Vector2(32.0, 24.0)
			var arah = pos_pusat.normalized()
			draw_line(arah * (radius_cincin - 6.0), pos_pusat * 0.72, warna_batang, 2.0, true)
			draw_circle(arah * radius_cincin, 3.0, warna_rivet)
			draw_circle(arah * radius_cincin, 1.5, Color(0.30, 0.20, 0.10, 0.90))

func buka_pada_slot(slot: Node2D) -> bool:
	if not slot:
		return false
		
	var punya_t = bool(slot.get("punya_tower")) or bool(slot.get("terisi"))
	var punya_p = bool(slot.get("punya_prajurit"))
	
	# Jika slot sudah punya tower dan prajurit sekaligus, jangan buka menu
	if punya_t and punya_p:
		return false
		
	slot_aktif = slot
	global_position = slot.global_position
	
	# Tentukan visibilitas tombol
	tombol_tower.visible = not punya_t
	tombol_prajurit.visible = not punya_p
	
	# Tampilkan palu tengah HANYA jika kedua pilihan tersedia
	if palu_tengah:
		palu_tengah.visible = (tombol_tower.visible and tombol_prajurit.visible)
	
	# Tentukan arah Y (jika dekat tepi atas layar, posisikan tombol di bawah bantalan)
	var batas_atas_layar = 140.0
	var arah_y = 1.0 if global_position.y < batas_atas_layar else -1.0
	
	if tombol_tower.visible and tombol_prajurit.visible:
		# Dua pilihan: kiri-atas dan kanan-atas
		tombol_tower.position = Vector2(-64.0 - 32.0, arah_y * 62.0 - 36.0)
		tombol_prajurit.position = Vector2(64.0 - 32.0, arah_y * 62.0 - 36.0)
	elif tombol_tower.visible:
		# Hanya tower: di tengah-atas
		tombol_tower.position = Vector2(-32.0, arah_y * 70.0 - 36.0)
	elif tombol_prajurit.visible:
		# Hanya prajurit: di tengah-atas
		tombol_prajurit.position = Vector2(-32.0, arah_y * 70.0 - 36.0)
		
	# Jepit tombol agar tidak keluar layar 1280x720 (memperhitungkan tinggi papan harga)
	_jepit_posisi_ke_viewport()
	
	_perbarui_status_tombol()
	
	# Animasi scale-pop singkat (0.12 detik)
	scale = Vector2(0.2, 0.2)
	modulate.a = 0.0
	show()
	is_open = true
	queue_redraw()
	
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate:a", 1.0, 0.12)
	
	return true

func _jepit_posisi_ke_viewport() -> void:
	var margin_layar = 36.0
	var batas_kanan = 1280.0 - margin_layar
	var batas_bawah = 720.0 - margin_layar
	
	for btn in [tombol_tower, tombol_prajurit]:
		if btn and btn.visible:
			var btn_size = btn.size
			var g_pos_min = global_position + btn.position
			var g_pos_max = g_pos_min + btn_size
			var offset_x = 0.0
			var offset_y = 0.0
			
			if g_pos_min.x < margin_layar:
				offset_x = margin_layar - g_pos_min.x
			elif g_pos_max.x > batas_kanan:
				offset_x = batas_kanan - g_pos_max.x
				
			if g_pos_min.y < margin_layar:
				offset_y = margin_layar - g_pos_min.y
			elif g_pos_max.y > batas_bawah:
				offset_y = batas_bawah - g_pos_max.y
				
			btn.position += Vector2(offset_x, offset_y)

func _perbarui_status_tombol() -> void:
	if not GameState:
		return
	var pkt = GameState.data_packet
	if tombol_tower:
		tombol_tower.bisa_dipakai = (pkt >= tombol_tower.biaya)
	if tombol_prajurit:
		tombol_prajurit.bisa_dipakai = (pkt >= tombol_prajurit.biaya)

func _on_packet_berubah(_nilai: int) -> void:
	if is_open:
		_perbarui_status_tombol()

func _on_tombol_tower_diklik(_nama: String, biaya: int) -> void:
	if not is_open or not slot_aktif:
		return
		
	if GameState and GameState.data_packet >= biaya:
		GameState.pakai_packet(biaya)
		bangun_tower_diminta.emit(slot_aktif)
		tutup()
	else:
		_tampilkan_teks_kurang(biaya)
		if tombol_tower:
			tombol_tower.getar()

func _on_tombol_prajurit_diklik(_nama: String, biaya: int) -> void:
	if not is_open or not slot_aktif:
		return
		
	if GameState and GameState.data_packet >= biaya:
		GameState.pakai_packet(biaya)
		panggil_prajurit_diminta.emit(slot_aktif)
		tutup()
	else:
		_tampilkan_teks_kurang(biaya)
		if tombol_prajurit:
			tombol_prajurit.getar()

func _tampilkan_teks_kurang(biaya: int) -> void:
	if scene_teks_melayang and slot_aktif:
		var teks = scene_teks_melayang.instantiate() as Node2D
		teks.global_position = slot_aktif.global_position + Vector2(0, -45)
		get_tree().current_scene.add_child(teks)
		if teks.has_method("set_teks"):
			teks.set_teks("Data packet kurang (butuh %d)" % biaya)

func tutup() -> void:
	if not is_open:
		return
	is_open = false
	if palu_tengah:
		palu_tengah.visible = false
		
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2(0.2, 0.2), 0.10).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "modulate:a", 0.0, 0.10)
	tw.chain().tween_callback(func():
		hide()
		slot_aktif = null
		menu_ditutup.emit()
	)

func _unhandled_input(event: InputEvent) -> void:
	if not is_open:
		return
		
	var diklik = false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		diklik = true
	elif event is InputEventScreenTouch and event.pressed:
		diklik = true
		
	if diklik:
		var mouse_g = get_global_mouse_position()
		# Cek apakah tap di dalam salah satu tombol yang aktif (termasuk papan harga)
		var kena_tombol = false
		for btn in [tombol_tower, tombol_prajurit]:
			if btn and btn.visible:
				var rect = Rect2(btn.global_position, btn.size)
				if rect.has_point(mouse_g):
					kena_tombol = true
					break
					
		if not kena_tombol:
			# Jika tap di luar bantalan yang sama, tutup menu
			if slot_aktif and mouse_g.distance_to(slot_aktif.global_position) > 45.0:
				tutup()
