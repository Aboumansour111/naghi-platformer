extends "res://scripts/level.gd"
## Level 45 "موتور در جادهٔ تخت جمشید" (world 11: Fars, 2nd level; the pine-lined road over the
## Marvdasht plain, the terrace of Persepolis under the mountain far off). The owner's motorbike again
## (level 41's BIKE and RAMPS), and one new thing for the bike: the TOPPLING COLUMNS of level 44 now
## stand at gaps on the road. They wake when the bike comes near, so a rider at full throttle reaches
## the edge before the column is down: brake (left / down), let it fall, then ride over it.
##  1. teach: flat road, a small pit, the first ramp on solid ground.
##  2. test: the first column gap (brake!), then a ramp over the river gap.
##  3. twist: a ramp over a stack of three crates, a second column gap, a ramp onto the next stretch.
##  4. finale: the well, the third column gap, a ramp up to the souvenir (a bottle of Shiraz
##     orange-blossom water) on a high ledge, then the camper.


func _setup() -> void:
	GADGETS = [["spear", 550, 1300, 375.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 18200.0
	FAR_BG = "res://assets/bg/bg_far_marvdasht.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۴۵ — موتورسواری در جادهٔ تخت جمشید!"
	BIKE = true
	HINTS = [[500, "راست: گاز! چپ: ترمز"],
		[1400, "سکوی چوبی! با گاز کامل برو روش"],
		[3900, "ستون! ترمز کن تا بیفته، بعد برو"],
		[5900, "با گاز کامل از سکو بپر"],
		[11500, "یه چاه! ترمز کن و پایین رو بزن"]]
	GROUND = [[0, 2800], [3050, 4700], [5150, 6600], [7100, 8600], [9100, 10300], [10800, 12300], [12550, 14200], [14700, 18200]]
	COLUMNS = [[4640, 5250], [8540, 9200], [14140, 14800]]
	RAMPS = [[1700, 260, 80], [6340, 260, 80], [7250, 260, 80], [10040, 260, 80], [15600, 260, 80]]
	PLATFORMS = [[16180, 300]]
	GEESE = [1400, [3800, 3300, 4300], [5800, 5300, 6100], [9600, 9200, 9900], [11000, 10850, 11300], [13200, 12700, 13800]]
	CROWS = []
	GULLS = []
	PILLARS = []
	CRATES = [[7800, 3], [16800, 1], [16896, 2]]
	BRICKS = []
	COIN_BRICKS = [[1000, 360, 3], [12900, 360, 3]]
	SECRETS = [[3500, 360, 5], [9400, 360, 5]]
	PIPES = [[11800, 8]]
	PIPE_STYLE = "well"
	TEA = [Vector2(5600, 420)]
	SOUVENIR = [16180, 200, "res://assets/sprites/souvenir_narenj.png", "عرق بهارنارنج شیراز"]
	CHECKPOINTS = [2600.0, 5500.0, 8200.0, 11000.0, 13700.0]
	GOAL_X = 17850.0
	HOUSES = []
	BUSHES = [300, 2500, 3300, 5300, 8000, 9300, 11100, 13000, 15000, 17400]
	ROCKS = []
	WINDS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []
	BOATS = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 6:
		pts.append(Vector2(300 + i * 80, GY - 60))
	for i in 7:   # the first ramp's flight
		var t := (i + 1) * 0.12
		pts.append(Vector2(1960 + 620.0 * t, GY - 80 - 60 + (-1400.0 * t + 0.5 * (2550.0 if t < 0.55 else 3600.0) * t * t)))
	for k in GROUND.size() - 1:
		var a: float = GROUND[k][1]
		var b: float = GROUND[k + 1][0]
		var on_col := false
		for co in COLUMNS:
			if float(co[0]) < a and float(co[1]) > b:
				on_col = true
		if on_col:   # a trail along the fallen column
			for i in 5:
				pts.append(Vector2(lerpf(a - 20.0, b + 20.0, (i + 0.5) / 5.0), GY - 60))
		else:   # an arc over the gap (higher over the wide ones)
			_arc(pts, (a + b) / 2.0, GY - (300.0 if b - a > 400.0 else 200.0), 3, 90.0)
	for x0 in [3300, 5300, 7150, 9300, 11000, 12800, 15000]:
		for i in 4:
			pts.append(Vector2(x0 + i * 80, GY - 60))
	pts.append(Vector2(7800, GY - 288 - 60))   # on top of the crate stack
	pts.append(Vector2(16100, 240))   # beside the souvenir
	pts.append(Vector2(16260, 240))
	pts.append(Vector2(16800, GY - 96 - 60))
	pts.append(Vector2(16896, GY - 192 - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
