extends "res://scripts/level.gd"
## Level 8 "جادهٔ هراز" (the Haraz mountain road) - world 2 "the road" opens. New idea: WIND.
## Gusts blow in a rhythm (windsocks mark the zone, streaks warn ~0.6 s early).
##  1. teach: a headwind on flat, safe ground (no enemies, no pits) - feel the push.
##  2. test: headwind + geese + a falling rock: time your run between gusts.
##  3. twist: a TAILWIND under gliding crows - you fly far, coins reward high jumps.
##  4. finale: a long headwind with rocks, then a warp pipe to a cellar, and the blue Khavar.
## Pits are never inside a wind zone (a gust must never decide a jump).


func _setup() -> void:
	ROLLERS = [[4570, 6340, 6.5, "tire"], [11270, 12760, 5.5, "tire", 2.0], [16580, 17460, 4.5, "tire", 1.0]]   # v0.15 world mechanic (final coords, after the remix)
	HINTS = [[3950, "لاستیک کامیون قِل می‌خوره! بپر!"]]
	LEVEL_END = 16400.0
	FAR_BG = "res://assets/bg/bg_far_haraz.webp"
	MID_TINT = Color(0.86, 0.95, 0.86, 0.9)
	START_TOAST = "مرحلهٔ ۸ — جادهٔ هراز، باد می‌آد!"
	GOAL_SPRITE = "res://assets/sprites/goal_khavar.png"
	GROUND = [[0, 2200], [2430, 4300], [4530, 6800], [7030, 9300],
		[9530, 11000], [11230, 12800],   # v0.11: the high pass
		[13030, 16400]]
	WINDS = [[900, 1900, -170.0, 4.0, 0.0], [2600, 4100, -200.0, 4.0, 1.0],
		[4700, 6200, 230.0, 3.6, 0.0], [7200, 8800, -220.0, 4.2, 0.5],
		[9700, 10800, -230.0, 3.8, 0.3], [11400, 12600, 240.0, 3.6, 1.0]]   # v0.11: the high pass
	ROCKS = [[3300, 3.0, 0.0], [7600, 2.8, 0.5], [8300, 2.8, 1.6], [10300, 2.8, 0.9]]
	CROWS = [[5000, 380], [6000, 360], [8200, 380, 220.0, true], [12000, 380]]
	PILLARS = []   # (level 1 defaults would leak in otherwise)
	PLATFORMS = [[5400, 430], [5700, 330], [14400, 450]]
	CRATES = [[1400, 1], [6400, 1], [6496, 2], [14100, 1]]
	BRICKS = [[14800, 519], [14910, 519], [14910, 438]]
	COIN_BRICKS = [[1200, 360, 3], [8000, 360, 3]]
	SECRETS = [[3800, 360, 6], [14600, 360, 6]]
	GEESE = [3000, 3600, 5200, 5800, 7400, 8500, 10000, 11700, [13900, 13730, 14030], 15200]
	TEA = [Vector2(5700, 270)]
	PIPES = [[13600, 20]]
	PIPE_STYLE = "well"   # v0.11: a roadside stone well instead of the green pipe
	CHECKPOINTS = [2550.0, 5100.0, 7700.0, 10500.0, 13200.0]
	GOAL_X = 15800.0
	HOUSES = [[15450, 2]]
	BUSHES = [300, 2300, 4600, 6700, 7100, 13100, 15600]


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
	_arc(pts, 9415, GY - 170, 2, 80.0)            # v0.11: high pass gaps
	_arc(pts, 11115, GY - 170, 2, 80.0)
	_arc(pts, 12915, GY - 170, 3, 80.0)            # gap 4
	for i in 3:
		pts.append(Vector2(13250 + i * 70, GY - 60))
	for i in 3:                                   # rest after the cellar
		pts.append(Vector2(13850 + i * 70, GY - 60))
	for i in 3:
		pts.append(Vector2(14340 + i * 60, 390))
	for i in 3:
		pts.append(Vector2(14800 + i * 110, 300 - (40 if i == 1 else 0)))
	for i in 6:                                   # victory lap
		pts.append(Vector2(15100 + i * 70, GY - 60 - (40 if i % 2 == 0 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
