extends SceneTree

const DIR_ASSETS = "res://assets/Tilemap-tower/TAILS/PNG/tail_3/"
const SCALE_UNIFORM = 90.0 / 171.0 # 0.52631578947 (~0.5263)
const TILE_PX = 256.0
const TILE_SCALED = TILE_PX * SCALE_UNIFORM # ~134.736842

func _init():
	print("=== MEMPERBAIKI DAN MEMBANGUN ULANG MAP LEVEL 1 (DENGAN VARIASI & DENSITAS SEIMBANG) ===")
	buat_folder()
	bangun_katalog_tile()
	bangun_slot_tower()
	bangun_pintu_internet()
	bangun_pintu_server()
	bangun_jalur_musuh()
	bangun_map_level1()
	bangun_game_session()
	update_project_settings()
	print("=== SEMUA SCENE BERHASIL DIPERBARUI ===")
	quit()

func buat_folder():
	var dirs = [
		"res://scenes/layar",
		"res://scenes/map",
		"res://scenes/objek",
		"res://scenes/ui",
		"res://scripts/tools"
	]
	for d in dirs:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))

func simpan_scene(root_node: Node, path: String):
	var packed = PackedScene.new()
	var err = packed.pack(root_node)
	if err != OK:
		printerr("Gagal pack scene: ", path, " err: ", err)
		return
	err = ResourceSaver.save(packed, path)
	if err != OK:
		printerr("Gagal save scene: ", path, " err: ", err)
		return
	print("Tersimpan: ", path)

# 1. KatalogTile.tscn
func bangun_katalog_tile():
	var root = Node2D.new()
	root.name = "KatalogTile"
	
	var bg = ColorRect.new()
	bg.name = "LatarBelakang"
	bg.size = Vector2(1280, 720)
	bg.color = Color(0.1, 0.12, 0.16, 1.0)
	root.add_child(bg)
	bg.owner = root
	
	var judul = Label.new()
	judul.name = "Judul"
	judul.text = "KATALOG TILE: tail_3 (1.png - 52.png, semua 256x256 piksel)"
	judul.position = Vector2(30, 10)
	judul.add_theme_font_size_override("font_size", 16)
	judul.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
	root.add_child(judul)
	judul.owner = root
	
	var grid_node = Node2D.new()
	grid_node.name = "GridPotongan"
	grid_node.position = Vector2(40, 45)
	root.add_child(grid_node)
	grid_node.owner = root
	
	var cols = 10
	var cell_w = 120.0
	var cell_h = 105.0
	var tile_scale = 0.35
	
	for i in range(1, 53):
		var idx = i - 1
		var c = idx % cols
		var r = idx / cols
		var pos_x = c * cell_w
		var pos_y = r * cell_h
		
		var item_node = Node2D.new()
		item_node.name = "Tile_%02d" % i
		item_node.position = Vector2(pos_x, pos_y)
		grid_node.add_child(item_node)
		item_node.owner = root
		
		var sel_bg = ColorRect.new()
		sel_bg.name = "Kotak"
		sel_bg.size = Vector2(112, 98)
		sel_bg.color = Color(0.15, 0.18, 0.23, 0.9)
		item_node.add_child(sel_bg)
		sel_bg.owner = root
		
		var spr = Sprite2D.new()
		spr.name = "Sprite"
		spr.texture = load(DIR_ASSETS + "%d.png" % i)
		spr.scale = Vector2(tile_scale, tile_scale)
		spr.position = Vector2(56, 46)
		item_node.add_child(spr)
		spr.owner = root
		
		var lbl = Label.new()
		lbl.name = "Label"
		lbl.text = "%d (256x256)" % i
		lbl.position = Vector2(0, 80)
		lbl.size = Vector2(112, 18)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 10)
		lbl.add_theme_color_override("font_color", Color(0.8, 0.85, 0.9))
		item_node.add_child(lbl)
		lbl.owner = root

	simpan_scene(root, "res://scenes/map/KatalogTile.tscn")

# 2. SlotTower.tscn
func bangun_slot_tower():
	var root = Node2D.new()
	root.name = "SlotTower"
	root.add_to_group("slot_tower", true)
	
	var spr = Sprite2D.new()
	spr.name = "Bantalan"
	spr.texture = load(DIR_ASSETS + "14.png")
	spr.scale = Vector2(SCALE_UNIFORM, SCALE_UNIFORM)
	root.add_child(spr)
	spr.owner = root
	
	var titik = Marker2D.new()
	titik.name = "Titik"
	titik.position = Vector2.ZERO
	root.add_child(titik)
	titik.owner = root
	
	simpan_scene(root, "res://scenes/objek/SlotTower.tscn")

# 3. PintuInternet.tscn
func bangun_pintu_internet():
	var root = Node2D.new()
	root.name = "PintuInternet"
	
	var box = PanelContainer.new()
	box.name = "KotakLabel"
	box.position = Vector2(-40, -14)
	box.size = Vector2(80, 28)
	
	var lbl = Label.new()
	lbl.name = "Label"
	lbl.text = "Internet"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color(0.2, 0.85, 1.0))
	box.add_child(lbl)
	root.add_child(box)
	box.owner = root
	lbl.owner = root
	
	var titik = Marker2D.new()
	titik.name = "TitikSpawn"
	titik.position = Vector2.ZERO
	root.add_child(titik)
	titik.owner = root
	
	simpan_scene(root, "res://scenes/objek/PintuInternet.tscn")

# 4. PintuServer.tscn
func bangun_pintu_server():
	var root = Node2D.new()
	root.name = "PintuServer"
	
	var rect = ColorRect.new()
	rect.name = "Placeholder"
	rect.size = Vector2(64, 64)
	rect.position = Vector2(-32, -32)
	rect.color = Color(0.0, 0.55, 0.65, 0.85)
	root.add_child(rect)
	rect.owner = root
	
	var lbl = Label.new()
	lbl.name = "Label"
	lbl.text = "Server"
	lbl.position = Vector2(-32, -12)
	lbl.size = Vector2(64, 24)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	root.add_child(lbl)
	lbl.owner = root
	
	var titik = Marker2D.new()
	titik.name = "TitikTarget"
	titik.position = Vector2.ZERO
	root.add_child(titik)
	titik.owner = root
	
	simpan_scene(root, "res://scenes/objek/PintuServer.tscn")

# 5. JalurMusuh.tscn
func bangun_jalur_musuh():
	var root = Path2D.new()
	root.name = "JalurMusuh"
	
	var curve = Curve2D.new()
	curve.add_point(Vector2(0, 150))
	curve.add_point(Vector2(973, 150), Vector2.ZERO, Vector2(37, 0))
	curve.add_point(Vector2(1040, 217), Vector2(0, -37), Vector2.ZERO)
	curve.add_point(Vector2(1040, 273), Vector2.ZERO, Vector2(0, 37))
	curve.add_point(Vector2(973, 340), Vector2(37, 0), Vector2.ZERO)
	curve.add_point(Vector2(307, 340), Vector2.ZERO, Vector2(-37, 0))
	curve.add_point(Vector2(240, 407), Vector2(0, -37), Vector2.ZERO)
	curve.add_point(Vector2(240, 463), Vector2.ZERO, Vector2(0, 37))
	curve.add_point(Vector2(307, 530), Vector2(-37, 0), Vector2.ZERO)
	curve.add_point(Vector2(1280, 530))
	
	root.curve = curve
	
	var line = Line2D.new()
	line.name = "GarisDebug"
	line.width = 2.5
	line.default_color = Color(1.0, 0.25, 0.25, 0.65)
	line.points = curve.get_baked_points()
	root.add_child(line)
	line.owner = root
	
	simpan_scene(root, "res://scenes/map/JalurMusuh.tscn")

# 6. Map_Level1.tscn
func bangun_map_level1():
	var root = Node2D.new()
	root.name = "Map"
	
	# --- 1. Tanah Dasar ---
	var tanah = Node2D.new()
	tanah.name = "Tanah"
	root.add_child(tanah)
	tanah.owner = root
	
	var tile_tex_13 = load(DIR_ASSETS + "13.png")
	var step_g = TILE_SCALED
	var cols = int(ceil(1280.0 / step_g)) + 1
	var rows = int(ceil(720.0 / step_g)) + 1
	var ground_container = Node2D.new()
	ground_container.name = "UbinDasar"
	tanah.add_child(ground_container)
	ground_container.owner = root
	
	for ry in range(rows):
		for rx in range(cols):
			var spr = Sprite2D.new()
			spr.name = "G_%d_%d" % [ry, rx]
			spr.texture = tile_tex_13
			spr.scale = Vector2(SCALE_UNIFORM, SCALE_UNIFORM)
			spr.position = Vector2(rx * step_g + step_g * 0.5, ry * step_g + step_g * 0.5)
			ground_container.add_child(spr)
			spr.owner = root
			
	var variasi_tanah = Node2D.new()
	variasi_tanah.name = "VariasiTanah"
	tanah.add_child(variasi_tanah)
	variasi_tanah.owner = root
	
	var tex_47 = load(DIR_ASSETS + "47.png")
	var tex_27 = load(DIR_ASSETS + "27.png")
	var retakan_pos = [Vector2(450, 230), Vector2(850, 440), Vector2(1080, 80), Vector2(620, 600)]
	for i in range(retakan_pos.size()):
		var spr = Sprite2D.new()
		spr.name = "RetakanEs_%02d" % (i + 1)
		spr.texture = tex_47
		spr.scale = Vector2(SCALE_UNIFORM, SCALE_UNIFORM)
		spr.position = retakan_pos[i]
		spr.modulate = Color(1.0, 1.0, 1.0, 0.8)
		variasi_tanah.add_child(spr)
		spr.owner = root
		
	var gundukan_pos = [
		Vector2(200, 95), Vector2(380, 75), Vector2(610, 245), Vector2(820, 245),
		Vector2(470, 435), Vector2(1060, 610), Vector2(150, 600), Vector2(750, 615)
	]
	for i in range(gundukan_pos.size()):
		var spr = Sprite2D.new()
		spr.name = "GundukanSalju_%02d" % (i + 1)
		spr.texture = tex_27
		spr.scale = Vector2(SCALE_UNIFORM, SCALE_UNIFORM)
		spr.position = gundukan_pos[i]
		variasi_tanah.add_child(spr)
		spr.owner = root

	# --- 2. Jalan ---
	var jalan = Node2D.new()
	jalan.name = "Jalan"
	root.add_child(jalan)
	jalan.owner = root
	
	var tex_1 = load(DIR_ASSETS + "1.png")
	var tex_2 = load(DIR_ASSETS + "2.png")
	var tex_3 = load(DIR_ASSETS + "3.png")
	var tex_4 = load(DIR_ASSETS + "4.png")
	var tex_5 = load(DIR_ASSETS + "5.png")
	var tex_6 = load(DIR_ASSETS + "6.png")
	
	var c1_pos = Vector2(1040, 150)
	var c2_pos = Vector2(1040, 340)
	var c3_pos = Vector2(240, 340)
	var c4_pos = Vector2(240, 530)
	
	var v_gap = (c2_pos.y - c1_pos.y) - TILE_SCALED
	var v_tex_h = v_gap / SCALE_UNIFORM + 4.0
	
	var v_road_1 = Sprite2D.new()
	v_road_1.name = "JalanVertikal_1"
	v_road_1.texture = tex_5
	v_road_1.region_enabled = true
	v_road_1.region_rect = Rect2(0, 0, 256, v_tex_h)
	v_road_1.scale = Vector2(SCALE_UNIFORM, SCALE_UNIFORM)
	v_road_1.position = Vector2(1040, (c1_pos.y + c2_pos.y) / 2.0)
	jalan.add_child(v_road_1)
	v_road_1.owner = root
	
	var v_road_2 = Sprite2D.new()
	v_road_2.name = "JalanVertikal_2"
	v_road_2.texture = tex_5
	v_road_2.region_enabled = true
	v_road_2.region_rect = Rect2(0, 0, 256, v_tex_h)
	v_road_2.scale = Vector2(SCALE_UNIFORM, SCALE_UNIFORM)
	v_road_2.position = Vector2(240, (c3_pos.y + c4_pos.y) / 2.0)
	jalan.add_child(v_road_2)
	v_road_2.owner = root
	
	var h_container = Node2D.new()
	h_container.name = "JalanHorizontal"
	jalan.add_child(h_container)
	h_container.owner = root
	
	var step_h = TILE_SCALED - 1.0
	
	# Lajur 1: dari x=0 ke C1
	var h1_idx = 1
	var cur_x = c1_pos.x - TILE_SCALED
	while cur_x > -TILE_SCALED:
		var spr = Sprite2D.new()
		spr.name = "Lajur1_%02d" % h1_idx
		spr.texture = tex_6
		spr.scale = Vector2(SCALE_UNIFORM, SCALE_UNIFORM)
		spr.position = Vector2(cur_x, 150)
		h_container.add_child(spr)
		spr.owner = root
		cur_x -= step_h
		h1_idx += 1
		
	# Lajur 2: dari C2 ke C3
	var h2_idx = 1
	cur_x = c2_pos.x - TILE_SCALED
	while cur_x > c3_pos.x + TILE_SCALED * 0.5:
		var spr = Sprite2D.new()
		spr.name = "Lajur2_%02d" % h2_idx
		spr.texture = tex_6
		spr.scale = Vector2(SCALE_UNIFORM, SCALE_UNIFORM)
		spr.position = Vector2(cur_x, 340)
		h_container.add_child(spr)
		spr.owner = root
		cur_x -= step_h
		h2_idx += 1
	var spr_c3_conn = Sprite2D.new()
	spr_c3_conn.name = "Lajur2_SambunganC3"
	spr_c3_conn.texture = tex_6
	spr_c3_conn.scale = Vector2(SCALE_UNIFORM, SCALE_UNIFORM)
	spr_c3_conn.position = Vector2(c3_pos.x + TILE_SCALED, 340)
	h_container.add_child(spr_c3_conn)
	spr_c3_conn.owner = root
	
	# Lajur 3: dari C4 ke x=1280
	var h3_idx = 1
	cur_x = c4_pos.x + TILE_SCALED
	while cur_x < 1280.0 + TILE_SCALED:
		var spr = Sprite2D.new()
		spr.name = "Lajur3_%02d" % h3_idx
		spr.texture = tex_6
		spr.scale = Vector2(SCALE_UNIFORM, SCALE_UNIFORM)
		spr.position = Vector2(cur_x, 530)
		h_container.add_child(spr)
		spr.owner = root
		cur_x += step_h
		h3_idx += 1
		
	var belokan_container = Node2D.new()
	belokan_container.name = "Belokan"
	jalan.add_child(belokan_container)
	belokan_container.owner = root
	
	var corners = [
		{"name": "Belokan_C1", "tex": tex_2, "pos": c1_pos},
		{"name": "Belokan_C2", "tex": tex_4, "pos": c2_pos},
		{"name": "Belokan_C3", "tex": tex_1, "pos": c3_pos},
		{"name": "Belokan_C4", "tex": tex_3, "pos": c4_pos}
	]
	for c in corners:
		var spr = Sprite2D.new()
		spr.name = c.name
		spr.texture = c.tex
		spr.scale = Vector2(SCALE_UNIFORM, SCALE_UNIFORM)
		spr.position = c.pos
		belokan_container.add_child(spr)
		spr.owner = root

	# --- 3. Dekorasi (y_sort_enabled = true) ---
	var deko = Node2D.new()
	deko.name = "Dekorasi"
	deko.y_sort_enabled = true
	root.add_child(deko)
	deko.owner = root
	
	var tambah_deko = func(parent_node: Node, tile_num: int, pos: Vector2, sc_mod: float = 1.0, flip: bool = false, nama: String = ""):
		var spr = Sprite2D.new()
		spr.name = nama if nama != "" else ("Deko_%d" % tile_num)
		spr.texture = load(DIR_ASSETS + "%d.png" % tile_num)
		var s = SCALE_UNIFORM * sc_mod
		spr.scale = Vector2(s, s)
		spr.flip_h = flip
		spr.position = pos
		parent_node.add_child(spr)
		spr.owner = root
		return spr

	# A. Objek Fokus Utama
	# 1. Kolam Beku (Tile 40 di kiri, Tile 41 di kanan, flat edge bertemu di x=580)
	var kolam_node = Node2D.new()
	kolam_node.name = "KolamBeku"
	kolam_node.position = Vector2(580, 52)
	deko.add_child(kolam_node)
	kolam_node.owner = root
	var half_tile = TILE_SCALED * 0.5
	tambah_deko.call(kolam_node, 40, Vector2(-half_tile, 0), 1.0, false, "KolamKiri_40")
	tambah_deko.call(kolam_node, 41, Vector2(half_tile, 0), 1.0, false, "KolamKanan_41")
	
	# 2. Terowongan Batu (45) - 100% UTUH
	tambah_deko.call(deko, 45, Vector2(60, 95), 1.0, false, "TerowonganInternet")
	
	# 3. Reruntuhan Batu (46) - 100% UTUH
	tambah_deko.call(deko, 46, Vector2(1180, 475), 1.0, false, "ReruntuhanServer")
	
	# 4. Bebatuan & Lingkungan - SEMUA 100% UTUH
	var bebatuan = Node2D.new()
	bebatuan.name = "Bebatuan"
	deko.add_child(bebatuan)
	bebatuan.owner = root
	tambah_deko.call(bebatuan, 30, Vector2(1110, 65), 1.05, false, "BatuBesarAtas")
	tambah_deko.call(bebatuan, 31, Vector2(85, 235), 0.95, false, "BatuSedangKiri")
	tambah_deko.call(bebatuan, 31, Vector2(75, 650), 1.0, false, "BatuBawahKiri")
	tambah_deko.call(bebatuan, 30, Vector2(1220, 650), 1.0, false, "BatuBesarBawahKanan")
	tambah_deko.call(bebatuan, 31, Vector2(490, 665), 0.9, false, "BatuSedangBawahTengah")
	tambah_deko.call(bebatuan, 18, Vector2(1185, 365), 0.95, false, "NisanKubur")
	tambah_deko.call(bebatuan, 28, Vector2(1120, 455), 0.9, false, "Kerikil_01")
	tambah_deko.call(bebatuan, 29, Vector2(500, 595), 0.9, false, "Kerikil_02")
	tambah_deko.call(bebatuan, 28, Vector2(250, 75), 0.85, false, "Kerikil_03")
	tambah_deko.call(bebatuan, 29, Vector2(920, 75), 0.85, false, "Kerikil_04")

	# B. REKONSTRUKSI HUTAN TEPI (DENGAN VARIASI TINGGI, BENTUK, FLIP, DAN CELAH NATURAL)
	# Menggunakan hanya potongan UTUH (15, 16, 17, 19).
	# Densitas dikurangi menjadi ~35 pohon di atas, ~35 di bawah, ~10 di kiri, ~12 di kanan
	# Pohon terkelompok (cluster) alami dengan variasi skala 0.88 - 1.15.
	
	var slot_positions = [
		Vector2(330, 245), Vector2(520, 245), Vector2(710, 245), Vector2(900, 245),
		Vector2(380, 435), Vector2(570, 435), Vector2(760, 435), Vector2(950, 435),
		Vector2(1150, 245), Vector2(1150, 435), Vector2(130, 245), Vector2(130, 435)
	]
	
	var is_safe_tree_pos = func(pos: Vector2) -> bool:
		# Pintu Masuk Kiri
		if pos.x < 120 and pos.y >= 85 and pos.y <= 215: return false
		# Pintu Keluar Kanan
		if pos.x > 1160 and pos.y >= 465 and pos.y <= 595: return false
			
		# Jarak aman ke badan jalan
		if pos.x >= -60 and pos.x <= 1085 and abs(pos.y - 150) < 72.0: return false
		if pos.x >= 195 and pos.x <= 1085 and abs(pos.y - 340) < 72.0: return false
		if pos.x >= 195 and pos.x <= 1340 and abs(pos.y - 530) < 72.0: return false
		if pos.y >= 150 and pos.y <= 340 and abs(pos.x - 1040) < 72.0: return false
		if pos.y >= 340 and pos.y <= 530 and abs(pos.x - 240) < 72.0: return false
		
		# Jarak ke slot tower (minimal 70 px)
		for s in slot_positions:
			if pos.distance_to(s) < 70.0:
				return false
				
		# Kolam beku (580, 52): jangan di atas air kolam
		if pos.x >= 490 and pos.x <= 670 and pos.y > -5:
			return false
			
		# Terowongan batu (60, 95)
		if pos.x >= 20 and pos.x <= 100 and pos.y >= 65 and pos.y <= 130:
			return false
			
		return true

	# 1. Hutan Atas (Tepi Atas: y <= 75)
	# Dikelompokkan dalam rumpun-rumpun indah dengan variasi pohon tinggi (15), sedang (17), kecil (19), dan pohon berbatu (16)
	var hutan_atas = Node2D.new()
	hutan_atas.name = "HutanAtas"
	deko.add_child(hutan_atas)
	hutan_atas.owner = root
	
	# Daftar koordinat dan variasi pohon atas (dirancang manual untuk estetika & ritme alami)
	var pohon_atas_list = [
		# Kluster 1: Kiri Atas (x: 100..220)
		{"t": 15, "p": Vector2(110, 10), "s": 1.05, "f": false},
		{"t": 17, "p": Vector2(145, 38), "s": 0.95, "f": true},
		{"t": 19, "p": Vector2(175, 48), "s": 0.90, "f": false},
		{"t": 15, "p": Vector2(205, 15), "s": 1.00, "f": true},
		
		# Kluster 2: Sebelum Kolam (x: 260..450)
		{"t": 17, "p": Vector2(270, 20), "s": 1.00, "f": false},
		{"t": 16, "p": Vector2(305, 42), "s": 1.00, "f": true},
		{"t": 15, "p": Vector2(340, 10), "s": 1.10, "f": false},
		{"t": 19, "p": Vector2(375, 50), "s": 0.88, "f": true},
		{"t": 17, "p": Vector2(410, 25), "s": 0.95, "f": false},
		{"t": 15, "p": Vector2(445, 12), "s": 1.05, "f": true},
		
		# Latar Belakang Kolam (pohon jauh di belakang y < 0)
		{"t": 17, "p": Vector2(510, -20), "s": 0.95, "f": false},
		{"t": 15, "p": Vector2(560, -25), "s": 1.00, "f": true},
		{"t": 17, "p": Vector2(610, -25), "s": 0.95, "f": false},
		{"t": 19, "p": Vector2(655, -20), "s": 0.90, "f": true},
		
		# Kluster 3: Kanan Kolam (x: 700..880)
		{"t": 15, "p": Vector2(715, 15), "s": 1.05, "f": false},
		{"t": 17, "p": Vector2(750, 40), "s": 0.95, "f": true},
		{"t": 19, "p": Vector2(785, 52), "s": 0.88, "f": false},
		{"t": 16, "p": Vector2(815, 35), "s": 1.00, "f": true},
		{"t": 15, "p": Vector2(850, 10), "s": 1.10, "f": false},
		{"t": 17, "p": Vector2(885, 30), "s": 0.95, "f": true},
		
		# Kluster 4: Menuju Sudut Kanan Atas (x: 930..1080)
		{"t": 15, "p": Vector2(940, 12), "s": 1.05, "f": false},
		{"t": 19, "p": Vector2(975, 45), "s": 0.90, "f": true},
		{"t": 17, "p": Vector2(1010, 20), "s": 0.98, "f": false},
		{"t": 15, "p": Vector2(1050, 10), "s": 1.05, "f": true},
		
		# Kluster 5: Sudut Kanan Atas di atas belokan C1 (x: 1140..1280)
		{"t": 17, "p": Vector2(1150, 25), "s": 0.95, "f": false},
		{"t": 15, "p": Vector2(1190, 8), "s": 1.12, "f": true},
		{"t": 19, "p": Vector2(1225, 40), "s": 0.90, "f": false},
		{"t": 17, "p": Vector2(1260, 15), "s": 1.00, "f": true}
	]
	
	for i in range(pohon_atas_list.size()):
		var it = pohon_atas_list[i]
		if is_safe_tree_pos.call(it.p):
			tambah_deko.call(hutan_atas, it.t, it.p, it.s, it.f, "PohonAtas_%02d" % (i + 1))

	# 2. Hutan Bawah (Tepi Bawah: y >= 640)
	# Dikelompokkan bergelombang dengan ritme puncak pohon tinggi dan sedang, diselingi pohon kecil
	var hutan_bawah = Node2D.new()
	hutan_bawah.name = "HutanBawah"
	deko.add_child(hutan_bawah)
	hutan_bawah.owner = root
	
	var pohon_bawah_list = [
		# Kluster 1: Kiri Bawah dekat batu (x: 110..260)
		{"t": 15, "p": Vector2(120, 695), "s": 1.05, "f": false},
		{"t": 17, "p": Vector2(155, 670), "s": 0.95, "f": true},
		{"t": 19, "p": Vector2(190, 660), "s": 0.90, "f": false},
		{"t": 16, "p": Vector2(225, 680), "s": 1.00, "f": true},
		{"t": 15, "p": Vector2(260, 700), "s": 1.08, "f": false},
		
		# Kluster 2: Bawah Tengah Kiri (x: 320..460)
		{"t": 17, "p": Vector2(330, 675), "s": 0.98, "f": true},
		{"t": 19, "p": Vector2(365, 665), "s": 0.88, "f": false},
		{"t": 15, "p": Vector2(400, 695), "s": 1.10, "f": true},
		{"t": 17, "p": Vector2(435, 670), "s": 0.95, "f": false},
		
		# Kluster 3: Bawah Tengah (x: 540..680)
		{"t": 15, "p": Vector2(550, 700), "s": 1.05, "f": false},
		{"t": 19, "p": Vector2(585, 660), "s": 0.92, "f": true},
		{"t": 17, "p": Vector2(620, 675), "s": 1.00, "f": false},
		{"t": 16, "p": Vector2(655, 685), "s": 0.95, "f": true},
		{"t": 15, "p": Vector2(690, 705), "s": 1.08, "f": false},
		
		# Kluster 4: Bawah Tengah Kanan (x: 760..910)
		{"t": 17, "p": Vector2(770, 670), "s": 0.95, "f": true},
		{"t": 19, "p": Vector2(805, 660), "s": 0.90, "f": false},
		{"t": 15, "p": Vector2(840, 695), "s": 1.12, "f": true},
		{"t": 17, "p": Vector2(875, 675), "s": 0.98, "f": false},
		{"t": 15, "p": Vector2(910, 700), "s": 1.05, "f": true},
		
		# Kluster 5: Kanan Bawah dekat boulder (x: 970..1180)
		{"t": 19, "p": Vector2(980, 665), "s": 0.90, "f": false},
		{"t": 17, "p": Vector2(1015, 675), "s": 0.95, "f": true},
		{"t": 15, "p": Vector2(1050, 695), "s": 1.08, "f": false},
		{"t": 16, "p": Vector2(1085, 680), "s": 1.00, "f": true},
		{"t": 17, "p": Vector2(1120, 670), "s": 0.95, "f": false},
		{"t": 15, "p": Vector2(1155, 705), "s": 1.10, "f": true}
	]
	
	for i in range(pohon_bawah_list.size()):
		var it = pohon_bawah_list[i]
		if is_safe_tree_pos.call(it.p):
			tambah_deko.call(hutan_bawah, it.t, it.p, it.s, it.f, "PohonBawah_%02d" % (i + 1))

	# 3. Hutan Kiri (Tepi Kiri: x <= 50)
	var hutan_kiri = Node2D.new()
	hutan_kiri.name = "HutanKiri"
	deko.add_child(hutan_kiri)
	hutan_kiri.owner = root
	
	var pohon_kiri_list = [
		# Di atas jalan masuk (y: -10..75)
		{"t": 15, "p": Vector2(15, 5), "s": 1.08, "f": false},
		{"t": 17, "p": Vector2(30, 45), "s": 0.95, "f": true},
		# Di bawah jalan masuk (y: 220..630)
		{"t": 17, "p": Vector2(25, 235), "s": 0.95, "f": false},
		{"t": 15, "p": Vector2(15, 290), "s": 1.05, "f": true},
		{"t": 19, "p": Vector2(35, 345), "s": 0.90, "f": false},
		{"t": 17, "p": Vector2(20, 400), "s": 0.98, "f": true},
		{"t": 15, "p": Vector2(15, 455), "s": 1.08, "f": false},
		{"t": 19, "p": Vector2(35, 510), "s": 0.90, "f": true},
		{"t": 17, "p": Vector2(20, 565), "s": 0.95, "f": false},
		{"t": 15, "p": Vector2(15, 620), "s": 1.05, "f": true}
	]
	for i in range(pohon_kiri_list.size()):
		var it = pohon_kiri_list[i]
		if is_safe_tree_pos.call(it.p):
			tambah_deko.call(hutan_kiri, it.t, it.p, it.s, it.f, "PohonKiri_%02d" % (i + 1))

	# 4. Hutan Kanan (Tepi Kanan: x >= 1235)
	var hutan_kanan = Node2D.new()
	hutan_kanan.name = "HutanKanan"
	deko.add_child(hutan_kanan)
	hutan_kanan.owner = root
	
	var pohon_kanan_list = [
		# Di atas jalan keluar (y: -10..460)
		{"t": 15, "p": Vector2(1265, 10), "s": 1.08, "f": false},
		{"t": 17, "p": Vector2(1250, 70), "s": 0.95, "f": true},
		{"t": 15, "p": Vector2(1265, 130), "s": 1.05, "f": false},
		{"t": 19, "p": Vector2(1245, 185), "s": 0.88, "f": true},
		{"t": 17, "p": Vector2(1255, 240), "s": 0.98, "f": false},
		{"t": 15, "p": Vector2(1265, 300), "s": 1.08, "f": true},
		{"t": 16, "p": Vector2(1245, 360), "s": 0.95, "f": false},
		{"t": 17, "p": Vector2(1255, 420), "s": 0.95, "f": true},
		# Di bawah jalan keluar (y: 600..720)
		{"t": 17, "p": Vector2(1255, 615), "s": 0.95, "f": false},
		{"t": 15, "p": Vector2(1265, 680), "s": 1.10, "f": true}
	]
	for i in range(pohon_kanan_list.size()):
		var it = pohon_kanan_list[i]
		if is_safe_tree_pos.call(it.p):
			tambah_deko.call(hutan_kanan, it.t, it.p, it.s, it.f, "PohonKanan_%02d" % (i + 1))

	# 5. Pohon Pedalaman (6 pohon terpilih yang ditempatkan secara indah di area lapang)
	var pohon_dalam = Node2D.new()
	pohon_dalam.name = "PohonPedalaman"
	deko.add_child(pohon_dalam)
	pohon_dalam.owner = root
	var dalam_pos = [
		{"t": 17, "p": Vector2(740, 52), "s": 0.95, "f": true},
		{"t": 19, "p": Vector2(1135, 145), "s": 0.90, "f": false},
		{"t": 19, "p": Vector2(1065, 435), "s": 0.88, "f": true},
		{"t": 16, "p": Vector2(1225, 240), "s": 0.95, "f": false},
		{"t": 17, "p": Vector2(45, 340), "s": 0.95, "f": true},
		{"t": 19, "p": Vector2(40, 440), "s": 0.88, "f": false}
	]
	for i in range(dalam_pos.size()):
		var item = dalam_pos[i]
		tambah_deko.call(pohon_dalam, item.t, item.p, item.s, item.f, "PohonDalam_%02d" % (i + 1))

	# --- 4. Sub-scene Instances ---
	var sc_jalur = load("res://scenes/map/JalurMusuh.tscn")
	var inst_jalur = sc_jalur.instantiate()
	inst_jalur.name = "JalurMusuh"
	root.add_child(inst_jalur)
	inst_jalur.owner = root
	
	var sc_pintu_in = load("res://scenes/objek/PintuInternet.tscn")
	var inst_pintu_in = sc_pintu_in.instantiate()
	inst_pintu_in.name = "PintuInternet"
	inst_pintu_in.position = Vector2(0, 150)
	root.add_child(inst_pintu_in)
	inst_pintu_in.owner = root
	
	var sc_pintu_srv = load("res://scenes/objek/PintuServer.tscn")
	var inst_pintu_srv = sc_pintu_srv.instantiate()
	inst_pintu_srv.name = "PintuServer"
	inst_pintu_srv.position = Vector2(1230, 530)
	root.add_child(inst_pintu_srv)
	inst_pintu_srv.owner = root
	
	var sc_slot = load("res://scenes/objek/SlotTower.tscn")
	var slots_node = Node2D.new()
	slots_node.name = "DaftarSlotTower"
	root.add_child(slots_node)
	slots_node.owner = root
	
	for i in range(slot_positions.size()):
		var inst_slot = sc_slot.instantiate()
		inst_slot.name = "Slot_%02d" % (i + 1)
		inst_slot.position = slot_positions[i]
		slots_node.add_child(inst_slot)
		inst_slot.owner = root

	simpan_scene(root, "res://scenes/map/Map_Level1.tscn")

# 7. GameSession.tscn
func bangun_game_session():
	var root = Node2D.new()
	root.name = "GameSession"
	
	var sc_map = load("res://scenes/map/Map_Level1.tscn")
	var inst_map = sc_map.instantiate()
	inst_map.name = "Map_Level1"
	root.add_child(inst_map)
	inst_map.owner = root
	
	simpan_scene(root, "res://scenes/layar/GameSession.tscn")

func update_project_settings():
	ProjectSettings.set_setting("application/run/main_scene", "res://scenes/layar/GameSession.tscn")
	ProjectSettings.set_setting("display/window/size/viewport_width", 1280)
	ProjectSettings.set_setting("display/window/size/viewport_height", 720)
	ProjectSettings.set_setting("display/window/stretch/mode", "canvas_items")
	ProjectSettings.set_setting("display/window/stretch/aspect", "keep")
	ProjectSettings.set_setting("input_devices/pointing/emulate_touch_from_mouse", true)
	ProjectSettings.set_setting("rendering/renderer/rendering_method", "gl_compatibility")
	ProjectSettings.set_setting("rendering/renderer/rendering_method.mobile", "gl_compatibility")
	var err = ProjectSettings.save()
	if err == OK:
		print("Project Settings berhasil diperbarui & disimpan.")
	else:
		printerr("Gagal menyimpan Project Settings: ", err)
