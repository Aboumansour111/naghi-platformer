extends "res://scripts/level.gd"
## Level 32 "قلعهٔ حصن" (world 4: Syria, 3rd level; the Krak des Chevaliers castle near Homs).
## New idea: EARTHQUAKES - cracked old bridges and rampart walks drop away at the end of every period
## after a 1 s rumble (shake, dust, trembling screen) and come back a moment later.
##  1. teach: one cracked bridge over a pit on a quiet stretch - see it fall, wait, cross.
##  2. test: three bridges in a row, out of step, with a henchman shooting corks.
##  3. twist: the castle rampart walk between two towers falls while you are up there (you only drop
##     to the courtyard), tea on the far tower.
##  4. finale: a second rampart walk with the souvenir above the far tower (Homs cheese sweets),
##     one more bridge, chasing henchmen, a cork blaster, the Paykan.


func _setup() -> void:
	GADGETS = [["pad", 3500, 5800, 750.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 16500.0
	FAR_BG = "res://assets/bg/bg_far_krak.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۳۲ — قلعهٔ حصن. زمین می‌لرزه!"
	HINTS = [[2300, "پل ترک داره! وقتی لرزید صبر کن"], [8700, "بارو هم می‌ریزه! تند برو"]]
	GROUND = [[0, 3000], [3290, 6000], [6290, 6900], [7190, 7800], [8090, 10500], [10790, 13000], [13290, 16500]]
	QUAKE_WALLS = [[3000, 3290, 600, 6.0, 0.0],
		[6000, 6290, 600, 5.0, 0.0], [6900, 7190, 600, 5.0, 1.6], [7800, 8090, 600, 5.0, 3.2],
		[9300, 9800, 420, 5.5, 0.0], [10500, 10790, 600, 4.5, 1.0],
		[11800, 12400, 420, 5.0, 2.0], [13000, 13290, 600, 4.0, 0.0]]
	STONE_WALLS = [[9000, 9300, 420], [9800, 10100, 420], [11500, 11800, 420], [12400, 12700, 420]]
	WALL_TEX = "res://assets/sprites/stone_block.png"
	PLATFORMS = [[12550, 280]]
	GOONS = [[5200, "shoot", 2.8], [14200, "chase", 13800.0], [14000, "chase", 13800.0]]
	BLASTERS = [[13600, GY - 60]]
	GEESE = [1500, 4300, 8500, 10300, 15200]
	CROWS = [[11000, 320, 200.0, false]]
	GULLS = []
	PILLARS = []
	CRATES = []
	BRICKS = []
	COIN_BRICKS = [[1100, 360, 3], [15600, 360, 3]]
	SECRETS = [[2200, 360, 6], [8600, 360, 6]]
	TEA = [Vector2(9950, 360)]
	PIPES = []
	SOUVENIR = [12550, 170, "res://assets/sprites/souvenir_halawa.png", "حلوای پنیری حمص"]
	CHECKPOINTS = [3390.0, 8190.0, 10890.0, 13390.0]
	GOAL_X = 16150.0
	GOAL_SPRITE = "res://assets/sprites/goal_paykan.png"
	HOUSES = []
	BUSHES = [400, 3500, 8300, 11000, 15900]
	ROCKS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 4:
		pts.append(Vector2(300 + i * 80, GY - 60))
	_arc(pts, 1500, GY - 250, 3, 80.0)
	for q in QUAKE_WALLS:                         # a line over every cracked bridge / walk
		var n := 3 if float(q[1]) - float(q[0]) < 400.0 else 5
		for i in n:
			pts.append(Vector2(lerpf(float(q[0]) + 40, float(q[1]) - 40, i / float(n - 1)), float(q[2]) - 60))
	for w in STONE_WALLS:
		pts.append(Vector2((float(w[0]) + float(w[1])) / 2.0, float(w[2]) - 60))
	for i in 5:
		pts.append(Vector2(3500 + i * 120, GY - 60))
	_arc(pts, 4300, GY - 250, 3, 80.0)
	for i in 4:
		pts.append(Vector2(8300 + i * 100, GY - 60))
	for i in 4:                                   # courtyard under the rampart walk
		pts.append(Vector2(9400 + i * 110, GY - 60))
	_arc(pts, 10300, GY - 250, 3, 80.0)
	for i in 3:
		pts.append(Vector2(12490 + i * 60, 220))
	for i in 5:
		pts.append(Vector2(13500 + i * 120, GY - 60))
	for i in 6:                                   # run from the henchmen
		pts.append(Vector2(14400 + i * 130, GY - 60 - (70 if i % 2 == 1 else 0)))
	_arc(pts, 15200, GY - 250, 3, 80.0)
	for i in 3:
		pts.append(Vector2(15900 + i * 90, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
