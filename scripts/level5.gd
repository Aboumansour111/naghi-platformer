extends "res://scripts/level.gd"
## Level 5 "ساحل خزر" (the Caspian shore). New: surf waves that roll over the wet sand (jump
## them) and fishing boats that ferry you over wide stretches of sea (the bazaar cart idea
## on water). Beats:
##  1. teach: one slow wave over a long safe beach, coins in the arc you jump it with.
##  2. test: first boat over a sea gap too wide to jump (the boat waits at the shore), waves
##     with a goose walking between them.
##  3. twist: a boat under a diving crow, and a risky high pier of crumbling planks full of
##     coins over open sea (the boat below is the safe way).
##  4. finale: quick waves, a short pier climb and the camper on the promenade.
## Sea = pits (PIT_WATER). Every wide gap has a boat; narrow gaps are normal jumps.


func _setup() -> void:
	ROLLERS = [[2740, 4560, 6.5, "melon"], [11560, 13060, 5.5, "melon", 2.0], [26410, 27670, 5.0, "melon", 1.0]]   # v0.15 world mechanic (final coords, after the remix)
	LEVEL_END = 16900.0
	FAR_BG = "res://assets/bg/bg_far_caspian.webp"
	MID_TINT = Color(1, 1, 1, 0)           # open sea: no hills layer
	START_TOAST = "مرحلهٔ ۵ — ساحل خزر"
	PIT_WATER = true
	GROUND = [[0, 2300], [2700, 4600], [4830, 6600], [7100, 9000], [9450, 11300],
		[11520, 13100], [13320, 14900],   # v0.11: the fishing coves
		[15130, 16900]]
	WAVES = [[900, 1800, 4.0, 0.6],             # teach: slow, alone
		[3000, 4300, 3.4, 0.0],                 # test: with geese
		[5250, 6350, 3.0, 1.0],
		[7500, 8800, 2.8, 0.4],
		[11950, 12350, 3.0, 0.5],               # v0.11: cove wave between the boats
		[15400, 16000, 2.6, 0.2]]               # finale
	# v0.7.1: boats 3 and 4 sail slower (2.4 -> 2.8 s, 2.0 -> 2.4 s): a boat that is just leaving
	# stays in reach longer, so boarding late drops you in the sea less (local bot 5 -> 3 falls).
	# Docking further up the sand (70-80 px, as in level 22) made it WORSE here (7-10 falls).
	BOATS = [[2250, 2680, 596, 2.2],            # sea gap 1 (400 px)
		[6550, 7080, 596, 2.8],                 # sea gap 3 (500 px) - under the risky pier
		[8950, 9430, 596, 2.4]]                 # sea gap 4 (450 px); v0.11: its crow waits past the gap (it knocked the bot off the boat)
	CRUMBLES = [[6690, 400], [6920, 400]]       # risky high pier over gap 3
	PLATFORMS = [[6470, 470]]                   # step up to the risky pier
	CROWS = [[5850, 400], [9750, 380], [10500, 400], [12100, 400]]
	PILLARS = [[8300, true]]   # bounce lands before the sea gap (9000)
	CRATES = [[10100, 1], [10196, 2], [15900, 1], [15996, 2], [16092, 3]]
	BRICKS = [[3800, 360], [3910, 360]]
	COIN_BRICKS = [[1300, 360, 2], [7950, 360, 4]]
	SECRETS = [[3600, 360, 6], [10600, 360, 8]]
	GEESE = [3300, 4000, 5500, 7800, 8650, 9800, 10450, 11950, 13800, 15600]
	TEA = [Vector2(7950, 290)]
	CHECKPOINT_X = 2200.0
	CHECKPOINTS = [2200.0, 4900.0, 7400.0, 9900.0, 12600.0, 15300.0]
	PIPES = [[13950, 4]]   # secret: a fisherman's well
	PIPE_STYLE = "well"
	GOAL_X = 16500.0
	HOUSES = [[300, 1]]
	BUSHES = [1900, 4500, 6400, 9200, 14800, 16800]


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:
		pts.append(Vector2(330 + i * 70, GY - 60))
	_arc(pts, 1250, GY - 200, 5, 60.0)            # jump the first wave
	for x in [1300]:
		pts.append(Vector2(x, 300))
	for i in 4:                                   # boat 1 ride
		pts.append(Vector2(2330 + i * 90, 470))
	_arc(pts, 3500, GY - 190, 3, 70.0)            # waves + geese
	for x in [3800, 3910]:
		pts.append(Vector2(x, 300))
	_arc(pts, 4715, GY - 170, 3, 80.0)            # gap 2 (jump)
	for i in 4:
		pts.append(Vector2(5100 + i * 70, GY - 60))
	_arc(pts, 5800, GY - 200, 3, 70.0)
	for i in 3:                                   # step platform
		pts.append(Vector2(6410 + i * 60, 410))
	for i in 7:                                   # risky pier, over open sea
		pts.append(Vector2(6620 + i * 60, 330))
	for i in 3:                                   # boat 2 (safe way)
		pts.append(Vector2(6700 + i * 120, 470))
	for i in 4:                                   # breathe
		pts.append(Vector2(7250 + i * 70, GY - 60))
	_arc(pts, 8100, GY - 200, 3, 70.0)
	for i in 5:                                   # sheep bounce
		pts.append(Vector2(8200 + i * 75, 150))
	for i in 3:                                   # boat 3
		pts.append(Vector2(9050 + i * 110, 470))
	for i in 4:
		pts.append(Vector2(9600 + i * 70, GY - 60))
	for c in [[10100, 1], [10196, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	_arc(pts, 11410, GY - 170, 2, 80.0)           # v0.11: cove jump
	_arc(pts, 13210, GY - 170, 2, 80.0)
	_arc(pts, 15015, GY - 170, 3, 80.0)           # gap 5 (jump)
	_arc(pts, 15700, GY - 200, 3, 70.0)
	for i in 3:                                   # pier climb
		pts.append(Vector2(15900 + i * 96, GY - 96 * (i + 1) - 60))
	pts.append(Vector2(16220, 200))
	pts.append(Vector2(16300, 270))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
