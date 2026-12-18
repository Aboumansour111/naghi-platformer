extends "res://scripts/level.gd"
## Level 23 "هرمز" (world 7: Hormozgan). Rainbow hills, red-soil beach. New idea: SWIMMING.
##  1. teach: red-soil shore with gulls, then a calm lagoon (sea 1) with no enemies: jump taps are
##     strokes, a coin line just under the surface, a coin line deeper down, leap out at the far quay.
##  2. test: shore with geese and crates between the two seas.
##  3. twist: sea 2: jellyfish bob up and down, urchins on the bed; the air bar matters only if you
##     linger deep (the surface is always open here). The souvenir (red soil) sits on the deep bed.
##  v0.11 (~30% longer): sea 3, the reef channel - two jellies over two urchins and one air bubble,
##     then a quay with a gull, a goose and a beached lenj with a secret hold.
##  4. finale: rainbow hills, a gull, a normal gap, then the lenj boat.


func _setup() -> void:
	GADGETS = [["crab", 12100, 13450, 450.0], ["crab", 13800, 16100, 575.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 16500.0
	FAR_BG = "res://assets/bg/bg_far_hormuz.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۲۳ — جزیرهٔ هرمز. خاک سرخ و دریای آبی!"
	GOAL_SPRITE = "res://assets/sprites/goal_lenj.png"
	HINTS = [[3150, "بپر تو آب! هر ضربه به دکمهٔ پرش = یه کرال رو به بالا"], [4250, "به دیوار رسیدی؟ سطح آب کرال بزن تا بپری بیرون!"], [6000, "عروس دریایی و توتیا نیش می‌زنن! نوار نفس رو هم ببین"], [11750, "خرچنگ بندری! از کنارش نرو، بپر رو لاکش"]]
	GROUND = [[0, 2600], [2830, 3400], [4600, 6200], [8200, 9800], [11600, 13500], [13730, 16500]]
	SEA = [[3400, 4600], [6200, 8200], [9800, 11600]]
	JELLIES = [[6750, 880, 150, 3.0], [7300, 840, 170, 2.6], [7800, 900, 150, 3.2],
		[10300, 880, 150, 3.0], [11000, 860, 170, 2.8]]
	URCHINS = [6500, 7050, 7600, 10600, 11250]
	AIR_BUBBLES = [[7450, 1040], [10800, 1040]]
	GULLS = [[1500, 330, 200.0], [5300, 320, 200.0], [12300, 330, 200.0], [14600, 330, 220.0]]
	GEESE = [[1000, 700, 1300], [5000, 4750, 5400], [5800, 5550, 6050], [9100, 8400, 9400], [12800, 12400, 13200], [15000, 14500, 15300]]
	PILLARS = []
	PLATFORMS = [[5250, 430], [14300, 420]]
	CROWS = []
	CRATES = [[2000, 1], [5600, 1], [8700, 1], [8796, 2], [15500, 1]]
	BRICKS = []
	COIN_BRICKS = [[1400, 360, 3], [14800, 360, 3]]
	SECRETS = [[1900, 360, 6], [9000, 360, 6]]
	TEA = [Vector2(14300, 360)]
	PIPES = [[12000, 6]]
	PIPE_STYLE = "lenj"   # v0.11: a beached lenj with a secret hold
	SOUVENIR = [7950, 1110, "res://assets/sprites/souvenir_redsoil.png", "خاک سرخ هرمز"]
	CHECKPOINTS = [2930.0, 5500.0, 8300.0, 11700.0, 14400.0]
	GOAL_X = 16150.0
	HOUSES = []
	BUSHES = [300, 2700, 4800, 8400, 14000]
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
	pts.append(Vector2(2000, GY - 96 - 60))
	_arc(pts, 2715, GY - 170, 3, 80.0)            # gap 1
	for i in 6:                                   # lagoon: just under the surface ...
		pts.append(Vector2(3550 + i * 90, 720))
	for i in 5:                                   # ... and deeper down (a few strokes less)
		pts.append(Vector2(3700 + i * 110, 1000))
	for i in 3:
		pts.append(Vector2(4350 + i * 60, 760 - i * 40))
	for i in 3:                                   # platform over the geese
		pts.append(Vector2(5190 + i * 60, 370))
	for i in 4:                                   # sea 2: along the bed between the urchins
		pts.append(Vector2(6650 + i * 90 + (0 if i < 2 else 260), 1110))
	for i in 5:
		pts.append(Vector2(6400 + i * 300, 760))
	for i in 6:                                   # lagoon floor: a deep dive pays
		pts.append(Vector2(3550 + i * 150, 1120))
	for i in 6:                                   # sea 2: a wave of coins between the jellies
		pts.append(Vector2(6950 + i * 150, 960 + (60 if i % 2 == 0 else -60)))
	for i in 6:                                   # v0.11 sea 3: the reef channel
		pts.append(Vector2(10000 + i * 260, 900 + (80 if i % 2 == 1 else 0)))
	for i in 3:
		pts.append(Vector2(11400 + i * 60, 760 - i * 40))
	for i in 4:
		pts.append(Vector2(12350 + i * 100, GY - 60))
	for c in [[8700, 1], [8796, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	_arc(pts, 13615, GY - 170, 3, 80.0)            # gap 2
	for i in 3:
		pts.append(Vector2(14240 + i * 60, 360))
	for i in 4:
		pts.append(Vector2(15700 + i * 80, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
