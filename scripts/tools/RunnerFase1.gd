extends Node

func _ready() -> void:
	print("\n=== MENJALANKAN TEST INTERAKTIF FASE 1 ===")
	call_deferred("_mulai_pengujian")

func _mulai_pengujian() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	
	var game = get_parent()
	var game_state = get_node("/root/GameState")
	if not game_state:
		printerr("FAIL: GameState tidak ditemukan!")
		get_tree().quit(1)
		return
		
	var slots = get_tree().get_nodes_in_group("slot_tower")
	if slots.is_empty():
		printerr("FAIL: Slot tower tidak ditemukan!")
		get_tree().quit(1)
		return
	print("OK: Ditemukan %d slot tower." % slots.size())
	
	var menu_slot = game.find_child("MenuSlot", true, false)
	if not menu_slot:
		printerr("FAIL: MenuSlot tidak ditemukan!")
		get_tree().quit(1)
		return
	print("OK: MenuSlot siap.")
	
	# Set packet ke 2
	game_state.data_packet = 2
	var s0 = slots[0]
	game._on_slot_diklik(s0)
	await get_tree().process_frame
	
	if not menu_slot.is_open:
		printerr("FAIL: MenuSlot gagal terbuka!")
		get_tree().quit(1)
		return
	print("OK: MenuSlot terbuka di slot %s." % s0.name)
	
	if menu_slot.tombol_tower.bisa_dipakai or menu_slot.tombol_prajurit.bisa_dipakai:
		printerr("FAIL: Tombol harusnya disabled saat packet=2!")
		get_tree().quit(1)
		return
	print("OK: Tombol abu-abu/disabled saat packet tidak cukup.")
	
	# Tambah packet jadi 3
	game_state.tambah_packet(1)
	await get_tree().process_frame
	if not menu_slot.tombol_tower.bisa_dipakai:
		printerr("FAIL: Tombol tower harusnya aktif saat packet=3!")
		get_tree().quit(1)
		return
	print("OK: Tombol tower otomatis aktif saat packet mencapai 3.")
	
	# Beli tower
	menu_slot._on_tombol_tower_diklik("Tower", 3)
	await get_tree().process_frame
	if menu_slot.is_open:
		printerr("FAIL: MenuSlot harusnya tertutup setelah beli tower!")
		get_tree().quit(1)
		return
	if not s0.punya_tower or not s0.terisi:
		printerr("FAIL: slot0 harusnya ditandai punya_tower=true!")
		get_tree().quit(1)
		return
	print("OK: Tower berhasil dibangun, slot ditandai.")
	
	# Beri 5 packet dan klik slot0 lagi
	game_state.tambah_packet(5)
	await get_tree().process_frame
	game._on_slot_diklik(s0)
	await get_tree().process_frame
	
	if not menu_slot.is_open:
		printerr("FAIL: MenuSlot harusnya terbuka untuk slot yang baru punya tower!")
		get_tree().quit(1)
		return
	if menu_slot.tombol_tower.visible:
		printerr("FAIL: Tombol tower tidak boleh muncul jika slot sudah ada tower!")
		get_tree().quit(1)
		return
	if not menu_slot.tombol_prajurit.visible or not menu_slot.tombol_prajurit.bisa_dipakai:
		printerr("FAIL: Tombol prajurit harusnya muncul dan aktif!")
		get_tree().quit(1)
		return
	print("OK: Menu hanya menampilkan tombol Prajurit pada slot yang sudah ada tower.")
	
	# Beli prajurit
	menu_slot._on_tombol_prajurit_diklik("Prajurit", 5)
	await get_tree().process_frame
	if menu_slot.is_open:
		printerr("FAIL: MenuSlot harusnya tertutup setelah beli prajurit!")
		get_tree().quit(1)
		return
	if not s0.punya_prajurit:
		printerr("FAIL: slot0 harusnya ditandai punya_prajurit=true!")
		get_tree().quit(1)
		return
	print("OK: Prajurit dipanggil, slot ditandai.")
	
	# Coba klik lagi slot0 (sekarang sudah punya tower dan prajurit)
	game._on_slot_diklik(s0)
	await get_tree().process_frame
	if menu_slot.is_open:
		printerr("FAIL: Menu tidak boleh terbuka saat slot sudah punya keduanya!")
		get_tree().quit(1)
		return
	print("OK: Slot penuh tidak membuka menu saat di-tap.")
	
	# Verifikasi prajurit
	var prajurit_list = get_tree().get_nodes_in_group("prajurit")
	if prajurit_list.is_empty():
		printerr("FAIL: Prajurit tidak ditemukan di tree!")
		get_tree().quit(1)
		return
	var prajurit = prajurit_list[0]
	print("OK: Prajurit muncul di %s, bergerak ke %s." % [prajurit.global_position, prajurit.titik_jaga])
	
	# Tunggu prajurit sampai di titik jaga (kecepatan 90 px/s, jarak ~60-80 px, butuh ~1 detik)
	for i in range(25):
		await get_tree().create_timer(0.05).timeout
		if prajurit.status == prajurit.Status.DIAM:
			break
			
	if prajurit.status != prajurit.Status.DIAM:
		printerr("FAIL: Prajurit belum sampai ke titik jaga!")
		get_tree().quit(1)
		return
	if prajurit.sprite.animation != "idle":
		printerr("FAIL: Prajurit tidak beranimasi idle!")
		get_tree().quit(1)
		return
	print("OK: Prajurit sampai di titik jaga dan berdiri dalam animasi idle.")
	
	print("\n=== SEMUA FITUR FASE 1 TERVERIFIKASI SEMPURNA ===")
	get_tree().quit(0)
