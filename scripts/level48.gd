extends "res://scripts/level.gd"
## Level 48 "طناب‌های جنگل گلستان" (world 12: Golestan, 1st level; the old Hyrcanian forest - huge
## mossy beeches, hanging lianas, mist and a waterfall far off). New idea: VINES (ROPES) - a vine hangs
## from a branch; touch it in the air and Naghi grabs it and swings Tarzan-style; jump lets go with the
## swing's momentum. One vine carries him over a gap no plain jump clears; two or three in a row
## carry him on from vine to vine.
##  1. teach: a vine over safe ground, a narrow pit.
##  2. test: two single-vine gaps, then a two-vine chain.
##  3. twist: a vine onto a short island and one on from it.
##  4. finale: the well (secret cistern), a three-vine chain, a ledge with the souvenir (a jar of
##     Golestan forest honey) and the camper.


func _setup() -> void:
	GADGETS = [["bees", 3900, 4800, 450.0], ["bees", 10200, 11600, 700.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 17600.0
	FAR_BG = "res://assets/bg/bg_far_golestan.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۴۸ — جنگل گلستان! طناب‌ها رو بگیر"
	HINTS = [[1700, "بپر و طناب رو بگیر! دوباره پرش = ول کن"], [3500, "زنبورها دور گل‌ها می‌چرخن! وقت‌شناس باش"], [4700, "دره! بپر رو طناب، وقتی جلو رفتی ول کن"], [8900, "دو تا طناب... از یکی به اون یکی"], [13300, "یه چاه! پایین رو بزن"], [14200, "سه تا طناب پشت هم!"]]
	GROUND = [[0, 3000], [3220, 5000], [5480, 7200], [7680, 9200], [9980, 11800], [12280, 12600], [13080, 14400], [15580, 17600]]
	# [x, top_y, length]: a vine from a branch
	ROPES = [[2200, 120, 420],
		[5200, 120, 420], [7400, 120, 420],
		[9400, 120, 420], [9700, 120, 420],
		[12000, 120, 420], [12800, 120, 420],
		[14600, 120, 420], [14900, 120, 420], [15200, 120, 420]]
	PLATFORMS = [[16400, 430]]
	GEESE = [1200, [4000, 3600, 4600], [6300, 5800, 6900], [8400, 8000, 8900], [10900, 10400, 11400], [13700, 13300, 14100]]
	CROWS = [[6300, 330, 150, false], [11000, 300, 200, true]]
	GULLS = []
	PILLARS = []
	CRATES = [[3700, 1], [6000, 1], [6096, 2], [16900, 1]]
	BRICKS = []
	COIN_BRICKS = [[900, 360, 3], [10600, 360, 3]]
	SECRETS = [[3500, 360, 5], [8200, 360, 5]]
	PIPES = [[13500, 8]]
	PIPE_STYLE = "well"
	TEA = [Vector2(6600, 420)]
	SOUVENIR = [16400, 330, "res://assets/sprites/souvenir_honey.png", "عسل جنگلی گلستان"]
	CHECKPOINTS = [2900.0, 5700.0, 8500.0, 11200.0, 14000.0]
	GOAL_X = 17250.0
	HOUSES = []
	BUSHES = [300, 1900, 2800, 3400, 5600, 7000, 7800, 10100, 11600, 13200, 15700, 17400]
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
	for rp in ROPES:   # along each vine's forward swing
		var piv := Vector2(float(rp[0]), float(rp[1]))
		for k in 3:
			var th := -0.05 + 0.22 * k
			pts.append(piv + Vector2(sin(th), cos(th)) * 315.0 + Vector2(0, 30))
	_arc(pts, 3110, GY - 200, 3, 90.0)   # the narrow pit
	for x0 in [1300, 4200, 5700, 7900, 10200, 13300, 15800, 16700]:
		for i in 4:
			pts.append(Vector2(x0 + i * 80, GY - 60))
	pts.append(Vector2(3700, GY - 96 - 60))   # on the crates
	pts.append(Vector2(6000, GY - 96 - 60))
	pts.append(Vector2(6096, GY - 192 - 60))
	for i in 3:   # the souvenir ledge
		pts.append(Vector2(16320 + i * 80, 370))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
