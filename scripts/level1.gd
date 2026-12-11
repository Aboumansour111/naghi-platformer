extends "res://scripts/level.gd"
## Level 1 "روستا" (world 1: the Mazandaran village). v0.11: its data used to be the defaults of
## level.gd (which every other level inherits); it now lives here so level 1 can change on its own.
## The defaults in level.gd stay exactly as they were.


func _setup() -> void:
	LEVEL_END = 11700.0
	GROUND = [[0, 1950], [2160, 3550], [3800, 5300], [5510, 7400], [7650, 9700], [9910, 11700]]
	PLATFORMS = [[1720, 420], [3675, 470], [4020, 450], [4330, 330], [7525, 460], [9220, 430], [9480, 320]]
	PILLARS = [[2520, true], [6820, false], [7120, true], [10700, false]]
	CRATES = [[900, 1], [1150, 1], [1246, 2], [2370, 1], [5020, 1], [5116, 2], [10350, 1], [10446, 2], [10542, 3]]
	BRICKS = [[3000, 370], [3110, 370], [3220, 370], [8000, 519], [8110, 519], [8110, 438], [8220, 519], [8220, 438], [8220, 357], [8330, 519], [8330, 438], [8440, 519]]
	GEESE = [1520, 2900, 3250, 4450, 4700, 4950, 6200, 6550, 8700, 8950, 9100, 10150, 10900]
	TEA = [Vector2(4330, 270)]
	CHECKPOINT_X = 5760.0
	GOAL_X = 11250.0
	HOUSES = [[600, 1], [3330, 2], [6080, 1], [8800, 2], [11560, 1]]
	BUSHES = [180, 1380, 2350, 3480, 3950, 5020, 5650, 6450, 7800, 9050, 9990, 10820]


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
	for i in 3:
		pts.append(Vector2(9160 + i * 60, 370))
	for i in 3:
		pts.append(Vector2(9420 + i * 60, 260))
	_arc(pts, 9805, GY - 170, 4, 80.0)       # pit 5
	for i in 6:
		pts.append(Vector2(10500 + i * 70, 270 - (40 if i < 3 else 0)))
	for i in 4:
		pts.append(Vector2(10950 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
