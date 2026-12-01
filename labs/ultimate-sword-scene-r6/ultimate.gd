extends Node3D
## Choreography only: imported GLB, upstream effect scenes, original texture.
const SLASH = preload("res://addons/reeboo_vfx/effects/slash.tscn")
const HIT = preload("res://addons/reeboo_vfx/effects/hit_spark.tscn")
const SPARKLE = preload("res://addons/reeboo_vfx/effects/pickup_sparkle.tscn")
const JIAN = preload("res://models/jian.glb")
const SEAL = preload("res://textures/tx_magiccircle01_512.png")
const DURATION := 4.8
const COUNT := 12
var swords: Array[Node3D] = []
var hero: Node3D
var seal: Sprite3D
var caster: Vector3
var target: Vector3
var clock := 0.0
var event_index := 0
var events := [0.12, 0.75, 1.56, 2.30, 2.95, 3.10]
@onready var camera: Camera3D = $Camera
@onready var composition: Node3D = $Composition

func _ready() -> void:
	caster = $Caster.position
	target = $Target.position
	camera.position = Vector3(10, 10, 15)
	camera.look_at(Vector3(0, 1.7, 0), Vector3.UP)
	for i in range(COUNT):
		swords.append(make_sword())
	hero = make_sword()
	seal = Sprite3D.new()
	seal.texture = SEAL
	seal.pixel_size = 0.011
	seal.rotation.x = -PI/2.0
	seal.shaded = false
	seal.no_depth_test = false
	seal.position = target + Vector3(0,0.035,0)
	composition.add_child(seal)
	seal.visible = false
	update_pose(0.0)

func make_sword() -> Node3D:
	var pivot := Node3D.new()
	composition.add_child(pivot)
	var asset := JIAN.instantiate() as Node3D
	pivot.add_child(asset)
	for n in asset.find_children("*", "Node3D", true, false):
		if String(n.name).to_lower().contains("scabbard"):
			(n as Node3D).visible = false
	# Center the visible imported sword meshes; never substitute primitive geometry.
	var bound := AABB()
	var found := false
	for child in asset.find_children("*","MeshInstance3D",true,false):
		var mesh := child as MeshInstance3D
		if not mesh.is_visible_in_tree() or mesh.mesh == null:
			continue
		var local_bound := pivot.global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb()
		if found:
			bound = bound.merge(local_bound)
		else:
			bound = local_bound
			found = true
	assert(found, "Imported Jian has no visible mesh")
	asset.position = -bound.get_center()
	pivot.visible = false
	return pivot

func smooth(a: float,b: float,t: float) -> float:
	return smoothstep(a,b,t)

func spawn_fx(scene: PackedScene, at: Vector3, size: float, rotation_y: float = 0.0) -> void:
	var fx := scene.instantiate() as Node3D
	fx.position = at
	fx.rotation.y = rotation_y
	fx.scale = Vector3.ONE * size
	composition.add_child(fx)

func cue(i: int) -> void:
	match i:
		0:
			spawn_fx(SPARKLE,caster+Vector3(0,0.7,0),2.0)
		1:
			spawn_fx(SPARKLE,caster+Vector3(0,1.2,0),2.4)
		2:
			spawn_fx(SLASH,caster,2.0,0.1)
		3:
			spawn_fx(SPARKLE,target+Vector3(0,3.3,0),2.0)
		4:
			spawn_fx(HIT,target,3.2)
		5:
			spawn_fx(SLASH,target,2.7,0.7)
			spawn_fx(HIT,target+Vector3(0.35,0,0.1),1.4)

func update_pose(t: float) -> void:
	var appear := smooth(0.65,1.12,t)
	var converge := smooth(1.55,2.34,t)
	var vanish := 1.0-smooth(2.07,2.35,t)
	var focus := target + Vector3(0,4.8,0)
	for i in range(COUNT):
		var s := swords[i]
		var phase := TAU*float(i)/float(COUNT)+t*1.25
		var radius := (1.0+1.75*appear)*(1.0-0.16*float(i%2))
		var orbit := caster+Vector3(cos(phase)*radius,1.4+0.48*sin(phase*2.0)+float(i%2)*0.55,sin(phase)*radius)
		s.visible = appear*vanish > 0.03
		s.position = orbit.lerp(focus,converge)
		s.rotation = Vector3(0,-phase-PI/2.0,-0.30-converge*0.8)
		s.scale = Vector3.ONE * maxf(0.001,1.12*appear*vanish)
	var form := smooth(2.05,2.40,t)
	var descent := pow(clampf((t-2.54)/0.41,0.0,1.0),2.4)
	var fade := 1.0-smooth(3.02,3.42,t)
	hero.visible = form*fade > 0.02
	hero.scale = Vector3.ONE * maxf(0.001,5.5*form*fade)
	hero.rotation = Vector3(0,0,-PI/2.0)
	hero.position = Vector3(target.x,lerpf(6.4,2.1,descent),target.z)
	var opacity := smooth(1.80,2.46,t)*(1.0-smooth(3.15,4.25,t))
	seal.visible = opacity > 0.005
	seal.modulate = Color(0.38,0.90,0.71,opacity*0.73)
	seal.rotation.y = t*0.30
	var pulse := 1.0 + 0.12*smooth(2.95,3.15,t)
	seal.scale = Vector3.ONE*pulse

func _process(delta: float) -> void:
	clock += delta
	if clock >= DURATION:
		clock = fmod(clock,DURATION)
		event_index = 0
	while event_index < events.size() and clock >= events[event_index]:
		cue(event_index)
		event_index += 1
	update_pose(clock)
