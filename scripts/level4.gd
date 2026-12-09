extends "res://scripts/level.gd"
## Level 4 "جنگل هیرکانی" (Hyrcanian forest). New: the hooded crow + crumbling planks as the
## main idea (see docs/LEVEL_DESIGN.md), in four beats:
##  1. teach (safe): a crow that only glides, coin column above it to invite a stomp; one
##     crumbling plank over flat ground (falling off costs nothing).
##  2. test: crows that dive (they hover and puff up first), a crumbling bridge over pit 2.
##  3. twist: a long bridge of crumbling planks over pit 4 with a diving crow above it, and a
##     risky high route of crumbling planks full of coins (fall = you land on the low bridge).
##  4. finale: a tree-stump stair climb with a jump-off coin trail, then the camper.
## Rest stretches after each hard part, three checkpoints, two secrets.


func _setup() -> void:
	LEVEL_END = 12800.0
	FAR_BG = "res://assets/bg/bg_far_forest.jpg"
	MID_TINT = Color(0.62, 0.78, 0.62, 0.85)
	START_TOAST = "مرحلهٔ ۴ — جنگل هیرکانی"
	GROUND = [[0, 2100], [2330, 3900], [4320, 6000], [6230, 7700], [8250, 10000], [10230, 12800]]
	PLATFORMS = [[4750, 440], [5020, 330], [7520, 460]]
	CRUMBLES = [[1750, 470],                           # teach: over safe ground
		[4005, GY], [4215, GY],                        # test: bridge over pit 2
		[7795, GY], [7975, GY], [8155, GY],            # twist: long bridge over pit 4
		[7760, 380], [7990, 380], [8220, 380]]         # risky high route above it
	# crows glide at y~400: walking under is safe (head ~482), a jump from below hurts, a
	# fall onto them knocks them out. Divers hover + puff up for 0.55 s before diving.
	CROWS = [[1250, 400, 160, false],                  # teach: glides only
		[3050, 400], [5800, 400], [7980, 190], [9300, 400], [10900, 400]]
	PILLARS = [[5300, true]]   # bounce lands before pit 3 (6000)
	CRATES = [[2700, 1], [6700, 1], [6796, 2],
		[11500, 1], [11596, 2], [11692, 3], [11788, 4]]
	BRICKS = [[6400, 519], [9000, 519], [9110, 519], [9110, 438], [9220, 519]]
	COIN_BRICKS = [[900, 360, 2], [7000, 360, 4]]
	SECRETS = [[3400, 360, 6], [9750, 360, 8]]
	GEESE = [2550, 3150, 3600, 4700, 5550, 6450, 7250, 8700, 9450, 10500, 11150]
	TEA = [Vector2(7000, 290)]
	CHECKPOINT_X = 4520.0
	CHECKPOINTS = [4520.0, 6400.0, 8450.0]
	GOAL_X = 12300.0
	HOUSES = []
	BUSHES = [150, 700, 1500, 2450, 3300, 3750, 4450, 5300, 6300, 7100, 8400, 9600, 10400, 11000, 12650]


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:                                   # follow me ->
		pts.append(Vector2(300 + i * 70, GY - 60))
	for x in [900]:
		pts.append(Vector2(x, 300))
	for i in 3:                                   # coin column above the gliding crow: stomp it
		pts.append(Vector2(1250, 320 - i * 60))
	for i in 3:                                   # teach plank: coins on it
		pts.append(Vector2(1690 + i * 60, 410))
	_arc(pts, 2215, GY - 170, 3, 80.0)            # pit 1
	for i in 4:
		pts.append(Vector2(2850 + i * 70, GY - 60))
	_arc(pts, 4110, GY - 130, 5, 80.0)            # pit 2: over the crumbling bridge
	for i in 3:                                   # rest + platforms
		pts.append(Vector2(4690 + i * 60, 380))
	for i in 3:
		pts.append(Vector2(4960 + i * 60, 270))
	for i in 6:                                   # sheep bounce, high
		pts.append(Vector2(5200 + i * 75, 150))
	_arc(pts, 6115, GY - 170, 3, 80.0)            # pit 3
	for x in [6700, 6796]:
		pts.append(Vector2(x, GY - 96 * (2 if x == 6796 else 1) - 60))
	for i in 3:                                   # rest before the twist
		pts.append(Vector2(7150 + i * 70, GY - 60))
	for i in 3:                                   # low bridge
		pts.append(Vector2(7840 + i * 150, GY - 70))
	for i in 9:                                   # risky high route over pit 4
		pts.append(Vector2(7700 + i * 70, 310))
	for i in 4:                                   # breathe
		pts.append(Vector2(8350 + i * 70, GY - 60))
	for i in 3:                                   # brick pyramid
		pts.append(Vector2(9000 + i * 110, 300 - (40 if i == 1 else 0)))
	_arc(pts, 10115, GY - 170, 3, 80.0)           # pit 5
	for i in 4:
		pts.append(Vector2(10700 + i * 70, GY - 60))
	for i in 4:                                   # stump stair climb
		pts.append(Vector2(11500 + i * 96, GY - 96 * (i + 1) - 60))
	pts.append(Vector2(11900, 160))               # jump off the top
	pts.append(Vector2(11980, 220))
	pts.append(Vector2(12060, 300))
	for i in 2:
		pts.append(Vector2(12120 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
