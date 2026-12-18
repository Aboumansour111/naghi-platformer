extends "res://scripts/level.gd"
## Level 46 "تاب‌های باغ ارم" (world 11: Fars, 3rd level; a Shiraz garden - the long pool, the tiled
## mansion, cypresses and orange trees far off). New idea: GARDEN SWINGS - a big swing hangs from a
## wooden frame over a wide gap and swings on its own. At each end its seat hangs just past the bank, a
## little above the ground: jump on at the near end, ride, and step off at the far end.
##  1. teach: a narrow pit, then the first swing with a hint and coins along its path.
##  2. test: two more swings, a little faster.
##  3. twist: a swing onto a short island and a second swing on from it.
##  4. finale: the well (secret cistern), a last swing, then a ledge with the souvenir (a cup of
##     Shirazi faloodeh) and the camper.


func _setup() -> void:
	GADGETS = [["spear", 550, 2300, 430.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 17800.0
	FAR_BG = "res://assets/bg/bg_far_eram.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۴۶ — تاب‌های باغ ارم!"
	HINTS = [[4200, "تاب! وقتی نزدیک اومد بپر روش"],
		[4700, "اون سر که رسید، پیاده شو"],
		[9300, "یه جزیرهٔ کوچیک... دو تا تاب پشت هم"],
		[12000, "یه چاه! پایین رو بزن"],
		[16000, "اون بالا چیه؟"]]
	GROUND = [[0, 2400], [2620, 4600], [5220, 7200], [7820, 9600], [10220, 10500], [11120, 12800], [13000, 14600], [15220, 17800]]
	# [a, b, period(, phase)]: the swing over the gap a..b
	SWINGS = [[4600, 5220, 3.2], [7200, 7820, 3.0, 1.0], [9600, 10220, 3.0, 2.0], [10500, 11120, 3.0, 0.4], [14600, 15220, 2.9, 2.5]]
	PLATFORMS = [[16400, 430]]
	GEESE = [1200, [3500, 3000, 4200], [6200, 5600, 6900], [8700, 8100, 9300], [11800, 11400, 12400], [13800, 13300, 14300]]
	CROWS = [[6000, 330, 150, false], [13700, 300, 200, true]]
	GULLS = []
	PILLARS = []
	CRATES = [[3800, 1], [6400, 1], [6496, 2], [16800, 1]]
	BRICKS = []
	COIN_BRICKS = [[900, 360, 3], [13300, 360, 3]]
	SECRETS = [[3300, 360, 5], [11700, 360, 5]]
	PIPES = [[12200, 8]]
	PIPE_STYLE = "well"
	TEA = [Vector2(6000, 420)]
	SOUVENIR = [16400, 330, "res://assets/sprites/souvenir_faloodeh.png", "فالودهٔ شیرازی"]
	CHECKPOINTS = [2700.0, 5500.0, 8200.0, 11300.0, 14000.0]
	GOAL_X = 17450.0
	HOUSES = []
	BUSHES = [300, 2000, 2900, 4300, 5500, 7000, 8000, 11300, 12600, 13200, 15500, 17600]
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
	for sw in SWINGS:   # along the seat's path over each gap
		var a: float = float(sw[0])
		var b: float = float(sw[1])
		var cx := (a + b) / 2.0
		var amp := asin(clampf(((b - a) / 2.0 - 20.0) / SWING_L, 0.0, 0.98))
		var py := GY - SWING_LOW - SWING_L
		for i in 5:
			var th := amp * (-0.8 + 0.4 * i)
			pts.append(Vector2(cx + SWING_L * sin(th), py + SWING_L * cos(th) - 60.0))
	_arc(pts, 2510, GY - 200, 3, 90.0)   # the narrow pits
	_arc(pts, 12900, GY - 200, 3, 90.0)
	for x0 in [1300, 2800, 4000, 5500, 7400, 8300, 11300, 13400, 15600]:
		for i in 4:
			pts.append(Vector2(x0 + i * 80, GY - 60))
	pts.append(Vector2(3800, GY - 96 - 60))   # on the crates
	pts.append(Vector2(6400, GY - 96 - 60))
	pts.append(Vector2(6496, GY - 192 - 60))
	for i in 3:   # the souvenir ledge
		pts.append(Vector2(16320 + i * 80, 370))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
