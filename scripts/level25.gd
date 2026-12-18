extends "res://scripts/level.gd"
## Level 25 "ماه" (world 8: space). New idea: LOW GRAVITY (0.4) - jumps go higher and float about
## twice as far, so the craters between the ground are wide (420-450 px) and the coins hang high.
##  1. teach: a long flat start with a high coin arc ("jump and float"), a first crater.
##  2. test: METEORS - a red ring glows on the ground, then a meteor strikes there; aliens hop around
##     (stomp them like geese).
##  3. twist: meteors right at crater edges (wait, then jump); a high platform climb to the souvenir.
##  v0.11 (~30% longer): the crater field - two more wide craters, a meteor pair around a hopping
##     alien, ledges up past an old capsule half buried in the dust (secret hatch).
##  4. finale: two meteors in a row, the last crater, the camper parked on the moon.


func _setup() -> void:
	GADGETS = [["portal", 2800, 4650], ["portal", 8900, 11900]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 15600.0
	FAR_BG = "res://assets/bg/bg_far_moon.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	SOIL_COLOR = Color(0.3, 0.3, 0.34)
	GROUND_TEX = "res://assets/sprites/ground_moon.png"
	SKY_TOP = Color(0.03, 0.04, 0.1)
	START_TOAST = "مرحلهٔ ۲۵ — ماه! مگه میشه؟ مگه داریم؟"
	GRAVITY_MUL = 0.4
	HELMET = true
	HINTS = [[450, "جاذبه کمه! پرش‌ها بلند و آرومه"], [2450, "دروازهٔ بنفش! برو توش، از دروازهٔ سبز درمیای"], [2950, "دایرهٔ قرمز = شهاب‌سنگ! اونجا واینستا"], [3300, "موجود فضایی رو مثل غاز له کن!"]]
	GROUND = [[0, 2200], [2620, 4000], [4450, 5800], [6250, 8200], [8640, 9800], [10250, 11200], [11650, 12800], [13250, 14100], [14550, 15600]]
	METEORS = [[3250, 3.2, 0.0], [5000, 3.0, 1.0], [5450, 3.0, 2.2], [7000, 2.6, 0.5], [7450, 2.6, 1.8], [8000, 2.8, 0.6], [9200, 2.6, 1.0], [9500, 2.6, 2.2],
		[12300, 2.8, 1.4], [13800, 3.0, 0.3], [14900, 2.8, 1.2], [15150, 2.8, 2.6]]
	ALIENS = [[3600, 3200, 3900], [5200, 4600, 5700], [6800, 6400, 7400], [9150, 8800, 9600], [13700, 13400, 14000], [15100, 14700, 15400]]
	GEESE = []
	GULLS = []
	PILLARS = []
	PLATFORMS = [[1700, 380], [1980, 230], [5100, 330], [10700, 330], [10950, 190], [12100, 330], [12450, 190]]
	CROWS = []
	CRATE_TEX = "res://assets/sprites/stone_block.png"
	CRATES = [[1200, 1], [6600, 1], [6696, 2]]
	BRICKS = []
	COIN_BRICKS = [[1400, 330, 3], [13500, 330, 3]]
	SECRETS = [[4900, 330, 6], [14600, 330, 6]]
	TEA = [Vector2(5100, 270)]
	PIPES = [[10500, 6]]
	PIPE_STYLE = "hatch"   # v0.11: an old capsule half buried in the moon dust
	SOUVENIR = [12450, 100, "res://assets/sprites/souvenir_moonrock.png", "سنگ ماه"]
	CHECKPOINTS = [2720.0, 5300.0, 7900.0, 10400.0, 13350.0]
	GOAL_X = 15250.0
	HOUSES = []
	BUSHES = []
	ROCKS = []
	WINDS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:
		pts.append(Vector2(300 + i * 70, GY - 60))
	_arc(pts, 800, GY - 330, 5, 90.0)             # teach: a high floating arc
	for i in 3:
		pts.append(Vector2(1640 + i * 60, 320))
	for i in 3:
		pts.append(Vector2(1920 + i * 60, 170))
	for k in GROUND.size() - 1:                   # every crater: a long high arc
		var a: float = GROUND[k][1]
		var b: float = GROUND[k + 1][0]
		_arc(pts, (a + b) / 2.0, GY - 330, 5, 90.0)
	for i in 4:
		pts.append(Vector2(2800 + i * 100, GY - 60))
	for i in 3:
		pts.append(Vector2(5040 + i * 60, 270))
	for i in 4:
		pts.append(Vector2(6300 + i * 80, GY - 60))
	for i in 3:                                   # v0.11 ledges past the capsule
		pts.append(Vector2(10890 + i * 60, 130))
	for i in 3:
		pts.append(Vector2(12040 + i * 60, 270))
	for i in 4:
		pts.append(Vector2(13300 + i * 90, GY - 60))
	for i in 4:
		pts.append(Vector2(14650 + i * 80, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
