extends "res://scripts/level.gd"
## Level 43 "دیگ مسی بداخلاق" (world 10: Isfahan, 4th level; the long sunny courtyard of the
## coppersmiths' bazaar, arcades full of hammered copper). The world's BOSS level: the grumpy giant
## copper pot (boss_ram.gd skin "pot": waddles, rattles its lid and puffs steam for 0.9 s, then runs
## across the yard; three stomps on its lid, the gate drops). Before it the world's ideas once more:
## plain pits and two pigeon flock crossings (level 42), then a flock up to the souvenir.
##  1. warm-up: bazaar lane with geese, a narrow pit, crates.
##  2. a flock crossing, a narrow pit, a second flock crossing with a crow over the far bank.
##  3. the well (secret cistern), a flock up to the souvenir (a minakari enamel vase).
##  4. the boss yard (flat, no gaps), then the camper.


func _setup() -> void:
	LEVEL_END = 19300.0
	FAR_BG = "res://assets/bg/bg_far_coppersmiths.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۴۳ — بازار مسگرها! یکی اون ته منتظرته..."
	HINTS = [[5350, "کبوترها! سوار شو و اون طرف زود پیاده شو"],
		[13300, "یه چاه! پایین رو بزن"],
		[14300, "کبوترها می‌برنت بالا... اون بالا چیه؟"],
		[16100, "صدای قل‌قل میاد... حواست باشه!"]]
	GROUND = [[0, 3000], [3200, 5600], [6200, 8400], [8620, 10800], [11400, 13600], [13820, 19300]]
	PIGEON_FLOCKS = [[5730, 540, 6140, 540, 1.8, 120],
		[10930, 540, 11340, 540, 1.8, 140],
		[14500, 540, 14880, 300, 1.8]]
	PLATFORMS = [[15120, 300]]
	GEESE = [1300, [4300, 3900, 4900], [7000, 6500, 7600], [9600, 9100, 10200], [12500, 12000, 13000]]
	CROWS = [[11950, 300, 160, false]]
	GULLS = []
	PILLARS = []
	CRATES = [[2000, 1], [2096, 2], [7600, 1], [12000, 1]]
	BRICKS = []
	COIN_BRICKS = [[1000, 360, 3], [9300, 360, 3]]
	SECRETS = [[4400, 360, 5], [12300, 360, 5]]
	PIPES = [[13000, 8]]
	PIPE_STYLE = "well"
	TEA = [Vector2(8000, 420)]
	SOUVENIR = [15120, 200, "res://assets/sprites/souvenir_minakari.png", "گلدان میناکاری"]
	CHECKPOINTS = [2800.0, 5400.0, 8200.0, 11600.0, 14300.0]
	# the boss of the Isfahan world: the grumpy giant copper pot (boss_ram.gd, skin "pot")
	BOSS = [16500.0, 17900.0]
	BOSS_SCRIPT = "res://scripts/boss_ram.gd"
	BOSS_SKIN = "pot"
	BOSS_GATE_TEX = "res://assets/sprites/stone_block.png"
	GOAL_X = 18950.0
	HOUSES = []
	BUSHES = [300, 2900, 3400, 6400, 8700, 11500, 13900, 15800, 18500]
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
	pts.append(Vector2(2000, GY - 96 - 60))
	pts.append(Vector2(2096, GY - 192 - 60))
	for x in [3100, 8510, 13710]:   # the narrow pits
		_arc(pts, x, GY - 200, 3, 90.0)
	for fl in PIGEON_FLOCKS.slice(0, 2):   # a trail over both flock crossings
		var a: float = float(fl[0]) + 40.0
		var b: float = float(fl[2]) - 40.0
		for i in 5:
			var t := (i + 0.5) / 5.0
			pts.append(Vector2(lerpf(a, b, t), float(fl[1]) - 90.0 - sin(PI * t) * float(fl[5])))
	for x0 in [1300, 3400, 4700, 6400, 7000, 8800, 9900, 11600, 12400, 14000]:
		for i in 4:
			pts.append(Vector2(x0 + i * 80, GY - 60))
	pts.append(Vector2(7600, GY - 96 - 60))
	for i in 3:   # along the flight up to the souvenir
		pts.append(Vector2(14600 + i * 90, 470 - i * 60))
	for i in 4:   # the boss yard
		pts.append(Vector2(16200 + i * 70, GY - 60))
	for i in 4:   # after the gate
		pts.append(Vector2(18200 + i * 80, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
