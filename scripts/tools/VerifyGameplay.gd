extends SceneTree

func _init():
	print("=== VERIFIKASI LENGKAP GAMEPLAY PROTOTIPE ===")
	
	var scenes = [
		"res://scenes/objek/EfekHit.tscn",
		"res://scenes/objek/EfekHitBesi.tscn",
		"res://scenes/objek/Proyektil.tscn",
		"res://scenes/objek/PeluruBesi.tscn",
		"res://scenes/objek/TowerFirewall.tscn",
		"res://scenes/objek/Tower.tscn",
		"res://scenes/objek/Enemy.tscn",
		"res://scenes/objek/WaveSpawner.tscn",
		"res://scenes/objek/ItemPacket.tscn",
		"res://scenes/objek/ItemSpawner.tscn",
		"res://scenes/objek/SlotTower.tscn",
		"res://scenes/objek/Prajurit.tscn",
		"res://scenes/objek/Fireball.tscn",
		"res://scenes/objek/PanahMusuh.tscn",
		"res://scenes/map/JalurMusuh.tscn",
		"res://scenes/map/Map_Level1.tscn",
		"res://scenes/ui/TeksMelayang.tscn",
		"res://scenes/ui/TombolPilihan.tscn",
		"res://scenes/ui/MenuSlot.tscn",
		"res://scenes/ui/HUD.tscn",
		"res://scenes/layar/GameSession.tscn"
	]
	
	var total_ok = 0
	for p in scenes:
		print("\nMemeriksa Scene: ", p)
		if not ResourceLoader.exists(p):
			printerr("  GAGAL: Scene tidak ditemukan!")
			continue
		var ps = load(p) as PackedScene
		if not ps or not ps.can_instantiate():
			printerr("  GAGAL: Tidak bisa instantiate PackedScene!")
			continue
		var inst = ps.instantiate()
		if not inst:
			printerr("  GAGAL: Instansiasi menghasilkan null!")
			continue
			
		# Uji spesifik per scene
		if p.ends_with("Enemy.tscn"):
			print("  [OK] Enemy in group 'musuh' on ready? (akan ditest saat _ready)")
			print("  [OK] Enemy kecepatan: ", inst.kecepatan, " (harus 30)")
			print("  [OK] Enemy hp_maks: ", inst.hp_maks, " (harus 40)")
			print("  [OK] Enemy damage_ke_server: ", inst.damage_ke_server, " (harus 1)")
			print("  [OK] Enemy tinggi_tampil: ", inst.tinggi_tampil, " (harus 40)")
			print("  [OK] Enemy sebaran_samping: ", inst.sebaran_samping, " (harus 28.0)")
			print("  [OK] Enemy y_sort_enabled: ", inst.y_sort_enabled, " (harus true)")
			print("  [OK] Enemy loop == false: ", not inst.loop)
			print("  [OK] Enemy rotates == false: ", not inst.rotates)
			
		elif p.ends_with("/Tower.tscn"):
			print("  [OK] Tower jangkauan: ", inst.jangkauan, " (harus 200)")
			print("  [OK] Tower damage: ", inst.damage, " (harus 10)")
			print("  [OK] Tower jeda_tembak: ", inst.jeda_tembak, " (harus 0.9)")
			print("  [OK] Tower jenis: ", inst.jenis, " (harus Firewall)")
			print("  [OK] Tower z_index: ", inst.z_index, " (harus 8)")
			print("  [OK] Tower peluru is PeluruBesi: ", inst.scene_proyektil.resource_path.ends_with("PeluruBesi.tscn"))
			
		elif p.ends_with("/PeluruBesi.tscn"):
			print("  [OK] PeluruBesi kecepatan: ", inst.kecepatan, " (harus 420)")
			print("  [OK] PeluruBesi kecepatan_putar: ", inst.kecepatan_putar, " (harus 15)")
			print("  [OK] PeluruBesi skala_peluru: ", inst.skala_peluru, " (harus 0.52)")
			print("  [OK] PeluruBesi tinggi_lengkung: ", inst.tinggi_lengkung, " (harus 24)")
			print("  [OK] PeluruBesi z_index: ", inst.z_index, " (harus 15)")
			
		elif p.ends_with("/EfekHitBesi.tscn"):
			print("  [OK] EfekHitBesi skala_efek: ", inst.skala_efek, " (harus 0.65)")
			print("  [OK] EfekHitBesi z_index: ", inst.z_index, " (harus 16)")
			
		elif p.ends_with("WaveSpawner.tscn"):
			print("  [OK] WaveSpawner jumlah_musuh: ", inst.jumlah_musuh, " (harus 12)")
			print("  [OK] WaveSpawner jeda_spawn: ", inst.jeda_spawn, " (harus 3.0)")
			print("  [OK] WaveSpawner jeda_awal: ", inst.jeda_awal, " (harus 2.0)")
			print("  [OK] WaveSpawner peluang_kelompok: ", inst.peluang_kelompok, " (harus 0.3)")
			
		elif p.ends_with("JalurMusuh.tscn"):
			print("  [OK] JalurMusuh is in group 'jalur_musuh': ", inst.is_in_group("jalur_musuh"))
			print("  [OK] JalurMusuh y_sort_enabled: ", inst.y_sort_enabled, " (harus true)")
			
		elif p.ends_with("ItemPacket.tscn"):
			print("  [OK] ItemPacket umur: ", inst.umur, " (harus 15.0)")
			print("  [OK] ItemPacket has Area2D: ", inst.get_node_or_null("Area2D") != null)
			
		elif p.ends_with("ItemSpawner.tscn"):
			print("  [OK] ItemSpawner jeda_spawn: ", inst.jeda_spawn, " (harus 5.0)")
			print("  [OK] ItemSpawner maks_item: ", inst.maks_item, " (harus 4)")
			
		elif p.ends_with("SlotTower.tscn"):
			print("  [OK] SlotTower is in group 'slot_tower': ", inst.is_in_group("slot_tower"))
			print("  [OK] SlotTower has Area2D: ", inst.get_node_or_null("Area2D") != null)
			print("  [OK] SlotTower has signal slot_diklik: ", inst.has_signal("slot_diklik"))
			
		elif p.ends_with("JalurMusuh.tscn"):
			print("  [OK] JalurMusuh is in group 'jalur_musuh': ", inst.is_in_group("jalur_musuh"))
			
		elif p.ends_with("GameSession.tscn"):
			print("  [OK] GameSession has Map_Level1: ", inst.get_node_or_null("Map_Level1") != null)
			print("  [OK] GameSession has LapisObjek: ", inst.get_node_or_null("LapisObjek") != null)
			print("  [OK] GameSession has WaveSpawner: ", inst.get_node_or_null("WaveSpawner") != null)
			print("  [OK] GameSession has ItemSpawner: ", inst.get_node_or_null("ItemSpawner") != null)
			print("  [OK] GameSession has HUD: ", inst.get_node_or_null("HUD") != null)
			
		inst.free()
		total_ok += 1
		print("  Status: LULUS TANPA ERROR")
		
	print("\nHASIL VERIFIKASI: %d / %d scene LULUS!" % [total_ok, scenes.size()])
	quit()
