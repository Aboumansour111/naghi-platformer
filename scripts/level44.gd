extends "res://scripts/level.gd"
## Level 44 "ستون‌های تخت جمشید" (world 11: Fars, 1st level; the terrace, its stairway and the old
## columns far off). New idea: TOPPLING COLUMNS - an old cracked column stands on the near bank of a
## gap. Come close and it creaks, wobbles and falls across the gap; lying flat it is a bridge and stays
## down. Wait for it at the edge: a jump before it lands is a jump into the gap.
##  1. teach: a column over a narrow pit (a plain jump would clear it too; nothing is lost).
##  2. test: two wide gaps, each bridged by its column.
##  3. twist: a column onto a short island, a second column on from the island; crows over the garden.
##  4. finale: the well (secret cistern), two more columns, then a ledge with the souvenir (a Shiraz
##     khatam-kari box) and the camper.


func _setup() -> void:
	GADGETS = [["spear", 2700, 3700, 330.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 17400.0
	FAR_BG = "res://assets/bg/bg_far_persepolis.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۴۴ — ستون‌های تخت جمشید! ستون‌ها پل می‌شن"
	HINTS = [[1600, "نزدیک ستون ترک‌خورده برو... می‌افته!"], [2350, "تلهٔ نیزه! وقتی لرزید صبر کن، بعد رد شو"], [4300, "چالهٔ پهن! لب چاله صبر کن تا ستون بیفته"], [8900, "یه جزیره... دو تا ستون پشت هم"], [11700, "یه چاه! پایین رو بزن"], [16000, "اون بالا چیه؟"]]
	GROUND = [[0, 2200], [2460, 4800], [5300, 7300], [7820, 9200], [9700, 10100], [10600, 12600], [13100, 15000], [15520, 17400]]
	# [x0, x1]: the base stands on the near bank at x0; fallen, it lies flat from x0 to x1
	COLUMNS = [[2150, 2560], [4740, 5400], [7240, 7920], [9140, 9800], [10040, 10700], [12540, 13200], [14940, 15620]]
	PLATFORMS = [[16400, 430]]
	GEESE = [1200, [3600, 3100, 4300], [6300, 5800, 6900], [8500, 8100, 8900], [11300, 10900, 11500], [14000, 13500, 14600], [15900, 15700, 16000]]
	CROWS = [[8500, 330, 150, false], [13800, 300, 200, true]]
	GULLS = []
	PILLARS = []
	CRATES = [[3900, 1], [6500, 1], [6596, 2], [16650, 1]]
	BRICKS = []
	COIN_BRICKS = [[900, 360, 3], [13600, 360, 3]]
	SECRETS = [[3300, 360, 5], [11100, 360, 5]]
	PIPES = [[12000, 8]]
	PIPE_STYLE = "well"
	TEA = [Vector2(6000, 420)]
	SOUVENIR = [16400, 330, "res://assets/sprites/souvenir_khatam.png", "قوطی خاتم‌کاری"]
	CHECKPOINTS = [2700.0, 5600.0, 8400.0, 11300.0, 14200.0]
	GOAL_X = 17050.0
	HOUSES = []
	BUSHES = [300, 1900, 3000, 4500, 5600, 7000, 8000, 10800, 12300, 13300, 15800, 17300]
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
	for co in COLUMNS:   # a trail along every fallen column
		var a: float = float(co[0]) + 60.0
		var b: float = float(co[1]) - 40.0
		var n := 3 if b - a < 400.0 else 5
		for i in n:
			pts.append(Vector2(lerpf(a, b, (i + 0.5) / n), GY - 60))
	for x0 in [1300, 2700, 4300, 5600, 6900, 8000, 10700, 13300, 15700]:
		for i in 4:
			pts.append(Vector2(x0 + i * 80, GY - 60))
	pts.append(Vector2(3900, GY - 96 - 60))   # on the crates
	pts.append(Vector2(6500, GY - 96 - 60))
	pts.append(Vector2(6596, GY - 192 - 60))
	for i in 3:   # the souvenir ledge
		pts.append(Vector2(16320 + i * 80, 370))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
