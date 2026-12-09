extends "res://scripts/level.gd"
## Level 18 "ارسباران" (shown name since v0.6.1; Babak castle in the Arasbaran hills; world 5 finale). New idea: the VERTICAL CLIMB - the camera follows Naghi up
## the castle (it may rise above the usual sky line, CAM_TOP) - and the BOSS: the old ram of the
## castle (scripts/boss_ram.gd: paces the courtyard, scrapes the ground 0.9 s, charges into the wall
## and stands dazed; three stomps on its head and it gives up and the stone gate drops).
##  1. warm-up: rams and geese on the road across the Zanjan plain (backdrop: Soltaniyeh dome,
##     the old stone bridge, bazaar roofs), a short stone stair; the backdrop then turns to Babak castle.
##  2. test: the castle wall - a tall stone staircase up to the rampart, crows along the way.
##  3. twist: a ram ON the rampart; ledges above the rampart climb to the hidden souvenir
##     (a Zanjan keepsake knife in a display box: a keepsake only, never a weapon).
##  4. finale: jump down into the courtyard, the boss fight, the gate drops, Arastoo's camper.

const STAIR_X := 7600.0
const STEPS := 8                 # 8 steps of 96 px = the rampart top at GY - 768 (y = -168)
const RAMPART_X1 := 9040.0


func _setup() -> void:
	LEVEL_END = 13600.0
	FAR_BG = "res://assets/bg/bg_far_zanjan.jpg"   # the Zanjan plain: Soltaniyeh dome, old stone bridge, bazaar roofs
	FAR_Y = 0.0                                     # keep the dome top in frame
	FAR_BG2 = [6800.0, "res://assets/bg/bg_far_babak.jpg"]   # then Babak castle on its ridge (the climb)
	MID_TINT = Color(1, 1, 1, 0)   # v0.6 polish: no ghosted green Mazandaran village layer here
	START_TOAST = "مرحلهٔ ۱۸ — ارسباران. برو بالا!"
	GOAL_SPRITE = "res://assets/sprites/camper.png"
	CRATE_TEX = "res://assets/sprites/stone_block.png"
	BOSS_SCRIPT = "res://scripts/boss_ram.gd"
	BOSS_GATE_TEX = "res://assets/sprites/stone_block.png"
	CAM_TOP = -700.0
	SKY_TOP = Color(0.48, 0.34, 0.45)
	GROUND = [[0, 2600], [2830, 4900], [5130, 6900], [7130, 13600]]
	var walls := []
	for k in 4:                                   # warm-up stair (and straight back down)
		walls.append([3300.0 + 96.0 * k, 3396.0 + 96.0 * k, GY - 96.0 * (k + 1)])
	for k in STEPS:                               # the castle wall staircase
		walls.append([STAIR_X + 96.0 * k, STAIR_X + 96.0 * (k + 1), GY - 96.0 * (k + 1)])
	walls.append([STAIR_X + 96.0 * STEPS, RAMPART_X1, GY - 96.0 * STEPS])   # the rampart
	STONE_WALLS = walls
	var top := GY - 96.0 * STEPS
	PLATFORMS = [[8560, top - 150], [8800, top - 280], [1500, 430], [5900, 430]]
	RAMS = [[1900, 1500, 2400], [4400, 4000, 4800], [8650, 8450, 8980, top]]
	PILLARS = []
	CRATES = []
	BRICKS = [[12350, 519], [12460, 519], [12460, 438]]
	COIN_BRICKS = [[1000, 360, 3], [6200, 360, 3]]
	SECRETS = [[2300, 360, 6], [5600, 360, 6]]
	GEESE = [1200, [3000, 2900, 3200], 5500, [6500, 6300, 6800]]
	CROWS = [[5700, 380]]
	TEA = [Vector2(5900, 370)]
	PIPES = []
	SOUVENIR = [8840, top - 350, "res://assets/sprites/souvenir_knife.png", "یادگاری زنجان (چاقوی تزئینی)"]
	CHECKPOINTS = [2950.0, 5250.0, 7250.0, 9300.0]
	BOSS = [9700.0, 11300.0]
	GOAL_X = 12900.0
	HOUSES = []
	BUSHES = [400, 3000, 5300, 7300, 12100]


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	var top := GY - 96.0 * STEPS
	for i in 6:
		pts.append(Vector2(300 + i * 80, GY - 60))
	for i in 3:
		pts.append(Vector2(1440 + i * 60, 370))
	for i in 5:                                   # over the first ram
		pts.append(Vector2(1750 + i * 80, GY - 200))
	_arc(pts, 2715, GY - 170, 3, 80.0)            # gap 1
	for k in 4:                                   # warm-up stair
		pts.append(Vector2(3348.0 + 96.0 * k, GY - 96.0 * (k + 1) - 60))
	for i in 4:
		pts.append(Vector2(4200 + i * 100, GY - 60))
	_arc(pts, 5015, GY - 170, 3, 80.0)            # gap 2
	for i in 3:
		pts.append(Vector2(5840 + i * 60, 370))
	_arc(pts, 7015, GY - 170, 3, 80.0)            # gap 3
	for k in STEPS:                               # up the castle wall
		pts.append(Vector2(STAIR_X + 48.0 + 96.0 * k, GY - 96.0 * (k + 1) - 60))
	for i in 3:                                   # ledges to the souvenir
		pts.append(Vector2(8500 + i * 60, top - 210))
	for i in 3:
		pts.append(Vector2(8740 + i * 60, top - 340))
	for i in 4:                                   # jump down into the courtyard
		pts.append(Vector2(9120 + i * 60, top + 120 + i * 90))
	for i in 5:                                   # courtyard
		pts.append(Vector2(9900 + i * 300, GY - 60))
	for i in 3:
		pts.append(Vector2(12600 + i * 110, 300 - (40 if i == 1 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
