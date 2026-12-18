extends "res://scripts/level.gd"
## Level 6 "جادهٔ چالوس، شب" (the Chalus mountain road at night). New: falling rocks on a
## rhythm (a growing shadow warns first) and a timed lantern run through a long road tunnel.
## Beats:
##  1. teach: one rock over a long flat road, coins exactly under it (wait for the beat).
##  2. test: two rocks out of phase, geese between them.
##  3. twist: the tunnel - lanterns light up at the entrance and you have 16 s to the exit,
##     with rocks, a pit and geese inside. Running out of time costs NO heart: you go back
##     to the tunnel mouth at once (instant retry). Checkpoint right before the tunnel.
##  4. finale: a cart over the river gap (risky high planks above it), a last rock, the climb.


func _setup() -> void:
	ROLLERS = [[5080, 6320, 5.5, "melon"], [18360, 19860, 5.5, "melon", 2.0]]   # v0.15 world mechanic (final coords, after the remix)
	LEVEL_END = 16900.0
	FAR_BG = "res://assets/bg/bg_far_chalus.webp"
	MID_TINT = Color(0.45, 0.55, 0.75, 0.9)
	START_TOAST = "مرحلهٔ ۶ — جادهٔ چالوس، شب"
	NIGHT = true
	GROUND = [[0, 2400], [2630, 4800], [5040, 7000], [7230, 9200], [9640, 11800],
		[12030, 13400], [13650, 15400],   # v0.11: the cliff road
		[15630, 16900]]
	ROCKS = [[1250, 3.4, 0.6],                          # teach
		[3300, 3.0, 0.0], [3750, 3.0, 1.5],              # test: out of phase
		[6400, 2.8, 0.0], [7700, 2.8, 1.4],              # tunnel
		[10700, 2.6, 0.3],
		[12500, 2.8, 0.2], [12900, 2.8, 1.4], [14300, 2.6, 0.7]]   # v0.11: the cliff road                               # finale
	TUNNELS = [[5600, 8650]]
	TIMED = [[5650, 8600, 16.0]]
	BOATS = [[9130, 9620, 596, 2.0]]   # river ferry, deck flush with the road
	CRUMBLES = [[9300, 390], [9520, 390]]               # risky high planks above the cart
	PLATFORMS = [[9050, 470]]
	CROWS = [[4300, 400], [10200, 400], [13000, 400]]
	PILLARS = [[2950, true]]   # bounce lands between the two rocks, not in pit 1
	CRATES = [[4100, 1], [4196, 2], [8300, 1],
		[15900, 1], [15996, 2], [16092, 3], [16188, 4]]
	BRICKS = [[1700, 370], [1810, 370]]
	COIN_BRICKS = [[1755, 150, 3], [10950, 360, 4]]
	SECRETS = [[3550, 360, 6], [11200, 360, 8]]
	GEESE = [3500, 4500, 5400, 6000, 6900, 7400, 8000, 9900, 10400, 11300, 12300, 13950, 16500]
	TEA = [Vector2(3250, 110)]
	CHECKPOINT_X = 2700.0
	CHECKPOINTS = [2700.0, 5250.0, 8700.0, 11600.0, 14150.0]
	PIPES = [[14750, 4]]   # secret: a roadside stone well
	PIPE_STYLE = "well"
	GOAL_X = 16600.0
	HOUSES = [[700, 2]]
	BUSHES = [300, 1500, 2500, 3100, 4700, 5200, 8800, 9700, 10800, 15700]


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:
		pts.append(Vector2(330 + i * 70, GY - 60))
	for i in 3:                                   # under the first rock: wait for the beat
		pts.append(Vector2(1180 + i * 70, GY - 60))
	for x in [1700, 1810]:
		pts.append(Vector2(x, 310))
	for i in 5:                                   # sheep bounce
		pts.append(Vector2(2900 + i * 75, 150))
	_arc(pts, 2515, GY - 170, 3, 80.0)            # pit 1
	for x in [3300, 3750]:                        # rock spots
		pts.append(Vector2(x, GY - 60))
	for c in [[4100, 1], [4196, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	_arc(pts, 4920, GY - 170, 3, 80.0)            # pit 2
	for i in 3:
		pts.append(Vector2(5300 + i * 70, GY - 60))
	for i in 8:                                   # tunnel: a coin trail sets the pace
		pts.append(Vector2(5800 + i * 140, GY - 60))
	_arc(pts, 7115, GY - 160, 3, 70.0)            # pit inside the tunnel
	for i in 6:
		pts.append(Vector2(7350 + i * 140, GY - 60))
	pts.append(Vector2(8300, GY - 156))
	for i in 3:                                   # rest after the tunnel
		pts.append(Vector2(8750 + i * 70, GY - 60))
	for i in 3:                                   # step platform
		pts.append(Vector2(8990 + i * 60, 410))
	for i in 7:                                   # risky high planks over the river
		pts.append(Vector2(9230 + i * 60, 320))
	for i in 3:                                   # cart ride (safe way)
		pts.append(Vector2(9250 + i * 120, 470))
	for i in 4:
		pts.append(Vector2(9900 + i * 70, GY - 60))
	_arc(pts, 11915, GY - 170, 2, 80.0)           # v0.11: cliff road pits
	_arc(pts, 13525, GY - 170, 2, 80.0)
	_arc(pts, 15515, GY - 170, 3, 80.0)           # pit 5
	for i in 4:                                   # climb
		pts.append(Vector2(15900 + i * 96, GY - 96 * (i + 1) - 60))
	pts.append(Vector2(16300, 160))
	pts.append(Vector2(16380, 230))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
