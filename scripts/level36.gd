extends "res://scripts/level.gd"
## Level 36 "کمربند سیارک‌ها" (world 8: space, 3rd level; the asteroid belt under Jupiter). Moon-like
## gravity (0.4). New idea: ASTEROIDS - round rocks floating over the void. Each one PULLS a falling
## Naghi toward it (the dotted circle shows how far), bending his fall onto its top; a jump always
## leaves freely. Wide voids are crossed rock to rock.
##  1. teach: one big asteroid in a short void, right at ground level - jump, get pulled in.
##  2. test: a chain of three over a long void.
##  3. twist: smaller rocks further apart, high-low, meteors at the landings and aliens.
##  4. finale: rocks stepping up to the souvenir (an iron meteorite), the old capsule hatch (secret
##     cargo bay), then the camper.


func _setup() -> void:
	GADGETS = [["portal", 1200, 3700]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 16800.0
	FAR_BG = "res://assets/bg/bg_far_asteroids.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	SOIL_COLOR = Color(0.3, 0.3, 0.34)
	GROUND_TEX = "res://assets/sprites/ground_moon.png"
	SKY_TOP = Color(0.03, 0.04, 0.1)
	START_TOAST = "مرحلهٔ ۳۶ — کمربند سیارک‌ها!"
	GRAVITY_MUL = 0.4
	HELMET = true
	HINTS = [[2350, "سیارک تو رو به طرف خودش می‌کشه! بپر رو سیارک"],
		[5000, "از سیارک به سیارک!"],
		[8450, "سیارک‌های کوچیک‌تر، دورتر... حواست به شهاب‌سنگ باشه"],
		[12100, "یه چیزی اون بالا برق می‌زنه..."]]
	GROUND = [[0, 2600], [3500, 5200], [7300, 8600], [10700, 12200], [14300, 16800]]
	# [cx, cy, radius, pull radius]: the top of each rock is cy - radius. Rock to rock = one full jump.
	ASTEROIDS = [[3150, 730, 130, 380],
		[5760, 720, 120, 340], [6350, 720, 120, 340], [6940, 720, 120, 340],
		[9160, 685, 85, 300], [9720, 625, 85, 300], [10340, 685, 85, 300],
		[12760, 710, 110, 320], [13300, 610, 110, 320], [13950, 710, 110, 320]]
	METEORS = [[4300, 3.0, 0.4], [4800, 3.0, 2.2], [8100, 2.8, 1.6], [11200, 3.0, 0.9], [11700, 2.8, 2.0], [15300, 2.8, 1.2]]
	ALIENS = [[4400, 3800, 5000], [7900, 7500, 8500], [11400, 10900, 12100], [15600, 15000, 16200]]
	GEESE = []
	GULLS = []
	PILLARS = []
	WALL_TEX = "res://assets/sprites/stone_block.png"
	STONE_WALLS = []
	PLATFORMS = [[1700, 400]]
	CROWS = []
	CRATE_TEX = "res://assets/sprites/stone_block.png"
	CRATES = [[900, 1], [7800, 1], [15500, 1], [15596, 2]]
	BRICKS = []
	COIN_BRICKS = [[3900, 360, 3], [16000, 360, 3]]
	SECRETS = [[1200, 360, 5], [11700, 360, 5]]
	PIPES = [[14900, 10]]
	PIPE_STYLE = "hatch"
	TEA = [Vector2(1700, 340)]
	SOUVENIR = [13300, 220, "res://assets/sprites/souvenir_meteorite.png", "شهاب‌سنگ آهنی"]
	CHECKPOINTS = [2400.0, 5000.0, 7700.0, 11000.0, 14450.0]
	GOAL_X = 16450.0
	HOUSES = []
	BUSHES = []
	ROCKS = []
	WINDS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:
		pts.append(Vector2(300 + i * 80, GY - 60))
	pts.append(Vector2(900, GY - 96 - 60))
	for i in 3:
		pts.append(Vector2(1640 + i * 60, 340))
	for i in 4:
		pts.append(Vector2(2000 + i * 90, GY - 60))
	# two coins on top of each asteroid
	for a in ASTEROIDS:
		var top: float = float(a[1]) - float(a[2])
		pts.append(Vector2(float(a[0]) - 40.0, top - 60.0))
		pts.append(Vector2(float(a[0]) + 40.0, top - 60.0))
	for i in 5:
		pts.append(Vector2(3700 + i * 90, GY - 60))
	for i in 4:
		pts.append(Vector2(4700 + i * 90, GY - 60))
	for i in 5:
		pts.append(Vector2(7450 + i * 90, GY - 60))
	pts.append(Vector2(7800, GY - 96 - 60))
	for i in 3:
		pts.append(Vector2(8150 + i * 90, GY - 60))
	for i in 5:
		pts.append(Vector2(10900 + i * 90, GY - 60))
	_arc(pts, 11300, GY - 260, 5, 80.0)
	for i in 3:
		pts.append(Vector2(12000 + i * 60, GY - 60))
	pts.append(Vector2(13230, 230))   # beside the souvenir
	pts.append(Vector2(13370, 230))
	for i in 3:
		pts.append(Vector2(14500 + i * 90, GY - 60))
	pts.append(Vector2(15500, GY - 96 - 60))
	pts.append(Vector2(15596, GY - 192 - 60))
	_arc(pts, 15950, GY - 260, 5, 80.0)
	for i in 3:
		pts.append(Vector2(16100 + i * 80, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
