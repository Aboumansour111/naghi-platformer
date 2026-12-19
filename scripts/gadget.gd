extends Node2D
## v0.16 second world mechanics (worlds 3+), drawn in code like roller.gd (no new art).
## Data: level.gd GADGETS = [[kind, x0, x1, p, q]] in FINAL level coordinates (after the remix
## stretch; not shifted by it). One entry = one clear stretch of ground [x0, x1]:
##   "lantern" (world 3, Turkey): Turkish lanterns swing on chains every 600 px; p = swing period s,
##             q = phase. The low part of the swing costs a heart; pass when it is up on a side.
##   "pad"     (world 4, Syria): spring cushions every p px; stepping / landing on one throws Naghi up.
##   "icicle"  (world 5, Azerbaijan): icicles every p px; one shakes and drops when Naghi runs up to
##             it (keep running!), shatters, grows back. A falling one costs a heart.
##   "belt"    (world 6, Khuzestan): a sugar-cane conveyor belt; p = px/s it carries Naghi
##             (negative = against him). Only while he stands on it.
##   "crab"    (world 7, Hormozgan): harbour crabs walk back and forth, one every p px; side = a
##             heart, landing on one = a bounce (it flips over for a while).
##   "portal"  (world 8, space): step into the portal at x0 and come out of the one at x1.
##   "devil"   (world 9, Kerman): a dust devil wanders over [x0, x1] (p = period s); it throws
##             Naghi up in the air (no damage).
##   "boost"   (world 10, Isfahan): tile arrows every p px; stepping on one shoots Naghi forward.
##   "spear"   (world 11, Fars): spear traps every p px pop out of the floor in turn (a shake
##             warns first); out = a heart.
##   "bees"    (world 12, Golestan): a bee swarm circles every p px at head height; touch = a heart.

const GY := 600.0
const LANTERN_GAP := 600.0
const PIVOT_Y := 260.0
const CHAIN := 260.0
const BOB_R := 24.0
const SWING := 0.95          # rad
const PAD_W := 100.0
const ICE_TOP := 170.0
const ICE_LEN := 74.0
const ICE_G := 2200.0
const ICE_SHAKE := 0.5       # s an icicle shakes before it drops (was 0.35: a full-speed run was hit)
const BEE_R := 85.0          # px half-width of the bee figure-8 (was 95: some phases had no safe jump)
const BODY_R := 22.0         # player capsule radius (player.gd), axis y-96..y-22 above the feet

var kind := "lantern"
var x0 := 0.0
var x1 := 0.0
var p := 0.0
var q := 0.0
var t := 0.0
var push := 0.0              # belt: px/s the level adds to Naghi's x this frame
var items: Array = []        # x of each lantern / pad / icicle
var ice: Array = []          # per icicle: {state, y, v, timer}
var _pad_squash: Array = []
var crab: Array = []         # per crab: {x, dir, flip}
var cool := 0.0
var boost_t := 0.0
const CRAB_SPEED := 110.0
const BOOST := 300.0
const SPEAR_CYCLE := 2.6


func setup(k: String, a: float, b: float, pp: float, qq: float) -> void:
	kind = k
	x0 = a
	x1 = b
	p = pp
	q = qq
	z_index = 3 if kind != "belt" else 1
	items.clear()
	ice.clear()
	_pad_squash.clear()
	t = 0.0
	crab.clear()
	cool = 0.0
	boost_t = 0.0
	var gap := LANTERN_GAP if kind == "lantern" else maxf(p, 200.0)
	if kind == "portal":
		items = [x0, x1]
	elif kind != "belt" and kind != "devil":
		var n := maxi(1, int((x1 - x0) / gap) + 1)
		var span := (n - 1) * gap
		for i in n:
			items.append(x0 + (x1 - x0 - span) * 0.5 + i * gap)
	for i in items.size():
		ice.append({"state": "hang", "y": 0.0, "v": 0.0, "timer": 0.0})
		_pad_squash.append(0.0)
		crab.append({"x": items[i], "dir": -1.0 if i % 2 == 0 else 1.0, "flip": 0.0})


func bob_pos(i: int) -> Vector2:
	var th := SWING * sin(TAU * t / maxf(p, 0.5) + q + i * 1.3)
	return Vector2(items[i] + sin(th) * CHAIN, PIVOT_Y + cos(th) * CHAIN)


static func _seg_dist(c: Vector2, pp: Vector2) -> float:
	# distance from c to the player's capsule axis (feet at pp)
	var y := clampf(c.y, pp.y - 96.0, pp.y - 22.0)
	return c.distance_to(Vector2(pp.x, y))


## advance; returns "hit", "launch" or "" for the player at feet position pp. Sets push for belts.
func tick(delta: float, pp: Vector2, vy: float, on_floor: bool) -> String:
	t += delta
	push = 0.0
	var res := ""
	match kind:
		"lantern":
			for i in items.size():
				if _seg_dist(bob_pos(i), pp) < BOB_R + BODY_R - 4.0:
					res = "hit"
		"pad":
			for i in items.size():
				_pad_squash[i] = maxf(0.0, _pad_squash[i] - delta * 3.0)
				if absf(pp.x - items[i]) < PAD_W * 0.5 and pp.y > GY - 22.0 and vy >= 0.0:
					_pad_squash[i] = 1.0
					res = "launch"
		"icicle":
			for i in items.size():
				var s: Dictionary = ice[i]
				match s.state:
					"hang":
						if pp.x > items[i] - 300.0 and pp.x < items[i] - 100.0:
							s.state = "shake"
							s.timer = ICE_SHAKE
					"shake":
						s.timer -= delta
						if s.timer <= 0.0:
							s.state = "fall"
							s.v = 0.0
					"fall":
						s.v += ICE_G * delta
						s.y += s.v * delta
						var tip: float = ICE_TOP + ICE_LEN + s.y
						if tip >= GY:
							s.state = "gone"
							s.timer = 2.5
							res = "shatter" if res == "" else res
						elif absf(pp.x - items[i]) < 13.0 + BODY_R and tip > pp.y - 118.0 and ICE_TOP + s.y < pp.y:
							res = "hit"
					"gone":
						s.timer -= delta
						if s.timer <= 0.0:
							s.state = "grow"
							s.timer = 0.6
							s.y = 0.0
					"grow":
						s.timer -= delta
						if s.timer <= 0.0:
							s.state = "hang"
		"belt":
			if on_floor and pp.x >= x0 and pp.x <= x1 and pp.y > GY - 8.0:
				push = p
		"crab":
			var half := maxf(p, 200.0) * 0.5 - 40.0
			for i in items.size():
				var c: Dictionary = crab[i]
				c.flip = maxf(0.0, c.flip - delta)
				if c.flip <= 0.0:
					c.x += c.dir * CRAB_SPEED * delta
					if absf(c.x - items[i]) > half:
						c.dir = -signf(c.x - items[i])
				if c.flip <= 0.0 and absf(pp.x - c.x) < 34.0 + BODY_R - 6.0 and pp.y > GY - 44.0 - 20.0:
					if vy > 0.0 and pp.y < GY - 26.0:
						c.flip = 3.0
						res = "bonk"
					else:
						res = "hit"
		"portal":
			cool = maxf(0.0, cool - delta)
			if cool <= 0.0 and absf(pp.x - x0) < 30.0 and pp.y > GY - 150.0:
				cool = 1.0
				res = "teleport"
		"devil":
			cool = maxf(0.0, cool - delta)
			if cool <= 0.0 and absf(pp.x - devil_x()) < 40.0 + BODY_R and pp.y > GY - 230.0:
				cool = 1.2
				res = "whirl"
		"boost":
			boost_t = maxf(0.0, boost_t - delta)
			for i in items.size():
				if on_floor and absf(pp.x - items[i]) < 50.0 and pp.y > GY - 8.0 and boost_t < 0.5:
					boost_t = 0.8
					res = "boost"
			push = BOOST * boost_t / 0.8
		"spear":
			for i in items.size():
				if spear_state(i) == "out" and absf(pp.x - items[i]) < 40.0 + BODY_R - 6.0 and pp.y > GY - 70.0:
					res = "hit"
		"bees":
			for i in items.size():
				for b in 5:
					if _seg_dist(bee_pos(i, b), pp) < 12.0 + BODY_R - 4.0:
						res = "hit"
	queue_redraw()
	return res


func devil_x() -> float:
	return (x0 + x1) * 0.5 + (x1 - x0) * 0.5 * sin(TAU * t / maxf(p, 1.0) + q)


## "in", "warn" or "out" for spear trap i (neighbours take turns)
func spear_state(i: int) -> String:
	var u := fmod(t + q + i * SPEAR_CYCLE * 0.5, SPEAR_CYCLE)
	if u < 1.2:
		return "in"
	if u < 1.6:
		return "warn"
	return "out"


func bee_pos(i: int, b: int) -> Vector2:
	var a := t * 2.4 + b * TAU / 5.0 + i
	return Vector2(items[i] + cos(a) * BEE_R, GY - 110.0 + sin(a * 2.0) * 45.0)


## where the last icicle shattered (for the puff), or Vector2.INF
func shatter_pos() -> Vector2:
	for i in items.size():
		if ice[i].state == "gone" and ice[i].timer > 2.45:
			return Vector2(items[i], GY - 10.0)
	return Vector2.INF


func _draw() -> void:
	match kind:
		"lantern":
			for i in items.size():
				var piv := Vector2(items[i], PIVOT_Y)
				var b := bob_pos(i)
				draw_line(piv + Vector2(0, -400), piv, Color(0.25, 0.2, 0.15), 3.0)
				draw_circle(piv, 6, Color(0.35, 0.28, 0.2))
				draw_line(piv, b, Color(0.3, 0.24, 0.16), 3.0)
				var hue: Color = [Color(0.85, 0.2, 0.3), Color(0.2, 0.55, 0.85), Color(0.95, 0.65, 0.15)][i % 3]
				draw_circle(b, BOB_R + 10.0, Color(1.0, 0.85, 0.4, 0.18))   # glow
				draw_circle(b, BOB_R, hue)
				for k in 4:   # mosaic dots
					draw_circle(b + Vector2(cos(k * PI / 2.0), sin(k * PI / 2.0)) * BOB_R * 0.55, 4.0, Color(1, 0.95, 0.7))
				draw_rect(Rect2(b + Vector2(-9, -BOB_R - 8), Vector2(18, 9)), Color(0.75, 0.6, 0.2))
				draw_circle(b + Vector2(0, BOB_R + 4), 4.0, Color(0.75, 0.6, 0.2))
		"pad":
			for i in items.size():
				var sq: float = _pad_squash[i]
				var x: float = items[i]
				var h := 26.0 - 10.0 * sq
				for k in 4:   # coil
					var y := GY - 4.0 - k * h / 4.0
					draw_line(Vector2(x - 30, y), Vector2(x + 30, y - h / 8.0), Color(0.6, 0.6, 0.65), 3.0)
				draw_rect(Rect2(x - PAD_W * 0.5, GY - h - 14.0, PAD_W, 14.0), Color(0.75, 0.2, 0.2))
				draw_rect(Rect2(x - PAD_W * 0.5, GY - h - 14.0, PAD_W, 5.0), Color(0.95, 0.75, 0.3))
				draw_rect(Rect2(x - PAD_W * 0.5 - 4, GY - 6.0, PAD_W + 8, 6.0), Color(0.3, 0.25, 0.2))
		"icicle":
			for i in items.size():
				var s: Dictionary = ice[i]
				var x: float = items[i]
				# snowy branch the icicles hang from
				draw_line(Vector2(x - 70, ICE_TOP - 6), Vector2(x + 70, ICE_TOP - 2), Color(0.35, 0.25, 0.18), 10.0)
				draw_line(Vector2(x - 70, ICE_TOP - 12), Vector2(x + 70, ICE_TOP - 8), Color(0.95, 0.97, 1.0), 6.0)
				if s.state == "gone":
					continue
				var sc: float = 1.0 if s.state != "grow" else 1.0 - s.timer / 0.6
				var dx: float = 0.0 if s.state != "shake" else sin(t * 70.0) * 3.0
				var top: float = ICE_TOP + float(s.y)
				var pts := PackedVector2Array([Vector2(x - 13 * sc + dx, top), Vector2(x + 13 * sc + dx, top),
					Vector2(x + dx, top + ICE_LEN * sc)])
				draw_colored_polygon(pts, Color(0.7, 0.88, 1.0, 0.95))
				draw_line(Vector2(x - 4 * sc + dx, top + 4), Vector2(x - 1 + dx, top + ICE_LEN * sc * 0.7), Color(1, 1, 1, 0.8), 2.0)
		"crab":
			for i in items.size():
				var c: Dictionary = crab[i]
				var cp := Vector2(c.x, GY - 18.0)
				var up := 1.0 if c.flip <= 0.0 else -1.0
				for k in 3:   # legs
					var lx := -22.0 + k * 22.0
					draw_line(cp + Vector2(lx, 6 * up), cp + Vector2(lx - 8, 18 * up + sin(t * 12 + k) * 3), Color(0.7, 0.15, 0.1), 3.0)
				draw_circle(cp, 22.0, Color(0.9, 0.3, 0.15))
				draw_circle(cp + Vector2(-28, -10 * up), 9.0, Color(0.95, 0.35, 0.2))   # claws
				draw_circle(cp + Vector2(28, -10 * up), 9.0, Color(0.95, 0.35, 0.2))
				if c.flip <= 0.0:
					draw_circle(cp + Vector2(-8, -20), 4.0, Color.WHITE)
					draw_circle(cp + Vector2(8, -20), 4.0, Color.WHITE)
					draw_circle(cp + Vector2(-8, -20), 2.0, Color.BLACK)
					draw_circle(cp + Vector2(8, -20), 2.0, Color.BLACK)
		"portal":
			for k in 2:
				var c := Vector2(items[k], GY - 75.0)
				var col := Color(0.55, 0.3, 1.0) if k == 0 else Color(0.2, 0.9, 0.8)
				for r in 4:
					var rr := 70.0 - r * 15.0 + sin(t * 4.0 + r) * 4.0
					draw_arc(c, rr, 0, TAU, 32, Color(col.r, col.g, col.b, 0.35 + r * 0.15), 5.0)
				draw_circle(c, 16.0, Color(1, 1, 1, 0.5 + 0.3 * sin(t * 6.0)))
		"devil":
			var dxp := devil_x()
			for k in 9:
				var y := GY - k * 25.0
				var w := 14.0 + k * 7.0
				var o := sin(t * 9.0 + k * 0.8) * (6.0 + k * 2.0)
				draw_arc(Vector2(dxp + o, y), w, PI * 0.1 + t * 6.0, PI * 1.6 + t * 6.0, 14, Color(0.8, 0.65, 0.45, 0.65), 5.0)
		"boost":
			for i in items.size():
				var x: float = items[i]
				draw_rect(Rect2(x - 50, GY - 6, 100, 8), Color(0.1, 0.45, 0.65))
				for k in 3:
					var ax := x - 30.0 + k * 22.0 + fmod(t * 30.0, 22.0)
					draw_line(Vector2(ax, GY - 6), Vector2(ax + 9, GY - 2), Color(0.95, 0.85, 0.35), 3.0)
					draw_line(Vector2(ax + 9, GY - 2), Vector2(ax, GY + 2), Color(0.95, 0.85, 0.35), 3.0)
		"spear":
			for i in items.size():
				var x: float = items[i]
				var st := spear_state(i)
				draw_rect(Rect2(x - 44, GY - 5, 88, 7), Color(0.3, 0.26, 0.22))
				var h := 0.0
				if st == "warn":
					h = 8.0 + sin(t * 50.0) * 3.0
				elif st == "out":
					h = 64.0
				for k in 4:
					var sx := x - 33.0 + k * 22.0
					if h > 0.0:
						draw_line(Vector2(sx, GY - 4), Vector2(sx, GY - 4 - h), Color(0.55, 0.45, 0.3), 4.0)
						draw_colored_polygon(PackedVector2Array([Vector2(sx - 6, GY - 4 - h), Vector2(sx + 6, GY - 4 - h), Vector2(sx, GY - 18 - h)]), Color(0.8, 0.8, 0.85))
		"bees":
			for i in items.size():
				draw_circle(Vector2(items[i], GY - 110.0), 70.0, Color(1, 0.9, 0.3, 0.07))
				for b in 5:
					var bp := bee_pos(i, b)
					draw_circle(bp, 10.0, Color(0.98, 0.78, 0.1))
					draw_line(bp + Vector2(-3, -9), bp + Vector2(-3, 9), Color(0.1, 0.1, 0.1), 3.0)
					draw_line(bp + Vector2(4, -8), bp + Vector2(4, 8), Color(0.1, 0.1, 0.1), 3.0)
					draw_circle(bp + Vector2(0, -12), 6.0, Color(1, 1, 1, 0.55 + 0.3 * sin(t * 40.0)))
		"belt":
			var w := x1 - x0
			draw_rect(Rect2(x0, GY - 10.0, w, 14.0), Color(0.2, 0.2, 0.22))
			var off := fmod(t * p, 60.0)
			var n := int(w / 60.0)
			for k in n + 1:
				var cx := x0 + fmod(k * 60.0 + off + 60.0 * 100.0, w)
				var d := signf(p) * 8.0
				draw_line(Vector2(cx - d, GY - 8), Vector2(cx + d, GY - 3), Color(0.95, 0.8, 0.25), 3.0)
				draw_line(Vector2(cx + d, GY - 3), Vector2(cx - d, GY + 2), Color(0.95, 0.8, 0.25), 3.0)
			draw_circle(Vector2(x0, GY - 3), 9.0, Color(0.5, 0.5, 0.55))
			draw_circle(Vector2(x1, GY - 3), 9.0, Color(0.5, 0.5, 0.55))
			for k in int(w / 220.0):   # sugar-cane stalks riding along
				var cx2 := x0 + fmod(k * 220.0 + t * p + 220.0 * 100.0, w)
				draw_line(Vector2(cx2 - 20, GY - 14), Vector2(cx2 + 20, GY - 18), Color(0.45, 0.7, 0.3), 6.0)
