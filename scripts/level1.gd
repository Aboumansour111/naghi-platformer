extends "res://scripts/level.gd"
## Level 1 "روستا" (world 1: the Mazandaran village). v0.11: its data used to be the defaults of
## level.gd (which every other level inherits); it now lives here so level 1 can change on its own.
## The defaults in level.gd stay exactly as they were.
## v0.11 (~30% longer): the village lanes - a pit, a sheep on a rock to bounce up to a coin line, a
## crate step and a goose, another pit, a ledge, and the village well with a hidden cistern.


func _setup() -> void:
	ROLLERS = [[8510, 9260, 6.0, "melon"], [22371, 23150, 5.0, "melon", 1.5]]   # v0.15 world mechanic (final coords, after the remix)
	HINTS = [[7900, "هندوانه داره قِل می‌خوره! از روش بپر!"]]
	LEVEL_END = 15200.0
	GROUND = [[0, 1950], [2160, 3550], [3800, 5300], [5510, 7400], [7650, 9300], [9520, 10800], [11020, 13200], [13410, 15200]]
	PLATFORMS = [[1720, 420], [3675, 470], [4020, 450], [4330, 330], [7525, 460], [11400, 430], [12720, 430], [12980, 320]]
	PILLARS = [[2520, true], [6820, false], [7120, true], [9900, true], [14200, false]]
	CRATES = [[900, 1], [1150, 1], [1246, 2], [2370, 1], [5020, 1], [5116, 2], [10350, 1], [10446, 2], [13850, 1], [13946, 2], [14042, 3]]
	BRICKS = [[3000, 370], [3110, 370], [3220, 370], [8000, 519], [8110, 519], [8110, 438], [8220, 519], [8220, 438], [8220, 357], [8330, 519], [8330, 438], [8440, 519]]
	GEESE = [1520, 2900, 3250, 4450, 4700, 4950, 6200, 6550, [10150, 10000, 10250], 12200, 12450, 12600, 13650, 14400]
	TEA = [Vector2(4330, 270)]
	CHECKPOINT_X = 5760.0
	SECRETS = [[6400, 360, 4], [12900, 360, 4]]   # v0.11: two hidden blocks, like every level
	CHECKPOINTS = [3000.0, 5760.0, 8500.0, 11200.0, 13900.0]
	PIPES = [[11750, 6]]
	PIPE_STYLE = "well"   # v0.11: the village well with a hidden cistern
	GOAL_X = 14750.0
	HOUSES = [[600, 1], [3330, 2], [6080, 1], [12300, 2], [15060, 1]]
	BUSHES = [180, 1380, 2350, 3480, 3950, 5020, 5650, 6450, 7800, 12550, 13490, 14320]


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	# tutorial line
	for i in 5:
		pts.append(Vector2(420 + i * 70, GY - 60))
	# over crate stairs
	for i in 4:
		pts.append(Vector2(1110 + i * 70, GY - 290 - (20 if i in [1, 2] else 0)))
	# floating platform
	for i in 3:
		pts.append(Vector2(1650 + i * 70, 360))
	_arc(pts, 2055, GY - 140, 3, 90.0)       # pit 1
	# sheep bounce reward (high)
	for i in 6:
		pts.append(Vector2(2420 + i * 70, 150))
	for i in 3:
		pts.append(Vector2(3040 + i * 70 - 30, 300))   # above bricks
	_arc(pts, 3675, 330, 3, 70.0)            # pit 2
	for i in 3:
		pts.append(Vector2(3960 + i * 60, 390))
	for i in 5:
		pts.append(Vector2(4500 + i * 80, GY - 60))
	_arc(pts, 5405, GY - 150, 3, 90.0)       # pit 3
	for i in 4:
		pts.append(Vector2(6250 + i * 70, GY - 60))
	for i in 3:
		pts.append(Vector2(6750 + i * 70, 300))   # on pillar
	for i in 5:
		pts.append(Vector2(7000 + i * 75, 140))   # sheep bounce 2
	_arc(pts, 7525, 400, 3, 70.0)            # pit 4
	for i in 3:
		pts.append(Vector2(8110 + i * 110, 300 - i * 40))   # brick pyramid
	_arc(pts, 9410, GY - 170, 3, 80.0)       # v0.11 new pit a
	for i in 4:
		pts.append(Vector2(9800 + i * 90, 140))   # sheep bounce 3
	for c in [[10350, 1], [10446, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	_arc(pts, 10910, GY - 170, 3, 80.0)      # new pit b
	for i in 3:
		pts.append(Vector2(11340 + i * 60, 370))
	for i in 3:
		pts.append(Vector2(12660 + i * 60, 370))
	for i in 3:
		pts.append(Vector2(12920 + i * 60, 260))
	_arc(pts, 13305, GY - 170, 4, 80.0)       # pit 5
	for i in 6:
		pts.append(Vector2(14000 + i * 70, 270 - (40 if i < 3 else 0)))
	for i in 4:
		pts.append(Vector2(14450 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
