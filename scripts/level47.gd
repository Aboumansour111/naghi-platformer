extends "res://scripts/level.gd"
## Level 47 "شیر سنگی تخت جمشید" (world 11: Fars, 4th level; the hall of a hundred columns at sunset,
## broken column bases, the great stairway and stone doorways far off). The world's BOSS level: the
## grumpy old sandstone lion (boss_ram.gd skin "lion": prowls, growls for 0.9 s, then charges across
## the yard; three stomps on its mane, the gate drops). Before it the world's ideas once more: a
## garden swing (level 46) and a toppling column (level 44), then a hop up to the souvenir.
##  1. warm-up: geese, a narrow pit, crates.
##  2. a swing over a wide gap, a narrow pit, a crow over the next stretch.
##  3. a column that falls into a bridge, the well (secret cistern), the souvenir (a Fars gabbeh rug).
##  4. the boss yard (flat, no gaps), then the camper.


func _setup() -> void:
	LEVEL_END = 19300.0
	FAR_BG = "res://assets/bg/bg_far_hundred.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۴۷ — تالار صدستون! یکی اون ته منتظرته..."
	HINTS = [[4800, "تاب! وقتی نزدیک اومد بپر روش"],
		[10200, "ستون ترک‌خورده... صبر کن بیفته"],
		[12700, "یه چاه! پایین رو بزن"],
		[16100, "یه غرش از لای ستون‌ها میاد... حواست باشه!"]]
	GROUND = [[0, 3000], [3200, 5200], [5820, 8400], [8620, 10600], [11220, 13600], [13820, 19300]]
	SWINGS = [[5200, 5820, 3.0]]
	COLUMNS = [[10540, 11280]]
	PLATFORMS = [[15120, 430]]
	GEESE = [1300, [4300, 3900, 4900], [7000, 6500, 7600], [9600, 9100, 10200], [12500, 12000, 13000]]
	CROWS = [[7800, 300, 160, false]]
	GULLS = []
	PILLARS = []
	CRATES = [[2000, 1], [2096, 2], [7600, 1], [12000, 1]]
	BRICKS = []
	COIN_BRICKS = [[1000, 360, 3], [9300, 360, 3]]
	SECRETS = [[4400, 360, 5], [12300, 360, 5]]
	PIPES = [[12800, 8]]
	PIPE_STYLE = "well"
	TEA = [Vector2(8000, 420)]
	SOUVENIR = [15120, 330, "res://assets/sprites/souvenir_gabbeh.png", "گبهٔ فارس"]
	CHECKPOINTS = [2800.0, 5900.0, 8800.0, 11600.0, 14300.0]
	# the boss of the Fars world: the grumpy old sandstone lion (boss_ram.gd, skin "lion")
	BOSS = [16500.0, 17900.0]
	BOSS_SCRIPT = "res://scripts/boss_ram.gd"
	BOSS_SKIN = "lion"
	BOSS_GATE_TEX = "res://assets/sprites/stone_block.png"
	GOAL_X = 18950.0
	HOUSES = []
	BUSHES = [300, 2900, 3400, 6000, 8700, 11500, 13900, 15800, 18500]
	ROCKS = []
	WINDS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []
	BOATS = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 6:
		pts.append(Vector2(300 + i * 80, GY - 60))
	pts.append(Vector2(2000, GY - 96 - 60))
	pts.append(Vector2(2096, GY - 192 - 60))
	pts.append(Vector2(7600, GY - 96 - 60))
	for x in [3100, 8510, 13710]:   # the narrow pits
		_arc(pts, x, GY - 200, 3, 90.0)
	var amp := asin(clampf((620.0 / 2.0 - 20.0) / SWING_L, 0.0, 0.98))
	for i in 5:   # along the swing's path
		var th := amp * (-0.8 + 0.4 * i)
		pts.append(Vector2(5510.0 + SWING_L * sin(th), GY - SWING_LOW - SWING_L + SWING_L * cos(th) - 60.0))
	for i in 5:   # along the fallen column
		pts.append(Vector2(lerpf(10580.0, 11240.0, (i + 0.5) / 5.0), GY - 60))
	for x0 in [1300, 3400, 4700, 6000, 7000, 8800, 9900, 11400, 12400, 14000]:
		for i in 4:
			pts.append(Vector2(x0 + i * 80, GY - 60))
	for i in 3:   # the souvenir ledge
		pts.append(Vector2(15040 + i * 80, 370))
	for i in 4:   # the boss yard
		pts.append(Vector2(16200 + i * 70, GY - 60))
	for i in 4:   # after the gate
		pts.append(Vector2(18200 + i * 80, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
