extends RefCounted
## v0.13 wardrobe («کمد لباس»): every outfit is one of the three drawn sprite sets (the red singlet,
## the blue singlet, the suit) plus a recolour shader, and an optional small hat drawn over the head.
## No new sprite sheets (APK size). Outfits are NEVER bought with coins: they come from stars,
## achievements, the login streak, rewarded ads (3 ads each), tickets or the full version.
##
## Game.outfit == "" means «پیش‌فرض دنیا»: each world dresses Naghi for the place (WORLD_DEFAULT; a
## snowy / icy level wears the کاپشن). A chosen outfit is worn everywhere, except the Khuzestan
## levels that keep their own suit (level.HERO_SKIN, part of their story).

## display world -> default outfit id. World 1 (North) = دوبنده, Azerbaijan = everyday clothes,
## Khuzestan = suit (its levels already say so through HERO_SKIN), space = spacesuit.
const WORLD_DEFAULT := {0: "classic", 1: "classic", 2: "classic", 3: "classic", 4: "everyday", 5: "suit",
	6: "classic", 7: "spacesuit", 8: "classic", 9: "classic", 10: "classic", 11: "classic"}
const COLD_DEFAULT := "kapshan"

## base: "" (red singlet sprites) | "blue" | "suit"; mode: 0 as drawn, 1 recolour the singlet,
## 2 recolour the suit (col = jacket, col2 = trousers, tie = tie colour); hat: a hat drawn over the head.
## unlock: free | tickets n | stars n | ach <id> | ads n | streak | full
const ITEMS := {
	# --- the world outfits (free)
	"classic": {"name": "دوبندهٔ قرمز", "slot": "outfit", "base": "", "mode": 0, "unlock": ["free"]},
	"everyday": {"name": "لباس روزمره", "slot": "outfit", "base": "suit", "mode": 2, "col": Color(0.5, 0.36, 0.22), "col2": Color(0.22, 0.26, 0.36), "tie": Color(0.92, 0.9, 0.84), "unlock": ["free"]},
	"kapshan": {"name": "کاپشن", "slot": "outfit", "base": "suit", "mode": 3, "col": Color(0.86, 0.2, 0.16), "col2": Color(0.2, 0.21, 0.25), "tie": Color(0.25, 0.25, 0.28), "hat": "beanie", "unlock": ["free"]},
	"suit": {"name": "کت‌وشلوار", "slot": "outfit", "base": "suit", "mode": 0, "unlock": ["free"]},
	"spacesuit": {"name": "لباس فضانوردی", "slot": "outfit", "base": "suit", "mode": 2, "col": Color(0.9, 0.91, 0.94), "col2": Color(0.82, 0.83, 0.87), "tie": Color(1.0, 0.5, 0.12), "hat": "helmet", "unlock": ["free"]},
	# --- extra outfits
	"blue": {"name": "دوبندهٔ آبی", "slot": "outfit", "base": "blue", "mode": 0, "unlock": ["tickets", 3]},
	"green": {"name": "دوبندهٔ سبز", "slot": "outfit", "base": "", "mode": 1, "col": Color(0.12, 0.55, 0.22), "unlock": ["stars", 25]},
	"yellow": {"name": "دوبندهٔ زرد", "slot": "outfit", "base": "", "mode": 1, "col": Color(0.95, 0.78, 0.1), "unlock": ["ach", "souvenirs10"]},
	"black": {"name": "دوبندهٔ مشکی", "slot": "outfit", "base": "", "mode": 1, "col": Color(0.16, 0.16, 0.18), "unlock": ["tickets", 4]},
	"purple": {"name": "دوبندهٔ بنفش", "slot": "outfit", "base": "", "mode": 1, "col": Color(0.45, 0.2, 0.65), "unlock": ["tickets", 4]},
	"orange": {"name": "دوبندهٔ نارنجی", "slot": "outfit", "base": "", "mode": 1, "col": Color(1.0, 0.5, 0.08), "unlock": ["ads", 3]},
	"gold": {"name": "دوبندهٔ طلایی", "slot": "outfit", "base": "", "mode": 1, "col": Color(1.0, 0.8, 0.25), "unlock": ["stars", 153]},
	"champion": {"name": "دوبندهٔ قهرمانی (سفید)", "slot": "outfit", "base": "", "mode": 1, "col": Color(0.96, 0.96, 0.98), "unlock": ["full"]},
	"suit_white": {"name": "کت‌وشلوار سفید", "slot": "outfit", "base": "suit", "mode": 2, "col": Color(0.92, 0.92, 0.9), "col2": Color(0.9, 0.9, 0.88), "tie": Color(0.85, 0.12, 0.12), "unlock": ["stars", 80]},
	"suit_gray": {"name": "کت‌وشلوار طوسی", "slot": "outfit", "base": "suit", "mode": 2, "col": Color(0.5, 0.52, 0.56), "col2": Color(0.42, 0.44, 0.48), "tie": Color(0.2, 0.35, 0.75), "unlock": ["tickets", 5]},
	"kapshan_blue": {"name": "کاپشن آبی", "slot": "outfit", "base": "suit", "mode": 3, "col": Color(0.18, 0.45, 0.88), "col2": Color(0.2, 0.21, 0.25), "tie": Color(0.25, 0.25, 0.28), "unlock": ["ach", "no_hit10"]},
	"everyday_green": {"name": "ژاکت سبز", "slot": "outfit", "base": "suit", "mode": 2, "col": Color(0.25, 0.45, 0.28), "col2": Color(0.3, 0.27, 0.22), "tie": Color(0.92, 0.9, 0.84), "unlock": ["ads", 3]},
	# --- hats (worn over any outfit; "" = none)
	"hat_namad": {"name": "کلاه نمدی", "slot": "hat", "hat": "namad", "unlock": ["stars", 50]},
	"hat_kasket": {"name": "کلاه کاسکت", "slot": "hat", "hat": "kasket", "unlock": ["stars", 120]},
	"hat_beanie": {"name": "کلاه بافتنی", "slot": "hat", "hat": "beanie", "unlock": ["tickets", 2]},
	"hat_araghchin": {"name": "عرقچین", "slot": "hat", "hat": "araghchin", "unlock": ["tickets", 2]},
	"hat_cap": {"name": "کلاه کپ", "slot": "hat", "hat": "cap", "unlock": ["ach", "world1"]},
	"hat_straw": {"name": "کلاه حصیری", "slot": "hat", "hat": "straw", "unlock": ["ach", "three_star10"]},
	"hat_crown": {"name": "تاج طلایی", "slot": "hat", "hat": "crown", "unlock": ["streak"]},
}

## v0.13.1: head anchor of every pose = (centre of the hair, top of the hair), x from the sprite centre
## (facing right), y from its feet, measured from the sprites (tools: alpha rows of hero_*.png). Eyes sit
## ~17 px below the anchor, so hats keep their lower edge above +13.
const HEAD := {
	"": {"idle": Vector2(4, -190), "run1": Vector2(0, -184), "run2": Vector2(12, -182), "run3": Vector2(12, -190), "run4": Vector2(7, -190), "run5": Vector2(4, -183), "run6": Vector2(16, -181), "run7": Vector2(8, -188), "run8": Vector2(5, -188), "jump": Vector2(1, -167), "fall": Vector2(-32, -154), "hurt": Vector2(-30, -181), "victory": Vector2(0, -188), "ride": Vector2(-20, -149)},
	"suit": {"idle": Vector2(6, -190), "run1": Vector2(4, -184), "run2": Vector2(-2, -182), "run3": Vector2(13, -190), "run4": Vector2(4, -190), "run5": Vector2(3, -183), "run6": Vector2(16, -181), "run7": Vector2(4, -188), "run8": Vector2(5, -188), "jump": Vector2(-2, -167), "fall": Vector2(-33, -154), "hurt": Vector2(-29, -181), "victory": Vector2(-1, -188), "ride": Vector2(-24, -153)},
}
## head tilt (radians, facing right) of the leaning poses, so a hat follows the skull
const TILT := {"fall": -0.35, "hurt": -0.3, "jump": 0.05, "run6": 0.08, "run2": 0.06}
## v0.13.2: the recolour skips only the head (an ellipse around the face + the hair above it), not a
## horizontal band, so an arm raised above the head (jump, victory, fall) is recoloured with the rest.
## Half-width of that ellipse per pose (the tilted heads are wider); default 23 px of the 170x200 sprite.
const HEAD_RX := {"hurt": 26.0, "fall": 25.0}
## where the trousers start in each pose: [y at the sprite centre, slope] in sprite px (default 124, flat)
const LEGS := {"jump": Vector2(131, 0), "fall": Vector2(131, -0.75)}

const SHADER := """
shader_type canvas_item;
uniform int mode = 0;
uniform vec4 col : source_color = vec4(1.0);
uniform vec4 col2 : source_color = vec4(1.0);
uniform vec4 tie : source_color = vec4(1.0);
uniform vec2 head = vec2(85.0, 40.0);   // v0.13.2: face centre, sprite px (the head is never recoloured)
uniform vec2 head_r = vec2(23.0, 22.0); // its half-size
uniform vec2 legs = vec2(124.0, 0.0);   // trousers below y = legs.x + legs.y * (x - 85), sprite px
varying vec4 vcol;          // v0.13.1: the modulate only (fragment COLOR already holds the texture)
void vertex() {
	vcol = COLOR;
}
vec3 hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1e-10)), d / (q.x + 1e-10), q.x);
}
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec3 h = hsv(c.rgb);
	vec2 px = UV / TEXTURE_PIXEL_SIZE;
	vec2 d = (px - head) / head_r;
	bool body = dot(d, d) > 1.0 && !(d.y < -0.36 && abs(d.x) < 1.15);   // outside the face and the hair
	bool low = px.y > legs.x + legs.y * (px.x - 85.0);
	if (mode == 1 && (h.x < 0.035 || h.x > 0.955) && h.y > 0.55 && h.z > 0.08 && body) {
		c.rgb = clamp(col.rgb * (h.z / 0.6), 0.0, 1.0);
	} else if (mode == 2 && body) {
		float l = dot(c.rgb, vec3(0.3, 0.59, 0.11));
		if (h.x > 0.1 && h.x < 0.19 && h.y > 0.5 && h.z > 0.5) {
			c.rgb = tie.rgb * clamp(h.z, 0.6, 1.0);
		} else if (l < 0.33 && c.b >= c.r - 0.03) {
			vec3 t = low ? col2.rgb : col.rgb;
			c.rgb = clamp(t * clamp(l / 0.16, 0.45, 1.45), 0.0, 1.0);
		}
	}
	else if (mode == 3 && body) {   // v0.13.1 puffer jacket: zipped over the shirt + tie, quilted
		float l = dot(c.rgb, vec3(0.3, 0.59, 0.11));
		bool tiepx = h.x > 0.1 && h.x < 0.19 && h.y > 0.5 && h.z > 0.5;
		bool shirt = !low && h.y < 0.35 && h.z > 0.55;
		if (!low && (tiepx || shirt)) {
			c.rgb = col.rgb * 1.08;
		} else if (l < 0.33 && c.b >= c.r - 0.03) {
			if (low) {
				c.rgb = clamp(col2.rgb * clamp(l / 0.16, 0.45, 1.45), 0.0, 1.0);
			} else {
				float q = 0.8 + 0.2 * smoothstep(0.0, 0.5, abs(fract(UV.y * 22.0) - 0.5));
				c.rgb = clamp(col.rgb * clamp(l / 0.14, 0.72, 1.5) * q, 0.0, 1.0);
			}
		}
	}
	COLOR = c * vcol;   // v0.13.1: was c * COLOR = texture twice, which darkened every recoloured outfit
}
"""

static var _shader: Shader


static func def_of(id: String) -> Dictionary:
	return ITEMS.get(id, ITEMS.classic)


## The outfit id a level dresses Naghi in: the chosen one, else the world's (snow / ice = کاپشن).
static func resolve(level) -> String:
	var o: String = Game.outfit
	if o != "" and ITEMS.has(o) and Game.item_unlocked(o):
		return o
	if level == null:
		return "classic"
	if level.SNOW or not level.ICE.is_empty():
		return COLD_DEFAULT
	return WORLD_DEFAULT.get(Game.world_of_id(level.level_id()), "classic")


static func prefix_of(id: String) -> String:
	var b: String = def_of(id).get("base", "")
	return b + "_" if b != "" else ""


static func material_of(id: String) -> ShaderMaterial:
	var d := def_of(id)
	if int(d.get("mode", 0)) == 0:
		return null
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("mode", int(d.mode))
	m.set_shader_parameter("col", d.get("col", Color.WHITE))
	m.set_shader_parameter("col2", d.get("col2", Color.WHITE))
	m.set_shader_parameter("tie", d.get("tie", Color.WHITE))
	return m


## Persian line telling how an item is unlocked.
static func unlock_text(id: String) -> String:
	var u: Array = def_of(id).unlock
	match str(u[0]):
		"free":
			return "رایگان"
		"tickets":
			return "%s بلیت" % Game.fa(int(u[1]))
		"stars":
			return "با %s ستاره باز می‌شود" % Game.fa(int(u[1]))
		"ach":
			return "جایزهٔ دستاورد «%s»" % str(Game.ACHIEVEMENTS.get(str(u[1]), {}).get("name", "?"))
		"ads":
			return "با دیدن %s تبلیغ باز می‌شود" % Game.fa(int(u[1]))
		"streak":
			return "جایزهٔ روز هفتمِ ورود پشت‌سرهم"
		"full":
			return "ویژهٔ نسخهٔ کامل"
	return ""


## A hat drawn over the head; follows the pose and the facing of the sprite.
class HatOverlay extends Node2D:
	var hat := ""
	var base := ""
	var spr: AnimatedSprite2D
	var anchors: Dictionary = {}

	func _process(_d: float) -> void:
		if spr == null or anchors.is_empty():
			return
		var key := str(spr.animation)
		if key == "run":
			key = "run%d" % (spr.frame + 1)
		var a: Vector2 = anchors.get(key, anchors.idle)
		var f := -1.0 if spr.flip_h else 1.0
		position = Vector2(a.x * f, a.y) + spr.offset + Vector2(0, 100)   # origin = top of the hair
		scale.x = f
		rotation = float(TILT.get(key, 0.0)) * f
		var m := spr.material as ShaderMaterial
		if m != null:   # keep the hair and the face out of the recolour, whatever the pose
			m.set_shader_parameter("head", head_centre(key, a))
			m.set_shader_parameter("head_r", Vector2(float(HEAD_RX.get(key, 23.0)), 22.0))
			m.set_shader_parameter("legs", LEGS.get(key, Vector2(124, 0)))

	## centre of the face in sprite px (texture space, facing right): 20 px below the top of the hair,
	## turned with the head
	static func head_centre(key: String, a: Vector2) -> Vector2:
		var t := float(TILT.get(key, 0.0))
		return Vector2(85.0 + a.x - sin(t) * 20.0, 200.0 + a.y + cos(t) * 20.0)

	## v0.13.1 hats, painted style: dark outline, base, shade on the back, highlight on the front.
	## Local space: y = 0 at the top of the hair, +x = the way Naghi faces; eyes at y ~ +17, so every
	## hat ends above +13 (the forehead).
	func _draw() -> void:
		match hat:
			"beanie":
				_beanie(Color(0.84, 0.17, 0.15))
			"namad":   # rounded felt cylinder
				var c := Color(0.6, 0.47, 0.33)
				var pts := PackedVector2Array([Vector2(-20, 11), Vector2(-19, -5)])
				pts.append_array(_arc(Vector2(0, -5), 19.0, 9.0, PI, TAU, 10))
				pts.append_array(PackedVector2Array([Vector2(20, 11)]))
				_shape(pts, c)
				_shade(PackedVector2Array([Vector2(-20, 11), Vector2(-19, -5), Vector2(-10, -12), Vector2(-12, 11)]), c.darkened(0.25))
				draw_line(Vector2(-19, 6), Vector2(20, 6), c.darkened(0.35), 2.5)
				draw_line(Vector2(8, -8), Vector2(10, 3), Color(1, 1, 1, 0.18), 3.0)
			"kasket":   # flat cap, peak to the front
				var c := Color(0.42, 0.42, 0.46)
				_shape(_ell_pts(Vector2(3, 6), 22.0, 13.0, PI, TAU, 14, Vector2(25, 10), Vector2(-21, 11)), c)
				_shape(PackedVector2Array([Vector2(12, 7), Vector2(36, 8), Vector2(38, 12), Vector2(14, 13)]), c.darkened(0.2))
				_herring(c)
			"araghchin":   # embroidered skull cap on the crown
				var c := Color(0.14, 0.38, 0.55)
				_shape(_ell_pts(Vector2(0, 7), 19.0, 13.0, PI, TAU, 14, Vector2(19, 9), Vector2(-19, 9)), c)
				for i in 5:
					draw_circle(Vector2(-14 + i * 7, 4), 2.0, [Color(1, 0.85, 0.3), Color(0.92, 0.3, 0.3)][i % 2])
				draw_arc(Vector2(0, 7), 12.0, PI + 0.4, TAU - 0.4, 10, Color(1, 0.85, 0.3, 0.8), 1.5)
			"cap":   # baseball cap, visor to the front
				var c := Color(0.82, 0.12, 0.14)
				_shape(_ell_pts(Vector2(0, 8), 21.0, 18.0, PI, TAU, 14, Vector2(21, 10), Vector2(-21, 10)), c)
				_shape(PackedVector2Array([Vector2(14, 6), Vector2(40, 9), Vector2(41, 13), Vector2(15, 12)]), c.darkened(0.25))
				draw_circle(Vector2(0, -10), 2.5, c.darkened(0.3))
				draw_arc(Vector2(0, 8), 14.0, PI + 0.5, PI + 1.3, 6, Color(1, 1, 1, 0.25), 3.0)
			"straw":   # wide brim at the forehead + crown
				var c := Color(0.88, 0.76, 0.45)
				_shape(_ell_pts(Vector2(2, 10), 38.0, 6.0, 0.0, TAU, 22), c.darkened(0.08))
				_shape(_ell_pts(Vector2(0, 8), 19.0, 18.0, PI, TAU, 14, Vector2(19, 9), Vector2(-19, 9)), c)
				draw_rect(Rect2(-19, 3, 38, 5), Color(0.55, 0.2, 0.15))
				for i in 4:
					draw_line(Vector2(-14 + i * 9, -6), Vector2(-12 + i * 9, 2), c.darkened(0.2), 1.0)
			"crown":
				var c := Color(1.0, 0.8, 0.2)
				_shape(PackedVector2Array([Vector2(-18, 11), Vector2(-20, -12), Vector2(-10, -1), Vector2(0, -17), Vector2(10, -1), Vector2(20, -12), Vector2(18, 11)]), c)
				draw_rect(Rect2(-18, 5, 36, 5), c.darkened(0.2))
				draw_circle(Vector2(0, 4), 3.5, Color(0.85, 0.15, 0.2))
				for p in [Vector2(-20, -13), Vector2(0, -18), Vector2(20, -13)]:
					draw_circle(p, 2.5, Color(1, 0.95, 0.75))
			"helmet":   # glass bowl around the whole head
				var hc := Vector2(1, 22)
				draw_circle(hc, 38.0, Color(0.75, 0.88, 1.0, 0.2))
				draw_arc(hc, 38.0, 0.0, TAU, 44, Color(0.95, 0.97, 1.0, 0.9), 4.0)
				draw_arc(hc, 30.0, -2.6, -1.9, 8, Color(1, 1, 1, 0.75), 4.0)

	## knit beanie: rounded dome hugging the skull, folded ribbed cuff at the forehead, pompom
	func _beanie(c: Color) -> void:
		var dark := c.darkened(0.45)
		var dome := _ell_pts(Vector2(0, 5), 21.0, 20.0, PI, TAU, 18)
		draw_colored_polygon(_grow(dome, 1.6), dark)
		draw_colored_polygon(dome, c)
		draw_colored_polygon(_ell_pts(Vector2(-6, 5), 15.0, 17.0, PI, PI * 1.5, 8, Vector2(-6, 5)), c.darkened(0.18))   # back shade
		draw_colored_polygon(_ell_pts(Vector2(7, -5), 6.0, 5.0, 0.0, TAU, 10), c.lightened(0.22))   # highlight
		for i in range(-3, 4):   # knit ribs converging to the crown
			var x0 := i * 5.6
			var pts := PackedVector2Array()
			for k in 6:
				var t := k / 5.0
				pts.append(Vector2(x0 * (1.0 - 0.55 * t * t), 4.0 - t * (18.0 - absf(i) * 3.2)))
			draw_polyline(pts, Color(dark, 0.45), 1.3)
		var cuff := Rect2(-23, 2, 46, 11)
		draw_rect(cuff.grow(1.5), dark)
		draw_rect(cuff, c.lightened(0.1))
		draw_rect(Rect2(-23, 2, 46, 2.5), c.lightened(0.28))
		for k in 15:   # ribbing of the fold
			var x := -21.5 + k * 3.1
			draw_line(Vector2(x, 3), Vector2(x, 12.5), Color(dark, 0.5), 1.0)
		var pp := Vector2(0, -17)
		var cream := Color(0.96, 0.93, 0.87)
		draw_circle(pp, 8.0, cream.darkened(0.45))
		for o in [Vector2(-3, 1), Vector2(3, 1), Vector2(0, -3), Vector2(-2, -1), Vector2(2, 2)]:
			draw_circle(pp + o, 5.0, cream.darkened(0.12))
		draw_circle(pp + Vector2(1.5, -2), 4.0, cream)

	func _shape(pts: PackedVector2Array, c: Color) -> void:
		draw_colored_polygon(_grow(pts, 1.6), c.darkened(0.5))
		draw_colored_polygon(pts, c)
		draw_colored_polygon(_grow(pts, -4.0), c.lightened(0.1))

	func _shade(pts: PackedVector2Array, c: Color) -> void:
		draw_colored_polygon(pts, Color(c, 0.6))

	func _herring(c: Color) -> void:
		for i in 6:
			draw_line(Vector2(-16 + i * 6, 0), Vector2(-13 + i * 6, 8), c.darkened(0.25), 1.0)

	## outward offset of a convex-ish polygon from its centroid (outline / inset)
	func _grow(pts: PackedVector2Array, d: float) -> PackedVector2Array:
		var cen := Vector2.ZERO
		for p in pts:
			cen += p
		cen /= max(pts.size(), 1)
		var out := PackedVector2Array()
		for p in pts:
			var v := p - cen
			out.append(cen + v + v.normalized() * d if v.length() > 0.01 else p)
		return out

	func _arc(c: Vector2, rx: float, ry: float, a0: float, a1: float, n: int) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in n + 1:
			var t := a0 + (a1 - a0) * i / float(n)
			pts.append(c + Vector2(cos(t) * rx, sin(t) * ry))
		return pts

	## ellipse arc points, plus optional extra points closing the shape
	func _ell_pts(c: Vector2, rx: float, ry: float, a0: float, a1: float, n: int, e1 = null, e2 = null) -> PackedVector2Array:
		var pts := _arc(c, rx, ry, a0, a1, n)
		if is_equal_approx(a1 - a0, TAU):
			pts.remove_at(pts.size() - 1)
		if e1 != null:
			pts.append(e1)
		if e2 != null:
			pts.append(e2)
		return pts


## Dresses a sprite: material for the recolour, and the hat (outfit's own one, else the worn hat).
static func dress(spr: AnimatedSprite2D, id: String) -> Node2D:
	var d := def_of(id)
	spr.material = material_of(id)
	var old := spr.get_node_or_null("Hat")
	if old:
		old.free()
	var hat: String = d.get("hat", "")
	if Game.hat != "" and ITEMS.has(Game.hat) and Game.item_unlocked(Game.hat) and str(d.get("hat", "")) != "helmet":
		hat = str(ITEMS[Game.hat].hat)
	var o := HatOverlay.new()
	o.name = "Hat"
	o.hat = hat
	o.base = str(d.get("base", ""))
	o.spr = spr
	o.anchors = HEAD["suit" if o.base == "suit" else ""]
	spr.add_child(o)
	o._process(0.0)
	return o
