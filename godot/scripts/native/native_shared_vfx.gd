extends RefCounted
## Presentation only. Existing 2D source sprites; no drawn geometry.
const ROOT = "res://art/candidate/vfx/shared_2d/"
const PALETTES = {
	"sword":Color(0.86,0.96,0.72),
	"fist":Color(1.0,0.69,0.36),
	"body":Color(0.90,0.76,0.43),
	"spell":Color(0.58,0.65,1.0),
	"poison":Color(0.54,0.87,0.27),
	"formation":Color(0.34,0.84,0.78),
	"artifact":Color(0.95,0.81,0.52),
	"mind":Color(0.81,0.58,0.95)
}
const CAST_TEXTURES = {
	"sword":"tx_directional_aura02_256.png",
	"fist":"tx_directional_aura02_256.png",
	"body":"tx_aura04_256.png",
	"spell":"tx_aura04_256.png",
	"poison":"tx_smoke01_256.png",
	"formation":"tx_magiccircle01_512.png",
	"artifact":"tx_glow01_128.png",
	"mind":"tx_aura04_256.png"
}
static func family(id: String) -> String:
	var key := id.get_slice(".",2)
	return key if PALETTES.has(key) else "sword"

static func cast(parent: Node2D,id: String,from: Vector2,to: Vector2,duration: float,category: String) -> void:
	var key := family(id)
	var local := key in ["body","formation","mind"] or category=="ultimate"
	var target := from if key=="body" else to
	var size := 125.0 if category=="ultimate" else (60.0 if category=="basic" else 90.0)
	var shape := Vector2(1.0,0.48) if key=="formation" else Vector2.ONE
	emit_sprite(parent,CAST_TEXTURES[key],target if local else from,target,size,clampf(duration,0.12,0.75),PALETTES[key],shape)

static func impact(parent: Node2D,id: String,at: Vector2) -> void:
	var key := family(id)
	var source := "tx_shockring02_256.png" if key in ["fist","body","formation"] else "tx_glow01_128.png"
	var ratio := Vector2(1.0,0.48) if key in ["fist","body","formation"] else Vector2.ONE
	emit_sprite(parent,source,at,at,95.0,0.25,PALETTES[key],ratio)

static func emit_sprite(parent: Node2D,file: String,from: Vector2,to: Vector2,size: float,duration: float,tint: Color,ratio: Vector2) -> void:
	var tex := load(ROOT+file) as Texture2D
	if tex==null:
		return
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.position = from
	sprite.scale = ratio*size/float(tex.get_width())
	sprite.z_index = 4
	sprite.modulate = Color(tint.r,tint.g,tint.b,0.58)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	sprite.material = mat
	parent.add_child(sprite)
	var tween := sprite.create_tween().set_parallel(true)
	tween.tween_property(sprite,"position",to,duration)
	tween.tween_property(sprite,"scale",sprite.scale*1.25,duration)
	tween.tween_property(sprite,"modulate:a",0.0,duration)
	tween.chain().tween_callback(sprite.queue_free)
