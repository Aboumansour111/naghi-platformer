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
	LEVEL_END = 12100.0
	FAR_BG = "res://assets/bg/bg_far_paddy.jpg"
	MID_TINT = Color(0.8, 0.95, 0.82, 0.85)
	START_TOAST = "مرحلهٔ ۲ — شالیزار"
	GROUND = [[0, 1800], [2010, 3500], [3720, 5150], [5370, 7300], [7520, 9500], [9720, 12100]]
	PLATFORMS = [[2350, 470], [2700, 400], [3050, 330], [3610, 470],
		[4450, 215], [4780, 195], [5090, 215],   # sky path (sheep bounce from the pillar)
		[8350, 430]]
	PILLARS = [[4150, true], [6800, false]]
	CRATES = [[1100, 1], [5900, 1], [6150, 2], [6400, 1], [6650, 2],
		[10900, 1], [10996, 2], [11092, 3], [11188, 4]]   # stair-step climb
	BRICKS = [[8700, 519], [8810, 519], [8810, 438], [8920, 519]]
	COIN_BRICKS = [[700, 360, 1], [810, 360, 3], [920, 360, 1],
		[6980, 360, 1], [7090, 360, 5],
		[10200, 360, 1], [10310, 360, 3], [10420, 360, 1]]
	SECRETS = [[1500, 360, 5], [9200, 360, 8]]
	MUD = [[2300, 2600], [4500, 4800], [8000, 8300], [10500, 10750]]
	GEESE = [1350, 2850, 3200, 4000, 4650, 4950, 5700, 6275, 6525, 7750, 8450, 8580, 9100, 9300, 10100, 10650]
	TEA = [Vector2(8350, 370)]
	CHECKPOINT_X = 5600.0
	GOAL_X = 11650.0
	HOUSES = [[420, 1], [3950, 2], [9950, 1], [12000, 2]]
	BUSHES = [180, 1250, 2150, 3350, 4300, 5500, 6800, 7600, 8550, 9600, 10750, 11450]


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
	_arc(pts, 9610, GY - 150, 3, 80.0)            # pit 5
	for x in [10200, 10310, 10420]:
		pts.append(Vector2(x, 300))
	for i in 4:                                   # stair-step climb
		pts.append(Vector2(10900 + i * 96, GY - 96 * (i + 1) - 60))
	pts.append(Vector2(11300, 160))               # jump off the top
	pts.append(Vector2(11380, 220))
	pts.append(Vector2(11460, 300))
	for i in 2:
		pts.append(Vector2(11500 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
