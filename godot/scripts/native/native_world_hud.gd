extends Control
## Presentation only: all actions route back to the world scene.
var scene
var hp: ProgressBar
var spirit: ProgressBar
var gauge: ProgressBar
var cultivation: ProgressBar
var title_label: Label
var resources: Label
var zone: Label
var target_label: Label
var target_hp: ProgressBar
var target_poise: ProgressBar
var target_panel: PanelContainer
var event_label: Label
var state_label: Label
var auto_button: Button
var pickup_button: Button
var loadout_panel: PanelContainer
var map_view: Control
var slots: Array[Button] = []
var slot_ids: Array[String] = []
var selected_slot: int = 0
var meter_values: Dictionary = {}
var icon_cache: Dictionary = {}
const GOLD = Color("#e4c58a")
const INK = Color("#101e22")
const KEYS = ["Q","1","2","3","4","R"]
const ACCENTS = [Color("#80b7bb"),Color("#89b5d0"),Color("#a4c88a"),Color("#d1ae73"),Color("#be9ed1"),Color("#e6b85e")]

func configure(owner_scene) -> void:
	scene = owner_scene
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var theme_new := Theme.new()
	theme_new.default_font_size = 14
	theme_new.set_color("font_color","Label",Color("#e9e8dc"))
	theme_new.set_color("font_color","Button",Color("#eae1cb"))
	theme_new.set_stylebox("normal","Button",_style(Color("#202a2a"),Color("#776649"),5))
	theme_new.set_stylebox("hover","Button",_style(Color("#364b4c"),GOLD,5))
	theme_new.set_stylebox("pressed","Button",_style(Color("#61553b"),GOLD,5))
	theme_new.set_stylebox("disabled","Button",_style(Color("#172329"),Color("#344047"),5))
	theme_new.set_color("font_disabled_color","Button",Color("#879294"))
	theme = theme_new
	var player := _panel(Rect2(14,14,322,118))
	var player_row := HBoxContainer.new()
	player_row.add_theme_constant_override("separation",9)
	player.add_child(player_row)
	var portrait_frame := PanelContainer.new()
	portrait_frame.custom_minimum_size=Vector2(76,76)
	portrait_frame.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	portrait_frame.add_theme_stylebox_override("panel",_style(Color("#192633"),GOLD,12))
	player_row.add_child(portrait_frame)
	var portrait := TextureRect.new()
	portrait.custom_minimum_size=Vector2(66,66)
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var portrait_path: String="res://art/native_reuse/ui/player_portrait.webp"
	if ResourceLoader.exists(portrait_path):
		portrait.texture=load(portrait_path) as Texture2D
	portrait_frame.add_child(portrait)
	var info := VBoxContainer.new()
	info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation",3)
	player_row.add_child(info)
	title_label = _label(info,"Tu sĩ · Luyện Khí",18,GOLD)
	hp = _meter(info,"HP",Color("#b3403b"))
	spirit = _meter(info,"CN",Color("#326fb0"))
	cultivation = _meter(info,"Tu Vi",Color("#ad8742"))
	resources = _label(info,"",12)
	var region := _panel(Rect2(1084,182,182,30))
	var vb := VBoxContainer.new()
	region.add_child(vb)
	zone = _label(vb,"THÔN SƠN CƯ",14,GOLD)
	zone.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	target_panel = _panel(Rect2(14,140,258,76))
	var tv := VBoxContainer.new()
	target_panel.add_child(tv)
	target_label = _label(tv,"",17,GOLD)
	target_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	target_hp = _meter(tv,"HP",Color("#b95b52"))
	target_poise = _meter(tv,"Thế",Color("#c8af72"))
	target_panel.hide()
	var mini := _panel(Rect2(1096,14,170,164))
	var mv := VBoxContainer.new()
	mini.add_child(mv)
	_label(mv,"SƠN CƯ",17,GOLD)
	map_view = preload("res://scripts/native/native_world_minimap.gd").new()
	map_view.custom_minimum_size = Vector2(148,100)
	map_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_view.scene = scene
	mv.add_child(map_view)
	var zoom := HBoxContainer.new()
	mv.add_child(zoom)
	_button(zoom,"−",func(): scene.zoom_level=maxf(0.7,scene.zoom_level-0.1))
	_button(zoom,"+",func(): scene.zoom_level=minf(1.5,scene.zoom_level+0.1))
	var right := _panel(Rect2(1028,222,238,64))
	var rv := GridContainer.new()
	rv.columns=2
	rv.add_theme_constant_override("h_separation",5)
	right.add_child(rv)
	_button(rv,"Ra bãi săn",scene._go_hunt)
	_button(rv,"Về làng",scene._return_home)
	auto_button = _button(rv,"Tự săn: TẮT",func(): scene._set_auto(not scene.combat.auto_attack))
	pickup_button = _button(rv,"Tự nhặt: BẬT",func(): scene.journey.auto_pickup=not scene.journey.auto_pickup)
	var bottom := _panel(Rect2(788,570,478,136))
	bottom.add_theme_stylebox_override("panel",_style(Color("#111a1b88"),Color("#8b764d88"),8))
	var bv := VBoxContainer.new()
	bottom.add_child(bv)
	var head := HBoxContainer.new()
	bv.add_child(head)
	state_label = _label(head,"Kiếm Đạo",15,GOLD)
	state_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(head,"Bộ kỹ năng",func(): loadout_panel.visible=not loadout_panel.visible)
	gauge = _meter(bv,"Tuyệt kỹ",Color("#d7ad55"))
	var hotbar := HBoxContainer.new()
	hotbar.add_theme_constant_override("separation",6)
	bv.add_child(hotbar)
	for i in range(6):
		var slot := Button.new()
		slot.custom_minimum_size = Vector2(64,72)
		slot.add_theme_stylebox_override("normal",_style(Color("#142b35"),GOLD,23))
		slot.add_theme_stylebox_override("hover",_style(Color("#2c4b59"),Color("#ffe4a5"),23))
		slot.add_theme_stylebox_override("pressed",_style(Color("#665334"),GOLD,23))
		slot.add_theme_stylebox_override("disabled",_style(Color("#172126"),Color("#656758"),23))
		slot.expand_icon=true
		slot.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		slot.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
		slot.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot.add_theme_font_size_override("font_size",12)
		slot.add_theme_constant_override("icon_max_width",51)
		slot.autowrap_mode = TextServer.AUTOWRAP_OFF
		slot.pressed.connect(func(): cast_slot(i))
		hotbar.add_child(slot)
		slots.append(slot)
	var left := _panel(Rect2(14,606,266,100))
	var lv := VBoxContainer.new()
	left.add_child(lv)
	_label(lv,"HÀNH TRÌNH",15,GOLD)
	event_label = _label(lv,"",14)
	event_label.custom_minimum_size.y = 28
	event_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	event_label.max_lines_visible = 2
	var buttons := HBoxContainer.new()
	lv.add_child(buttons)
	_button(buttons,"Lưu",scene._save)
	_button(buttons,"Tải",scene._load)
	_button(buttons,"Nhặt [E]",func(): scene.journey.pickup(scene.world.position,scene.world.tick_count))
	var help := _panel(Rect2(14,550,166,48))
	var hv := VBoxContainer.new()
	help.add_child(hv)
	_label(hv,"TU LUYỆN",15,GOLD)
	_button(hv,"Tiến cấp",func(): scene.message="Tiến cấp thành công" if scene.journey.breakthrough() else "Chưa đủ Tu Vi")
	loadout_panel = _panel(Rect2(418,245,444,270))
	var load_v := VBoxContainer.new()
	loadout_panel.add_child(load_v)
	_label(load_v,"BỘ KỸ NĂNG",20,GOLD)
	_label(load_v,"Công pháp · Võ kỹ · Thân pháp · Thần thông",14)
	var manuals := OptionButton.new()
	manuals.add_item("Tâm pháp: Kiếm Tâm — tích nhanh")
	manuals.add_item("Tâm pháp: Kiếm Mạch — xuyên xa")
	manuals.item_selected.connect(func(i: int):
		scene.catalog.v3_book=i
		scene.combat.v3_book=i
		if scene.selected_dao==1:
			scene._select_skill(scene.skill_selector.selected)
	)
	load_v.add_child(manuals)
	scene.dao_selector.reparent(load_v)
	scene.skill_selector.reparent(load_v)
	scene.aoe_control.reparent(load_v)
	_button(load_v,"Gán kỹ năng đã chọn vào ô 1–4",_assign_active)
	var choose := HBoxContainer.new()
	load_v.add_child(choose)
	for i in range(1,5):
		_button(choose,str(i),func(): selected_slot=i)
	_button(load_v,"Đóng",func(): loadout_panel.hide())
	loadout_panel.hide()

func _style(bg: Color,border: Color,radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.content_margin_left=8
	s.content_margin_right=8
	s.content_margin_top=3
	s.content_margin_bottom=3
	return s

func _panel(rect: Rect2) -> PanelContainer:
	var p := PanelContainer.new()
	p.position=rect.position
	p.size=rect.size
	p.add_theme_stylebox_override("panel",_style(Color("#111a1bd9"),Color("#a48b58"),5))
	add_child(p)
	return p

func _label(parent: Control,value: String,font_size: int,tint: Color=Color("#e9e8dc")) -> Label:
	var l := Label.new()
	l.text=value
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",tint)
	parent.add_child(l)
	return l

func _button(parent: Control,value: String,action: Callable) -> Button:
	var b := Button.new()
	b.text=value
	b.pressed.connect(action)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	parent.add_child(b)
	return b

func _meter_style(tint: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color=tint
	s.set_corner_radius_all(3)
	s.content_margin_top=0
	s.content_margin_bottom=0
	return s

func _meter(parent: Control,value: String,tint: Color) -> ProgressBar:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := _label(row,value,13)
	l.custom_minimum_size.x=50
	var p := ProgressBar.new()
	p.custom_minimum_size=Vector2(84,15)
	p.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	p.show_percentage=false
	p.add_theme_stylebox_override("fill",_meter_style(tint))
	p.add_theme_stylebox_override("background",_meter_style(Color("#252b2b")))
	row.add_child(p)
	var value_label := Label.new()
	value_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	value_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	value_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	value_label.add_theme_font_size_override("font_size",11)
	value_label.add_theme_color_override("font_outline_color",Color("#15191c"))
	value_label.add_theme_constant_override("outline_size",3)
	value_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	p.add_child(value_label)
	meter_values[p]=value_label
	return p

func rebuild_slots() -> void:
	slot_ids.clear()
	slot_ids.resize(6)
	slot_ids.fill("")
	if scene.selected_dao==0:
		slot_ids[0]="skill.basic_strike"
	elif scene.selected_dao==1 and scene.catalog.v3_enabled:
		slot_ids.assign(scene.catalog.V3.ids())
	else:
		var row: Dictionary=scene.catalog.data.get("daos",{}).get(scene.catalog.IDS[scene.selected_dao-1],{})
		slot_ids[0]=str(row.get("basicSkillId",""))
		var i: int=1
		for id in scene.skill_ids:
			var s: Dictionary=scene.catalog.skill(id)
			if s.get("runtimeV117",{}).get("slotClass")=="active" and i<5:
				slot_ids[i]=id
				i+=1
		slot_ids[5]=str(row.get("ultimateSkillId",""))
		for j in range(6):
			if scene.catalog.direct_packet(slot_ids[j]).is_empty():
				slot_ids[j]=""
	refresh()

func _assign_active() -> void:
	if selected_slot<1 or selected_slot>4:
		selected_slot=1
	var id: String=str(scene.combat.preview_skill.get("id",""))
	if scene.catalog.skill(id).get("runtimeV117",{}).get("slotClass")!="active":
		return
	if slot_ids.has(id):
		var previous: int=slot_ids.find(id)
		slot_ids[previous]=slot_ids[selected_slot]
	slot_ids[selected_slot]=id
	refresh()

func cast_slot(index: int) -> void:
	if index<0 or index>=slot_ids.size() or slot_ids[index].is_empty():
		return
	var id: String=slot_ids[index]
	if scene.catalog.V3.is_v3(id):
		var c=scene.combat
		var w=scene.world
		var skill: Dictionary=scene.catalog.skill(id)
		if w.position.distance_to(scene.World.SAFE)<14.0 or not c._v3_usable(skill,w.tick_count):
			return
		var target: String=c.target_id
		if not scene.spawn.actors.has(target) or not bool(scene.spawn.actors[target].alive):
			target=c.nearest(w,scene.spawn,32.0)
		if not target.is_empty():
			c.target_id=target
			c.v3_manual_id=id
			c.manual_engage=true
		return
	if id=="skill.basic_strike":
		scene.combat.preview_skill={}
		scene.combat.preview_effects.clear()
	else:
		var at: int=scene.skill_ids.find(id)
		if at<0:
			return
		scene.skill_selector.select(at)
		scene._select_skill(at)
	scene._attack_nearest()

func refresh() -> void:
	if not is_instance_valid(hp):
		return
	var c=scene.combat
	var j=scene.journey
	var w=scene.world
	var safe: bool=w.position.distance_to(scene.World.SAFE)<14.0
	zone.text="THÔN SƠN CƯ · AN TOÀN" if safe else "SƠN LÂM · BÃI SĂN"
	title_label.text="Tu sĩ  |  Luyện Khí %d" % j.realm
	hp.max_value=scene.Combat.Rules.combat_max_hp(c.player.stats)
	hp.value=float(c.player.hp)
	hp.tooltip_text="%.0f / %.0f" % [hp.value,hp.max_value]
	spirit.max_value=100
	spirit.value=float(c.player.spirit)
	spirit.tooltip_text="%.0f / 100" % spirit.value
	gauge.max_value=100
	gauge.value=c.gauge
	gauge.tooltip_text="%.0f / 100" % c.gauge
	var rows: Array=j.baseline.get("cultivation",[])
	cultivation.max_value=maxf(1.0,float(rows[j.realm].requiredTuVi)) if j.realm<rows.size() else 1.0
	cultivation.value=j.tu_vi
	resources.text="Linh Thạch %d   ·   Yêu Đan %d" % [int(j.inventory.get("resource.spirit_stone",0)),int(j.inventory.get(str(j.baseline.get("coreId","")),0))]
	state_label.text=("Kiếm Ý %d/6 · %s" % [c.v3_qi,scene.catalog.V3.BOOKS[c.v3_book]]) if scene.selected_dao==1 and scene.catalog.v3_enabled else c.core.summary(c.target_id)
	event_label.text=scene.message if safe else c.last_event
	auto_button.text="Tự săn: BẬT" if c.auto_attack else "Tự săn: TẮT"
	pickup_button.text="Tự nhặt: BẬT" if j.auto_pickup else "Tự nhặt: TẮT"
	target_panel.visible=scene.spawn.actors.has(c.target_id)
	if target_panel.visible:
		var actor: Dictionary=scene.spawn.actors[c.target_id]
		var stats: Dictionary=c.ensure_enemy(actor)
		target_label.text=str(actor.name)+(" · THẤT THẾ" if w.tick_count<int(stats.get("broken_until",0)) else "")
		target_hp.max_value=scene.Combat.Rules.combat_max_hp(stats.stats)
		target_hp.value=float(stats.hp)
		target_poise.max_value=100
		target_poise.value=float(stats.get("poise",100))
	for i in range(slots.size()):
		var id: String=slot_ids[i] if i<slot_ids.size() else ""
		var skill: Dictionary=scene.catalog.skill(id)
		var name_text: String=str(skill.get("name","Linh Kình" if id=="skill.basic_strike" else "Chưa gán"))
		var remaining: float=maxf(0.0,(int(c.skill_cooldowns.get(id,0))-w.tick_count)*0.05)
		var locked: bool=id.is_empty() or c.gauge<float(skill.get("nativeGaugeCost",0)) or float(c.player.spirit)<float(skill.get("nativeFixtureCost",0)) or c.v3_qi<int(skill.get("v3",{}).get("spend",0))
		slots[i].text=KEYS[i]+("  %.1fs" % remaining if remaining>0 else "")
		slots[i].icon=_skill_icon(id)
		slots[i].modulate=Color(0.64,0.69,0.67) if locked or remaining>0 else Color.WHITE
		slots[i].disabled=locked or remaining>0
		slots[i].tooltip_text=name_text+"\n"+str(skill.get("description",""))
		slots[i].add_theme_color_override("font_color",ACCENTS[i])
	for meter in meter_values:
		var meter_label: Label=meter_values[meter]
		meter_label.text="%.0f / %.0f" % [meter.value,meter.max_value]
	map_view.queue_redraw()

func _skill_icon(id: String) -> Texture2D:
	if icon_cache.has(id):
		return icon_cache[id]
	var path: String="res://art/native_reuse/skill_icons/"+id.get_slice(".",2)+"/"+id.get_slice(".",3)+".webp"
	if scene.catalog.V3.is_v3(id):
		path="res://art/native_reuse/skill_icons/sword/"+str(scene.catalog.skill(id).get("v3",{}).get("icon","basic"))+".webp"
	if id=="skill.basic_strike":
		path="res://art/native_reuse/skill_icons/sword/basic.webp"
	var icon: Texture2D=load(path) as Texture2D if ResourceLoader.exists(path) else null
	icon_cache[id]=icon
	return icon
