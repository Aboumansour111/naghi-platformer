extends "res://scripts/level.gd"
## Level 28 "ماهان و قنات" (world 9: Kerman). New idea: the dark QANAT - an underground water channel
## where only a circle around Naghi is lit; the garden fountains lift you to high ledges.
##  1. teach: the Persian garden (Shazdeh-style) with water channels (normal jumps) and geese.
##  2. test: into the qanat: darkness, low ceiling, water gaps you only see when you are close.
##  3. twist: scorpions in the dark (jump over, never on them); the kolompeh souvenir on a ledge.
##  4. finale: back in the garden: fountains (geysers) throw Naghi up to a high coin path, the camper.


func _setup() -> void:
	LEVEL_END = 12500.0
	FAR_BG = "res://assets/bg/bg_far_shazdeh.jpg"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۲۸ — باغ ماهان و قنات"
	PIT_WATER = true
	HINTS = [[4300, "قنات! تاریکه، فقط دور و برت پیداست"], [4700, "عقرب‌ها تو تاریکی‌ان! از روشون بپر"],
		[10250, "فواره‌ها پرتت می‌کنن بالا!"]]
	GROUND = [[0, 2300], [2530, 4430], [4660, 6000], [6230, 7600], [7830, 9800], [10030, 12500]]
	TUNNELS = [[4500, 8600]]
	FOG = [[4500, 8600]]
	FOG_COLOR = Color(0.02, 0.015, 0.01)
	FOG_RADIUS = 280.0
	ALIEN_TEX = "res://assets/sprites/scorpion.png"
	ALIEN_HOP = false
	ALIEN_STOMP = false
	ALIENS = [[5300, 4800, 5800], [7000, 6500, 7400], [8250, 7950, 8500]]
	GEYSERS = [[10500, 3.0, 0.0], [11300, 3.0, 1.5]]
	GEESE = [[1200, 800, 1700], [3300, 2800, 3800], [9300, 8800, 9600]]
	GULLS = []
	PILLARS = []
	PLATFORMS = [[6800, 430], [10500, 180], [11300, 180]]
	CROWS = []
	CRATES = [[2000, 1], [9100, 1]]
	BRICKS = []
	COIN_BRICKS = [[1500, 360, 3], [3600, 360, 3]]
	SECRETS = [[2100, 360, 6], [11800, 360, 6]]
	TEA = [Vector2(9500, 300)]
	PIPES = []
	SOUVENIR = [6800, 350, "res://assets/sprites/souvenir_kolompeh.png", "کلمپهٔ کرمونی"]
	CHECKPOINTS = [2630.0, 4760.0, 6330.0, 7930.0, 10130.0]
	GOAL_X = 12150.0
	HOUSES = []
	BUSHES = [300, 2600, 10200, 11700]
	ROCKS = []
	WINDS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 6:
		pts.append(Vector2(300 + i * 70, GY - 60))
	for k in GROUND.size() - 1:
		var a: float = GROUND[k][1]
		var b: float = GROUND[k + 1][0]
		_arc(pts, (a + b) / 2.0, GY - 170, 3, 80.0)
	for i in 4:
		pts.append(Vector2(1900 + i * 70, GY - 60 - (96 if i == 1 else 0)))
	for i in 5:
		pts.append(Vector2(2800 + i * 120, GY - 60))
	for i in 10:                                  # the qanat: a coin trail through the dark
		pts.append(Vector2(4700 + i * 380, GY - 60))
	for i in 3:
		pts.append(Vector2(6740 + i * 60, 370))
	for i in 4:
		pts.append(Vector2(9000 + i * 110, GY - 60))
	for i in 4:                                   # fountain columns
		pts.append(Vector2(10500, 480 - i * 90))
		pts.append(Vector2(11300, 480 - i * 90))
	for i in 6:                                   # the high path between the fountains
		pts.append(Vector2(10620 + i * 110, 120))
	for i in 5:
		pts.append(Vector2(11500 + i * 80, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
