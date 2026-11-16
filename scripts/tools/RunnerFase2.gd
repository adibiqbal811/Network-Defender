extends Node

func _ready() -> void:
	print("\n=== MENJALANKAN TEST INTERAKTIF FASE 2 ===")
	call_deferred("_mulai_pengujian")

func _mulai_pengujian() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	
	var game = get_parent()
	
	# Ambil jalur musuh
	var nodes_jalur = get_tree().get_nodes_in_group("jalur_musuh")
	if nodes_jalur.is_empty():
		printerr("FAIL: JalurMusuh tidak ditemukan!")
		get_tree().quit(1)
		return
	var jalur = nodes_jalur[0] as Path2D
	
	# Spawn 1 prajurit di posisi tertentu (misal di dekat awal jalan)
	var scene_prajurit = load("res://scenes/objek/Prajurit.tscn") as PackedScene
	var prajurit = scene_prajurit.instantiate() as Node2D
	prajurit.global_position = Vector2(250, 100)
	game.add_child(prajurit)
	prajurit.atur_titik_jaga(Vector2(250, 120))
	
	# Tunggu prajurit sampai di titik jaga
	for i in range(15):
		await get_tree().process_frame
		prajurit._process(0.1)
		
	if prajurit.status != prajurit.Status.DIAM:
		printerr("FAIL: Prajurit gagal masuk status DIAM di titik jaga!")
		get_tree().quit(1)
		return
	print("OK: Prajurit siap di titik jaga: %s (Status: DIAM)" % prajurit.global_position)
	
	# Spawn musuh tiruan pada jarak ~80 px dari prajurit (jarak fireball)
	var scene_enemy = load("res://scenes/objek/Enemy.tscn") as PackedScene
	var musuh = scene_enemy.instantiate() as PathFollow2D
	jalur.add_child(musuh)
	# Set progress agar posisinya sekitar (330, 150), jarak ke prajurit (250, 120) sekitar 85 px
	musuh.progress = 330.0
	await get_tree().process_frame
	
	var jarak_awal = prajurit.global_position.distance_to(musuh.global_position)
	print("OK: Musuh 1 muncul pada jarak %.1f px dari prajurit (jangkauan api: %.1f)." % [jarak_awal, prajurit.jangkauan_api])
	
	# 1. Test deteksi & serangan fireball
	prajurit.cd_api = 0.0
	prajurit.waktu_cek_target = 0.0
	prajurit._process(0.01)
	
	if prajurit.status != prajurit.Status.MENYERANG or prajurit.serangan_aktif != "fireball":
		printerr("FAIL: Prajurit harusnya memulai serangan fireball!")
		get_tree().quit(1)
		return
	print("OK: Prajurit memulai serangan fireball (animasi: %s)." % prajurit.sprite.animation)
	
	# Simulasikan frame animasi wizard hingga frame lepas (frame 5)
	prajurit.sprite.frame = 5
	prajurit._on_sprite_frame_changed()
	
	# Cek apakah Fireball ter-instance
	var fireballs = []
	for c in game.get_children():
		if c.name.begins_with("Fireball"):
			fireballs.append(c)
	if fireballs.is_empty():
		printerr("FAIL: Fireball tidak ter-instance pada frame lepas!")
		get_tree().quit(1)
		return
	var fb = fireballs[0]
	print("OK: Fireball berhasil ter-instance di %s (target: %s, damage: %d)." % [fb.global_position, fb.target.name, fb.damage])
	
	# Jalankan proyektil fireball sampai mengenai musuh
	var hp_musuh_awal = musuh.hp
	for i in range(20):
		if is_instance_valid(fb):
			fb._process(0.05)
		else:
			break
			
	print("OK: Fireball mengenai musuh! HP musuh dari %d menjadi %d." % [hp_musuh_awal, musuh.hp])
	if musuh.hp != hp_musuh_awal - prajurit.damage_api:
		printerr("FAIL: Damage fireball tidak sesuai!")
		get_tree().quit(1)
		return
		
	# Cek animasi hurt pada musuh
	if musuh.sprite.animation != "hurt":
		printerr("FAIL: Musuh harusnya memainkan animasi 'hurt' setelah terkena damage!")
		get_tree().quit(1)
		return
	print("OK: Musuh memainkan animasi 'hurt' saat terkena serangan.")
	
	# Selesaikan animasi hurt
	musuh._on_sprite_animation_finished()
	if musuh.sprite.animation != "jalan":
		printerr("FAIL: Musuh harusnya kembali ke animasi 'jalan' setelah hurt selesai!")
		get_tree().quit(1)
		return
	print("OK: Musuh kembali ke animasi 'jalan'.")
	
	# Selesaikan animasi fireball prajurit
	prajurit._on_sprite_animation_finished()
	if prajurit.status != prajurit.Status.DIAM or prajurit.sprite.animation != "idle":
		printerr("FAIL: Prajurit harusnya kembali ke status DIAM dan animasi idle!")
		get_tree().quit(1)
		return
	print("OK: Prajurit kembali ke animasi idle setelah melempar fireball.")
	
	# 2. Test Serangan Pisau (Melee)
	print("\n--- Test Serangan Pisau ---")
	# Tempatkan musuh dekat sekali dengan prajurit (jarak ~30 px)
	musuh.global_position = prajurit.global_position + Vector2(25, 10)
	prajurit.cd_pisau = 0.0
	prajurit.waktu_cek_target = 0.0
	prajurit._process(0.01)
	
	if prajurit.status != prajurit.Status.MENYERANG or prajurit.serangan_aktif != "pisau":
		printerr("FAIL: Prajurit harusnya memilih serangan pisau pada jarak dekat!")
		get_tree().quit(1)
		return
	print("OK: Prajurit memulai serangan pisau pada musuh dekat (animasi: %s)." % prajurit.sprite.animation)
	
	# Simulasikan frame lepas pisau (frame 2)
	var hp_sebelum_pisau = musuh.hp
	prajurit.sprite.frame = 2
	prajurit._on_sprite_frame_changed()
	print("OK: Serangan pisau mengenai musuh! HP dari %d menjadi %d." % [hp_sebelum_pisau, musuh.hp])
	if musuh.hp != hp_sebelum_pisau - prajurit.damage_pisau:
		printerr("FAIL: Damage pisau tidak sesuai!")
		get_tree().quit(1)
		return
	prajurit._on_sprite_animation_finished()
	
	# 3. Test Animasi Kematian Musuh (Dead)
	print("\n--- Test Animasi Dead Musuh ---")
	# Habiskan HP musuh
	musuh.terima_damage(musuh.hp)
	if not musuh.sudah_mati:
		printerr("FAIL: musuh.sudah_mati harusnya true saat HP habis!")
		get_tree().quit(1)
		return
	if musuh.is_in_group("musuh"):
		printerr("FAIL: Musuh mati harus dihapus dari grup 'musuh'!")
		get_tree().quit(1)
		return
	if musuh.bar_hp.visible or musuh.label_nama.visible:
		printerr("FAIL: Bar HP dan label nama musuh mati harus disembunyikan!")
		get_tree().quit(1)
		return
	if musuh.sprite.animation != "dead":
		printerr("FAIL: Musuh mati harusnya memainkan animasi 'dead'!")
		get_tree().quit(1)
		return
	print("OK: Musuh memainkan animasi 'dead', HP bar & label disembunyikan, keluar dari grup 'musuh'.")
	
	# Pastikan prajurit tidak lagi menargetkan musuh yang mati
	var target_baru = prajurit._cari_target_terdekat()
	if target_baru == musuh:
		printerr("FAIL: Prajurit tidak boleh menargetkan musuh yang sudah mati!")
		get_tree().quit(1)
		return
	print("OK: Prajurit tidak menargetkan musuh yang sudah mati.")
	
	print("\n=== SEMUA FITUR FASE 2 TERVERIFIKASI SEMPURNA 100% ===")
	get_tree().quit(0)
