extends Node2D
## Isolated presentation harness. It has no combat, rewards, save path, or input to the game.
const VFX = preload("res://scripts/native/native_ultimate_vfx.gd")
const V3 = preload("res://scripts/native/native_v3_sword.gd")
const WORLD = preload("res://scripts/native/native_world_state.gd")
const IDLE: SpriteFrames = preload("res://art/approved/character/animation_v2/presets/character_idle_01.tres")
const GAME_BG: Texture2D = preload("res://tests/native/fixtures/ultimate_vfx_game_background.png")
const VIEW := Vector2(1280, 720)
const ACTOR_FEET := Vector2(640, 356)
const IMPACT := Vector2(530, 356)
const TICK_SECONDS := 0.05
const ROOT_ID := 901
var effect: Node2D
var elapsed := 0.0
var duration := 0.70
var end_time := 1.90
var playing := false
var speed := 1.0
var hit_previewed := false
var layer_on := {"ground":true,"atmosphere":true,"swords":true,"trails":true,"hit":true}
var backdrop: ColorRect
var game_background: TextureRect
var actor: AnimatedSprite2D
var timeline: HSlider
var status: Label
var speed_menu: OptionButton
var background_menu: OptionButton
var lab_panel: Control
var controls_visible := true

func _ready() -> void:
	y_sort_enabled=true
	get_window().content_scale_size = Vector2i(1280, 720)
	duration = float(V3.skill(V3.PREFIX+"ultimate").castTime)
	end_time = duration+1.20
	_build_backgrounds()
	_build_controls()
	_start_effect()
	set_process(true)

func _build_backgrounds() -> void:
	var bg_layer:=CanvasLayer.new()
	bg_layer.layer=-1
	add_child(bg_layer)
	var bg_root:=Control.new()
	bg_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_layer.add_child(bg_root)
	backdrop=ColorRect.new()
	backdrop.color=Color("#e9e5d8")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_root.add_child(backdrop)
	game_background=TextureRect.new()
	game_background.texture=GAME_BG
	game_background.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	game_background.stretch_mode=TextureRect.STRETCH_SCALE
	game_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_root.add_child(game_background)
	actor=AnimatedSprite2D.new()
	actor.sprite_frames=IDLE
	actor.animation=&"character_idle_01"
	actor.centered=false
	var frame:=IDLE.get_frame_texture(&"character_idle_01",0)
	actor.offset=Vector2(-frame.get_width()*0.5,-frame.get_height()*0.9375)
	actor.scale=Vector2.ONE*(80.0/maxf(1.0,float(frame.get_height())))
	actor.position=ACTOR_FEET
	actor.z_index=3
	actor.z_as_relative=false
	add_child(actor)
	actor.play()
	actor.visible=false

func _build_controls() -> void:
	var layer:=CanvasLayer.new()
	layer.layer=100
	add_child(layer)
	var panel:=PanelContainer.new()
	lab_panel=panel
	panel.position=Vector2(12,518)
	panel.size=Vector2(710,190)
	panel.custom_minimum_size=panel.size
	layer.add_child(panel)
	var column:=VBoxContainer.new()
	column.add_theme_constant_override("separation",6)
	panel.add_child(column)
	var title:=Label.new()
	title.text="THIÊN KIẾM QUY NHẤT · VFX LAB  |  isolated preview · H hides controls"
	title.add_theme_font_size_override("font_size",18)
	column.add_child(title)
	var controls:=HBoxContainer.new()
	controls.add_theme_constant_override("separation",6)
	column.add_child(controls)
	var play_button:=Button.new(); play_button.text="Play / Pause"; play_button.pressed.connect(_toggle_play); controls.add_child(play_button)
	var restart_button:=Button.new(); restart_button.text="Restart"; restart_button.pressed.connect(_restart); controls.add_child(restart_button)
	var back_button:=Button.new(); back_button.text="◀ Frame"; back_button.pressed.connect(func(): _step_frame(-1)); controls.add_child(back_button)
	var next_button:=Button.new(); next_button.text="Frame ▶"; next_button.pressed.connect(func(): _step_frame(1)); controls.add_child(next_button)
	var speed_label:=Label.new(); speed_label.text="Speed"; controls.add_child(speed_label)
	speed_menu=OptionButton.new()
	for label in ["0.25×","0.5×","1×"]: speed_menu.add_item(label)
	speed_menu.select(2); speed_menu.item_selected.connect(_on_speed); controls.add_child(speed_menu)
	var bg_label:=Label.new(); bg_label.text="Background"; controls.add_child(bg_label)
	background_menu=OptionButton.new()
	for label in ["Bright","Dark","In game"]: background_menu.add_item(label)
	background_menu.select(2); background_menu.item_selected.connect(_on_background); controls.add_child(background_menu)
	timeline=HSlider.new()
	timeline.min_value=0.0
	timeline.max_value=end_time
	timeline.step=1.0/60.0
	timeline.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	timeline.value_changed.connect(_seek)
	column.add_child(timeline)
	var layers:=HBoxContainer.new()
	layers.add_theme_constant_override("separation",12)
	column.add_child(layers)
	for pair in [["Ground seal / impact","ground"],["Ink mist","atmosphere"],["Swords","swords"],["Trails","trails"],["Actual-hit flash sample","hit"]]:
		var box:=CheckBox.new(); box.text=pair[0]; box.button_pressed=true
		var key:String=pair[1]
		box.toggled.connect(func(value:bool):
			layer_on[key]=value
			_apply_layers())
		layers.add_child(box)
	status=Label.new()
	status.text="0.000 s / %.3f s  ·  cast duration from skill runtime %.3f s" % [end_time,duration]
	column.add_child(status)

func _on_speed(index:int) -> void:
	speed=[0.25,0.5,1.0][index]

func _on_background(index:int) -> void:
	game_background.visible=index==2
	backdrop.color=[Color("#e9e5d8"),Color("#101a18"),Color("#101a18")][index]
	actor.visible=index!=2

func _toggle_play() -> void:
	if elapsed>=end_time: _restart()
	playing=not playing

func _restart() -> void:
	playing=false
	_start_effect()
	if is_instance_valid(timeline): timeline.set_value_no_signal(0.0)
	_update_status()

func _start_effect() -> void:
	if is_instance_valid(effect):
		effect.free()
	effect=VFX.new()
	effect.z_index=0
	effect.z_as_relative=false
	add_child(effect)
	elapsed=0.0
	hit_previewed=false
	var from:=ACTOR_FEET+Vector2(0,-28)
	effect.begin(ROOT_ID,from,IMPACT,0,roundi(duration/TICK_SECONDS))
	effect.set_process(false)
	_apply_layers()

func _step_frame(direction:int) -> void:
	playing=false
	_seek(clampf(elapsed+float(direction)/60.0,0.0,end_time))

func _seek(target:float) -> void:
	if not is_instance_valid(effect): return
	playing=false
	_start_effect()
	var remaining:=maxf(0.0,target)
	while remaining>0.0001 and is_instance_valid(effect):
		var step:=minf(1.0/60.0,remaining)
		_advance(step)
		remaining-=step
	elapsed=target
	if is_instance_valid(timeline): timeline.set_value_no_signal(target)
	_update_status()

func _advance(delta:float) -> void:
	if not is_instance_valid(effect): return
	elapsed=minf(end_time,elapsed+delta)
	var tick:=clampf(elapsed/TICK_SECONDS,0.0,duration/TICK_SECONDS)
	effect.update_cast(ROOT_ID,tick,ACTOR_FEET+Vector2(0,-28),IMPACT)
	if elapsed>=duration and not effect.resolved:
		effect.resolve(ROOT_ID,IMPACT)
		effect.preview_hit(IMPACT)
		hit_previewed=true
	if effect.resolved:
		effect._process(delta)
	else:
		effect._process(delta)
	_apply_layers()
	if is_instance_valid(timeline): timeline.set_value_no_signal(elapsed)
	_update_status()

func _apply_layers() -> void:
	if not is_instance_valid(effect): return
	for key in layer_on: effect.set_preview_layer(str(key),bool(layer_on[key]))

func _update_status() -> void:
	if is_instance_valid(status):
		status.text="%0.3f s / %0.3f s  ·  cast %0.3f s from V3 skill data" % [elapsed,end_time,duration]

func _process(delta:float) -> void:
	if playing:
		if elapsed>=end_time:
			playing=false
		else:
			_advance(delta*speed)

func _unhandled_key_input(event:InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_H:
			controls_visible=not controls_visible
			lab_panel.visible=controls_visible
		KEY_SPACE: _toggle_play()
		KEY_R: _restart()
		KEY_1: _on_speed(0)
		KEY_2: _on_speed(1)
		KEY_3: _on_speed(2)
		KEY_LEFT: _step_frame(-1)
		KEY_RIGHT: _step_frame(1)
