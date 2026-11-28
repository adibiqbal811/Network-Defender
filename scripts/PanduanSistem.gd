extends CanvasLayer

## PanduanSistem: Ensiklopedia & Panduan Taktis Keamanan Jaringan
## Memperkenalkan seluruh unit:
## 1. Tower Pertahanan (Tower Firewall)
## 2. Pasukan Siber (Cyber Guard Prajurit)
## 3. Ancaman Siber (Phishing & DDoS Flood)
## Bekerja dalam process_mode = PROCESS_MODE_ALWAYS agar dapat dioperasikan saat pause.

signal panduan_selesai

@onready var label_kategori: Label = find_child("LabelKategori", true, false)
@onready var label_judul: Label = find_child("TitleLabel", true, false)
@onready var sprite_preview: TextureRect = find_child("UnitSprite", true, false)
@onready var label_nama_unit: Label = find_child("UnitNameLabel", true, false)
@onready var label_caption: Label = find_child("VisualCaption", true, false)
@onready var text_deskripsi: RichTextLabel = find_child("DescriptionText", true, false)
@onready var stats_container: VBoxContainer = find_child("StatsContainer", true, false)
@onready var label_progres: Label = find_child("ProgressLabel", true, false)

@onready var btn_tab_tower: Button = find_child("TabTower", true, false)
@onready var btn_tab_pasukan: Button = find_child("TabPasukan", true, false)
@onready var btn_tab_musuh: Button = find_child("TabMusuh", true, false)

@onready var btn_sebelumnya: Button = find_child("PrevButton", true, false)
@onready var btn_lanjut: Button = find_child("NextButton", true, false)
@onready var btn_lewati: Button = find_child("SkipButton", true, false)

var indeks_sekarang: int = 0
var daftar_entitas: Array[Dictionary] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 95
	
	_siapkan_data_entitas()
	
	if btn_lanjut:
		btn_lanjut.pressed.connect(_on_next_pressed)
	if btn_sebelumnya:
		btn_sebelumnya.pressed.connect(_on_prev_pressed)
	if btn_lewati:
		btn_lewati.pressed.connect(_selesaikan_panduan)
		
	if btn_tab_tower:
		btn_tab_tower.pressed.connect(func(): _lompat_ke_kategori("TOWER"))
	if btn_tab_pasukan:
		btn_tab_pasukan.pressed.connect(func(): _lompat_ke_kategori("PASUKAN"))
	if btn_tab_musuh:
		btn_tab_musuh.pressed.connect(func(): _lompat_ke_kategori("MUSUH"))
		
	indeks_sekarang = 0
	_tampilkan_entitas(indeks_sekarang)
	
	call_deferred("_setup_focus")

func _setup_focus() -> void:
	if btn_lanjut and is_instance_valid(btn_lanjut):
		btn_lanjut.grab_focus()

func _siapkan_data_entitas() -> void:
	daftar_entitas.clear()
	
	# 1. TOWER FIREWALL
	var tex_fw = _muat_tekstur_atlas("res://assets/tower-baru/PNG/3.png", Rect2(0, 0, 160, 160))
	if not tex_fw:
		tex_fw = _muat_tekstur("res://assets/tower-baru/PNG/3.png")
	daftar_entitas.append({
		"kategori": "TOWER PERTAHANAN",
		"warna_kategori": Color(0.1, 0.9, 1.0),
		"nama": "Tower Firewall",
		"caption": "Tembok Api Digital & Penyaring Lalu Lintas",
		"tekstur": tex_fw,
		"deskripsi": "Firewall adalah tembok api (firewall) digital — garis pertahanan pertama sebuah jaringan. Tugasnya memeriksa setiap paket data yang masuk dan keluar berdasarkan aturan penyaringan (rule), lalu menolak lalu lintas mencurigakan sebelum menyentuh server inti.\n\nDi sini, Tower Firewall memancarkan tembakan laser berfrekuensi tinggi untuk memusnahkan paket anomali. Ia mengamankan jaringan dari dua serangan sekaligus: memblokir paket [b]Phishing[/b] yang menyamar sebagai lalu lintas resmi, dan meredam banjir paket [b]DDoS[/b] agar bandwidth server tidak habis.\n\n[color=#38d9a9][b]Kunci Taktis: Pasang di dekat titik masuk musuh untuk mencicil gelombang awal.[/b][/color]",
		"stats": [
			{"k": "Tipe Unit", "v": "Menara Keamanan Perimeter"},
			{"k": "Ketahanan (HP)", "v": "500 HP (Lv 1) / 1350 HP (Lv 3)"},
			{"k": "Biaya Bangun", "v": "5 Data Packet"},
			{"k": "Damage Tembak", "v": "30 Damage (Single Target · ×2 vs Phishing/DDoS)"},
			{"k": "Jarak Jangkauan", "v": "160 px (Lv 1) s/d 250 px (Lv 3)"},
			{"k": "Kecepatan Tembak", "v": "0.85 detik / tembakan"},
			{"k": "Tingkat Upgrade", "v": "Lv 2 (20 Packet) / Lv 3 (40 Packet)"},
			{"k": "Kapasitas Pasukan", "v": "Maksimal 7 Cyber Guard per Tower"}
		]
	})
	
	# 2. PRAJURIT (CYBER GUARD)
	var tex_soldier = _muat_tekstur_atlas("res://assets/prajurit-tower/ninja/Ninja_Monk/Idle.png", Rect2(0, 0, 96, 96))
	daftar_entitas.append({
		"kategori": "PASUKAN SIBER",
		"warna_kategori": Color(0.2, 1.0, 0.5),
		"nama": "Cyber Guard (Prajurit)",
		"caption": "Unit Tempur Darat Penjaga Jalur",
		"tekstur": tex_soldier,
		"deskripsi": "Pasukan keamanan lini darat yang siaga di sepanjang rute transmisi kabel jaringan.\n\nBertugas menghentikan pergerakan musuh secara fisik (Melee), menebas dengan pedang siber, dan dilengkapi protokol darurat pemulihan diri.\n\n[color=#4ade80][b]Kemampuan Khusus: Otomatis hidup kembali (Auto-Respawn) setelah 10 detik jika gugur.[/b][/color]",
		"stats": [
			{"k": "Tipe Petarung", "v": "Melee Defender (Jarak Kontak)"},
			{"k": "Biaya Rekrut", "v": "2 Data Packet"},
			{"k": "Kesehatan (HP)", "v": "150 HP"},
			{"k": "Damage Tebasan", "v": "30 Damage (Melee Fisik)"},
			{"k": "Jarak Serang", "v": "160 px (Setara Tower Lv 1)"},
			{"k": "Radius Patroli", "v": "190 px (Setara Tower Lv 2)"},
			{"k": "Kecepatan Gerak", "v": "95 px/s"},
			{"k": "Pemulihan Diri", "v": "Auto-Respawn 10s"}
		]
	})
	
	# 3. MUSUH PHISHING
	var tex_phish = _muat_tekstur_atlas("res://assets/musuh/skeleton/Skeleton_Archer/Shot_1.png", Rect2(0, 0, 128, 128))
	daftar_entitas.append({
		"kategori": "ANCAMAN SIBER",
		"warna_kategori": Color(1.0, 0.35, 0.35),
		"nama": "Phishing Attack",
		"caption": "Rekayasa Sosial & Pencurian Kredensial",
		"tekstur": tex_phish,
		"deskripsi": "Phishing adalah serangan rekayasa sosial (social engineering): penyerang menyamar sebagai pihak tepercaya — lewat surel, tautan, atau situs palsu — untuk mengelabui pengguna agar menyerahkan data rahasia seperti kata sandi atau nomor kartu kredit.\n\nDi sini, paket Phishing meniru lalu lintas resmi agar lolos verifikasi. Ia bergerak sangat lincah menuju server inti dan menembakkan panah kode eksploitasi dari kejauhan.\n\n[color=#f87171][b]Metode Konter: Hadang lajunya dengan Cyber Guard, lalu musnahkan memakai tembakan Tower Firewall yang menyaring paket mencurigakan.[/b][/color]",
		"stats": [
			{"k": "Tipe Ancaman", "v": "Ranged Infiltrator (Penyusup Cepat)"},
			{"k": "Kesehatan (HP)", "v": "Base 100 · W1:150 / W5:350"},
			{"k": "Damage Tebasan", "v": "W1: 10, W2: 15, W3: 20, W4: 25, W5: 30"},
			{"k": "Kecepatan Lari", "v": "38 px/s (Lincah Sedang)"},
			{"k": "Hadiah Bounty", "v": "+3 Data Packet"},
			{"k": "Dampak Server", "v": "-1 Ketahanan Jaringan"},
			{"k": "Bentuk Serangan", "v": "Panah Kode Phishing"},
			{"k": "Muncul Di", "v": "Mulai Wave 1"}
		]
	})
	
	# 4. MUSUH DDOS FLOOD
	var tex_ddos = _muat_tekstur_atlas("res://assets/musuh/skeleton/Skeleton_Warrior/Idle.png", Rect2(0, 0, 128, 128))
	daftar_entitas.append({
		"kategori": "ANCAMAN SIBER",
		"warna_kategori": Color(1.0, 0.35, 0.35),
		"nama": "DDoS Flood Attack",
		"caption": "Banjir Lalu Lintas & Beban Kapasitas Server",
		"tekstur": tex_ddos,
		"deskripsi": "DDoS (Distributed Denial of Service) adalah serangan yang membanjiri server dengan lalu lintas palsu dalam jumlah raksasa dari banyak sumber sekaligus, sehingga sumber daya dan bandwidth habis dan layanan resmi tak dapat diakses.\n\nBerbadan tebal, banjir paket ini menyerbu jalur pertahanan secara beruntun untuk melumpuhkan kapasitas server.\n\n[color=#f87171][b]Metode Konter: Redam gerombolan dengan tembakan beruntun Tower Firewall yang menyaring dan membuang paket banjir.[/b][/color]",
		"stats": [
			{"k": "Tipe Ancaman", "v": "Heavy Swarm (Banjir Massal)"},
			{"k": "Kesehatan (HP)", "v": "Base 100 · W1:150 / W5:350"},
			{"k": "Damage Tebasan", "v": "W2: 10, W3: 20, W4: 30, W5: 40"},
			{"k": "Kecepatan Lari", "v": "25 px/s (Lambat Stabil)"},
			{"k": "Hadiah Bounty", "v": "+3 Data Packet"},
			{"k": "Dampak Server", "v": "-1 Ketahanan Jaringan"},
			{"k": "Karakteristik", "v": "Gerombolan Beruntun"},
			{"k": "Muncul Di", "v": "Mulai Wave 2"}
		]
	})

func _muat_tekstur(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var res = load(path)
		if res is Texture2D:
			return res
	return null

func _muat_tekstur_atlas(path: String, region: Rect2) -> AtlasTexture:
	if ResourceLoader.exists(path):
		var sheet = load(path) as Texture2D
		if sheet:
			var at = AtlasTexture.new()
			at.atlas = sheet
			at.region = region
			return at
	return null

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_on_next_pressed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		_selesaikan_panduan()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left"):
		_on_prev_pressed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		_on_next_pressed()
		get_viewport().set_input_as_handled()

func _on_next_pressed() -> void:
	if indeks_sekarang < daftar_entitas.size() - 1:
		indeks_sekarang += 1
		_tampilkan_entitas(indeks_sekarang)
	else:
		_selesaikan_panduan()

func _on_prev_pressed() -> void:
	if indeks_sekarang > 0:
		indeks_sekarang -= 1
		_tampilkan_entitas(indeks_sekarang)

func _lompat_ke_kategori(kat: String) -> void:
	match kat:
		"TOWER":
			indeks_sekarang = 0
		"PASUKAN":
			indeks_sekarang = 1
		"MUSUH":
			indeks_sekarang = 2
	_tampilkan_entitas(indeks_sekarang)

func _tampilkan_entitas(idx: int) -> void:
	if idx < 0 or idx >= daftar_entitas.size():
		return
		
	var data = daftar_entitas[idx]
	
	if label_kategori:
		label_kategori.text = "● " + data["kategori"]
		label_kategori.add_theme_color_override("font_color", data["warna_kategori"])
		
	if label_judul:
		label_judul.text = "PANDUAN SISTEM: " + data["nama"].to_upper()
		
	if label_nama_unit:
		label_nama_unit.text = data["nama"]
		
	if label_caption:
		label_caption.text = data["caption"]
		
	if sprite_preview:
		sprite_preview.texture = data["tekstur"]
		
	if text_deskripsi:
		text_deskripsi.text = data["deskripsi"]
		# Reset scroll ke atas agar teks baru dimulai dari awal
		text_deskripsi.scroll_to_line(0)
		
	# Update statistik kartu
	_update_stats(data["stats"])
	
	# Update label indikator dan tombol navigasi
	if label_progres:
		label_progres.text = "%d / %d" % [idx + 1, daftar_entitas.size()]
		
	if btn_sebelumnya:
		btn_sebelumnya.visible = (idx > 0)
		
	if btn_lanjut:
		if idx == daftar_entitas.size() - 1:
			btn_lanjut.text = "MULAI PERTAHANAN ⚔️"
		else:
			btn_lanjut.text = "LANJUT ▶"
			
	# Highlight tombol tab kategori yang aktif
	_update_highlight_tab(data["kategori"])

func _update_stats(stats_list: Array) -> void:
	if not stats_container:
		return
		
	for c in stats_container.get_children():
		c.queue_free()
		
	for st in stats_list:
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		
		var l_kunci = Label.new()
		l_kunci.text = st["k"] + ":"
		l_kunci.custom_minimum_size.x = 135
		l_kunci.add_theme_font_size_override("font_size", 12)
		l_kunci.add_theme_color_override("font_color", Color(0.65, 0.8, 0.95, 0.85))
		
		var l_nilai = Label.new()
		l_nilai.text = st["v"]
		l_nilai.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l_nilai.add_theme_font_size_override("font_size", 12)
		l_nilai.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.95))
		
		hbox.add_child(l_kunci)
		hbox.add_child(l_nilai)
		stats_container.add_child(hbox)

func _update_highlight_tab(kat: String) -> void:
	if btn_tab_tower:
		btn_tab_tower.modulate = Color(1.2, 1.2, 1.2) if kat == "TOWER PERTAHANAN" else Color(0.65, 0.65, 0.65)
	if btn_tab_pasukan:
		btn_tab_pasukan.modulate = Color(1.2, 1.2, 1.2) if kat == "PASUKAN SIBER" else Color(0.65, 0.65, 0.65)
	if btn_tab_musuh:
		btn_tab_musuh.modulate = Color(1.2, 1.2, 1.2) if kat == "ANCAMAN SIBER" else Color(0.65, 0.65, 0.65)

func _selesaikan_panduan() -> void:
	panduan_selesai.emit()
	queue_free()
