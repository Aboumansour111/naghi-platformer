extends "res://scripts/level.gd"
## Level 24 "مرجان‌های کیش" (world 7: Hormozgan). Almost all under water, over the Kish reef.
## New idea: the AIR. Rock roofs hide the surface, so under them only the air bubbles keep Naghi
## breathing (air bar, 10 s).
##  1. teach: open water, one short roof with a bubble right in the middle.
##  2. test: a long roof (1800 px) with two bubbles, jellyfish in the corridor, a helping current.
##  3. twist: a roof with a current pushing BACK and coral knolls to swim over (three bubbles under it).
##  v0.11 (~30% longer): roof 4, the coral arch - two bubbles under it, a knoll in the middle, then
##     a helping current out, and a beached lenj with a secret hold on the quay.
##  4. finale: open water with jellies, leap out at the quay; the souvenir pearl hides in a dip.


func _setup() -> void:
	LEVEL_END = 15600.0
	FAR_BG = "res://assets/bg/bg_far_hormuz.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۲۴ — مرجان‌های کیش. نفس عمیق!"
	HINTS = [[1250, "زیر سقف سنگی نمیشه رفت بالا؛ حباب‌ها نفس میدن!"],
		[4250, "جریان آب با توئه، برو!"],
		[8100, "جریان مخالف! پشت سر هم کرال بزن"]]
	GROUND = [[0, 1400], [14200, 15600]]
	SEA = [[1400, 14200]]
	WALL_TEX = "res://assets/sprites/stone_block.png"
	HANG_WALLS = [[2600, 3700, 560, 800], [5000, 6800, 560, 800], [8200, 9800, 560, 800],
		[7300, 7600, 980, 1180], [8700, 8900, 1000, 1180], [9300, 9500, 1000, 1180],
		[10600, 12000, 560, 800], [11200, 11400, 1000, 1180]]
	# v0.11.1: the back-current roof (8200-9800, ~10-11 s to cross against -110 px/s with one bubble)
	# got two more bubbles, one each side of the middle one: no more than ~3.3 s between breaths there
	AIR_BUBBLES = [[3150, 960], [5550, 960], [6300, 960], [8500, 960], [8950, 900], [9150, 980], [7450, 860], [10950, 960], [11650, 960]]
	CURRENTS = [[4200, 5000, 640, 1180, 170.0], [8200, 9800, 800, 1180, -110.0], [12000, 13000, 640, 1180, 150.0]]
	JELLIES = [[3300, 1040, 90, 2.8], [4700, 900, 180, 3.0], [5900, 1030, 110, 2.4],
		[6600, 1000, 120, 2.9], [7900, 880, 200, 3.4], [9600, 960, 120, 2.6], [10400, 900, 160, 3.0], [12400, 1000, 140, 2.7], [13800, 880, 180, 3.0]]
	URCHINS = [2100, 4500, 6900, 8000, 10800, 12700, 13600]
	GULLS = [[14600, 330, 200.0]]
	GEESE = [[800, 500, 1200], [14900, 14500, 15100]]
	PILLARS = []
	PLATFORMS = []
	CROWS = []
	CRATES = [[600, 1]]
	BRICKS = []
	COIN_BRICKS = []
	SECRETS = [[1000, 360, 6], [14800, 360, 6]]
	TEA = []
	PIPES = [[14400, 6]]
	PIPE_STYLE = "lenj"   # v0.11: a beached lenj with a secret hold
	SOUVENIR = [7700, 1110, "res://assets/sprites/souvenir_pearl.png", "مروارید کیش"]
	CHECKPOINTS = [2400.0, 4900.0, 7400.0, 10200.0, 12900.0]
	GOAL_X = 15250.0
	HOUSES = []
	BUSHES = [250, 14400]
	ROCKS = []
	WINDS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:
		pts.append(Vector2(250 + i * 70, GY - 60))
	for i in 4:                                   # dive in
		pts.append(Vector2(1550 + i * 90, 760 + i * 70))
	for i in 6:                                   # roof 1 corridor
		pts.append(Vector2(2700 + i * 160, 1000))
	for i in 5:                                   # helping current: a fast coin line
		pts.append(Vector2(4250 + i * 150, 900))
	for i in 8:                                   # roof 2 corridor, between the jellies
		pts.append(Vector2(5100 + i * 210, 1080 - (120 if i % 2 == 1 else 0)))
	for i in 3:                                   # over the first coral knoll
		pts.append(Vector2(7350 + i * 100, 900))
	for i in 6:                                   # against the current
		pts.append(Vector2(8250 + i * 250, 1060))
	for i in 6:                                   # v0.11 roof 4 corridor, over the knoll
		pts.append(Vector2(10700 + i * 220, 1080 - (160 if i in [2, 3] else 0)))
	for i in 4:                                   # out on the helping current
		pts.append(Vector2(12100 + i * 200, 900))
	for i in 4:
		pts.append(Vector2(13600 + i * 120, 760))
	for i in 6:                                   # open water before roof 1: up-and-down line
		pts.append(Vector2(1950 + i * 110, 820 + (i % 3) * 100))
	for i in 5:                                   # between roofs 1 and 2
		pts.append(Vector2(3850 + i * 70, 1120))
	for i in 5:                                   # over the knolls, against the current
		pts.append(Vector2(8800 + i * 140, 900))
	for i in 5:                                   # last open water
		pts.append(Vector2(13550 + i * 120, 1050))
	for i in 4:
		pts.append(Vector2(14500 + i * 80, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
