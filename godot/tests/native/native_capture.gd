extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var packed := load("res://scenes/native/world_candidate.tscn") as PackedScene
	if packed == null:
		quit(1)
		return
	root.add_child(packed.instantiate())
	for frame in range(20):
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var output: String = OS.get_environment("NATIVE_CAPTURE")
	if image == null or output.is_empty() or image.get_width() != 1280 or image.get_height() != 720:
		push_error("Missing 1280x720 runtime image")
		quit(1)
		return
	quit(0 if image.save_png(output) == OK else 1)
