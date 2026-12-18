extends "res://scripts/level.gd"
## Level 10 "اتوبان" (Tehran's highway and a construction site). New idea: LIFTS - yellow
## construction elevators that ride up and down. They lead to high coin routes (optional),
## then the road world's ideas come back once each, mixed: wind on the scaffolding, traffic,
## an oil slick. Finale: a cellar pipe and a white Peugeot Pars.
## v0.11 (~30% longer): a windy second site with a fourth lift and a falling rock, then a
## second slick under highway traffic; the cellar pipe is a site well.


func _setup() -> void:
	ROLLERS = [[2670, 3820, 5.0, "tire"], [7856, 9560, 6.0, "tire", 2.0], [14270, 16120, 6.5, "tire", 1.0]]   # v0.15 world mechanic (final coords, after the remix)
	LEVEL_END = 17400.0
	FAR_BG = "res://assets/bg/bg_far_site.webp"
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۱۰ — اتوبان، آسانسور کارگاهی!"
	GOAL_SPRITE = "res://assets/sprites/goal_pars.png"
	GROUND = [[0, 2400], [2630, 4600], [4830, 7000], [7230, 9600], [9830, 11900], [12130, 14000], [14230, 17400]]
	LIFTS = [[1500, 470, 160, 2.2], [5600, 470, 150, 2.0], [8200, 470, 160, 2.0], [12600, 470, 150, 2.0]]
	PILLARS = []   # (level 1 defaults would leak in otherwise)
	PLATFORMS = [[1760, 160], [5860, 150], [8460, 160], [12860, 150]]
	WINDS = [[2900, 4200, -200.0, 4.5, 0.0], [12300, 13900, -200.0, 4.5, 2.0]]
	TRAFFIC = [[6950, 4880, 3.0, "res://assets/sprites/goal_pars.png", 0.5],
		[11850, 10000, 3.0, "res://assets/sprites/goal_khavar.png", 2.0],
		[17300, 15200, 3.4, "res://assets/sprites/goal_pars.png", 1.5]]
	OIL = [[8700, 9000], [14600, 14900]]
	CROWS = [[3600, 360], [7600, 380, 220.0, true], [12400, 360]]
	ROCKS = [[3900, 3.0, 0.4], [13600, 3.0, 1.2]]
	CRATES = [[1000, 1], [7700, 1], [7796, 2]]
	BRICKS = [[16400, 519], [16510, 519], [16510, 438]]
	COIN_BRICKS = [[700, 360, 3], [9300, 360, 3]]
	SECRETS = [[4400, 360, 6], [15900, 360, 6]]
	GEESE = [2000, 3300, 5200, 6200, [7450, 7300, 7620], 9100, [10400, 9950, 10900], [11500, 11150, 11850], 14800, [15900, 15400, 16300]]
	TEA = [Vector2(5860, 80)]
	PIPES = [[11000, 14]]
	PIPE_STYLE = "well"   # v0.11: a site well instead of the green pipe
	CHECKPOINTS = [2750.0, 5300.0, 7900.0, 10500.0, 13100.0, 15700.0]
	GOAL_X = 16850.0
	HOUSES = []
	BUSHES = [400, 2500, 4700, 7100, 9700, 12200, 14300, 17200]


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
	_arc(pts, 12015, GY - 170, 3, 80.0)           # v0.11 gap 5 into the windy site
	for i in 2:                                   # lift 4 in the headwind
		pts.append(Vector2(12600, 380 - i * 70))
	for i in 3:
		pts.append(Vector2(12800 + i * 60, 70))
	for i in 2:
		pts.append(Vector2(14660 + i * 180, 380))  # over the second slick
	for i in 4:                                   # traffic on the highway
		pts.append(Vector2(10100 + i * 120, 380))
	for i in 3:
		pts.append(Vector2(15300 + i * 80, GY - 60))
	for i in 3:
		pts.append(Vector2(16400 + i * 110, 300 - (40 if i == 1 else 0)))
	for i in 4:
		pts.append(Vector2(16000 + i * 60, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
