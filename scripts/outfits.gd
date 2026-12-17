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
	"kapshan": {"name": "کاپشن", "slot": "outfit", "base": "suit", "mode": 2, "col": Color(0.78, 0.17, 0.14), "col2": Color(0.2, 0.21, 0.25), "tie": Color(0.25, 0.25, 0.28), "hat": "beanie", "unlock": ["free"]},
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
	"kapshan_blue": {"name": "کاپشن آبی", "slot": "outfit", "base": "suit", "mode": 2, "col": Color(0.15, 0.4, 0.8), "col2": Color(0.2, 0.21, 0.25), "tie": Color(0.25, 0.25, 0.28), "unlock": ["ach", "no_hit10"]},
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

## head top (x from the sprite centre, y from its feet) of every pose, measured from the sprites
const HEAD := {
	"": {"idle": Vector2(-3, -190), "run1": Vector2(-6, -182), "run2": Vector2(6, -182), "run3": Vector2(6, -190), "run4": Vector2(0, -189), "run5": Vector2(-3, -182), "run6": Vector2(9, -179), "run7": Vector2(1, -188), "run8": Vector2(-1, -188), "jump": Vector2(-7, -165), "fall": Vector2(-41, -152), "hurt": Vector2(-38, -176), "victory": Vector2(-6, -187), "ride": Vector2(-25, -147)},
	"suit": {"idle": Vector2(-1, -190), "run1": Vector2(-3, -184), "run2": Vector2(-8, -182), "run3": Vector2(7, -190), "run4": Vector2(-2, -188), "run5": Vector2(-3, -183), "run6": Vector2(10, -179), "run7": Vector2(-3, -188), "run8": Vector2(-1, -188), "jump": Vector2(2, -166), "fall": Vector2(-32, -152), "hurt": Vector2(-37, -177), "victory": Vector2(-3, -187), "ride": Vector2(-28, -153)},
}

const SHADER := """
shader_type canvas_item;
uniform int mode = 0;
uniform vec4 col : source_color = vec4(1.0);
uniform vec4 col2 : source_color = vec4(1.0);
uniform vec4 tie : source_color = vec4(1.0);
uniform float cut = 0.3;    // UV.y below the head (no recolouring of hair / face above it)
uniform float legs = 0.62;  // UV.y where the trousers start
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
	if (mode == 1 && (h.x < 0.035 || h.x > 0.955) && h.y > 0.55 && h.z > 0.08 && UV.y > cut) {
		c.rgb = clamp(col.rgb * (h.z / 0.6), 0.0, 1.0);
	} else if (mode == 2 && UV.y > cut) {
		float l = dot(c.rgb, vec3(0.3, 0.59, 0.11));
		if (h.x > 0.1 && h.x < 0.19 && h.y > 0.5 && h.z > 0.5) {
			c.rgb = tie.rgb * clamp(h.z, 0.6, 1.0);
		} else if (l < 0.33 && c.b >= c.r - 0.03) {
			vec3 t = UV.y > legs ? col2.rgb : col.rgb;
			c.rgb = clamp(t * clamp(l / 0.16, 0.45, 1.45), 0.0, 1.0);
		}
	}
	COLOR = c * COLOR;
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
		position = Vector2(a.x * f, a.y + 16.0) + spr.offset + Vector2(0, 100)   # +16: the hat sits on the hair
		scale.x = f
		var m := spr.material as ShaderMaterial
		if m != null:   # keep the hair and the face out of the recolour, whatever the pose
			m.set_shader_parameter("cut", clampf((a.y + 200.0 + 46.0) / 200.0, 0.0, 1.0))

	func _draw() -> void:
		match hat:
			"beanie":
				_dome(26.0, 26.0, 10.0, Color(0.85, 0.2, 0.18))
				draw_rect(Rect2(-26, 6, 52, 9), Color(0.95, 0.9, 0.85))
				draw_circle(Vector2(0, -22), 7.0, Color(0.95, 0.9, 0.85))
			"namad":
				_dome(24.0, 30.0, 12.0, Color(0.62, 0.5, 0.36))
				draw_line(Vector2(-22, 10), Vector2(22, 10), Color(0.45, 0.35, 0.24), 3.0)
			"kasket":
				_dome(26.0, 16.0, 12.0, Color(0.42, 0.42, 0.45))
				draw_colored_polygon(PackedVector2Array([Vector2(14, 8), Vector2(40, 12), Vector2(36, 16), Vector2(12, 14)]), Color(0.32, 0.32, 0.35))
			"araghchin":
				_dome(22.0, 14.0, 12.0, Color(0.15, 0.4, 0.55))
				for i in 5:
					draw_circle(Vector2(-16 + i * 8, 6), 2.2, [Color(1, 0.85, 0.3), Color(0.9, 0.3, 0.3)][i % 2])
			"cap":
				_dome(25.0, 20.0, 12.0, Color(0.82, 0.12, 0.14))
				draw_colored_polygon(PackedVector2Array([Vector2(16, 6), Vector2(46, 10), Vector2(44, 16), Vector2(14, 14)]), Color(0.7, 0.08, 0.1))
			"straw":
				draw_colored_polygon(_ellipse(Vector2(0, 12), 46.0, 8.0), Color(0.86, 0.74, 0.42))
				_dome(23.0, 20.0, 10.0, Color(0.9, 0.79, 0.48))
				draw_rect(Rect2(-23, 4, 46, 5), Color(0.55, 0.2, 0.15))
			"crown":
				var pts := PackedVector2Array([Vector2(-22, 14), Vector2(-24, -14), Vector2(-12, 0), Vector2(0, -20), Vector2(12, 0), Vector2(24, -14), Vector2(22, 14)])
				draw_colored_polygon(pts, Color(1.0, 0.8, 0.2))
				draw_circle(Vector2(0, 6), 4.0, Color(0.85, 0.15, 0.2))
			"helmet":
				var c := Vector2(2, 14)
				draw_circle(c, 42.0, Color(0.75, 0.88, 1.0, 0.22))
				draw_arc(c, 42.0, 0.0, TAU, 40, Color(0.95, 0.97, 1.0, 0.9), 4.0)
				draw_arc(c, 33.0, -2.6, -1.9, 8, Color(1, 1, 1, 0.75), 4.0)

	func _dome(w: float, h: float, y0: float, c: Color) -> void:
		var pts := PackedVector2Array()
		for i in 13:
			var t := PI + PI * i / 12.0
			pts.append(Vector2(cos(t) * w, y0 + sin(t) * h))
		draw_colored_polygon(pts, c)

	func _ellipse(c: Vector2, rx: float, ry: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in 20:
			var t := TAU * i / 20.0
			pts.append(c + Vector2(cos(t) * rx, sin(t) * ry))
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
