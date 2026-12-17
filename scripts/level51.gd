extends "res://scripts/level.gd"
## Level 51 "گراز بزرگ جنگل گلستان" (world 12: Golestan, 4th level; a sunny forest clearing ringed by
## giant mossy trees, fallen logs, mushrooms, a rock wall). The world's BOSS level: the big grumpy wild
## boar (boss_ram.gd skin "boar": paces, scrapes for 0.9 s, then charges across the clearing; three
## stomps on its back, the gate drops). Before it the world's ideas once more: single vines, a
## two-vine chain over a ravine, then a hop up to the souvenir (a Turkmen sheepskin hat).
##  1. warm-up: geese, a narrow pit, crates.
##  2. a vine over a ravine, a crow, a two-vine chain.
##  3. a vine onto an island and on, the well (secret cistern), the souvenir.
##  4. the boss clearing (flat, no gaps), then the camper.


func _setup() -> void:
	LEVEL_END = 19200.0
	FAR_BG = "res://assets/bg/bg_far_clearing.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۵۱ — قلب جنگل! یکی اون ته منتظرته..."
	HINTS = [[3700, "طناب! بپر و بگیرش"],
		[12600, "یه چاه! پایین رو بزن"],
		[16000, "یه خرخر بلند از لای درختا میاد... حواست باشه!"]]
	GROUND = [[0, 3000], [3200, 4400], [4880, 7400], [8180, 9900], [10380, 10700], [11180, 19200]]
	ROPES = [[4600, 120, 420],
		[7600, 120, 420], [7900, 120, 420],
		[10100, 120, 420], [10900, 120, 420]]
	PLATFORMS = [[15000, 430]]
	GEESE = [1300, [2400, 2000, 2900], [6000, 5500, 6600], [9000, 8700, 9500], [12200, 11800, 12700]]
	CROWS = [[6800, 300, 160, false]]
	GULLS = []
	PILLARS = []
	CRATES = [[2000, 1], [2096, 2], [5400, 1], [11500, 1]]
	BRICKS = []
	COIN_BRICKS = [[1000, 360, 3], [9300, 360, 3]]
	SECRETS = [[3700, 360, 5], [11900, 360, 5]]
	PIPES = [[12800, 8]]
	PIPE_STYLE = "well"
	TEA = [Vector2(6400, 420)]
	SOUVENIR = [15000, 330, "res://assets/sprites/souvenir_telpek.png", "کلاه پشمی ترکمن"]
	CHECKPOINTS = [2600.0, 5100.0, 8400.0, 11400.0, 14200.0]
	# the boss of the Golestan world: the big grumpy wild boar (boss_ram.gd, skin "boar")
	BOSS = [16400.0, 17800.0]
	BOSS_SCRIPT = "res://scripts/boss_ram.gd"
	BOSS_SKIN = "boar"
	BOSS_GATE_TEX = "res://assets/sprites/stone_block.png"
	GOAL_X = 18850.0
	HOUSES = []
	BUSHES = [300, 2900, 3300, 5000, 7300, 8300, 11300, 13900, 15700, 18400]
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
	pts.append(Vector2(5400, GY - 96 - 60))
	_arc(pts, 3100, GY - 200, 3, 90.0)   # the narrow pit
	for rp in ROPES:   # along each vine's forward swing
		var piv := Vector2(float(rp[0]), float(rp[1]))
		for k in 3:
			var th := -0.05 + 0.22 * k
			pts.append(piv + Vector2(sin(th), cos(th)) * 315.0 + Vector2(0, 30))
	for x0 in [1300, 3400, 5000, 6000, 8300, 9000, 11300, 12200, 13600]:
		for i in 4:
			pts.append(Vector2(x0 + i * 80, GY - 60))
	for i in 3:   # the souvenir ledge
		pts.append(Vector2(14920 + i * 80, 370))
	for i in 4:   # the boss clearing
		pts.append(Vector2(16100 + i * 70, GY - 60))
	for i in 4:   # after the gate
		pts.append(Vector2(18100 + i * 80, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
