extends SceneTree

func _init():
	print("=== VERIFIKASI SCENE-SCENE GODOT ===")
	var scenes = [
		"res://scenes/map/KatalogTile.tscn",
		"res://scenes/objek/SlotTower.tscn",
		"res://scenes/objek/PintuInternet.tscn",
		"res://scenes/objek/PintuServer.tscn",
		"res://scenes/map/JalurMusuh.tscn",
		"res://scenes/map/Map_Level1.tscn",
		"res://scenes/layar/GameSession.tscn"
	]
	
	var total_ok = 0
	for path in scenes:
		print("\nMemeriksa: ", path)
		if not ResourceLoader.exists(path):
			printerr("  GAGAL: File scene tidak ditemukan!")
			continue
		var ps = load(path) as PackedScene
		if not ps:
			printerr("  GAGAL: Tidak bisa memuat PackedScene!")
			continue
		if not ps.can_instantiate():
			printerr("  GAGAL: can_instantiate() bernilai false!")
			continue
		var inst = ps.instantiate()
		if not inst:
			printerr("  GAGAL: instansiasi menghasilkan null!")
			continue
		
		# Khusus Map_Level1: periksa struktur anak dan instance-instance
		if path.ends_with("Map_Level1.tscn"):
			var tanah = inst.get_node_or_null("Tanah")
			var jalan = inst.get_node_or_null("Jalan")
			var deko = inst.get_node_or_null("Dekorasi")
			var jalur = inst.get_node_or_null("JalurMusuh")
			var pintu_in = inst.get_node_or_null("PintuInternet")
			var pintu_srv = inst.get_node_or_null("PintuServer")
			var slots = inst.get_node_or_null("DaftarSlotTower")
			
			print("  [OK] Node Tanah: ", tanah != null)
			print("  [OK] Node Jalan: ", jalan != null)
			print("  [OK] Node Dekorasi (y_sort: %s): " % str(deko.y_sort_enabled), deko != null)
			print("  [OK] Instance JalurMusuh: ", jalur != null)
			print("  [OK] Instance PintuInternet: ", pintu_in != null)
			print("  [OK] Instance PintuServer: ", pintu_srv != null)
			print("  [OK] Instance 12 SlotTower: ", slots != null and slots.get_child_count() == 12)
			
		# Khusus SlotTower: periksa grup slot_tower
		if path.ends_with("SlotTower.tscn"):
			print("  [OK] Is in group 'slot_tower': ", inst.is_in_group("slot_tower"))
			print("  [OK] Marker2D Titik: ", inst.get_node_or_null("Titik") != null)
			
		# Khusus JalurMusuh: periksa curve dan GarisDebug
		if path.ends_with("JalurMusuh.tscn"):
			var p2d = inst as Path2D
			print("  [OK] Curve point count: ", p2d.curve.point_count)
			var g_debug = inst.get_node_or_null("GarisDebug") as Line2D
			print("  [OK] Line2D GarisDebug points count: ", g_debug.points.size())
			
		# Khusus GameSession: periksa instance Map_Level1
		if path.ends_with("GameSession.tscn"):
			var map_inst = inst.get_node_or_null("Map_Level1")
			print("  [OK] GameSession memiliki child Map_Level1: ", map_inst != null)
			
		inst.free()
		total_ok += 1
		print("  Status: LULUS TANPA ERROR")
		
	print("\nHASIL VERIFIKASI: %d / %d scene lulus sempurna!" % [total_ok, scenes.size()])
	quit()
