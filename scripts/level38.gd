extends "res://scripts/level.gd"
## Level 38 "سراب" (world 9: Kerman, 3rd level; the desert by the Bam citadel at midday). New idea:
## MIRAGES - false ledges hanging in the heat. Hot air shimmers over every mirage (the tell); when
## Naghi comes close it wavers and melts away, and a jump onto it falls straight through.
##  1. teach: a mirage over safe sand next to a real ledge: walk up to it and watch it melt.
##  2. test: mirages over the pits and over quicksand, where a ledge would look like a way out;
##     the real way is the ground (and a real ledge with no shimmer).
##  3. twist: a stair of ledges up to a high coin path where real and false steps are mixed: read
##     the shimmer before each jump.
##  4. finale: the climb to the souvenir (Pateh cloth) with mirage decoys, the qanat shaft (secret
##     gallery), scorpions, then the camper.


func _setup() -> void:
	GADGETS = [["devil", 15700, 16700, 5.0, 2.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 16800.0
	FAR_BG = "res://assets/bg/bg_far_bam.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	GROUND_TEX = "res://assets/sprites/ground_sand.png"
	SOIL_COLOR = Color(0.55, 0.4, 0.22)
	START_TOAST = "مرحلهٔ ۳۸ — سراب! هر چی می‌بینی راست نیست"
	HINTS = [[1000, "بالای اون سکو هوا می‌لرزه... سرابه! برو نزدیکش"],
		[3200, "روی سراب نپر! از زمین برو"],
		[6900, "پله‌ها قاطی‌ان: هر سکویی که هوا روش می‌لرزه الکیه"],
		[11700, "سوغاتی اون بالاست، ولی کدوم پله راستکیه؟"]]
	GROUND = [[0, 3300], [3540, 4700], [4940, 6200], [6440, 8000], [8240, 9700], [9940, 11200],
		[11440, 12600], [12840, 14600], [14840, 16800]]
	QUICKSAND = [[4100, 4400], [10300, 10600]]
	ALIEN_TEX = "res://assets/sprites/scorpion.png"
	ALIEN_HOP = false
	ALIEN_STOMP = false
	ALIENS = [[3900, 3640, 4050], [6800, 6500, 6950], [9200, 8800, 9600], [12100, 11500, 12300], [15600, 15000, 16000]]
	GEESE = [[2300, 2000, 2700], [5700, 5300, 6100]]
	GULLS = []
	PILLARS = []
	WALL_TEX = "res://assets/sprites/stone_block.png"
	# real ledges (no shimmer)
	PLATFORMS = [[1900, 430],
		[7000, 470], [7600, 270], [8000, 170],
		[11900, 430], [12500, 230]]
	# false ledges: [cx, top]
	MIRAGES = [[1400, 430],
		[3420, 400], [4250, 420], [4820, 380], [6320, 400],
		[7300, 370], [7850, 380], [8300, 230], [9820, 400],
		[11320, 380], [12200, 330], [12850, 230], [14720, 400], [15300, 430]]
	CROWS = []
	CRATE_TEX = "res://assets/sprites/crate.png"
	CRATES = [[700, 1], [9000, 1], [15800, 1], [15896, 2]]
	BRICKS = []
	COIN_BRICKS = [[5900, 360, 3], [15400, 360, 3]]
	SECRETS = [[2500, 360, 5], [10000, 360, 5]]
	PIPES = [[13300, 10]]
	PIPE_STYLE = "qanat"
	TEA = [Vector2(9300, 300)]
	SOUVENIR = [12500, 150, "res://assets/sprites/souvenir_pateh.png", "پتهٔ کرمان"]
	CHECKPOINTS = [2700.0, 5600.0, 8600.0, 11600.0, 14200.0]
	GOAL_X = 16450.0
	HOUSES = []
	BUSHES = [300, 2900, 9100, 14000]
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
	pts.append(Vector2(700, GY - 96 - 60))
	for i in 3:   # a little arc above the teaching mirage: you can jump to it from the sand
		pts.append(Vector2(1330 + i * 70, GY - 250))
	for i in 3:   # the real ledge next to it
		pts.append(Vector2(1830 + i * 70, 370))
	for i in 4:
		pts.append(Vector2(2100 + i * 80, GY - 60))
	for k in GROUND.size() - 1:   # a hop arc over every pit
		var a: float = GROUND[k][1]
		var b: float = GROUND[k + 1][0]
		_arc(pts, (a + b) / 2.0, GY - 170, 3, 80.0)
	for i in 3:   # up the real stair and along the high path
		pts.append(Vector2(6930 + i * 70, 410))
	for i in 3:
		pts.append(Vector2(7530 + i * 70, 210))
	for i in 3:
		pts.append(Vector2(7930 + i * 70, 110))
	for i in 5:
		pts.append(Vector2(8500 + i * 80, GY - 60))
	pts.append(Vector2(9000, GY - 96 - 60))
	for i in 3:
		pts.append(Vector2(10750 + i * 80, GY - 60))
	for i in 3:
		pts.append(Vector2(11830 + i * 70, 370))
	pts.append(Vector2(12430, 170))   # beside the souvenir
	pts.append(Vector2(12570, 170))
	for i in 4:
		pts.append(Vector2(13500 + i * 80, GY - 60))
	_arc(pts, 14200, GY - 260, 5, 80.0)
	for i in 4:
		pts.append(Vector2(15000 + i * 80, GY - 60))
	pts.append(Vector2(15800, GY - 96 - 60))
	pts.append(Vector2(15896, GY - 192 - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
