extends RefCounted
const Effects = preload("res://scripts/effects.gd")
## v0.13 graphics pass (looks only - no physics, no camera, no gameplay change):
## per-world colour grade, a hazy extra parallax layer made from the existing mid backdrop, light
## particles, a softer world-tinted vignette, a coin glint + halo, and varied ground edges.
## Everything is decoration: no collision shapes, nothing the player or the enemies touch.

## per display-world: grade (CanvasModulate on the world), haze colour, particle kind, particle colour,
## vignette colour, ground-decor colour
const LOOK := [
	{"grade": Color(1.0, 0.99, 0.95), "haze": Color(0.78, 0.9, 0.85), "fx": "pollen", "fxc": Color(1.0, 0.95, 0.6), "vig": Color(0.06, 0.1, 0.04), "tuft": Color(0.3, 0.56, 0.2)},   # شمال و تهران
	{"grade": Color(1.0, 0.97, 0.92), "haze": Color(0.86, 0.84, 0.78), "fx": "dust", "fxc": Color(0.95, 0.88, 0.72), "vig": Color(0.1, 0.07, 0.03), "tuft": Color(0.42, 0.52, 0.22)},   # جاده
	{"grade": Color(1.0, 0.98, 0.97), "haze": Color(0.86, 0.88, 0.95), "fx": "petals", "fxc": Color(1.0, 0.78, 0.84), "vig": Color(0.08, 0.05, 0.08), "tuft": Color(0.34, 0.55, 0.24)},  # ترکیه
	{"grade": Color(1.0, 0.95, 0.88), "haze": Color(0.92, 0.84, 0.7), "fx": "dust", "fxc": Color(0.98, 0.86, 0.66), "vig": Color(0.12, 0.07, 0.02), "tuft": Color(0.55, 0.52, 0.25)},    # سوریه
	{"grade": Color(0.95, 0.98, 1.0), "haze": Color(0.86, 0.92, 1.0), "fx": "snow", "fxc": Color(1.0, 1.0, 1.0), "vig": Color(0.04, 0.07, 0.12), "tuft": Color(0.36, 0.5, 0.3)},       # آذربایجان
	{"grade": Color(1.0, 0.96, 0.9), "haze": Color(0.95, 0.86, 0.72), "fx": "heat", "fxc": Color(1.0, 0.9, 0.62), "vig": Color(0.12, 0.06, 0.02), "tuft": Color(0.5, 0.55, 0.22)},      # خوزستان
	{"grade": Color(0.97, 1.0, 1.0), "haze": Color(0.78, 0.92, 0.95), "fx": "sparkle", "fxc": Color(0.85, 1.0, 1.0), "vig": Color(0.02, 0.08, 0.1), "tuft": Color(0.45, 0.58, 0.28)},  # هرمزگان
	{"grade": Color(0.95, 0.96, 1.0), "haze": Color(0.55, 0.6, 0.8), "fx": "stars", "fxc": Color(0.85, 0.9, 1.0), "vig": Color(0.02, 0.02, 0.08), "tuft": Color(0.5, 0.5, 0.55)},      # فضا
	{"grade": Color(1.0, 0.94, 0.86), "haze": Color(0.95, 0.8, 0.64), "fx": "sand", "fxc": Color(0.95, 0.78, 0.55), "vig": Color(0.14, 0.06, 0.02), "tuft": Color(0.55, 0.45, 0.25)},   # کرمان
	{"grade": Color(1.0, 0.98, 0.94), "haze": Color(0.88, 0.9, 0.92), "fx": "pollen", "fxc": Color(1.0, 0.92, 0.7), "vig": Color(0.08, 0.06, 0.04), "tuft": Color(0.36, 0.55, 0.24)},  # اصفهان
	{"grade": Color(1.0, 0.97, 0.9), "haze": Color(0.92, 0.86, 0.76), "fx": "dust", "fxc": Color(1.0, 0.9, 0.7), "vig": Color(0.1, 0.06, 0.03), "tuft": Color(0.48, 0.52, 0.24)},      # فارس
	{"grade": Color(0.98, 1.0, 0.95), "haze": Color(0.78, 0.92, 0.82), "fx": "pollen", "fxc": Color(0.95, 1.0, 0.7), "vig": Color(0.04, 0.1, 0.04), "tuft": Color(0.28, 0.58, 0.22)},  # گلستان
]

const COIN_SHADER := """
shader_type canvas_item;
// a soft diagonal glint sweeps over every coin once in a while (one shared material)
void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float t = mod(TIME * 0.55, 2.2) - 0.6;
	float d = abs((UV.x + UV.y) * 0.5 - t);
	float g = smoothstep(0.14, 0.0, d) * 0.55;
	c.rgb += vec3(g) * c.a;
	COLOR = c;
}
"""

static var _coin_mat: ShaderMaterial
static var _halo_mat: CanvasItemMaterial


static func look_for(wi: int) -> Dictionary:
	return LOOK[clampi(wi, 0, LOOK.size() - 1)]


## Applies the whole look to a level (called once from level._ready, after its own build).
static func apply(level: Node) -> Dictionary:
	var wi: int = Game.world_of_id(level.level_id())
	var lk := look_for(wi)
	var made := {"world": wi, "grade": false, "haze": false, "fx": "", "coins": 0, "decor": 0}
	if not level.NIGHT:   # a night level keeps its own blue CanvasModulate
		var cm := CanvasModulate.new()
		cm.name = "WorldGrade"
		cm.color = lk.grade
		level.add_child(cm)
		made.grade = true
	if wi != 7:   # space keeps its clean black sky
		made.haze = _add_haze(level, lk)
	if not Game.screenshot_mode:   # screenshots stay deterministic
		made.fx = _add_particles(level, lk)
	else:
		made.fx = "off"
	_tint_vignette(level, lk)
	made.coins = _coin_glow(level)
	made.decor = _ground_decor(level, lk, wi)
	if level.NIGHT:
		made.night = _night_lights(level)
	return made


## v0.13.1 night levels: a soft moonlit light around Naghi and brighter coin halos (looks only).
static func _night_lights(level: Node) -> bool:
	for spr in level._coin_sprs:
		var h: Node = spr.get_node_or_null("Halo") if spr != null else null
		if h:
			h.scale = Vector2(2.0, 2.0)
			h.modulate = Color(1, 1, 1, 0.6)
	var pl: Node = level.get("player")
	if pl == null:
		return false
	var l := PointLight2D.new()
	l.name = "NightLight"
	l.texture = Effects.glow_texture(Color(1, 1, 1), 128)
	l.texture_scale = 5.0
	l.energy = 0.5
	l.color = Color(1.0, 0.94, 0.82)
	l.position = Vector2(0, -80)
	pl.add_child(l)
	return true


## A third, far-hazy copy of the mid backdrop between the far image and the mid hills (depth).
static func _add_haze(level: Node, lk: Dictionary) -> bool:
	var tex: Texture2D = load("res://assets/bg/bg_mid.png")
	if tex == null:
		return false
	var p := Parallax2D.new()
	p.name = "HazeParallax"
	p.scroll_scale = Vector2(0.24, 1.0)
	var k := 0.8
	p.repeat_size = Vector2(tex.get_width() * k, 0)
	p.repeat_times = 3
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.scale = Vector2(k, k)
	s.flip_h = true   # not the same silhouette as the mid layer in front of it
	s.position = Vector2(-300, level.GY - tex.get_height() * k - 30.0)
	s.modulate = Color(lk.haze, 0.55)
	p.add_child(s)
	level.add_child(p)
	# put it right after the far backdrop(s), i.e. behind the mid hills
	var idx := 0
	for c in level.get_children():
		if c is Parallax2D and c != p:
			idx = c.get_index()
			if c.scroll_scale.x >= 0.3:
				break
	level.move_child(p, idx)
	return true


static func _add_particles(level: Node, lk: Dictionary) -> String:
	var cl := CanvasLayer.new()
	cl.name = "WorldParticles"
	cl.layer = 4   # over the world, under the vignette (5) and the HUD (10)
	var p := CPUParticles2D.new()
	p.name = "Motes"
	p.position = Vector2(640, -20)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(720, 10)
	p.amount = 26
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.gravity = Vector2.ZERO
	p.direction = Vector2(-0.3, 1.0)
	p.spread = 25.0
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 45.0
	p.scale_amount_min = 0.06
	p.scale_amount_max = 0.14
	p.texture = Effects.glow_texture(Color(1, 1, 1), 64)
	var fxc: Color = lk.fxc
	p.color = Color(fxc, 0.45)
	var kind: String = "snow" if level.SNOW else lk.fx
	match kind:
		"snow":
			p.amount = 40
			p.initial_velocity_min = 40.0
			p.initial_velocity_max = 80.0
			p.scale_amount_max = 0.18
			p.color = Color(fxc, 0.7)
		"dust", "sand", "heat":   # drifting sideways near the ground
			p.position = Vector2(1300, 450)
			p.emission_rect_extents = Vector2(10, 260)
			p.direction = Vector2(-1.0, -0.1)
			p.initial_velocity_min = 30.0
			p.initial_velocity_max = 70.0
			p.lifetime = 22.0
			p.preprocess = 22.0
			p.color = Color(fxc, 0.3 if kind != "sand" else 0.4)
		"stars", "sparkle":   # twinkle in place
			p.position = Vector2(640, 300)
			p.emission_rect_extents = Vector2(660, 320)
			p.initial_velocity_min = 2.0
			p.initial_velocity_max = 8.0
			p.lifetime = 4.0
			p.preprocess = 4.0
			var g := Gradient.new()
			g.set_color(0, Color(fxc, 0.0))
			g.set_color(1, Color(fxc, 0.0))
			g.add_point(0.5, Color(fxc, 0.75))
			p.color = Color(1, 1, 1)
			p.color_ramp = g
		"petals":
			p.angular_velocity_min = -90.0
			p.angular_velocity_max = 90.0
			p.color = Color(fxc, 0.6)
	cl.add_child(p)
	level.add_child(cl)
	return kind


static func _tint_vignette(level: Node, lk: Dictionary) -> void:
	var v: Node = level.get_node_or_null("Vignette")
	if v == null or v.get_child_count() == 0:
		return
	var tr := v.get_child(0) as TextureRect
	if tr == null or not (tr.texture is GradientTexture2D):
		return
	var gt := tr.texture as GradientTexture2D
	var g := Gradient.new()   # softer: starts further out, ends a little stronger in the corners
	var vc: Color = lk.vig
	g.set_color(0, Color(vc, 0.0))
	var k := 0.55 if level.NIGHT else 1.0   # v0.13.1: a softer vignette at night
	g.set_color(1, Color(vc, 0.34 * k))
	g.add_point(0.58, Color(vc, 0.0))
	g.add_point(0.82, Color(vc, 0.12 * k))
	gt.gradient = g


static func _coin_glow(level: Node) -> int:
	if _coin_mat == null:
		var sh := Shader.new()
		sh.code = COIN_SHADER
		_coin_mat = ShaderMaterial.new()
		_coin_mat.shader = sh
		_halo_mat = CanvasItemMaterial.new()
		_halo_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var halo_tex: Texture2D = Effects.glow_texture(Color(1.0, 0.8, 0.3), 64)
	var n := 0
	for spr in level._coin_sprs:
		if spr == null or spr.has_node("Halo"):
			continue
		spr.material = _coin_mat
		var h := Sprite2D.new()
		h.name = "Halo"
		h.texture = halo_tex
		h.material = _halo_mat
		h.show_behind_parent = true
		h.scale = Vector2(1.5, 1.5)
		h.modulate = Color(1, 1, 1, 0.35)
		spr.add_child(h)
		n += 1
	return n


## Small tufts, flowers, pebbles and pit-edge lips along the ground (deterministic per level).
static func _ground_decor(level: Node, lk: Dictionary, wi: int) -> int:
	var tex: String = level.GROUND_TEX
	var kind := "grass"
	if tex.find("moon") >= 0 or tex.find("mars") >= 0 or wi == 7:
		kind = "rock"
	elif tex.find("sand") >= 0 or wi == 8:
		kind = "dry"
	elif level.SNOW:
		kind = "snow"
	var rng := RandomNumberGenerator.new()
	rng.seed = 7919 * level.level_id() + 13
	var items: Array = []   # [x, type]
	for seg in level.GROUND:
		var a := float(seg[0])
		var b := float(seg[1])
		if b - a < 120.0:
			continue
		if a > 0.0:
			items.append([a + 6.0, "lip_l"])
		if b < level.LEVEL_END - 10.0:
			items.append([b - 6.0, "lip_r"])
		var x := a + rng.randf_range(80.0, 260.0)
		while x < b - 60.0:
			if not level.in_sea(x):
				items.append([x, kind if rng.randf() < 0.8 else ("flower" if kind == "grass" else "pebble")])
			x += rng.randf_range(220.0, 520.0)
	# chunks of 2400 px so the renderer can cull off-screen decor
	var chunks := {}
	for it in items:
		var ck := int(float(it[0]) / 2400.0)
		if not chunks.has(ck):
			chunks[ck] = []
		chunks[ck].append(it)
	for ck in chunks:
		var d := DecorChunk.new()
		d.items = chunks[ck]
		d.gy = level.GY
		d.tuft = lk.tuft
		d.soil = level.SOIL_COLOR
		d.seed_base = level.level_id() * 31 + int(ck)
		d.z_index = 2
		level._world.add_child(d)
	return items.size()


class DecorChunk extends Node2D:
	var items: Array = []
	var gy := 600.0
	var tuft := Color(0.3, 0.55, 0.2)
	var soil := Color(0.33, 0.21, 0.13)
	var seed_base := 0

	func _draw() -> void:
		var r := RandomNumberGenerator.new()
		r.seed = seed_base
		for it in items:
			var x: float = it[0]
			match String(it[1]):
				"grass", "snow":
					var c := tuft if it[1] == "grass" else Color(0.92, 0.95, 1.0)
					for k in 3:
						var bx := x + (k - 1) * 7.0
						var h := r.randf_range(9.0, 16.0)
						draw_colored_polygon(PackedVector2Array([Vector2(bx - 3, gy + 2), Vector2(bx + (k - 1) * 3.0, gy - h), Vector2(bx + 3, gy + 2)]), c.darkened(0.08 * k))
				"dry":
					for k in 4:
						var bx := x + (k - 1.5) * 6.0
						draw_line(Vector2(bx, gy + 2), Vector2(bx + (k - 1.5) * 4.0, gy - r.randf_range(8.0, 13.0)), Color(0.62, 0.5, 0.28), 2.0)
				"flower":
					draw_line(Vector2(x, gy + 2), Vector2(x, gy - 12), tuft, 2.0)
					var fc: Color = [Color(1, 0.85, 0.3), Color(1, 0.55, 0.6), Color(0.95, 0.95, 1.0), Color(0.7, 0.6, 1.0)][r.randi() % 4]
					draw_circle(Vector2(x, gy - 14), 4.0, fc)
					draw_circle(Vector2(x, gy - 14), 1.6, Color(1, 0.95, 0.5))
				"rock", "pebble":
					var w := r.randf_range(7.0, 13.0)
					draw_colored_polygon(PackedVector2Array([Vector2(x - w, gy + 3), Vector2(x - w * 0.6, gy - w * 0.6), Vector2(x + w * 0.4, gy - w * 0.75), Vector2(x + w, gy + 3)]), soil.lightened(0.25))
					draw_line(Vector2(x - w * 0.5, gy - w * 0.55), Vector2(x + w * 0.3, gy - w * 0.7), soil.lightened(0.45), 1.5)
				"lip_l", "lip_r":   # a small crumbly soil lip hanging over the pit edge
					var sx := -1.0 if it[1] == "lip_l" else 1.0
					var pts := PackedVector2Array([Vector2(x, gy + 4), Vector2(x + sx * 14.0, gy + 8), Vector2(x + sx * 9.0, gy + 18), Vector2(x + sx * 3.0, gy + 26), Vector2(x - sx * 6.0, gy + 20)])
					draw_colored_polygon(pts, soil.darkened(0.15))
					draw_circle(Vector2(x + sx * 7.0, gy + 30), 2.5, soil.darkened(0.25))
