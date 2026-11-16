@tool
extends SceneTree

func _init() -> void:
	print("=== MEMULAI TEST LENGKAP FASE 1 ===")
	
	# 1. Test HUD
	print("\n--- 1. Verifikasi HUD ---")
	var scene_hud = load("res://scenes/ui/HUD.tscn")
	if not scene_hud:
		printerr("FAIL: Gagal load HUD.tscn")
		quit(1)
		return
	var hud = scene_hud.instantiate()
	root.add_child(hud)
	
	# Pastikan tidak ada border_heart
	var node_border = hud.find_child("Border", true, false)
	if node_border:
		printerr("FAIL: Border masih ditemukan di HUD!")
		quit(1)
		return
	print("OK: HUD bebas dari border!")
	
	var label_nyawa = hud.find_child("LabelNyawa", true, false) as Label
	var label_packet = hud.find_child("LabelPacket", true, false) as Label
	if not label_nyawa or not label_packet:
		printerr("FAIL: LabelNyawa atau LabelPacket tidak ditemukan!")
		quit(1)
		return
	print("OK: Label HUD ditemukan (Nyawa: %s, Packet: %s)" % [label_nyawa.text, label_packet.text])
	
	# 2. Test GameSession & MenuSlot & Prajurit
	print("\n--- 2. Verifikasi GameSession & Alur Pembelian ---")
	var scene_game = load("res://scenes/layar/GameSession.tscn")
	var game = scene_game.instantiate()
	root.add_child(game)
	
	# Tunggu inisialisasi GameState
	var game_state = root.get_node_or_null("GameState")
	if not game_state:
		var gs_script = load("res://scripts/GameState.gd")
		game_state = Node.new()
		game_state.set_script(gs_script)
		game_state.name = "GameState"
		root.add_child(game_state)
		
	game_state.reset()
	# Set packet awal ke 2 (kurang untuk tower dan prajurit)
	game_state.data_packet = 2
	
	var menu_slot = game.find_child("MenuSlot", true, false)
	if not menu_slot:
		printerr("FAIL: MenuSlot tidak ditemukan di GameSession!")
		quit(1)
		return
	print("OK: MenuSlot ditemukan di GameSession.")
	
	var slots = get_nodes_in_group("slot_tower")
	if slots.is_empty():
		printerr("FAIL: Tidak ada slot tower ditemukan!")
		quit(1)
		return
	print("OK: Ditemukan %d slot tower." % slots.size())
	
	# Test Slot 0 (buka menu dengan 2 packet)
	var slot0 = slots[0]
	game._on_slot_diklik(slot0)
	if not menu_slot.is_open:
		printerr("FAIL: MenuSlot tidak terbuka saat slot diklik!")
		quit(1)
		return
	print("OK: MenuSlot berhasil terbuka di slot: %s (pos: %s)" % [slot0.name, slot0.global_position])
	
	# Cek status tombol (harus disable karena packet = 2)
	if menu_slot.tombol_tower.bisa_dipakai:
		printerr("FAIL: Tombol tower harusnya tidak bisa dipakai saat packet=2!")
		quit(1)
		return
	if menu_slot.tombol_prajurit.bisa_dipakai:
		printerr("FAIL: Tombol prajurit harusnya tidak bisa dipakai saat packet=2!")
		quit(1)
		return
	print("OK: Kedua tombol disabled (warna abu-abu) saat packet tidak cukup.")
	
	# Coba klik saat uang kurang -> menu tetap buka, getar
	menu_slot._on_tombol_tower_diklik("Tower", 3)
	if not menu_slot.is_open:
		printerr("FAIL: MenuSlot tidak boleh tertutup jika packet kurang!")
		quit(1)
		return
	print("OK: Menu tetap terbuka dan memunculkan teks kurang saat packet tidak cukup.")
	
	# Tambah packet jadi 3 -> tombol tower harus otomatis aktif
	game_state.tambah_packet(1) # Total 3
	if not menu_slot.tombol_tower.bisa_dipakai:
		printerr("FAIL: Tombol tower harusnya aktif setelah packet = 3!")
		quit(1)
		return
	if menu_slot.tombol_prajurit.bisa_dipakai:
		printerr("FAIL: Tombol prajurit harusnya masih nonaktif saat packet = 3!")
		quit(1)
		return
	print("OK: Tombol tower aktif otomatis saat packet mencapai 3.")
	
	# Beli tower di slot 0
	menu_slot._on_tombol_tower_diklik("Tower", 3)
	if menu_slot.is_open:
		printerr("FAIL: MenuSlot harus tertutup setelah tower dibeli!")
		quit(1)
		return
	if game_state.data_packet != 0:
		printerr("FAIL: Packet harusnya 0 setelah dipakai 3, sekarang: %d" % game_state.data_packet)
		quit(1)
		return
	if not slot0.punya_tower or not slot0.terisi:
		printerr("FAIL: slot0 harusnya ditandai punya_tower dan terisi!")
		quit(1)
		return
	print("OK: Tower berhasil dibangun di slot0, slot ditandai punya_tower=true.")
	
	# Sekarang beri 5 packet dan klik slot0 lagi
	game_state.tambah_packet(5)
	game._on_slot_diklik(slot0)
	if not menu_slot.is_open:
		printerr("FAIL: Menu harus bisa dibuka di slot yang baru punya tower untuk memanggil prajurit!")
		quit(1)
		return
	if menu_slot.tombol_tower.visible:
		printerr("FAIL: Tombol tower tidak boleh muncul jika slot sudah punya tower!")
		quit(1)
		return
	if not menu_slot.tombol_prajurit.visible or not menu_slot.tombol_prajurit.bisa_dipakai:
		printerr("FAIL: Tombol prajurit harus muncul dan aktif!")
		quit(1)
		return
	print("OK: Menu hanya menampilkan tombol Prajurit pada slot yang sudah ada tower.")
	
	# Beli prajurit
	menu_slot._on_tombol_prajurit_diklik("Prajurit", 5)
	if menu_slot.is_open:
		printerr("FAIL: MenuSlot harus tertutup setelah prajurit dipanggil!")
		quit(1)
		return
	if not slot0.punya_prajurit:
		printerr("FAIL: slot0 harusnya ditandai punya_prajurit=true!")
		quit(1)
		return
	print("OK: Prajurit berhasil dipanggil, slot ditandai punya_prajurit=true.")
	
	# Coba klik slot0 lagi (sekarang punya tower DAN prajurit)
	game._on_slot_diklik(slot0)
	if menu_slot.is_open:
		printerr("FAIL: Menu tidak boleh terbuka pada slot yang sudah memiliki tower dan prajurit!")
		quit(1)
		return
	print("OK: Slot yang sudah penuh (tower + prajurit) tidak membuka menu saat di-tap.")
	
	# Verifikasi Prajurit di dalam game
	var prajurit_list = get_nodes_in_group("prajurit")
	if prajurit_list.is_empty():
		printerr("FAIL: Prajurit tidak ditemukan di tree!")
		quit(1)
		return
	var p = prajurit_list[0]
	print("OK: Prajurit berada di posisi awal: %s, menuju titik jaga: %s" % [p.global_position, p.titik_jaga])
	
	# Simulasikan gerakan prajurit selama 1.0 detik (delta = 0.1 x 10)
	for i in range(15):
		p._process(0.1)
	print("OK: Posisi prajurit setelah berjalan: %s (status: %d)" % [p.global_position, p.status])
	if p.status != p.Status.DIAM:
		printerr("FAIL: Prajurit harusnya sudah sampai titik jaga dan berstatus DIAM!")
		quit(1)
		return
	if p.sprite.animation != "idle":
		printerr("FAIL: Animasi prajurit harusnya 'idle' setelah sampai!")
		quit(1)
		return
	print("OK: Prajurit telah berdiri di titik jaga dengan animasi idle.")
	
	# Test posisi tombol di slot atas layar (y < 140)
	# Cari slot dengan y < 140
	var slot_atas: Node2D = null
	for s in slots:
		if s.global_position.y < 140.0 and s != slot0:
			slot_atas = s
			break
	if slot_atas:
		game._on_slot_diklik(slot_atas)
		var btn_t_pos = menu_slot.tombol_tower.position
		print("OK: Slot atas (%s pos=%s) -> posisi Y tombol tower: %.1f" % [slot_atas.name, slot_atas.global_position, btn_t_pos.y])
		if btn_t_pos.y < 0:
			printerr("FAIL: Untuk slot dekat atas layar, tombol harus diletakkan di bawah (Y > 0)!")
			quit(1)
			return
		print("OK: Tombol otomatis bergeser ke bawah bantalan saat dekat tepi atas layar.")
		menu_slot.tutup()
	
	print("\n=== SEMUA TEST FASE 1 BERHASIL 100% ===")
	quit(0)
