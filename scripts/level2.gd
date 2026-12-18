extends "res://scripts/level.gd"
## Level 2 "شالیزار" (rice paddies, northern Iran).
## Design follows classic platformer patterns, with original content:
##  1. teach-then-test: golden coin bricks and a lone goose on safe flat ground first;
##     mud is introduced on open ground before it shows up under enemies.
##  2. coin trails show the way and the rhythm of the jumps (rising platform steps).
##  3. risk-reward coin arcs over every pit (higher arc = more coins, more risk).
##  4. secrets: two invisible bonus blocks (faint shimmer hint) and a high "sky path"
##     reached by bouncing on the sheep, full of coins, that skips the muddy ground route.
##  5. short varied set pieces: crate "pipes" with geese between, tea power-up followed by
##     a goose parade, a brick pyramid, then a stair-step climb with a jump-off coin trail
##     before the truck. Generous checkpoint, no harder than level 1: fun > difficulty.


func _setup() -> void:
	ROLLERS = [[7560, 8630, 5.5, "melon"], [13360, 14460, 5.0, "melon", 2.0], [18870, 19700, 4.5, "melon", 1.0]]   # v0.15 world mechanic (final coords, after the remix)
	LEVEL_END = 15700.0
	FAR_BG = "res://assets/bg/bg_far_paddy.webp"
	MID_TINT = Color(0.8, 0.95, 0.82, 0.85)
	START_TOAST = "مرحلهٔ ۲ — شالیزار"
	GROUND = [[0, 1800], [2010, 3500], [3720, 5150], [5370, 7300], [7520, 9500],
		[9720, 10920], [11120, 12100], [12330, 13100],   # v0.11: the long paddy terraces
		[13320, 15700]]
	PLATFORMS = [[2350, 470], [2700, 400], [3050, 330], [3610, 470],
		[4450, 215], [4780, 195], [5090, 215],   # sky path (sheep bounce from the pillar)
		[8350, 430], [10560, 430], [12215, 470]]
	PILLARS = [[4150, true], [6800, false]]
	CRATES = [[1100, 1], [5900, 1], [6150, 2], [6400, 1], [6650, 2],
		[12450, 1], [12546, 2],   # terrace crates
		[14500, 1], [14596, 2], [14692, 3], [14788, 4]]   # stair-step climb
	BRICKS = [[8700, 519], [8810, 519], [8810, 438], [8920, 519]]
	COIN_BRICKS = [[700, 360, 1], [810, 360, 3], [920, 360, 1],
		[6980, 360, 1], [7090, 360, 5],
		[13800, 360, 1], [13910, 360, 3], [14020, 360, 1]]
	SECRETS = [[1500, 360, 5], [9200, 360, 8]]
	MUD = [[2300, 2600], [4500, 4800], [8000, 8300], [9900, 10250], [11650, 12000], [14100, 14350]]
	GEESE = [1350, 2850, 3200, 4000, 4650, 4950, 5700, 6275, 6525, 7750, 8450, 8580, 9100, 9300, 10050, 10450, 11800, 11950, 13700, 14250]
	TEA = [Vector2(8350, 370)]
	CHECKPOINT_X = 2800.0
	CHECKPOINTS = [2800.0, 5600.0, 8400.0, 11200.0, 13950.0]
	PIPES = [[11420, 8]]   # secret: an old stone well among the terraces
	PIPE_STYLE = "well"
	GOAL_X = 15250.0
	HOUSES = [[420, 1], [3950, 2], [10200, 2], [13550, 1], [15600, 2]]
	BUSHES = [180, 1250, 2150, 3350, 4300, 5500, 6800, 7600, 8550, 9800, 11300, 12500, 14350, 15050]


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:                                   # follow me ->
		pts.append(Vector2(260 + i * 70, GY - 60))
	for x in [700, 810, 920]:                     # on the golden bricks
		pts.append(Vector2(x, 300))
	_arc(pts, 1905, GY - 200, 5, 70.0)            # pit 1: high risky arc
	for p in [[2350, 410], [2700, 340], [3050, 270]]:   # rhythm steps
		pts.append(Vector2(p[0] - 35, p[1]))
		pts.append(Vector2(p[0] + 35, p[1]))
	_arc(pts, 3610, 400, 3, 70.0)                 # pit 2
	for i in 10:                                  # sky path
		pts.append(Vector2(4330 + i * 85, 140))
	for i in 3:                                   # muddy ground route
		pts.append(Vector2(4560 + i * 90, GY - 60))
	_arc(pts, 5260, GY - 160, 3, 80.0)            # pit 3
	for c in [[5900, 1], [6150, 2], [6400, 1], [6650, 2]]:   # crate rhythm
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	_arc(pts, 7410, GY - 170, 5, 60.0)            # pit 4
	pts.append(Vector2(8700, 460))
	pts.append(Vector2(8810, 380))
	pts.append(Vector2(8920, 460))
	# v0.11 terraces: mud under geese, a well with a cellar, three more pits
	_arc(pts, 9610, GY - 160, 2, 80.0)            # terrace pit A
	_arc(pts, 11020, GY - 170, 2, 80.0)           # terrace pit B
	_arc(pts, 12215, 410, 1, 70.0)                # terrace pit C, over the ledge
	pts.append(Vector2(12546, GY - 96 * 2 - 60))   # on the crates
	_arc(pts, 13210, GY - 150, 3, 80.0)            # pit 5
	for x in [13800, 13910, 14020]:
		pts.append(Vector2(x, 300))
	for i in 4:                                   # stair-step climb
		pts.append(Vector2(14500 + i * 96, GY - 96 * (i + 1) - 60))
	pts.append(Vector2(14900, 160))               # jump off the top
	pts.append(Vector2(14980, 220))
	pts.append(Vector2(15060, 300))
	for i in 2:
		pts.append(Vector2(15100 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
