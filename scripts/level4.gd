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
	SOUVENIR = [5020, 255, "res://assets/sprites/souvenir_tea.png", "بستهٔ چای شمال"]   # v0.15: world 1's hidden souvenir, over the high forest ledge
	ROLLERS = [[2760, 3860, 5.5, "melon"], [10760, 11960, 5.0, "melon", 2.0], [25260, 26360, 4.5, "melon", 1.0]]   # v0.15 world mechanic (final coords, after the remix)
	LEVEL_END = 16600.0
	FAR_BG = "res://assets/bg/bg_far_forest.webp"
	MID_TINT = Color(0.62, 0.78, 0.62, 0.85)
	START_TOAST = "مرحلهٔ ۴ — جنگل هیرکانی"
	GROUND = [[0, 2100], [2330, 3900], [4320, 6000], [6230, 7700], [8250, 10300],
		[10720, 12000], [12230, 13800],   # v0.11: the old oaks
		[14030, 16600]]
	PLATFORMS = [[4750, 440], [5020, 330], [7520, 460]]
	CRUMBLES = [[1750, 470],                           # teach: over safe ground
		[4005, GY], [4215, GY],                        # test: bridge over pit 2
		[7795, GY], [7975, GY], [8155, GY],            # twist: long bridge over pit 4
		[7760, 380], [7990, 380], [8220, 380],
		[10405, GY], [10615, GY]]                      # risky high route above it; v0.11: bridge under a diver
	# crows glide at y~400: walking under is safe (head ~482), a jump from below hurts, a
	# fall onto them knocks them out. Divers hover + puff up for 0.55 s before diving.
	CROWS = [[1250, 400, 160, false],                  # teach: glides only
		[3050, 400], [5800, 400], [7980, 190], [9300, 400], [10510, 400], [11500, 400], [12900, 400], [14700, 400]]
	PILLARS = [[5300, true]]   # bounce lands before pit 3 (6000)
	CRATES = [[2700, 1], [6700, 1], [6796, 2],
		[15300, 1], [15396, 2], [15492, 3], [15588, 4]]
	BRICKS = [[6400, 519], [9000, 519], [9110, 519], [9110, 438], [9220, 519]]
	COIN_BRICKS = [[900, 360, 2], [7000, 360, 4]]
	SECRETS = [[3400, 360, 6], [9750, 360, 8]]
	GEESE = [2550, 3150, 3600, 4700, 5550, 6450, 7250, 8700, 9450, 11050, 13250, 14300, 14950]
	TEA = [Vector2(7000, 290)]
	CHECKPOINT_X = 2900.0
	CHECKPOINTS = [2900.0, 5700.0, 8450.0, 11200.0, 14200.0]
	PIPES = [[12600, 4]]   # secret: a mossy forest well
	PIPE_STYLE = "well"
	GOAL_X = 16100.0
	HOUSES = []
	BUSHES = [150, 700, 1500, 2450, 3300, 3750, 4450, 5300, 6300, 7100, 8400, 9600, 14200, 14800, 16450]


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
	for i in 6:                                   # risky high route over pit 4
		pts.append(Vector2(7720 + i * 100, 310))
	for i in 4:                                   # breathe
		pts.append(Vector2(8350 + i * 70, GY - 60))
	for i in 3:                                   # brick pyramid
		pts.append(Vector2(9000 + i * 110, 300 - (40 if i == 1 else 0)))
	_arc(pts, 10510, GY - 130, 3, 90.0)           # v0.11: over the crumbling bridge under a diver
	_arc(pts, 13915, GY - 170, 3, 80.0)           # pit 5
	for i in 4:
		pts.append(Vector2(14500 + i * 70, GY - 60))
	for i in 4:                                   # stump stair climb
		pts.append(Vector2(15300 + i * 96, GY - 96 * (i + 1) - 60))
	pts.append(Vector2(15700, 160))               # jump off the top
	pts.append(Vector2(15780, 220))
	pts.append(Vector2(15860, 300))
	for i in 2:
		pts.append(Vector2(15920 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
