extends SceneTree

func _init() -> void:
	print("--- Starting Build Level 2 Scene ---")
	var root = Node2D.new()
	root.name = "Level2"
	var level_script = load("res://scripts/levels/Level2.gd")
	if level_script:
		root.set_script(level_script)

	# 1. Ground (TileMapLayer)
	var ground = TileMapLayer.new()
	ground.name = "Ground"
	var tileset = TileSet.new()
	tileset.tile_size = Vector2i(128, 72)
	var grass_tex = load("res://assets/tilemap-level 2/sliced/grass_01.png")
	if grass_tex:
		var source = TileSetAtlasSource.new()
		source.texture = grass_tex
		source.texture_region_size = Vector2i(grass_tex.get_width(), grass_tex.get_height())
		source.create_tile(Vector2i(0, 0))
		tileset.add_source(source, 0)
	ground.tile_set = tileset
	
	# Fill base background sprite so all 1920x1080 is guaranteed covered
	var bg_color = ColorRect.new()
	bg_color.name = "GrassBaseColor"
	bg_color.size = Vector2(1920, 1080)
	bg_color.color = Color(0.35, 0.58, 0.24, 1.0) # Forest green grass tone
	ground.add_child(bg_color)

	# Place grass tiles across grid
	for gy in range(0, 15):
		for gx in range(0, 17):
			ground.set_cell(Vector2i(gx, gy), 0, Vector2i(0, 0))
	root.add_child(ground)

	# 2. PathTiles (TileMapLayer)
	var path_tiles = TileMapLayer.new()
	path_tiles.name = "PathTiles"
	var path_builder_script = load("res://scripts/levels/PathBuilder.gd")
	if path_builder_script:
		path_tiles.set_script(path_builder_script)
	root.add_child(path_tiles)

	# 3. Decor_Back (Node2D)
	var decor_back = Node2D.new()
	decor_back.name = "Decor_Back"
	root.add_child(decor_back)

	# 3a. Rawa / Kolam kecil di (360, 335), size ~350x170
	var pond_node = Node2D.new()
	pond_node.name = "Pond_Swamp"
	pond_node.position = Vector2(360, 335)
	
	# Outer mud border polygon
	var pond_mud = Polygon2D.new()
	pond_mud.name = "PondMud"
	var mud_pts = PackedVector2Array([
		Vector2(-180, -10), Vector2(-150, -70), Vector2(-70, -90),
		Vector2(50, -85), Vector2(140, -65), Vector2(185, -5),
		Vector2(165, 60), Vector2(90, 88), Vector2(-30, 85),
		Vector2(-120, 75), Vector2(-170, 45)
	])
	pond_mud.polygon = mud_pts
	pond_mud.color = Color(0.25, 0.22, 0.14, 0.9)
	pond_node.add_child(pond_mud)

	# Murky swamp water polygon
	var pond_water = Polygon2D.new()
	pond_water.name = "PondWater"
	var water_pts = PackedVector2Array([
		Vector2(-165, -8), Vector2(-138, -58), Vector2(-60, -78),
		Vector2(45, -72), Vector2(125, -52), Vector2(168, -4),
		Vector2(150, 48), Vector2(80, 72), Vector2(-25, 70),
		Vector2(-105, 62), Vector2(-155, 38)
	])
	pond_water.polygon = water_pts
	pond_water.color = Color(0.14, 0.32, 0.24, 0.92) # Murky swamp water
	pond_node.add_child(pond_water)

	# Lily pads / reeds on pond
	var lily_tex = load("res://assets/tilemap-level 2/sliced/bush_05.png")
	if lily_tex:
		var lily1 = Sprite2D.new()
		lily1.texture = lily_tex
		lily1.position = Vector2(-50, -15)
		pond_node.add_child(lily1)
		var lily2 = Sprite2D.new()
		lily2.texture = lily_tex
		lily2.position = Vector2(40, 20)
		pond_node.add_child(lily2)
	decor_back.add_child(pond_node)

	# 3b. Bekas area pemakaman / tumpukan puing (x: 1250-1550, y: 560-850)
	var ruins_zone = Node2D.new()
	ruins_zone.name = "Cemetery_Rubble_Zone"
	var rubble_tex1 = load("res://assets/tilemap-level 2/sliced/rubble_01.png")
	var rubble_tex2 = load("res://assets/tilemap-level 2/sliced/rubble_02.png")
	var rubble_tex3 = load("res://assets/tilemap-level 2/sliced/rubble_03.png")
	var rubble_tex4 = load("res://assets/tilemap-level 2/sliced/rubble_04.png")
	var rock_big_tex = load("res://assets/tilemap-level 2/sliced/rock_05.png")
	var rock_med_tex = load("res://assets/tilemap-level 2/sliced/rock_10.png")
	var wall_ruined_tex = load("res://assets/tilemap-level 2/sliced/wall_ruined.png")

	var rubble_data = [
		{"tex": rubble_tex1, "pos": Vector2(1300, 610), "scale": Vector2(0.9, 0.9)},
		{"tex": rubble_tex2, "pos": Vector2(1440, 600), "scale": Vector2(0.85, 0.85)},
		{"tex": wall_ruined_tex, "pos": Vector2(1480, 680), "scale": Vector2(0.95, 0.95)},
		{"tex": rubble_tex3, "pos": Vector2(1330, 720), "scale": Vector2(1.0, 1.0)},
		{"tex": rubble_tex4, "pos": Vector2(1420, 760), "scale": Vector2(0.9, 0.9)},
		{"tex": rock_big_tex, "pos": Vector2(1510, 800), "scale": Vector2(0.95, 0.95)},
		{"tex": rock_med_tex, "pos": Vector2(1350, 820), "scale": Vector2(1.0, 1.0)},
		{"tex": rubble_tex1, "pos": Vector2(1480, 840), "scale": Vector2(0.8, 0.8)}
	]
	for item in rubble_data:
		if item["tex"]:
			var s = Sprite2D.new()
			s.texture = item["tex"]
			s.position = item["pos"]
			s.scale = item["scale"]
			ruins_zone.add_child(s)
	decor_back.add_child(ruins_zone)

	# 3c. Scattered fallen logs & rocks on ground
	var log_tex = load("res://assets/tilemap-level 2/sliced/log_01.png")
	var log_tex2 = load("res://assets/tilemap-level 2/sliced/log_03.png")
	var log_tex3 = load("res://assets/tilemap-level 2/sliced/log_05.png")
	var rock_sm1 = load("res://assets/tilemap-level 2/sliced/rock_01.png")
	var rock_sm2 = load("res://assets/tilemap-level 2/sliced/rock_03.png")
	var bush_sm1 = load("res://assets/tilemap-level 2/sliced/bush_03.png")

	var ground_scatter = [
		{"tex": log_tex, "pos": Vector2(500, 140), "scale": Vector2(0.85, 0.85)},
		{"tex": log_tex2, "pos": Vector2(980, 240), "scale": Vector2(0.8, 0.8)},
		{"tex": log_tex3, "pos": Vector2(1100, 930), "scale": Vector2(0.85, 0.85)},
		{"tex": rock_sm1, "pos": Vector2(620, 330), "scale": Vector2(1.0, 1.0)},
		{"tex": rock_sm2, "pos": Vector2(850, 480), "scale": Vector2(1.0, 1.0)},
		{"tex": rock_sm1, "pos": Vector2(650, 680), "scale": Vector2(1.0, 1.0)},
		{"tex": rock_sm2, "pos": Vector2(1050, 880), "scale": Vector2(1.0, 1.0)},
		{"tex": bush_sm1, "pos": Vector2(400, 680), "scale": Vector2(0.9, 0.9)},
		{"tex": bush_sm1, "pos": Vector2(820, 850), "scale": Vector2(0.9, 0.9)}
	]
	for it in ground_scatter:
		if it["tex"]:
			var sp = Sprite2D.new()
			sp.texture = it["tex"]
			sp.position = it["pos"]
			sp.scale = it["scale"]
			decor_back.add_child(sp)

	# 4. Enemy_Paths (Node2D)
	var enemy_paths = Node2D.new()
	enemy_paths.name = "Enemy_Paths"
	root.add_child(enemy_paths)

	# Path_A1: (870,0) -> (1000,110) -> (1150,215) -> (1200,340) -> (1180,380) -> (1350,455) -> (1650,495) -> (1920,550)
	var path_a1 = Path2D.new()
	path_a1.name = "Path_A1"
	var curve_a1 = Curve2D.new()
	curve_a1.add_point(Vector2(870, 0), Vector2(0, 0), Vector2(30, 40))
	curve_a1.add_point(Vector2(1000, 110), Vector2(-40, -35), Vector2(45, 35))
	curve_a1.add_point(Vector2(1150, 215), Vector2(-50, -30), Vector2(25, 40))
	curve_a1.add_point(Vector2(1200, 340), Vector2(-15, -45), Vector2(-10, 25))
	curve_a1.add_point(Vector2(1180, 380), Vector2(15, -20), Vector2(50, 25))
	curve_a1.add_point(Vector2(1350, 455), Vector2(-55, -25), Vector2(90, 20))
	curve_a1.add_point(Vector2(1650, 495), Vector2(-90, -15), Vector2(80, 15))
	curve_a1.add_point(Vector2(1920, 550), Vector2(-80, -15), Vector2(0, 0))
	path_a1.curve = curve_a1
	enemy_paths.add_child(path_a1)

	# Path_A2: (870,0) -> (1000,110) -> (1150,215) -> (1200,340) -> (1180,380) -> (1010,430) -> (935,520) -> (900,625) -> (800,720) -> (725,810) -> (740,900) -> (900,960) -> (1250,1000) -> (1350,1080)
	var path_a2 = Path2D.new()
	path_a2.name = "Path_A2"
	var curve_a2 = Curve2D.new()
	curve_a2.add_point(Vector2(870, 0), Vector2(0, 0), Vector2(30, 40))
	curve_a2.add_point(Vector2(1000, 110), Vector2(-40, -35), Vector2(45, 35))
	curve_a2.add_point(Vector2(1150, 215), Vector2(-50, -30), Vector2(25, 40))
	curve_a2.add_point(Vector2(1200, 340), Vector2(-15, -45), Vector2(-10, 25))
	curve_a2.add_point(Vector2(1180, 380), Vector2(15, -20), Vector2(-55, 15))
	curve_a2.add_point(Vector2(1010, 430), Vector2(50, -15), Vector2(-30, 30))
	curve_a2.add_point(Vector2(935, 520), Vector2(25, -30), Vector2(-15, 35))
	curve_a2.add_point(Vector2(900, 625), Vector2(10, -35), Vector2(-30, 35))
	curve_a2.add_point(Vector2(800, 720), Vector2(35, -30), Vector2(-30, 30))
	curve_a2.add_point(Vector2(725, 810), Vector2(25, -35), Vector2(5, 35))
	curve_a2.add_point(Vector2(740, 900), Vector2(-10, -30), Vector2(45, 25))
	curve_a2.add_point(Vector2(900, 960), Vector2(-55, -20), Vector2(95, 15))
	curve_a2.add_point(Vector2(1250, 1000), Vector2(-95, -15), Vector2(35, 25))
	curve_a2.add_point(Vector2(1350, 1080), Vector2(-30, -30), Vector2(0, 0))
	path_a2.curve = curve_a2
	enemy_paths.add_child(path_a2)

	# Path_B: (0,555) -> (300,580) -> (550,625) -> (760,700) -> (780,710) -> join A2
	var path_b = Path2D.new()
	path_b.name = "Path_B"
	var curve_b = Curve2D.new()
	curve_b.add_point(Vector2(0, 555), Vector2(0, 0), Vector2(80, 5))
	curve_b.add_point(Vector2(300, 580), Vector2(-75, -10), Vector2(75, 12))
	curve_b.add_point(Vector2(550, 625), Vector2(-75, -15), Vector2(70, 25))
	curve_b.add_point(Vector2(760, 700), Vector2(-65, -25), Vector2(15, 8))
	curve_b.add_point(Vector2(780, 710), Vector2(-15, -8), Vector2(-20, 35))
	curve_b.add_point(Vector2(725, 810), Vector2(25, -35), Vector2(5, 35))
	curve_b.add_point(Vector2(740, 900), Vector2(-10, -30), Vector2(45, 25))
	curve_b.add_point(Vector2(900, 960), Vector2(-55, -20), Vector2(95, 15))
	curve_b.add_point(Vector2(1250, 1000), Vector2(-95, -15), Vector2(35, 25))
	curve_b.add_point(Vector2(1350, 1080), Vector2(-30, -30), Vector2(0, 0))
	path_b.curve = curve_b
	enemy_paths.add_child(path_b)

	# 5. TowerPlots (Node2D) - 7 spots
	var tower_plots_node = Node2D.new()
	tower_plots_node.name = "TowerPlots"
	root.add_child(tower_plots_node)

	var plot_positions = [
		Vector2(730, 160),
		Vector2(1380, 305),
		Vector2(755, 545),
		Vector2(1145, 568),
		Vector2(160, 695),
		Vector2(500, 788),
		Vector2(1380, 910)
	]
	var tower_plot_script = load("res://scripts/levels/TowerPlot.gd")
	var stone_tex = load("res://assets/tilemap-level 2/sliced/tower_plot_stone.png")

	for i in range(plot_positions.size()):
		var plot = Marker2D.new()
		plot.name = "TowerPlot_" + str(i + 1)
		plot.position = plot_positions[i]
		if tower_plot_script:
			plot.set_script(tower_plot_script)
		plot.set("plot_id", i + 1)

		# Visual stone oval (170x95 px lantai batu bundar/oval)
		var visual = Sprite2D.new()
		visual.name = "Visual"
		visual.texture = stone_tex
		plot.add_child(visual)

		# Click Area (170x95 px)
		var area = Area2D.new()
		area.name = "ClickArea"
		var coll = CollisionShape2D.new()
		var shape = CircleShape2D.new()
		shape.radius = 50.0
		coll.shape = shape
		area.add_child(coll)
		plot.add_child(area)

		tower_plots_node.add_child(plot)

	# 6. Decor_Front (Node2D, y_sort_enabled = true)
	var decor_front = Node2D.new()
	decor_front.name = "Decor_Front"
	decor_front.y_sort_enabled = true
	root.add_child(decor_front)

	# 6a. Reruntuhan kastil di (550, 215), (1300, 95), (1055, 745)
	var wall_ruin_pos = [
		Vector2(550, 215),
		Vector2(1300, 95),
		Vector2(1055, 745)
	]
	for pos in wall_ruin_pos:
		if wall_ruined_tex:
			var w = Sprite2D.new()
			w.texture = wall_ruined_tex
			w.position = pos
			decor_front.add_child(w)

	# Optional gatehouse & hut far away in corners
	var hut_tex = load("res://assets/tilemap-level 2/sliced/hut.png")
	if hut_tex:
		var hut = Sprite2D.new()
		hut.texture = hut_tex
		hut.position = Vector2(250, 160)
		decor_front.add_child(hut)

	var gate_tex = load("res://assets/tilemap-level 2/sliced/gatehouse.png")
	if gate_tex:
		var gate = Sprite2D.new()
		gate.texture = gate_tex
		gate.position = Vector2(1780, 160)
		gate.scale = Vector2(0.85, 0.85)
		decor_front.add_child(gate)

	# 6b. Forest Trees & Bushes (seed = 1337)
	seed(1337)
	var tree_big1 = load("res://assets/tilemap-level 2/sliced/tree_big_01.png")
	var tree_big2 = load("res://assets/tilemap-level 2/sliced/tree_big_02.png")
	var tree_med1 = load("res://assets/tilemap-level 2/sliced/tree_med_01.png")
	var tree_med2 = load("res://assets/tilemap-level 2/sliced/tree_med_02.png")
	var tree_sm1 = load("res://assets/tilemap-level 2/sliced/tree_small_01.png")
	var bush1 = load("res://assets/tilemap-level 2/sliced/bush_01.png")
	var bush2 = load("res://assets/tilemap-level 2/sliced/bush_02.png")
	var tree_pool = [tree_big1, tree_big2, tree_med1, tree_med2, tree_sm1]

	# Forest clusters positions (kept strictly >100px from paths and clear of tower spots)
	var tree_coords = [
		# Top-Right Forest
		Vector2(1500, 60), Vector2(1620, 70), Vector2(1720, 60), Vector2(1840, 70),
		Vector2(1650, 200), Vector2(1800, 220), Vector2(1720, 320), Vector2(1860, 340),
		Vector2(1880, 440),
		# Top edge
		Vector2(100, 40), Vector2(280, 50), Vector2(450, 45), Vector2(680, -20),
		# Left edge
		Vector2(50, 240), Vector2(60, 380),
		# Bottom-Left Forest
		Vector2(60, 800), Vector2(140, 890), Vector2(240, 920), Vector2(80, 1010),
		Vector2(200, 1020), Vector2(340, 990), Vector2(440, 970), Vector2(540, 1020),
		# Bottom edge
		Vector2(680, 1040), Vector2(1540, 1040), Vector2(1680, 1030), Vector2(1820, 1020),
		Vector2(1880, 720), Vector2(1860, 860)
	]

	for pos in tree_coords:
		var tex = tree_pool[randi() % tree_pool.size()]
		if tex:
			var t = Sprite2D.new()
			t.texture = tex
			t.position = pos
			var sc = randf_range(0.85, 1.1)
			t.scale = Vector2(sc, sc)
			t.flip_h = (randf() > 0.5)
			decor_front.add_child(t)

	# Bushes near trees
	var bush_coords = [
		Vector2(1580, 240), Vector2(1760, 270), Vector2(180, 950),
		Vector2(290, 1040), Vector2(490, 1040), Vector2(1600, 980)
	]
	for pos in bush_coords:
		var b_tex = bush1 if randf() > 0.5 else bush2
		if b_tex:
			var b = Sprite2D.new()
			b.texture = b_tex
			b.position = pos
			var bsc = randf_range(0.8, 1.05)
			b.scale = Vector2(bsc, bsc)
			b.flip_h = (randf() > 0.5)
			decor_front.add_child(b)

	# Props near castle ruins (obor & peti)
	var torch_tex = load("res://assets/tilemap-level 2/sliced/torch_ground_01.png")
	var crate_tex = load("res://assets/tilemap-level 2/sliced/crate_01.png")
	var camp_tex = load("res://assets/tilemap-level 2/sliced/campfire_02.png")

	if torch_tex:
		var torch1 = Sprite2D.new()
		torch1.texture = torch_tex
		torch1.position = Vector2(500, 220)
		decor_front.add_child(torch1)
		var torch2 = Sprite2D.new()
		torch2.texture = torch_tex
		torch2.position = Vector2(1250, 100)
		decor_front.add_child(torch2)

	if crate_tex:
		var cr1 = Sprite2D.new()
		cr1.texture = crate_tex
		cr1.position = Vector2(590, 230)
		cr1.scale = Vector2(0.8, 0.8)
		decor_front.add_child(cr1)

	if camp_tex:
		var camp = Sprite2D.new()
		camp.texture = camp_tex
		camp.position = Vector2(620, 220)
		camp.scale = Vector2(0.9, 0.9)
		decor_front.add_child(camp)

	# Now set owners for all descendants so PackedScene saves all nodes properly
	_set_owner_recursive(root, root)

	# Trigger path builder to generate road lines
	path_tiles.rebuild_paths()
	for child in path_tiles.get_children():
		child.owner = root

	var packed_scene = PackedScene.new()
	var result = packed_scene.pack(root)
	if result == OK:
		var err = ResourceSaver.save(packed_scene, "res://scenes/levels/level_2.tscn")
		if err == OK:
			print("SUCCESS: Saved res://scenes/levels/level_2.tscn")
		else:
			printerr("ERROR: Failed to save scene, code: ", err)
	else:
		printerr("ERROR: Failed to pack scene, code: ", result)

	quit()

func _set_owner_recursive(node: Node, scene_root: Node) -> void:
	for child in node.get_children():
		child.owner = scene_root
		_set_owner_recursive(child, scene_root)
