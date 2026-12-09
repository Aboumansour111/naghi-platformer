extends RefCounted
## Static helpers for juice: soft glow textures and particle emitters.

static var _glow_cache := {}


static func glow_texture(color: Color, size := 64) -> GradientTexture2D:
	var key := "%s_%d" % [color.to_html(), size]
	if _glow_cache.has(key):
		return _glow_cache[key]
	var g := Gradient.new()
	g.set_color(0, Color(color, 1.0))
	g.set_color(1, Color(color, 0.0))
	g.add_point(0.35, Color(color, 0.55))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.0)
	t.width = size
	t.height = size
	_glow_cache[key] = t
	return t


## Landing dust burst attached to the player's feet.
static func make_dust() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = glow_texture(Color(0.93, 0.82, 0.62), 32)
	p.emitting = false
	p.one_shot = true
	p.amount = 14
	p.lifetime = 0.5
	p.explosiveness = 0.95
	p.direction = Vector2(0, -1)
	p.spread = 80.0
	p.initial_velocity_min = 80.0
	p.initial_velocity_max = 200.0
	p.gravity = Vector2(0, 300)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.3
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(26, 2)
	var c := Curve.new()
	c.add_point(Vector2(0, 1))
	c.add_point(Vector2(1, 0))
	p.scale_amount_curve = c
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 0.9))
	ramp.set_color(1, Color(1, 1, 1, 0.0))
	p.color_ramp = ramp
	return p


## One-shot burst that frees itself.
static func burst(parent: Node, pos: Vector2, color: Color, amount := 16, speed := 260.0, life := 0.6, size := 1.0, grav := 400.0) -> void:
	var p := CPUParticles2D.new()
	p.texture = glow_texture(color, 32)
	p.one_shot = true
	p.amount = amount
	p.lifetime = life
	p.explosiveness = 1.0
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, grav)
	p.scale_amount_min = 0.5 * size
	p.scale_amount_max = 1.2 * size
	var c := Curve.new()
	c.add_point(Vector2(0, 1))
	c.add_point(Vector2(1, 0))
	p.scale_amount_curve = c
	p.position = pos
	p.emitting = true
	parent.add_child(p)
	p.finished.connect(p.queue_free)


## v0.6 polish: a soft dark ellipse for contact shadows (centre alpha ~0.32, fading to 0 at the rim).
static func make_shadow(rx: float, ry: float) -> Polygon2D:
	var poly := Polygon2D.new()
	var pts := PackedVector2Array([Vector2.ZERO])
	var cols := PackedColorArray([Color(0.08, 0.05, 0.02, 0.32)])
	var n := 20
	for i in n + 1:
		var t := i * TAU / n
		pts.append(Vector2(cos(t) * rx, sin(t) * ry))
		cols.append(Color(0.08, 0.05, 0.02, 0.0))
	var idx := PackedInt32Array()
	for i in n:
		idx.append_array([0, i + 1, i + 2])
	poly.polygon = pts
	poly.vertex_colors = cols
	poly.polygons = [idx]
	poly.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	return poly
