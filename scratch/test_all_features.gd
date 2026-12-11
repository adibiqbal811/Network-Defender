extends SceneTree

var gs: Node = null

func _init() -> void:
	print("--- MEMULAI PENGUJIAN SEMUA FITUR ---")
	var gs_scene = load("res://scripts/GameState.gd")
	gs = gs_scene.new()
	gs.name = "GameState"
	root.add_child(gs)
	
	var am_scene = load("res://scripts/AudioManager.gd")
	var am = am_scene.new()
	am.name = "AudioManager"
	root.add_child(am)
	
	test_dialog_level3()
	test_level_lock_and_gembok()
	test_victory_screen_navigation()
	test_items_in_level3()
	test_exit_game_buttons()
	print("--- SEMUA PENGUJIAN BERHASIL 100%! ---")
	quit(0)

func test_dialog_level3() -> void:
	print("[TEST 1] Percakapan 3 Tokoh di Level 3...")
	gs.level_saat_ini = 3
	gs.intro_level3_sudah_ditampilkan = false
	
	var scene_dlg = load("res://scenes/layar/DialogBox.tscn")
	assert(scene_dlg != null, "Scene DialogBox harus bisa dimuat!")
	var dlg = scene_dlg.instantiate()
	root.add_child(dlg)
	if not dlg.is_node_ready():
		dlg._ready()
	
	assert(dlg.naskah.size() == 9, "Naskah Level 3 harus berisi 9 baris dialog!")
	assert(dlg.naskah[0]["tokoh"] == "Vansa", "Baris 1 harus tokoh Vansa!")
	assert(dlg.naskah[1]["tokoh"] == "Irsyad", "Baris 2 harus tokoh Irsyad!")
	assert(dlg.naskah[2]["tokoh"] == "Iqbal", "Baris 3 harus tokoh Iqbal!")
	
	# Cek materi musuh baru/terakhir
	var teks_gabungan = ""
	for baris in dlg.naskah:
		teks_gabungan += baris["teks"] + " "
	assert("Brute Force" in teks_gabungan, "Dialog harus membahas Brute Force!")
	assert("SQL Injection" in teks_gabungan, "Dialog harus membahas SQL Injection!")
	assert("Core Mainframe" in teks_gabungan, "Dialog harus membahas Core Mainframe!")
	
	dlg.queue_free()
	print(" -> PASS: Percakapan 3 Tokoh Level 3 valid dan membahas musuh terakhir.")

func test_level_lock_and_gembok() -> void:
	print("[TEST 2] Mekanisme Gembok dan Kunci Level 2 & 3...")
	gs.level_terbuka = 1
	gs.bintang_level = { 1: 0, 2: 0, 3: 0 }
	
	var scene_ls = load("res://scenes/layar/LevelSelect.tscn")
	assert(scene_ls != null, "Scene LevelSelect harus bisa dimuat!")
	var ls = scene_ls.instantiate()
	root.add_child(ls)
	if not ls.is_node_ready():
		ls._ready()
	
	var btn1 = ls.find_child("TombolLevel1", true, false)
	var btn2 = ls.find_child("TombolLevel2", true, false)
	var btn3 = ls.find_child("TombolLevel3", true, false)
	assert(btn1 != null and btn2 != null and btn3 != null, "Ketiga tombol level harus ditemukan!")
	
	var gembok2 = btn2.find_child("OverlayGembok", true, false)
	var gembok3 = btn3.find_child("OverlayGembok", true, false)
	assert(gembok2 != null and gembok3 != null, "Overlay Gembok harus ada pada Level 2 dan 3!")
	
	# Kondisi awal: Level 1 belum selesai -> Level 2 dan 3 TERGEMBOK
	assert(gembok2.visible == true, "Gembok Level 2 harus AKTIF jika Level 1 belum selesai!")
	assert(gembok3.visible == true, "Gembok Level 3 harus AKTIF jika Level 1 belum selesai!")
	
	# Coba klik level 2 saat terkunci
	btn2.emit_signal("pressed")
	var toast = ls.find_child("LabelToast", true, false)
	assert(toast != null and toast.visible == true, "Toast harus muncul saat mengklik level terkunci!")
	assert("TERKUNCI" in toast.text, "Toast harus menyatakan level terkunci!")
	assert(gs.level_saat_ini != 2, "Level saat ini tidak boleh berubah ke level 2 saat terkunci!")
	
	# Simulasi Selesaikan Level 1
	gs.selesaikan_level(1, 5)
	assert(gs.level_terbuka == 2, "Level terbuka sekarang harus 2 setelah menang Level 1!")
	ls._setup_level_cards()
	
	# Level 2 harus TERBUKA (gembok hilang), Level 3 harus TETAP TERGEMBOK
	assert(gembok2.visible == false, "Gembok Level 2 harus HILANG setelah menang Level 1!")
	assert(gembok3.visible == true, "Gembok Level 3 harus TETAP AKTIF sebelum menang Level 2!")
	
	# Coba klik level 3 saat level 2 belum selesai
	btn3.emit_signal("pressed")
	assert("LEVEL 3" in toast.text and "TERKUNCI" in toast.text, "Toast harus menyatakan level 3 terkunci!")
	assert(gs.level_saat_ini != 3, "Level saat ini tidak boleh berubah ke level 3!")
	
	# Simulasi Selesaikan Level 2
	gs.selesaikan_level(2, 5)
	assert(gs.level_terbuka == 3, "Level terbuka sekarang harus 3 setelah menang Level 2!")
	ls._setup_level_cards()
	
	# Level 3 sekarang harus TERBUKA (gembok hilang)
	assert(gembok3.visible == false, "Gembok Level 3 harus HILANG setelah menang Level 2!")
	
	ls.queue_free()
	print(" -> PASS: Mekanisme Gembok Level 2 & 3 bekerja sempurna.")

func test_victory_screen_navigation() -> void:
	print("[TEST 3] Akses Level Lanjutan di VictoryScreen...")
	var scene_vs = load("res://scenes/ui/VictoryScreen.tscn")
	assert(scene_vs != null, "Scene VictoryScreen harus bisa dimuat!")
	var vs = scene_vs.instantiate()
	root.add_child(vs)
	if not vs.is_node_ready():
		vs._ready()
	
	var btn_lanjut: Button = vs.find_child("TombolLevelSelanjutnya", true, false)
	assert(btn_lanjut != null, "Tombol Level Selanjutnya harus ada!")
	
	# Kasus A: Kemenangan Level 1 -> Harus bisa akses ke Level 2
	gs.level_saat_ini = 1
	vs.tampilkan({ "level": 1, "bintang": 3, "nyawa": 5, "packet": 20 })
	assert("LEVEL 2" in btn_lanjut.text, "Tombol harus menawarkan LEVEL 2 SELANJUTNYA!")
	assert(gs.level_terbuka >= 2, "Level 2 harus dipastikan terbuka!")
	
	# Kasus B: Kemenangan Level 2 -> Harus bisa akses ke Level 3
	gs.level_saat_ini = 2
	vs.tampilkan({ "level": 2, "bintang": 3, "nyawa": 5, "packet": 20 })
	assert("LEVEL 3" in btn_lanjut.text, "Tombol harus menawarkan LEVEL 3 SELANJUTNYA!")
	assert(gs.level_terbuka >= 3, "Level 3 harus dipastikan terbuka!")
	
	vs.queue_free()
	print(" -> PASS: VictoryScreen level 1 akses level 2, dan level 2 akses level 3.")

func test_items_in_level3() -> void:
	print("[TEST 4] Item Security Patch & Threat Intel di Level 3...")
	gs.level_saat_ini = 3
	gs.reset()
	
	# Cek Fragmen Intel & Booster di Level 3
	assert(gs.fragmen_intel == 0, "Fragmen intel awal harus 0!")
	gs.tambah_fragmen_intel(3)
	assert(gs.fragmen_intel == 3, "Fragmen intel harus bertambah menjadi 3 di Level 3!")
	
	var sukses_boost = gs.gunakan_booster_intel()
	assert(sukses_boost == true, "Booster intel harus berhasil diaktifkan di Level 3!")
	assert(gs.booster_damage_aktif() == true, "Booster damage harus aktif!")
	assert(gs.fragmen_intel == 0, "Fragmen harus terpakai 3!")
	
	# Cek Security Patch di Level 3
	gs.nyawa = 3
	gs.gunakan_security_patch()
	assert(gs.nyawa == 4, "Security Patch harus memulihkan 1 HP di Level 3!")
	
	gs.nyawa = 5 # Full HP
	var packet_sebelum = gs.data_packet
	gs.gunakan_security_patch()
	assert(gs.data_packet == packet_sebelum + 2, "Security Patch saat full HP harus memberi +2 Packet di Level 3!")
	
	print(" -> PASS: Item Threat Intel dan Security Patch berfungsi penuh di Level 3.")

func test_exit_game_buttons() -> void:
	print("[TEST 5] Tombol Exit Game di Menu...")
	# 1. MainMenu
	var scene_mm = load("res://scenes/layar/MainMenu.tscn")
	assert(scene_mm != null, "Scene MainMenu harus bisa dimuat!")
	var mm = scene_mm.instantiate()
	root.add_child(mm)
	if not mm.is_node_ready():
		mm._ready()
	var btn_exit_mm = mm.find_child("TombolExit", true, false)
	assert(btn_exit_mm != null, "TombolExit harus ada di MainMenu!")
	assert("EXIT" in btn_exit_mm.text.to_upper(), "Teks tombol harus memiliki kata EXIT!")
	mm.queue_free()
	
	# 2. PauseMenu
	var scene_pm = load("res://scenes/ui/PauseMenu.tscn")
	assert(scene_pm != null, "Scene PauseMenu harus bisa dimuat!")
	var pm = scene_pm.instantiate()
	root.add_child(pm)
	if not pm.is_node_ready():
		pm._ready()
	var btn_quit_pm = pm.find_child("TombolQuit", true, false)
	assert(btn_quit_pm != null, "TombolQuit harus ada di PauseMenu!")
	assert("EXIT" in btn_quit_pm.text.to_upper(), "Teks tombol pause harus memiliki kata EXIT!")
	pm.queue_free()
	
	print(" -> PASS: Tombol Exit Game tersedia di Main Menu dan Pause Menu.")
