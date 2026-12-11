extends CanvasLayer

## Script Pengontrol Percakapan Awal (Briefing Dialog) — Network Defender
## Menampilkan percakapan antara 3 tokoh: Vansa, Irsyad, dan Iqbal sebelum pertempuran.
## Mendukung efek typewriter, avatar tokoh, kontrol keyboard (Spasi/Enter, ESC), dan tombol Lewati.

signal dialog_selesai

@onready var avatar_rect: TextureRect = find_child("AvatarTokoh", true, false)
@onready var label_nama: Label = find_child("LabelNamaTokoh", true, false)
@onready var label_role: Label = find_child("LabelRoleTokoh", true, false)
@onready var text_dialog: RichTextLabel = find_child("TextDialog", true, false)
@onready var btn_lanjut: Button = find_child("TombolLanjut", true, false)
@onready var btn_lewati: Button = find_child("TombolLewati", true, false)
@onready var label_indikator: Label = find_child("LabelIndikator", true, false)

# Aset avatar 3 tokoh
var tex_vansa: Texture2D = null
var tex_irsyad: Texture2D = null
var tex_iqbal: Texture2D = null

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

# Naskah Percakapan Level 1 (9 Baris)
var naskah_level1: Array[Dictionary] = [
	{
		"tokoh": "Vansa",
		"role": "Network Security Lead",
		"warna": Color(0.9, 0.2, 0.8, 1.0), # Magenta cyberpunk
		"avatar": "vansa",
		"teks": "Peringatan sistem! Sensor perimeter mendeteksi aktivitas transmisi anomali di Gateway Jaringan."
	},
	{
		"tokoh": "Irsyad",
		"role": "Tactical Defense Commander",
		"warna": Color(0.2, 0.9, 0.5, 1.0), # Emerald hijau taktis
		"avatar": "irsyad",
		"teks": "Pola apa ini? Serangan probe biasa, atau ada pihak yang sedang mengincar Server Sentral kita?"
	},
	{
		"tokoh": "Iqbal",
		"role": "System & Infrastructure Architect",
		"warna": Color(0.1, 0.8, 1.0, 1.0), # Electric cyan
		"avatar": "iqbal",
		"teks": "Log lalu lintas menunjukkan banjir paket data berbahaya beruntun... Ini adalah invasi terorganisir!"
	},
	{
		"tokoh": "Vansa",
		"role": "Network Security Lead",
		"warna": Color(0.9, 0.2, 0.8, 1.0),
		"avatar": "vansa",
		"teks": "Target utama mereka adalah Server Sentral. Jika pertahanan runtuh, seluruh data institusi akan hancur!"
	},
	{
		"tokoh": "Irsyad",
		"role": "Tactical Defense Commander",
		"warna": Color(0.2, 0.9, 0.5, 1.0),
		"avatar": "irsyad",
		"teks": "Tenang, benteng kita belum tertembus. Pasukan Cyber Guard dan persenjataan pertahanan sudah siaga penuh."
	},
	{
		"tokoh": "Iqbal",
		"role": "System & Infrastructure Architect",
		"warna": Color(0.1, 0.8, 1.0, 1.0),
		"avatar": "iqbal",
		"teks": "Aku sudah menyiapkan menara proteksi Firewall untuk menyaring paket jahat di sepanjang rute transmisi."
	},
	{
		"tokoh": "Vansa",
		"role": "Network Security Lead",
		"warna": Color(0.9, 0.2, 0.8, 1.0),
		"avatar": "vansa",
		"teks": "Bagus. Gelombang paket musuh pertama mulai terdeteksi melintasi batas luar arena. Bersiaplah!"
	},
	{
		"tokoh": "Irsyad",
		"role": "Tactical Defense Commander",
		"warna": Color(0.2, 0.9, 0.5, 1.0),
		"avatar": "irsyad",
		"teks": "Semua personel, siapkan senjata di pos masing-masing! Jangan biarkan ada satu pun celah keamanan!"
	},
	{
		"tokoh": "Iqbal",
		"role": "System & Infrastructure Architect",
		"warna": Color(0.1, 0.8, 1.0, 1.0),
		"avatar": "iqbal",
		"teks": "Komandan, akses protokol pertahanan diserahkan kepadamu. Amankan Server Sentral sekarang juga!"
	}
]

# Naskah Percakapan Level 2 (9 Baris)
# Server kembali diserang dengan jenis serangan baru: Malware & Ransomware.
var naskah_level2: Array[Dictionary] = [
	{
		"tokoh": "Vansa",
		"role": "Network Security Lead",
		"warna": Color(0.9, 0.2, 0.8, 1.0), # Magenta cyberpunk
		"avatar": "vansa",
		"teks": "Peringatan baru! Sensor perimeter kembali mendeteksi gelombang transmisi asing di rute Zero-Day Outpost. Server Sentral kita diserang lagi!"
	},
	{
		"tokoh": "Irsyad",
		"role": "Tactical Defense Commander",
		"warna": Color(0.2, 0.9, 0.5, 1.0), # Emerald hijau taktis
		"avatar": "irsyad",
		"teks": "Mereka berani menyerang lagi? Setelah gagal sebelumnya, apa yang mereka bawa kali ini?"
	},
	{
		"tokoh": "Iqbal",
		"role": "System & Infrastructure Architect",
		"warna": Color(0.1, 0.8, 1.0, 1.0), # Electric cyan
		"avatar": "iqbal",
		"teks": "Pola serangan ini berbeda dari sebelumnya. Ada muatan kode yang memperbanyak dirinya sendiri... itu Malware. Sebagian lagi mengunci berkas dengan enkripsi — Ransomware."
	},
	{
		"tokoh": "Vansa",
		"role": "Network Security Lead",
		"warna": Color(0.9, 0.2, 0.8, 1.0),
		"avatar": "vansa",
		"teks": "Malware menyebar dan merusak sistem, sementara Ransomware menyandera data kita. Keduanya jauh lebih berbahaya daripada Phishing maupun DDoS!"
	},
	{
		"tokoh": "Irsyad",
		"role": "Tactical Defense Commander",
		"warna": Color(0.2, 0.9, 0.5, 1.0),
		"avatar": "irsyad",
		"teks": "Firewall kita saja tidak akan cukup menghadapi mereka. Kita butuh pertahanan yang mampu mendeteksi dan menetralkan keduanya."
	},
	{
		"tokoh": "Iqbal",
		"role": "System & Infrastructure Architect",
		"warna": Color(0.1, 0.8, 1.0, 1.0),
		"avatar": "iqbal",
		"teks": "Aku sudah menyiapkan menara pertahanan baru: Antivirus. Ia mendeteksi dan melumpuhkan Malware serta Ransomware sebelum menyentuh Server Sentral."
	},
	{
		"tokoh": "Vansa",
		"role": "Network Security Lead",
		"warna": Color(0.9, 0.2, 0.8, 1.0),
		"avatar": "vansa",
		"teks": "Awasi juga serpihan data yang mereka jatuhkan — Fragmen Intel dan Security Patch. Kumpulkan, lalu ubah semuanya menjadi kekuatan pendukung kita!"
	},
	{
		"tokoh": "Iqbal",
		"role": "System & Infrastructure Architect",
		"warna": Color(0.1, 0.8, 1.0, 1.0),
		"avatar": "iqbal",
		"teks": "Rute Zero-Day Outpost sudah dimuat. Bangun pertahanan di sepanjang jalur baru, dan pertahankan Server Sentral sekali lagi!"
	},
	{
		"tokoh": "Irsyad",
		"role": "Tactical Defense Commander",
		"warna": Color(0.2, 0.9, 0.5, 1.0),
		"avatar": "irsyad",
		"teks": "Seluruh unit, siaga penuh! Jangan biarkan satu pun ancaman menembus benteng kita!"
	}
]

# Naskah Percakapan Level 3 (9 Baris)
# Musuh baru/terakhir: Brute Force & SQL Injection yang menyerang Core Mainframe.
var naskah_level3: Array[Dictionary] = [
	{
		"tokoh": "Vansa",
		"role": "Network Security Lead",
		"warna": Color(0.9, 0.2, 0.8, 1.0), # Magenta cyberpunk
		"avatar": "vansa",
		"teks": "PERINGATAN KRITIS! Musuh telah menembus pertahanan luar dan kini memasuki inti sistem: Core Mainframe!"
	},
	{
		"tokoh": "Irsyad",
		"role": "Tactical Defense Commander",
		"warna": Color(0.2, 0.9, 0.5, 1.0), # Emerald hijau taktis
		"avatar": "irsyad",
		"teks": "Ini pertempuran terakhir kita. Apa ancaman terbesar yang sedang bergerak mendekati database pusat?"
	},
	{
		"tokoh": "Iqbal",
		"role": "System & Infrastructure Architect",
		"warna": Color(0.1, 0.8, 1.0, 1.0), # Electric cyan
		"avatar": "iqbal",
		"teks": "Sensor mendeteksi anomali ekstrem. Penyerang meluncurkan kombinasi Brute Force berkekuatan masif dan injeksi database — SQL Injection!"
	},
	{
		"tokoh": "Vansa",
		"role": "Network Security Lead",
		"warna": Color(0.9, 0.2, 0.8, 1.0),
		"avatar": "vansa",
		"teks": "Brute Force menghujani gerbang otentikasi tanpa henti, sedangkan SQL Injection memanipulasi kueri untuk menguras seluruh isi database!"
	},
	{
		"tokoh": "Irsyad",
		"role": "Tactical Defense Commander",
		"warna": Color(0.2, 0.9, 0.5, 1.0),
		"avatar": "irsyad",
		"teks": "Firewall dan Antivirus saja tidak akan cukup menahan kombinasi serangan brutal dan manipulatif ini di dua jalur utama!"
	},
	{
		"tokoh": "Iqbal",
		"role": "System & Infrastructure Architect",
		"warna": Color(0.1, 0.8, 1.0, 1.0),
		"avatar": "iqbal",
		"teks": "Tenang, aku telah merancang lini pertahanan pamungkas: Tower IDS / IPS. Menara ini melakukan Deep Packet Inspection dan memberikan 2x damage ke Brute Force dan SQL Injection!"
	},
	{
		"tokoh": "Vansa",
		"role": "Network Security Lead",
		"warna": Color(0.9, 0.2, 0.8, 1.0),
		"avatar": "vansa",
		"teks": "Kumpulkan juga Fragmen Intel dan Security Patch yang dijatuhkan musuh untuk mengaktifkan Booster Damage dan memulihkan integritas sistem!"
	},
	{
		"tokoh": "Irsyad",
		"role": "Tactical Defense Commander",
		"warna": Color(0.2, 0.9, 0.5, 1.0),
		"avatar": "irsyad",
		"teks": "Ingat, Tower IDS / IPS belum memiliki prajurit lapangan, jadi maksimalkan penempatan menara dan segera lakukan upgrade level!"
	},
	{
		"tokoh": "Iqbal",
		"role": "System & Infrastructure Architect",
		"warna": Color(0.1, 0.8, 1.0, 1.0),
		"avatar": "iqbal",
		"teks": "Komandan, seluruh masa depan jaringan kini ada di tanganmu. Hadapi gelombang terakhir dan amankan Core Mainframe sekarang juga!"
	}
]

# Naskah aktif (dipilih sesuai Level di _ready)
var naskah: Array[Dictionary] = []

var indeks_dialog: int = 0
var sedang_mengetik: bool = false
var tween_ketik: Tween = null
var teks_target_lengkap: String = ""

func _ready() -> void:
	# Muat avatar
	tex_vansa = _muat_tekstur("res://assets/tokoh/vansa.png")
	tex_irsyad = _muat_tekstur("res://assets/tokoh/irsyad.png")
	tex_iqbal = _muat_tekstur("res://assets/tokoh/iqbal.png")
	
	if btn_lanjut:
		btn_lanjut.pressed.connect(_on_lanjut_pressed)
	if btn_lewati:
		btn_lewati.pressed.connect(_selesaikan_dialog)
	
	# Pilih naskah sesuai level aktif (Level 1, 2, atau 3)
	var level_aktif: int = 1
	if GameState and "level_saat_ini" in GameState:
		level_aktif = int(GameState.level_saat_ini)
	match level_aktif:
		1:
			naskah = naskah_level1
		2:
			naskah = naskah_level2
		3:
			naskah = naskah_level3
		_:
			naskah = naskah_level3 if level_aktif >= 3 else naskah_level1
		
	indeks_dialog = 0
	_tampilkan_baris(indeks_dialog)

func _muat_tekstur(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var res = load(path)
		if res is Texture2D:
			return res
	if FileAccess.file_exists(path):
		var img = Image.load_from_file(path)
		if img:
			return ImageTexture.create_from_image(img)
	var path_jpg = path.replace(".png", ".jpg")
	if FileAccess.file_exists(path_jpg):
		var img = Image.load_from_file(path_jpg)
		if img:
			return ImageTexture.create_from_image(img)
	return null

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_on_lanjut_pressed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		_selesaikan_dialog()
		get_viewport().set_input_as_handled()

func _on_lanjut_pressed() -> void:
	if sedang_mengetik:
		# Jika sedang typewriter, langsung selesaikan teks baris saat ini
		if tween_ketik and tween_ketik.is_valid():
			tween_ketik.kill()
		if text_dialog:
			text_dialog.visible_characters = -1
		sedang_mengetik = false
	else:
		# Pindah ke baris berikutnya
		indeks_dialog += 1
		if indeks_dialog < naskah.size():
			_tampilkan_baris(indeks_dialog)
		else:
			_selesaikan_dialog()

func _tampilkan_baris(idx: int) -> void:
	if idx < 0 or idx >= naskah.size():
		_selesaikan_dialog()
		return
		
	var data = naskah[idx]
	
	# Update nama dan role
	if label_nama:
		label_nama.text = data["tokoh"]
		label_nama.add_theme_color_override("font_color", data["warna"])
	if label_role:
		label_role.text = data["role"]
		
	# Update avatar
	if avatar_rect:
		var tex: Texture2D = null
		match data["avatar"]:
			"vansa": tex = tex_vansa
			"irsyad": tex = tex_irsyad
			"iqbal": tex = tex_iqbal
		avatar_rect.texture = tex
		
	# Update teks dengan efek typewriter
	teks_target_lengkap = data["teks"]
	if text_dialog:
		text_dialog.text = teks_target_lengkap
		text_dialog.visible_characters = 0
		
		var durasi: float = clampf(float(teks_target_lengkap.length()) * 0.022, 0.4, 1.4)
		sedang_mengetik = true
		
		if tween_ketik and tween_ketik.is_valid():
			tween_ketik.kill()
		tween_ketik = create_tween()
		tween_ketik.tween_property(text_dialog, "visible_characters", teks_target_lengkap.length(), durasi)
		tween_ketik.tween_callback(func(): sedang_mengetik = false)
		
	# Update label indikator halaman (misal: "1 / 9")
	if label_indikator:
		label_indikator.text = "%d / %d" % [idx + 1, naskah.size()]

func _selesaikan_dialog() -> void:
	if tween_ketik and tween_ketik.is_valid():
		tween_ketik.kill()
		
	dialog_selesai.emit()
	
	# Jika DialogBox berada di dalam GameSession (sebagai overlay/child), cukup tutup dirinya
	if get_parent() != null and get_tree().current_scene != self:
		queue_free()
	else:
		# Fallback jika dijalankan sebagai scene standalone
		var scene_game = "res://scenes/layar/GameSession.tscn"
		if ResourceLoader.exists(scene_game):
			get_tree().change_scene_to_file(scene_game)
		else:
			queue_free()
