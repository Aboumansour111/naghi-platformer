extends "res://scripts/level.gd"
## Level 35 "غار زیر آب" (world 7: Hormozgan, 4th level; Hormuz island: rainbow rock cliffs and a sea
## cave). New idea: AIR POCKETS - a flooded cave roof (HANG_WALLS) with domes where air is trapped
## (AIR_POCKETS). Under the roof the air runs down; in a pocket Naghi floats with his head in the air
## and his air comes back 8x fast. In a tidal bay the ebb drains the whole cave (walk it on the sand).
##  1. teach: a cave with no tide: a pocket right inside the mouth, then a short swim out.
##  2. test: a tidal cave with two pockets: swim pocket to pocket at high water, or wait for the ebb
##     and run the sand under the roof.
##  3. twist: a dark cave (FOG, sight 460 px): coins and jellyfish glow (FOG_GLOW), a glowing fish
##     waits at each pocket (GLOW_FISH), a current under the roof pushes back (-100 px/s).
##  4. finale: a big pocket in a tidal cave with the souvenir (a rainbow Hormuz sea shell), the lenj
##     hatch (secret hold), then (v0.11.1) the world's boss on the beach - the big crab of Hormuz
##     (boss_ram.gd skin "crab", three stomps on its shell, the stone gate drops) - and the camper bus.
## No stretch under the roof is longer than 7 s of swimming between two breaths (smoke test).


func _setup() -> void:
	LEVEL_END = 19300.0   # v0.11.1: +2500 for the boss beach
	FAR_BG = "res://assets/bg/bg_far_hormuz_cave.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۳۵ — غار زیر آب!"
	HINTS = [[2150, "غار زیر آب! زیر سقف هوا نیست؛ تو جیب هوا نفس بگیر"],
		[4900, "جزر که بشه کل غار خشک میشه! موقع مد، از جیب به جیب"],
		[8350, "غار تاریکه! دنبال ماهی نورانی برو"],
		[11850, "یه جیب هوای بزرگ... اون بالا چیه؟"]]
	GROUND = [[0, 2300], [3700, 5000], [7500, 8300], [10900, 11800], [14200, 19300]]
	SEA = [[2300, 3700], [5000, 7500], [8300, 10900], [11800, 14200]]
	# [x0, x1, low-water y, high-water y, period, phase]: the test cave and the finale cave
	TIDES = [[5000, 7500, 1040, 650, 20.0, 4.0],
		[11800, 14200, 1040, 650, 16.0, 2.0]]
	SANDBARS = [
		[5000, 5250, 960], [5300, 7250, 990], [7250, 7380, 890], [7380, 7500, 790],
		[11800, 12100, 960], [12100, 13950, 990], [13950, 14080, 890], [14080, 14200, 790]]
	WALL_TEX = "res://assets/sprites/stone_block.png"
	# cave roofs: rock from y=250 down to 780 (flooded at high water); domes up to 680 / 620 hold air
	HANG_WALLS = [
		[2700, 2760, 250, 780], [2760, 2960, 250, 680], [2960, 3450, 250, 780],
		[5400, 5800, 250, 780], [5800, 6000, 250, 680], [6000, 6500, 250, 780], [6500, 6700, 250, 680], [6700, 7200, 250, 780],
		[8700, 9100, 250, 780], [9100, 9300, 250, 680], [9300, 9700, 250, 780], [9700, 9900, 250, 680],
		[9900, 10300, 250, 780], [10300, 10450, 250, 680], [10450, 10600, 250, 780],
		[12200, 12600, 250, 780], [12600, 13300, 250, 620], [13300, 13800, 250, 780]]
	AIR_POCKETS = [[2760, 2960, 680, 880],
		[5800, 6000, 680, 880], [6500, 6700, 680, 880],
		[9100, 9300, 680, 880], [9700, 9900, 680, 880], [10300, 10450, 680, 880],
		[12600, 13300, 620, 900]]
	FOG = [[8450, 10750]]
	FOG_COLOR = Color(0.02, 0.04, 0.1)
	FOG_RADIUS = 460.0
	FOG_GLOW = true
	GLOW_FISH = [[8550, 760], [9200, 960], [9800, 960], [10375, 960], [10800, 720]]
	CURRENTS = [[8700, 10600, 780, 1180, -100.0]]
	JELLIES = [[8550, 950, 40, 2.8], [9500, 1000, 50, 2.6], [10100, 980, 50, 3.0]]
	URCHINS = [9050, 10250]
	AIR_BUBBLES = [[13550, 1000]]
	PLATFORMS = []
	GULLS = [[15600, 330, 220.0]]
	GEESE = [1400, 4200, [7900, 7600, 8200], 11300, 15200, 16000]
	CROWS = []
	PILLARS = []
	CRATES = [[700, 1], [4600, 1], [15500, 1], [15596, 2]]
	BRICKS = []
	COIN_BRICKS = [[1100, 360, 3], [16100, 360, 3]]
	SECRETS = [[1750, 360, 5], [4400, 360, 5]]
	PIPES = [[14900, 10]]
	PIPE_STYLE = "lenj"
	TEA = [Vector2(8000, 420)]
	SOUVENIR = [12950, 760, "res://assets/sprites/souvenir_shell.png", "صدف رنگی هرمز"]
	CHECKPOINTS = [2150.0, 4800.0, 7700.0, 11000.0, 14400.0]
	# v0.11.1 boss of the Hormozgan world: the big crab of Hormuz on the beach before the camper
	# (boss_ram.gd, skin "crab": sidles, snaps its claws 0.9 s, rushes; three stomps on its shell)
	BOSS = [16500.0, 17900.0]
	BOSS_SCRIPT = "res://scripts/boss_ram.gd"
	BOSS_SKIN = "crab"
	BOSS_GATE_TEX = "res://assets/sprites/stone_block.png"
	GOAL_X = 18950.0
	HOUSES = []
	BUSHES = [400, 2100, 3900, 7600, 11100, 14600, 16300, 18500]
	ROCKS = []
	WINDS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 3:
		pts.append(Vector2(300 + i * 80, GY - 60))
	pts.append(Vector2(700, GY - 96 - 60))
	_arc(pts, 1250, GY - 250, 3, 80.0)
	for i in 3:
		pts.append(Vector2(1900 + i * 90, GY - 60))
	# teaching cave: the mouth, the pocket, the swim out
	for i in 3:
		pts.append(Vector2(2400 + i * 100, 700))
	pts.append(Vector2(2820, 820))
	pts.append(Vector2(2900, 820))
	for i in 4:
		pts.append(Vector2(3050 + i * 110, 1000))
	pts.append(Vector2(3550, 700))
	for i in 3:
		pts.append(Vector2(3850 + i * 90, GY - 60))
	pts.append(Vector2(4600, GY - 96 - 60))
	pts.append(Vector2(4800, GY - 60))
	pts.append(Vector2(4880, GY - 60))
	# tidal cave: a coin road on the sand (low water) and a coin in each pocket (high water)
	for i in 9:
		pts.append(Vector2(5400 + i * 213, 930))
	pts.append(Vector2(5900, 820))
	pts.append(Vector2(6600, 820))
	pts.append(Vector2(7310, 830))
	pts.append(Vector2(7440, 730))
	for i in 3:
		pts.append(Vector2(7650 + i * 90, GY - 60))
	# dark cave: glowing coins at the mouth, deep between the pockets, one in each pocket
	pts.append(Vector2(8400, 700))
	pts.append(Vector2(8500, 700))
	for x in [8800, 8950, 9400, 9560, 10000, 10170, 10520]:
		pts.append(Vector2(x, 1100))
	for x in [9200, 9800, 10375]:
		pts.append(Vector2(x, 820))
	pts.append(Vector2(10750, 700))
	for i in 3:
		pts.append(Vector2(11000 + i * 90, GY - 60))
	_arc(pts, 11500, GY - 250, 3, 80.0)
	# finale cave
	for x in [12200, 12400, 13450, 13650]:
		pts.append(Vector2(x, 930))
	pts.append(Vector2(12750, 820))
	pts.append(Vector2(13150, 820))
	pts.append(Vector2(14010, 830))
	pts.append(Vector2(14140, 730))
	# run to the camper
	for i in 3:
		pts.append(Vector2(14500 + i * 90, GY - 60))
	pts.append(Vector2(15500, GY - 96 - 60))
	pts.append(Vector2(15596, GY - 192 - 60))
	_arc(pts, 15900, GY - 250, 3, 80.0)
	for i in 2:
		pts.append(Vector2(16200 + i * 80, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
