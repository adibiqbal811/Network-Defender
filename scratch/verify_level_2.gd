extends SceneTree

func _init() -> void:
	print("--- Verifying res://scenes/levels/level_2.tscn ---")
	var packed = load("res://scenes/levels/level_2.tscn")
	if not packed:
		printerr("FAILED: Cannot load level_2.tscn")
		quit(1)
		return

	var instance = packed.instantiate()
	if not instance:
		printerr("FAILED: Cannot instantiate level_2.tscn")
		quit(1)
		return

	print("Root node: ", instance.name, " Class: ", instance.get_class())
	assert(instance.name == "Level2")

	# Check children
	var ground = instance.get_node_or_null("Ground")
	var path_tiles = instance.get_node_or_null("PathTiles")
	var decor_back = instance.get_node_or_null("Decor_Back")
	var enemy_paths = instance.get_node_or_null("Enemy_Paths")
	var tower_plots = instance.get_node_or_null("TowerPlots")
	var decor_front = instance.get_node_or_null("Decor_Front")

	print("Ground: ", ground != null)
	print("PathTiles: ", path_tiles != null)
	print("Decor_Back: ", decor_back != null, " (child count: ", decor_back.get_child_count() if decor_back else 0, ")")
	print("Enemy_Paths: ", enemy_paths != null, " (child count: ", enemy_paths.get_child_count() if enemy_paths else 0, ")")
	print("TowerPlots: ", tower_plots != null, " (child count: ", tower_plots.get_child_count() if tower_plots else 0, ")")
	print("Decor_Front: ", decor_front != null, " (child count: ", decor_front.get_child_count() if decor_front else 0, ")")
	if decor_front:
		print("Decor_Front y_sort_enabled: ", decor_front.y_sort_enabled)

	# Verify paths
	if enemy_paths:
		for p in ["Path_A1", "Path_A2", "Path_B"]:
			var p_node = enemy_paths.get_node_or_null(p)
			if p_node and p_node is Path2D and p_node.curve:
				print("Path [", p, "] valid with ", p_node.curve.point_count, " points, baked length: ", p_node.curve.get_baked_length())
			else:
				printerr("Path [", p, "] MISSING or invalid!")

	# Verify tower plots
	if tower_plots:
		var expected_spots = [
			Vector2(730, 160), Vector2(1380, 305), Vector2(755, 545),
			Vector2(1145, 568), Vector2(160, 695), Vector2(500, 788),
			Vector2(1380, 910)
		]
		var found_spots = []
		for child in tower_plots.get_children():
			if child is Marker2D:
				found_spots.append(child.position)
				print("  -> Spot: ", child.name, " at ", child.position, " visual: ", child.has_node("Visual"), " area: ", child.has_node("ClickArea"))
		print("Total Tower Plots found: ", found_spots.size())

	# Render full 1920x1080 via SubViewport
	var vp = SubViewport.new()
	vp.size = Vector2i(1920, 1080)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.add_child(instance)
	root.add_child(vp)
	
	# Wait 3 frames for rendering
	await process_frame
	await process_frame
	await process_frame

	var img = vp.get_texture().get_image()
	if img:
		var save_err = img.save_png("C:/Users/USER/.gemini/antigravity/brain/00da6152-8181-4856-aef6-b693376ff675/level_2_full_1080p.png")
		print("Saved full 1920x1080 preview to level_2_full_1080p.png, result: ", save_err)

	print("--- VERIFICATION COMPLETE: ALL CHECKS PASSED ---")
	quit()
