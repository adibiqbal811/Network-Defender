extends Node2D

## MenuSlot: Radial Menu Seleksi Tower & Upgrade / Panggilan Prajurit
## Menggunakan tampilan kartu ganda resolusi tinggi berbasis aset tower asli (3.png & 12.png).
## Fitur:
## 1. Memilih Tower: HANYA 2 pilihan (FIREWALL vs Antivirus) seharga 5 Data Packet.
## 2. Upgrade Tower (Level 1 -> 2 -> 3) saat tower diklik.
## 3. Panggil Prajurit (Cyber Guard) tak terhingga seharga 1 Data Packet per prajurit.
## 4. Jual Tower untuk refund sebagian packet.

signal bangun_firewall_diminta(slot: Node2D)
signal bangun_ids_diminta(slot: Node2D)
signal bangun_ids_ips_diminta(slot: Node2D)
signal upgrade_tower_diminta(tower: Node2D)
signal spawn_prajurit_diminta(tower: Node2D, slot: Node2D)
signal jual_tower_diminta(tower: Node2D, slot: Node2D)
signal menu_ditutup

@export var biaya_firewall: int = 5
@export var biaya_ids: int = 5
@export var biaya_ids_ips: int = 5
@export var biaya_prajurit: int = 2
@export var scene_teks_melayang: PackedScene = preload("res://scenes/ui/TeksMelayang.tscn")

var slot_aktif: Node2D = null
var tower_aktif: Node2D = null
var is_open: bool = false

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

# Referensi Node UI Panel Bangun
@onready var panel_bangun: Control = $PanelBangun
@onready var btn_firewall: Button = get_node_or_null("PanelBangun/HBoxPilihan/TombolFirewall")
@onready var btn_ids: Button = get_node_or_null("PanelBangun/HBoxPilihan/TombolIDS")
@onready var btn_ids_ips: Button = get_node_or_null("PanelBangun/HBoxPilihan/TombolIDS_IPS")
@onready var btn_batal: Button = get_node_or_null("PanelBangun/TombolBatal")
@onready var lbl_harga_fw: Label = get_node_or_null("PanelBangun/HBoxPilihan/TombolFirewall/BadgeHarga/LabelHarga")
@onready var lbl_harga_ids: Label = get_node_or_null("PanelBangun/HBoxPilihan/TombolIDS/BadgeHarga/LabelHarga")
@onready var lbl_harga_ids_ips: Label = get_node_or_null("PanelBangun/HBoxPilihan/TombolIDS_IPS/BadgeHarga/LabelHarga")
@onready var lbl_nama_ids: Label = get_node_or_null("PanelBangun/HBoxPilihan/TombolIDS/LabelNama")
@onready var lbl_nama_ids_ips: Label = get_node_or_null("PanelBangun/HBoxPilihan/TombolIDS_IPS/LabelNama")

# Referensi Node UI Panel Upgrade
@onready var panel_upgrade: Control = $PanelUpgrade
@onready var lbl_judul_tower: Label = get_node_or_null("PanelUpgrade/LabelJudulTower")
@onready var btn_upgrade: Button = get_node_or_null("PanelUpgrade/TombolUpgrade")
@onready var btn_prajurit: Button = get_node_or_null("PanelUpgrade/TombolPrajurit")
@onready var btn_jual: Button = get_node_or_null("PanelUpgrade/HBoxBawah/TombolJual")
@onready var btn_tutup: Button = get_node_or_null("PanelUpgrade/HBoxBawah/TombolTutup")

func _ready() -> void:
	z_index = 35
	hide()
	
	# Sambungkan klik tombol bangun
	if btn_firewall:
		btn_firewall.pressed.connect(_on_btn_firewall_pressed)
	if btn_ids:
		btn_ids.pressed.connect(_on_btn_ids_pressed)
	if btn_ids_ips:
		btn_ids_ips.pressed.connect(_on_btn_ids_ips_pressed)
	if btn_batal:
		btn_batal.pressed.connect(tutup)
		
	# Sambungkan klik tombol aksi tower
	if btn_upgrade:
		btn_upgrade.pressed.connect(_on_btn_upgrade_pressed)
	if btn_prajurit:
		btn_prajurit.pressed.connect(_on_btn_prajurit_pressed)
	if btn_jual:
		btn_jual.pressed.connect(_on_btn_jual_pressed)
	if btn_tutup:
		btn_tutup.pressed.connect(tutup)
		
	if GameState:
		if not GameState.packet_berubah.is_connected(_on_packet_berubah):
			GameState.packet_berubah.connect(_on_packet_berubah)
			
	_perbarui_ketersediaan_tower()

## Menampilkan/menyembunyikan opsi Tower sesuai Level saat ini:
## - Level 1: Hanya Tower Firewall
## - Level 2: Tower Firewall & Tower Antivirus
## - Level 3: Tower Firewall, Tower Antivirus, & Tower IDS / IPS (hanya bisa dibangun di Level 3)
func _perbarui_ketersediaan_tower() -> void:
	var level = GameState.level_saat_ini if GameState else 1
	if btn_ids:
		btn_ids.visible = level >= 2
	if btn_ids_ips:
		btn_ids_ips.visible = level >= 3

func buka_pada_slot(slot: Node2D) -> bool:
	if not slot:
		return false
		
	slot_aktif = slot
	global_position = slot.global_position
	_perbarui_ketersediaan_tower()
	
	# Cari apakah sudah ada tower di slot ini
	tower_aktif = _cari_tower_pada_slot(slot)
	var punya_tower = (tower_aktif != null) or bool(slot.get("terisi")) or bool(slot.get("punya_tower"))
	
	if not punya_tower:
		# Mode 1: Slot Kosong -> 2 Pilihan Tower (Firewall vs Antivirus)
		panel_bangun.visible = true
		panel_upgrade.visible = false
		_perbarui_status_tombol_bangun()
	else:
		# Mode 2: Slot Ada Tower -> Panel Upgrade & Rekrut Prajurit
		panel_bangun.visible = false
		panel_upgrade.visible = true
		_perbarui_tampilan_upgrade()
		
	_jepit_posisi_ke_viewport()
	
	# Animasi pop-up scale halus
	scale = Vector2(0.2, 0.2)
	modulate.a = 0.0
	show()
	is_open = true
	
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate:a", 1.0, 0.14)
	
	return true

func _cari_tower_pada_slot(slot: Node2D) -> Node2D:
	if "tower_terpasang" in slot and is_instance_valid(slot.tower_terpasang):
		return slot.tower_terpasang
		
	var towers_node = get_tree().current_scene.find_child("Towers", true, false)
	if towers_node:
		for t in towers_node.get_children():
			if is_instance_valid(t) and t is Node2D:
				if t.global_position.distance_to(slot.global_position) < 15.0:
					return t
	return null

func _perbarui_status_tombol_bangun() -> void:
	if not GameState:
		return
	var pkt = GameState.data_packet
	if lbl_harga_fw:
		lbl_harga_fw.text = "🪙 %d Packet" % biaya_firewall
		lbl_harga_fw.add_theme_color_override("font_color", Color(1.0, 0.88, 0.25) if pkt >= biaya_firewall else Color(1.0, 0.35, 0.35))
		
	if btn_firewall:
		btn_firewall.modulate = Color.WHITE if pkt >= biaya_firewall else Color(0.8, 0.8, 0.8, 0.7)
		
	# Tower Antivirus TERKUNCI di Level 2 sampai Malware muncul. Di Level 3 langsung terbuka.
	var antivirus_terbuka: bool = GameState.boleh_bangun_antivirus() if GameState.has_method("boleh_bangun_antivirus") else true
	if btn_ids:
		if antivirus_terbuka:
			btn_ids.disabled = false
			btn_ids.modulate = Color.WHITE if pkt >= biaya_ids else Color(0.8, 0.8, 0.8, 0.7)
			if lbl_nama_ids:
				lbl_nama_ids.text = "Antivirus"
			if lbl_harga_ids:
				lbl_harga_ids.text = "🪙 %d Packet" % biaya_ids
				lbl_harga_ids.add_theme_color_override("font_color", Color(1.0, 0.88, 0.25) if pkt >= biaya_ids else Color(1.0, 0.35, 0.35))
		else:
			btn_ids.disabled = true
			btn_ids.modulate = Color(0.55, 0.55, 0.60, 0.70)
			if lbl_nama_ids:
				lbl_nama_ids.text = "🔒 Antivirus"
			if lbl_harga_ids:
				lbl_harga_ids.text = "🔒 Belum Bisa Dibangun"
				lbl_harga_ids.add_theme_color_override("font_color", Color(0.82, 0.82, 0.88))

	# Tower IDS / IPS TERKUNCI di Level 3 sampai Wave 3 (Brute Force & SQL Injection muncul).
	var ids_ips_terbuka: bool = GameState.boleh_bangun_ids_ips() if GameState.has_method("boleh_bangun_ids_ips") else true
	if btn_ids_ips:
		if ids_ips_terbuka:
			btn_ids_ips.disabled = false
			btn_ids_ips.modulate = Color.WHITE if pkt >= biaya_ids_ips else Color(0.8, 0.8, 0.8, 0.7)
			if lbl_nama_ids_ips:
				lbl_nama_ids_ips.text = "IDS / IPS"
			if lbl_harga_ids_ips:
				lbl_harga_ids_ips.text = "🪙 %d Packet" % biaya_ids_ips
				lbl_harga_ids_ips.add_theme_color_override("font_color", Color(1.0, 0.88, 0.25) if pkt >= biaya_ids_ips else Color(1.0, 0.35, 0.35))
		else:
			btn_ids_ips.disabled = true
			btn_ids_ips.modulate = Color(0.55, 0.55, 0.60, 0.70)
			if lbl_nama_ids_ips:
				lbl_nama_ids_ips.text = "🔒 IDS / IPS"
			if lbl_harga_ids_ips:
				lbl_harga_ids_ips.text = "🔒 Terbuka Wave 3"
				lbl_harga_ids_ips.add_theme_color_override("font_color", Color(0.82, 0.82, 0.88))

func _perbarui_tampilan_upgrade() -> void:
	if not tower_aktif or not is_instance_valid(tower_aktif):
		return
		
	if not panel_upgrade:
		panel_upgrade = get_node_or_null("PanelUpgrade")
	if not lbl_judul_tower:
		lbl_judul_tower = get_node_or_null("PanelUpgrade/LabelJudulTower")
	if not btn_upgrade:
		btn_upgrade = get_node_or_null("PanelUpgrade/TombolUpgrade")
	if not btn_prajurit:
		btn_prajurit = get_node_or_null("PanelUpgrade/TombolPrajurit")
	if not btn_jual:
		btn_jual = get_node_or_null("PanelUpgrade/HBoxBawah/TombolJual")
		
	var t_name = tower_aktif.get("tower_name") if "tower_name" in tower_aktif else "Tower"
	var t_lvl = tower_aktif.get("level") if "level" in tower_aktif else 1
	var t_can_up = tower_aktif.has_method("can_upgrade") and tower_aktif.can_upgrade()
	var up_cost = tower_aktif.get_upgrade_cost() if tower_aktif.has_method("get_upgrade_cost") else 5
	var pkt = GameState.data_packet if GameState else 0
	
	if lbl_judul_tower:
		lbl_judul_tower.text = "%s (LEVEL %d)" % [t_name.to_upper(), t_lvl]
		
	if btn_upgrade:
		if t_can_up:
			btn_upgrade.disabled = false
			btn_upgrade.text = "▲ UPGRADE (Lv. %d) [%d Packet]" % [t_lvl + 1, up_cost]
			btn_upgrade.modulate = Color(1.0, 1.0, 1.0) if pkt >= up_cost else Color(1.0, 0.6, 0.6)
		else:
			btn_upgrade.disabled = true
			btn_upgrade.text = "★ MAX (LEVEL %d) ★" % t_lvl
			btn_upgrade.modulate = Color(0.7, 0.7, 0.7, 0.85)
			
	var tipe = tower_aktif.get("tower_type") if "tower_type" in tower_aktif else ""
	var is_ids_ips = (tipe == "IDS_IPS" or tipe == "IDS/IPS")
	
	if is_ids_ips:
		if btn_prajurit:
			btn_prajurit.visible = false
			btn_prajurit.disabled = true
		if panel_upgrade:
			panel_upgrade.offset_top = -68.0
			panel_upgrade.offset_bottom = 68.0
	else:
		if btn_prajurit:
			btn_prajurit.visible = true
		if panel_upgrade:
			panel_upgrade.offset_top = -98.0
			panel_upgrade.offset_bottom = 98.0
			
		if btn_prajurit:
			var is_wizard = (tipe == "IDS" or tipe == "ANTIVIRUS")
			var nama_unit = "WIZARD" if is_wizard else "GUARD"
			var icon_unit = "🧙" if is_wizard else "🛡️"
			
			var jumlah_prajurit = 0
			var can_spawn = true
			if tower_aktif.has_method("get_jumlah_prajurit_hidup"):
				jumlah_prajurit = tower_aktif.get_jumlah_prajurit_hidup()
				can_spawn = tower_aktif.can_spawn_prajurit()
				
			if not can_spawn:
				btn_prajurit.disabled = true
				btn_prajurit.text = "%s %s PENUH (%d/7)" % [icon_unit, nama_unit, jumlah_prajurit]
				btn_prajurit.modulate = Color(0.7, 0.7, 0.7, 0.8)
			else:
				btn_prajurit.disabled = false
				btn_prajurit.text = "%s REKRUT %s (%d/7) [%d Packet]" % [icon_unit, nama_unit, jumlah_prajurit, biaya_prajurit]
				btn_prajurit.modulate = Color(1.0, 1.0, 1.0) if pkt >= biaya_prajurit else Color(1.0, 0.6, 0.6)
			
	if btn_jual:
		var refund = maxi(1, int(round(float(tower_aktif.get("cost")) * 0.5)))
		btn_jual.text = "JUAL (+%d)" % refund

func _on_btn_firewall_pressed() -> void:
	if not is_open or not slot_aktif:
		return
	if GameState and GameState.data_packet >= biaya_firewall:
		GameState.pakai_packet(biaya_firewall)
		bangun_firewall_diminta.emit(slot_aktif)
		tutup()
	else:
		_tampilkan_teks_kurang(biaya_firewall)

func _on_btn_ids_pressed() -> void:
	if not is_open or not slot_aktif:
		return
	if GameState and GameState.data_packet >= biaya_ids:
		GameState.pakai_packet(biaya_ids)
		bangun_ids_diminta.emit(slot_aktif)
		tutup()
	else:
		_tampilkan_teks_kurang(biaya_ids)

func _on_btn_ids_ips_pressed() -> void:
	if not is_open or not slot_aktif:
		return
	if not GameState or GameState.level_saat_ini < 3:
		return
	if not GameState.boleh_bangun_ids_ips():
		return
	if GameState.data_packet >= biaya_ids_ips:
		GameState.pakai_packet(biaya_ids_ips)
		bangun_ids_ips_diminta.emit(slot_aktif)
		tutup()
	else:
		_tampilkan_teks_kurang(biaya_ids_ips)

func _on_btn_upgrade_pressed() -> void:
	if not tower_aktif or not is_instance_valid(tower_aktif):
		return
	if tower_aktif.has_method("upgrade"):
		if tower_aktif.upgrade():
			upgrade_tower_diminta.emit(tower_aktif)
			_perbarui_tampilan_upgrade()
			tutup()
		else:
			var cost = tower_aktif.get_upgrade_cost() if tower_aktif.has_method("get_upgrade_cost") else 20
			_tampilkan_teks_kurang(cost)

func _on_btn_prajurit_pressed() -> void:
	if not tower_aktif or not is_instance_valid(tower_aktif):
		return
	if not GameState:
		return
		
	var tipe = tower_aktif.get("tower_type") if "tower_type" in tower_aktif else ""
	if tipe == "IDS_IPS" or tipe == "IDS/IPS":
		_tampilkan_teks_pesan("Tower IDS/IPS belum memiliki prajurit!", Color(1.0, 0.6, 0.3))
		return

	# Cek batas maksimal 7 prajurit / wizard per tower
	if tower_aktif.has_method("can_spawn_prajurit") and not tower_aktif.can_spawn_prajurit():
		var jlh = tower_aktif.get_jumlah_prajurit_hidup() if tower_aktif.has_method("get_jumlah_prajurit_hidup") else 7
		_tampilkan_teks_pesan("Kapasitas Penuh (%d/7)!" % jlh, Color(1.0, 0.35, 0.35))
		_perbarui_tampilan_upgrade()
		return
		
	if GameState.data_packet >= biaya_prajurit:
		GameState.pakai_packet(biaya_prajurit)
		spawn_prajurit_diminta.emit(tower_aktif, slot_aktif)
		_perbarui_tampilan_upgrade()
	else:
		_tampilkan_teks_kurang(biaya_prajurit)

func _on_btn_jual_pressed() -> void:
	if not tower_aktif or not is_instance_valid(tower_aktif):
		return
		
	var refund = maxi(1, int(round(float(tower_aktif.get("cost")) * 0.5)))
	if GameState and GameState.has_method("tambah_packet"):
		GameState.tambah_packet(refund)
		
	jual_tower_diminta.emit(tower_aktif, slot_aktif)
	
	if slot_aktif:
		slot_aktif.terisi = false
		slot_aktif.punya_tower = false
		if "tower_terpasang" in slot_aktif:
			slot_aktif.tower_terpasang = null
			
	tower_aktif.queue_free()
	tutup()

func _tampilkan_teks_pesan(pesan: String, warna: Color = Color(1.0, 0.35, 0.35)) -> void:
	if scene_teks_melayang and slot_aktif:
		var teks = scene_teks_melayang.instantiate() as Node2D
		teks.global_position = slot_aktif.global_position + Vector2(0, -65)
		get_tree().current_scene.add_child(teks)
		if teks.has_method("set_teks"):
			teks.set_teks(pesan, warna)

func _tampilkan_teks_kurang(biaya: int) -> void:
	if scene_teks_melayang and slot_aktif:
		var teks = scene_teks_melayang.instantiate() as Node2D
		teks.global_position = slot_aktif.global_position + Vector2(0, -65)
		get_tree().current_scene.add_child(teks)
		if teks.has_method("set_teks"):
			teks.set_teks("Data packet kurang (butuh %d)" % biaya)

func _on_packet_berubah(_pkt: int) -> void:
	if is_open:
		if panel_bangun.visible:
			_perbarui_status_tombol_bangun()
		elif panel_upgrade.visible:
			_perbarui_tampilan_upgrade()

func _jepit_posisi_ke_viewport() -> void:
	var margin_layar = 60.0
	var batas_kanan = 1280.0 - margin_layar
	var batas_bawah = 720.0 - margin_layar
	
	if global_position.x < margin_layar + 60.0:
		global_position.x = margin_layar + 60.0
	elif global_position.x > batas_kanan - 60.0:
		global_position.x = batas_kanan - 60.0
		
	if global_position.y < margin_layar + 30.0:
		global_position.y = margin_layar + 30.0
	elif global_position.y > batas_bawah - 30.0:
		global_position.y = batas_bawah - 30.0

func tutup() -> void:
	if not is_open:
		return
	is_open = false
	
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2(0.2, 0.2), 0.10).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "modulate:a", 0.0, 0.10)
	tw.chain().tween_callback(func():
		hide()
		slot_aktif = null
		tower_aktif = null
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
		if mouse_g.distance_to(global_position) > 150.0:
			tutup()
