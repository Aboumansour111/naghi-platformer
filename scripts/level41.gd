extends "res://scripts/level.gd"
## Level 41 "موتور کنار زاینده‌رود" (world 10: Isfahan, 2nd level; the riverbank promenade under the
## plane trees, a pigeon tower and a stepped bridge far off). New idea (owner's request): the
## MOTORBIKE - Naghi rides an old red 125 the whole level. Right = throttle (up to 620 px/s), no input
## = it rolls on at 280, left / down = brake. A fast jump clears much wider gaps than on foot, and
## wooden RAMPS launch a fast bike far higher (a slow one just rolls off the end). Cartoon and safe:
## falling in the river is an ordinary pit (one heart, back to the checkpoint).
##  1. teach: flat riverside road, small pits; the first ramp sits on solid ground (just a fun hop).
##  2. test: a wide gap that needs full throttle, then the first ramp at a pit edge.
##  3. twist: a ramp over a stack of three crates, a ramp onto an island between two gaps.
##  4. finale: the well (brake on it, press down), a ramp up to the souvenir on a high ledge, then the
##     camper.


func _setup() -> void:
	GADGETS = [["boost", 550, 1300, 375.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 18000.0
	FAR_BG = "res://assets/bg/bg_far_riverbank.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۴۱ — موتورسواری کنار زاینده‌رود!"
	BIKE = true
	HINTS = [[500, "راست رو نگه دار: گاز! چپ: ترمز"],
		[1400, "سکوی چوبی! با گاز کامل برو روش"],
		[4100, "چالهٔ پهن! با سرعت کامل بپر"],
		[5700, "با گاز کامل از سکو بپر، از روی رودخونه رد میشی"],
		[13400, "یه چاه! ترمز کن و پایین رو بزن"]]
	GROUND = [[0, 2900], [3150, 4600], [5000, 6400], [6960, 8500], [8900, 9800], [10360, 11200], [11520, 12600], [13160, 14600], [14900, 18000]]
	RAMPS = [[1700, 260, 80], [6140, 260, 80], [7150, 260, 80], [9540, 260, 80], [12340, 260, 80], [15500, 260, 80]]
	PLATFORMS = [[16080, 300]]
	GEESE = [1400, [4000, 3300, 4500], [5600, 5100, 6000], [9200, 8950, 9450], [11900, 11600, 12200], [15000, 14950, 15400]]
	CROWS = []
	GULLS = []
	PILLARS = []
	CRATES = [[7700, 3], [16700, 1], [16796, 2]]
	BRICKS = []
	COIN_BRICKS = [[1000, 360, 3], [14000, 360, 3]]
	SECRETS = [[3800, 360, 5], [10700, 360, 5]]
	PIPES = [[13700, 8]]
	PIPE_STYLE = "well"
	TEA = [Vector2(5400, 420)]
	SOUVENIR = [16080, 200, "res://assets/sprites/souvenir_pulaki.png", "پولکی اصفهان"]
	CHECKPOINTS = [2600.0, 5300.0, 8200.0, 11000.0, 13900.0]
	GOAL_X = 17650.0
	HOUSES = []
	BUSHES = [300, 2600, 3400, 5200, 8300, 10600, 13300, 15100, 17200]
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
	for k in GROUND.size() - 1:   # an arc over every gap (higher over the wide ones)
		var a: float = GROUND[k][1]
		var b: float = GROUND[k + 1][0]
		_arc(pts, (a + b) / 2.0, GY - (300.0 if b - a > 500.0 else 200.0), 3, 90.0)
	for x0 in [3300, 5150, 9000, 10500, 13200, 15000]:
		for i in 4:
			pts.append(Vector2(x0 + i * 80, GY - 60))
	pts.append(Vector2(7700, GY - 288 - 60))   # on top of the crate stack
	pts.append(Vector2(16000, 240))   # beside the souvenir
	pts.append(Vector2(16160, 240))
	pts.append(Vector2(16700, GY - 96 - 60))
	pts.append(Vector2(16796, GY - 192 - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
