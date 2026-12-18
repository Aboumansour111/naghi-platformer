extends "res://scripts/level.gd"
## Level 16 "سرعین" (world 5: Azerbaijan). New idea: HOT-SPRING GEYSERS. A vent steams for 0.9 s,
## then a water column shoots up for 1.1 s and launches Naghi high (it never hurts). Timing!
##  1. teach: one geyser on flat ground with a coin column above it (stand on it and wait).
##  2. test: a tall rock wall you cannot jump; its geyser is the only way over (wait for the steam).
##  3. twist: geysers up to a high shelf of coins, a second wall, rams and a crow on the way.
##  v0.11 (~30% longer): the steam terraces - a third wall with its geyser, a ram right behind it,
##     one more gap and a geyser up to a ledge under a crow.
##  4. finale: two geysers out of step lift you to a hidden ledge with the souvenir (Sarein towel),
##     a cellar pipe and a Khavar truck.


func _setup() -> void:
	GADGETS = [["icicle", 12750, 14000, 420.0]]   # v0.16 second world mechanic (final coords, after the remix)
	ICE = [[1400, 2500], [5900, 6700], [9100, 10600]]   # v0.15: the snow world's signature - frozen patches in every level
	ICE_COLD = false   # the outfit default stays «everyday» (owner decision pending)
	LEVEL_END = 17400.0
	FAR_BG = "res://assets/bg/bg_far_sarein.webp"
	MID_TINT = Color(1, 1, 1, 0)   # v0.6 polish: no ghosted green Mazandaran village layer here
	START_TOAST = "مرحلهٔ ۱۶ — سرعین. صبر کن آب‌فشان بزنه!"
	GOAL_SPRITE = "res://assets/sprites/goal_khavar.png"
	CRATE_TEX = "res://assets/sprites/stone_block.png"
	GROUND = [[0, 2700], [2930, 5100], [5330, 7600], [7830, 11700], [11930, 14100], [14330, 17400]]
	GEYSERS = [[1200, 3.0, 0.0], [3925, 3.0, 1.0], [5800, 3.2, 0.5], [6925, 3.0, 2.0],
		[8400, 3.0, 0.0], [8900, 3.0, 1.5], [10925, 3.0, 0.5], [12600, 3.2, 1.2], [15700, 3.4, 0.7]]
	CRATES = [[4000, 4], [7000, 3], [11000, 4]]
	PLATFORMS = [[6050, 200], [6300, 200], [9250, 200], [12850, 220], [15950, 220]]
	RAMS = [[4650, 4350, 5000], [9600, 9450, 9850], [11500, 11350, 11650], [16200, 16050, 16400]]
	PILLARS = []
	BRICKS = [[16550, 519], [16660, 519], [16660, 438]]
	COIN_BRICKS = [[2000, 360, 3], [14900, 360, 3]]
	SECRETS = [[3300, 360, 6], [8000, 360, 6]]
	GEESE = [2200, [6400, 6100, 6800], 7450, [15300, 15000, 15500]]
	CROWS = [[8650, 380], [13100, 380]]
	TEA = [Vector2(6300, 140)]
	PIPES = [[14600, 6]]
	PIPE_STYLE = "well"   # v0.11: a stone bath-house well instead of the green pipe
	SOUVENIR = [9320, 130, "res://assets/sprites/souvenir_towel.png", "حولهٔ سرعین"]
	CHECKPOINTS = [3050.0, 5550.0, 8100.0, 11150.0, 14450.0]
	GOAL_X = 17050.0
	HOUSES = []
	BUSHES = [500, 3100, 5500, 8000, 12050, 14450, 17250]


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 6:
		pts.append(Vector2(300 + i * 80, GY - 60))
	for i in 6:                                   # geyser teach: a coin column to ride up
		pts.append(Vector2(1200, GY - 140 - i * 70))
	for i in 4:
		pts.append(Vector2(1600 + i * 90, GY - 60))
	_arc(pts, 2815, GY - 170, 3, 80.0)            # gap 1
	for i in 4:                                   # up and over the wall
		pts.append(Vector2(3925 + i * 50, GY - 420 - i * 25))
	pts.append(Vector2(4000, GY - 4 * 96 - 70))
	for i in 3:
		pts.append(Vector2(4250 + i * 80, GY - 60))
	_arc(pts, 5215, GY - 170, 3, 80.0)            # gap 2
	for i in 5:                                   # geyser to the high shelf
		pts.append(Vector2(5800, GY - 160 - i * 70))
	for i in 6:
		pts.append(Vector2(5990 + i * 70, 140))
	pts.append(Vector2(7000, GY - 3 * 96 - 70))
	_arc(pts, 7715, GY - 170, 3, 80.0)            # gap 3
	for i in 4:                                   # two geysers out of step
		pts.append(Vector2(8400, GY - 200 - i * 80))
	for i in 3:
		pts.append(Vector2(8900, GY - 200 - i * 80))
	for i in 3:
		pts.append(Vector2(9190 + i * 60, 140))
	for i in 4:                                   # v0.11 wall 3: ride its geyser over
		pts.append(Vector2(10925 + i * 50, GY - 420 - i * 25))
	pts.append(Vector2(11000, GY - 4 * 96 - 70))
	_arc(pts, 11815, GY - 170, 3, 80.0)           # new gap
	for i in 2:
		pts.append(Vector2(12600, GY - 240 - i * 120))
	for i in 3:
		pts.append(Vector2(12790 + i * 60, 160))
	_arc(pts, 14215, GY - 170, 3, 80.0)           # gap 4
	for i in 4:
		pts.append(Vector2(15700, GY - 160 - i * 80))
	for i in 3:
		pts.append(Vector2(15890 + i * 60, 160))
	for i in 3:
		pts.append(Vector2(16800 + i * 90, 300 - (40 if i == 1 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
