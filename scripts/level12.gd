extends "res://scripts/level.gd"
## Level 12 "کاپادوکیا" (world 3: Turkey). New idea: HOT-AIR BALLOONS. Stand in the basket and
## the burner lights: it RISES to a high route; step off and it sinks back home.
##  1. teach: one balloon on flat ground, a coin column shows where it goes, nothing can hurt you.
##  2. test: a balloon to a high shelf of coins between two canyon gaps; valley gusts below.
##  3. twist: crows + gulls along the chimneys; the balloon route is the safe way over them.
##  v0.11 (~30% longer): a fifth balloon over a crow and a gull, then a rock and a tailwind.
##  4. finale: the souvenir (nazar bead) sits only on the last balloon's top route, a cellar
##     pipe, and a cream Paykan with a carpet on the roof.


func _setup() -> void:
	GADGETS = [["lantern", 5700, 7300, 2.4, 0.5]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 17400.0
	FAR_BG = "res://assets/bg/bg_far_cappadocia.webp"
	MID_TINT = Color(1, 1, 1, 0)   # v0.6 polish: no ghosted green Mazandaran village layer here
	START_TOAST = "مرحلهٔ ۱۲ — کاپادوکیا، سوار بالن شو!"
	GOAL_SPRITE = "res://assets/sprites/goal_paykan.png"
	GROUND = [[0, 2600], [2830, 5000], [5230, 7400], [7630, 9900], [10130, 11300], [11530, 12900], [13130, 17400]]
	BALLOONS = [[1300, 560, 230], [4000, 560, 220], [6400, 560, 230], [11900, 560, 220], [15000, 560, 200]]
	PLATFORMS = [[1560, 220], [4260, 210], [6660, 220], [6900, 220], [12160, 210], [15260, 190]]
	WINDS = [[3000, 3800, -180.0, 4.5, 0.0], [8000, 9400, 200.0, 4.0, 1.0], [13300, 14200, 200.0, 4.0, 0.5]]
	GULLS = [[7000, 330, 200.0], [9000, 320, 200.0], [12500, 320, 200.0]]
	CROWS = [[6000, 380], [8600, 380, 220.0, true], [11000, 380]]
	PILLARS = []
	ROCKS = [[5600, 3.2, 0.5], [13800, 3.2, 1.0]]
	CRATES = [[2200, 1], [9600, 1], [9696, 2]]
	BRICKS = [[16500, 519], [16610, 519], [16610, 438]]
	COIN_BRICKS = [[700, 360, 3], [16200, 360, 3]]
	SECRETS = [[3500, 360, 6], [16000, 360, 6]]
	GEESE = [2000, 3300, 4600, [5800, 5500, 6200], 7900, [9200, 8900, 9500], [12300, 11700, 12700], 14600, 15800]
	TEA = [Vector2(6780, 150)]
	PIPES = [[14500, 14]]
	PIPE_STYLE = "well"   # v0.11: a village well instead of the green pipe
	SOUVENIR = [15300, 120, "res://assets/sprites/souvenir_nazar.png", "مهرهٔ چشم‌نظر"]
	CHECKPOINTS = [2950.0, 5500.0, 8000.0, 10500.0, 13300.0, 15900.0]
	GOAL_X = 16950.0
	HOUSES = []
	BUSHES = [400, 2700, 5100, 7500, 10000, 11400, 13000, 17200]


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 4:
		pts.append(Vector2(300 + i * 70, GY - 60))
	for i in 5:                                   # balloon 1: coins up its path
		pts.append(Vector2(1300, 460 - i * 60))
	for i in 3:
		pts.append(Vector2(1500 + i * 60, 160))   # top shelf
	_arc(pts, 2715, GY - 170, 3, 80.0)            # gap 1
	for i in 4:                                   # headwind
		pts.append(Vector2(3050 + i * 200, GY - 60))
	for i in 5:                                   # balloon 2
		pts.append(Vector2(4000, 460 - i * 60))
	for i in 3:
		pts.append(Vector2(4200 + i * 60, 150))
	_arc(pts, 5115, GY - 170, 3, 80.0)            # gap 2
	for i in 4:                                   # balloon 3 -> chimney top route
		pts.append(Vector2(6400, 460 - i * 70))
	for i in 6:
		pts.append(Vector2(6600 + i * 60, 160))
	_arc(pts, 7515, GY - 170, 3, 80.0)            # gap 3
	for i in 5:                                   # tailwind under gulls/crows
		pts.append(Vector2(8050 + i * 220, GY - 60))
	for c in [[9600, 1], [9696, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	_arc(pts, 10015, GY - 170, 3, 80.0)           # gap 4
	_arc(pts, 11415, GY - 170, 3, 80.0)           # v0.11 gap 5
	for i in 4:                                   # balloon 5 over a crow and a gull
		pts.append(Vector2(11900, 460 - i * 70))
	for i in 3:
		pts.append(Vector2(12100 + i * 60, 150))
	for i in 4:                                   # tailwind past the rock
		pts.append(Vector2(13350 + i * 200, GY - 60))
	for i in 4:                                   # balloon 4 -> souvenir
		pts.append(Vector2(15000, 460 - i * 70))
	for i in 3:
		pts.append(Vector2(15200 + i * 60, 130))
	for i in 4:
		pts.append(Vector2(15700 + i * 70, GY - 60))
	for i in 3:
		pts.append(Vector2(16500 + i * 110, 300 - (40 if i == 1 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
