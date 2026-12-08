extends Node
## Dev-only visual check: renders the menu and both levels to PNG.
## Run: Godot --path <project> res://tools/capture_screenshots.tscn

const OUT_DIR := "/tmp/technically-approved-shots"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	await get_tree().process_frame

	var menu: Node = load("res://src/ui/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().create_timer(0.5).timeout
	await _snap(OUT_DIR + "/menu.png")
	menu.queue_free()
	await get_tree().process_frame

	for index in LevelDefinitions.count():
		GameManager.current_level_index = index
		var level: Node = load("res://src/levels/level.tscn").instantiate()
		add_child(level)
		await get_tree().create_timer(0.5).timeout
		level.get_workbench().show_highlight(Vector2i(3, 2), &"rocket", 1, {}, true)
		await get_tree().create_timer(0.2).timeout
		await _snap(OUT_DIR + "/level_%d_build.png" % index)
		level.debug_apply_placements(LevelDefinitions.get_level(index).get("reference_solution", []))
		await get_tree().create_timer(0.3).timeout
		await _snap(OUT_DIR + "/level_%d_solved_preview.png" % index)
		level.debug_deliver()
		await get_tree().create_timer(0.9).timeout
		await _snap(OUT_DIR + "/level_%d_sim.png" % index)
		if index == 0:
			await get_tree().create_timer(1.5).timeout
			await _snap(OUT_DIR + "/level_0_crash.png")
		level.queue_free()
		GameManager.reset_run()
		await get_tree().process_frame
		await get_tree().process_frame

	print("captured to " + OUT_DIR)
	get_tree().quit()


func _snap(path: String) -> void:
	await RenderingServer.frame_post_draw
	var texture := get_tree().root.get_texture()
	if texture == null:
		print("no viewport texture")
		return
	var image := texture.get_image()
	if image == null:
		print("no image")
		return
	image.save_png(path)
	print("saved " + path)
