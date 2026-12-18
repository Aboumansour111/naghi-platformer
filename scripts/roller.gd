extends Node2D
## v0.15 world mechanic: a thing that ROLLS along the ground toward Naghi (right -> left) again and
## again inside one clear stretch of road [x0, x1] - a Mazandaran watermelon (world 1), a lorry tyre
## (world 2). Jump over it, or land on top of it for a bounce (+ a bonk). Its side costs a heart.
## Drawn in code (no new art). Data: level.gd ROLLERS = [[x0, x1, period_s, kind, phase_s]] in FINAL
## level coordinates (after the remix stretch; they are not shifted by it).

const SPEED := 280.0
var x0 := 0.0
var x1 := 0.0
var period := 4.0
var kind := "melon"
var t := 0.0
var r := 30.0
var rolling := false


func setup(a: float, b: float, per: float, k: String, phase: float) -> void:
	x0 = a
	x1 = b
	period = maxf(per, (b - a) / SPEED + 0.5)
	kind = k
	t = phase
	r = 30.0 if kind == "melon" else 34.0
	position = Vector2(x1, 600.0 - r)
	visible = false
	z_index = 3


## advance; returns "hit", "bonk" or "" for the player at feet position pp
func tick(delta: float, pp: Vector2, falling: bool) -> String:
	t += delta
	var u := fmod(t, period)
	var travel := u * SPEED
	rolling = travel <= x1 - x0
	visible = rolling
	if not rolling:
		return ""
	position.x = x1 - travel
	position.y = 600.0 - r + absf(sin(travel / 55.0)) * -4.0   # a little hop on the bumps
	rotation = -travel / r
	var dx := absf(pp.x - position.x)
	if dx < r + 14.0 and pp.y > position.y - r - 18.0 and pp.y < position.y + r + 12.0:
		if falling and pp.y < position.y - r * 0.35:
			return "bonk"
		return "hit"
	return ""


func _draw() -> void:
	if kind == "tire":
		draw_circle(Vector2.ZERO, r, Color(0.13, 0.13, 0.15))
		for i in 8:   # tread
			var a := TAU * i / 8.0
			draw_line(Vector2(cos(a), sin(a)) * (r - 7), Vector2(cos(a), sin(a)) * r, Color(0.3, 0.3, 0.33), 4.0)
		draw_circle(Vector2.ZERO, r * 0.45, Color(0.62, 0.63, 0.66))
		draw_circle(Vector2.ZERO, r * 0.18, Color(0.25, 0.25, 0.27))
		draw_arc(Vector2.ZERO, r, 0, TAU, 28, Color(0.05, 0.05, 0.06), 2.5)
	else:
		draw_circle(Vector2.ZERO, r, Color(0.2, 0.55, 0.18))
		for i in 6:   # dark stripes
			var a := TAU * i / 6.0
			var pts := PackedVector2Array()
			for k in 9:
				var s := -r + 2.0 * r * k / 8.0
				var w := sqrt(maxf(r * r - s * s, 0.0))
				pts.append(Vector2(s, 0).rotated(a) + Vector2(0, (w * 0.35) * sin(PI * k / 8.0)).rotated(a))
			draw_polyline(pts, Color(0.08, 0.3, 0.08), 4.0)
		draw_circle(Vector2(-r * 0.35, -r * 0.4), r * 0.18, Color(1, 1, 1, 0.25))   # shine
		draw_arc(Vector2.ZERO, r, 0, TAU, 28, Color(0.05, 0.2, 0.05), 2.5)
