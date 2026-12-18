extends "res://scripts/level.gd"
## Level 28 "ماهان و قنات" (world 9: Kerman). New idea: the dark QANAT - an underground water channel
## where only a circle around Naghi is lit; the garden fountains lift you to high ledges.
##  1. teach: the Persian garden (Shazdeh-style) with water channels (normal jumps) and geese.
##  2. test: into the qanat: darkness, low ceiling, water gaps you only see when you are close.
##  3. twist: scorpions in the dark (jump over, never on them); the kolompeh souvenir on a ledge.
##  4. finale: back in the garden: fountains (geysers) throw Naghi up to a high coin path, the camper.


## v0.11 (~30% longer): the lower garden terraces after the qanat - two more water channels, a
## fountain up to a ledge, a scorpion under it, a goose and a qanat shaft mouth with a hidden tunnel.


func _setup() -> void:
	GADGETS = [["devil", 2600, 4380, 5.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 16300.0
	FAR_BG = "res://assets/bg/bg_far_shazdeh.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۲۸ — باغ ماهان و قنات"
	PIT_WATER = true
	HINTS = [[4300, "قنات! تاریکه، فقط دور و برت پیداست"], [4700, "عقرب‌ها تو تاریکی‌ان! از روشون بپر"],
		[14050, "فواره‌ها پرتت می‌کنن بالا!"]]
	GROUND = [[0, 2300], [2530, 4430], [4660, 6000], [6230, 7600], [7830, 10400], [10630, 12000], [12230, 13600], [13830, 16300]]
	TUNNELS = [[4500, 8600]]
	FOG = [[4500, 8600]]
	FOG_COLOR = Color(0.02, 0.015, 0.01)
	FOG_RADIUS = 400.0   # v0.11.1: was 280 (a scorpion came into sight only ~1 s before you reached it)
	FOG_GLOW_ALIENS = true   # v0.11.1: the scorpions glow warm through the dark
	ALIEN_TEX = "res://assets/sprites/scorpion.png"
	ALIEN_HOP = false
	ALIEN_STOMP = false
	ALIENS = [[5300, 4800, 5800], [7000, 6500, 7400], [8250, 7950, 8500], [11650, 11350, 11900]]
	GEYSERS = [[11000, 3.0, 0.7], [14300, 3.0, 0.0], [15100, 3.0, 1.5]]
	GEESE = [[1200, 800, 1700], [3300, 2800, 3800], [9300, 8800, 9600], [10150, 9950, 10330]]
	GULLS = []
	PILLARS = []
	PLATFORMS = [[6800, 430], [11250, 200], [14300, 180], [15100, 180]]
	CROWS = []
	CRATES = [[2000, 1], [9100, 1], [12600, 1], [12696, 2]]
	BRICKS = []
	COIN_BRICKS = [[1500, 360, 3], [3600, 360, 3]]
	SECRETS = [[2100, 360, 6], [15600, 360, 6]]
	TEA = [Vector2(9500, 300)]
	PIPES = [[13050, 6]]
	PIPE_STYLE = "qanat"   # v0.11: a qanat shaft mouth with a hidden tunnel
	SOUVENIR = [6800, 350, "res://assets/sprites/souvenir_kolompeh.png", "کلمپهٔ کرمونی"]
	CHECKPOINTS = [2630.0, 5300.0, 7930.0, 10700.0, 13930.0]
	GOAL_X = 15950.0
	HOUSES = []
	BUSHES = [300, 2600, 14000, 15500]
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
	for i in 3:                                   # v0.11 fountain to the ledge
		pts.append(Vector2(11000, 480 - i * 110))
	for i in 3:
		pts.append(Vector2(11190 + i * 60, 140))
	for c in [[12600, 1], [12696, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	for i in 4:                                   # fountain columns
		pts.append(Vector2(14300, 480 - i * 90))
		pts.append(Vector2(15100, 480 - i * 90))
	for i in 6:                                   # the high path between the fountains
		pts.append(Vector2(14420 + i * 110, 120))
	for i in 5:
		pts.append(Vector2(15300 + i * 80, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
