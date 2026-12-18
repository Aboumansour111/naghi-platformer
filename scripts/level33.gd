extends "res://scripts/level.gd"
## Level 33 "نواعیر حماه" (world 4: Syria, 4th level; the wooden water wheels of Hama on the Orontes).
## New idea: WATER WHEELS (WHEELS) - the buckets of a turning noria stay level and carry Naghi round:
## up the left side, over the top, down the right side and into the river (get out before it dips!).
##  1. teach: a wheel standing on the river bank (ground under it): jump into a low bucket, ride it
##     round over a ring of coins, drop off anywhere.
##  2. test: two wheels that cross the river: board on the near bank as a bucket climbs out of the water,
##     ride over the top, step off on the far bank before the bucket goes back under.
##  3. twist: two wheels in a row with a small island between them and a henchman shooting corks from
##     the far bank, then a cracked old aqueduct bridge that rumbles and drops (level 32's earthquakes);
##     a secret cistern well on the way.
##  4. finale: a tall wheel lifts you onto the aqueduct for the souvenir (Damascus booza ice cream),
##     a last river wheel with a ring of coins, henchmen chasing you to the camper bus.


func _setup() -> void:
	CHASERS = [[15000, "ram", 28400, 31000]]   # v0.15 end-of-world climax: a mad ram chase to the goal (start < remix cut, so trigger/stop are final coords)
	LEVEL_END = 16800.0
	FAR_BG = "res://assets/bg/bg_far_hama.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۳۳ — نواعیر حماه، چرخ‌های آبی!"
	HINTS = [[1750, "چرخ آبی! بپر توی سطل و سوار شو"], [2950, "لبهٔ سبز: سوار شو! نارنجی: بپر بیرون!"],
		[7000, "دو تا چرخ پشت هم!"], [10950, "این یکی می‌بره بالای آبراه"]]
	PIT_WATER = true
	GROUND = [[0, 3350], [4050, 5600], [6300, 7300], [8000, 8400], [9100, 10200], [10490, 13000],
		[13700, 14900], [15100, 16800]]
	# [cx, cy, radius, buckets, secs per turn, phase]
	# v0.11.1: wheels turn faster (were 11-13 s a turn: up to ~8 s waiting + riding per river), and a
	# river bucket's lip is green while it is safe to ride and pulses orange when it is time to step off
	WHEELS = [[2300, 290, 220, 6, 10.0, 0.0],
		[3700, 580, 280, 6, 10.0, 0.0], [5950, 580, 280, 6, 10.0, 2.5],
		[7650, 580, 280, 6, 10.0, 0.8], [8750, 580, 280, 6, 10.0, 5.0],
		[11300, 290, 240, 6, 10.0, 0.0],
		[13350, 580, 280, 6, 9.5, 1.7]]
	QUAKE_WALLS = [[10200, 10490, 600, 5.0, 0.0]]
	WALL_TEX = "res://assets/sprites/stone_block.png"
	PLATFORMS = [[11700, 230], [11920, 230]]   # the aqueduct top beside the tall wheel
	GOONS = [[9700, "shoot", 2.8], [14300, "chase", 13900.0], [14100, "chase", 13900.0]]
	BLASTERS = [[14000, GY - 60]]
	GEESE = [1300, 4800, 9800, 12300, 15600]
	CROWS = []
	GULLS = []
	PILLARS = []
	CRATES = []
	BRICKS = []
	COIN_BRICKS = [[4500, 360, 3], [15400, 360, 3]]
	SECRETS = [[1000, 360, 5], [12700, 360, 5]]
	PIPES = [[6900, 10]]
	PIPE_STYLE = "well"
	TEA = [Vector2(8200, 420)]
	SOUVENIR = [11920, 120, "res://assets/sprites/souvenir_booza.png", "بستنی بکداش دمشق"]
	CHECKPOINTS = [3150.0, 6450.0, 9250.0, 12500.0, 15200.0]
	GOAL_X = 16450.0
	HOUSES = []
	BUSHES = [500, 2900, 4300, 6600, 9400, 12000, 15800]
	ROCKS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


## coins on the path of a rider's middle (a bucket floor 90 px lower) for angles a0..a1
func _wheel_arc(pts: Array[Vector2], wi: int, n: int, a0: float, a1: float) -> void:
	var w: Array = WHEELS[wi]
	for i in n:
		var a := lerpf(a0, a1, i / float(n - 1))
		pts.append(Vector2(float(w[0]) + float(w[2]) * cos(a), float(w[1]) + float(w[2]) * sin(a) - 90.0))


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 4:
		pts.append(Vector2(300 + i * 80, GY - 60))
	_arc(pts, 1300, GY - 250, 3, 80.0)
	_wheel_arc(pts, 0, 5, PI + 0.5, TAU - 0.5)      # ring over the bank wheel
	for i in 3:
		pts.append(Vector2(2900 + i * 100, GY - 60))
	_wheel_arc(pts, 1, 4, PI + 0.6, TAU - 0.6)      # over the first river wheel
	for i in 4:
		pts.append(Vector2(4180 + i * 110, GY - 60))
	_arc(pts, 4800, GY - 250, 3, 80.0)
	_wheel_arc(pts, 2, 4, PI + 0.6, TAU - 0.6)
	for i in 3:
		pts.append(Vector2(6450 + i * 100, GY - 60))
	_wheel_arc(pts, 3, 4, PI + 0.7, TAU - 0.7)
	for i in 3:                                   # the island
		pts.append(Vector2(8100 + i * 100, GY - 60))
	_wheel_arc(pts, 4, 4, PI + 0.7, TAU - 0.7)
	for i in 4:
		pts.append(Vector2(9250 + i * 110, GY - 60))
	_arc(pts, 9800, GY - 250, 3, 80.0)
	for i in 3:                                   # over the cracked aqueduct bridge
		pts.append(Vector2(10240 + i * 105, GY - 60))
	_wheel_arc(pts, 5, 4, PI + 0.7, TAU - 0.9)    # up the tall wheel
	for i in 3:                                   # on the aqueduct
		pts.append(Vector2(11760 + i * 70, 170))
	_arc(pts, 12300, GY - 250, 3, 80.0)
	_wheel_arc(pts, 6, 6, PI + 0.3, TAU - 0.3)    # the last river wheel: a full ring
	for i in 5:                                   # run from the henchmen
		pts.append(Vector2(14000 + i * 140, GY - 60 - (70 if i % 2 == 1 else 0)))
	_arc(pts, 15600, GY - 250, 3, 80.0)
	for i in 2:
		pts.append(Vector2(16000 + i * 90, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
