extends "res://scripts/level.gd"
## Level 8 "جادهٔ هراز" (the Haraz mountain road) - world 2 "the road" opens. New idea: WIND.
## Gusts blow in a rhythm (windsocks mark the zone, streaks warn ~0.6 s early).
##  1. teach: a headwind on flat, safe ground (no enemies, no pits) - feel the push.
##  2. test: headwind + geese + a falling rock: time your run between gusts.
##  3. twist: a TAILWIND under gliding crows - you fly far, coins reward high jumps.
##  4. finale: a long headwind with rocks, then a warp pipe to a cellar, and the blue Khavar.
## Pits are never inside a wind zone (a gust must never decide a jump).


func _setup() -> void:
	LEVEL_END = 12600.0
	FAR_BG = "res://assets/bg/bg_far_haraz.jpg"
	MID_TINT = Color(0.86, 0.95, 0.86, 0.9)
	START_TOAST = "مرحلهٔ ۸ — جادهٔ هراز، باد می‌آد!"
	GOAL_SPRITE = "res://assets/sprites/goal_khavar.png"
	GROUND = [[0, 2200], [2430, 4300], [4530, 6800], [7030, 9000], [9230, 12600]]
	WINDS = [[900, 1900, -170.0, 4.0, 0.0], [2600, 4100, -200.0, 4.0, 1.0],
		[4700, 6200, 230.0, 3.6, 0.0], [7200, 8800, -220.0, 4.2, 0.5]]
	ROCKS = [[3300, 3.0, 0.0], [7600, 2.8, 0.5], [8300, 2.8, 1.6]]
	CROWS = [[5000, 380], [6000, 360], [8200, 380, 220.0, true]]
	PILLARS = []   # (level 1 defaults would leak in otherwise)
	PLATFORMS = [[5400, 430], [5700, 330], [10600, 450]]
	CRATES = [[1400, 1], [6400, 1], [6496, 2], [10300, 1]]
	BRICKS = [[11000, 519], [11110, 519], [11110, 438]]
	COIN_BRICKS = [[1200, 360, 3], [8000, 360, 3]]
	SECRETS = [[3800, 360, 6], [10800, 360, 6]]
	GEESE = [3000, 3600, 5200, 5800, 7400, 8500, [10100, 9930, 10230], 11400]
	TEA = [Vector2(5700, 270)]
	PIPES = [[9800, 20]]
	CHECKPOINTS = [2550.0, 4650.0, 7150.0, 9400.0]
	GOAL_X = 12000.0
	HOUSES = [[11650, 2]]
	BUSHES = [300, 2300, 4600, 6700, 7100, 9300, 11800]


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 6:                                   # windy flat: coins pull you through the gust
		pts.append(Vector2(950 + i * 160, GY - 60))
	_arc(pts, 2315, GY - 170, 3, 80.0)            # gap 1
	for i in 5:
		pts.append(Vector2(2700 + i * 120, GY - 60))
	pts.append(Vector2(3300, GY - 60))            # under the rock (go between drops)
	for i in 4:
		pts.append(Vector2(3850 + i * 70, GY - 60))
	_arc(pts, 4415, GY - 170, 3, 80.0)            # gap 2
	for i in 4:                                   # tailwind: high coins for long jumps
		pts.append(Vector2(4900 + i * 120, 330))
	for i in 3:
		pts.append(Vector2(5340 + i * 60, 370))   # platform 1
	for i in 3:
		pts.append(Vector2(5640 + i * 60, 210))   # platform 2 (risky high)
	for i in 4:
		pts.append(Vector2(6000 + i * 70, GY - 60))
	for c in [[6400, 1], [6496, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	_arc(pts, 6915, GY - 170, 3, 80.0)            # gap 3
	for i in 6:                                   # long headwind with rocks
		pts.append(Vector2(7250 + i * 220, GY - 60))
	_arc(pts, 9115, GY - 170, 3, 80.0)            # gap 4
	for i in 3:
		pts.append(Vector2(9450 + i * 70, GY - 60))
	for i in 3:                                   # rest after the cellar
		pts.append(Vector2(10050 + i * 70, GY - 60))
	for i in 3:
		pts.append(Vector2(10540 + i * 60, 390))
	for i in 3:
		pts.append(Vector2(11000 + i * 110, 300 - (40 if i == 1 else 0)))
	for i in 6:                                   # victory lap
		pts.append(Vector2(11300 + i * 70, GY - 60 - (40 if i % 2 == 0 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
