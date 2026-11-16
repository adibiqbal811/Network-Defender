extends Node

func _ready() -> void:
	print("\n=== MENJALANKAN TEST INTERAKTIF FASE 3 ===")
	call_deferred("_mulai_pengujian")

func _mulai_pengujian() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	
	var game = get_parent()
	var game_state = get_node("/root/GameState")
	
	# Ambil slot dan jalur
	var slots = get_tree().get_nodes_in_group("slot_tower")
	var nodes_jalur = get_tree().get_nodes_in_group("jalur_musuh")
	if slots.is_empty() or nodes_jalur.is_empty():
		printerr("FAIL: Slot atau JalurMusuh tidak ditemukan!")
		get_tree().quit(1)
		return
	var slot0 = slots[0]
	var jalur = nodes_jalur[0] as Path2D
	
	# 1. Panggil Prajurit di slot0
	var scene_prajurit = load("res://scenes/objek/Prajurit.tscn") as PackedScene
	var prajurit = scene_prajurit.instantiate() as Node2D
	prajurit.global_position = slot0.global_position
	game.add_child(prajurit)
	prajurit.atur_titik_jaga(Vector2(250, 130), slot0)
	
	if not slot0.punya_prajurit:
		printerr("FAIL: slot0 harusnya ditandai punya_prajurit = true!")
		get_tree().quit(1)
		return
	print("OK: Prajurit dipanggil dari slot: %s (punya_prajurit = true)." % slot0.name)
	
	# Tunggu prajurit sampai di titik jaga
	for i in range(15):
		await get_tree().process_frame
		prajurit._process(0.1)
		
	if prajurit.status != prajurit.Status.DIAM:
		printerr("FAIL: Prajurit belum masuk status DIAM!")
		get_tree().quit(1)
		return
	print("OK: Prajurit berjaga di posisi: %s (HP: %d)." % [prajurit.global_position, prajurit.hp])
	
	# 2. Spawn Musuh di jalan dalam jangkauan panah (misal jarak 90 px dari prajurit)
	var scene_enemy = load("res://scenes/objek/Enemy.tscn") as PackedScene
	var musuh = scene_enemy.instantiate() as PathFollow2D
	jalur.add_child(musuh)
	# Tempatkan pada progress sekitar 320 px (jarak ke (250, 130) sekitar 85 px)
	musuh.progress = 320.0
	await get_tree().process_frame
	
	var jarak_musuh = musuh.global_position.distance_to(prajurit.global_position)
	print("OK: Musuh muncul pada jarak %.1f px dari prajurit (jangkauan serang musuh: %.1f px)." % [jarak_musuh, musuh.jangkauan_serang])
	
	# Trigger deteksi prajurit oleh musuh
	musuh.waktu_cek_prajurit = 0.0
	musuh._process(0.01)
	
	if musuh.status != musuh.Status.MENYERANG:
		printerr("FAIL: Musuh harusnya beralih ke status MENYERANG saat ada prajurit!")
		get_tree().quit(1)
		return
	print("OK: Musuh mendeteksi prajurit dan beralih ke status MENYERANG (berhenti berjalan).")
	
	var progress_saat_berhenti = musuh.progress
	# Pastikan saat musuh di-process, progress-nya TIDAK bertambah (berhenti gerak)
	musuh._process(0.2)
	if musuh.progress != progress_saat_berhenti:
		printerr("FAIL: Musuh yang bertempur harusnya berhenti bergerak maju!")
		get_tree().quit(1)
		return
	print("OK: Gerak maju musuh terhenti selama bertempur.")
	
	# 3. Uji Animasi Serangan Panah & Pelepasan PanahMusuh
	musuh.cd_serang = 0.0
	musuh._process(0.01)
	if musuh.sprite.animation != "serang":
		printerr("FAIL: Musuh harusnya memainkan animasi 'serang'!")
		get_tree().quit(1)
		return
	print("OK: Musuh memainkan animasi memanah 'serang'.")
	
	# Simulasikan frame lepas panah (frame 8)
	musuh.sprite.frame = 8
	musuh._on_sprite_frame_changed()
	
	# Cek apakah PanahMusuh ter-instance di scene
	var panah_list = []
	for c in game.get_children():
		if c.name.begins_with("PanahMusuh"):
			panah_list.append(c)
	if panah_list.is_empty():
		printerr("FAIL: PanahMusuh tidak ter-instance pada frame lepas!")
		get_tree().quit(1)
		return
	var panah = panah_list[0]
	print("OK: PanahMusuh ter-instance di %s (kecepatan: %.1f, damage: %d)." % [panah.global_position, panah.kecepatan, panah.damage])
	
	# Simulasikan terbangnya panah sampai mengenai prajurit
	var hp_prajurit_awal = prajurit.hp
	for i in range(25):
		if is_instance_valid(panah):
			panah._process(0.05)
		else:
			break
			
	print("OK: Panah mengenai prajurit! HP prajurit dari %d menjadi %d." % [hp_prajurit_awal, prajurit.hp])
	if prajurit.hp != hp_prajurit_awal - panah.damage:
		printerr("FAIL: Damage panah tidak sesuai!")
		get_tree().quit(1)
		return
		
	# Cek animasi hurt prajurit
	if prajurit.sprite.animation != "hurt":
		printerr("FAIL: Prajurit harusnya memainkan animasi 'hurt' saat terkena panah!")
		get_tree().quit(1)
		return
	print("OK: Prajurit memainkan animasi 'hurt' saat terkena panah.")
	prajurit._on_sprite_animation_finished()
	
	# 4. Uji Prajurit Mati & Kembalinya Status Slot
	print("\n--- Test Kematian Prajurit ---")
	prajurit.terima_damage(prajurit.hp) # Habiskan HP prajurit
	if not prajurit.sudah_mati or prajurit.status != prajurit.Status.MATI:
		printerr("FAIL: Prajurit harusnya berstatus MATI dan sudah_mati = true!")
		get_tree().quit(1)
		return
	if prajurit.is_in_group("prajurit"):
		printerr("FAIL: Prajurit mati harus keluar dari grup 'prajurit'!")
		get_tree().quit(1)
		return
	if slot0.punya_prajurit:
		printerr("FAIL: slot0.punya_prajurit harus kembali false agar bisa dipanggil lagi!")
		get_tree().quit(1)
		return
	if prajurit.sprite.animation != "dead":
		printerr("FAIL: Prajurit harusnya memainkan animasi 'dead' saat HP habis!")
		get_tree().quit(1)
		return
	print("OK: Prajurit memainkan animasi 'dead', keluar dari grup 'prajurit', dan slot0.punya_prajurit = false.")
	
	# 5. Uji Musuh Melanjutkan Perjalanan setelah Prajurit Mati
	print("\n--- Test Musuh Lanjut Jalan ---")
	musuh.waktu_cek_prajurit = 0.0
	musuh._process(0.01)
	if musuh.status != musuh.Status.JALAN:
		printerr("FAIL: Musuh harusnya kembali ke status JALAN setelah prajurit mati!")
		get_tree().quit(1)
		return
	if musuh.sprite.animation != "jalan":
		printerr("FAIL: Musuh harusnya memainkan animasi 'jalan'!")
		get_tree().quit(1)
		return
	print("OK: Musuh kembali ke status JALAN dan memainkan animasi 'jalan'.")
	
	var progress_sebelum_jalan = musuh.progress
	musuh._process(0.5)
	if musuh.progress <= progress_sebelum_jalan:
		printerr("FAIL: Musuh harusnya lanjut bergerak maju di jalurnya!")
		get_tree().quit(1)
		return
	print("OK: Musuh sukses melanjutkan perjalanan dari progress terakhir tanpa melompat.")
	
	print("\n=== SEMUA FITUR FASE 3 TERVERIFIKASI SEMPURNA 100% ===")
	get_tree().quit(0)
