extends "res://scripts/level.gd"
## Level 42 "کبوترخانه‌ها و بازار مسگرها" (world 10: Isfahan, 3rd level; the fat mud-brick pigeon
## towers in the fields and the coppersmiths' arcade far off). New idea: PIGEON FLOCKS - a bunch of
## pigeons hovering just above the ground is a perch. Land on it and the flock flies Naghi over a
## wide gap (or up to a high ledge), flaps hard at the far end for a moment (step off!), scatters and
## gathers again back at its start.
##  1. teach: a flock on safe ground lifts Naghi up to a ledge of coins (falling off costs nothing).
##  2. test: two wide gaps, each crossed on a flock that waits at the near bank.
##  3. twist: a flock to a short island, a second flock on from it; crows over the fields.
##  4. finale: the well (secret cistern), a last wide gap, then a flock up to the souvenir (an
##     engraved copper plate from the coppersmiths' bazaar) and the camper.


func _setup() -> void:
	GADGETS = [["boost", 550, 1100, 275.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 17600.0
	FAR_BG = "res://assets/bg/bg_far_pigeons.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۴۲ — کبوترخونه‌ها! کبوترها می‌برنت"
	HINTS = [[1500, "رو دستهٔ کبوترها بپر! می‌برنت بالا"],
		[5100, "چالهٔ پهن! سوار کبوترها شو"],
		[5500, "اون طرف که رسیدی زود پیاده شو، کبوترها می‌پرن!"],
		[13050, "یه چاه! پایین رو بزن"],
		[15600, "کبوترهای آخر... اون بالا چیه؟"]]
	GROUND = [[0, 3000], [3180, 5400], [6000, 7700], [8300, 9000], [9650, 11800], [12000, 14200], [14800, 17600]]
	# [x0, top0, x1, top1, secs(, arc)]: rest just out over the gap (a hop from the bank), fly to the far bank
	PIGEON_FLOCKS = [[1850, 540, 2230, 330, 1.8],
		[5530, 540, 5940, 540, 1.8, 120],
		[7830, 540, 8240, 540, 1.8, 120],
		[9130, 540, 9590, 540, 2.0, 140],
		[14330, 540, 14740, 540, 1.8, 120],
		[15900, 540, 16280, 300, 1.8]]
	PLATFORMS = [[2470, 330], [16520, 300]]
	GEESE = [1200, [4300, 3900, 4900], [6800, 6300, 7400], [10300, 9900, 10600], [13000, 12500, 13500], 15300]
	CROWS = [[8650, 330, 150, false], [11000, 300, 220, true]]
	GULLS = []
	PILLARS = []
	CRATES = [[4700, 1], [10800, 1], [10896, 2], [16760, 1]]
	BRICKS = []
	COIN_BRICKS = [[900, 360, 3], [13700, 360, 3]]
	SECRETS = [[4200, 360, 5], [12600, 360, 5]]
	PIPES = [[13300, 8]]
	PIPE_STYLE = "well"
	TEA = [Vector2(6400, 420)]
	SOUVENIR = [16520, 200, "res://assets/sprites/souvenir_copper.png", "بشقاب مسی قلم‌زنی"]
	CHECKPOINTS = [2700.0, 5300.0, 8600.0, 11300.0, 14000.0]
	GOAL_X = 17250.0
	HOUSES = []
	BUSHES = [300, 2800, 3500, 5100, 6300, 7500, 9800, 11600, 12300, 15200, 17400]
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
	for i in 4:   # along the first flight up
		pts.append(Vector2(1950 + i * 90, 470 - i * 50))
	for i in 3:   # the teaching ledge
		pts.append(Vector2(2390 + i * 80, 270))
	_arc(pts, 3090, GY - 200, 3, 90.0)   # the narrow pit
	_arc(pts, 11900, GY - 200, 3, 90.0)
	for fl in PIGEON_FLOCKS.slice(1, 5):   # a trail over every flock crossing
		var a: float = float(fl[0]) + 40.0
		var b: float = float(fl[2]) - 40.0
		for i in 5:
			var t := (i + 0.5) / 5.0
			pts.append(Vector2(lerpf(a, b, t), float(fl[1]) - 90.0 - sin(PI * t) * float(fl[5])))
	for x0 in [3300, 4400, 6150, 8400, 9800, 12100, 14950, 16900]:
		for i in 4:
			pts.append(Vector2(x0 + i * 80, GY - 60))
	pts.append(Vector2(4700, GY - 96 - 60))   # on the crates
	pts.append(Vector2(10800, GY - 96 - 60))
	pts.append(Vector2(10896, GY - 192 - 60))
	for i in 3:   # along the last flight up
		pts.append(Vector2(16000 + i * 90, 470 - i * 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
