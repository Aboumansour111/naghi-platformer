extends "res://scripts/level.gd"
## Level 10 "اتوبان" (Tehran's highway and a construction site). New idea: LIFTS - yellow
## construction elevators that ride up and down. They lead to high coin routes (optional),
## then the road world's ideas come back once each, mixed: wind on the scaffolding, traffic,
## an oil slick. Finale: a cellar pipe and a white Peugeot Pars.


func _setup() -> void:
	LEVEL_END = 13400.0
	FAR_BG = "res://assets/bg/bg_far_site.jpg"
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۱۰ — اتوبان، آسانسور کارگاهی!"
	GOAL_SPRITE = "res://assets/sprites/goal_pars.png"
	GROUND = [[0, 2400], [2630, 4600], [4830, 7000], [7230, 9600], [9830, 13400]]
	LIFTS = [[1500, 470, 160, 2.2], [5600, 470, 150, 2.0], [8200, 470, 160, 2.0]]
	PILLARS = []   # (level 1 defaults would leak in otherwise)
	PLATFORMS = [[1760, 160], [5860, 150], [8460, 160]]
	WINDS = [[2900, 4200, -200.0, 4.5, 0.0]]
	TRAFFIC = [[6950, 4880, 3.0, "res://assets/sprites/goal_pars.png", 0.5],
		[13300, 10000, 3.6, "res://assets/sprites/goal_khavar.png", 2.0]]
	OIL = [[8700, 9000]]
	CROWS = [[3600, 360], [7600, 380, 220.0, true]]
	ROCKS = [[3900, 3.0, 0.4]]
	CRATES = [[1000, 1], [7700, 1], [7796, 2]]
	BRICKS = [[12400, 519], [12510, 519], [12510, 438]]
	COIN_BRICKS = [[700, 360, 3], [9300, 360, 3]]
	SECRETS = [[4400, 360, 6], [11900, 360, 6]]
	GEESE = [2000, 3300, 5200, 6200, [7450, 7300, 7620], 9100, [10400, 9950, 10900], [11500, 11150, 12300]]
	TEA = [Vector2(5860, 80)]
	PIPES = [[11000, 20]]
	CHECKPOINTS = [2750.0, 4950.0, 7350.0, 9950.0]
	GOAL_X = 12850.0
	HOUSES = []
	BUSHES = [400, 2500, 4700, 7100, 9700, 13200]


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 4:
		pts.append(Vector2(300 + i * 70, GY - 60))
	for i in 4:                                   # lift 1: coins up the shaft
		pts.append(Vector2(1500, 380 - i * 70))
	for i in 3:
		pts.append(Vector2(1700 + i * 60, 80))    # top platform (optional)
	for i in 3:
		pts.append(Vector2(2050 + i * 80, GY - 60))
	_arc(pts, 2515, GY - 170, 3, 80.0)            # gap 1
	for i in 6:                                   # headwind on the scaffolding road
		pts.append(Vector2(2950 + i * 210, GY - 60))
	_arc(pts, 4715, GY - 170, 3, 80.0)            # gap 2
	for i in 3:
		pts.append(Vector2(5000 + i * 70, GY - 60))
	for i in 4:                                   # lift 2
		pts.append(Vector2(5600, 380 - i * 70))
	for i in 3:
		pts.append(Vector2(5800 + i * 60, 70))
	for c in [[7700, 1], [7796, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	_arc(pts, 7115, GY - 170, 3, 80.0)            # gap 3
	for i in 3:
		pts.append(Vector2(7400 + i * 80, GY - 60))
	for i in 4:                                   # lift 3
		pts.append(Vector2(8200, 380 - i * 70))
	for i in 3:
		pts.append(Vector2(8400 + i * 60, 80))
	for i in 3:
		pts.append(Vector2(8720 + i * 120, 380))  # over the oil
	_arc(pts, 9715, GY - 170, 3, 80.0)            # gap 4
	for i in 4:                                   # traffic on the highway
		pts.append(Vector2(10100 + i * 120, 380))
	for i in 3:
		pts.append(Vector2(11300 + i * 80, GY - 60))
	for i in 3:
		pts.append(Vector2(12400 + i * 110, 300 - (40 if i == 1 else 0)))
	for i in 4:
		pts.append(Vector2(12000 + i * 60, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
