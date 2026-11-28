extends SceneTree

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var viewport = root.get_viewport()
	viewport.size = Vector2i(1280, 720)
	
	# Load Level 2 Map
	var map_sc = load("res://scenes/map/Map_Level2.tscn") as PackedScene
	var map_inst = map_sc.instantiate()
	root.add_child(map_inst)
	
	var slots = map_inst.find_child("Slots", true, false)
	if not slots:
		slots = map_inst.find_child("SlotTower", true, false)
		
	var all_slots = []
	for c in map_inst.get_children():
		if c.name.begins_with("SlotTower") or c.is_in_group("slot_tower"):
			all_slots.append(c)
	for c in map_inst.find_children("*", "Node2D", true, false):
		if c.is_in_group("slot_tower") and not c in all_slots:
			all_slots.append(c)
			
	print("Found slots: ", all_slots.size())
	
	var towers_info = [
		{"path": "res://scenes/objek/tower/firewall/TowerFirewall.tscn", "name": "Firewall", "col": Color(1.0, 0.7, 0.45), "level": 1},
		{"path": "res://scenes/objek/tower/ids_ips/TowerIDS.tscn", "name": "Antivirus", "col": Color(0.85, 0.75, 1.0), "level": 2},
		{"path": "res://scenes/objek/tower/ids_ips/TowerIDS_IPS.tscn", "name": "IDS/IPS", "col": Color(0.3, 0.9, 1.0), "level": 3}
	]
	
	for i in range(mini(all_slots.size(), towers_info.size())):
		var slot = all_slots[i]
		var info = towers_info[i]
		
		var tw_sc = load(info["path"]) as PackedScene
		var tw = tw_sc.instantiate()
		tw.position = slot.position
		map_inst.add_child(tw)
		
		if info["level"] > 1:
			tw.level = info["level"]
			tw.terapkan_visual_level()
			
		# Badge
		var badge = PanelContainer.new()
		badge.name = "BadgeNama"
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.05, 0.07, 0.11, 0.9)
		style.border_color = info["col"]
		style.border_width_left = 1
		style.border_width_top = 1
		style.border_width_right = 1
		style.border_width_bottom = 1
		style.corner_radius_top_left = 5
		style.corner_radius_top_right = 5
		style.corner_radius_bottom_left = 5
		style.corner_radius_bottom_right = 5
		style.content_margin_left = 7
		style.content_margin_right = 7
		style.content_margin_top = 1
		style.content_margin_bottom = 1
		badge.add_theme_stylebox_override("panel", style)
		
		var lbl = Label.new()
		var txt = info["name"]
		if info["level"] > 1:
			txt += " Lv.%d" % info["level"]
		lbl.text = txt
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 10)
		lbl.add_theme_color_override("font_color", info["col"])
		lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1.0))
		lbl.add_theme_constant_override("outline_size", 2)
		badge.add_child(lbl)
		
		tw.add_child(badge)
		badge.z_index = 12
		
	await process_frame
	await process_frame
	
	# Center badges
	for c in map_inst.get_children():
		var badge = c.get_node_or_null("BadgeNama") as PanelContainer
		if badge:
			badge.position = Vector2(-badge.size.x * 0.5, 23.0)
			
	await process_frame
	await process_frame
	
	var img = viewport.get_texture().get_image()
	img.save_png("C:/Users/USER/.gemini/antigravity/brain/00da6152-8181-4856-aef6-b693376ff675/test_map_tower_names.png")
	print("Saved test_map_tower_names.png")
	quit(0)
