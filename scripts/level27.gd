extends "res://scripts/level.gd"
## Level 27 "کویر لوت" (world 9: Kerman). New ideas: QUICKSAND and SCORPIONS, then a SAND STORM.
##  1. teach: a quicksand patch on safe flat ground with coins above it (keep hopping across).
##  2. test: scorpions - they sting from every side, even from above: jump OVER them, never on them.
##  3. twist: kaluts (tall sandstone blocks), quicksand right before a kalut, scorpions next to sand.
##  v0.11 (~30% longer): the kalut corridor before the storm - two more gaps, a kalut with quicksand
##     behind it, scorpions on both sides, and a qanat shaft mouth with a hidden tunnel.
##  4. finale: a sand storm (head wind + only a circle of sight) with quicksand and a scorpion in it,
##     then a high ledge with the pistachio souvenir and the camper.


func _setup() -> void:
	GADGETS = [["devil", 1500, 2050, 4.0], ["devil", 15500, 16500, 5.0, 1.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 16300.0
	FAR_BG = "res://assets/bg/bg_far_lut.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	GROUND_TEX = "res://assets/sprites/ground_sand.png"
	SOIL_COLOR = Color(0.55, 0.4, 0.22)
	START_TOAST = "مرحلهٔ ۲۷ — کویر لوت. داغِ داغ!"
	HINTS = [[650, "شن روان! تند تند بپر وگرنه فرو میری"], [1150, "گردباد! پرتت می‌کنه هوا، مواظب باش"], [1450, "عقرب رو له نکن! از روش بپر"], [11350, "توفان شن! جلوتو نمی‌بینی، آروم برو"]]
	GROUND = [[0, 2400], [2630, 4800], [5030, 8100], [8330, 9600], [9830, 11200], [11430, 13600], [13830, 16300]]
	QUICKSAND = [[900, 1300], [3200, 3650], [5600, 6000], [9000, 9350], [12050, 12450], [14600, 14950]]
	ALIEN_TEX = "res://assets/sprites/scorpion.png"
	ALIEN_HOP = false
	ALIEN_STOMP = false
	ALIENS = [[1850, 1550, 2200], [4250, 3950, 4600], [6550, 6250, 6880], [7750, 7450, 8000], [10450, 10150, 10800], [13050, 12750, 13400], [15450, 15200, 15800]]
	WALL_TEX = "res://assets/sprites/stone_block.png"
	# v0.12 fix (phone report): the tall kalut at 7100 (288 px) was higher than a full jump (~259 px) and
	# only the bot got over it; a low kalut step (144 px) in front of it makes it two easy jumps
	STONE_WALLS = [[3750, 3850, 408], [7000, 7100, 456], [7100, 7200, 312], [8800, 8900, 408]]
	WINDS = [[11500, 13550, -150.0, 5.0, 0.0]]
	FOG = [[11500, 13550]]
	GEESE = []
	GULLS = [[2000, 330, 200.0]]
	PILLARS = []
	PLATFORMS = [[4450, 430], [14280, 420], [14560, 290]]
	CROWS = []
	CRATES = []
	BRICKS = []
	COIN_BRICKS = [[1500, 360, 3], [5300, 360, 3]]
	SECRETS = [[2900, 360, 6], [15200, 360, 6]]
	TEA = [Vector2(4450, 370)]
	PIPES = [[9980, 6]]
	PIPE_STYLE = "qanat"   # v0.11: a qanat shaft mouth with a hidden tunnel
	SOUVENIR = [14560, 200, "res://assets/sprites/souvenir_pistachio.png", "پستهٔ رفسنجان"]
	CHECKPOINTS = [2730.0, 5300.0, 8450.0, 11000.0, 13930.0]
	GOAL_X = 15950.0
	HOUSES = []
	BUSHES = []
	ROCKS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:
		pts.append(Vector2(300 + i * 70, GY - 60))
	for i in 5:                                   # over the first quicksand: hop, hop
		pts.append(Vector2(900 + i * 100, GY - 150 - (50 if i % 2 == 1 else 0)))
	_arc(pts, 1850, GY - 260, 3, 80.0)            # over the first scorpion
	for k in GROUND.size() - 1:
		var a: float = GROUND[k][1]
		var b: float = GROUND[k + 1][0]
		_arc(pts, (a + b) / 2.0, GY - 170, 3, 80.0)
	for i in 5:
		pts.append(Vector2(3200 + i * 110, GY - 150))
	pts.append(Vector2(3800, 408 - 60))            # on top of the kalut
	for i in 3:
		pts.append(Vector2(4390 + i * 60, 370))
	for i in 4:
		pts.append(Vector2(5600 + i * 110, GY - 150))
	_arc(pts, 6550, GY - 260, 3, 80.0)
	pts.append(Vector2(7150, 312 - 60))
	pts.append(Vector2(8850, 408 - 60))            # on top of the new kalut
	for i in 3:                                   # hop over the quicksand behind it
		pts.append(Vector2(9020 + i * 150, GY - 150))
	for i in 8:                                   # inside the storm
		pts.append(Vector2(11600 + i * 230, GY - 60 - (90 if i % 3 == 1 else 0)))
	_arc(pts, 13050, GY - 260, 3, 80.0)
	for i in 3:
		pts.append(Vector2(14220 + i * 60, 360))
	for i in 3:
		pts.append(Vector2(14500 + i * 60, 230))
	for i in 4:
		pts.append(Vector2(14620 + i * 100, GY - 150))
	_arc(pts, 15450, GY - 260, 3, 80.0)
	for i in 4:
		pts.append(Vector2(15650 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
