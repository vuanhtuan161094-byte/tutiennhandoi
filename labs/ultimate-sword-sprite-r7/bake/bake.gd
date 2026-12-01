extends Node3D
const JIAN = preload("res://models/jian.glb")
const SLASH = preload("res://addons/reeboo_vfx/effects/slash.tscn")
const HIT = preload("res://addons/reeboo_vfx/effects/hit_spark.tscn")
const SPARKLE = preload("res://addons/reeboo_vfx/effects/pickup_sparkle.tscn")
var viewport: SubViewport
var stage: Node3D
var camera: Camera3D
var mode := "sword"
var output := ""
var frames := 36
var index := 0
var busy := false

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	assert(args.size() == 2,"Expected bake mode and absolute output directory")
	mode = args[0]
	output = args[1]
	DirAccess.make_dir_recursive_absolute(output)
	viewport = SubViewport.new()
	viewport.size = Vector2i(512,512)
	viewport.transparent_bg = mode == "sword"
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.own_world_3d = true
	add_child(viewport)
	stage = Node3D.new()
	viewport.add_child(stage)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR if mode == "sword" else Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65,0.78,0.78)
	env.ambient_light_energy = 0.7
	world.environment = env
	stage.add_child(world)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 6.6
	stage.add_child(camera)
	camera.position = Vector3(5,4.5,8)
	camera.look_at(Vector3(0,0.65,0),Vector3.UP)
	camera.current = true
	if mode == "sword":
		frames = 1
		camera.position = Vector3(2.5,1.8,8)
		camera.look_at(Vector3.ZERO,Vector3.UP)
		camera.size = 2.7
		add_light(Vector3(-45,-35,0),Color(1,0.91,0.76),2.0)
		add_light(Vector3(-25,140,0),Color(0.35,0.85,0.75),1.3)
		build_sword()
	else:
		var source: PackedScene = SPARKLE if mode == "charge" else (HIT if mode == "hit" else SLASH)
		var fx := source.instantiate() as Node3D
		stage.add_child(fx)
		fx.position = Vector3.ZERO
		fx.set("auto_free",false)
		# Keep the original particle materials and meshes.
	set_process(true)

func add_light(rot: Vector3,tint: Color,energy: float) -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = rot
	light.light_color = tint
	light.light_energy = energy
	stage.add_child(light)

func build_sword() -> void:
	var pivot := Node3D.new()
	stage.add_child(pivot)
	var asset := JIAN.instantiate() as Node3D
	pivot.add_child(asset)
	for n in asset.find_children("*","Node3D",true,false):
		if String(n.name).to_lower().contains("scabbard"):
			(n as Node3D).visible = false
	var bounds := AABB()
	var found := false
	for child in asset.find_children("*","MeshInstance3D",true,false):
		var mesh := child as MeshInstance3D
		if not mesh.is_visible_in_tree() or mesh.mesh == null:
			continue
		var local := pivot.global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb()
		bounds = bounds.merge(local) if found else local
		found = true
	assert(found,"No imported Jian meshes")
	var length := maxf(bounds.size.x,maxf(bounds.size.y,bounds.size.z))
	assert(length > 0.001)
	asset.position = -bounds.get_center()
	pivot.scale = Vector3.ONE * (2.05/length)
	if bounds.size.x >= maxf(bounds.size.y,bounds.size.z):
		pivot.rotation.z = -PI/2.0
	elif bounds.size.z >= maxf(bounds.size.x,bounds.size.y):
		pivot.rotation.x = PI/2.0

func _process(_delta: float) -> void:
	if busy:
		return
	busy = true
	await RenderingServer.frame_post_draw
	var img := viewport.get_texture().get_image()
	var err := img.save_png(output.path_join("%03d.png" % index))
	if err != OK:
		push_error("Failed to save sprite frame")
		get_tree().quit(1)
		return
	index += 1
	if index >= frames:
		get_tree().quit()
	busy = false
