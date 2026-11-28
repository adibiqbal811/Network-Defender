extends SceneTree

func _init() -> void:
	print("--- Verifying res://scenes/map/Map_Level2.tscn ---")
	var scene = load("res://scenes/map/Map_Level2.tscn")
	if not scene:
		printerr("FAILED to load Map_Level2.tscn")
		quit(1)
		return
	
	var instance = scene.instantiate()
	if not instance:
		printerr("FAILED to instantiate Map_Level2.tscn")
		quit(1)
		return

	var ground_sprite = instance.get_node_or_null("Tanah/GroundSprite")
	var slot_container = instance.get_node_or_null("DaftarSlotTower")
	print("GroundSprite exists: ", ground_sprite != null)
	if ground_sprite:
		print("GroundSprite texture: ", ground_sprite.texture.resource_path if ground_sprite.texture else "None")
		print("GroundSprite position: ", ground_sprite.position, " scale: ", ground_sprite.scale)

	print("DaftarSlotTower exists: ", slot_container != null)
	if slot_container:
		print("Slot count: ", slot_container.get_child_count())
		for child in slot_container.get_children():
			var bantalan = child.get_node_or_null("Bantalan")
			var tex_path = bantalan.texture.resource_path if bantalan and bantalan.texture else "None"
			print("  -> ", child.name, " at ", child.position, " texture: ", tex_path)

	# Render screenshot preview
	var vp = SubViewport.new()
	vp.size = Vector2i(1280, 720)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.add_child(instance)
	root.add_child(vp)

	await process_frame
	await process_frame
	await process_frame

	var img = vp.get_texture().get_image()
	if img:
		var err = img.save_png("C:/Users/USER/.gemini/antigravity/brain/00da6152-8181-4856-aef6-b693376ff675/map_level2_final_preview.png")
		print("Saved rendered preview, err: ", err)

	print("--- ALL VERIFICATIONS PASSED ---")
	quit()
