extends Node
## Automated smoke test. Loads the menu, starts level 1, drives the hero with
## simulated input, exercises pause, then teleports to the goal and checks the
## victory flow. Prints "SMOKE OK" and exits 0, or "SMOKE FAIL: ..." and exits 1.
## With --shots=<dir> it also saves PNG screenshots (needs a real renderer).

var shots_dir := ""
var _fail := ""
var _max_goose_turns := 0
var bot_stats := {}   # level -> {time, coins, total, falls}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
			Game.screenshot_mode = true
	_run.call_deferred()


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, false).timeout


func _shot(name: String) -> void:
	if shots_dir == "":
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		print("SHOT skipped (no renderer): ", name)
		return
	DirAccess.make_dir_recursive_absolute(shots_dir)
	var path := shots_dir.path_join(name + ".png")
	img.save_png(path)
	print("SHOT saved ", path)


func _check(cond: bool, msg: String) -> void:
	if not cond and _fail == "":
		_fail = msg
		push_error("SMOKE CHECK FAILED: " + msg)


func _run() -> void:
	await _wait(1.0)
	# dev shortcut: `godot --headless --path . -- --smoke --only=N` runs level N's checks + bot only
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			var n := int(arg.substr(7))
			var m := {1: _level1_checks, 4: _level4_checks, 5: _level5_checks, 6: _level6_checks, 7: _level7_checks, 8: _level8_checks, 9: _level9_checks, 10: _level10_checks, 11: _level11_checks, 12: _level12_checks, 13: _level13_checks, 14: _level14_checks, 15: _level15_checks, 16: _level16_checks, 17: _level17_checks, 18: _level18_checks, 19: _level19_checks, 20: _level20_checks, 21: _level21_checks, 22: _level22_checks, 23: _level23_checks, 24: _level24_checks, 25: _level25_checks, 26: _level26_checks, 27: _level27_checks, 28: _level28_checks, 29: _level29_checks, 30: _level30_checks, 31: _level31_checks, 32: _level32_checks, 33: _level33_checks, 34: _level34_checks, 35: _level35_checks, 36: _level36_checks, 37: _level37_checks, 38: _level38_checks, 39: _level39_checks, 40: _level40_checks, 41: _level41_checks, 42: _level42_checks, 43: _level43_checks, 44: _level44_checks, 45: _level45_checks, 46: _level46_checks, 47: _level47_checks, 48: _level48_checks, 49: _level49_checks, 50: _level50_checks, 51: _level51_checks, 0: _moves_checks}
			if n == 99:
				await _shop_checks()
				await _shop_level_checks()
				print("SMOKE ONLY shop ", "OK" if _fail == "" else "FAIL: " + _fail)
				get_tree().quit(0 if _fail == "" else 1)
				return
			if n == 98:
				_order_checks()
				print("SMOKE ONLY order ", "OK" if _fail == "" else "FAIL: " + _fail)
				get_tree().quit(0 if _fail == "" else 1)
				return
			if n == 0:
				await _moves_checks()
				print("SMOKE ONLY moves ", "OK" if _fail == "" else "FAIL: " + _fail)
				get_tree().quit(0 if _fail == "" else 1)
				return
			if m.has(n):
				await m[n].call()
			await _bot_playthrough(n)
			print("SMOKE ONLY ", n, " ", "OK" if _fail == "" else "FAIL: " + _fail, " ", bot_stats)
			get_tree().quit(0 if _fail == "" else 1)
			return
	if shots_dir != "":   # v1.0 festival pictures first (CI's screenshot step has a time limit)
		await _festival_shots()
	_order_checks()
	# local split of the full run (sandbox time limits): --part=checks = everything but the bots,
	# --part=bots:A-B = only the bot playthroughs of display positions A..B. CI runs the plain full smoke.
	var part := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--part="):
			part = arg.substr(7)
	if part.begins_with("bots:"):
		var r := part.substr(5).split("-")
		for p in range(int(r[0]), int(r[1]) + 1):
			if Game.id_at(p) > 0:
				await _bot_playthrough(Game.id_at(p))
		print("BOT SUMMARY ", bot_stats)
		print("SMOKE PART ", part, " ", "OK" if _fail == "" else "FAIL: " + _fail)
		get_tree().quit(0 if _fail == "" else 1)
		return
	# --part=checks:A-B = only the checks of level ids A..B (the menu, shop and moves checks run only
	# when A <= 1); --part=checks = all of them. Splits the long check run under the sandbox time limit.
	var lo := 1
	var hi := 9999
	if part.begins_with("checks:"):
		var cr := part.substr(7).split("-")
		lo = int(cr[0])
		hi = int(cr[1]) if cr.size() > 1 else lo
	if lo <= 1:
		var menu := get_tree().current_scene
		_check(menu != null and menu.name == "MainMenu", "main menu not loaded")
		_check(menu.find_child("PlayButton", true, false) != null, "play button missing")
		if shots_dir != "":
			await _wait(0.9)   # v0.11 menu: let the short intro fade-in finish before the picture
		await _shot("01_main_menu")
		var lsb: Node = menu.find_child("LevelsButton", true, false)
		_check(lsb != null, "levels button missing")
		if lsb:
			lsb.pressed.emit()
			await _wait(0.4)
			var ls: Control = menu.find_child("LevelSelect", true, false)
			_check(ls != null, "level select did not open")
			if ls:
				ls.go_to_world(0, false)   # it opens on the world you are up to; start from world 1
				await get_tree().process_frame
				_check(menu.find_child("Level1Button", true, false) != null, "level select: level 1 medallion missing")
				_check(menu.find_child("PrevWorld", true, false) == null, "level select: previous-world chevron on the first world")
				var nw0: Node = menu.find_child("NextWorld", true, false)
				_check(nw0 != null and not (nw0 is TextureButton), "level select: next-world chevron missing (or still the big arrow)")
				await _shot("01b_level_select")
				await _level_select_layout_checks(ls)
				await _level_select_swipe_checks(ls)
				ls.go_to_world(0, false)
				await get_tree().process_frame
				var last_w: int = ls.WORLDS.size() - 1
				for _i in last_w:
					var nw: Node = menu.find_child("NextWorld", true, false)
					if nw:
						nw.pressed.emit()
						await _wait(0.55)
					if ls.world == 3:
						await _shot("01c_level_select_syria")
				_check(ls.world == last_w, "level select: chevron presses did not reach the last world (world=%d)" % ls.world)
				var last_to: int = ls.WORLDS[last_w].to   # a new world's levels land before its page does
				_check(last_to == Game.LEVEL_COUNT, "level select: levels %d..%d are on no world page" % [last_to + 1, Game.LEVEL_COUNT])
				for wi in ls.WORLDS.size() - 1:
					_check(int(ls.WORLDS[wi + 1].from) == int(ls.WORLDS[wi].to) + 1, "level select: world pages %d/%d leave a gap" % [wi + 1, wi + 2])
				_check(menu.find_child("Level%dButton" % Game.id_at(last_to), true, false) != null, "level select: last world page missing level %d" % Game.id_at(last_to))
				_check(menu.find_child("NextWorld", true, false) == null, "level select: next chevron shown on the last world")
				await _shot("01d_level_select_last_world")
				menu.find_child("LevelSelectClose", true, false).pressed.emit()
				await _wait(0.3)
		await _shop_checks()
		# sound settings: toggles exist in the menu and are saved in user://progress.cfg
		_check(menu.find_child("SoundToggles", true, false) != null, "sound toggles missing in menu")
		_check(FileAccess.file_exists("res://assets/audio/LICENSE-music.txt"), "music license file missing")
		var ab: Node = menu.find_child("AboutButton", true, false)
		_check(ab != null, "about button missing")
		if ab:
			ab.pressed.emit()
			await get_tree().process_frame
			_check(menu.find_child("AboutPanel", true, false) != null, "about panel did not open")
			menu.find_child("AboutClose", true, false).pressed.emit()
			await get_tree().process_frame
		# daily challenge: button + panel in the menu, goal stable within a day, streak logic
		var db: Node = menu.find_child("DailyButton", true, false)
		_check(db != null, "daily button missing")
		if db:
			db.pressed.emit()
			await get_tree().process_frame
			var dg: Node = menu.find_child("DailyGoal", true, false)
			_check(dg != null and str(dg.text) != "", "daily panel / goal missing")
			_check(_latin_digits(menu) == "", "daily: Latin digits on screen: " + _latin_digits(menu))
			await _shot("01k_daily")
			menu.find_child("DailyClose", true, false).pressed.emit()
			await get_tree().process_frame
		var d_last := Game.daily_last
		var d_streak := Game.daily_streak
		Game.daily_last = ""
		Game.daily_streak = 0
		Game.daily_date_override = "2026-12-09"
		var dc := Game.daily_challenge()
		_check(dc == Game.daily_challenge(), "daily challenge not stable within a day")
		_check(Game.open_ids.has(int(dc.level)), "daily level is not an open level")
		var lvl0 := Game.current_level
		var tk0 := Game.tickets
		for day in ["2026-12-09", "2026-12-10"]:
			Game.daily_date_override = day
			Game.current_level = int(Game.daily_challenge().level)
			Game.daily_active = true
			_check(Game.daily_check(100, 100, 1.0, true) == 1, "daily goal not accepted on " + day)
		_check(Game.daily_streak == 2 and Game.current_streak() == 2, "streak not 2 after two days in a row")
		Game.daily_active = true
		Game.current_level = int(Game.daily_challenge().level)
		Game.daily_check(100, 100, 1.0, true)
		_check(Game.daily_streak == 2, "streak counted twice on one day")
		_check(Game.tickets == tk0 + 2 * Game.DAILY_CHALLENGE_TICKETS and Game.DAILY_CHALLENGE_TICKETS == 1, "daily: want 1 ticket per day, once (%d -> %d)" % [tk0, Game.tickets])
		_check(Game.AD_MAX_PER_DAY == 2 and Game.AD_DAY_CAP == 8, "daily: ad caps changed")
		Game.tickets = tk0
		Game.daily_date_override = "2026-12-12"
		_check(Game.current_streak() == 0, "streak not reset after a missed day")
		Game.daily_date_override = ""
		Game.daily_active = false
		Game.current_level = lvl0
		Game.daily_last = d_last
		Game.daily_streak = d_streak
		print("DAILY challenge/streak OK: ", dc.text)
		var m0 := Game.music_on
		var s0 := Game.sfx_on
		Game.set_music_on(false)
		Game.set_sfx_on(false)
		var cfg := ConfigFile.new()
		_check(cfg.load(Game.SAVE_PATH) == OK, "progress.cfg not written")
		_check(cfg.get_value("settings", "music", true) == false and cfg.get_value("settings", "sfx", true) == false,
			"sound settings not saved")
		_check(not Game.music_player.playing, "music still playing after switching it off")
		Game.set_music_on(m0)
		Game.set_sfx_on(s0)
		cfg = ConfigFile.new()
		cfg.load(Game.SAVE_PATH)
		_check(cfg.get_value("settings", "music", false) == m0 and cfg.get_value("settings", "sfx", false) == s0, "sound settings not restored")
		print("SETTINGS saved/restored OK")
		# v0.15 control settings window: opens from the menu, values saved, no Latin digits
		var sb: Node = menu.find_child("SettingsButton", true, false)
		_check(sb != null, "settings button missing in menu")
		if sb:
			sb.pressed.emit()
			await _wait(0.2)
			var sw: Node = get_tree().root.find_child("Settings", false, false)
			_check(sw != null, "settings window did not open")
			if sw:
				for nm in ["SizeButton", "LeftHandButton", "VibrateButton", "MusicSlider", "SfxSlider"]:
					_check(sw.find_child(nm, true, false) != null, "settings: %s missing" % nm)
				_check(_latin_digits(sw) == "", "settings: Latin digits on screen: " + _latin_digits(sw))
				await _shot("01l_settings")
				var keep_set := [Game.btn_size, Game.left_handed, Game.vibrate_on, Game.music_vol, Game.sfx_vol]
				sw.find_child("SizeButton", true, false).pressed.emit()
				(sw.find_child("MusicSlider", true, false) as HSlider).value = 0.5
				(sw.find_child("SfxSlider", true, false) as HSlider).value = 0.3
				sw.find_child("VibrateButton", true, false).pressed.emit()
				sw.find_child("LeftHandButton", true, false).pressed.emit()
				var c2 := ConfigFile.new()
				c2.load(Game.SAVE_PATH)
				_check(int(c2.get_value("settings", "btn_size", -1)) == (int(keep_set[0]) + 1) % 3 and is_equal_approx(float(c2.get_value("settings", "music_vol", 0)), 0.5)
					and is_equal_approx(float(c2.get_value("settings", "sfx_vol", 0)), 0.3) and bool(c2.get_value("settings", "vibrate", true)) != bool(keep_set[2])
					and bool(c2.get_value("settings", "left_handed", false)) != bool(keep_set[1]), "settings: values not saved")
				_check(is_equal_approx(Game.vol_db(1.0), 0.0) and Game.vol_db(0.0) <= -79.0, "settings: volume 1 must leave the sound unchanged")
				Game.reload_progress()
				_check(is_equal_approx(Game.music_vol, 0.5) and Game.btn_size == (int(keep_set[0]) + 1) % 3, "settings: values not read back")
				Game.btn_size = keep_set[0]
				Game.left_handed = keep_set[1]
				Game.vibrate_on = keep_set[2]
				Game.set_music_vol(keep_set[3])
				Game.set_sfx_vol(keep_set[4])
				sw.find_child("CloseButton", true, false).pressed.emit()
				await _wait(0.2)
				_check(get_tree().root.find_child("Settings", false, false) == null, "settings window did not close")
		# v0.15 opening comic: 4 panels with captions, tap = next, «رد کردن» / the end calls on_done once
		const ST = preload("res://scripts/story.gd")
		var story_bytes := 0
		for pg in ST.COMIC:
			_check(ST.BgTex.load_tex(str(pg[0])) != null and str(pg[1]) != "", "comic: panel %s missing" % str(pg[0]))
			story_bytes += FileAccess.get_file_as_bytes(str(pg[0])).size()
		_check(story_bytes > 0 and story_bytes < 1500000, "comic: story art too big (%d bytes)" % story_bytes)
		_check(ST.WORLD_LINES.size() == ST.worlds().size(), "world cards: one funny line per world")
		for wi in ST.worlds().size():
			_check(ST.world_starting_at(Game.id_at(int(ST.worlds()[wi].from))) == wi, "world cards: first level of world %d not found" % (wi + 1))
		var keep_story: bool = Game.story_seen
		var done_n := [0]
		var cm: CanvasLayer = ST.show_comic(get_tree(), func(): done_n[0] += 1)
		await _wait(0.6)
		_check(Game.story_seen and cm.cap.text != "" and _latin_digits(cm) == "", "comic: first panel / caption")
		await _shot("01m_comic_1")
		for i in 2:
			cm.find_child("NextTap", true, false).pressed.emit()
		await _wait(0.8)
		_check(cm.page == 2, "comic: tap did not turn the page")
		await _shot("01m_comic_3")
		cm.find_child("SkipButton", true, false).pressed.emit()
		cm.find_child("SkipButton", true, false).pressed.emit()
		await _wait(0.2)
		_check(done_n[0] == 1 and get_tree().root.find_child("Comic", false, false) == null, "comic: skip did not close it once (%d)" % done_n[0])
		Game.story_seen = keep_story
		ab = menu.find_child("AboutButton", true, false)
		if ab:
			ab.pressed.emit()
			await get_tree().process_frame
			_check(menu.find_child("StoryButton", true, false) != null, "about: replay-story button missing")
			menu.find_child("AboutClose", true, false).pressed.emit()
			await get_tree().process_frame
		_check(Game.sfx.get("cork_pop") is AudioStream, "cork_pop sfx missing (v0.5.2 blaster sound)")

		Game.goto_level(1)
		await _wait(1.0)
		var level := get_tree().current_scene
		_check(level != null and level.name == "Level", "level not loaded")
		var player: CharacterBody2D = level.get("player")
		_check(player != null, "player missing")
		_check(level.total_coins >= 60, "too few coins: %d" % level.total_coins)
		var x0 := player.global_position.x
		_check(player.is_on_floor(), "player not on floor at start")
		_check(level.hud.find_child("SoundToggles", true, false) != null, "sound toggles missing in pause menu")
		_check(level.hud.find_child("SettingsButton", true, false) != null, "settings button missing in pause menu")
		# v0.15 left-handed + big buttons: jump on the left, arrows on the right (left arrow still left)
		var hud: Node = level.hud
		var vs: Vector2 = hud.get_viewport().get_visible_rect().size
		var jx0: float = hud.btn_jump.position.x
		Game.btn_size = 2
		Game.set_left_handed(true)
		_check(hud.btn_centre("jump").x < vs.x * 0.5 and hud.btn_centre("left").x > vs.x * 0.5 and hud.btn_centre("left").x < hud.btn_centre("right").x, "controls: left-handed layout wrong")
		_check(is_equal_approx(hud.btn_jump.scale.x, 1.15 * 1.25) and hud.btn_jump.position.x < vs.x * 0.5, "controls: big buttons not applied")
		_check(hud.btn_centre("right").x + 75.0 * 1.25 <= vs.x + 1.0 and hud.btn_centre("left").y + 75.0 * 1.25 <= vs.y + 1.0, "controls: big buttons off screen")
		await _shot("02b_controls_left_big")
		Game.btn_size = 1
		Game.set_left_handed(false)
		_check(is_equal_approx(hud.btn_jump.position.x, jx0) and is_equal_approx(hud.btn_jump.scale.x, 1.15), "controls: default layout changed")
		# v0.15 world intro card (shown over the HUD at a world's first level; here forced for world 3)
		var wc: Control = preload("res://scripts/story.gd").world_card(hud.root, 2)
		_check(str(wc.find_child("WorldName", true, false).text) != "" and wc.find_child("Art", true, false).texture != null and _latin_digits(wc) == "", "world card: name / art / digits")
		await _wait(0.7)
		await _shot("02c_world_card")
		wc.queue_free()
		# geese must already be awake (walking) before they can scroll into view, far ones asleep
		var near_awake := 0
		var far_asleep := 0
		for g in get_tree().get_nodes_in_group("geese"):
			var gdx := absf(g.global_position.x - player.global_position.x)
			if gdx <= 1400.0:
				_check(g.is_awake(), "goose at dx=%d (could be on screen) is asleep" % int(gdx))
				near_awake += 1
			elif gdx > 2400.0 and not g.is_awake():
				far_asleep += 1
		print("GEESE near-awake ", near_awake, " far-asleep ", far_asleep)
		_check(far_asleep > 0, "far geese never sleep")
		_check(level.coins_animated < level._coin_x.size(), "coin loop animates every coin (%d)" % level.coins_animated)
		print("COINS animated in window ", level.coins_animated, " of ", level._coin_x.size())

		# run right and hop over the first obstacles
		_check(player.sprite.sprite_frames.get_frame_count("run") == 8, "run anim should have 8 frames (v0.5.2)")
		# v0.5.2: a flat run (first crate is at x=900) must step through all 8 painted frames
		var run_seen := {}
		Input.action_press("move_right")
		var t_end := Time.get_ticks_msec() + 900
		while Time.get_ticks_msec() < t_end and player.global_position.x < 760.0:
			await get_tree().process_frame
			if player.sprite.animation == "run":
				run_seen[player.sprite.frame] = true
		await _shot("02a_running")   # v0.5.2: mid-run, on flat ground
		for i in 14:
			await _wait(0.25)
			if i % 3 == 0:
				Input.action_press("jump")
			elif i % 3 == 2:
				Input.action_release("jump")
			if i == 6:
				await _shot("02_gameplay_start")
		Input.action_release("jump")
		Input.action_release("move_right")
		var x1 := player.global_position.x
		print("player moved from ", x0, " to ", x1, ", coins ", level.coins, ", hearts ", player.hearts, ", run frames seen ", run_seen.keys())
		_check(run_seen.size() == 8, "run cycle did not show all 8 frames: %s" % [run_seen.keys()])
		_check(x1 > x0 + 600.0, "player did not move right enough (%f -> %f)" % [x0, x1])

		# pause / resume
		level.hud.set_paused(true)
		await _wait(0.3)
		_check(get_tree().paused, "pause failed")
		await _shot("03_pause")
		level.hud.set_paused(false)
		await _wait(0.2)
		_check(not get_tree().paused, "resume failed")

		# tea power-up area for a screenshot
		player.global_position = Vector2(4150, 400)
		player.velocity = Vector2.ZERO
		player.snap_camera()
		await _wait(0.8)
		player.power_up()
		await _wait(0.4)
		await _shot("04_tea_powerup")

		# sheep + geese area for a screenshot
		player.global_position = Vector2(2250, level.GY - 10)
		player.velocity = Vector2.ZERO
		player.snap_camera()
		await _wait(0.6)
		await _shot("06_sheep_geese")

		# goal
		player.global_position = Vector2(level.GOAL_X - 300, level.GY - 20)
		player.velocity = Vector2.ZERO
		player.snap_camera()
		Input.action_press("move_right")
		await _wait(2.0)
		Input.action_release("move_right")
		_check(level.finished, "victory not triggered")
		await _wait(2.4)
		_check(Game.last_result.has("stars"), "no level result")
		await _shot("05_victory")
		_check(level.hud.find_child("NextButton", true, false) != null, "next-level button missing after level 1")
		_check(Game.unlocked >= 2, "level 2 not unlocked")
		_check(Game.best.has(1) and level.hud.find_child("BestLabel", true, false) != null, "best result not saved/shown")
		print("BEST L1 ", Game.best_text(1))
		# v0.13.2 the festive «رکورد تازه!» badge: only on a new record
		_check(level.hud.find_child("RecordBadge", true, false) == null or bool(Game.last_result.get("record", false)), "record badge without a record")
		var vo: Node = level.hud.find_child("VictoryOverlay", true, false)
		_check(vo != null, "victory overlay not named")
		if vo:
			vo.free()
		level.hud.show_victory(13, 185, 7.0, 3, true, 0)
		await _wait(2.6)
		var rb: Node = level.hud.find_child("RecordBadge", true, false)
		_check(rb != null and rb.visible and str((rb.get_node("RecordText") as Label).text) == "رکورد تازه!", "record badge missing on a new record")
		_check(rb != null and (rb.get_node("Sparkles") as CPUParticles2D).emitting, "record badge has no sparkles")
		_check(_latin_digits(level.hud) == "", "victory / HUD: Latin digits on screen: " + _latin_digits(level.hud))
		await _shot("05b_victory_record")
		# stomp combo: two geese in a row without landing pays bonus coins
		var c_before: int = level.coins
		var b_before: int = level.bonus_coins
		level.on_goose_stomped(player.global_position)
		level.on_goose_stomped(player.global_position)
		await _wait(0.5)
		print("COMBO coins ", c_before, " -> ", level.coins, " bonus ", b_before, " -> ", level.bonus_coins, " total ", level.total_coins)
		_check(level.bonus_coins == b_before + 2, "stomp combo bonus missing")
		_check(level.coins == c_before, "combo bonus counted toward collected coins")
		_check(level.coins <= level.total_coins, "collected coins exceed total")
		# a full combo spree can never push collected coins over the total / the star threshold
		for k in 6:
			level.on_goose_stomped(player.global_position)
		await _wait(0.8)
		_check(level.coins == c_before and level.coins <= level.total_coins, "combo spree changed collected coins")

	if lo <= 1:
		await _goose_edge_check()
	var level_checks := {1: _level1_checks, 2: _level2_checks, 3: _level3_checks, 4: _level4_checks, 5: _level5_checks, 6: _level6_checks, 7: _level7_checks, 8: _level8_checks, 9: _level9_checks, 10: _level10_checks, 11: _level11_checks, 12: _level12_checks, 13: _level13_checks, 14: _level14_checks, 15: _level15_checks, 16: _level16_checks, 17: _level17_checks, 18: _level18_checks, 19: _level19_checks, 20: _level20_checks, 21: _level21_checks, 22: _level22_checks, 23: _level23_checks, 24: _level24_checks, 25: _level25_checks, 26: _level26_checks, 27: _level27_checks, 28: _level28_checks, 29: _level29_checks, 30: _level30_checks, 31: _level31_checks, 32: _level32_checks, 33: _level33_checks, 34: _level34_checks, 35: _level35_checks, 36: _level36_checks, 37: _level37_checks, 38: _level38_checks, 39: _level39_checks, 40: _level40_checks, 41: _level41_checks, 42: _level42_checks, 43: _level43_checks, 44: _level44_checks, 45: _level45_checks, 46: _level46_checks, 47: _level47_checks, 48: _level48_checks, 49: _level49_checks, 50: _level50_checks, 51: _level51_checks}
	for n in range(maxi(lo, 1), mini(hi, Game.LEVEL_COUNT) + 1):
		if level_checks.has(n):
			await level_checks[n].call()
		if n == 2:
			await _shop_level_checks()
	if lo <= 1:
		await _moves_checks()
		await _brick_rule_check()

	if shots_dir != "" and lo <= 1:   # v0.15 Nowruz event: the menu ribbon and the petals in a level
		var keep_t: int = Game.tickets
		var keep_y: int = Game.nowruz_year
		Game.daily_date_override = "2027-03-21"
		Game.goto_menu()
		await _wait(1.6)
		_check(get_tree().current_scene.find_child("NowruzRibbon", true, false) != null, "nowruz: no menu ribbon")
		await _shot("01n_nowruz_menu")
		Game.goto_level(1)
		await _wait(1.5)
		var sc: Node = get_tree().current_scene
		_check(sc != null and "nowruz_on" in sc and sc.nowruz_on, "nowruz: no petals in the level")
		await _shot("02d_nowruz_level")
		Game.daily_date_override = ""
		Game.tickets = keep_t
		Game.nowruz_year = keep_y
		Game._save()

	if shots_dir == "" and not part.begins_with("checks"):
		for p in range(1, Game.LEVEL_COUNT + 1):
			await _bot_playthrough(Game.id_at(p))
		print("BOT SUMMARY ", bot_stats)

	if _fail == "":
		print("GEESE max turns in any 1 s window (all levels): ", _max_goose_turns)
		print("SMOKE OK result=", Game.last_result)
		get_tree().quit(0)
	else:
		print("SMOKE FAIL: ", _fail)
		get_tree().quit(1)


## v0.11 play order + save migration. PLAY_ORDER covers every level once; helpers agree with it; an old
## numeric save (progress/unlocked only) becomes an id set without losing records, souvenirs or wallet;
## a level slotted in after a cleared level opens; the migrated file is written at once. Restores the save.
func _order_checks() -> void:
	var order: Array = Game.PLAY_ORDER
	_check(order.size() == Game.LEVEL_COUNT, "PLAY_ORDER has %d levels, LEVEL_COUNT %d" % [order.size(), Game.LEVEL_COUNT])
	var seen := {}
	for id in order:
		_check(not seen.has(id), "PLAY_ORDER lists level %d twice" % id)
		seen[id] = true
		_check(ResourceLoader.exists("res://scenes/level.tscn" if id == 1 else "res://scenes/level%d.tscn" % id), "PLAY_ORDER level %d has no scene" % id)
		_check(Game.LEVEL_NAMES.has(id) and Game.DAILY_PAR.has(id), "level %d has no name / daily par" % id)
	for p in range(1, order.size() + 1):
		_check(Game.pos_of(Game.id_at(p)) == p, "pos_of(id_at(%d)) != %d" % [p, p])
	_check(Game.next_id(order[order.size() - 1]) == 0, "next level after the last one")
	_check(Game.id_at(0) == 0 and Game.id_at(order.size() + 1) == 0, "id_at out of range not 0")
	var had := FileAccess.file_exists(Game.SAVE_PATH)
	var backup := FileAccess.get_file_as_bytes(Game.SAVE_PATH) if had else PackedByteArray()
	var order0: Array[int] = Game.play_order.duplicate()
	var had_bak := FileAccess.file_exists(Game.SAVE_BAK)
	var bak_bytes := FileAccess.get_file_as_bytes(Game.SAVE_BAK) if had_bak else PackedByteArray()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Game.SAVE_BAK))   # a pre-1.0 install has no backup
	# an old v0.10 save: levels 1..12 open, 1..11 cleared, a souvenir from 11, no wallet key
	var old := ConfigFile.new()
	old.set_value("progress", "unlocked", 12)
	for n in range(1, 12):
		old.set_value("best", "level%d" % n, {"stars": 2, "time": 60.0 + n, "coins": 50 + n})
	old.set_value("souvenirs", "got", [11])
	old.save(Game.SAVE_PATH)
	# pretend a new level (id 29) was slotted into world 2 after level 10, and one (id 30) after 12
	var fake: Array[int] = []
	for id in order0:
		fake.append(id)
		if id == 10:
			fake.append(29)
		if id == 12:
			fake.append(30)
	Game.play_order = fake
	Game.reload_progress()
	for n in range(1, 13):
		_check(Game.open_ids.has(n), "migration: level %d not open" % n)
	_check(Game.open_ids.has(29), "migration: level slotted in after cleared level 10 not open")
	_check(not Game.open_ids.has(30), "migration: level after uncleared 12 opened")
	_check(not Game.open_ids.has(13), "migration: level 13 opened")
	_check(Game.best.size() == 11 and int(Game.best[11].coins) == 61 and int(Game.best[3].stars) == 2, "migration: records lost")
	_check(Game.souvenirs.has(11), "migration: souvenir lost")
	var want := 0
	for n in range(1, 12):
		want += 50 + n
	_check(Game.wallet == want, "migration: wallet %d, want %d" % [Game.wallet, want])
	_check(Game.frontier_id() == 29 and Game.continue_id() == 29, "continue should go to the new level 29 (got %d)" % Game.continue_id())
	_check(Game.unlocked == Game.pos_of(12), "furthest open position %d, want %d" % [Game.unlocked, Game.pos_of(12)])
	var mig := ConfigFile.new()
	mig.load(Game.SAVE_PATH)
	var saved = mig.get_value("progress", "open", [])
	_check(saved is Array and saved.has(29) and saved.has(12) and saved.size() == 13, "migrated id set not written: %s" % [saved])
	# next-level opening and a reload of the new format keep everything
	Game.unlock_level(Game.next_id(12))
	_check(Game.open_ids.has(30), "unlock_level(next of 12) did not open 30")
	Game.reload_progress()
	_check(Game.open_ids.has(30) and Game.open_ids.has(29) and Game.best.size() == 11 and Game.souvenirs.has(11), "new-format reload lost progress")
	# v1.0 save integrity: a tampered file is refused and the last good save comes back, no crash
	Game._save()
	Game._save()   # now the backup holds a sealed copy too
	var good := FileAccess.get_file_as_string(Game.SAVE_PATH)
	_check(good.find("[integrity]") >= 0, "integrity: save not sealed")
	var rej0 := Game.save_rejected
	var tam := ConfigFile.new()   # the sum stays, the tickets change
	tam.parse(good)
	tam.set_value("economy", "tickets", 999)
	tam.save(Game.SAVE_PATH)
	Game.reload_progress()
	Game.reload_economy()
	_check(Game.save_rejected > rej0 and Game.tickets != 999 and Game.best.size() == 11, "integrity: tampered save accepted (tickets %d)" % Game.tickets)
	_check(FileAccess.get_file_as_string(Game.SAVE_PATH).find("tickets=999") < 0, "integrity: backup not written back")
	var stripped := ConfigFile.new()   # removing the sum does not help once a sealed backup exists
	stripped.parse(good)
	stripped.erase_section("integrity")
	stripped.set_value("economy", "tickets", 777)
	stripped.save(Game.SAVE_PATH)
	Game.reload_economy()
	_check(Game.tickets != 777, "integrity: unsealed tampered save accepted")
	var gf := FileAccess.open(Game.SAVE_PATH, FileAccess.WRITE)   # garbage: no crash, backup again
	gf.store_string("[[[ not a config \u0000")
	gf.close()
	Game.reload_progress()
	_check(Game.best.size() == 11, "integrity: garbage save lost the records")
	print("INTEGRITY OK: tampered=", Game.save_rejected - rej0)
	# a fresh install: only level 1 open
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Game.SAVE_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Game.SAVE_BAK))
	Game.reload_progress()
	_check(Game.open_ids.size() == 1 and Game.open_ids.has(1) and Game.continue_id() == 1, "fresh save: not just level 1 open")
	# restore the real save
	Game.play_order = order0
	if had:
		var f := FileAccess.open(Game.SAVE_PATH, FileAccess.WRITE)
		f.store_buffer(backup)
		f.close()
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Game.SAVE_PATH))
	if had_bak:
		var bf := FileAccess.open(Game.SAVE_BAK, FileAccess.WRITE)
		bf.store_buffer(bak_bytes)
		bf.close()
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Game.SAVE_BAK))
	Game.reload_progress()
	print("ORDER + save migration OK: ", Game.PLAY_ORDER.size(), " levels")


## v0.1.3: a goose with NO patrol bounds walking into a real pit edge must turn once, not
## jitter: never more than one turn inside any 1 s window, and it must not fall in.
func _goose_edge_check() -> void:
	Game.goto_level(1)
	await _wait(0.6)
	var level := get_tree().current_scene
	var edge: float = level.GROUND[0][1]
	var g = load("res://scripts/goose.gd").new()
	g.position = Vector2(edge - 120, level.GY)
	g.dir = 1.0
	g.player = level.player
	g.level = level
	level.player.global_position = Vector2(edge - 600, level.GY - 5)
	level.player.reset_physics_interpolation()
	level._world.add_child(g)
	for i in 180:
		level.player.invuln = 5.0
		await get_tree().physics_frame
	var turns: int = g.turn_log.size()
	var mx: int = g.max_turns_per_second()
	print("GOOSE edge test: turns=", turns, " max_per_1s=", mx, " x=", int(g.global_position.x), " edge=", int(edge))
	_check(is_instance_valid(g) and g.global_position.y < level.GY + 20.0, "goose fell into the pit")
	_check(turns >= 1, "goose never turned at the pit edge")
	_check(mx <= 1, "goose turned %d times within 1 s at the pit edge" % mx)
	# all table geese have patrol bounds inside their ground segment
	for gg in get_tree().get_nodes_in_group("geese"):
		if gg != g:
			_check(gg.patrol_min > -INF and gg.patrol_max < INF, "goose at x=%d has no patrol bounds" % int(gg.global_position.x))


func _note_goose_turns() -> void:
	for g in get_tree().get_nodes_in_group("geese"):
		if is_instance_valid(g) and not g.dead:
			var mx: int = g.max_turns_per_second()
			_max_goose_turns = maxi(_max_goose_turns, mx)
			_check(mx <= 1, "goose at x=%d turned %d times within 1 s" % [int(g.global_position.x), mx])


func _place(player: CharacterBody2D, pos: Vector2) -> void:
	player.global_position = pos
	player.velocity = Vector2.ZERO
	player.reset_physics_interpolation()
	player.snap_camera()


func _level2_checks() -> void:
	Game.goto_level(2)
	await _wait(1.0)
	var level := get_tree().current_scene
	_check(level != null and level.name == "Level" and Game.current_level == 2, "level 2 not loaded")
	var player: CharacterBody2D = level.get("player")
	_check(player != null, "level 2 player missing")
	if player == null:
		return
	print("LEVEL2 coins total=", level.total_coins)
	_check((level.total_coins - level.ext_coin_count) >= 80 and (level.total_coins - level.ext_coin_count) <= 100, "level 2 own coins %d not in 80..100" % (level.total_coins - level.ext_coin_count))
	_stretch_checks(level, 2, 15000.0)
	await _shot("07_level2_start")
	# golden coin brick pays out when bumped from below
	_place(player, Vector2(810, level.GY - 5))
	await _wait(0.4)
	var c0: int = level.coins
	Input.action_press("jump")
	await _wait(0.45)
	Input.action_release("jump")
	await _wait(0.5)
	print("LEVEL2 coin brick: ", c0, " -> ", level.coins)
	_check(level.coins == c0 + 1, "coin brick did not pay out")
	# hidden bonus block
	_place(player, Vector2(1500, level.GY - 5))
	await _wait(0.4)
	c0 = level.coins
	Input.action_press("jump")
	await _wait(0.45)
	Input.action_release("jump")
	await _wait(0.8)
	print("LEVEL2 secret: ", c0, " -> ", level.coins)
	_check(level.coins >= c0 + 5, "secret block did not reveal")
	await _shot("08_level2_secret")
	# mud slows the hero down
	_place(player, Vector2(2320, level.GY - 5))
	Input.action_press("move_right")
	await _wait(0.5)
	var mud_v := absf(player.velocity.x)
	Input.action_release("move_right")
	print("LEVEL2 mud speed=", int(mud_v))
	_check(mud_v > 50.0 and mud_v < 300.0, "mud did not slow the hero (%d)" % int(mud_v))
	_place(player, Vector2(4150, 300))
	await _wait(0.6)
	await _shot("09_level2_sheep_sky")
	# goal of the last level: no next-level button
	_place(player, Vector2(level.GOAL_X - 300, level.GY - 20))
	Input.action_press("move_right")
	await _wait(2.0)
	Input.action_release("move_right")
	_check(level.finished, "level 2 victory not triggered")
	await _wait(2.4)
	_check(level.hud.find_child("NextButton", true, false) != null, "next button missing after level 2")
	_check(Game.unlocked >= 3, "level 3 not unlocked after level 2")
	await _shot("10_level2_victory")


## v0.1.3 level 3 "bazaar": awning spring, moving cart, last-level victory, brick rule.
func _level3_checks() -> void:
	Game.goto_level(3)
	await _wait(1.0)
	var level := get_tree().current_scene
	_check(level != null and level.name == "Level" and Game.current_level == 3, "level 3 not loaded")
	var player: CharacterBody2D = level.get("player")
	_check(player != null, "level 3 player missing")
	if player == null:
		return
	print("LEVEL3 coins total=", level.total_coins, " geese=", level.GEESE.size())
	_stretch_checks(level, 3, 16000.0)
	_check(level.total_coins >= 80, "level 3 too few coins: %d" % level.total_coins)
	await _shot("11_level3_start")
	# awning spring: drop onto the first awning, must launch far higher than a normal jump
	var aw: Array = level.AWNINGS[0]
	_place(player, Vector2(aw[0], aw[1] - 120))
	var min_y := 9999.0
	for k in 70:
		await get_tree().physics_frame
		min_y = minf(min_y, player.global_position.y)
	print("LEVEL3 awning bounce: min_y=", int(min_y), " awning_top=", aw[1])
	_check(min_y < aw[1] - 330, "awning did not spring (min_y=%d)" % int(min_y))
	# hand cart moves and carries the hero
	var carts := get_tree().get_nodes_in_group("carts")
	_check(carts.size() == level.CARTS.size(), "carts missing")
	if carts.size() > 0:
		var c: Node2D = carts[0]
		await _wait(0.2)
		_place(player, c.global_position + Vector2(0, -40))
		await _wait(0.5)
		var x0 := player.global_position.x
		var cx0 := c.global_position.x
		await _wait(0.6)
		print("LEVEL3 cart: cart dx=", int(c.global_position.x - cx0), " hero dx=", int(player.global_position.x - x0), " on_floor=", player.is_on_floor())
		_check(absf(c.global_position.x - cx0) > 20.0, "cart does not move")
		_check(absf((player.global_position.x - x0) - (c.global_position.x - cx0)) < 25.0, "cart does not carry the hero")
	await _shot("12_level3_cart")
	# crumbling plank: holds the hero briefly, drops, comes back
	var crs: Array = get_tree().get_nodes_in_group("crumbles")
	_check(crs.size() == level.CRUMBLES.size() and crs.size() > 0, "crumbling planks missing")
	if crs.size() > 0:
		var cr: StaticBody2D = crs[0]
		var ccs: CollisionShape2D = cr.get_child(0)
		_place(player, cr.global_position + Vector2(0, -60))
		await _wait(0.3)
		var held := player.is_on_floor() and player.global_position.y < cr.global_position.y + 5
		await _wait(0.9)
		var dropped := ccs.disabled
		await _wait(level.CRUMBLE_BACK + 0.6)
		print("LEVEL3 crumble: held=", held, " dropped=", dropped, " back=", not ccs.disabled)
		_check(held and dropped and not ccs.disabled, "crumbling plank hold/drop/return failed")
		# the bridge can be crossed by just running
		await _wait(0.5)
		_place(player, Vector2(level.GROUND[3][1] - 60, level.GY - 5))
		var hb: int = player.hearts
		Input.action_press("move_right")
		await _wait(1.6)
		Input.action_release("move_right")
		print("LEVEL3 bridge run: x=", int(player.global_position.x), " hearts ", hb, "->", player.hearts)
		_check(player.global_position.x > level.GROUND[4][0] + 20 and player.hearts == hb, "crumbling bridge not crossable by running")
	# goal of the last level: no next-level button
	_place(player, Vector2(level.GOAL_X - 300, level.GY - 20))
	Input.action_press("move_right")
	await _wait(2.0)
	Input.action_release("move_right")
	_check(level.finished, "level 3 victory not triggered")
	await _wait(2.4)
	if Game.LEVEL_COUNT > 3:
		_check(level.hud.find_child("NextButton", true, false) != null, "next button missing after level 3")
		_check(Game.unlocked >= 4, "level 4 not unlocked after level 3")
	else:
		_check(level.hud.find_child("NextButton", true, false) == null, "next button shown on last level")
	await _shot("13_level3_victory")


## Shared end-of-level check: the camper triggers the win; the last level has no next button.
func _finish_level(level: Node, player: CharacterBody2D, n: int) -> void:
	for b in get_tree().get_nodes_in_group("boss_gate"):
		b.queue_free()
	_place(player, Vector2(level.GOAL_X - 300, level.GY - 20))
	Input.action_press("move_right")
	await _wait(2.0)
	Input.action_release("move_right")
	_check(level.finished, "level %d victory not triggered" % n)
	await _wait(2.4)
	var has_next: bool = level.hud.find_child("NextButton", true, false) != null
	if Game.next_id(n) > 0:
		_check(has_next, "next button missing after level %d" % n)
		_check(Game.open_ids.has(Game.next_id(n)), "level %d not unlocked after level %d" % [Game.next_id(n), n])
	else:
		_check(not has_next, "next button shown on last level %d" % n)


## v0.11: level 1 has its own script now and is ~30% longer.
func _level1_checks() -> void:
	var keep_tut: bool = Game.tutorial_seen
	Game.tutorial_seen = false
	var level = await _load_level(1)
	if level == null:
		return
	_stretch_checks(level, 1, 15000.0)
	if not Game.screenshot_mode:   # v0.13.1 first-play controls hint: shown once, then remembered
		_check(level.hud.tutorial != null and Game.tutorial_seen, "tutorial: first-play hint not shown")
	Game.tutorial_seen = keep_tut


func _load_level(n: int) -> Node:
	Game.goto_level(n)
	await _wait(1.0)
	var level := get_tree().current_scene
	_check(level != null and level.name == "Level" and Game.current_level == n, "level %d not loaded" % n)
	if level != null:
		print("LEVEL", n, " coins total=", level.total_coins, " geese=", level.GEESE.size(), " crows=", level.CROWS.size(),
			" checkpoints=", level.CHECKPOINTS.size(), " secrets=", level.SECRETS.size())
		# v0.12 remix: the level's own coins stay 75..100; its added stretch brings 40+ more
		_check((level.total_coins - level.ext_coin_count) >= 75 and (level.total_coins - level.ext_coin_count) <= 100, "level %d own coins %d not in 75..100" % [n, (level.total_coins - level.ext_coin_count)])
		_check(level.ext_coin_count >= 40, "level %d: remix stretch has only %d coins" % [n, level.ext_coin_count])
		_check(level.SECRETS.size() >= 2, "level %d needs two secrets" % n)
	return level


## v0.7 level 19 "اهواز": suit, dash button, a 400 px river gap needs jump + dash (a plain run-up
## jump falls short), the boat ferry, souvenir, victory.
func _level19_checks() -> void:
	var level = await _load_level(19)
	if level == null:
		return
	_stretch_checks(level, 19, 16500.0)
	var player: CharacterBody2D = level.player
	await _shot("62_level19_start")
	_check(player.skin_prefix() == "suit_" and player.can_dash and not player.can_wall_jump, "level 19: suit / dash setup wrong")
	var db: Node = level.hud.find_child("DashButton", true, false)
	_check(db != null and db.visible, "level 19: dash button not shown")
	var gap := [3500.0, 3900.0]
	# a plain jump from the edge falls short ...
	player.invuln = 60.0
	for use_dash in [true, false]:   # the dashed try first: a fall's respawn would hijack the next try
		player.spawn_point = Vector2(gap[0] - 300.0, level.GY - 5)
		_place(player, Vector2(gap[0] - 200.0, level.GY - 5))
		await _wait(0.3)
		var h0: int = player.hearts
		Input.action_press("move_right")
		while player.global_position.x < gap[0] - 20.0:
			await get_tree().physics_frame
		Input.action_press("jump")
		var t := 0.0
		var dashed := false
		while t < 1.4 and player.global_position.y < 800.0 and not (t > 0.2 and player.is_on_floor()):
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			if use_dash and not dashed and t > 0.15 and player.velocity.y > -250.0:   # near the apex, not on the take-off frame
				Input.action_press("dash")
				dashed = true
		Input.action_release("dash")
		Input.action_release("jump")
		Input.action_release("move_right")
		var made: bool = player.global_position.x > gap[1] and player.is_on_floor() and player.hearts == h0
		print("LEVEL19 gap %d-%d dash=%s made=%s x=%d" % [gap[0], gap[1], use_dash, made, int(player.global_position.x)])
		_check(made == use_dash, "level 19: dash gap %s with dash=%s" % ["crossed" if made else "not crossed", use_dash])
		player.hearts = 3
		await _wait(0.4)
	var sv: Node2D = level.find_child("Souvenir", true, false)
	_check(sv != null, "souvenir missing in level 19")
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 20))
		await _wait(0.4)
		_check(level.souvenir_got and Game.souvenirs.has(19), "souvenir 19 not collected")
	player.invuln = 0.0
	await _finish_level(level, player, 19)
	await _shot("64_level19_victory")


## v0.7 level 20 "شوشتر و دزفول": wall jump on; the first chimney can not be climbed with plain
## jumps but can with wall jumps (scripted kicks), souvenir, victory.
func _level20_checks() -> void:
	var level = await _load_level(20)
	if level == null:
		return
	_stretch_checks(level, 20, 17500.0)
	var player: CharacterBody2D = level.player
	await _shot("65_level20_start")
	_check(player.skin_prefix() == "suit_" and player.can_dash and player.can_wall_jump, "level 20: suit / moves setup wrong")
	# v0.7.1: standing on the highest wall top, Naghi (head ~185 px above his feet) stays on screen
	_check(level.CAM_TOP < -300.0, "level 20: camera cannot climb above the walls (CAM_TOP %d)" % int(level.CAM_TOP))
	var sw: Array = level.STONE_WALLS[1]
	_place(player, Vector2((float(sw[0]) + float(sw[1])) / 2.0, float(sw[2]) - 5.0))
	await _wait(0.6)
	var view_top: float = player.camera.global_position.y - 360.0 / player.camera.zoom.y   # 720-px-high game view (the headless viewport is not)
	print("LEVEL20 high wall: feet y=%d view top=%d" % [int(player.global_position.y), int(view_top)])
	_check(player.global_position.y - 200.0 > view_top, "level 20: Naghi leaves the top of the screen on a high wall")
	await _shot("65b_level20_high_wall")
	var c: Array = level.CHIMNEYS[0]
	player.invuln = 60.0
	for use_wj in [false, true]:
		_place(player, Vector2((c[0] + c[1]) / 2.0, level.GY - 5))
		await _wait(0.4)
		var dir := 1.0
		var best := player.global_position.y
		var t := 0.0
		var cool := 0.0
		Input.action_press("move_right")
		Input.action_press("jump")
		await _wait(0.05)
		while t < 4.0:
			await get_tree().physics_frame
			var dt := get_physics_process_delta_time()
			t += dt
			cool = maxf(cool - dt, 0.0)
			best = minf(best, player.global_position.y)
			if player.global_position.y < c[2] - 10.0:
				break
			if use_wj and not player.is_on_floor() and player.wall_dir != 0.0 and cool <= 0.0:
				if Input.is_action_pressed("jump"):
					Input.action_release("jump")
				else:
					Input.action_press("jump")
					dir = -player.wall_dir
					cool = 0.12
					Input.action_release("move_left" if dir > 0.0 else "move_right")
					Input.action_press("move_right" if dir > 0.0 else "move_left")
			elif not use_wj and player.is_on_floor() and t > 0.3:
				Input.action_release("jump")
				await get_tree().physics_frame
				Input.action_press("jump")
			if use_wj and t > 0.6 and t < 0.7:
				await _shot("66_level20_wall_jump")
		Input.action_release("jump")
		Input.action_release("move_right")
		Input.action_release("move_left")
		var out: bool = best < c[2] - 10.0
		print("LEVEL20 chimney wall_jump=%s best_y=%d top=%d out=%s" % [use_wj, int(best), int(c[2]), out])
		_check(out == use_wj, "level 20: chimney %s with wall_jump=%s" % ["climbed" if out else "not climbed", use_wj])
		await _wait(1.2)
	var sv: Node2D = level.find_child("Souvenir", true, false)
	_check(sv != null, "souvenir missing in level 20")
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 20))
		await _wait(0.4)
		_check(level.souvenir_got and Game.souvenirs.has(20), "souvenir 20 not collected")
	player.invuln = 0.0
	await _finish_level(level, player, 20)
	await _shot("67_level20_victory")


## v0.7 level 21: donkey auto-run (moves right with no input), chasers follow, a flare warns
## >= 0.8 s, then burns and hurts a Naghi standing in it but not one jumping over it.
func _level21_checks() -> void:
	var level = await _load_level(21)
	if level == null:
		return
	_stretch_checks(level, 21, 16500.0)
	var player: CharacterBody2D = level.player
	await _shot("68_level21_start")
	_check(player.auto_run and player.mount != null and player.mount.visible, "level 21: not riding the donkey")
	_check(get_tree().get_nodes_in_group("chasers").size() == 3, "level 21: chasers missing")
	player.invuln = 2.0
	var x0: float = player.global_position.x
	await _wait(1.0)
	var dx: float = player.global_position.x - x0
	print("LEVEL21 auto-run dx in 1 s = %d" % int(dx))
	_check(dx > 300.0, "level 21: donkey does not run on its own (dx %d)" % int(dx))
	var ch: Node2D = get_tree().get_nodes_in_group("chasers")[0]
	_check(ch.global_position.x < player.global_position.x, "level 21: a chaser got ahead")
	# flare timing: find the warn -> burn edge of flare 0 and measure the warning length
	var f: Dictionary = level._flares[0]
	f.t = 0.0
	var warn_t := 0.0
	var t := 0.0
	while t < 4.0 and level.flare_state(f) != "burn":
		await get_tree().physics_frame
		var d := get_physics_process_delta_time()
		t += d
		if level.flare_state(f) == "warn":
			warn_t += d
	print("LEVEL21 flare warn=%.2f s" % warn_t)
	_check(warn_t >= 0.75, "level 21: flare warning too short (%.2f s)" % warn_t)
	await _shot("69_level21_flare")
	# standing in the burning flame hurts (the donkey is stopped for this probe)
	player.auto_run = false
	player.invuln = 0.0
	var h0: int = player.hearts
	_place(player, Vector2(float(f.x), level.GY - 5))
	await _wait(0.2)
	_check(player.hearts < h0, "level 21: burning flare did not hurt")
	# ... jumping over it (feet above the short flame) does not
	player.hearts = 3
	player.invuln = 0.0
	f.t = float(f.period) - level.FLARE_BURN + 0.05
	_place(player, Vector2(float(f.x), level.GY - 300))
	player.velocity = Vector2.ZERO
	await _wait(0.06)
	_check(player.hearts == 3, "level 21: flame hurt a Naghi above it")
	player.auto_run = true
	player.invuln = 0.0
	await _finish_level(level, player, 21)
	await _shot("71_level21_victory")


## v0.7 level 22 "اروند": palm-trunk walls, dates souvenir on the tall trunk, the buffalo boss
## (telegraph, charge, three stomps, the palm gate drops), the camper.
func _level22_checks() -> void:
	var level = await _load_level(22)
	if level == null:
		return
	_stretch_checks(level, 22, 18000.0)
	var player: CharacterBody2D = level.player
	await _shot("72_level22_start")
	_check(player.skin_prefix() == "suit_" and player.can_dash and player.can_wall_jump, "level 22: suit / moves setup wrong")
	var sv: Node2D = level.find_child("Souvenir", true, false)
	_check(sv != null, "souvenir missing in level 22")
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 20))
		await _wait(0.4)
		_check(level.souvenir_got and Game.souvenirs.has(22), "souvenir 22 not collected")
	var boss = level.boss
	_check(boss != null and boss.skin == "buffalo", "buffalo boss missing")
	if boss:   # v0.11.1: the buffalo speaks its own lines, not the ram's
		for li in 4:
			_check(boss._line(li) == boss.LINES["buffalo"][li] and boss._line(li) != boss.LINES["ram"][li], "level 22: buffalo line %d is the ram's" % li)
		_place(player, Vector2(level.BOSS[0] + 100, level.GY - 5))
		var saw_tele := false
		var t := 0.0
		while t < 5.0 and boss.charges == 0:
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			player.invuln = 5.0
			if boss.state == "tele":
				saw_tele = true
		print("LEVEL22 boss tele=", saw_tele, " charges=", boss.charges)
		_check(saw_tele and boss.charges >= 1, "buffalo never telegraphed + charged")
		if shots_dir != "":
			var mid_x: float = (float(level.BOSS[0]) + float(level.BOSS[1])) * 0.5
			var side := 320.0 if boss.global_position.x < mid_x else -320.0
			_place(player, Vector2(boss.global_position.x + side, level.GY - 5))
			player.invuln = 5.0
			for _f in 3:
				await get_tree().physics_frame
		await _shot("73_level22_boss")
		var tries := 0
		while boss.hits_taken < 3 and tries < 8:
			tries += 1
			var before: int = boss.hits_taken
			await _wait(1.6)
			_place(player, boss.global_position + Vector2(0, -330))
			player.velocity = Vector2(0, 300)
			for f in 50:
				player.invuln = 5.0
				await get_tree().physics_frame
				if boss.hits_taken > before:
					break
		print("LEVEL22 boss: hits=", boss.hits_taken, " dead=", boss.dead, " drops=", tries)
		_check(boss.hits_taken == 3 and boss.dead, "buffalo did not take three stomps")
		await _wait(2.0)
		_check(get_tree().get_nodes_in_group("boss_gate").is_empty(), "palm gate did not open")
	player.invuln = 0.0
	await _finish_level(level, player, 22)
	await _shot("74_level22_victory")


## v0.9 world 7: swimming (level 23) and air under rock roofs (level 24)
func _level23_checks() -> void:
	var level = await _load_level(23)
	if level == null:
		return
	_stretch_checks(level, 23, 16000.0)
	var player: CharacterBody2D = level.player
	await _shot("75_level23_start")
	_check(level.SEA.size() - level.ext_added.get("SEA", 0) == 3 and level.player.pit_y > 1200.0, "level 23: sea setup wrong")
	# drop into the lagoon: Naghi swims, sinks slowly, a stroke lifts him
	_place(player, Vector2(3900, 700))
	await _wait(0.5)
	_check(player.swimming, "level 23: not swimming in the lagoon")
	var y0: float = player.global_position.y
	await _wait(0.6)
	var sank: float = player.global_position.y - y0
	print("LEVEL23 sink in 0.6 s = ", int(sank), " vy=", int(player.velocity.y))
	_check(sank > 20.0 and player.velocity.y <= player.SWIM_MAX_SINK + 1.0, "level 23: sinking wrong")
	var s0: int = player.strokes
	var y1: float = player.global_position.y
	await _tap_action("jump", 0.05)
	await _wait(0.15)
	_check(player.strokes == s0 + 1 and player.global_position.y < y1 - 20.0, "level 23: a stroke did not lift Naghi")
	await _shot("76_level23_swim")
	# air: deep under water it drains; at the surface it refills
	_place(player, Vector2(4000, 1150))
	level.air = level.AIR_MAX
	await _wait(1.0)
	var a_deep: float = level.air
	_check(a_deep < level.AIR_MAX - 0.6, "level 23: air does not drain under water (%.2f)" % a_deep)
	# out of air = one heart
	var h0: int = player.hearts
	player.invuln = 0.0
	level.air = 0.05
	await _wait(0.2)
	_check(player.hearts == h0 - 1 and level.air_outs >= 1, "level 23: running out of air did not cost a heart")
	player.hearts = 3
	level.hud.set_hearts(3)
	# leap out onto the far quay of the lagoon
	# v0.11: flaky on a loaded CI machine, so up to four fresh tries from the same spot
	var out := false
	for attempt in 4:
		_place(player, Vector2(4450, 700))
		player.velocity = Vector2.ZERO
		player.invuln = 5.0
		await _wait(0.2)
		Input.action_press("move_right")
		for k in 60:
			await _tap_action("jump", 0.05)
			await _wait(0.05)
			if player.is_on_floor() and player.global_position.x > 4600.0 and player.global_position.y < 620.0:
				out = true
				break
		Input.action_release("move_right")
		if out:
			break
		print("LEVEL23 quay leap retry ", attempt, " at ", player.global_position)
	_check(out, "level 23: could not leap out of the lagoon onto the quay")
	# jellyfish and urchins sting
	var jl: Array = get_tree().get_nodes_in_group("jellies")
	_check(jl.size() == level.JELLIES.size() and jl.size() >= 3, "level 23: jellyfish missing")
	if jl.size() > 0:
		player.invuln = 0.0
		h0 = player.hearts
		_place(player, jl[0].position + Vector2(0, 90))
		await _wait(0.1)
		_check(player.hearts == h0 - 1, "level 23: jellyfish did not sting")
		player.hearts = 3
		level.hud.set_hearts(3)
	var ur: Array = get_tree().get_nodes_in_group("urchins")
	if ur.size() > 0:
		await _wait(1.8)
		player.invuln = 0.0
		h0 = player.hearts
		_place(player, Vector2(ur[0].position.x, level.SEA_BED - 5))
		await _wait(0.1)
		_check(player.hearts == h0 - 1, "level 23: urchin did not prick")
		player.hearts = 3
		level.hud.set_hearts(3)
	await _wait(1.8)
	var sv: Node2D = level.find_child("Souvenir", true, false)
	_check(sv != null, "souvenir missing in level 23")
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 60))
		await _wait(0.3)
		_check(level.souvenir_got and Game.souvenirs.has(23), "souvenir 23 not collected")
	await _shot("77_level23_sea2")
	player.invuln = 0.0
	await _finish_level(level, player, 23)
	await _shot("78_level23_victory")


func _level24_checks() -> void:
	var level = await _load_level(24)
	if level == null:
		return
	_stretch_checks(level, 24, 15000.0)
	var player: CharacterBody2D = level.player
	await _shot("79_level24_start")
	# under a rock roof the surface is out of reach: strokes only bump the roof
	_place(player, Vector2(3000, 1100))
	player.invuln = 5.0
	level.air = level.AIR_MAX
	for k in 8:
		await _tap_action("jump", 0.05)
		await _wait(0.08)
	_check(player.global_position.y > 800.0, "level 24: swam up through a rock roof (y=%d)" % int(player.global_position.y))
	_check(level.air < level.AIR_MAX, "level 24: air not draining under the roof")
	await _shot("80_level24_roof")
	# a bubble refills the air
	level.air = 2.0
	_place(player, Vector2(3150, 1060))
	await _wait(0.2)
	_check(level.air > level.AIR_MAX - 0.5, "level 24: air bubble did not refill (%.2f)" % level.air)
	# v0.11.1: under the back-current roof (8200-9800) the gaps between breaths are short, by the numbers
	# (net speed 270 - 110 px/s; a bubble is caught within 80 px) and by swimming it against the current
	var roof3: Array = level.HANG_WALLS[2]
	var cur3: float = level.CURRENTS[1][4]
	_check(float(roof3[0]) == 8200.0 and float(roof3[1]) == 9800.0 and cur3 < 0.0, "level 24: back-current roof moved")
	var bx: Array = []
	for b in level.AIR_BUBBLES:
		if float(b[0]) > float(roof3[0]) and float(b[0]) < float(roof3[1]):
			bx.append(float(b[0]))
	bx.sort()
	var gap_px := 0.0
	var last := float(roof3[0])
	for x in bx:
		gap_px = maxf(gap_px, x - 80.0 - last)
		last = x + 80.0
	gap_px = maxf(gap_px, float(roof3[1]) - last)
	var gap_s: float = gap_px / (270.0 + cur3)
	print("LEVEL24 back roof: ", bx.size(), " bubbles, longest gap ", int(gap_px), " px = ", snappedf(gap_s, 0.01), " s")
	_check(bx.size() >= 3 and gap_s < 5.0, "level 24: back-current roof has a %.1f s stretch without a bubble" % gap_s)
	for bb in level._bubbles:
		bb.cd = 0.0
	var outs0: int = level.air_outs
	var sw24: Array = await _swim_stretch(level, player, Vector2(8150, 1060), 9850.0)
	print("LEVEL24 back roof swum in ", snappedf(sw24[0], 0.01), " s, air used at most ", snappedf(sw24[1], 0.01))
	_check(player.global_position.x >= 9850.0, "level 24: could not swim the back-current roof (x=%d)" % int(player.global_position.x))
	_check(level.air_outs == outs0 and sw24[1] < level.AIR_MAX - 2.0, "level 24: ran low on air under the back-current roof (used %.1f)" % sw24[1])
	player.invuln = 5.0
	# the back current pushes Naghi back when he does nothing
	_place(player, Vector2(9720, 1150))
	await _wait(0.6)
	var x0: float = player.global_position.x
	await _wait(0.8)
	print("LEVEL24 current drift = ", int(player.global_position.x - x0))
	_check(player.global_position.x < x0 - 40.0, "level 24: back current did not push")
	await _shot("81_level24_current")
	var sv: Node2D = level.find_child("Souvenir", true, false)
	_check(sv != null, "souvenir missing in level 24")
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 60))
		await _wait(0.3)
		_check(level.souvenir_got and Game.souvenirs.has(24), "souvenir 24 not collected")
	player.invuln = 0.0
	await _finish_level(level, player, 24)
	await _shot("82_level24_victory")


## v0.9 world 8 (space): low gravity, meteors, aliens, helmet
func _space_checks(level: Node, player: CharacterBody2D, n: int, min_air: float) -> void:
	_check(level.find_child("Helmet", true, false) != null, "level %d: helmet missing" % n)
	# a full jump stays in the air much longer than on Earth (~0.9 s)
	_place(player, Vector2(400, level.GY - 5))
	await _wait(0.3)
	Input.action_press("jump")
	var air_t := 0.0
	for _f in 10:
		await get_tree().physics_frame
		if not player.is_on_floor():
			break
	while not player.is_on_floor() and air_t < 5.0:
		await get_tree().physics_frame
		air_t += get_physics_process_delta_time()
	Input.action_release("jump")
	print("LEVEL", n, " low-g airtime=", snappedf(air_t, 0.01))
	_check(air_t > min_air, "level %d: low gravity jump too short (%.2f s)" % [n, air_t])
	# a meteor: standing in its ring costs a heart when it strikes
	var m: Dictionary = level._meteors[0]
	player.invuln = 0.0
	var h0: int = player.hearts
	_place(player, Vector2(float(m.x), level.GY - 5))
	m.t = float(m.period) - level.METEOR_FALL - 0.3   # warning shown, strike in ~0.8 s
	await _wait(0.2)
	_check(m.ring.visible, "level %d: meteor warning ring not shown" % n)
	await _shot("%d_level%d_meteor" % [83 + (n - 25) * 4, n])
	await _wait(0.9)
	_check(level.meteor_hits >= 1 and player.hearts == h0 - 1, "level %d: meteor strike did not hurt" % n)
	player.hearts = 3
	level.hud.set_hearts(3)
	await _wait(1.8)
	# an alien: stomp it from above
	var before: int = level.aliens_stomped
	for _try in 4:   # the alien hops and walks: drop onto it again until a stomp lands
		var al: Dictionary = {}
		for a in level._aliens:
			if not a.dead:
				al = a
				break
		if al.is_empty() or level.aliens_stomped > before:
			break
		var s: Sprite2D = al.node
		al.y = 0.0   # pin the hop for the test: alien on the ground, Naghi just above it, falling
		al.vy = 0.0
		s.position.y = level.GY - 55.0
		_place(player, Vector2(s.position.x, s.position.y - 15.0))
		player.velocity = Vector2(0, 400)
		for _f in 40:
			await get_tree().physics_frame
			player.invuln = 0.0 if level.aliens_stomped == before else 2.0
			if level.aliens_stomped > before:
				break
	player.invuln = 0.0
	_check(level.aliens_stomped == before + 1, "level %d: alien not stomped" % n)
	var sv: Node2D = level.find_child("Souvenir", true, false)
	_check(sv != null, "souvenir missing in level %d" % n)
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 20))
		await _wait(0.4)
		_check(level.souvenir_got and Game.souvenirs.has(n), "souvenir %d not collected" % n)


func _level25_checks() -> void:
	var level = await _load_level(25)
	if level == null:
		return
	_stretch_checks(level, 25, 15000.0)
	var player: CharacterBody2D = level.player
	await _shot("83_level25_start")
	await _space_checks(level, player, 25, 1.4)
	player.invuln = 0.0
	await _finish_level(level, player, 25)
	await _shot("86_level25_victory")


func _level26_checks() -> void:
	var level = await _load_level(26)
	if level == null:
		return
	_stretch_checks(level, 26, 16000.0)
	var player: CharacterBody2D = level.player
	await _shot("87_level26_start")
	await _space_checks(level, player, 26, 1.25)
	player.invuln = 0.0
	await _finish_level(level, player, 26)
	await _shot("90_level26_victory")


## v0.10 world 9 (Kerman): quicksand, scorpions, sand storm / dark qanat sight circle
func _level27_checks() -> void:
	var level = await _load_level(27)
	if level == null:
		return
	_stretch_checks(level, 27, 16000.0)
	var player: CharacterBody2D = level.player
	await _shot("91_level27_start")
	# v0.12 fix: the tall kalut at 7100 is passed from the ground with plain full jumps (step first)
	_place(player, Vector2(6900, level.GY - 5))
	await _wait(0.3)
	var hops := 0
	while player.global_position.x < 7260.0 and hops < 4:
		hops += 1
		var hr: Array = await _hop_right(player)
		print("LEVEL27 kalut hop ", hops, ": ", hr)
		await _wait(0.1)   # let go of jump for a moment (a new press is needed for the next jump)
	print("LEVEL27 tall kalut: x=", int(player.global_position.x), " after ", hops, " jumps")
	_check(player.global_position.x > 7260.0 and hops <= 3, "level 27: cannot jump over the tall kalut at 7100 (x=%d)" % int(player.global_position.x))
	# standing in quicksand: slow, sinking, swallowed after QUICKSAND_TIME (one heart)
	var q: Array = level.QUICKSAND[0]
	_place(player, Vector2((float(q[0]) + float(q[1])) / 2.0, level.GY - 5))
	player.invuln = 0.0
	var h0: int = player.hearts
	await _wait(0.5)
	_check(level.sink > 0.2 and player.speed_mul < 0.6, "level 27: quicksand does not sink / slow (%.2f)" % level.sink)
	await _shot("92_level27_quicksand")
	await _wait(1.3)
	_check(level.swallowed >= 1 and player.hearts == h0 - 1, "level 27: quicksand did not swallow")
	player.hearts = 3
	level.hud.set_hearts(3)
	_place(player, Vector2(500, level.GY - 5))   # off the sand while the hurt blink runs out
	await _wait(1.8)
	# a jump out of the sand resets the sinking
	_place(player, Vector2((float(q[0]) + float(q[1])) / 2.0, level.GY - 5))
	await _wait(0.6)
	await _tap_action("jump", 0.2)
	await _wait(0.3)
	_check(level.sink < 0.2, "level 27: a jump did not get Naghi out of the sand")
	# a scorpion stings even from above (no stomp)
	var al: Dictionary = level._aliens[0]
	var s: Sprite2D = al.node
	_place(player, Vector2(500, level.GY - 5))
	await _wait(1.8)
	player.hearts = 3
	level.hud.set_hearts(3)
	player.invuln = 0.0
	h0 = player.hearts
	_place(player, Vector2(s.position.x, s.position.y - 15.0))
	player.velocity = Vector2(0, 400)
	await _wait(0.15)
	_check(player.hearts == h0 - 1 and level.aliens_stomped == 0, "level 27: scorpion did not sting from above")
	player.hearts = 3
	level.hud.set_hearts(3)
	# the sand storm: sight circle fades in inside the storm
	player.hearts = 3
	level.hud.set_hearts(3)
	_place(player, Vector2(float(level.FOG[0][0]) + 1100.0, level.GY - 5))
	for _f in 72:
		player.invuln = 5.0
		await get_tree().physics_frame
	_check(level._fog != null and level._fog.modulate.a > 0.8, "level 27: sand storm fog not shown")
	await _shot("93_level27_storm")
	var sv: Node2D = level.find_child("Souvenir", true, false)
	_check(sv != null, "souvenir missing in level 27")
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 20))
		await _wait(0.4)
		_check(level.souvenir_got and Game.souvenirs.has(27), "souvenir 27 not collected")
	player.invuln = 0.0
	await _finish_level(level, player, 27)
	await _shot("94_level27_victory")


func _level28_checks() -> void:
	var level = await _load_level(28)
	if level == null:
		return
	_stretch_checks(level, 28, 16000.0)
	var player: CharacterBody2D = level.player
	await _shot("95_level28_start")
	_place(player, Vector2(3000, level.GY - 5))
	await _wait(0.6)
	_check(level._fog.modulate.a < 0.05, "level 28: dark shown in the garden")
	_place(player, Vector2(6500, level.GY - 5))
	await _wait(1.2)
	_check(level._fog.modulate.a > 0.8, "level 28: qanat not dark")
	# v0.11.1: a wider lit circle, and every scorpion in the qanat glows through the dark from afar
	_check(level.FOG_RADIUS >= 380.0, "level 28: qanat sight circle %d, want >= 380" % int(level.FOG_RADIUS))
	var in_fog := 0
	var glows := 0
	for e in level.ALIENS:   # v0.12: the remix stretch repeats the qanat; count by spawn x (glows are made at spawn)
		if level._in_fog_x(float(e[0])):
			in_fog += 1
	var far_glow := false
	_place(player, Vector2(float(level.ALIENS[2][0]) - 850.0, level.GY - 5))   # the third scorpion, 850 px ahead
	player.invuln = 5.0
	await _wait(0.3)
	for gl in level._glows:
		if gl.kind == "alien":
			glows += 1
			var gx: float = (gl.node as Node2D).position.x
			if absf(gx - player.global_position.x) > level.FOG_RADIUS + 150.0 and absf(gx - player.global_position.x) < 1100.0 and gl.node.visible and gl.node.modulate.a > 0.5:
				far_glow = true
	print("LEVEL28 qanat radius=", int(level.FOG_RADIUS), " scorpions in the dark=", in_fog, " glows=", glows, " far glow seen=", far_glow)
	_check(in_fog >= 3 and glows == in_fog, "level 28: %d scorpions in the qanat but %d glows" % [in_fog, glows])
	_check(far_glow, "level 28: no scorpion glow visible beyond the lit circle")
	await _shot("96_level28_qanat")
	var sv: Node2D = level.find_child("Souvenir", true, false)
	_check(sv != null, "souvenir missing in level 28")
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 20))
		await _wait(0.4)
		_check(level.souvenir_got and Game.souvenirs.has(28), "souvenir 28 not collected")
	_place(player, Vector2(10000, level.GY - 5))
	await _wait(1.5)
	_check(level._fog.modulate.a < 0.05, "level 28: dark did not lift after the qanat")
	await _shot("97_level28_garden")
	player.invuln = 0.0
	await _finish_level(level, player, 28)
	await _shot("98_level28_victory")


## v0.11 level 29 "منجیل" (road world, 4th): stoplights (green safe, amber warns >= 0.9 s, red hits on the
## road but never on the footbridge), the parked truck (hidden, harmless) that chases after its trigger,
## hurts, and parks for good at its stop line; souvenir; it sits between levels 10 and 11 in play order.
func _level29_checks() -> void:
	_check(Game.pos_of(29) == 11 and Game.next_id(10) == 29 and Game.next_id(29) == 11, "level 29 not slotted after level 10")
	var level = await _load_level(29)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("99_level29_start")
	_check(level._stoplights.size() == level.STOPLIGHTS.size(), "level 29: stoplights missing")
	var sl: Dictionary = level._stoplights[0]
	var mid := (float(sl.x0) + float(sl.x1)) / 2.0
	_check(float(sl.green) >= 3.0, "level 29: the teaching crossing needs a long green")
	# green: safe on the crossing
	sl.t = 0.0
	_place(player, Vector2(mid, level.GY - 5))
	player.invuln = 0.0
	var h0: int = player.hearts
	await _wait(0.4)
	_check(player.hearts == h0 and level.stop_state(sl) == "green", "level 29: green light hurt")
	# amber warning length
	sl.t = float(sl.green) - 0.05
	await _wait(0.1)
	_check(level.stop_state(sl) == "amber" and level.STOP_AMBER >= 0.9, "level 29: no amber warning")
	await _shot("100_level29_amber")
	# red: the stream hits Naghi on the road and knocks him back toward where he came from
	sl.t = float(sl.green) + level.STOP_AMBER + 0.05
	_place(player, Vector2(mid, level.GY - 5))
	player.invuln = 0.0
	await _wait(0.15)
	_check(player.hearts == h0 - 1, "level 29: red light did not hurt")
	await _shot("101_level29_red")
	player.hearts = 3
	level.hud.set_hearts(3)
	_place(player, Vector2(500, level.GY - 5))
	await _wait(1.8)
	# footbridge over a short-green crossing: safe in red
	var sb: Dictionary = level._stoplights[3]
	sb.t = float(sb.green) + level.STOP_AMBER + 0.05
	_place(player, Vector2(9500, 360 - 5))
	player.invuln = 0.0
	h0 = player.hearts
	await _wait(0.5)
	_check(player.hearts == h0 and player.is_on_floor(), "level 29: footbridge not safe in red")
	# every crossing has an amber + a footbridge or a long enough green to walk 300 px (run 390 px/s)
	for k in level._stoplights.size():
		var d: Dictionary = level._stoplights[k]
		var bridged := false
		for pl in level.PLATFORMS:
			if absf(float(pl[0]) - (float(d.x0) + float(d.x1)) / 2.0) < 60.0 and float(pl[1]) < level.GY - level.STOP_SAFE_H:
				bridged = true
		_check(bridged or float(d.green) >= 2.4, "level 29: crossing %d has no footbridge and a short green" % k)
	# the truck: parked and hidden before its trigger, harmless
	var tr: Dictionary = level._chasers[0]
	_check(tr.state == "parked" and not tr.node.visible, "level 29: truck not parked/hidden")
	_place(player, Vector2(float(tr.trigger) - 300.0, level.GY - 5))
	await _wait(0.5)
	_check(tr.state == "parked", "level 29: truck started before its trigger")
	_place(player, Vector2(float(tr.trigger) + 50.0, level.GY - 5))
	await _wait(0.2)
	_check(tr.state == "chase" and tr.node.visible, "level 29: truck did not start chasing")
	var tx: float = tr.node.global_position.x
	await _wait(0.5)
	_check(tr.node.global_position.x > tx + 100.0, "level 29: truck does not move")
	await _shot("102_level29_truck")
	# it bumps Naghi when it reaches him (the footbridge test above drank the tea: no power now)
	player.powered = 0.0
	player.invuln = 0.0
	h0 = player.hearts
	tr.node.global_position.x = player.global_position.x - 30.0
	await _wait(0.1)
	_check(player.hearts == h0 - 1, "level 29: truck did not hit")
	player.hearts = 3
	level.hud.set_hearts(3)
	# past its stop line it parks for good
	_place(player, Vector2(float(tr.stop) + 350.0, level.GY - 5))
	await _wait(0.3)
	var sx: float = tr.node.global_position.x
	await _wait(0.5)
	_check(tr.state == "done" and absf(tr.node.global_position.x - sx) < 1.0, "level 29: truck did not stop")
	_check(level.SOUVENIR.size() == 4, "level 29: souvenir missing")
	player.invuln = 0.0
	await _finish_level(level, player, 29)
	await _shot("103_level29_victory")


## v0.11 level 30 "بورسا و اولوداغ" (Turkey, 3rd): cable-car cabins carry Naghi between their stations
## (flat, climbing to a cliff, down from the pylon island), every station is flush with its floor,
## gulls, souvenir; slotted after level 12.
func _level30_checks() -> void:
	_check(Game.pos_of(30) == 14 and Game.next_id(12) == 30, "level 30 not slotted after level 12")
	var level = await _load_level(30)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("104_level30_start")
	var gs: Array = get_tree().get_nodes_in_group("gondolas")
	_check(gs.size() == level.GONDOLAS.size(), "level 30: cabins missing")
	# every station floor is flush with ground or a wall top / platform under it
	for g in level.GONDOLAS:
		for st in [[g[0], g[1]], [g[2], g[3]]]:
			var ok := absf(float(st[1]) - level.GY) < 1.0
			for w in level.STONE_WALLS:
				if absf(float(st[1]) - float(w[2])) < 1.0 and absf(float(st[0]) - float(w[0])) < 130.0 or absf(float(st[1]) - float(w[2])) < 1.0 and absf(float(st[0]) - float(w[1])) < 130.0:
					ok = true
			for pl in level.PLATFORMS:
				if absf(float(st[1]) - float(pl[1])) < 1.0 and absf(float(st[0]) - float(pl[0])) < 230.0:
					ok = true
			_check(ok, "level 30: cabin station at x=%d has no floor beside it" % int(st[0]))
	# ride the cliff cabin: stand in it at the bottom station and get carried up to the cliff
	var g1: Node2D = gs[1]
	var t := 0.0
	while t < 12.0 and absf(g1.global_position.x - float(level.GONDOLAS[1][0])) > 4.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_place(player, g1.global_position + Vector2(0, -6))
	player.invuln = 5.0
	await _wait(0.2)
	_check(player.is_on_floor(), "level 30: cannot stand in the cabin")
	var top: float = float(level.GONDOLAS[1][3])
	t = 0.0
	while t < 6.0 and player.global_position.y > top + 8.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _shot("105_level30_cabin")
	_check(player.global_position.y <= top + 8.0 and player.global_position.x > 6500.0, "level 30: the cabin did not carry Naghi up (y=%d)" % int(player.global_position.y))
	Input.action_press("move_right")
	await _wait(0.8)
	Input.action_release("move_right")
	_check(player.is_on_floor() and player.global_position.x > 6800.0 and player.global_position.y < 340.0, "level 30: could not step out onto the cliff")
	_check(level.SOUVENIR.size() == 4 and level.GULLS.size() >= 2, "level 30: souvenir / gulls missing")
	player.invuln = 0.0
	await _finish_level(level, player, 30)
	await _shot("106_level30_victory")


## v0.11 level 31 "پاموکاله" (Turkey, 4th): slides push Naghi downhill with almost no grip (he cannot
## stand still on one), every slide is walkable (< 45 deg) and meets the ground at its foot; souvenir.
func _level31_checks() -> void:
	_check(Game.pos_of(31) == 15 and Game.next_id(30) == 31, "level 31 not slotted after level 30")
	var level = await _load_level(31)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("107_level31_start")
	for sd in level.SLIDES:
		var ang := rad_to_deg(atan2(float(sd[3]) - float(sd[1]), float(sd[2]) - float(sd[0])))
		_check(ang > 10.0 and ang < 42.0, "level 31: slide at %d has a bad angle (%.0f)" % [int(sd[0]), ang])
		_check(absf(float(sd[3]) - level.GY) < 1.0, "level 31: slide at %d does not end on the ground" % int(sd[0]))
	# stand still on the first slide: the water carries Naghi down
	var s0: Array = level.SLIDES[0]
	var x0: float = lerpf(float(s0[0]), float(s0[2]), 0.25)
	_place(player, Vector2(x0, level.slide_top(s0, x0) - 6))
	player.invuln = 5.0
	await _wait(0.3)
	_check(player.grip < 0.5 and player.wind > 400.0, "level 31: no slide grip / push (%.2f, %.0f)" % [player.grip, player.wind])
	await _wait(0.6)
	await _shot("108_level31_slide")
	_check(player.global_position.x > x0 + 150.0, "level 31: Naghi did not slide down (%d)" % int(player.global_position.x - x0))
	# holding LEFT on a slide still loses ground
	var x1: float = lerpf(float(s0[0]), float(s0[2]), 0.3)
	_place(player, Vector2(x1, level.slide_top(s0, x1) - 6))
	Input.action_press("move_left")
	await _wait(0.8)
	Input.action_release("move_left")
	_check(player.global_position.x > x1 - 20.0, "level 31: walked up a wet slide")
	_check(level.SOUVENIR.size() == 4, "level 31: souvenir missing")
	player.invuln = 0.0
	await _finish_level(level, player, 31)
	await _shot("109_level31_victory")


## v0.11 level 32 "قلعهٔ حصن" (Syria, 3rd): earthquake walls are solid when up, rumble >= 0.9 s before
## they drop (screen shake), drop Naghi when down, and come back; a fall from the rampart walk lands
## in the courtyard (ground under it); souvenir; slotted after level 14.
func _level32_checks() -> void:
	_check(Game.pos_of(32) == 18 and Game.next_id(14) == 32, "level 32 not slotted after level 14")
	var level = await _load_level(32)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("110_level32_start")
	_check(level._quakes.size() == level.QUAKE_WALLS.size(), "level 32: quake walls missing")
	var q: Dictionary = level._quakes[0]
	q.t = 0.0
	await _wait(0.1)
	var mid := (float(q.x0) + float(q.x1)) / 2.0
	_place(player, Vector2(mid, float(q.top) - 6))
	player.invuln = 5.0
	await _wait(0.3)
	_check(player.is_on_floor() and level.quake_state(q) == "up", "level 32: cannot stand on a cracked bridge")
	q.t = float(q.period) - level.QUAKE_DOWN - level.QUAKE_WARN + 0.02
	await _wait(0.1)
	_check(level.quake_state(q) == "warn" and level.QUAKE_WARN >= 0.9, "level 32: no rumble warning")
	await _shot("111_level32_rumble")
	await _wait(1.2)
	_check(level.quake_state(q) == "down", "level 32: bridge did not drop")
	await _wait(0.3)
	_check(player.global_position.y > float(q.top) + 40.0 or absf(player.global_position.x - mid) > 100.0, "level 32: Naghi did not fall with the bridge")   # or already respawned from the pit
	await _wait(2.6)
	_check(level.quake_state(q) == "up" and not q.cs.disabled, "level 32: bridge did not come back")
	# every rampart walk (top above ground) has ground under it, so a fall is not a pit
	for w in level.QUAKE_WALLS:
		if float(w[2]) < level.GY - 10.0:
			var under := false
			for seg in level.GROUND:
				if float(seg[0]) <= float(w[0]) and float(seg[1]) >= float(w[1]):
					under = true
			_check(under, "level 32: rampart walk at %d has no courtyard under it" % int(w[0]))
	_check(level.SOUVENIR.size() == 4, "level 32: souvenir missing")
	player.invuln = 0.0
	await _finish_level(level, player, 32)
	await _shot("112_level32_victory")


## v0.11 level 33 "نواعیر حماه" (Syria, 4th): water-wheel buckets stay level and carry Naghi up, over
## the top and down; stepping off on the far bank works; a bucket that dips into the river dunks him
## (one heart, back to the checkpoint); the bank wheel never dips (ground under it); every river wheel's
## buckets reach both banks; souvenir, two secrets + a cistern well, the Hama background; slotted after 32.
func _level33_checks() -> void:
	_check(Game.pos_of(33) == 19 and Game.next_id(32) == 33, "level 33 not slotted after level 32")
	var level = await _load_level(33)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("113_level33_start")
	_check(level._wheels.size() == level.WHEELS.size() and get_tree().get_nodes_in_group("wheel_buckets").size() == 6 * level.WHEELS.size(), "level 33: wheels / buckets missing")
	var bg: Texture2D = level.BgTex.load_tex(level.FAR_BG)
	_check(bg != null and bg.get_width() == 1787 and bg.get_height() == 860, "level 33: background is not 1787x860")
	_check(level.SOUVENIR.size() == 4 and level.find_child("Souvenir", true, false) != null, "level 33: souvenir missing")
	_check(level.SECRETS.size() - level.ext_secrets == 2 and level.PIPES.size() == 1 and level.PIPE_STYLE == "well", "level 33: two secrets + the cistern well expected")
	# geometry: a wheel over ground never dips below the bank; a river wheel's buckets reach both banks
	for wd in level.WHEELS:
		var cx := float(wd[0])
		var cy := float(wd[1])
		var r := float(wd[2])
		if level._over_ground(cx):
			_check(cy + r < level.GY - 40.0, "level 33: bank wheel at %d dips into the ground" % int(cx))
		else:
			var gap := _wide_gap_near(level, cx)
			_check(not gap.is_empty() and gap[0] >= cx - r - level.WHEEL_BUCKET_W / 2.0 - 5.0 and gap[1] <= cx + r + level.WHEEL_BUCKET_W / 2.0 + 5.0, "level 33: wheel at %d does not reach both banks" % int(cx))
			_check(absf(cy - level.GY) < 60.0, "level 33: river wheel at %d: its side buckets are not at bank height" % int(cx))
	# v0.11.1: a river crossing (wait on the bank for the next bucket + ride it from the near bank over
	# the top to the step-off mark) takes at most ~7 s; the lip marks ride (green) / step off (orange)
	for wv in level._wheels:
		if not wv.river:
			continue
		var worst: float = float(wv.period) / float(wv.n) + (level.WHEEL_OFF_ANGLE - PI) / TAU * float(wv.period)
		print("LEVEL33 wheel ", int(wv.cx), " turn ", wv.period, " s, worst wait+ride ", snappedf(worst, 0.01), " s")
		_check(worst <= 7.0, "level 33: wheel at %d: waiting + riding takes %.1f s" % [int(wv.cx), worst])
	var wm: Dictionary = level._wheels[1]
	var marks := {}
	for step in 40:
		wm.t = float(wm.period) * step / 40.0
		level._place_wheel(wm)
		for kk in wm.n:
			var mk: String = level.wheel_bucket_mark(wm, kk)
			var col: Color = (wm.buckets[kk].get_node("Lip") as Line2D).default_color
			var ang: float = level.wheel_bucket_angle(wm, kk)
			var by: float = level.wheel_bucket_pos(wm, kk).y
			marks[mk] = true
			if mk == "ride":
				_check(col == level.WHEEL_RIDE_COLOR and by <= level.GY + level.WHEEL_DUNK + 0.5, "level 33: a ride-marked bucket is not green or is under water (angle %.2f)" % ang)
			elif mk == "off":
				_check(col.r > 0.9 and col.g < 0.85 and by <= level.GY + level.WHEEL_DUNK + 0.5 and level.wheel_bucket_pos(wm, kk).x > float(wm.cx), "level 33: step-off mark wrong (angle %.2f, lip %s, y %d, x %d)" % [ang, str(col), int(by), int(level.wheel_bucket_pos(wm, kk).x)])
			else:
				_check(by >= level.GY + level.WHEEL_DUNK - 0.5, "level 33: a bucket out of the water has no mark (angle %.2f)" % ang)
	_check(marks.size() == 3, "level 33: wheel marks seen: %s" % str(marks.keys()))
	# ride: stand in a bucket of the first river wheel as it climbs out of the water
	var w: Dictionary = level._wheels[1]
	var k := 3   # bucket 3 starts at the left (angle PI)
	w.t = float(w.period) * 0.04   # a little above the left: climbing
	level._place_wheel(w)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var b: Node2D = w.buckets[k]
	_place(player, b.global_position + Vector2(0, -6))
	player.invuln = 5.0
	await _wait(0.25)
	_check(level.bucket_under_player() == b, "level 33: cannot stand in a bucket")
	var y0 := player.global_position.y
	await _wait(1.2)
	_check(level.bucket_under_player() == b and player.global_position.y < y0 - 100.0, "level 33: the bucket did not carry Naghi up (%d)" % int(y0 - player.global_position.y))
	_check(absf(b.rotation) < 0.001, "level 33: bucket tilted")
	await _shot("114_level33_wheel_ride")
	# over the top and down the right side: the bucket stays level and keeps him; step off on the far bank
	var t := 0.0
	while t < 8.0 and level.wheel_bucket_angle(w, k) < TAU - 0.45 and level.wheel_bucket_angle(w, k) > 1.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		player.invuln = 5.0
	_check(level.bucket_under_player() == b and player.global_position.x > float(w.cx) + 100.0, "level 33: fell out of the bucket over the top")
	var gap1: float = _wide_gap_near(level, float(w.cx))[1]
	Input.action_press("move_right")
	await _wait(0.8)
	Input.action_release("move_right")
	_check(player.is_on_floor() and player.global_position.x > gap1 and player.global_position.y <= level.GY + 2.0, "level 33: could not step off onto the far bank (x=%d)" % int(player.global_position.x))
	# stay in: the bucket goes into the river = a dunk (one heart, back to the checkpoint)
	player.spawn_point = Vector2(float(level.CHECKPOINTS[0]), level.GY - 5)
	w.t = float(w.period) * (fposmod(TAU - 0.15 - TAU * k / 6.0, TAU) / TAU)
	level._place_wheel(w)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_place(player, b.global_position + Vector2(0, -6))
	player.invuln = 0.0
	var h0: int = player.hearts
	var d0: int = level.wheel_dunks
	t = 0.0
	while t < 3.0 and level.wheel_dunks == d0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_check(level.wheel_dunks == d0 + 1 and player.hearts == h0 - 1, "level 33: riding into the river did not dunk Naghi")
	_check(absf(player.global_position.x - float(level.CHECKPOINTS[0])) < 40.0, "level 33: dunk did not send Naghi back to the checkpoint")
	# the bank wheel: a rider can go all the way round and never gets dunked
	var w0: Dictionary = level._wheels[0]
	w0.t = 0.0
	level._place_wheel(w0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var b0: Node2D = w0.buckets[1]   # near the bottom
	_place(player, b0.global_position + Vector2(0, -6))
	player.invuln = 5.0
	d0 = level.wheel_dunks
	await _wait(2.0)
	_check(level.wheel_dunks == d0, "level 33: dunked on the bank wheel")
	# the tall wheel lifts Naghi onto the aqueduct (souvenir ledge): step off its upper right side
	var w5: Dictionary = level._wheels[5]
	w5.t = float(w5.period) * ((TAU - 0.6) / TAU)
	level._place_wheel(w5)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_place(player, w5.buckets[0].global_position + Vector2(0, -6))
	await _wait(0.15)
	Input.action_press("move_right")
	await _wait(0.5)
	Input.action_release("move_right")
	await _wait(0.4)
	var ledge: float = float(level.PLATFORMS[0][1])
	_check(player.is_on_floor() and absf(player.global_position.y - ledge) < 4.0, "level 33: could not step from the tall wheel onto the aqueduct (y=%d)" % int(player.global_position.y))
	await _shot("115_level33_aqueduct")
	player.invuln = 0.0
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 33)
	await _shot("116_level33_victory")


## v0.11 level 34 "جزر و مد قشم": the TIDE. Each bay's surface holds high, ebbs, holds low (the last
## TIDE_WARN s flash the foam line = "turning"), floods; sandbars are dry at low water and under water
## at high water; rafts rest on their bar at low water and lift Naghi to the ledges at high water;
## the flood carries a swimmer up; the arch bay floods to its roof; the tutorial lagoon is harmless.
func _set_tide(level: Node, td: Dictionary, f: float) -> void:
	level.tide_clock = f * float(td.period) - float(td.phase)
	level._place_tides()


func _level34_checks() -> void:
	_check(Game.pos_of(34) == 30 and Game.next_id(24) == 34, "level 34 not slotted after level 24")
	var level = await _load_level(34)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("117_level34_start")
	var bg: Texture2D = level.BgTex.load_tex(level.FAR_BG)
	_check(bg != null and bg.get_width() == 1787 and bg.get_height() == 860, "level 34: background is not 1787x860")
	_check(level.SOUVENIR.size() == 4 and level.find_child("Souvenir", true, false) != null, "level 34: souvenir missing")
	_check(level.SECRETS.size() - level.ext_secrets == 2 and level.PIPES.size() == 1 and level.PIPE_STYLE == "lenj", "level 34: two secrets + the lenj hatch expected")
	_check(level._tides.size() == level.TIDES.size() and level._tides.size() >= 3, "level 34: tides missing")
	_check(get_tree().get_nodes_in_group("rafts").size() == level.FLOATS.size(), "level 34: rafts missing")
	# geometry: every tide is a whole SEA bay, stays in it, and its bars are dry at low / wet at high water
	for td in level._tides:
		var whole := false
		for z in level.SEA:
			whole = whole or (absf(float(z[0]) - float(td.x0)) < 1.0 and absf(float(z[1]) - float(td.x1)) < 1.0)
		_check(whole, "level 34: tide at %d is not a whole sea bay" % int(td.x0))
		_check(float(td.high) >= level.SEA_SURFACE and float(td.low) <= level.SEA_BED - 120.0, "level 34: tide at %d leaves its bay" % int(td.x0))
		var last_top := 2000.0
		for sb in level.SANDBARS:
			if float(sb[0]) >= float(td.x0) and float(sb[1]) <= float(td.x1):
				_check(float(sb[2]) < float(td.low) - 40.0 and float(sb[2]) > float(td.high) + 100.0, "level 34: sandbar at %d not dry at low / under at high water" % int(sb[0]))
				if absf(float(sb[1]) - float(td.x1)) < 1.0:
					last_top = float(sb[2])
		_check(last_top <= level.GY + 220.0, "level 34: no step up to the quay at the end of bay %d" % int(td.x0))
	# the tide cycle: high water -> ebb -> low water -> turning (TIDE_WARN s) -> flood, between the two levels
	var td0: Dictionary = level._tides[0]
	var states: Array = []
	var ymin := 99999.0
	var ymax := -99999.0
	var turning_s := 0.0
	for k in 400:
		_set_tide(level, td0, k / 400.0)
		var st: String = level.tide_state(td0)
		if states.is_empty() or states[-1] != st:
			states.append(st)
		if st == "turning":
			turning_s += float(td0.period) / 400.0
		ymin = minf(ymin, float(td0.y))
		ymax = maxf(ymax, float(td0.y))
	print("LEVEL34 tide states=", states, " y ", int(ymin), "..", int(ymax), " turning ", snappedf(turning_s, 0.01), " s")
	_check(states == ["high", "falling", "low", "turning", "rising"], "level 34: tide states out of order %s" % str(states))
	_check(absf(ymin - float(td0.high)) < 1.0 and absf(ymax - float(td0.low)) < 1.0, "level 34: tide does not span high..low water")
	_check(absf(turning_s - level.TIDE_WARN) < 0.2, "level 34: turning warning lasts %.2f s" % turning_s)
	# the tide runs by itself in time: over half a period the surface moves
	_set_tide(level, td0, 0.25)
	var ya: float = level.sea_surface_at(3000.0)
	await _wait(float(td0.period) * 0.25)
	_check(level.sea_surface_at(3000.0) > ya + 200.0, "level 34: the tide did not fall by itself (%d -> %d)" % [int(ya), int(level.sea_surface_at(3000.0))])
	# the water, the surface line and the foam follow it; the foam warns while turning
	_set_tide(level, td0, 0.55)
	var sz: Dictionary = level._seas[0]
	_check(absf(sz.water.polygon[0].y - float(td0.low)) < 1.0 and absf(level.sea_surface_at(3000.0) - float(td0.low)) < 1.0, "level 34: the water did not go down with the tide")
	_check(not sz.foam.emitting, "level 34: foam warning at plain low water")
	_set_tide(level, td0, 0.79)
	_check(td0.state == "turning" and sz.foam.emitting and sz.line.width > 10.0, "level 34: no foam warning before the flood")
	# low water: a sandbar is dry ground
	_set_tide(level, td0, 0.5)
	_place(player, Vector2(2900, 890))
	player.invuln = 5.0
	level.air = level.AIR_MAX
	await _wait(0.5)
	_check(player.is_on_floor() and not player.swimming and absf(player.global_position.y - 900.0) < 4.0, "level 34: cannot stand on a sandbar at low water (y=%d)" % int(player.global_position.y))
	_check(level.air >= level.AIR_MAX - 0.01, "level 34: air drains on a dry sandbar")
	await _shot("118_level34_low_water")
	# high water: the same sandbar is under water (swimming, air drains)
	_set_tide(level, td0, 0.1)
	_place(player, Vector2(2900, 890))
	level.air = level.AIR_MAX
	await _wait(1.0)
	_check(player.swimming and level.air < level.AIR_MAX - 0.5, "level 34: sandbar not under water at high water")
	await _shot("119_level34_high_water")
	# the tutorial lagoon hurts nothing
	var safe := true
	for j in level.JELLIES:
		safe = safe and not (float(j[0]) > td0.x0 - 100.0 and float(j[0]) < td0.x1 + 100.0)
	for u in level.URCHINS:
		safe = safe and not (float(u) > td0.x0 - 100.0 and float(u) < td0.x1 + 100.0)
	for c in level.CURRENTS:
		safe = safe and not (float(c[0]) < td0.x1 and float(c[1]) > td0.x0)
	_check(safe, "level 34: the tutorial lagoon has hazards")
	# out of the lagoon at low water: from the step bar jump up onto the far quay
	_set_tide(level, td0, 0.5)
	_place(player, Vector2(3940, 780))
	await _wait(0.2)
	Input.action_press("move_right")
	await _tap_action("jump", 0.3)
	await _wait(0.8)
	Input.action_release("move_right")
	_check(player.is_on_floor() and player.global_position.x > td0.x1 and player.global_position.y <= level.GY + 2.0, "level 34: cannot climb from the step bar onto the quay (x=%d y=%d)" % [int(player.global_position.x), int(player.global_position.y)])
	# the raft: resting on its bar at low water, lifted by the flood with Naghi on it, then up to the ledge
	var raft: Node2D = get_tree().get_nodes_in_group("rafts")[0]
	_set_tide(level, td0, 0.74)
	await get_tree().physics_frame
	_check(absf(raft.global_position.y - float(level.FLOATS[0][1])) < 1.0, "level 34: raft not resting on its bar at low water (y=%d)" % int(raft.global_position.y))
	_place(player, raft.global_position + Vector2(0, -8))
	var y0: float = player.global_position.y
	var t := 0.0
	while t < 6.0 and td0.state != "high":
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _wait(0.3)
	print("LEVEL34 raft lift ", int(y0), " -> ", int(player.global_position.y), " raft ", int(raft.global_position.y))
	_check(player.is_on_floor() and player.global_position.y < float(td0.high) - 5.0 and absf(player.global_position.y - raft.global_position.y) < 6.0, "level 34: the flood did not lift the raft with Naghi (y=%d)" % int(player.global_position.y))
	var ledge := float(level.PLATFORMS[0][1])
	Input.action_press("jump")
	await _wait(0.45)
	Input.action_release("jump")
	await _wait(0.8)
	_check(player.is_on_floor() and absf(player.global_position.y - ledge) < 4.0, "level 34: could not jump from the raft onto the ledge (y=%d)" % int(player.global_position.y))
	await _shot("120_level34_raft_ledge")
	# the flood carries a passive swimmer up: compare with the same swimmer at slack high water
	_set_tide(level, td0, 0.1)
	_place(player, Vector2(3150, float(td0.y) + 140.0))
	await _wait(0.4)
	var still: float = player.global_position.y - (float(td0.y) + 140.0)
	_set_tide(level, td0, 0.88)
	var s0: float = float(td0.y) + 140.0
	_place(player, Vector2(3150, s0))
	var l0: int = level.tide_lifts
	await _wait(0.4)
	var flood: float = player.global_position.y - s0
	print("LEVEL34 swimmer dy still=", int(still), " flood=", int(flood))
	_check(level.tide_lifts > l0 and flood < still - 25.0, "level 34: the flood did not carry the swimmer up")
	# the arch bay: at high water the arch is flooded to its roof (air drains, no surface to reach) ...
	var td1: Dictionary = level.tide_of(7000.0)
	var arch: Array = level.HANG_WALLS[0]
	_check(float(td1.high) < float(arch[3]) - 40.0, "level 34: the arch roof is not under water at high water")
	_set_tide(level, td1, 0.1)
	_place(player, Vector2(7000, 940))
	level.air = level.AIR_MAX
	for k in 6:
		await _tap_action("jump", 0.05)
		await _wait(0.1)
	_check(player.swimming and player.global_position.y > float(arch[3]) and level.air < level.AIR_MAX - 0.4, "level 34: flooded arch has air (y=%d)" % int(player.global_position.y))
	# ... and at low water it is a dry walk with head room
	_set_tide(level, td1, 0.5)
	_place(player, Vector2(7000, 940))
	await _wait(0.4)
	_check(player.is_on_floor() and not player.swimming and level.tide_floor_y(7000.0) - float(arch[3]) >= 200.0, "level 34: the arch is not a dry walk at low water")
	await _shot("121_level34_arch_low")
	level.air = level.AIR_MAX
	# the twist bay: a raft to the high road, jellies, urchins on the bars, a surface current
	var td2: Dictionary = level.tide_of(10500.0)
	var n_j := 0
	for j in level.JELLIES:
		if float(j[0]) > float(td2.x0) and float(j[0]) < float(td2.x1):
			n_j += 1
	_check(n_j >= 3 and level.CURRENTS.size() >= 1, "level 34: twist bay has no jellies / current")
	var ur_on_bar := 0
	for u in get_tree().get_nodes_in_group("urchins"):
		if float(u.get_meta("base")) < level.SEA_BED - 100.0:
			ur_on_bar += 1
	_check(ur_on_bar >= 2, "level 34: urchins are not on the sandbars")
	# the surface current pushes swimmers at high water but not walkers on a dry bar at low water
	_set_tide(level, td2, 0.5)
	_place(player, Vector2(10000, 875))
	await _wait(0.3)
	var xb: float = player.global_position.x
	await _wait(0.6)
	_check(player.is_on_floor() and absf(player.global_position.x - xb) < 5.0, "level 34: the current pushes a walker on a dry bar")
	# souvenir
	await _wait(1.8)
	var sv: Node2D = level.find_child("Souvenir", true, false)
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 60))
		await _wait(0.3)
		_check(level.souvenir_got and Game.souvenirs.has(34), "souvenir 34 not collected")
	player.invuln = 0.0
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 34)
	await _shot("122_level34_victory")


## v0.12 level 40 "سی‌وسه‌پل" (world 10, Isfahan): the river rises and falls (TIDES as a river) and the
## brick BRIDGE: at low water the bed under its arches is a dry road with head room; at high water the
## arches are flooded to their roof, the gallery gaps between the spans give air, and a swimmer leaps
## out of the water onto the deck top (a high road). The first reach is harmless.
func _level40_checks() -> void:
	_check(Game.pos_of(40) == 40 and Game.next_id(39) == 40, "level 40 not slotted after level 39")
	var level = await _load_level(40)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("160_level40_start")
	_new_level_basics(level, 40, "well")
	_walls_jumpable(level, 40)
	_check(level._tides.size() - level.ext_added.get("TIDES", 0) == 4 and level.SEA.size() - level.ext_added.get("SEA", 0) == 4, "level 40: four river reaches expected")
	_check(get_tree().get_nodes_in_group("rafts").size() == level.FLOATS.size(), "level 40: rafts missing")
	for td in level._tides:
		for sb in level.SANDBARS:
			if float(sb[0]) >= float(td.x0) and float(sb[1]) <= float(td.x1):
				_check(float(sb[2]) < float(td.low) - 40.0 and float(sb[2]) > float(td.high) + 100.0, "level 40: bar at %d not dry at low / under at high water" % int(sb[0]))
	# the first reach hurts nothing
	var td0: Dictionary = level._tides[0]
	for c in level.CURRENTS + level.CROWS:
		_check(not (float(c[0]) < float(td0.x1) + 100.0 and float(c[0]) > float(td0.x0) - 100.0), "level 40: the teaching reach has a hazard")
	# low water: a bar is dry ground; high water: the same bar is under water
	_set_tide(level, td0, 0.5)
	_place(player, Vector2(2800, 890))
	player.invuln = 5.0
	await _wait(0.5)
	_check(player.is_on_floor() and not player.swimming, "level 40: cannot stand on a bar at low water")
	_set_tide(level, td0, 0.1)
	_place(player, Vector2(2800, 890))
	level.air = level.AIR_MAX
	await _wait(1.0)
	_check(player.swimming, "level 40: bar not under water at high water")
	# the bridge reach
	var td1: Dictionary = level.tide_of(6700.0)
	_check(level.HANG_WALLS.size() >= 3, "level 40: bridge spans missing")
	var hw0: Array = level.HANG_WALLS[0]
	_check(float(td1.high) < float(hw0[3]) - 40.0, "level 40: the arches are not flooded at high water")
	for k in level.HANG_WALLS.size() - 1:
		var gap: float = float(level.HANG_WALLS[k + 1][0]) - float(level.HANG_WALLS[k][1])
		_check(gap >= 80.0 and gap <= 140.0, "level 40: gallery gap %d px" % int(gap))
	# low water: run the dry bed under the arches, head room >= 200
	_set_tide(level, td1, 0.5)
	_place(player, Vector2(6000, 940))
	await _wait(0.4)
	_check(player.is_on_floor() and not player.swimming and level.tide_floor_y(6300.0) - float(hw0[3]) >= 200.0, "level 40: no dry walk under the arches at low water")
	Input.action_press("move_right")
	var tw := 0.0
	while tw < 5.0 and player.global_position.x < float(level.HANG_WALLS[-1][1]) + 30.0:
		await get_tree().physics_frame
		tw += get_physics_process_delta_time()
	Input.action_release("move_right")
	print("LEVEL40 under the arches -> x=", int(player.global_position.x), " in ", snappedf(tw, 0.1), " s")
	_check(player.global_position.x > float(level.HANG_WALLS[-1][1]) and not player.swimming, "level 40: could not run under the bridge at low water (x=%d)" % int(player.global_position.x))
	await _shot("161_level40_under_bridge")
	# high water: under a span there is no air, at a gallery gap there is
	_set_tide(level, td1, 0.1)
	await get_tree().physics_frame
	var gap_x: float = (float(hw0[1]) + float(level.HANG_WALLS[1][0])) / 2.0
	_place(player, Vector2(gap_x, float(td1.y) + 30.0))
	level.air = 3.0
	for k in 8:
		await _tap_action("jump", 0.05)
		await _wait(0.1)
	_check(level.air > 3.0, "level 40: no air at the gallery gap (%.1f)" % level.air)
	# leap out of the water onto the deck top from just left of the bridge
	_set_tide(level, td1, 0.05)
	await get_tree().physics_frame
	_place(player, Vector2(float(hw0[0]) - 70.0, float(td1.y) + 15.0))
	level.air = level.AIR_MAX
	var on_deck := false
	var tl := 0.0
	var tap := 0.0
	var top_y := 9999.0
	while tl < 3.0 and not on_deck:
		await get_tree().physics_frame
		var dtl := get_physics_process_delta_time()
		tl += dtl
		tap -= dtl
		if tap <= 0.0:
			Input.action_press("jump")
			tap = 0.3
		elif tap < 0.1:
			Input.action_release("jump")
		top_y = minf(top_y, player.global_position.y)
		if player.global_position.y < float(hw0[2]) - 10.0:
			Input.action_press("move_right")   # up over the deck edge: step onto it
		player.invuln = 5.0
		level.air = level.AIR_MAX
		on_deck = player.is_on_floor() and absf(player.global_position.y - float(hw0[2])) < 4.0
	Input.action_release("jump")
	Input.action_release("move_right")
	print("LEVEL40 leap apex y=", int(top_y))
	print("LEVEL40 leap onto the deck: ", on_deck, " at ", player.global_position)
	_check(on_deck, "level 40: cannot leap out of the high water onto the bridge deck")
	await _shot("162_level40_on_bridge")
	# the current reach pushes swimmers at high water
	_check(level.CURRENTS.size() - level.ext_added.get("CURRENTS", 0) == 1 and level.CROWS.size() >= 2, "level 40: twist reach has no current / crows")
	# souvenir
	var sv: Node2D = level.find_child("Souvenir", true, false)
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 60))
		await _wait(0.3)
		_check(level.souvenir_got and Game.souvenirs.has(40), "souvenir 40 not collected")
	player.invuln = 0.0
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 40)
	await _shot("163_level40_victory")


## v0.12 level 41 "موتور کنار زاینده‌رود": the MOTORBIKE. Right = throttle to BIKE_FAST, no input = it
## rolls on at BIKE_CRUISE, left = brake to a stop, never backwards; a fast jump clears a wide gap a
## run-up jump cannot; a ramp launches a fast bike far higher than a jump, a slow one rolls off; a ramp
## at a pit edge clears the river, one before the crate stack clears it.
func _bike_ride(player: CharacterBody2D, from: Vector2, until_x: float, max_t := 4.0, hold := "move_right") -> float:
	_place(player, from)
	player.velocity = Vector2(player.BIKE_FAST if hold == "move_right" else 0.0, 0)
	var top := 9999.0
	var t := 0.0
	if hold != "":
		Input.action_press(hold)
	while t < max_t and player.global_position.x < until_x:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		player.invuln = 5.0
		top = minf(top, player.global_position.y)
	if hold != "":
		Input.action_release(hold)
	return top


func _level41_checks() -> void:
	_check(Game.pos_of(41) == 41 and Game.next_id(40) == 41, "level 41 not slotted after level 40")
	var level = await _load_level(41)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("164_level41_start")
	_new_level_basics(level, 41, "well")
	_walls_jumpable(level, 41)
	_check(player.bike and not player.auto_run and player.mount != null and player.mount.visible, "level 41: not riding the motorbike")
	_check(get_tree().get_nodes_in_group("ramps").size() == level.RAMPS.size() and level.RAMPS.size() >= 4, "level 41: ramps missing")
	# throttle / cruise / brake on the flat start
	_place(player, Vector2(300, level.GY - 5))
	Input.action_press("move_right")
	await _wait(1.2)
	var v_fast: float = player.velocity.x
	Input.action_release("move_right")
	_place(player, Vector2(300, level.GY - 5))
	await _wait(1.0)
	var v_cruise: float = player.velocity.x
	Input.action_press("move_left")
	await _wait(0.6)
	var v_brake: float = player.velocity.x
	await _wait(0.6)
	Input.action_release("move_left")
	print("LEVEL41 bike fast=", int(v_fast), " cruise=", int(v_cruise), " brake=", int(v_brake), " x=", int(player.global_position.x))
	_check(absf(v_fast - player.BIKE_FAST) < 5.0 and absf(v_cruise - player.BIKE_CRUISE) < 5.0 and v_brake >= 0.0 and v_brake < 20.0, "level 41: throttle / cruise / brake wrong")
	await _shot("165_level41_ride")
	# a fast jump clears the wide gap (420) that a run-up jump on foot (~324 px) cannot
	var g2: Array = [float(level.GROUND[1][1]), float(level.GROUND[2][0])]
	_check(g2[1] - g2[0] > 360.0 and g2[1] - g2[0] < 470.0, "level 41: the throttle gap is not wide")
	_place(player, Vector2(g2[0] - 500.0, level.GY - 5))
	player.velocity = Vector2(player.BIKE_FAST, 0)
	var h0: int = player.hearts
	Input.action_press("move_right")
	while player.global_position.x < g2[0] - 30.0:
		await get_tree().physics_frame
		player.invuln = 5.0
	await _tap_action("jump", 0.5)
	await _wait(0.5)
	Input.action_release("move_right")
	_check(player.global_position.x > g2[1] and player.global_position.y <= level.GY + 2.0, "level 41: a full-throttle jump did not clear the wide gap (x=%d)" % int(player.global_position.x))
	# the teaching ramp: fast = launched far higher than a jump; slow = no launch
	var r0: Array = level.RAMPS[0]
	var top_x: float = float(r0[0]) + float(r0[1])
	var l0: int = player.ramp_launches
	var apex: float = await _bike_ride(player, Vector2(float(r0[0]) - 400.0, level.GY - 5), top_x + 500.0)
	print("LEVEL41 ramp fast apex y=", int(apex), " launches ", player.ramp_launches - l0)
	_check(player.ramp_launches == l0 + 1 and apex < level.GY - 80.0 - 300.0, "level 41: a fast bike was not launched by the ramp (apex %d)" % int(apex))
	await _shot("166_level41_ramp")
	l0 = player.ramp_launches
	_place(player, Vector2(float(r0[0]) - 200.0, level.GY - 5))
	player.velocity = Vector2(player.BIKE_CRUISE, 0)
	var t := 0.0
	var apex2 := 9999.0
	while t < 3.0 and player.global_position.x < top_x + 300.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		apex2 = minf(apex2, player.global_position.y)
	_check(player.ramp_launches == l0 and apex2 > level.GY - 80.0 - 30.0, "level 41: a slow bike was launched (apex %d)" % int(apex2))
	# every ramp at a pit edge clears its gap at full throttle; the crate-stack ramp clears the stack
	for rp in level.RAMPS:
		var tx: float = float(rp[0]) + float(rp[1])
		var at_edge := false
		var far := tx + 700.0
		for k in level.GROUND.size() - 1:
			if absf(float(level.GROUND[k][1]) - tx) < 2.0:
				at_edge = true
				far = float(level.GROUND[k + 1][0]) + 60.0
		var stack := false
		for c in level.CRATES:
			if float(c[0]) > tx and float(c[0]) < tx + 450.0 and int(c[1]) >= 3:
				stack = true
				far = float(c[0]) + 160.0
		if not at_edge and not stack:
			continue
		h0 = player.hearts
		var fell := [false]
		var cb := func(_h): fell[0] = true
		player.hurt.connect(cb)
		var sx: float = float(rp[0]) - 450.0
		for seg in level.GROUND:
			if float(rp[0]) >= float(seg[0]) and float(rp[0]) <= float(seg[1]):
				sx = maxf(sx, float(seg[0]) + 30.0)
		await _bike_ride(player, Vector2(sx, level.GY - 5), far, 4.0)
		player.hurt.disconnect(cb)
		print("LEVEL41 ramp ", int(rp[0]), " edge=", at_edge, " stack=", stack, " -> x=", int(player.global_position.x), " fell=", fell[0])
		_check(not fell[0] and player.global_position.x >= far - 1.0, "level 41: the ramp at %d does not carry a fast bike over" % int(rp[0]))
	# v0.13 fix (owner's bug report): the bike in the secret cistern. It used to roll on by itself past
	# the exit well to the end wall and could never come back. Now it stops without throttle, and left
	# backs it up, so from behind the exit well Naghi reverses, hops onto the well and leaves.
	var ent: Dictionary = level._pipes[0]
	_place(player, Vector2(float(ent.x), float(ent.top) - 5.0))
	await _wait(0.2)
	level.enter_pipe(0)
	await _wait(0.9)
	_check(level.in_room == 0, "level 41: the bike did not go down the well")
	var ex: Dictionary = {}
	for pp in level._pipes:
		if pp.exit and int(pp.room) == 0:
			ex = pp
	var rx0: float = float(level._rooms_x[0])
	_place(player, Vector2(rx0 + 700.0, level.GY - 5))
	await _wait(0.8)
	var x_idle := player.global_position.x
	print("LEVEL41 room bike idle x ", int(rx0 + 700.0), " -> ", int(x_idle))
	_check(absf(x_idle - (rx0 + 700.0)) < 40.0, "level 41: the bike rolls on by itself in the secret room")
	# behind the exit well, against the end wall (where the owner got stuck)
	_place(player, Vector2(float(ex.x) + 110.0, level.GY - 5))
	await _wait(0.3)
	Input.action_press("move_left")
	var tt := 0.0
	while tt < 2.0 and player.global_position.x > float(ex.x) - 160.0:
		await get_tree().physics_frame
		tt += get_physics_process_delta_time()
		if tt > 0.3 and player.is_on_floor() and absf(player.velocity.x) < 30.0:   # backed into the well: hop over it
			Input.action_press("jump")
			await _wait(0.3)
			Input.action_release("jump")
	Input.action_release("move_left")
	print("LEVEL41 room bike reversed to x=", int(player.global_position.x), " exit x=", int(ex.x))
	_check(player.global_position.x < float(ex.x) - 100.0, "level 41: the bike cannot back away from the end wall of the secret room")
	# beside the exit well (either side) on the bike, down takes Naghi back up
	_place(player, Vector2(float(ex.x) + 110.0, level.GY - 5))
	await _wait(0.3)
	_check(level.hud != null, "hud")
	Input.action_press("move_down")
	await _wait(1.0)
	Input.action_release("move_down")
	print("LEVEL41 room bike exit: in_room=", level.in_room, " x=", int(player.global_position.x))
	_check(level.in_room == -1 and player.global_position.x < level.LEVEL_END, "level 41: the bike could not leave the secret room by the exit well")
	player.controls_enabled = true
	player.set_physics_process(true)
	# souvenir
	var sv: Node2D = level.find_child("Souvenir", true, false)
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 60))
		await _wait(0.3)
		_check(level.souvenir_got and Game.souvenirs.has(41), "souvenir 41 not collected")
	player.invuln = 0.0
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 41)
	await _shot("167_level41_victory")


## v0.11 level 35 "غار زیر آب": AIR POCKETS under a flooded cave roof. A pocket refills the air 8x and
## holds a swimmer at its own water line; the ebb drains a tidal cave; the dark cave glows (coins,
## jellies, a guide fish) and its current pushes back; no stretch without air is longer than 7 s.
## Swimmers are paddled (a still swimmer sinks); after a tide change the test waits 0.1 s.

## Longest swim (s) between two breaths under the cave roofs of bay [x0, x1] at its highest water,
## against its strongest opposing current. Air: open water, a pocket, an air bubble.
func _air_gap_s(level: Node, x0: float, x1: float) -> Array:
	var td: Dictionary = level.tide_of(x0 + 1.0)
	var surf: float = level.SEA_SURFACE if td.is_empty() else float(td.high)
	var worst := 0.0
	var at := x0
	var run_from := -1.0
	var x := x0
	while x <= x1:
		var roofed := false
		for hw in level.HANG_WALLS:
			if x >= float(hw[0]) and x < float(hw[1]) and float(hw[3]) > surf + 60.0:
				roofed = true
		var breath := not roofed
		for pk in level.AIR_POCKETS:
			if x >= float(pk[0]) and x < float(pk[1]) and float(pk[3]) > surf:
				breath = true
		for b in level.AIR_BUBBLES:
			if absf(x - float(b[0])) < 80.0:
				breath = true
		if breath:
			if run_from >= 0.0:
				var v: float = 270.0
				for c in level.CURRENTS:
					if float(c[0]) < x and float(c[1]) > run_from:
						v = minf(v, 270.0 + float(c[4]))
				var secs: float = (x - run_from) / v
				if secs > worst:
					worst = secs
					at = run_from
				run_from = -1.0
		elif run_from < 0.0:
			run_from = x
		x += 10.0
	return [worst, at]


## Paddle right from `from` (deep, full air) until x passes `to`; returns [seconds, air used].
func _swim_stretch(level: Node, player: CharacterBody2D, from: Vector2, to: float) -> Array:
	_place(player, from)
	player.invuln = 30.0
	level.air = level.AIR_MAX
	await _wait(0.1)
	Input.action_press("move_right")
	var t := 0.0
	var amin: float = level.AIR_MAX
	while player.global_position.x < to and t < 12.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		player.invuln = 30.0
		amin = minf(amin, level.air)
		if Input.is_action_pressed("jump"):
			Input.action_release("jump")
		elif player.global_position.y > 1040.0 and player.velocity.y > -150.0:
			Input.action_press("jump")
	Input.action_release("jump")
	Input.action_release("move_right")
	return [t, level.AIR_MAX - amin]


func _level35_checks() -> void:
	_check(Game.pos_of(35) == 31 and Game.next_id(34) == 35, "level 35 not slotted after level 34")
	var level = await _load_level(35)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("123_level35_start")
	var bg: Texture2D = level.BgTex.load_tex(level.FAR_BG)
	_check(bg != null and bg.get_width() == 1787 and bg.get_height() == 860, "level 35: background is not 1787x860")
	_check(level.SOUVENIR.size() == 4 and level.find_child("Souvenir", true, false) != null, "level 35: souvenir missing")
	var sv_tex: Texture2D = load(level.SOUVENIR[2])
	_check(sv_tex != null and maxi(sv_tex.get_width(), sv_tex.get_height()) == 96, "level 35: souvenir sprite is not 96 px")
	_check(level.SECRETS.size() - level.ext_secrets == 2 and level.PIPES.size() == 1 and level.PIPE_STYLE == "lenj", "level 35: two secrets + the lenj hatch expected")
	print("LEVEL35 coins total=", level.total_coins)
	_check(level.total_coins - level.ext_coin_count == 95, "level 35: %d own coins, want 95" % (level.total_coins - level.ext_coin_count))
	_check(absf(level.LEVEL_END - level.ext_len - 19300.0) < 1.0 and level.CHECKPOINTS.size() == 10, "level 35: length / checkpoints")   # v0.11.1: +2500 for the crab boss
	var prev := 0.0
	for cx in level.CHECKPOINTS:
		var d: float = float(cx) - prev
		_check(d <= 3500.0 and (prev == 0.0 or d >= 2500.0), "level 35: checkpoint gap %d before %d" % [int(d), int(cx)])
		prev = float(cx)
	_check(level._pockets.size() == level.AIR_POCKETS.size() and level._pockets.size() >= 6, "level 35: air pockets missing")
	# geometry: each pocket sits under a dome of the roof, has head room, and its line is under the sea
	for pk in level.AIR_POCKETS:
		var dome := false
		for hw in level.HANG_WALLS:
			dome = dome or (absf(float(hw[0]) - float(pk[0])) < 1.0 and absf(float(hw[1]) - float(pk[1])) < 1.0 and absf(float(hw[3]) - float(pk[2])) < 1.0)
		_check(dome, "level 35: pocket at %d is not under a dome of the roof" % int(pk[0]))
		_check(float(pk[3]) - float(pk[2]) >= 180.0 and float(pk[3]) > level.SEA_SURFACE + 150.0, "level 35: pocket at %d has no head room / is not trapped" % int(pk[0]))
	# no stretch without air is longer than 7 s (worst water, against the current)
	var longest := [0.0, 0.0]
	for z in level.SEA:
		var g: Array = _air_gap_s(level, float(z[0]), float(z[1]))
		print("LEVEL35 bay ", int(z[0]), " longest swim without air ", snappedf(g[0], 0.01), " s at ", int(g[1]))
		_check(g[0] <= 7.0, "level 35: %.1f s without air in bay %d" % [g[0], int(z[0])])
		if g[0] > longest[0]:
			longest = g
	# ... and swimming it for real (paddling) uses less than 7 s of air
	var hwend := 0.0
	for hw in level.HANG_WALLS:
		if float(hw[0]) <= float(longest[1]) + 1.0 and float(hw[1]) > float(longest[1]):
			hwend = float(hw[1])
	var nxt: float = hwend
	for pk in level.AIR_POCKETS:
		if float(pk[0]) >= float(longest[1]) and (nxt == hwend or float(pk[0]) < nxt):
			nxt = float(pk[0]) if float(pk[0]) < hwend + 600.0 else nxt
	var td_l: Dictionary = level.tide_of(float(longest[1]))
	if not td_l.is_empty():
		_set_tide(level, td_l, 0.1)
		await _wait(0.1)
	var sw: Array = await _swim_stretch(level, player, Vector2(float(longest[1]) - 20.0, 1060.0), nxt + 20.0)
	print("LEVEL35 longest stretch swum ", int(longest[1]), "->", int(nxt), " in ", snappedf(sw[0], 0.01), " s, air used ", snappedf(sw[1], 0.01))
	_check(sw[0] < 7.0 and sw[1] < 7.0, "level 35: swimming the longest stretch took %.1f s (air used %.1f)" % [sw[0], sw[1]])
	# the teaching cave: no tide, no hazards, a pocket at its mouth
	var pa: Array = level.AIR_POCKETS[0]
	_check(level.tide_of(3000.0).is_empty(), "level 35: the teaching cave has a tide")
	var safe := true
	for j in level.JELLIES:
		safe = safe and not (float(j[0]) > 2300.0 and float(j[0]) < 3700.0)
	for u in level.URCHINS:
		safe = safe and not (float(u) > 2300.0 and float(u) < 3700.0)
	for c in level.CURRENTS:
		safe = safe and not (float(c[0]) < 3700.0 and float(c[1]) > 2300.0)
	_check(safe and float(pa[0]) - 2700.0 < 200.0, "level 35: the teaching cave is not safe / its pocket is not at the mouth")
	# under the roof (outside the pocket) the air runs down ...
	_place(player, Vector2(3150, 1000))
	player.invuln = 5.0
	level.air = level.AIR_MAX
	for k in 8:
		await _tap_action("jump", 0.05)
		await _wait(0.07)
	_check(player.swimming and level.air < level.AIR_MAX - 0.4 and player.global_position.y > 780.0, "level 35: air does not run down under the roof (air %.1f)" % level.air)
	# ... in the pocket a still swimmer floats at its line with his head in the air and breathes 8x fast
	_place(player, Vector2((float(pa[0]) + float(pa[1])) / 2.0, float(pa[3]) + 130.0))
	level.air = 2.0
	var b0: int = level.pocket_breaths
	var a06 := 0.0
	var tp := 0.0
	while tp < 1.5:   # paddle gently to keep the head up in the pocket (a still swimmer sinks)
		await get_tree().physics_frame
		tp += get_physics_process_delta_time()
		if tp >= 0.6 and a06 == 0.0:
			a06 = level.air
		if Input.is_action_pressed("jump"):
			Input.action_release("jump")
		elif player.global_position.y > float(pa[3]) + 125.0 and player.velocity.y > -100.0:
			Input.action_press("jump")
	Input.action_release("jump")
	print("LEVEL35 pocket air 2.0 -> ", snappedf(a06, 0.01), " (0.6 s) y=", int(player.global_position.y), " line ", int(pa[3]))
	_check(level.pocket_breaths > b0 and a06 >= 2.0 + 0.6 * 7.0 and level.air >= level.AIR_MAX - 0.01, "level 35: the pocket does not refill the air 8x (%.2f after 0.6 s)" % a06)
	_check(absf(player.swim_surface - float(pa[3])) < 1.0 and player.global_position.y - 160.0 < float(pa[3]) and player.global_position.y > float(pa[3]), "level 35: swimmer does not float at the pocket line (y=%d)" % int(player.global_position.y))
	await _shot("124_level35_pocket")
	# the tidal cave: pockets at high water; at low water the whole cave is dry sand under the roof
	var tdb: Dictionary = level.tide_of(6000.0)
	_check(not tdb.is_empty(), "level 35: the test cave has no tide")
	var nb := 0
	for pk in level.AIR_POCKETS:
		if float(pk[0]) > float(tdb.x0) and float(pk[1]) < float(tdb.x1):
			nb += 1
	_check(nb == 2, "level 35: the tidal cave should have two pockets (has %d)" % nb)
	_set_tide(level, tdb, 0.1)
	await _wait(0.1)
	_check(not level.pocket_at(Vector2(5900, 1000)).is_empty(), "level 35: no pocket in the tidal cave at high water")
	_set_tide(level, tdb, 0.5)
	await _wait(0.1)
	_check(level.pocket_at(Vector2(5900, 1000)).is_empty(), "level 35: pocket still sealed at low water")
	_place(player, Vector2(6250, 980))
	level.air = level.AIR_MAX
	await _wait(0.5)
	_check(player.is_on_floor() and not player.swimming and level.air >= level.AIR_MAX - 0.01, "level 35: the tidal cave is not a dry walk at low water (y=%d)" % int(player.global_position.y))
	await _shot("125_level35_low_cave")
	# the dark cave: sight 460, glowing coins and jellies, a current under the roof, the guide fish
	_check(level.FOG.size() - level.ext_added.get("FOG", 0) == 1 and absf(level.FOG_RADIUS - 460.0) < 1.0 and level.FOG_GLOW, "level 35: dark cave fog / glow not set")
	var n_cg := 0
	var n_jg := 0
	for gl in level._glows:
		if gl.kind == "coin":
			n_cg += 1
		else:
			n_jg += 1
	_check(n_cg >= 10 and n_jg >= 2, "level 35: %d coin glows / %d jelly glows in the dark cave" % [n_cg, n_jg])
	var cur_ok := false
	for c in level.CURRENTS:
		cur_ok = cur_ok or (absf(float(c[4]) + 100.0) < 1.0 and float(c[0]) > float(level.FOG[0][0]) and float(c[1]) < float(level.FOG[0][1]))
	_check(cur_ok, "level 35: no -100 current under the dark roof")
	_place(player, Vector2(8900, 1060))
	player.invuln = 5.0
	level.air = level.AIR_MAX
	var cx0: float = player.global_position.x
	await _wait(0.6)
	_check(player.global_position.x < cx0 - 20.0, "level 35: the dark cave current does not push back")
	await _wait(1.2)
	_check(level._fog_a > 0.8 and level.fish_target == 1 and level._fish.visible and level._fish.position.distance_to(Vector2(level.GLOW_FISH[1][0], level.GLOW_FISH[1][1])) < 120.0, "level 35: the guide fish is not waiting at the next pocket (target %d)" % level.fish_target)
	await _shot("126_level35_dark")
	# coin glow goes out when the coin is taken
	var gc: Dictionary = {}
	for gl in level._glows:
		if gl.kind == "coin" and gc.is_empty():
			gc = gl
	_place(player, gc.node.position + Vector2(0, 80))
	await _wait(0.4)
	_check(not gc.node.visible, "level 35: a taken coin still glows")
	level.air = level.AIR_MAX
	# the finale: the souvenir floats in the big pocket's air
	var big: Array = level.AIR_POCKETS[-1]
	_check(float(big[1]) - float(big[0]) >= 500.0 and float(level.SOUVENIR[1]) > float(big[2]) and float(level.SOUVENIR[1]) < float(big[3]) \
		and float(level.SOUVENIR[0]) > float(big[0]) and float(level.SOUVENIR[0]) < float(big[1]), "level 35: the souvenir is not in the big pocket")
	var sv: Node2D = level.find_child("Souvenir", true, false)
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 60))
		await _wait(0.3)
		_check(level.souvenir_got and Game.souvenirs.has(35), "souvenir 35 not collected")
	await _skin_boss_checks(level, player, 35, "crab")
	player.invuln = 0.0
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 35)
	await _shot("127_level35_victory")


## Common checks for a new v0.11 level: slot, backdrop, souvenir size, secrets + room entrance,
## coins 75-100, length, checkpoints every 2500-3500 px.
## v0.11 lengthening round: an old level grew ~30%: long enough, checkpoints 2500..3500 apart
## (the first one at most 3500 from the start), the goal after the last one, and the world's
## secret-room entrance.
## v0.11.1 world bosses (levels 35, 37, 39 reuse boss_ram.gd with their own skin): the arena sits on
## flat ground before the camper, the boss telegraphs and charges, takes three stomps and the gate drops.
func _skin_boss_checks(level: Node, player: CharacterBody2D, n: int, skin: String) -> void:
	var boss = level.boss
	_check(boss != null and boss.skin == skin and boss.has_method("_end_charge"), "level %d: %s boss missing" % [n, skin])
	if boss == null:
		return
	for sfx in ["walk", "charge", "dizzy"]:
		var tx: Texture2D = load("res://assets/sprites/%s_%s.png" % [skin, sfx])
		_check(tx != null and maxi(tx.get_width(), tx.get_height()) <= 256, "level %d: %s_%s sprite missing or too big" % [n, skin, sfx])
	var a0: float = level.BOSS[0]
	var a1: float = level.BOSS[1]
	for x in range(int(a0) - 300, int(a1) + 300, 20):
		_check(level._over_ground(float(x)), "level %d: boss arena has a gap at %d" % [n, x])
	_check(level.GOAL_X > a1 + 400.0 and level.LEVEL_END > level.GOAL_X, "level %d: camper not after the boss gate" % n)
	_check(get_tree().get_nodes_in_group("boss_gate").size() == 1, "level %d: boss gate missing" % n)
	player.hearts = 3
	level.hud.set_hearts(3)
	_place(player, Vector2(a0 + 100, level.GY - 5))
	var saw_tele := false
	var t := 0.0
	while t < 6.0 and boss.charges == 0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		player.invuln = 5.0
		if "thirst" in level:
			level.thirst = level.THIRST_MAX
		if boss.state == "tele":
			saw_tele = true
	print("LEVEL", n, " boss ", skin, " tele=", saw_tele, " charges=", boss.charges)
	_check(saw_tele and boss.charges >= 1, "level %d: %s never telegraphed + charged" % [n, skin])
	if shots_dir != "":
		var mid_x: float = (a0 + a1) * 0.5
		var side := 320.0 if boss.global_position.x < mid_x else -320.0
		_place(player, Vector2(boss.global_position.x + side, level.GY - 5))
		player.invuln = 5.0
		for _f in 3:
			await get_tree().physics_frame
	await _shot("%d_level%d_boss" % [150 + n, n])
	var tries := 0
	while boss.hits_taken < 3 and tries < 8:
		tries += 1
		var before: int = boss.hits_taken
		await _wait(1.6)
		_place(player, boss.global_position + Vector2(0, -330))
		player.velocity = Vector2(0, 300)
		for f in 60:
			player.invuln = 5.0
			await get_tree().physics_frame
			if boss.hits_taken > before:
				break
	print("LEVEL", n, " boss ", skin, ": hits=", boss.hits_taken, " dead=", boss.dead, " drops=", tries)
	_check(boss.hits_taken == 3 and boss.dead, "level %d: %s did not take three stomps" % [n, skin])
	await _wait(2.0)
	_check(get_tree().get_nodes_in_group("boss_gate").is_empty(), "level %d: boss gate did not open" % n)
	player.invuln = 0.0


## A full jump lifts Naghi's feet ~259 px (1150^2 / 2 / 2550). No wall or crate stack may rise more
## than JUMP_CLEAR above the floor in front of it (the ground or the step touching it on the left),
## unless the level gives a way up there: wall jumps, a geyser just before it, or a gondola station on it.
const JUMP_CLEAR := 235.0
func _walls_jumpable(level: Node, n: int) -> void:
	var obs: Array = []
	for w in level.STONE_WALLS:
		obs.append([float(w[0]), float(w[1]), float(w[2])])
	for c in level.CRATES:
		obs.append([float(c[0]) - 48.0, float(c[0]) + 48.0, level.GY - 96.0 * float(c[1])])
	for o in obs:
		var floor_y: float = level.GY
		for p in obs:
			if p != o and absf(float(p[1]) - float(o[0])) < 6.0 and float(p[2]) >= float(o[2]):
				floor_y = minf(floor_y, float(p[2]))
		var rise: float = floor_y - float(o[2])
		if rise <= JUMP_CLEAR:
			continue
		var helped: bool = level.WALL_JUMP
		for rp in level.RAMPS:   # v0.12: a bike ramp just before it launches over it
			var top_x: float = float(rp[0]) + float(rp[1])
			if top_x <= float(o[0]) + 1.0 and top_x > float(o[0]) - 450.0:
				helped = true
		for g in level.GEYSERS:
			if float(g[0]) < float(o[0]) and float(g[0]) > float(o[0]) - 300.0:
				helped = true
		for g in level.GONDOLAS:
			for st in [[g[0], g[1]], [g[2], g[3]]]:
				if absf(float(st[1]) - float(o[2])) < 1.0 and float(st[0]) > float(o[0]) - 130.0 and float(st[0]) < float(o[1]) + 130.0:
					helped = true
		_check(helped, "level %d: wall/crates at x=%d rise %d px, more than a jump clears and nothing helps up" % [n, int(o[0]), int(rise)])


func _stretch_checks(level: Node, n: int, min_end: float) -> void:
	_walls_jumpable(level, n)
	_check(level.LEVEL_END >= min_end, "level %d not lengthened: %d" % [n, int(level.LEVEL_END)])
	var prev := 0.0
	for cx in level.CHECKPOINTS:
		var gap := float(cx) - prev
		_check((gap >= 2500.0 or prev == 0.0) and gap <= 3500.0, "level %d checkpoint gap %d" % [n, int(gap)])
		prev = float(cx)
	_check(level.GOAL_X > prev, "level %d goal before last checkpoint" % n)
	_check(not level.PIPES.is_empty() and level.PIPE_STYLE != "pipe", "level %d: no world-style secret entrance" % n)


func _new_level_basics(level: Node, n: int, style: String) -> void:
	var bg: Texture2D = level.BgTex.load_tex(level.FAR_BG)
	_check(bg != null and bg.get_width() == 1787 and bg.get_height() == 860, "level %d: background is not 1787x860" % n)
	_check(level.SOUVENIR.size() == 4 and level.find_child("Souvenir", true, false) != null, "level %d: souvenir missing" % n)
	var sv_tex: Texture2D = load(level.SOUVENIR[2])
	_check(sv_tex != null and maxi(sv_tex.get_width(), sv_tex.get_height()) == 96, "level %d: souvenir sprite is not 96 px" % n)
	_check(level.SECRETS.size() - level.ext_secrets == 2 and level.PIPES.size() == 1 and level.PIPE_STYLE == style, "level %d: two secrets + the %s entrance expected" % [n, style])
	print("LEVEL", n, " coins total=", level.total_coins)
	_check((level.total_coins - level.ext_coin_count) >= 75 and (level.total_coins - level.ext_coin_count) <= 100, "level %d: %d own coins, want 75-100" % [n, (level.total_coins - level.ext_coin_count)])
	_check(level.CHECKPOINTS.size() >= 9 and level.LEVEL_END >= 26000.0, "level %d: length / checkpoints (v0.12 remix)" % n)
	var prev := 0.0
	for cx in level.CHECKPOINTS:
		var d: float = float(cx) - prev
		_check(d <= 3500.0 and (prev == 0.0 or d >= 2500.0), "level %d: checkpoint gap %d before %d" % [n, int(d), int(cx)])
		prev = float(cx)


## Hold right, jump (full), wait to land: returns the landing [x, y, on_floor].
func _hop_right(player: CharacterBody2D, max_t := 3.0) -> Array:
	Input.action_press("move_right")
	Input.action_press("jump")
	var t := 0.0
	var left_floor := false
	while t < max_t:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		player.invuln = 5.0
		if t > 0.5:
			Input.action_release("jump")
		if not player.is_on_floor():
			left_floor = true
		elif left_floor:
			break
	Input.action_release("jump")
	Input.action_release("move_right")
	return [player.global_position.x, player.global_position.y, player.is_on_floor()]


## v0.11 level 36 "کمربند سیارک‌ها": asteroids pull a falling Naghi onto them; a jump leaves freely;
## every void is crossed rock to rock with plain full jumps.
func _level36_checks() -> void:
	_check(Game.pos_of(36) == 34 and Game.next_id(26) == 36, "level 36 not slotted after level 26")
	var level = await _load_level(36)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("128_level36_start")
	_new_level_basics(level, 36, "hatch")
	_check(level._asteroids.size() == level.ASTEROIDS.size() and level._asteroids.size() >= 8, "level 36: asteroids missing")
	for a in level.ASTEROIDS:
		_check(not level._over_ground(float(a[0])), "level 36: asteroid at %d is not over the void" % int(a[0]))
	var a0: Dictionary = level._asteroids[0]
	var top0: float = float(a0.cy) - float(a0.r)
	# a falling Naghi inside the pull lands on the rock
	level._last_rock = -1
	_place(player, Vector2(float(a0.cx) + float(a0.r) - 10.0, top0 - 150.0))
	player.invuln = 5.0
	var c0: int = level.asteroid_catches
	await _wait(1.2)
	print("LEVEL36 pulled onto rock: x=", int(player.global_position.x), " y=", int(player.global_position.y), " top ", int(top0))
	_check(level.asteroid_catches > c0 and player.is_on_floor() and absf(player.global_position.x - float(a0.cx)) < float(a0.r) * 0.8 and absf(player.global_position.y - top0) < 40.0, "level 36: the pull did not land Naghi on the asteroid (x=%d y=%d)" % [int(player.global_position.x), int(player.global_position.y)])
	await _shot("129_level36_on_rock")
	# outside the dotted circle there is no pull
	level._last_rock = -1
	_place(player, Vector2(float(a0.cx), top0 - float(a0.pull) - 200.0))
	await get_tree().physics_frame
	await get_tree().physics_frame
	_check(player.pull == Vector2.ZERO, "level 36: pulled from outside the dotted circle")
	# a jump from the top leaves freely (no pull while rising)
	_place(player, Vector2(float(a0.cx), top0 - 4.0))
	await _wait(0.3)
	Input.action_press("jump")
	var ymin := 99999.0
	for k in 40:
		await get_tree().physics_frame
		ymin = minf(ymin, player.global_position.y)
	Input.action_release("jump")
	_check(top0 - ymin > 250.0, "level 36: the pull holds a jump down (rose %d px)" % int(top0 - ymin))
	await _wait(1.5)
	# every void: from the ground edge and from each rock, a plain full hop right reaches the next footing
	var stops: Array = []
	for i in range(level.GROUND.size() - 1):
		var e: float = float(level.GROUND[i][1])
		var f: float = float(level.GROUND[i + 1][0])
		if f - e < 300.0:
			continue
		stops.append(Vector2(e - 40.0, level.GY - 4.0))
		for a in level._asteroids:
			if float(a.cx) > e and float(a.cx) < f:
				stops.append(Vector2(float(a.cx), float(a.cy) - float(a.r) - 4.0))
	for st in stops:
		var on_ground: bool = level._over_ground(st.x)
		_place(player, st - Vector2(220.0, 0.0) if on_ground else st)
		player.invuln = 5.0
		player.hearts = 3
		await _wait(0.25)
		var h0: int = player.hearts
		if on_ground:   # a run-up to the edge, like a player
			Input.action_press("move_right")
			while player.global_position.x < st.x:
				await get_tree().physics_frame
		var land: Array = await _hop_right(player)
		print("LEVEL36 hop from ", int(st.x), " -> ", int(land[0]), ",", int(land[1]), " floor=", land[2])
		var gained: float = float(land[0]) - st.x
		_check(land[2] and player.hearts == h0 and gained > 150.0, "level 36: a hop from x=%d does not reach the next rock (landed x=%d y=%d)" % [int(st.x), int(land[0]), int(land[1])])
	await _shot("130_level36_chain")
	var sv: Node2D = level.find_child("Souvenir", true, false)
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 60))
		await _wait(0.3)
		_check(level.souvenir_got and Game.souvenirs.has(36), "souvenir 36 not collected")
	player.invuln = 0.0
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 36)
	await _shot("131_level36_victory")


## v0.11 level 37 "ایستگاه فضایی": anti-gravity beams lift Naghi to their height and hold him there; he
## walks (and jumps) in a beam and drops when he leaves it; beams carry him over the voids; timed beams
## flicker before they switch off and lift nothing while off.
func _level37_checks() -> void:
	_check(Game.pos_of(37) == 35 and Game.next_id(36) == 37, "level 37 not slotted after level 36")
	var level = await _load_level(37)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("132_level37_start")
	_new_level_basics(level, 37, "hatch")
	_check(level._beams.size() == level.ANTIGRAV.size() and level._beams.size() >= 6, "level 37: beams missing")
	# the teaching beam is on safe ground and lifts to its ledge
	var b0: Dictionary = level._beams[0]
	_check(level._over_ground(float(b0.x0)) and level._over_ground(float(b0.x1)) and b0.period == 0.0, "level 37: the teaching beam is not on safe ground")
	_place(player, Vector2((float(b0.x0) + float(b0.x1)) / 2.0, level.GY - 4.0))
	player.invuln = 5.0
	var t0: int = level.beam_ticks
	await _wait(2.0)
	print("LEVEL37 lifted to y=", int(player.global_position.y), " beam top ", int(b0.top))
	_check(level.beam_ticks > t0 and absf(player.global_position.y - float(b0.top)) < 12.0, "level 37: the beam does not lift Naghi to its height (y=%d)" % int(player.global_position.y))
	await _shot("133_level37_hover")
	# a jump from the hover rises above it and comes back to the hover height
	Input.action_press("jump")
	var ymin := 99999.0
	for k in 30:
		await get_tree().physics_frame
		ymin = minf(ymin, player.global_position.y)
	Input.action_release("jump")
	_check(float(b0.top) - ymin > 120.0, "level 37: cannot jump from the hover (rose %d px)" % int(float(b0.top) - ymin))
	await _wait(2.0)
	_check(absf(player.global_position.y - float(b0.top)) < 12.0, "level 37: did not settle back at the hover height (y=%d)" % int(player.global_position.y))
	# walk right out of it onto the ledge
	Input.action_press("move_right")
	await _wait(0.8)
	Input.action_release("move_right")
	await _wait(0.4)
	_check(player.is_on_floor() and absf(player.global_position.y - float(level.PLATFORMS[0][1])) < 4.0, "level 37: did not step from the beam onto the ledge (y=%d)" % int(player.global_position.y))
	# every untimed beam over a void carries a walker across it (hold right from the near edge)
	for bm in level._beams:
		if float(bm.period) > 0.0 or level._over_ground((float(bm.x0) + float(bm.x1)) / 2.0):
			continue
		if not level._over_ground(float(bm.x0)):
			continue
		_place(player, Vector2(float(bm.x0) - 60.0, level.GY - 4.0))
		player.invuln = 5.0
		player.hearts = 3
		await _wait(0.2)
		var h0: int = player.hearts
		Input.action_press("move_right")
		var t := 0.0
		while t < 9.0 and not (player.is_on_floor() and player.global_position.x > float(bm.x1) - 40.0):
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			player.invuln = 5.0
		Input.action_release("move_right")
		print("LEVEL37 beam ", int(bm.x0), "-", int(bm.x1), " crossed to x=", int(player.global_position.x), " in ", snappedf(t, 0.1), " s")
		_check(player.hearts == h0 and player.is_on_floor() and player.global_position.x > float(bm.x1) - 40.0, "level 37: the beam at %d does not carry Naghi over its void" % int(bm.x0))
	# timed beams: on -> warn (flicker) -> off; off lifts nothing
	var tb: Dictionary = {}
	for bm in level._beams:
		if float(bm.period) > 0.0 and tb.is_empty():
			tb = bm
	_check(not tb.is_empty(), "level 37: no timed beam")
	var states: Array = []
	for k in 200:
		level.beam_clock = k / 200.0 * float(tb.period) - float(tb.phase)
		var st: String = level.beam_state(tb)
		if states.is_empty() or states[-1] != st:
			states.append(st)
	print("LEVEL37 timed beam states ", states)
	_check(states == ["on", "warn", "off"], "level 37: timed beam states %s" % str(states))
	level.beam_clock = float(tb.on) + 0.5 - float(tb.phase)   # off
	await _wait(0.1)
	_place(player, Vector2((float(tb.x0) + float(tb.x1)) / 2.0, float(tb.top)))
	player.spawn_point = Vector2(level.CHECKPOINTS[2], level.GY - 5)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_check(player.lift_y == INF, "level 37: a switched-off beam still lifts")
	player.hearts = 3
	level.hud.set_hearts(3)
	await _wait(1.5)
	await _shot("134_level37_timed")
	var sv: Node2D = level.find_child("Souvenir", true, false)
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 60))
		await _wait(0.3)
		_check(level.souvenir_got and Game.souvenirs.has(37), "souvenir 37 not collected")
	await _skin_boss_checks(level, player, 37, "rover")
	player.invuln = 0.0
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 37)
	await _shot("135_level37_victory")


func _tap_action(action: String, hold := 0.1) -> void:
	Input.action_press(action)
	await _wait(hold)
	Input.action_release(action)


## v0.7 world 6 moves on level 1's flat start (switched on only for this test): ground dash,
## one air dash per airtime, wall slide + wall jump off a test wall. Old levels keep them off.

## v0.11 level 38 "سراب": mirages have no body (a jump onto one falls through), shimmer from afar and
## melt when Naghi comes near; no mirage sits on a real ledge's spot (the two are never confused).
func _level38_checks() -> void:
	_check(Game.pos_of(38) == 38 and Game.next_id(28) == 38, "level 38 not slotted after level 28")
	var level = await _load_level(38)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("134_level38_start")
	_new_level_basics(level, 38, "qanat")
	_check(level._mirages.size() == level.MIRAGES.size() and level._mirages.size() >= 10, "level 38: mirages missing")
	for m in level.MIRAGES:
		for pl in level.PLATFORMS:
			_check(absf(float(m[0]) - float(pl[0])) > 230.0 or absf(float(m[1]) - float(pl[1])) > 60.0, "level 38: mirage at %d overlaps a real ledge" % int(m[0]))
	var m0: Dictionary = level._mirages[0]
	_check(level._over_ground(float(m0.cx)), "level 38: the teaching mirage is not over safe sand")
	# from afar it is there, with its shimmer
	_place(player, Vector2(300, level.GY - 4))
	await _wait(1.0)
	_check(float(m0.a) > 0.9 and m0.node.visible, "level 38: the mirage is not visible from afar")
	await _shot("135_level38_mirage_far")
	# close by it melts
	var f0: int = level.mirage_fades
	_place(player, Vector2(float(m0.cx) - 120.0, level.GY - 4))
	await _wait(1.0)
	print("LEVEL38 mirage alpha near=", snappedf(float(m0.a), 0.01), " fades=", level.mirage_fades)
	_check(float(m0.a) < 0.1 and level.mirage_fades > f0, "level 38: the mirage did not melt when Naghi came near")
	await _shot("136_level38_mirage_melted")
	# no body: dropped right over it, Naghi falls through to the sand
	_place(player, Vector2(float(m0.cx), float(m0.top) - 120.0))
	player.invuln = 5.0
	await _wait(1.2)
	print("LEVEL38 dropped on a mirage: y=", int(player.global_position.y))
	_check(player.is_on_floor() and absf(player.global_position.y - level.GY) < 8.0, "level 38: a mirage held Naghi up (y=%d)" % int(player.global_position.y))
	# a mirage over a pit: falling through it costs a heart
	var mp: Dictionary = {}
	for m in level._mirages:
		if not level._over_ground(float(m.cx)):
			mp = m
			break
	_check(not mp.is_empty(), "level 38: no mirage over a pit")
	if not mp.is_empty():
		player.invuln = 0.0
		player.hearts = 3
		_place(player, Vector2(float(mp.cx), float(mp.top) - 100.0))
		await _wait(2.0)
		_check(player.hearts == 2, "level 38: the mirage over the pit at %d did not drop Naghi into it" % int(mp.cx))
		player.hearts = 3
		level.hud.set_hearts(3)
	# the real stair to the high path holds (ledges with no shimmer)
	var top_pl: Array = level.PLATFORMS[3]
	_place(player, Vector2(float(top_pl[0]), float(top_pl[1]) - 60.0))
	await _wait(0.8)
	_check(player.is_on_floor() and absf(player.global_position.y - float(top_pl[1])) < 6.0, "level 38: the real top ledge does not hold")
	var sv: Node2D = level.find_child("Souvenir", true, false)
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 60))
		await _wait(0.3)
		_check(level.souvenir_got and Game.souvenirs.has(38), "souvenir 38 not collected")
	player.invuln = 0.0
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 38)
	await _shot("137_level38_victory")


## v0.11 level 39 "گرمای ظهر و آب": the water bar drains in the sun, slowly in the shade; a spring and
## a canteen fill it; empty costs a heart; a runner on the plain path always reaches water in time.
func _level39_checks() -> void:
	_check(Game.pos_of(39) == 39 and Game.next_id(38) == 39, "level 39 not slotted after level 38")
	var level = await _load_level(39)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("138_level39_start")
	_new_level_basics(level, 39, "qanat")
	_check(level.THIRST and level._canteens.size() == level.CANTEENS.size() and level.SPRINGS.size() >= 3 and level.SHADES.size() >= 5, "level 39: thirst parts missing")
	await _wait(0.2)
	_check(level._thirst_bar != null and level._thirst_bar.visible, "level 39: water bar missing")
	# sun: about THIRST_DRAIN a second
	var sun_x := 3400.0
	_check(not level.in_shade(sun_x) and not level.spring_at(sun_x), "level 39: test spot is not in the sun")
	_place(player, Vector2(sun_x, level.GY - 4))
	player.invuln = 5.0
	level.thirst = level.THIRST_MAX
	await _wait(2.0)
	var d_sun: float = level.THIRST_MAX - level.thirst
	# shade: much slower
	var sh: Array = level.SHADES[0]
	_place(player, Vector2((float(sh[0]) + float(sh[1])) / 2.0, level.GY - 4))
	level.thirst = level.THIRST_MAX
	await _wait(2.0)
	var d_shade: float = level.THIRST_MAX - level.thirst
	print("LEVEL39 drain 2 s: sun ", snappedf(d_sun, 0.01), " shade ", snappedf(d_shade, 0.01))
	_check(d_sun > 1.5 and d_sun < 2.5 and d_shade < d_sun * 0.4 and level.shade_ticks > 0, "level 39: sun/shade drain wrong (sun %.2f shade %.2f)" % [d_sun, d_shade])
	await _shot("139_level39_shade")
	# a spring fills it while you stand in it
	_place(player, Vector2(float(level.SPRINGS[1]), level.GY - 4))
	level.thirst = 3.0
	await _wait(1.0)
	_check(level.thirst > 10.0 and level.spring_ticks > 0, "level 39: the spring does not fill the bar (%.1f)" % level.thirst)
	await _shot("140_level39_spring")
	# a canteen fills it at once
	var cd0: int = level.canteens_drunk
	var c0: Dictionary = level._canteens[0]
	_place(player, Vector2(c0.pos.x - 200.0, level.GY - 4))
	level.thirst = 3.0
	Input.action_press("move_right")
	await _wait(0.9)
	Input.action_release("move_right")
	_check(level.canteens_drunk > cd0 and level.thirst > level.THIRST_MAX - 1.0, "level 39: the canteen on the path was not drunk")
	# empty = one heart, then half a bar
	_place(player, Vector2(sun_x, level.GY - 4))
	player.invuln = 0.0
	player.hearts = 3
	var o0: int = level.thirst_outs
	level.thirst = 0.3
	await _wait(0.8)
	_check(level.thirst_outs == o0 + 1 and player.hearts == 2 and absf(level.thirst - level.THIRST_MAX * 0.5) < 1.0, "level 39: an empty bar did not cost one heart")
	player.hearts = 3
	level.hud.set_hearts(3)
	# a runner on the ground path (390 px/s, path canteens and springs only) never runs dry
	var water: Array = []
	for sp in level.SPRINGS:
		water.append(float(sp))
	for c in level.CANTEENS:
		if float(c[1]) >= 480.0:
			water.append(float(c[0]))
	water.append(float(level.GOAL_X))
	water.sort()
	var prev := 0.0
	for w in water:
		var sun_px := 0.0
		var x := prev
		while x < w:
			if not level.in_shade(x):
				sun_px += 10.0
			x += 10.0
		var need: float = sun_px / 390.0 * level.THIRST_DRAIN * 1.4
		_check(need < level.THIRST_MAX, "level 39: %d..%d is too long without water (%.1f s of thirst)" % [int(prev), int(w), need])
		prev = w
	var sv: Node2D = level.find_child("Souvenir", true, false)
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 60))
		await _wait(0.3)
		_check(level.souvenir_got and Game.souvenirs.has(39), "souvenir 39 not collected")
	await _skin_boss_checks(level, player, 39, "camel")
	player.invuln = 0.0
	player.hearts = 3
	level.thirst = level.THIRST_MAX
	level.hud.set_hearts(3)
	await _finish_level(level, player, 39)
	await _shot("141_level39_victory")


func _moves_checks() -> void:
	Game.goto_level(1)
	await _wait(1.0)
	var level = get_tree().current_scene
	_check(level != null and level.name == "Level", "moves test: level 1 not loaded")
	if level == null:
		return
	var player: CharacterBody2D = level.player
	var db: Node = level.hud.find_child("DashButton", true, false)
	_check(db != null and not db.visible, "dash button missing or visible in a level without DASH")
	_check(not player.can_dash and not player.can_wall_jump, "level 1 must not have dash / wall jump")
	_check(player.skin_prefix() == "", "level 1 must keep the red singlet")
	for fr in ["idle", "run1", "run2", "run3", "run4", "run5", "run6", "run7", "run8", "jump", "fall", "hurt", "victory"]:
		var st: Texture2D = load("res://assets/sprites/hero_suit_%s.png" % fr)
		_check(st != null and st.get_width() == 170 and st.get_height() == 200, "suit frame %s missing or not 170x200" % fr)
	player.invuln = 60.0
	player.can_dash = true
	player.can_wall_jump = true
	level.hud.set_dash_visible(true)
	_check(db != null and db.visible, "dash button not shown when enabled")
	# 1) ground dash: ~180 px in 0.18 s, no height change
	_place(player, Vector2(300, level.GY - 2))
	await _wait(0.4)
	var x0 := player.global_position.x
	var y0 := player.global_position.y
	await _tap_action("dash", 0.08)
	await _shot("70_moves_dash")
	await _wait(0.35)
	var ddx := player.global_position.x - x0
	print("MOVES ground dash dx=%d dy=%d dashes=%d" % [int(ddx), int(player.global_position.y - y0), player.dashes])
	_check(player.dashes == 1, "dash did not start")
	_check(ddx >= 170.0 and ddx <= 300.0, "ground dash distance %d not in 170..300" % int(ddx))
	_check(absf(player.global_position.y - y0) < 4.0, "ground dash changed height")
	# 2) air dash: once per airtime (refilled by landing / a wall)
	_place(player, Vector2(500, -200))
	await _wait(0.05)
	var ax := player.global_position.x
	await _tap_action("dash", 0.05)
	await _wait(0.25)
	_check(player.dashes == 2, "air dash did not start")
	_check(player.global_position.x - ax >= 150.0, "air dash too short (%d)" % int(player.global_position.x - ax))
	await _wait(0.3)
	_check(not player.is_on_floor(), "test setup: landed before the second air dash try")
	await _tap_action("dash", 0.05)
	_check(player.dashes == 2, "second air dash allowed in one airtime")
	await _wait(1.0)
	_check(player.is_on_floor(), "did not land after the air dash test")
	await _tap_action("dash", 0.05)
	await _wait(0.3)
	_check(player.dashes == 3, "landing did not refill the dash")
	# 3) wall slide + wall jump off a test wall (x 1500..1560, 420 px tall)
	var wall := StaticBody2D.new()
	wall.collision_layer = 1
	var cs := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = Vector2(60, 420)
	cs.shape = rs
	wall.position = Vector2(1530, level.GY - 210)
	wall.add_child(cs)
	var wr := ColorRect.new()
	wr.size = rs.size
	wr.position = -rs.size / 2.0
	wr.color = Color(0.55, 0.42, 0.3)
	wall.add_child(wr)
	level._world.add_child(wall)
	await get_tree().physics_frame
	_place(player, Vector2(1476, level.GY - 380))
	Input.action_press("move_right")
	await _wait(0.35)
	var slide_v := player.velocity.y
	print("MOVES wall_dir=%d slide vy=%d" % [int(player.wall_dir), int(slide_v)])
	_check(player.wall_dir == 1.0, "wall not detected in the air")
	_check(slide_v <= player.WALL_SLIDE_MAX + 1.0, "no wall slide (vy %d)" % int(slide_v))
	var wy := player.global_position.y
	var wx := player.global_position.x
	await _tap_action("jump", 0.2)
	Input.action_release("move_right")
	await _shot("71_moves_wall_jump")
	await _wait(0.1)
	print("MOVES wall jump: rise=%d away=%d jumps=%d" % [int(wy - player.global_position.y), int(wx - player.global_position.x), player.wall_jumps])
	_check(player.wall_jumps == 1, "wall jump did not fire")
	_check(wy - player.global_position.y >= 120.0, "wall jump rise too small")
	_check(wx - player.global_position.x >= 60.0, "wall jump did not kick away from the wall")
	# 4) a normal jump on flat ground is still a normal jump (no wall)
	_place(player, Vector2(400, level.GY - 2))
	await _wait(0.4)
	var wj0: int = player.wall_jumps
	await _tap_action("jump", 0.3)
	await _wait(0.8)
	_check(player.wall_jumps == wj0, "a ground jump counted as a wall jump")
	wall.queue_free()
	player.invuln = 0.0


## v0.2 level 4 "forest": crows glide / telegraph + dive / get knocked out from above.
func _level4_checks() -> void:
	var level = await _load_level(4)
	if level == null:
		return
	_stretch_checks(level, 4, 16000.0)
	var player: CharacterBody2D = level.player
	await _shot("14_level4_start")
	var crows := get_tree().get_nodes_in_group("crows")
	_check(crows.size() == level.CROWS.size(), "crows missing")
	# a diving crow: stand under it, it must warn then dive (and climb back)
	var diver = null
	for c in crows:
		if c.dives and c.home.y > 300.0:
			diver = c
			break
	_check(diver != null, "no diving crow")
	if diver:
		_place(player, Vector2(diver.global_position.x + 60, level.GY - 5))
		var saw_warn := false
		var saw_dive := false
		var min_gap := 9999.0
		for k in 150:
			player.invuln = 5.0
			await get_tree().physics_frame
			saw_warn = saw_warn or diver.state == "warn"
			saw_dive = saw_dive or diver.state == "dive"
			min_gap = minf(min_gap, player.global_position.y - diver.global_position.y)
		print("LEVEL4 crow dive: warn=", saw_warn, " dive=", saw_dive, " dives=", diver.dive_count, " closest_dy=", int(min_gap))
		_check(saw_warn and saw_dive and diver.dive_count >= 1, "crow did not telegraph + dive")
		_check(min_gap < 120.0, "crow dive never reached the hero")
		await _shot("15_level4_crow")
	# knock a crow out by falling onto it
	var glider = crows[0]
	if is_instance_valid(glider):
		await _wait(0.2)
		_place(player, glider.global_position + Vector2(0, -150))
		player.velocity = Vector2(0, 200)
		for k in 40:
			await get_tree().physics_frame
			if glider.dead:
				break
		print("LEVEL4 crow stomp: dead=", glider.dead, " hero_vy=", int(player.velocity.y))
		_check(glider.dead, "falling onto a crow did not knock it out")
	_check(get_tree().get_nodes_in_group("checkpoints").size() == level.CHECKPOINTS.size(), "level 4 checkpoints missing")
	await _finish_level(level, player, 4)
	await _shot("16_level4_victory")


## v0.2 level 5 "Caspian": a surf wave rolls and hurts a hero on the sand; a boat ferries him.
func _level5_checks() -> void:
	var level = await _load_level(5)
	if level == null:
		return
	_stretch_checks(level, 5, 16500.0)
	var player: CharacterBody2D = level.player
	await _shot("17_level5_start")
	var waves := get_tree().get_nodes_in_group("waves")
	_check(waves.size() == level.WAVES.size(), "waves missing")
	# stand in the first wave zone for one period: the crest must reach and hurt
	var w: Array = level.WAVES[0]
	_place(player, Vector2(w[0] + 120, level.GY - 5))
	player.invuln = 0.0
	var h0: int = player.hearts
	var seen_x := []
	for k in int(w[2] * 60) + 30:
		await get_tree().physics_frame
		if waves[0].visible:
			seen_x.append(int(waves[0].global_position.x))
		if player.hearts < h0:
			break
	print("LEVEL5 wave: hearts ", h0, "->", player.hearts, " crest x from ", seen_x.slice(0, 1), " to ", seen_x.slice(-1))
	_check(seen_x.size() > 10 and seen_x[0] > seen_x[-1], "wave crest does not roll")
	_check(player.hearts == h0 - 1, "wave did not hurt a hero standing on the sand")
	player.hearts = 3
	# jumping over the crest avoids it
	await _wait(1.8)
	player.invuln = 0.0
	_place(player, Vector2(w[0] + 120, level.GY - 5))
	h0 = player.hearts
	var jumped := false
	for k in int(w[2] * 60) + 30:
		await get_tree().physics_frame
		player.invuln = 0.0
		if waves[0].visible and not jumped and waves[0].global_position.x - player.global_position.x < 150.0 and waves[0].global_position.x > player.global_position.x:
			Input.action_press("jump")
			jumped = true
		if jumped and player.velocity.y > 0.0:
			Input.action_release("jump")
	Input.action_release("jump")
	print("LEVEL5 wave jumped: ", jumped, " hearts ", h0, "->", player.hearts)
	_check(jumped and player.hearts == h0, "jumping over the wave still hurt")
	await _shot("18_level5_wave")
	# a boat moves and carries the hero
	var boats := get_tree().get_nodes_in_group("boats")
	_check(boats.size() == level.BOATS.size(), "boats missing")
	for bt in boats:   # v0.11.1: a flush deck stands exactly at quay height (a deck 4 px up was walked through)
		var dcs: CollisionShape2D = bt.get_child(0)
		var deck_top: float = bt.global_position.y + dcs.position.y - (dcs.shape as RectangleShape2D).size.y / 2.0
		_check(absf(deck_top - level.GY) < 0.5, "level 5: boat deck top %.1f is not at quay height" % deck_top)
	if boats.size() > 0:
		var b: Node2D = boats[0]
		_place(player, b.global_position + Vector2(0, -40))
		await _wait(0.5)
		var x0 := player.global_position.x
		var bx0 := b.global_position.x
		await _wait(0.6)
		print("LEVEL5 boat: dx=", int(b.global_position.x - bx0), " hero dx=", int(player.global_position.x - x0))
		_check(absf(b.global_position.x - bx0) > 20.0 and absf((player.global_position.x - x0) - (b.global_position.x - bx0)) < 25.0, "boat does not carry the hero")
	await _shot("19_level5_boat")
	await _finish_level(level, player, 5)


## v0.2 level 6 "Chalus at night": a rock warns + falls on a hero who stays; the timed
## tunnel run sends you back without losing a heart, and succeeds at the exit.
func _level6_checks() -> void:
	var level = await _load_level(6)
	if level == null:
		return
	_stretch_checks(level, 6, 16500.0)
	var player: CharacterBody2D = level.player
	_check(level.NIGHT and player.has_node("NightLight") and level.look.get("night", false), "night: no soft light around Naghi")
	await _shot("20_level6_start")
	var rocks := get_tree().get_nodes_in_group("rocks")
	_check(rocks.size() == level.ROCKS.size(), "rocks missing")
	var r: Array = level.ROCKS[0]
	_place(player, Vector2(r[0], level.GY - 5))
	player.invuln = 0.0
	var h0: int = player.hearts
	for k in int(r[1] * 60) + 60:
		await get_tree().physics_frame
		if player.hearts < h0:
			break
	print("LEVEL6 rock: drops=", rocks[0].get_meta("drops"), " hearts ", h0, "->", player.hearts)
	_check(player.hearts == h0 - 1, "falling rock did not hit a hero standing under it")
	player.hearts = 3
	await _wait(1.0)
	# timed run: fail = back to the start, no heart lost
	var t: Array = level.TIMED[0]
	_place(player, Vector2(t[0] - 100, level.GY - 5))
	Input.action_press("move_right")
	await _wait(0.5)
	Input.action_release("move_right")
	_check(level.timed_active == 0, "timed run did not start at the tunnel mouth")
	await _shot("21_level6_tunnel")
	h0 = player.hearts
	level.timed_left = 0.3
	await _wait(0.6)
	print("LEVEL6 timed fail: fails=", level.timed_fails, " x=", int(player.global_position.x), " hearts ", h0, "->", player.hearts)
	_check(level.timed_fails == 1 and player.global_position.x < t[0] and player.hearts == h0, "timed run fail did not reset fairly")
	level.start_timed(0)
	_place(player, Vector2(t[1] + 20, level.GY - 5))
	await _wait(0.3)
	_check(level.timed_done[0] and level.timed_active == -1, "timed run not completed at the exit")
	await _finish_level(level, player, 6)


## v0.2 level 7 "Tehran": the big goose takes three stomps, then the gate opens.
func _level7_checks() -> void:
	var level = await _load_level(7)
	if level == null:
		return
	_stretch_checks(level, 7, 17000.0)
	var player: CharacterBody2D = level.player
	await _shot("22_level7_start")
	var boss = level.boss
	_check(boss != null, "boss missing")
	if boss:
		_place(player, Vector2(level.BOSS[0] + 100, level.GY - 5))
		await _wait(1.5)
		await _shot("23_level7_boss")
		for k in 3:
			await _wait(1.6)   # dizzy time
			_place(player, boss.global_position + Vector2(0, -330))
			player.velocity = Vector2(0, 300)
			for f in 50:
				player.invuln = 5.0
				await get_tree().physics_frame
				if boss.hits_taken > k:
					break
		print("LEVEL7 boss: hits=", boss.hits_taken, " dead=", boss.dead)
		_check(boss.hits_taken == 3 and boss.dead, "boss did not take three stomps")
		await _wait(2.0)
		_check(get_tree().get_nodes_in_group("boss_gate").is_empty(), "boss gate did not open")
	await _finish_level(level, player, 7)
	await _shot("24_level7_victory")


## v0.3 level 8 "Haraz road": a headwind slows the hero; the warp pipe leads to the cellar
## (bonus coins, not part of the total) and the exit pipe brings him back next to the entry.
func _level8_checks() -> void:
	var level = await _load_level(8)
	if level == null:
		return
	_stretch_checks(level, 8, 16000.0)
	var player: CharacterBody2D = level.player
	await _shot("25_level8_start")
	_check(level.WINDS.size() >= 3 and level.GOAL_SPRITE.ends_with("goal_khavar.png"), "level 8 wind / goal vehicle missing")
	# wait for a gust in zone 1, then run right into it
	var z: Array = level.WINDS[0]
	_place(player, Vector2(z[0] + 200, level.GY - 5))
	var tries := 0
	while tries < 300 and absf(player.wind) < 1.0:
		tries += 1
		await get_tree().physics_frame
	Input.action_press("move_right")
	await _wait(0.4)
	var v := player.velocity.x
	Input.action_release("move_right")
	print("LEVEL8 wind=", int(player.wind), " run speed in headwind=", int(v))
	_check(player.wind < -100.0 and v < player.RUN_SPEED - 100.0 and v > 60.0, "headwind did not slow the hero (wind %d, v %d)" % [int(player.wind), int(v)])
	await _shot("26_level8_wind")
	# pipe round trip
	var px: float = level.PIPES[0][0]
	_place(player, Vector2(px, level.GY - 160))
	await _wait(0.5)
	_check(level.hud.btn_down.visible, "down button not shown on the pipe")
	var t0: int = level.total_coins
	Input.action_press("move_down")
	await _wait(0.9)
	Input.action_release("move_down")
	print("LEVEL8 pipe: in_room=", level.in_room, " x=", int(player.global_position.x))
	_check(level.in_room == 0 and player.global_position.x > level.LEVEL_END, "pipe did not lead to the cellar")
	await _wait(0.4)
	await _shot("27_level8_cellar")
	var b0: int = level.bonus_coins
	var rx: float = level._rooms_x[0]
	_place(player, Vector2(rx + 300, level.GY - 5))
	Input.action_press("move_right")
	await _wait(1.6)
	Input.action_release("move_right")
	print("LEVEL8 cellar bonus ", b0, " -> ", level.bonus_coins, " total ", t0, " -> ", level.total_coins)
	_check(level.bonus_coins > b0 and level.total_coins == t0, "cellar coins wrong")
	var ex: Dictionary = level._pipes[1]
	_place(player, Vector2(ex.x, ex.top - 10))
	await _wait(0.4)
	Input.action_press("move_down")
	await _wait(0.9)
	Input.action_release("move_down")
	print("LEVEL8 back: in_room=", level.in_room, " x=", int(player.global_position.x))
	_check(level.in_room == -1 and absf(player.global_position.x - (px + 180.0)) < 100.0, "exit pipe did not bring the hero back")
	await _finish_level(level, player, 8)
	await _shot("28_level8_victory")


## v0.3 level 9 "desert": oil slicks keep the slide going; traffic drives and has a roof.
func _level9_checks() -> void:
	var level = await _load_level(9)
	if level == null:
		return
	_stretch_checks(level, 9, 16000.0)
	var player: CharacterBody2D = level.player
	await _shot("29_level9_start")
	var o: Array = level.OIL[0]
	_place(player, Vector2(o[0] - 150, level.GY - 5))
	player.velocity.x = player.RUN_SPEED
	Input.action_press("move_right")
	await _wait(0.45)
	Input.action_release("move_right")
	await _wait(0.35)
	var slide := player.velocity.x
	print("LEVEL9 oil: grip=", player.grip, " speed 0.35 s after letting go=", int(slide))
	_check(player.grip < 0.5 and slide > 150.0, "oil did not make the hero slide")
	var cars := get_tree().get_nodes_in_group("traffic")
	_check(cars.size() == level.TRAFFIC.size(), "traffic missing")
	if cars.size() > 0:
		var c: Node2D = cars[0]
		var x0 := c.global_position.x
		await _wait(1.5)
		print("LEVEL9 car moved ", int(x0 - c.global_position.x))
		_check(absf(c.global_position.x - x0) > 50.0, "car does not drive")
		_place(player, Vector2(c.global_position.x + 600, level.GY - 5))
		await _wait(0.2)
		await _shot("30_level9_traffic")
	await _finish_level(level, player, 9)
	await _shot("31_level9_victory")


## v0.3 level 10 "highway": construction lifts move up and down and carry the hero.
func _level10_checks() -> void:
	var level = await _load_level(10)
	if level == null:
		return
	_stretch_checks(level, 10, 17000.0)
	var player: CharacterBody2D = level.player
	await _shot("32_level10_start")
	var lifts := get_tree().get_nodes_in_group("lifts")
	_check(lifts.size() == level.LIFTS.size() and lifts.size() > 0, "lifts missing")
	if lifts.size() > 0:
		var lf: Node2D = lifts[0]
		_place(player, lf.global_position + Vector2(0, -40))
		await _wait(0.4)
		var y0 := player.global_position.y
		var ly0 := lf.global_position.y
		await _wait(1.6)
		print("LEVEL10 lift dy=", int(lf.global_position.y - ly0), " hero dy=", int(player.global_position.y - y0))
		_check(absf(lf.global_position.y - ly0) > 60.0 and absf((player.global_position.y - y0) - (lf.global_position.y - ly0)) < 30.0, "lift does not carry the hero")
		await _shot("33_level10_lift")
	await _finish_level(level, player, 10)
	await _shot("34_level10_victory")


## v0.4 level 11: the seagull strafes (flat sweep at head height) and can be stomped; souvenir.
func _level11_checks() -> void:
	var level = await _load_level(11)
	if level == null:
		return
	_stretch_checks(level, 11, 16500.0)
	var player: CharacterBody2D = level.player
	await _shot("35_level11_start")
	var gulls := get_tree().get_nodes_in_group("gulls")
	_check(gulls.size() == level.GULLS.size() and gulls.size() > 0, "gulls missing")
	if gulls.size() > 0:
		var g: Node2D = gulls[0]
		player.invuln = 30.0
		_place(player, Vector2(g.home.x - 450, level.GY - 5))
		await _wait(2.6)
		print("LEVEL11 gull strafes=", g.strafe_count, " y=", int(g.global_position.y))
		_check(g.strafe_count >= 1, "gull never strafed")
		await _shot("36_level11_gull")
		player.invuln = 0.0
		# stomp: drop the hero onto a gull from above
		var g2: Node2D = gulls[1]
		g2.set_physics_process(false)   # hold it still: this checks the stomp rule, not the aim
		_place(player, g2.global_position + Vector2(0, -160))
		player.velocity = Vector2(0, 300)
		await _wait(0.6)
		_check(g2.dead, "gull not knocked out by a stomp")
	# souvenir
	var sv: Node2D = level.find_child("Souvenir", true, false)
	_check(sv != null, "souvenir missing in level 11")
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 20))
		await _wait(0.4)
		_check(level.souvenir_got and Game.souvenirs.has(11), "souvenir not collected")
	await _finish_level(level, player, 11)
	await _shot("37_level11_victory")


## v0.4 level 12: a balloon rises while you stand in it and sinks back when you leave.
func _level12_checks() -> void:
	var level = await _load_level(12)
	if level == null:
		return
	_stretch_checks(level, 12, 17000.0)
	var player: CharacterBody2D = level.player
	await _shot("38_level12_start")
	var bs := get_tree().get_nodes_in_group("balloons")
	_check(bs.size() == level.BALLOONS.size() and bs.size() > 0, "balloons missing")
	if bs.size() > 0:
		var b: Node2D = bs[0]
		var y0 := b.global_position.y
		_place(player, b.global_position + Vector2(0, -30))
		await _wait(1.8)
		var rise := y0 - b.global_position.y
		print("LEVEL12 balloon rise=", int(rise), " hero above deck=", int(b.global_position.y - player.global_position.y))
		_check(rise > 150.0, "balloon does not rise")
		_check(absf(player.global_position.y - b.global_position.y) < 30.0, "balloon does not carry the hero")
		await _shot("39_level12_balloon")
		_place(player, Vector2(b.global_position.x - 300, level.GY - 5))
		await _wait(1.5)
		_check(b.global_position.y > y0 - rise + 60.0, "balloon does not sink back")
	await _finish_level(level, player, 12)
	await _shot("40_level12_victory")


## v0.5 level 13: chasers wake when you pass their trigger and close in when you stop; a stomp
## makes one dizzy (it gets up again); guards aim and fire corks.
func _level13_checks() -> void:
	var level = await _load_level(13)
	if level == null:
		return
	_stretch_checks(level, 13, 16500.0)
	var player: CharacterBody2D = level.player
	await _shot("41_level13_start")
	var goons := get_tree().get_nodes_in_group("goons")
	_check(goons.size() == level.GOONS.size(), "goons missing")
	var ch: Node2D = goons[0]
	player.invuln = 60.0
	_place(player, Vector2(1500, level.GY - 5))
	await _wait(0.3)
	_check(ch.chasing, "chaser did not wake")
	var d0: float = player.global_position.x - ch.global_position.x
	await _wait(2.0)
	var d1: float = player.global_position.x - ch.global_position.x
	print("LEVEL13 chaser gap ", int(d0), " -> ", int(d1))
	_check(d1 < d0 - 300.0, "chaser does not close in")
	await _shot("42_level13_chase")
	ch.knock_out(null)
	_check(ch.dizzy > 0.0 and not ch.dead, "chaser should be dizzy, not gone")
	var gd: Node2D = goons[2]
	_place(player, Vector2(gd.global_position.x - 500, level.GY - 5))
	await _wait(3.6)
	print("LEVEL13 guard shots=", gd.shots)
	_check(gd.shots >= 1, "guard never fired")
	await _shot("43_level13_guard")
	player.invuln = 0.0
	await _finish_level(level, player, 13)
	await _shot("44_level13_victory")


## v0.5 level 14: the blaster pickup gives ammo, a fire button, and a shot knocks out a guard.
func _level14_checks() -> void:
	var level = await _load_level(14)
	if level == null:
		return
	_stretch_checks(level, 14, 17000.0)
	var player: CharacterBody2D = level.player
	player.invuln = 60.0
	_place(player, Vector2(level.BLASTERS[0][0] - 60, level.GY - 5))
	await _wait(0.6)
	_check(level.ammo == level.AMMO_PACK, "blaster pickup gave no ammo")
	_check(level.hud.btn_shoot.visible, "fire button not shown")
	var gd: Node2D = get_tree().get_nodes_in_group("goons")[0]
	gd.set_physics_process(false)
	_place(player, Vector2(gd.global_position.x - 450, level.GY - 5))
	player.sprite.flip_h = false
	await _wait(0.3)
	Input.action_press("shoot")
	await _wait(0.1)
	Input.action_release("shoot")
	await _wait(0.8)
	print("LEVEL14 ammo=", level.ammo, " guard dead=", gd.dead)
	_check(gd.dead and level.ammo == level.AMMO_PACK - 1, "cork shot did not knock out the guard")
	await _shot("45_level14_shot")
	player.invuln = 0.0
	await _finish_level(level, player, 14)
	await _shot("46_level14_victory")


## v0.6 level 15 "سبلان": ice keeps you sliding; the ram telegraphs (>= 0.7 s) before it charges,
## charges along the ground toward you, never leaves its patch, and a stomp knocks it out.
func _level15_checks() -> void:
	var level = await _load_level(15)
	if level == null:
		return
	_stretch_checks(level, 15, 17000.0)
	var player: CharacterBody2D = level.player
	await _shot("47_level15_start")
	player.invuln = 60.0
	# ice: let go of the stick at full speed and measure the stop distance, on snow and on ice
	var stops := []
	for x0 in [400.0, float(level.ICE[0][0]) + 60.0]:
		_place(player, Vector2(x0, level.GY - 5))
		await _wait(0.2)
		player.velocity = Vector2(player.RUN_SPEED, 0)
		await get_tree().physics_frame
		var sx: float = player.global_position.x
		await _wait(1.2)
		stops.append(player.global_position.x - sx)
	print("LEVEL15 stop distance snow=", int(stops[0]), " ice=", int(stops[1]))
	_check(stops[1] > stops[0] * 2.5 and stops[1] > 150.0, "ice does not slide")
	# every ram's patch stays on solid ground (no ram can run into a pit)
	var rams := get_tree().get_nodes_in_group("rams")
	_check(rams.size() == level.RAMS.size() and rams.size() > 0, "rams missing")
	for r in rams:
		var ok := false
		for seg in level.GROUND:
			if r.patrol_min >= seg[0] + 40.0 and r.patrol_max <= seg[1] - 40.0:
				ok = true
		_check(ok, "ram patch %d..%d not on one ground segment" % [int(r.patrol_min), int(r.patrol_max)])
	# telegraph then charge toward Naghi
	var ram: Node2D = rams[0]
	_place(player, Vector2(ram.global_position.x + 420.0, level.GY - 5))
	var x_start: float = ram.global_position.x
	var saw_tele := false
	var t := 0.0
	while t < 4.0 and ram.charges == 0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if ram.state == "tele":
			saw_tele = true
	await _wait(0.35)
	print("LEVEL15 ram tele=", saw_tele, " tele_time=", snappedf(ram.tele_time, 0.01), " charges=", ram.charges, " moved=", int(ram.global_position.x - x_start))
	_check(saw_tele and ram.tele_time >= 0.7, "ram charged without a telegraph")
	_check(ram.charges >= 1 and ram.global_position.x - x_start > 120.0, "ram did not charge toward Naghi")
	await _shot("48_level15_ram")
	await _wait(1.5)
	_check(ram.global_position.x <= ram.patrol_max + 0.5, "ram left its patch")
	# stomp from above knocks it out
	var r2: Node2D = rams[1]
	r2.set_physics_process(false)
	_place(player, r2.global_position + Vector2(0, -190))
	player.velocity = Vector2(0, 300)
	await _wait(0.6)
	r2.set_physics_process(true)
	await _wait(0.1)
	_check(r2.dead, "ram not knocked out by a stomp")
	# souvenir: Sabalan honey
	var sv: Node2D = level.find_child("Souvenir", true, false)
	_check(sv != null, "souvenir missing in level 15")
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 20))
		await _wait(0.4)
		_check(level.souvenir_got and Game.souvenirs.has(15), "souvenir 15 not collected")
	player.invuln = 0.0
	await _finish_level(level, player, 15)
	await _shot("49_level15_victory")


## v0.6 level 16 "سرعین": a geyser steams (warning) before it erupts, the eruption launches Naghi
## high, and the wall that cannot be jumped is passed with its geyser.
func _level16_checks() -> void:
	var level = await _load_level(16)
	if level == null:
		return
	_stretch_checks(level, 16, 17000.0)
	var player: CharacterBody2D = level.player
	await _shot("50_level16_start")
	player.invuln = 60.0
	var gx: float = level.GEYSERS[0][0]
	_place(player, Vector2(gx, level.GY - 5))
	var warn_t := 0.0
	var top_y: float = player.global_position.y
	var t := 0.0
	var n0: int = level.geyser_launches
	var shot_taken := false
	while t < 4.5:
		await get_tree().physics_frame
		var dt := get_physics_process_delta_time()
		t += dt
		var st: String = level.geyser_state(0)
		if st == "warn" and level.geyser_launches == n0:
			warn_t += dt
		top_y = minf(top_y, player.global_position.y)
		if level.geyser_launches > n0 and not shot_taken and player.velocity.y > -900.0:
			shot_taken = true
			await _shot("51a_level16_eruption")   # mid-air above the water column
		if level.geyser_launches > n0 and player.is_on_floor() and t > 1.0:
			break
	print("LEVEL16 geyser warn=", snappedf(warn_t, 0.01), " launches=", level.geyser_launches - n0, " rise=", int(level.GY - top_y))
	_check(level.geyser_launches > n0, "geyser did not launch Naghi")
	_check(warn_t >= 0.8, "geyser erupted without a steam warning")
	_check(level.GY - top_y > 420.0, "geyser launch too weak")
	_check(player.hearts == 3, "geyser hurt Naghi")
	await _shot("51_level16_geyser")
	# the tall wall: only its geyser gets you over (hold right and keep hopping)
	var wall: Array = level.CRATES[0]
	_place(player, Vector2(float(wall[0]) - 300.0, level.GY - 5))
	Input.action_press("move_right")
	t = 0.0
	while t < 6.0 and player.global_position.x < float(wall[0]) + 80.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if player.is_on_floor() and player.is_on_wall():
			Input.action_press("jump")
		elif player.velocity.y > 0.0:
			Input.action_release("jump")
	Input.action_release("move_right")
	Input.action_release("jump")
	print("LEVEL16 wall passed=", player.global_position.x > float(wall[0]) + 80.0, " after ", snappedf(t, 0.1), "s")
	_check(player.global_position.x > float(wall[0]) + 80.0, "could not get over the geyser wall")
	var sv: Node2D = level.find_child("Souvenir", true, false)
	_check(sv != null, "souvenir missing in level 16")
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 20))
		await _wait(0.4)
		_check(level.souvenir_got and Game.souvenirs.has(16), "souvenir 16 not collected")
	player.invuln = 0.0
	await _finish_level(level, player, 16)
	await _shot("52_level16_victory")


## v0.6 level 17 "بازار تبریز": a carpet ferry moves and carries Naghi; a chandelier swings and
## carries him on its crown.
func _level17_checks() -> void:
	var level = await _load_level(17)
	if level == null:
		return
	_stretch_checks(level, 17, 17000.0)
	var player: CharacterBody2D = level.player
	await _shot("53_level17_start")
	player.invuln = 60.0
	var cps := get_tree().get_nodes_in_group("carpets")
	_check(cps.size() == level.CARPETS.size() and cps.size() > 0, "carpets missing")
	if cps.size() > 0:
		var cp: Node2D = cps[0]
		_place(player, cp.global_position + Vector2(0, -20))
		await _wait(0.3)
		var x0: float = cp.global_position.x
		var hx0: float = player.global_position.x
		await _wait(0.9)
		var moved: float = cp.global_position.x - x0
		print("LEVEL17 carpet moved=", int(moved), " hero moved=", int(player.global_position.x - hx0), " on=", absf(player.global_position.y - cp.global_position.y) < 30.0)
		_check(absf(moved) > 60.0, "carpet does not move")
		_check(absf(player.global_position.y - cp.global_position.y) < 30.0 and absf((player.global_position.x - hx0) - moved) < 50.0, "carpet does not carry Naghi")
		await _shot("54_level17_carpet")
	var chs := get_tree().get_nodes_in_group("chandeliers")
	_check(chs.size() == level.CHANDELIERS.size() and chs.size() > 0, "chandeliers missing")
	if chs.size() > 0:
		var ch: Node2D = chs[0]
		var xs := []
		for k in 6:
			xs.append(ch.global_position.x)
			await _wait(0.3)
		print("LEVEL17 chandelier x range=", int(xs.max() - xs.min()))
		_check(xs.max() - xs.min() > 120.0, "chandelier does not swing")
		_place(player, ch.global_position + Vector2(0, -20))
		await _wait(0.8)
		var dy: float = absf(player.global_position.y - ch.global_position.y)
		var dx: float = absf(player.global_position.x - ch.global_position.x)
		print("LEVEL17 on chandelier dy=", int(dy), " dx=", int(dx))
		_check(dy < 30.0 and dx < 70.0, "chandelier does not carry Naghi")
		await _shot("55_level17_chandelier")
	var sv: Node2D = level.find_child("Souvenir", true, false)
	_check(sv != null, "souvenir missing in level 17")
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 20))
		await _wait(0.4)
		_check(level.souvenir_got and Game.souvenirs.has(17), "souvenir 17 not collected")
	player.invuln = 0.0
	await _finish_level(level, player, 17)
	await _shot("56_level17_victory")


## v0.6 level 18 "قلعه بابک": the camera climbs above the usual sky line on the rampart; the ram
## boss telegraphs, charges, takes three stomps and the gate drops.
func _level18_checks() -> void:
	var level = await _load_level(18)
	if level == null:
		return
	_stretch_checks(level, 18, 17000.0)
	var player: CharacterBody2D = level.player
	await _shot("57_level18_start")
	# v0.6.1 popup font (Lalezar): the longest mid-game lines fit inside the toast's safe box
	var hud = level.hud
	var vr := get_viewport().get_visible_rect()
	for t in ["ایشه!", "مگه میشه؟ مگه داریم؟", "سوغاتی رو قبلاً داشتی، ایشه!", "مرحلهٔ ۱۸ — ارسباران. برو بالا!"]:
		hud.show_toast(t)
		var tw: float = hud.TOAST_FONT.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, hud.toast_fs).x
		_check(tw <= hud.toast.size.x - 20.0, "popup text wider than its box: %s" % t)
		_check(vr.encloses(hud.toast.get_global_rect()), "popup box off screen")
	print("POPUP font OK: box %d px, last size %d" % [int(hud.toast.size.x), hud.toast_fs])
	player.invuln = 60.0
	var rampart: Array = level.STONE_WALLS[level.STONE_WALLS.size() - 1]
	_place(player, Vector2(float(rampart[0]) + 60.0, float(rampart[2]) - 10.0))
	await _wait(1.0)
	print("LEVEL18 rampart hero y=", int(player.global_position.y), " camera y=", int(player.camera.global_position.y), " limit_top=", player.camera.limit_top)
	_check(player.is_on_floor() and absf(player.global_position.y - float(rampart[2])) < 6.0, "rampart is not solid")
	_check(player.camera.global_position.y < 100.0 and player.camera.limit_top < 0, "camera does not climb")
	await _shot("58_level18_rampart")
	var rr: Array = []
	for r in get_tree().get_nodes_in_group("rams"):
		if r.global_position.y < 0.0:
			rr.append(r)
	_check(rr.size() >= 1, "rampart ram missing")   # v0.12: the remix stretch repeats the rampart
	var sv: Node2D = level.find_child("Souvenir", true, false)
	_check(sv != null, "souvenir missing in level 18")
	if sv != null:
		_place(player, sv.global_position + Vector2(0, 20))
		await _wait(0.4)
		_check(level.souvenir_got and Game.souvenirs.has(18), "souvenir 18 not collected")
		await _shot("59_level18_souvenir")
	var boss = level.boss
	_check(boss != null and boss.has_method("_end_charge"), "ram boss missing")
	if boss:
		_place(player, Vector2(level.BOSS[0] + 100, level.GY - 5))
		var saw_tele := false
		var t := 0.0
		while t < 5.0 and boss.charges == 0:
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			player.invuln = 5.0
			if boss.state == "tele":
				saw_tele = true
		print("LEVEL18 boss tele=", saw_tele, " charges=", boss.charges)
		_check(saw_tele and boss.charges >= 1, "ram boss never telegraphed + charged")
		if shots_dir != "":   # frame the shot: Naghi a short way from the ram so both are on screen
			var mid_x: float = (float(level.BOSS[0]) + float(level.BOSS[1])) * 0.5
			var side := 320.0 if boss.global_position.x < mid_x else -320.0
			_place(player, Vector2(boss.global_position.x + side, level.GY - 5))
			player.invuln = 5.0
			for _f in 3:
				await get_tree().physics_frame
		await _shot("60_level18_boss")
		var tries := 0
		while boss.hits_taken < 3 and tries < 8:   # it charges fast: a drop can miss, then try again
			tries += 1
			var before: int = boss.hits_taken
			await _wait(1.6)
			_place(player, boss.global_position + Vector2(0, -330))
			player.velocity = Vector2(0, 300)
			for f in 50:
				player.invuln = 5.0
				await get_tree().physics_frame
				if boss.hits_taken > before:
					break
		print("LEVEL18 boss: hits=", boss.hits_taken, " dead=", boss.dead, " drops=", tries)
		_check(boss.hits_taken == 3 and boss.dead, "ram boss did not take three stomps")
		await _wait(2.0)
		_check(get_tree().get_nodes_in_group("boss_gate").is_empty(), "boss gate did not open")
	player.invuln = 0.0
	await _finish_level(level, player, 18)
	await _shot("61_level18_victory")


## rule kept since 0.1.1: no brick right above the run-up of a pit (>= 150 px clear before the edge)
func _brick_rule_check() -> void:
	for n in range(1, Game.LEVEL_COUNT + 1):
		Game.goto_level(n)
		await _wait(0.4)
		var level := get_tree().current_scene
		for i in range(level.GROUND.size() - 1):
			var edge: float = level.GROUND[i][1]
			for b in level.BRICKS:
				_check(not (b[0] + 55.0 > edge - 110.0 - 150.0 and b[0] - 55.0 < edge + 20.0),
					"L%d brick at x=%d over the run-up of pit %d" % [n, b[0], i + 1])


func _wide_gap_near(level: Node, x: float) -> Array:
	for i in range(level.GROUND.size() - 1):
		var a: float = level.GROUND[i][1]
		var b: float = level.GROUND[i + 1][0]
		if b - a > 300.0 and x >= a - 160.0 and x <= b:
			return [a, b]
	return []


## v0.11: the river water wheel standing in a wide gap (level 33), or {}.
func _wheel_for(level: Node, gap: Array) -> Dictionary:
	if not ("_wheels" in level):
		return {}
	for w in level._wheels:
		if float(w.cx) > gap[0] and float(w.cx) < gap[1]:
			return w
	return {}


## v0.11: the tide of a wide gap that is a tidal bay (level 34), or {}.
func _tide_for(level: Node, gap: Array) -> Dictionary:
	if gap.is_empty() or not ("_tides" in level):
		return {}
	return level.tide_of((float(gap[0]) + float(gap[1])) / 2.0)


func _mover_for(gap: Array) -> Node2D:
	for m in get_tree().get_nodes_in_group("boats") + get_tree().get_nodes_in_group("carts") + get_tree().get_nodes_in_group("flocks"):
		if m.is_in_group("flocks") and absf(float(get_tree().current_scene.flock_of(m).y0) - float(get_tree().current_scene.flock_of(m).y1)) > 1.0:
			continue   # v0.12: a flock that lifts up to a ledge is not a gap crossing
		if m.global_position.x > gap[0] - 200.0 and m.global_position.x < gap[1] + 200.0:
			return m
	return null


## Simple auto-player: holds right and jumps at pits, walls and geese. Damage is
## disabled so this only checks the level geometry can be completed.
func _bot_playthrough(n: int) -> void:
	if n == 1:
		await _v15_checks()
	Game.goto_level(n)
	await _wait(0.6)
	var level := get_tree().current_scene
	var player: CharacterBody2D = level.player
	_remix_checks(level, n)
	_roller_zone_checks(level, n)
	_look_checks(level, n)
	Engine.time_scale = 4.0
	# deterministic pit-jump check: run up to each pit edge and jump late
	for i in range(level.GROUND.size() - 1):
		var edge: float = level.GROUND[i][1]
		var bridged := false
		for cr in level.CRUMBLES:
			if cr[0] > edge and cr[0] < level.GROUND[i + 1][0]:
				bridged = true
		if level.GROUND[i + 1][0] - edge > 300.0:
			bridged = true   # wide gap: only a boat / cart crosses it (bot run below)
		if bridged:   # crumbling-plank bridge: checked by a full run-across below instead
			continue
		player.global_position = Vector2(edge - 110, level.GY - 5)
		player.velocity = Vector2(player.RUN_SPEED, 0)
		player.spawn_point = player.global_position
		var h0: int = player.hearts
		Input.action_press("move_right")
		var frames := 0
		while player.global_position.x < edge - 22 and frames < 600:
			frames += 1
			player.invuln = 5.0
			if player.is_on_wall() and player.is_on_floor():
				Input.action_press("jump")
			elif player.velocity.y > 0.0:
				Input.action_release("jump")
			await get_tree().physics_frame
		Input.action_release("jump")
		await get_tree().physics_frame
		Input.action_press("jump")
		player.invuln = 5.0
		await _wait(0.5)
		Input.action_release("jump")
		await _wait(0.6)
		Input.action_release("move_right")
		var ok: bool = player.hearts == h0 and player.global_position.x > level.GROUND[i + 1][0]
		print("PIT L", n, " ", i + 1, " edge=", edge, " cleared=", ok, " landed_x=", int(player.global_position.x))
		_check(ok, "pit %d not jumpable" % (i + 1))
		player.hearts = 3
		await _wait(0.3)
	player.global_position = Vector2(220, level.GY - 5)
	player.spawn_point = player.global_position
	player.velocity = Vector2.ZERO
	for cpa in get_tree().get_nodes_in_group("checkpoints"):   # v0.12: the pit checks above touched some flags
		cpa.remove_meta("done")
	await _wait(0.3)
	Input.action_press("move_right")
	var t := 0.0
	var holding := 0.0
	var last_x := 0.0
	var stuck := 0.0
	var falls := [0]
	var dash_used := false
	var dash_hold := 0.0
	var ch_dir := 1.0
	var wj_cool := 0.0
	player.hurt.connect(func(_h):
		falls[0] += 1
		print("BOT hurt at x=", int(player.global_position.x), " hearts=", player.hearts))
	while t < 420.0 and not level.finished:   # v0.12: the remixed levels are ~1.8x longer  # bot is clumsy at crate stacks right before pits
		await get_tree().physics_frame
		var dt := get_physics_process_delta_time()
		t += dt
		player.invuln = 5.0
		if player.hearts < 3:
			player.hearts = 3
		var x := player.global_position.x
		var want := false
		if player.is_on_floor():
			var ahead := x + 60.0
			var over_pit := true
			for seg in level.GROUND:
				if ahead >= seg[0] and ahead <= seg[1]:
					over_pit = false
			if "_columns" in level and level.on_column(ahead):
				over_pit = false   # v0.12: a fallen column is a bridge
			if over_pit or player.is_on_wall():
				want = true
			for g in get_tree().get_nodes_in_group("geese"):
				if is_instance_valid(g) and g.global_position.x - x > 0 and g.global_position.x - x < 170 and absf(g.global_position.y - player.global_position.y) < 60:
					want = true
		# v0.2: wide sea / river gaps are crossed on a boat or cart: wait at the shore for the
		# deck, board it (walk on a flush boat deck, hop onto a higher cart), ride standing
		# still, step off when the deck reaches the far shore.
		var waiting := false
		var gap := _wide_gap_near(level, x)
		var mv: Node2D = _mover_for(gap) if not gap.is_empty() else null
		var wh: Dictionary = _wheel_for(level, gap) if not gap.is_empty() else {}
		var tdz: Dictionary = _tide_for(level, gap)
		if not tdz.is_empty() and not player.swimming:
			# v0.11: a tidal bay: wait on the quay for low water, then run the sandbars, hopping the
			# channels and the steps (swimming, if the flood catches it, is the swim logic below)
			want = false
			Input.action_release("move_left")
			if player.is_on_floor() and x < gap[0]:
				if x < gap[0] - 60.0:
					Input.action_press("move_right")
				elif level.tide_state(tdz) == "low" and level.tide_low_left(tdz) > float(tdz.period) * level.TIDE_LOW_HOLD - 1.5:
					Input.action_press("move_right")
					if not tdz.has("bot_go"):
						tdz["bot_go"] = true
						print("BOT tide bay ", int(gap[0]), ": low water, go (t=", snappedf(t, 0.1), ")")
				else:
					Input.action_release("move_right")
					waiting = true
			else:
				Input.action_press("move_right")
				if player.is_on_floor() and (level.tide_floor_y(x + 70.0) > player.global_position.y + 20.0 or x + 70.0 > gap[1] or player.is_on_wall()):
					want = true
		elif not wh.is_empty():
			# v0.11: a river water wheel: wait on the bank, jump into a bucket climbing out of the
			# water, ride still over the top, walk off on the far bank before it dips again
			want = false
			var rb: Node2D = level.bucket_under_player()
			if rb != null:
				var ang: float = level.wheel_bucket_angle(wh, wh.buckets.find(rb))
				if ang > TAU - 0.5 or ang < 0.1:
					Input.action_press("move_right")
				else:
					Input.action_release("move_right")
					waiting = true
			elif player.is_on_floor() and x < gap[0] + 5.0:
				if x < gap[0] - 45.0:
					Input.action_press("move_right")
				else:
					Input.action_release("move_right")
					waiting = true
					for k in wh.buckets.size():
						var a: float = level.wheel_bucket_angle(wh, k)
						var ksp: float = 12.0 / float(wh.period)   # v0.11.1: the window was tuned for a 12 s turn
						if a > PI - 0.14 * ksp and a < PI - 0.02 * ksp:
							Input.action_press("move_right")
							want = true
			elif not player.is_on_floor():
				Input.action_release("move_left")
				Input.action_release("move_right")
				if x > float(wh.cx):
					Input.action_press("move_right")
				else:
					var best: Node2D = null
					for bb in wh.buckets:
						if bb.global_position.x < float(wh.cx) and bb.global_position.y > player.global_position.y - 40.0 and (best == null or absf(bb.global_position.x - x) < absf(best.global_position.x - x)):
							best = bb
					if best != null and x < best.global_position.x - 25.0:
						Input.action_press("move_right")
					elif best != null and x > best.global_position.x + 25.0:
						Input.action_press("move_left")
			else:
				Input.action_release("move_left")
				Input.action_press("move_right")
		elif mv != null:
			want = false
			var py := player.global_position.y
			var riding: bool = x >= gap[0] + 5.0 and absf(py - mv.global_position.y) < 14.0 and absf(mv.global_position.x - x) < 115.0 and absf(player.velocity.y) < 200.0
			if mv.is_in_group("flocks") and player.is_on_floor() and absf(py - mv.global_position.y) < 30.0 and absf(mv.global_position.x - x) < level.FLOCK_W / 2.0 + 5.0:
				riding = true   # v0.12: a flock bowing up on its flight leaves the feet a frame behind
			if riding:
				Input.action_release("move_left")   # v0.12: let go of the air steering once on the deck
				if mv.global_position.x + 100.0 >= gap[1] + 20.0 or x > gap[1] - 30.0:   # deck reaches the far shore
					Input.action_press("move_right")
				else:
					Input.action_release("move_right")
					waiting = true
			elif player.is_on_floor() and x < gap[0] and x > gap[0] - 110.0:
				if mv.is_in_group("flocks"):
					# v0.12: wait for the flock to gather, then hop onto it from the edge
					if level.flock_of(mv).state != "rest":
						Input.action_release("move_right")
						waiting = true
					else:
						Input.action_press("move_right")
						want = x > gap[0] - 95.0
				elif mv.global_position.x - 100.0 <= x + 10.0 and mv.global_position.x + 100.0 >= gap[0] + 30.0:
					Input.action_press("move_right")
					want = mv.global_position.y < level.GY - 20.0   # hop onto a raised cart bed
				else:
					Input.action_release("move_right")
					waiting = true
			elif not player.is_on_floor() and x > gap[0] - 20.0 and x < gap[1]:
				# steer in the air toward the deck
				Input.action_release("move_left")
				if x > mv.global_position.x + 30.0:
					Input.action_release("move_right")
					Input.action_press("move_left")
				elif x < mv.global_position.x - 40.0:
					Input.action_press("move_right")
				else:
					Input.action_release("move_right")
			else:
				Input.action_release("move_left")
				Input.action_press("move_right")
		else:
			Input.action_release("move_left")
			Input.action_press("move_right")
		# v0.12 level 44: a toppling column: wait at the edge until it lies across the gap
		if mv == null and not gap.is_empty() and "_columns" in level and player.is_on_floor() and x < gap[0] and x > gap[0] - (300.0 if player.bike else 110.0):
			var col: Dictionary = level.column_for(float(gap[0]), float(gap[1]))
			if not col.is_empty() and col.state != "down":
				Input.action_release("move_right")
				want = false
				waiting = true
				if player.bike:
					Input.action_press("move_left")   # the bike rolls on by itself: brake
		# v0.13 world 12: vines. Hanging: hold right (pump) and let go with a jump once swung forward;
		# at a vine gap: run to the edge and jump at it, holding right.
		if "_ropes" in level and not level._ropes.is_empty():
			if not player.rope.is_empty():
				want = false
				Input.action_release("move_left")
				Input.action_press("move_right")
				var nxt: Dictionary = level.rope_after(float(player.rope.pivot.x))
				var chain: bool = not nxt.is_empty() and float(nxt.pivot.x) - float(player.rope.pivot.x) < 400.0
				if player.rope_th >= (0.3 if chain else 0.45) and player.rope_w > 0.0:
					want = true
			elif not gap.is_empty() and player.is_on_floor() and x < float(gap[0]) and x > float(gap[0]) - 140.0:
				var rnear: Dictionary = level.rope_after(float(gap[0]) - 10.0)
				if not rnear.is_empty() and float(rnear.pivot.x) < float(gap[1]):
					Input.action_release("move_left")
					Input.action_press("move_right")
					want = x > float(gap[0]) - 28.0
		# v0.12 level 46: a garden swing: wait on the bank edge, jump as the seat comes to its near end,
		# ride still, walk off onto the far bank at its far end
		var swg: Dictionary = level.swing_for(float(gap[0]), float(gap[1])) if not gap.is_empty() and "_swings" in level else {}
		if not swg.is_empty():
			want = false
			var seat: Vector2 = level.swing_seat(swg)
			var on_seat: bool = player.is_on_floor() and absf(player.global_position.y - seat.y) < 20.0 and absf(x - seat.x) < level.SWING_SEAT_W / 2.0 + 6.0
			Input.action_release("move_left")
			if on_seat:
				if seat.x > float(gap[1]) - 60.0 or x > float(gap[1]) + 5.0:
					Input.action_press("move_right")
				else:
					Input.action_release("move_right")
					waiting = true
			elif player.is_on_floor() and x < float(gap[0]) + 5.0:
				if x < float(gap[0]) - 30.0:
					Input.action_press("move_right")
				else:
					Input.action_release("move_right")
					if player.velocity.x > 60.0 or x > float(gap[0]) - 15.0:   # v0.12: landed on a short bank still running: brake, step back
						Input.action_press("move_left")
					waiting = true
					var tn: float = level.swing_to_near(swg)
					if tn > 0.45 and tn < 0.55:
						want = true
			elif player.is_on_floor():
				Input.action_press("move_right")
			else:
				# in the air: drift toward the seat as it arrives
				var s2: Vector2 = level.swing_seat(swg, 0.15)
				if x < s2.x - 50.0 and x < float(gap[1]) - 60.0:
					Input.action_press("move_right")
				else:
					Input.action_release("move_right")
		# v0.11 level 37: a timed anti-gravity beam ahead: wait on the edge until it has just come on
		if player.is_on_floor() and "_beams" in level:
			for bm in level._beams:
				if float(bm.period) > 0.0 and float(bm.x0) - x > -10.0 and float(bm.x0) - x < 160.0 and not level._over_ground(float(bm.x0) + 120.0):
					if level.beam_on_left(bm) < (float(bm.x1) - float(bm.x0)) / 390.0 + 1.0:
						Input.action_release("move_right")
						want = false
						waiting = true
		for bs in get_tree().get_nodes_in_group("boss"):
			if is_instance_valid(bs) and not bs.dead and player.is_on_floor() and absf(bs.global_position.x - x) < 260.0:
				want = true
		# v0.7: a wide gap with no boat/cart is a DASH gap: jump at the edge, dash near the apex
		if mv == null and not gap.is_empty() and player.can_dash:
			if player.is_on_floor():
				want = x >= gap[0] - 70.0 and x < gap[0]
				dash_used = false
			elif not dash_used and x > gap[0] - 40.0 and player.velocity.y > -260.0:
				Input.action_press("dash")
				dash_used = true
				dash_hold = 0.06
		if dash_hold > 0.0:
			dash_hold -= dt
			if dash_hold <= 0.0:
				Input.action_release("dash")
		# v0.7: a wall-jump chimney: jump at the tall wall, then kick from wall to wall until above it
		var ch: Array = []
		for c in level.CHIMNEYS:
			if x >= c[0] - 30.0 and x <= c[1] + 30.0 and player.global_position.y > c[2] - 20.0:
				ch = c
		if not ch.is_empty():
			want = false
			wj_cool = maxf(wj_cool - dt, 0.0)
			if player.is_on_floor():
				ch_dir = 1.0
				if x > ch[0] + 20.0:
					want = true
			elif player.wall_dir != 0.0 and wj_cool <= 0.0:
				if Input.is_action_pressed("jump"):
					Input.action_release("jump")
				else:
					Input.action_press("jump")   # keep pushing into the wall on this frame; turn once kicked
					holding = 0.3
					wj_cool = 0.12
			if not player.is_on_floor() and player.wall_dir == 0.0 and absf(player.velocity.x) > 200.0:
				ch_dir = signf(player.velocity.x)
			Input.action_release("move_left" if ch_dir > 0.0 else "move_right")
			Input.action_press("move_right" if ch_dir > 0.0 else "move_left")
		# v0.10: quicksand: keep hopping across
		if player.is_on_floor() and level.QUICKSAND.size() > 0 and level.in_quicksand(x + 30.0):
			want = true
		# v0.9: swimming: keep a depth (deep enough under rock roofs, high enough over coral knolls),
		# stroke = tap jump; near the far quay keep stroking to leap out
		if player.swimming:
			want = false
			holding = 0.0
			var target := 1000.0
			for hw in level.HANG_WALLS:
				if x >= float(hw[0]) - 220.0 and x <= float(hw[1]) + 40.0:
					target = 1110.0 if float(hw[3]) <= 820.0 else minf(target, float(hw[2]) - 70.0)
			var sea_end := 0.0
			for z in level.SEA:
				if x >= float(z[0]) and x <= float(z[1]):
					sea_end = float(z[1])
			if x > sea_end - 260.0 or (player.is_on_wall() and target != 1110.0):   # v0.11: a deep cave roof's face is not the far quay
				target = 0.0
			if Input.is_action_pressed("jump"):
				Input.action_release("jump")
			elif player.global_position.y > target and player.velocity.y > -150.0:
				Input.action_press("jump")
		elif want and holding <= 0.0:
			Input.action_press("jump")
			holding = 0.5
		if holding > 0.0:
			holding -= dt
			if holding <= 0.0:
				Input.action_release("jump")
		if waiting:
			stuck = 0.0
		elif absf(x - last_x) < 0.5:
			stuck += dt
		else:
			stuck = 0.0
		last_x = x
		# the bot does not really fight the boss (the fight is tested directly in _level7_checks):
		# if it is held at the gate, the boss is stomped for it and that is logged
		if stuck > 2.5:
			for bs in get_tree().get_nodes_in_group("boss"):
				if is_instance_valid(bs) and not bs.dead and bs.state != "dizzy":
					bs.hit()
					print("BOT boss assist: hit ", bs.hits_taken)
					stuck = 0.0
		_check(stuck < 6.0, "bot stuck at x=%d" % int(x))
		if stuck >= 6.0:
			break
	Input.action_release("move_right")
	Input.action_release("move_left")
	Input.action_release("jump")
	Input.action_release("dash")
	Engine.time_scale = 1.0
	_note_goose_turns()
	bot_stats[n] = {"time": snappedf(t, 0.1), "coins": level.coins, "total": level.total_coins, "falls": falls[0]}
	if level.finished:   # v0.15: only a world's last level throws the world-end party
		var wi: int = Game.world_of_id(n)
		var is_last: bool = Game.PLAY_ORDER[int(preload("res://scripts/level_select.gd").WORLDS[wi].to) - 1] == n
		_check(level.world_party == is_last, "level %d: world-end party %s" % [n, "missing" if is_last else "on a middle level"])
	print("BOT level=", n, " finished=", level.finished, " x=", int(player.global_position.x), " game_time=", snappedf(t, 0.1), "s coins=", level.coins, "/", level.total_coins, " falls=", falls[0])
	_check(level.finished, "bot could not reach the goal of level %d" % n)


# ---------------------------------------------------------------- v0.5.2 level select helpers

## v0.12 remix: where an x of the level's own layout is now (everything after ext_cut moved on).
func _ox(level: Node, x: float) -> float:
	return x + (level.ext_len if x >= level.ext_cut else 0.0)


## v0.12 remix: every level is 1.6-2x its old length; inside the added stretch checkpoints stay
## 1500-3500 px apart, each on solid ground, and the goal is still past the last one.
## v0.13 graphics pass: decoration only (no collision), every level gets its world's look.
func _look_checks(level: Node, n: int) -> void:
	var lk: Dictionary = level.look
	_check(not lk.is_empty() and int(lk.world) == Game.world_of_id(n), "look %d: world look not applied" % n)
	_check(bool(lk.grade) != bool(level.NIGHT), "look %d: colour grade %s with night %s" % [n, lk.grade, level.NIGHT])
	_check(int(lk.coins) >= 20 and int(lk.decor) >= 10, "look %d: coin glow %d / ground decor %d" % [n, lk.coins, lk.decor])
	_check(str(lk.fx) != "" , "look %d: no particles" % n)


func _remix_checks(level: Node, n: int) -> void:
	var old_len: float = level.LEVEL_END - level.ext_len
	var k: float = level.LEVEL_END / old_len
	print("REMIX L", n, " ", int(old_len), " -> ", int(level.LEVEL_END), " (x", snappedf(k, 0.01), ") coins+", level.ext_coin_count)
	_check(k >= 1.6 and k <= 2.0, "level %d: remix length x%.2f not in 1.6..2" % [n, k])
	var prev := -1.0
	for cx in level.CHECKPOINTS:
		var c := float(cx)
		if c >= level.ext_cut and c <= level.ext_cut + level.ext_len:
			if prev >= 0.0:
				_check(c - prev >= 1500.0 and c - prev <= 4000.0, "level %d: remix checkpoint gap %d before %d" % [n, int(c - prev), int(c)])
			_check(level._over_ground(c), "level %d: remix checkpoint %d not on ground" % [n, int(c)])
		prev = c
	_check(level.GOAL_X > prev and level.GOAL_X < level.LEVEL_END, "level %d: goal not after the last checkpoint" % n)


func _mouse_button(pos: Vector2, pressed: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	e.position = pos
	e.global_position = pos
	get_viewport().push_input(e, true)   # viewport coords (headless window has no real size)


func _mouse_move(pos: Vector2, rel: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	e.position = pos
	e.global_position = pos
	e.relative = rel
	get_viewport().push_input(e, true)   # viewport coords (headless window has no real size)


## Press at a, move to b in small steps (~8 px every 30 ms unless fast), release at b.
func _drag(a: Vector2, b: Vector2, step := 8.0) -> void:
	_mouse_button(a, true)
	await get_tree().process_frame
	var n := maxi(1, int(a.distance_to(b) / step))
	var prev := a
	for i in range(1, n + 1):
		var p := a.lerp(b, float(i) / float(n))
		_mouse_move(p, p - prev)
		prev = p
		await _wait(0.03 if step <= 8.0 else 0.012)
	_mouse_button(b, false)
	await get_tree().process_frame


func _tap(p: Vector2) -> void:
	_mouse_button(p, true)
	await _wait(0.06)
	_mouse_button(p, false)
	await get_tree().process_frame


func _level_select_layout_checks(ls: Control) -> void:
	var min_chev := 1e9
	var min_edge := 1e9
	var min_dots := 1e9
	var max_title := -1e9
	for vs in [Vector2(1280, 720), Vector2(1560, 720), Vector2(1600, 720), Vector2(1280, 960)]:
		ls.view_size_override = vs
		for wi in ls.WORLDS.size():
			ls.go_to_world(wi, false)
			ls.world = wi
			ls._rebuild()
			var r: Dictionary = ls.layout_rects()
			var tag := "%dx%d world %d" % [int(vs.x), int(vs.y), wi + 1]
			var screen := Rect2(Vector2.ZERO, vs)
			var medals: Array = r.medals
			var labels: Array = r.labels
			_check(float(r.title_w) <= r.banner.size.x - 24.0, "layout %s: world title wider than its banner (%d > %d)" % [tag, int(r.title_w), int(r.banner.size.x - 24.0)])
			max_title = maxf(max_title, float(r.title_w) - r.banner.size.x)
			_check(medals.size() > 0, "layout %s: no medals" % tag)
			for k in medals.size():
				var m: Rect2 = medals[k]
				_check(screen.grow(-40.0).encloses(m), "layout %s: medal %d closer than 40 px to the screen edge %s" % [tag, k, m])
				min_edge = minf(min_edge, minf(minf(m.position.x, vs.x - m.end.x), minf(m.position.y, vs.y - m.end.y)))
				_check(not m.intersects(r.banner), "layout %s: banner overlaps medal %d" % [tag, k])
				_check(not m.intersects(r.dots.grow(24.0)), "layout %s: medal %d touches the dots" % [tag, k])
				for ch in r.chevrons:
					_check(not m.grow(40.0).intersects(ch), "layout %s: medal %d within 40 px of a chevron" % [tag, k])
					min_chev = minf(min_chev, minf(absf(ch.position.x - m.end.x), absf(m.position.x - ch.end.x)))
				for k2 in medals.size():
					if k2 != k:
						_check(not m.intersects(medals[k2]), "layout %s: medals %d and %d overlap" % [tag, k, k2])
			for li in labels.size():
				var l: Rect2 = labels[li]
				var own := li / 3
				_check(screen.encloses(l), "layout %s: label %d off screen" % [tag, li])
				_check(l.end.y <= r.dots.position.y - 24.0, "layout %s: label %d closer than 24 px to the dots (%d)" % [tag, li, int(r.dots.position.y - l.end.y)])
				min_dots = minf(min_dots, r.dots.position.y - l.end.y)
				_check(not l.intersects(r.banner), "layout %s: banner overlaps label %d" % [tag, li])
				for ch in r.chevrons:
					_check(not l.intersects(ch), "layout %s: label %d under a chevron" % [tag, li])
				for k in medals.size():
					if k != own:
						_check(not l.intersects(medals[k]), "layout %s: label %d overlaps medal %d" % [tag, li, k])
				for lj in labels.size():
					if lj / 3 != own:
						_check(not l.intersects(labels[lj]), "layout %s: labels %d and %d overlap" % [tag, li, lj])
			_check(not r.banner.intersects(r.back), "layout %s: banner overlaps the back button" % tag)
	ls.view_size_override = Vector2.ZERO
	ls.world = 0
	ls._rebuild()
	await get_tree().process_frame
	print("LEVEL SELECT layout OK: min medal-chevron gap %d px, min medal-edge %d px, min label-dots gap %d px, widest title vs banner %d px (16:9, 19.5:9, 20:9, 4:3)" % [int(min_chev), int(min_edge), int(min_dots), int(max_title)])


func _level_select_swipe_checks(ls: Control) -> void:
	var chosen := [0]
	ls.launch = func(n: int): chosen[0] = n
	ls.go_to_world(0, false)
	await get_tree().process_frame
	var med: Control = ls.find_child("Level2Button", true, false)
	var c := med.get_global_rect().get_center()
	# 1) a slow 40 px drag that starts and ends on a medal: becomes a swipe (snaps back), no level
	await _drag(c, c + Vector2(-40, 0))
	await _wait(0.4)
	_check(chosen[0] == 0, "swipe: a drag across a medal opened level %d" % chosen[0])
	_check(ls.world == 0, "swipe: a short drag changed the world")
	# 2) swipe right-to-left across a medal: next world, no level
	med = ls.find_child("Level2Button", true, false)
	c = med.get_global_rect().get_center()
	await _drag(c, c + Vector2(-420, 0))
	await _wait(0.5)
	_check(chosen[0] == 0, "swipe: swiping across a medal opened level %d" % chosen[0])
	_check(ls.world == 1, "swipe: right-to-left did not go to the next world (world=%d)" % ls.world)
	# 3) left-to-right: previous world
	await _drag(Vector2(500, 380), Vector2(940, 380))
	await _wait(0.5)
	_check(ls.world == 0, "swipe: left-to-right did not go back (world=%d)" % ls.world)
	# 4) rubber band at the first world: page snaps back to x=0
	await _drag(Vector2(500, 380), Vector2(940, 380))
	await _wait(0.5)
	_check(ls.world == 0, "swipe: went past the first world")
	_check(is_equal_approx(ls._page.position.x, 0.0), "swipe: page did not snap back (x=%f)" % ls._page.position.x)
	# 5) a short tap on a medal opens it
	med = ls.find_child("Level2Button", true, false)
	await _tap(med.get_global_rect().get_center())
	_check(chosen[0] == 2, "tap: medal tap did not open level 2 (got %d)" % chosen[0])
	# 6) dots jump to a world, chevron goes to the next one
	var dot: Control = ls.find_child("DotHit3", true, false)
	_check(dot != null, "page dot 4 missing")
	if dot:
		await _tap(dot.get_global_rect().get_center())
		await _wait(0.5)
		_check(ls.world == 3, "tap on page dot 4 did not jump to world 4 (world=%d)" % ls.world)
	var last_dot: Control = ls.find_child("DotHit%d" % (ls.WORLDS.size() - 1), true, false)
	_check(last_dot != null, "page dot of the last world missing")
	if last_dot:   # v0.6: five worlds - the last dot reaches the last world
		await _tap(last_dot.get_global_rect().get_center())
		await _wait(0.5)
		_check(ls.world == ls.WORLDS.size() - 1, "tap on the last page dot did not reach the last world (world=%d)" % ls.world)
	ls.go_to_world(0, false)
	await get_tree().process_frame
	var chev: Control = ls.find_child("NextWorld", true, false)
	if chev:
		await _tap(chev.get_global_rect().get_center())
		await _wait(0.5)
		_check(ls.world == 1, "tap on the chevron did not go to the next world (world=%d)" % ls.world)
	ls.launch = Game.goto_level
	print("LEVEL SELECT swipe/tap OK: chosen=", chosen[0], " world=", ls.world)


## v0.8 coin shop (in-game coins only): the wallet gains only coins above a level's record, buying
## takes coins, too few coins refuses, owned items / wallet / outfit survive a save + reload.
## Game state is restored afterwards so the level runs are not affected.
func _shop_checks() -> void:
	var menu := get_tree().current_scene
	var keep_best: Dictionary = Game.best.duplicate(true)
	var keep_wallet: int = Game.wallet
	var keep_owned: Dictionary = Game.owned.duplicate(true)
	var keep_outfit: String = Game.outfit
	# wallet: first clear adds every coin, a worse replay adds none, a better one only the difference
	Game.best.erase(22)
	Game.wallet = 0
	Game.record_result(22, 40, 99.0, 1)
	_check(Game.wallet == 40, "shop: first clear should add 40 coins (wallet %d)" % Game.wallet)
	Game.record_result(22, 30, 99.0, 1)
	_check(Game.wallet == 40, "shop: a worse replay added coins (wallet %d)" % Game.wallet)
	Game.record_result(22, 55, 99.0, 1)
	_check(Game.wallet == 55, "shop: a better replay should add only 15 (wallet %d)" % Game.wallet)
	_check(Game.buy("no_such_item") == "unknown", "shop: unknown item sold")
	_consume_checks()
	_driver_config_checks()
	var keep_tickets: int = Game.tickets
	for id in Game.SHOP_ITEMS:   # v0.13: tickets, never coins
		var it: Dictionary = Game.SHOP_ITEMS[id]
		Game.owned.erase(id)
		Game.wallet = 9999
		Game.tickets = int(it.price) - 1
		_check(Game.buy(id) == "tickets" and Game.wallet == 9999 and int(Game.owned.get(id, 0)) == 0, "shop: %s sold for coins / without tickets" % id)
		Game.tickets = int(it.price) + 2
		_check(Game.buy(id) == "" and Game.tickets == 2 and Game.wallet == 9999 and int(Game.owned.get(id, 0)) == 1, "shop: buying %s did not take its tickets" % id)
		if it.kind == "outfit":
			Game.wallet = 9999
			_check(Game.buy(id) == "owned" and Game.wallet == 9999, "shop: outfit %s bought twice" % id)
			_check(Game.wear(id) and Game.outfit == id, "shop: cannot wear %s" % id)
	# save + load
	var w: int = Game.wallet
	var o: Dictionary = Game.owned.duplicate(true)
	var f: String = Game.outfit
	Game.wallet = -1
	Game.owned = {}
	Game.outfit = "x"
	Game.reload_shop()
	_check(Game.wallet == w and Game.owned == o and Game.outfit == f, "shop: wallet / items / outfit not saved and loaded (%d %s %s)" % [Game.wallet, str(Game.owned), Game.outfit])
	print("SHOP wallet=%d owned=%s outfit=%s items=%d" % [Game.wallet, str(Game.owned), Game.outfit, Game.SHOP_ITEMS.size()])
	# the screen: opens from the menu, shows the wallet, refuses a too-expensive buy with a message
	var sb: Node = menu.find_child("ShopButton", true, false) if menu else null
	_check(sb != null, "shop: menu button missing")
	if sb:
		sb.pressed.emit()
		await _wait(0.3)
		var sp: Node = menu.find_child("ShopPanel", true, false)
		_check(sp != null, "shop: screen did not open")
		if sp:
			Game.tickets = 0
			Game.wallet = 9999
			sp.refresh()
			for id in Game.SHOP_ITEMS:
				if Game.SHOP_ITEMS[id].kind == "consumable":
					_check(sp.try_buy(id) == "tickets", "shop screen: bought %s with 0 tickets" % id)
			_check(sp.find_child("Pack_tickets_5", true, false) != null and sp.find_child("Pack_tickets_15", true, false) != null and sp.find_child("Pack_tickets_40", true, false) == null, "shop: ticket packs wrong (5 and 15 only)")
			# v1.0 prices only from the store driver: fake store -> its price text, no price -> "—"
			var keep_fv: bool = Game.full_version
			var keep_st = Game.store
			Game.full_version = false
			Game.store = preload("res://scripts/store/fake_store.gd").new()
			sp.refresh()
			await get_tree().process_frame
			_check(_btn_text(sp, "FullButton") == "نسخهٔ کامل: ۴۹٬۰۰۰ تومان" and _btn_text(sp, "Pack_tickets_5") == "۵ بلیت: ۹٬۰۰۰ تومان" and _btn_text(sp, "Pack_tickets_15") == "۱۵ بلیت: ۱۹٬۰۰۰ تومان", "price: store text wrong: %s | %s | %s" % [_btn_text(sp, "FullButton"), _btn_text(sp, "Pack_tickets_5"), _btn_text(sp, "Pack_tickets_15")])
			for drv in [RestoreStore.new(), EmptyPriceStore.new(), null]:
				Game.store = drv
				sp.refresh()
				await get_tree().process_frame
				_check(_btn_text(sp, "FullButton") == "نسخهٔ کامل: —" and _btn_text(sp, "Pack_tickets_5") == "۵ بلیت: —" and _btn_text(sp, "Pack_tickets_15") == "۱۵ بلیت: —", "price: driver without a price should show — : %s | %s" % [_btn_text(sp, "FullButton"), _btn_text(sp, "Pack_tickets_5")])
			print("PRICE CHECKS ", "OK" if _fail == "" else "FAIL")
			Game.store = keep_st
			Game.full_version = keep_fv
			sp.refresh()
			await get_tree().process_frame
			var ap: Node = sp.open_achievements()
			await get_tree().process_frame
			_check(ap.find_child("Ach_world1", true, false) != null, "shop: achievements screen rows missing")
			await _shot("01j_achievements")
			ap.queue_free()
			Game.tickets = keep_tickets
			await get_tree().process_frame
			_check(sp.find_child("ShopCounters", true, false) != null and not (sp.find_child("ShopTickets", true, false).get_node("Icon") is TextureRect), "shop: counters with icons missing")
			_check(_latin_digits(sp) == "", "shop: Latin digits on screen: " + _latin_digits(sp))
			await _shot("01e_shop")
			menu.find_child("ShopClose", true, false).pressed.emit()
			await _wait(0.2)
	await _economy_checks(menu)
	await _wardrobe_checks(menu)
	_rewards_checks()
	Game.best = keep_best
	Game.wallet = keep_wallet
	Game.owned = keep_owned
	Game.outfit = keep_outfit
	Game._save()


## v0.13 rewards: stars per goal, milestones, login streak (+ old-save compat), achievements, ad caps,
## ad outfits, day-7 double, revive, interstitial rules, ticket packs, full version bonus.
func _rewards_checks() -> void:
	var keep := [Game.tickets, Game.best.duplicate(true), Game.owned.duplicate(true), Game.achieved.duplicate(), Game.gift_last,
		Game.login_day, Game.ad_day, Game.ad_count, Game.ad_total_day, Game.ad_total, Game.ad_items.duplicate(), Game.day7_doubled,
		Game.full_version, Game.sessions, Game.completions, Game.last_interstitial, Game.last_event, Game.souvenirs.duplicate(), Game.current_level]
	# stars: each goal kept on its own
	Game.best = {}
	Game.record_result(3, 50, 300.0, 1, Game.STAR_FINISH)
	_check(int(Game.best[3].stars) == 1, "stars: finish only should be 1")
	Game.record_result(3, 90, 400.0, 2, Game.STAR_FINISH | Game.STAR_COINS)
	Game.record_result(3, 40, 80.0, 2, Game.STAR_FINISH | Game.STAR_FAST)
	_check(int(Game.best[3].stars) == 3 and Game.total_stars() == 3, "stars: coins run + fast run should add up to 3 (%s)" % str(Game.best[3]))
	_check(Game.milestones_between(24, 25) == [25] and Game.milestones_between(25, 49).is_empty() and Game.milestones_between(0, 153) == Game.STAR_MILESTONES, "stars: milestones wrong")
	_check(Game.STAR_MAX == Game.LEVEL_COUNT * 3 and Game.STAR_MILESTONES[-1] == Game.STAR_MAX, "stars: 153 = every star")
	# login streak: day 1..7 = 1,1,2,1,1,1,3 (+ rare hat on day 7); a missed day starts again
	Game.tickets = 0
	Game.gift_last = ""
	Game.login_day = 0
	Game.owned.erase(Game.LOGIN_RARE_ITEM)
	Game.achieved.erase("streak7")
	# other achievements give tickets of their own; hold them as done so only the streak is counted
	for aid in Game.ACHIEVEMENTS:
		if aid != "streak7":
			Game.achieved[aid] = true
	var got := []
	for d in 7:
		Game.daily_date_override = "2027-01-%02d" % (d + 1)
		var t0: int = Game.tickets
		_check(Game.claim_daily_gift() and not Game.claim_daily_gift(), "streak: day %d gift" % (d + 1))
		got.append(Game.tickets - t0 - (int(Game.ACHIEVEMENTS.streak7.tickets) if d == 6 else 0))
	_check(got == Game.LOGIN_REWARDS and Game.login_day == 7 and Game.item_unlocked(Game.LOGIN_RARE_ITEM) and Game.achieved.has("streak7"), "streak: rewards %s, day %d" % [str(got), Game.login_day])
	# day 7 doubled once with an ad
	var r := []
	var t7: int = Game.tickets
	Game.watch_ad_double_day7(func(x): r.append(x))
	Game.watch_ad_double_day7(func(x): r.append(x))
	_check(r == ["", "unavailable"] and Game.tickets == t7 + 3, "streak: day-7 double %s" % str(r))
	Game.daily_date_override = "2027-01-08"
	Game.claim_daily_gift()
	_check(Game.login_day == 1, "streak: after day 7 it starts again at day 1")
	Game.daily_date_override = "2027-01-10"   # missed the 9th
	Game.claim_daily_gift()
	_check(Game.login_day == 1, "streak: a missed day must reset to day 1")
	Game.daily_date_override = "2027-01-11"
	Game.claim_daily_gift()
	_check(Game.login_day == 2, "streak: next day after a reset is day 2")
	# old save (one-ticket daily gift, no login_day): continues as day 1
	var cfg := ConfigFile.new()
	cfg.set_value("economy", "tickets", 4)
	cfg.set_value("economy", "gift_last", "2027-01-11")
	Game._load_economy(cfg)
	_check(Game.login_day == 1 and Game.tickets == 4, "streak: old save not read as day 1")
	Game.daily_date_override = "2027-01-12"
	Game.claim_daily_gift()
	_check(Game.login_day == 2 and Game.tickets == 5, "streak: old save does not continue the streak")
	# v0.15 clock-rollback guard: a date earlier than the latest one seen gives no gift, no streak, no fresh ad caps
	Game.clock_test = true
	Game.last_seen = "2027-01-12"
	Game.daily_date_override = "2027-01-12"
	Game.note_today()
	Game.daily_date_override = "2027-01-11"
	_check(Game.clock_back() and not Game.gift_ready() and not Game.claim_daily_gift(), "clock: turned-back date gave the gift")
	Game.ad_day = "2027-01-12"
	Game.ad_count = Game.AD_MAX_PER_DAY
	Game.ad_total_day = "2027-01-12"
	Game.ad_total = Game.AD_DAY_CAP
	_check(Game.ads_left_today() == 0 and Game.ads_total_left() == 0, "clock: turned-back date reset the ad caps")
	Game.note_today()
	_check(Game.last_seen == "2027-01-12", "clock: last seen date went backwards")
	Game.daily_date_override = "2027-01-13"
	_check(not Game.clock_back() and Game.gift_ready() and Game.ads_left_today() == Game.AD_MAX_PER_DAY, "clock: next real day blocked")
	Game.note_today()
	_check(Game.last_seen == "2027-01-13", "clock: last seen not moved forward")
	Game.clock_test = false
	Game.last_seen = ""
	# v0.15 restore purchases: the store driver's owned SKUs give the full version back
	var keep_full: bool = Game.full_version
	var keep_store = Game.store
	Game.full_version = false
	var fs := RestoreStore.new()
	Game.store = fs
	_check(not Game.restore_purchases() and not Game.full_version, "restore: gave the full version with no owned SKU")
	fs.skus = [Game.FULL_SKU]
	_check(Game.restore_purchases() and Game.full_version, "restore: owned full version not restored")
	Game.store = keep_store
	Game.full_version = keep_full
	# ad caps: tickets 2/day, every ad 8/day
	Game.daily_date_override = "2027-02-01"
	Game.ad_day = ""
	Game.ad_count = 0
	Game.ad_total_day = ""
	Game.ad_total = 0
	Game.ad_items = {}
	Game.owned.erase("orange")
	Game.owned.erase("everyday_green")
	r = []
	for i in 3:
		Game.watch_ad(func(x): r.append(x))
	_check(r == ["", "", "limit"] and Game.ads_total_left() == Game.AD_DAY_CAP - 2, "ads: ticket ad cap %s" % str(r))
	r = []
	for i in 3:
		Game.watch_ad_for_item("orange", func(x): r.append(x))
	_check(r == ["", "", ""] and Game.item_unlocked("orange") and int(Game.ad_items.orange) == 3, "ads: 3 ads should open the orange singlet %s" % str(r))
	Game.watch_ad_for_item("orange", func(x): r.append(x))
	_check(r[-1] == "owned", "ads: an opened ad outfit took another ad")
	Game.watch_ad_for_item("everyday_green", func(x): r.append(x))
	Game._save()
	Game.ad_items = {}
	Game.reload_economy()
	_check(int(Game.ad_items.get("everyday_green", 0)) == 1, "ads: ad outfit progress not saved")
	r = []
	for i in 3:
		Game.watch_ad_revive(func(x): r.append(x))
	_check(r == ["", "", "limit"] and Game.ads_total_left() == 0, "ads: global cap of %d broken (%s, left %d)" % [Game.AD_DAY_CAP, str(r), Game.ads_total_left()])
	Game.watch_ad_for_item("everyday_green", func(x): r.append(x))
	_check(r[-1] == "limit" and int(Game.ad_items.everyday_green) == 1, "ads: ad outfit past the global cap")
	# interstitial: off by default; rules with the switch on
	_check(not Game.INTERSTITIAL_ENABLED, "interstitial must ship switched off")
	Game.full_version = false
	Game.sessions = 3
	Game.completions = 3
	Game.last_event = "win"
	Game.current_level = Game.id_at(9)   # world 2
	Game.now_override = 10000.0
	Game.last_interstitial = 0.0
	_check(not Game.interstitial_due(), "interstitial: shown while switched off")
	Game.interstitial_force = true
	_check(Game.interstitial_due(), "interstitial: not due on the 3rd win in world 2")
	Game.completions = 4
	_check(not Game.interstitial_due(), "interstitial: due on a non-3rd completion")
	Game.completions = 3
	Game.last_event = "death"
	_check(not Game.interstitial_due(), "interstitial: after a death")
	Game.last_event = "win"
	Game.sessions = 1
	_check(not Game.interstitial_due(), "interstitial: in the first session")
	Game.sessions = 3
	Game.current_level = Game.id_at(5)   # world 1
	_check(not Game.interstitial_due(), "interstitial: before world 2")
	Game.current_level = Game.id_at(9)
	Game.last_interstitial = 10000.0 - 179.0
	_check(not Game.interstitial_due(), "interstitial: less than 180 s after the last")
	Game.last_interstitial = 0.0
	Game.full_version = true
	_check(not Game.interstitial_due(), "interstitial: for a full-version owner")
	Game.full_version = false
	var shown := [false]
	Game.maybe_interstitial(func(): shown[0] = true)
	_check(shown[0] and Game.last_interstitial == 10000.0 and not Game.interstitial_due(), "interstitial: not shown / not timed")
	Game.interstitial_force = false
	Game.now_override = -1.0
	# achievements: rewards once
	Game.best = {}
	Game.achieved = {}
	Game.souvenirs = {}
	Game.login_day = 1
	Game.tickets = 0
	Game.owned.erase("hat_cap")
	var w0: Dictionary = preload("res://scripts/level_select.gd").WORLDS[0]
	for p in range(int(w0.from), int(w0.to) + 1):
		Game.best[Game.id_at(p)] = {"stars": 1, "time": 99.0, "coins": 10, "bits": 1}
	var a: Array = Game.check_achievements()
	_check("first_clear" in a and "world1" in a and Game.item_unlocked("hat_cap") and Game.tickets == 2, "achievements: world 1 %s tickets %d" % [str(a), Game.tickets])
	_check(Game.check_achievements().is_empty() and Game.tickets == 2, "achievements: given twice")
	_check(Game.ACHIEVEMENTS.size() >= 10 and Game.ACHIEVEMENTS.size() <= 14, "achievements: want about 12")
	# ticket packs + full version bonus
	Game.tickets = 0
	var pr := []
	for sku in ["tickets_5", "tickets_15", "tickets_40"]:
		Game.buy_tickets(sku, func(x): pr.append(x))
	_check(pr.size() == 3 and pr[0] == "" and pr[1] == "" and pr[2] != "" and Game.tickets == 20 and not Game.TICKET_PACKS.has("tickets_40"), "store: ticket packs %s -> %d" % [str(pr), Game.tickets])
	_check(Game.TICKET_PACKS.tickets_5[1] == 9000 and Game.TICKET_PACKS.tickets_15[1] == 19000 and Game.FULL_PRICE_TOMAN == 49000, "store: prices")
	_check(str(ProjectSettings.get_setting("application/config/version", "")) == "1.0.0", "version: want 1.0.0 in the menu label")
	var _gd = preload("res://scripts/gadget.gd")
	_check(_gd.BEE_R == 85.0 and _gd.ICE_SHAKE == 0.5, "gadget: bee radius 85 / icicle shake 0.5")
	_check(Game.WORLD_TICKET_COST == 3 and Game.FREE_WORLDS == 3, "store: world unlock must stay 3 tickets, 3 free worlds")
	for id in Game.DAILY_PAR:   # the daily "finish fast" goal follows the remixed (longer) levels
		var lv_end := float(preload("res://scripts/level_ext.gd").EXT[id].end)
		_check(Game.daily_time_goal(id) >= Game.DAILY_PAR[id] and Game.daily_time_goal(id) >= lv_end / 230.0 + 10.0, "daily: time goal of level %d too short" % id)
	Game.full_version = false
	Game.store = preload("res://scripts/store/fake_store.gd").new()   # v1.0: the fake store remembers the full version, so a fresh one
	Game.buy_full_version(func(x): pr.append(x))
	_check(Game.full_version and Game.tickets == 20 + Game.FULL_BONUS_TICKETS and Game.item_unlocked("champion"), "store: full version bonus")
	Game.daily_date_override = ""
	Game.tickets = keep[0]; Game.best = keep[1]; Game.owned = keep[2]; Game.achieved = keep[3]; Game.gift_last = keep[4]
	Game.login_day = keep[5]; Game.ad_day = keep[6]; Game.ad_count = keep[7]; Game.ad_total_day = keep[8]; Game.ad_total = keep[9]
	Game.ad_items = keep[10]; Game.day7_doubled = keep[11]; Game.full_version = keep[12]; Game.sessions = keep[13]
	Game.completions = keep[14]; Game.last_interstitial = keep[15]; Game.last_event = keep[16]; Game.souvenirs = keep[17]; Game.current_level = keep[18]
	Game._save()


## v0.13 wardrobe: world defaults, unlock rules (never coins), ticket unlock, wear / save, screen, dressing.
func _wardrobe_checks(menu: Node) -> void:
	var O = preload("res://scripts/outfits.gd")
	var keep := [Game.tickets, Game.owned.duplicate(true), Game.outfit, Game.hat, Game.best.duplicate(true), Game.full_version]
	var extras := 0
	for id in O.ITEMS:
		var u: Array = O.ITEMS[id].unlock
		_check(str(u[0]) in ["free", "tickets", "stars", "ach", "ads", "streak", "full"], "wardrobe: %s opens with %s (never coins)" % [id, str(u[0])])
		if str(u[0]) != "free":
			extras += 1
		if str(u[0]) == "ach":
			_check(Game.ACHIEVEMENTS.has(str(u[1])) and str(Game.ACHIEVEMENTS[str(u[1])].get("item", "")) == id, "wardrobe: %s achievement %s does not give it" % [id, str(u[1])])
		_check(O.unlock_text(id) != "", "wardrobe: %s has no unlock text" % id)
	_check(extras >= 15 and extras <= 25, "wardrobe: %d extra outfits / hats, want 15..25" % extras)
	# unlock rules
	Game.full_version = false
	Game.best = {}
	_check(not Game.wear("green") and not Game.wear("blue") and not Game.wear_hat("hat_crown"), "wardrobe: a locked item was worn")
	Game.tickets = 2
	_check(Game.unlock_item("blue") == "tickets" and Game.tickets == 2 and not Game.item_unlocked("blue"), "wardrobe: blue opened without 3 tickets")
	Game.tickets = 3
	_check(Game.unlock_item("blue") == "" and Game.tickets == 0 and Game.item_unlocked("blue") and Game.unlock_item("blue") == "owned", "wardrobe: 3 tickets did not open blue")
	_check(Game.unlock_item("green") == "locked" and Game.unlock_item("hat_crown") == "locked", "wardrobe: a star / streak item opened with tickets")
	for i in 9:
		Game.best[i + 1] = {"stars": 3, "time": 60.0, "coins": 10}
	_check(Game.total_stars() == 27 and Game.item_unlocked("green") and not Game.item_unlocked("hat_namad"), "wardrobe: 25-star outfit rule wrong")
	_check(not Game.item_unlocked("champion"), "wardrobe: full-version outfit open without it")
	Game.full_version = true
	_check(Game.item_unlocked("champion"), "wardrobe: full-version outfit not open with it")
	_check(Game.wear("green") and Game.wear_hat("hat_beanie") == false, "wardrobe: wear rules wrong")
	Game.tickets = 2
	_check(Game.unlock_item("hat_beanie") == "" and Game.wear_hat("hat_beanie"), "wardrobe: beanie")
	Game.reload_progress()
	Game.best = {}
	for i in 9:
		Game.best[i + 1] = {"stars": 3, "time": 60.0, "coins": 10}
	Game._save()
	Game.reload_progress()
	_check(Game.outfit == "green" and Game.hat == "hat_beanie", "wardrobe: outfit / hat not saved (%s %s)" % [Game.outfit, Game.hat])
	# the screen
	var sb: Node = menu.find_child("ShopButton", true, false)
	if sb:
		sb.pressed.emit()
		await _wait(0.3)
		var sp: Node = menu.find_child("ShopPanel", true, false)
		var wb: Node = sp.find_child("WardrobeButton", true, false) if sp else null
		_check(wb != null, "wardrobe: button missing in the shop")
		if wb:
			wb.pressed.emit()
			await _wait(0.3)
			var wp: Node = sp.find_child("WardrobePanel", true, false)
			_check(wp != null and wp.find_child("Row_outfit_none", true, false) != null and wp.find_child("Row_hat_hat_crown", true, false) != null, "wardrobe: screen rows missing")
			if wp:
				_check(wp.wear("", "outfit") and Game.outfit == "", "wardrobe screen: world default not chosen")
				_check(wp.find_child("StarCounter", true, false) != null and wp.find_child("TicketCounter", true, false) != null, "wardrobe: star / ticket counters missing")
				_check(_latin_digits(wp) == "", "wardrobe: Latin digits on screen: " + _latin_digits(wp))
				await _shot("01i_wardrobe")
				wp.find_child("WardrobeClose", true, false).pressed.emit()
				await _wait(0.2)
		menu.find_child("ShopClose", true, false).pressed.emit()
		await _wait(0.2)
	Game.tickets = keep[0]
	Game.owned = keep[1]
	Game.outfit = keep[2]
	Game.hat = keep[3]
	Game.best = keep[4]
	Game.full_version = keep[5]
	Game._save()


## v0.13.2: text of the first visible label that shows a Latin digit ("" = every number is Persian)
func _latin_digits(n: Node) -> String:
	if n is Label and (n as Label).is_visible_in_tree():
		for ch in (n as Label).text:
			if ch >= "0" and ch <= "9":
				return (n as Label).text
	for c in n.get_children():
		var r := _latin_digits(c)
		if r != "":
			return r
	return ""


## v0.13.1: every hat (and the jacket) on Naghi in several poses, facing right then left (screenshots only)
func _hat_gallery() -> void:
	const O = preload("res://scripts/outfits.gd")
	var keep := Game.hat
	var keep_owned: Dictionary = Game.owned.duplicate(true)
	for id in O.ITEMS:
		Game.owned[id] = 1
	var rows := [["kapshan", ""], ["classic", "hat_beanie"], ["suit", "hat_beanie"], ["classic", "hat_namad"], ["classic", "hat_kasket"], ["classic", "hat_araghchin"], ["classic", "hat_cap"], ["classic", "hat_straw"], ["classic", "hat_crown"], ["spacesuit", ""]]
	var poses := [["idle", 0, false], ["run", 2, false], ["run", 5, false], ["jump", 0, false], ["fall", 0, false], ["idle", 0, true], ["run", 2, true], ["jump", 0, true], ["hurt", 0, true]]
	# v0.13.2 page 3: recoloured outfits, bigger, in the poses with an arm over the head (whole garment recoloured)
	var rows3 := [["kapshan_blue", ""], ["everyday", "hat_kasket"], ["suit_white", "hat_straw"], ["green", "hat_cap"]]
	var poses3 := [["jump", 0, false], ["jump", 0, true], ["fall", 0, false], ["fall", 0, true], ["hurt", 0, false], ["victory", 0, false], ["run", 5, true], ["idle", 0, false]]
	for page in 3:
		var big := page == 2
		var cl := CanvasLayer.new()
		cl.layer = 120
		get_tree().root.add_child(cl)
		var bg := ColorRect.new()
		bg.color = Color(0.55, 0.68, 0.8)
		bg.size = Vector2(1280, 720)
		cl.add_child(bg)
		for r in (4 if big else 5):
			var row: Array = rows3[r] if big else rows[page * 5 + r]
			Game.hat = row[1]
			var pz: Array = poses3 if big else poses
			for c in pz.size():
				var spr := AnimatedSprite2D.new()
				var pre := O.prefix_of(row[0])
				var fr := SpriteFrames.new()
				var anim: String = pz[c][0]
				fr.add_animation(anim)
				var names: Array = ["run1", "run2", "run3", "run4", "run5", "run6", "run7", "run8"] if anim == "run" else [anim]
				for nm in names:
					fr.add_frame(anim, load("res://assets/sprites/hero_%s%s.png" % [pre, nm]))
				spr.sprite_frames = fr
				spr.animation = anim
				spr.frame = pz[c][1]
				spr.flip_h = pz[c][2]
				spr.offset = Vector2(0, -100)
				spr.scale = Vector2(0.82, 0.82) if big else Vector2(0.62, 0.62)
				spr.position = Vector2(85 + c * 158, 172 + r * 178) if big else Vector2(70 + c * 138, 138 + r * 142)
				cl.add_child(spr)
				O.dress(spr, row[0])
		await _wait(0.2)
		await _shot("01i_hat_gallery_%d" % (page + 1))
		cl.queue_free()
	Game.hat = keep
	Game.owned = keep_owned


## v0.13 wardrobe in levels: world defaults, a recoloured outfit and a hat are drawn.
func _wardrobe_level_checks() -> void:
	var keep := [Game.owned.duplicate(true), Game.outfit, Game.hat]
	# world defaults ("" = «پیش‌فرض دنیا»)
	Game.outfit = ""
	Game.hat = ""
	Game.owned = {}
	var want := {1: "classic", 16: "everyday", 15: "kapshan", 30: "kapshan", 19: "suit", 25: "spacesuit"}
	for n in want:
		var lv = await _load_level(n)
		if lv != null:
			_check(lv.player.outfit_id() == want[n], "wardrobe: level %d wears %s, want %s" % [n, lv.player.outfit_id(), want[n]])
			_check(lv.player.sprite.has_node("Hat"), "wardrobe: level %d has no hat layer" % n)
			if n == 25:
				_check(lv.player.sprite.material != null and str(lv.player.sprite.get_node("Hat").hat) == "helmet", "wardrobe: spacesuit not recoloured / no helmet")
	Game.owned = {"hat_beanie": 1}
	Game.outfit = "orange"
	Game.owned["orange"] = 1
	Game.hat = "hat_beanie"
	var lv2 = await _load_level(2)
	if lv2 != null:
		_check(lv2.player.outfit_id() == "orange" and lv2.player.skin_prefix() == "" and lv2.player.sprite.material != null, "wardrobe: orange singlet not worn")
		_check(str(lv2.player.sprite.get_node("Hat").hat) == "beanie", "wardrobe: worn hat not drawn")
		for hid in ["beanie", "namad", "kasket", "araghchin", "cap", "straw", "crown"]:   # v0.15 painted hats
			var ht: Texture2D = preload("res://scripts/outfits.gd").HatOverlay.painted(hid)
			_check(ht != null and ht.get_width() <= 256 and ht.get_height() <= 256, "wardrobe: painted hat %s missing / too big" % hid)
		await _shot("01h_wardrobe_orange_beanie")
		if shots_dir != "":
			await _hat_gallery()
		# v0.13 revive ad: once per level, back at the last checkpoint with one heart
		var keep_ads := [Game.ad_total_day, Game.ad_total]
		Game.ad_total = 0
		var pl: CharacterBody2D = lv2.player
		pl.hearts = 1
		pl.fell_in_pit()
		await _wait(1.6)
		var rv: Node = lv2.hud.find_child("ReviveButton", true, false)
		_check(rv != null, "revive: no revive button on the first game over")
		if rv:
			rv.pressed.emit()
			await _wait(0.4)
			_check(not pl._dead and pl.hearts == 1 and pl.global_position.distance_to(pl.spawn_point) < 40.0 and not lv2.finished and lv2.revive_used, "revive: not back at the checkpoint")
			pl.invuln = 0.0
			pl.fell_in_pit()
			await _wait(1.6)
			_check(lv2.hud.find_child("ReviveButton", true, false) == null, "revive: offered twice in one level")
		Game.ad_total_day = keep_ads[0]
		Game.ad_total = keep_ads[1]
	Game.owned = keep[0]
	Game.outfit = keep[1]
	Game.hat = keep[2]
	Game._save()


## Phase B: tickets, world gate, daily gift, ad cap, full version, save/load, old-save migration, screens.
func _economy_checks(menu: Node) -> void:
	var keep := [Game.tickets, Game.worlds_bought.duplicate(), Game.full_version, Game.gift_last, Game.ad_day, Game.ad_count, Game.open_ids.duplicate(), Game.achieved.duplicate(), Game.login_day]
	# achievements give tickets of their own; mark them all done so only the economy is counted here
	for aid in Game.ACHIEVEMENTS:
		Game.achieved[aid] = true
	Game.login_day = 0
	_check(Game.unlock_all() == OS.is_debug_build(), "economy: UNLOCK_ALL must count only in a debug build")
	Game.testing_gate = true
	Game.tickets = 0
	Game.worlds_bought = {}
	Game.full_version = false
	Game.gift_last = ""
	Game.ad_day = ""
	Game.ad_count = 0
	var free_last: int = Game.id_at(int(preload("res://scripts/level_select.gd").WORLDS[Game.FREE_WORLDS - 1].to))
	var w4_first: int = Game.id_at(int(preload("res://scripts/level_select.gd").WORLDS[Game.FREE_WORLDS].from))
	Game.open_ids[free_last] = true
	Game.open_ids[w4_first] = true
	_check(Game.world_unlocked(0) and Game.world_unlocked(Game.FREE_WORLDS - 1), "economy: first %d worlds must be free" % Game.FREE_WORLDS)
	_check(Game.is_open(free_last), "economy: last level of a free world closed")
	_check(not Game.is_open(w4_first), "economy: world %d open without tickets" % (Game.FREE_WORLDS + 1))
	_check(not Game.open_in_order().has(w4_first), "economy: daily challenge could pick a locked world")
	var best_free_last = Game.best.get(free_last)
	Game.best.erase(free_last)
	Game.tickets = 10
	_check(Game.unlock_world(Game.FREE_WORLDS) == "prev" and Game.tickets == 10, "economy: world opened before the previous one was finished")
	Game.tickets = 0
	Game.best[free_last] = {"stars": 1, "time": 99.0, "coins": 0}
	_check(Game.unlock_world(Game.FREE_WORLDS) == "tickets" and Game.tickets == 0, "economy: world opened with 0 tickets")
	_check(Game.claim_daily_gift() and Game.tickets == Game.DAILY_GIFT_TICKETS, "economy: daily gift not given")
	_check(not Game.claim_daily_gift() and Game.tickets == Game.DAILY_GIFT_TICKETS, "economy: daily gift given twice in one day")
	var res := []
	for k in Game.AD_MAX_PER_DAY + 1:
		Game.watch_ad(func(r): res.append(r))
	_check(res.size() == Game.AD_MAX_PER_DAY + 1 and res[-1] == "limit" and Game.ads_left_today() == 0, "economy: ad cap broken %s" % str(res))
	_check(Game.tickets == Game.DAILY_GIFT_TICKETS + Game.AD_MAX_PER_DAY * Game.AD_TICKETS, "economy: ad tickets wrong (%d)" % Game.tickets)
	Game.daily_date_override = "2099-01-02"
	_check(Game.gift_ready() and Game.ads_left_today() == Game.AD_MAX_PER_DAY, "economy: gift / ads not renewed the next day")
	Game.daily_date_override = ""
	_check(Game.unlock_world(Game.FREE_WORLDS) == "" and Game.tickets == Game.DAILY_GIFT_TICKETS + Game.AD_MAX_PER_DAY * Game.AD_TICKETS - Game.WORLD_TICKET_COST, "economy: world did not cost %d tickets" % Game.WORLD_TICKET_COST)
	_check(Game.is_open(w4_first) and Game.unlock_world(Game.FREE_WORLDS) == "open", "economy: bought world still closed")
	if best_free_last == null:
		Game.best.erase(free_last)
	else:
		Game.best[free_last] = best_free_last
	_check(Game.world_unlocked(Game.FREE_WORLDS), "economy: a bought world closed again when the previous one has no record")
	# save + load
	var t := Game.tickets
	Game.tickets = -5
	Game.worlds_bought = {}
	Game.reload_economy()
	_check(Game.tickets == t and Game.worlds_bought.has(Game.FREE_WORLDS) and not Game.gift_ready(), "economy: not saved / loaded")
	# full version through the fake store (debug: succeeds) opens every world
	var fr := []
	Game.store = preload("res://scripts/store/fake_store.gd").new()   # v1.0: the fake store remembers the full version, so a fresh one
	Game.buy_full_version(func(r): fr.append(r))
	_check(fr == [""] and Game.full_version and Game.world_unlocked(preload("res://scripts/level_select.gd").WORLDS.size() - 1), "economy: full version did not open every world %s" % str(fr))
	Game.full_version = false
	# old save (no economy section): a world the player already reached stays open
	var cfg := ConfigFile.new()
	cfg.set_value("economy", "x", 0)
	Game.worlds_bought = {}
	Game._load_economy(cfg)
	_check(Game.worlds_bought.has(Game.FREE_WORLDS), "economy: old save lost a reached world")
	_check(Game.tickets == 0, "economy: old save should start with 0 tickets")
	# screens: the lock sign on a locked world page, and the ticket row in the shop
	Game.worlds_bought = {}
	Game.tickets = 0
	var lsb: Node = menu.find_child("LevelsButton", true, false) if menu else null
	if lsb:
		lsb.pressed.emit()
		await _wait(0.3)
		var ls: Node = menu.find_child("LevelSelect", true, false)
		if ls:
			ls.go_to_world(Game.FREE_WORLDS, false)
			await get_tree().process_frame
			_check(ls.find_child("WorldLock", true, false) != null, "economy: no lock sign on a locked world")
			_check(ls.try_unlock(Game.FREE_WORLDS) == "prev", "economy: lock sign opened before the previous world was finished")
			var bfl = Game.best.get(free_last)
			Game.best[free_last] = {"stars": 1, "time": 99.0, "coins": 0}
			_check(ls.try_unlock(Game.FREE_WORLDS) == "tickets", "economy: lock sign opened without tickets")

			await _shot("01f_world_locked")
			Game.tickets = Game.WORLD_TICKET_COST
			_check(ls.try_unlock(Game.FREE_WORLDS) == "" and Game.tickets == 0, "economy: lock sign did not open the world")
			await get_tree().process_frame
			await get_tree().process_frame
			_check(ls.find_child("WorldLock", true, false) == null, "economy: lock sign still shown on an opened world")
			if bfl == null:
				Game.best.erase(free_last)
			else:
				Game.best[free_last] = bfl
			ls.queue_free()
			await get_tree().process_frame
	var sb: Node = menu.find_child("ShopButton", true, false) if menu else null
	if sb:
		Game.gift_last = ""
		sb.pressed.emit()
		await _wait(0.3)
		var sp: Node = menu.find_child("ShopPanel", true, false)
		_check(sp != null and sp.find_child("GiftButton", true, false) != null and sp.find_child("AdButton", true, false) != null and sp.find_child("FullButton", true, false) != null, "economy: ticket row missing in the shop")
		if sp:
			_check(sp.claim_gift() and not sp.claim_gift(), "economy: shop gift button wrong")
			_check(sp.fa_money(49000) == "۴۹٬۰۰۰", "economy: price text %s" % sp.fa_money(49000))
			await get_tree().process_frame
			await _shot("01g_shop_tickets")
			sp.queue_free()
			await get_tree().process_frame
	print("ECONOMY OK tickets=%d" % Game.tickets if _fail == "" else "ECONOMY FAIL")
	Game.testing_gate = false
	Game.tickets = keep[0]
	Game.worlds_bought = keep[1]
	Game.full_version = keep[2]
	Game.gift_last = keep[3]
	Game.ad_day = keep[4]
	Game.ad_count = keep[5]
	Game.open_ids = keep[6]
	Game.achieved = keep[7]
	Game.login_day = keep[8]
	Game._refresh_unlocked()


## v0.8 shop items used in a level: each consumable is used up when a level starts and does its job.
func _shop_level_checks() -> void:
	var keep_owned: Dictionary = Game.owned.duplicate(true)
	Game.owned = {"heart": 1}
	var level = await _load_level(2)
	if level != null:
		_check(level.player.hearts == 4 and level.hud.hearts_box.get_child_count() >= 4, "shop: extra heart not given (%d)" % level.player.hearts)
		_check(int(Game.owned.get("heart", 0)) == 0, "shop: extra heart not used up")
		await _shot("01f_shop_extra_heart")
	Game.owned = {"tea": 1}
	level = await _load_level(2)
	if level != null:
		_check(level.player.powered > 0.0 and level.player.hearts == 3, "shop: extra tea not given")
		_check(int(Game.owned.get("tea", 0)) == 0, "shop: extra tea not used up")
	# a worn outfit dresses Naghi (every pose exists for it); world-6 levels keep their suit
	var keep_outfit: String = Game.outfit
	for id in Game.SHOP_ITEMS:
		if Game.SHOP_ITEMS[id].kind != "outfit":
			continue
		for pose in ["idle", "run1", "run2", "run3", "run4", "run5", "run6", "run7", "run8", "jump", "fall", "hurt", "victory", "ride"]:
			_check(ResourceLoader.exists("res://assets/sprites/hero_%s_%s.png" % [id, pose]), "shop: outfit %s has no %s pose" % [id, pose])
		Game.owned = {id: 1}
		Game.outfit = id
		level = await _load_level(2)
		if level != null:
			_check(level.player.skin_prefix() == id + "_", "shop: outfit %s not worn in a level" % id)
			await _shot("01g_shop_outfit_" + id)
	Game.outfit = keep_outfit
	Game.owned = keep_owned
	Game._save()
	await _wardrobe_level_checks()


## v0.12 level 42 "کبوترخانه‌ها": a pigeon flock is a perch; land on it and it carries Naghi over a
## wide gap (or up to a ledge), flaps at the far end, scatters and gathers again at its start.
func _level42_checks() -> void:
	_check(Game.pos_of(42) == 42 and Game.next_id(41) == 42, "level 42 not slotted after level 41")
	var level = await _load_level(42)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("168_level42_start")
	_new_level_basics(level, 42, "well")
	_walls_jumpable(level, 42)
	_check(level._flocks.size() == level.PIGEON_FLOCKS.size() and level._flocks.size() >= 5, "level 42: pigeon flocks missing")
	# every crossing flock rests by the near bank of a wide gap and reaches the far bank
	var crossings := 0
	var fc: Dictionary = {}
	for f in level._flocks:
		if absf(float(f.y0) - float(f.y1)) > 1.0:
			continue
		var gp: Array = _wide_gap_near(level, float(f.x0))
		_check(not gp.is_empty() and float(f.x0) - level.FLOCK_W / 2.0 <= float(gp[0]) + 20.0 and float(f.x1) + 100.0 >= float(gp[1]) + 20.0, "level 42: the flock at %d does not span its gap" % int(f.x0))
		crossings += 1
		if fc.is_empty():
			fc = f
	_check(crossings >= 4, "level 42: %d flock crossings, want 4+" % crossings)
	if fc.is_empty():
		return
	# hop onto the first crossing flock from the bank with a real jump, ride, step off on the far bank
	var g: Array = _wide_gap_near(level, float(fc.x0))
	_place(player, Vector2(float(g[0]) - 150.0, level.GY - 5))
	player.invuln = 5.0
	await _wait(0.3)
	var r0: int = level.flock_rides
	var hop: Array = await _hop_right(player, 2.0)
	print("LEVEL42 hop onto flock: x=", int(hop[0]), " y=", int(hop[1]), " rides ", level.flock_rides - r0)
	_check(level.flock_rides == r0 + 1 and fc.state == "fly", "level 42: a jump from the bank did not land on the flock")
	await _shot("169_level42_flock")
	var h0: int = player.hearts
	await _wait(float(fc.secs) + 0.2)
	print("LEVEL42 carried to x=", int(player.global_position.x), " y=", int(player.global_position.y), " state ", fc.state)
	_check(absf(player.global_position.x - float(fc.x1)) < 110.0 and absf(player.global_position.y - float(fc.y1)) < 12.0 and player.is_on_floor(), "level 42: the flock did not carry Naghi across")
	Input.action_press("move_right")
	await _wait(0.6)
	Input.action_release("move_right")
	_check(player.hearts == h0 and player.global_position.x > float(g[1]) and player.global_position.y <= level.GY + 2.0, "level 42: stepping off the flock did not reach the far bank")
	# it scatters, then gathers again at its start
	await _wait(level.PIGEON_HOLD + 0.4)
	_check(fc.state == "gone" and fc.cs.disabled, "level 42: the flock did not scatter")
	await _wait(level.PIGEON_BACK + 1.0)
	_check(fc.state == "rest" and absf(fc.body.position.x - float(fc.x0)) < 1.0 and not fc.cs.disabled, "level 42: the flock did not gather again at its start")
	# linger on it and you drop when it scatters (an ordinary pit: one heart, back to the checkpoint)
	player.hearts = 3
	var fell := [false]
	var cb := func(_h): fell[0] = true
	player.hurt.connect(cb)
	player.invuln = 0.0
	_place(player, Vector2(float(fc.x0), float(fc.y0) - 4.0))
	await _wait(float(fc.secs) + level.PIGEON_HOLD + 1.6)
	player.hurt.disconnect(cb)
	_check(fell[0], "level 42: standing still on the flock did not drop Naghi when it scattered")
	player.hearts = 3
	level.hud.set_hearts(3)
	await _wait(level.PIGEON_BACK + 1.2)
	# the teaching flock lifts Naghi to the ledge of coins; the last one to the souvenir ledge
	for f in [level._flocks[0], level._flocks[level._flocks.size() - 1 - level.ext_added.get("PIGEON_FLOCKS", 0)]]:
		_place(player, Vector2(float(f.x0), float(f.y0) - 4.0))
		player.invuln = 5.0
		await _wait(float(f.secs) + 0.3)
		var up_y: float = player.global_position.y
		Input.action_press("move_right")
		await _wait(0.5)
		Input.action_release("move_right")
		await _wait(0.3)
		print("LEVEL42 lift flock ", int(f.x0), ": carried to y=", int(up_y), " then x=", int(player.global_position.x), " y=", int(player.global_position.y))
		_check(absf(up_y - float(f.y1)) < 12.0 and player.is_on_floor() and absf(player.global_position.y - float(f.y1)) < 12.0 and player.global_position.x > float(f.x1) + 100.0, "level 42: the lift flock at %d did not reach its ledge" % int(f.x0))
	await _shot("170_level42_souvenir")
	_check(level.souvenir_got and Game.souvenirs.has(42), "souvenir 42 not collected")
	player.invuln = 0.0
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 42)
	await _shot("171_level42_victory")


## v0.12 level 43 "بازار مسگرها": the Isfahan world's boss level - two flock crossings and a flock up
## to the souvenir, then the grumpy giant copper pot (boss_ram.gd skin "pot") in a flat yard.
func _level43_checks() -> void:
	_check(Game.pos_of(43) == 43 and Game.next_id(42) == 43, "level 43 not slotted after level 42")
	var level = await _load_level(43)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("172_level43_start")
	_new_level_basics(level, 43, "well")
	_walls_jumpable(level, 43)
	_check(level.LEVEL_END - level.ext_len <= 19300.0 and level.BOSS.size() == 2 and level.BOSS[0] > level.CHECKPOINTS[level.CHECKPOINTS.size() - 1], "level 43: boss yard missing or before the last checkpoint")
	_check(level._flocks.size() == level.PIGEON_FLOCKS.size() and level._flocks.size() >= 2, "level 43: pigeon flocks missing")
	for f in level._flocks:
		if absf(float(f.y0) - float(f.y1)) > 1.0:
			continue
		var gp: Array = _wide_gap_near(level, float(f.x0))
		_check(not gp.is_empty() and float(f.x0) - level.FLOCK_W / 2.0 <= float(gp[0]) + 20.0 and float(f.x1) + 100.0 >= float(gp[1]) + 20.0, "level 43: the flock at %d does not span its gap" % int(f.x0))
	# the souvenir flock lifts Naghi to the ledge
	var fl: Dictionary = level._flocks[level._flocks.size() - 1 - level.ext_added.get("PIGEON_FLOCKS", 0)]
	_place(player, Vector2(float(fl.x0), float(fl.y0) - 4.0))
	player.invuln = 5.0
	await _wait(float(fl.secs) + 0.3)
	Input.action_press("move_right")
	await _wait(0.5)
	Input.action_release("move_right")
	await _wait(0.3)
	_check(level.souvenir_got and Game.souvenirs.has(43), "souvenir 43 not collected")
	var lines: Array = level.boss.LINES.get("pot", [])
	_check(lines.size() == 4, "level 43: the pot boss needs four lines")
	await _skin_boss_checks(level, player, 43, "pot")
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 43)
	await _shot("173_level43_victory")


## v0.12 level 44 "ستون‌های تخت جمشید": an old column on the near bank wobbles and falls across the gap
## when Naghi comes near; lying flat it is a bridge that stays down. Upright it is scenery, not a wall.
func _level44_checks() -> void:
	_check(Game.pos_of(44) == 44 and Game.next_id(43) == 44, "level 44 not slotted after level 43")
	var level = await _load_level(44)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("174_level44_start")
	_new_level_basics(level, 44, "well")
	_walls_jumpable(level, 44)
	_check(level._columns.size() == level.COLUMNS.size() and level._columns.size() >= 5, "level 44: columns missing")
	# every gap has its column, standing on the near bank and long enough to reach the far bank
	var wide := 0
	for i in range(level.GROUND.size() - 1):
		var a: float = float(level.GROUND[i][1])
		var b: float = float(level.GROUND[i + 1][0])
		var col: Dictionary = level.column_for(a, b)
		if b - a <= 240.0 and a >= level.ext_cut and b <= level.ext_cut + level.ext_len:
			continue   # v0.12: a plain jumpable pit of the remix stretch's climb room
		_check(not col.is_empty() and float(col.x1) >= b + 60.0 and level._over_ground(float(col.x0) - 40.0), "level 44: the gap at %d has no column that reaches across" % int(a))
		if b - a > 300.0:
			wide += 1
	_check(wide >= 5, "level 44: %d wide gaps, want 5+" % wide)
	var last: Dictionary = level._columns[level._columns.size() - 1]
	_check(last.state == "up" and last.cs.disabled, "level 44: an upright column must not be solid")
	# walk up to the first wide gap: the column wakes, wobbles, falls; then walk across it
	var g: Array = _wide_gap_near(level, 4800.0)
	var c: Dictionary = level.column_for(float(g[0]), float(g[1]))
	_place(player, Vector2(float(c.x0) - level.COLUMN_NEAR - 200.0, level.GY - 5))
	player.invuln = 5.0
	await _wait(0.3)
	_check(c.state == "up", "level 44: the column fell before Naghi came near")
	var h0: int = player.hearts
	var f0: int = level.column_falls
	Input.action_press("move_right")
	var t := 0.0
	while t < 3.0 and c.state != "down":
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if player.global_position.x > float(g[0]) - 70.0:
			Input.action_release("move_right")
	print("LEVEL44 column ", int(c.x0), ": down after ", snappedf(t, 0.01), " s, Naghi at x=", int(player.global_position.x))
	_check(c.state == "down" and level.column_falls == f0 + 1 and t > level.COLUMN_WOBBLE, "level 44: the column did not fall")
	await _shot("175_level44_column")
	await get_tree().physics_frame
	await get_tree().physics_frame
	_check(not c.cs.disabled, "level 44: the fallen column is not solid")
	Input.action_press("move_right")
	t = 0.0
	while t < 3.0 and player.global_position.x < float(g[1]) + 80.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	Input.action_release("move_right")
	await _wait(0.2)
	_check(player.hearts == h0 and player.global_position.x > float(g[1]) and player.global_position.y <= level.GY + 2.0, "level 44: walking over the fallen column did not reach the far bank")
	# it stays down
	await _wait(3.0)
	_check(c.state == "down" and not c.cs.disabled, "level 44: the column did not stay down")
	# the souvenir ledge is a plain hop from the ground
	_place(player, Vector2(_ox(level, 16180.0), level.GY - 5))
	await _wait(0.3)
	var land: Array = await _hop_right(player)
	print("LEVEL44 souvenir ledge hop: x=", int(land[0]), " y=", int(land[1]))
	await _wait(0.3)
	_check(level.souvenir_got and Game.souvenirs.has(44), "souvenir 44 not collected")
	player.invuln = 0.0
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 44)
	await _shot("176_level44_victory")


## v0.12 level 45 "موتور در جادهٔ تخت جمشید": the motorbike (level 41) and the toppling columns
## (level 44) together: full throttle reaches the edge before the column is down, so brake, let it
## fall, then ride over it; the ramps still carry a fast bike over the river gaps and the crate stack.
func _level45_checks() -> void:
	_check(Game.pos_of(45) == 45 and Game.next_id(44) == 45, "level 45 not slotted after level 44")
	var level = await _load_level(45)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("177_level45_start")
	_new_level_basics(level, 45, "well")
	_walls_jumpable(level, 45)
	_check(player.bike and player.mount != null and player.mount.visible, "level 45: not riding the motorbike")
	_check(level._columns.size() - level.ext_added.get("COLUMNS", 0) == 3, "level 45: three columns expected")
	for c in level._columns:
		var g: Array = _wide_gap_near(level, float(c.x0))
		_check(not g.is_empty() and level.column_for(float(g[0]), float(g[1])) == c and float(c.x1) >= float(g[1]) + 60.0, "level 45: the column at %d does not span its gap" % int(c.x0))
	# full throttle into the first column gap without braking: the column is not down yet, Naghi falls
	var c0: Dictionary = level._columns[0]
	var g0: Array = _wide_gap_near(level, float(c0.x0))
	var fell := [false]
	var cb := func(_h): fell[0] = true
	player.hurt.connect(cb)
	await _bike_ride(player, Vector2(float(c0.x0) - 900.0, level.GY - 5), float(g0[1]) + 100.0, 2.5)
	print("LEVEL45 no brake: column ", c0.state, " fell=", fell[0])
	_check(fell[0] and c0.state != "up", "level 45: riding flat out did not reach the edge before the column fell")
	await _wait(1.5)
	# second column: full throttle, brake from 300 px before the edge, wait, ride over
	var c1: Dictionary = level._columns[1]
	var g1: Array = _wide_gap_near(level, float(c1.x0))
	fell[0] = false
	player.hearts = 3
	await _bike_ride(player, Vector2(float(g1[0]) - 650.0, level.GY - 5), float(g1[0]) - 300.0, 3.0)   # past the crate stack
	Input.action_press("move_left")
	var t := 0.0
	while t < 3.0 and c1.state != "down":
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		player.invuln = 5.0
	Input.action_release("move_left")
	var stop_x: float = player.global_position.x
	print("LEVEL45 braked at x=", int(stop_x), " edge=", int(g1[0]), " column down after ", snappedf(t, 0.01), " s")
	_check(c1.state == "down" and stop_x < float(g1[0]) and not fell[0], "level 45: braking did not stop the bike before the edge")
	await _shot("178_level45_column")
	Input.action_press("move_right")
	t = 0.0
	while t < 3.0 and player.global_position.x < float(g1[1]) + 100.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	Input.action_release("move_right")
	_check(not fell[0] and player.global_position.x > float(g1[1]) and player.global_position.y <= level.GY + 2.0, "level 45: riding over the fallen column did not reach the far bank")
	player.hurt.disconnect(cb)
	# every ramp at a pit edge or before the crate stack carries a fast bike over
	for rp in level.RAMPS:
		var tx: float = float(rp[0]) + float(rp[1])
		var far := -1.0
		for k in level.GROUND.size() - 1:
			if absf(float(level.GROUND[k][1]) - tx) < 2.0:
				far = float(level.GROUND[k + 1][0]) + 60.0
		for c in level.CRATES:
			if float(c[0]) > tx and float(c[0]) < tx + 450.0 and int(c[1]) >= 3:
				far = float(c[0]) + 160.0
		if far < 0.0:
			continue
		var f2 := [false]
		var cb2 := func(_h): f2[0] = true
		player.hurt.connect(cb2)
		var sx: float = float(rp[0]) - 450.0
		for seg in level.GROUND:
			if float(rp[0]) >= float(seg[0]) and float(rp[0]) <= float(seg[1]):
				sx = maxf(sx, float(seg[0]) + 30.0)
		await _bike_ride(player, Vector2(sx, level.GY - 5), far, 4.0)
		player.hurt.disconnect(cb2)
		print("LEVEL45 ramp ", int(rp[0]), " -> x=", int(player.global_position.x), " fell=", f2[0])
		_check(not f2[0] and player.global_position.x >= far - 1.0, "level 45: the ramp at %d does not carry a fast bike over" % int(rp[0]))
	# the souvenir ramp reaches the high ledge
	var r_last: Array = level.RAMPS[level.RAMPS.size() - 1 - level.ext_added.get("RAMPS", 0)]   # v0.12: the level's own last ramp
	await _bike_ride(player, Vector2(float(r_last[0]) - 450.0, level.GY - 5), float(r_last[0]) + 900.0, 4.0)
	await _wait(0.3)
	print("LEVEL45 souvenir ramp: x=", int(player.global_position.x), " got=", level.souvenir_got)
	_check(level.souvenir_got and Game.souvenirs.has(45), "souvenir 45 not collected")
	player.invuln = 0.0
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 45)
	await _shot("179_level45_victory")


## v0.12 level 46 "تاب‌های باغ ارم": a garden swing over each wide gap swings on its own; its seat hangs
## just past each bank at either end, low enough to jump onto. Jump on at the near end, ride, step off.
func _level46_checks() -> void:
	_check(Game.pos_of(46) == 46 and Game.next_id(45) == 46, "level 46 not slotted after level 45")
	var level = await _load_level(46)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("180_level46_start")
	_new_level_basics(level, 46, "well")
	_walls_jumpable(level, 46)
	_check(level._swings.size() == level.SWINGS.size() and level._swings.size() >= 5, "level 46: swings missing")
	# every wide gap has its swing; at both ends the seat overlaps the bank and sits within a jump
	for i in range(level.GROUND.size() - 1):
		var a: float = float(level.GROUND[i][1])
		var b: float = float(level.GROUND[i + 1][0])
		if b - a <= 300.0:
			continue
		var sw: Dictionary = level.swing_for(a, b)
		_check(not sw.is_empty(), "level 46: the wide gap at %d has no swing" % int(a))
		if sw.is_empty():
			continue
		var th: float = float(sw.amp)
		var near := Vector2(float(sw.cx) - level.SWING_L * sin(th), float(sw.py) + level.SWING_L * cos(th))
		var far := Vector2(float(sw.cx) + level.SWING_L * sin(th), float(sw.py) + level.SWING_L * cos(th))
		_check(near.x - level.SWING_SEAT_W / 2.0 < a - 40.0 and far.x + level.SWING_SEAT_W / 2.0 > b + 40.0, "level 46: the swing at %d does not reach both banks" % int(a))
		_check(level.GY - near.y < JUMP_CLEAR - 40.0 and level.GY - near.y > 60.0, "level 46: the swing seat at %d is %d px up at its ends" % [int(a), int(level.GY - near.y)])
	# the first swing: wait at the edge, jump as it comes, ride, step off on the far bank
	var s0: Dictionary = level._swings[0]
	var a0: float = float(s0.a)
	var b0: float = float(s0.b)
	_place(player, Vector2(a0 - 20.0, level.GY - 5))
	player.invuln = 5.0
	await _wait(0.3)
	var h0: int = player.hearts
	var fell := [false]
	var cb := func(_h): fell[0] = true
	player.hurt.connect(cb)
	var t := 0.0
	while t < 5.0 and not (level.swing_to_near(s0) > 0.45 and level.swing_to_near(s0) < 0.55):
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	Input.action_press("jump")
	await _wait(0.4)
	Input.action_release("jump")
	t = 0.0
	var rode := false
	while t < 4.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		var seat: Vector2 = level.swing_seat(s0)
		if player.is_on_floor() and absf(player.global_position.y - seat.y) < 20.0:
			rode = true
			if seat.x > b0 - 60.0:
				break
	print("LEVEL46 swing ", int(a0), ": rode=", rode, " seat at x=", int(level.swing_seat(s0).x), " Naghi x=", int(player.global_position.x))
	_check(rode and not fell[0], "level 46: a jump from the bank did not land on the swing")
	await _shot("181_level46_swing")
	Input.action_press("move_right")
	await _wait(0.6)
	Input.action_release("move_right")
	await _wait(0.3)
	_check(not fell[0] and player.hearts == h0 and player.global_position.x > b0 and player.global_position.y <= level.GY + 2.0, "level 46: stepping off the swing did not reach the far bank")
	# a rider that stays on is carried back and forth and never dropped
	var s1: Dictionary = level._swings[1]
	_place(player, level.swing_seat(s1) - Vector2(0, 4))
	await _wait(float(s1.period) * 1.5)
	var seat1: Vector2 = level.swing_seat(s1)
	print("LEVEL46 ride on: Naghi y=", int(player.global_position.y), " seat y=", int(seat1.y))
	_check(not fell[0] and absf(player.global_position.y - seat1.y) < 20.0, "level 46: standing still on a swing dropped Naghi")
	player.hurt.disconnect(cb)
	# the souvenir ledge is a plain hop from the ground
	_place(player, Vector2(_ox(level, 16180.0), level.GY - 5))
	await _wait(0.3)
	await _hop_right(player)
	await _wait(0.3)
	_check(level.souvenir_got and Game.souvenirs.has(46), "souvenir 46 not collected")
	player.invuln = 0.0
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 46)
	await _shot("182_level46_victory")


## v0.12 level 47 "شیر سنگی تخت جمشید": the Fars world's boss level - a garden swing, a toppling column,
## a hop up to the souvenir, then the grumpy old sandstone lion (boss_ram.gd skin "lion") in a flat yard.
func _level47_checks() -> void:
	_check(Game.pos_of(47) == 47 and Game.next_id(46) == 47, "level 47 not slotted after level 46")
	var level = await _load_level(47)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("183_level47_start")
	_new_level_basics(level, 47, "well")
	_walls_jumpable(level, 47)
	_check(level.LEVEL_END - level.ext_len <= 19300.0 and level.BOSS.size() == 2 and level.BOSS[0] > level.CHECKPOINTS[level.CHECKPOINTS.size() - 1], "level 47: boss yard missing or before the last checkpoint")
	_check(level._swings.size() - level.ext_added.get("SWINGS", 0) == 1 and level._columns.size() - level.ext_added.get("COLUMNS", 0) == 1, "level 47: the swing and the column expected")
	for i in range(level.GROUND.size() - 1):
		var a: float = float(level.GROUND[i][1])
		var b: float = float(level.GROUND[i + 1][0])
		if b - a > 300.0:
			_check(not level.swing_for(a, b).is_empty() or not level.column_for(a, b).is_empty(), "level 47: the wide gap at %d has no swing or column" % int(a))
	# no gap in the boss yard
	for i in range(level.GROUND.size() - 1):
		_check(float(level.GROUND[i][1]) < float(level.BOSS[0]) - 300.0, "level 47: a gap in the boss yard")
	# the souvenir ledge is a plain hop from the ground
	_place(player, Vector2(_ox(level, 14900.0), level.GY - 5))
	player.invuln = 5.0
	await _wait(0.3)
	await _hop_right(player)
	await _wait(0.3)
	_check(level.souvenir_got and Game.souvenirs.has(47), "souvenir 47 not collected")
	var lines: Array = level.boss.LINES.get("lion", [])
	_check(lines.size() == 4, "level 47: the lion boss needs four lines")
	await _skin_boss_checks(level, player, 47, "lion")
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 47)
	await _shot("184_level47_victory")


## v0.13 level 48 "طناب‌های جنگل گلستان": vines (ROPES). A vine is grabbed by touching it in the air;
## the hanging swing is a pendulum; a jump lets go with its momentum. Each wide gap has its vine(s),
## reachable from a jump at the edge, and a release carries Naghi on to the next vine or the far bank.
func _level48_checks() -> void:
	_check(Game.pos_of(48) == 48 and Game.next_id(47) == 48, "level 48 not slotted after level 47")
	var level = await _load_level(48)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("185_level48_start")
	_new_level_basics(level, 48, "well")
	_walls_jumpable(level, 48)
	_check(level._ropes.size() == level.ROPES.size() and level._ropes.size() >= 8, "level 48: vines missing")
	# every gap wider than a plain jump has a vine in it
	for i in range(level.GROUND.size() - 1):
		var a: float = float(level.GROUND[i][1])
		var b: float = float(level.GROUND[i + 1][0])
		if b - a <= 320.0:
			continue
		var rp: Dictionary = level.rope_after(a - 10.0)
		_check(not rp.is_empty() and float(rp.pivot.x) < b, "level 48: the wide gap at %d has no vine" % int(a))
	# the teaching vine over safe ground: jump, grab, let go, land on the ground
	var g0: int = player.rope_grabs
	_place(player, Vector2(1980.0, level.GY - 5))
	player.invuln = 5.0
	await _wait(0.3)
	var res: Array = await _vine_run(level, player, 3000.0, 4.0)
	_check(player.rope_grabs > g0 and res[0], "level 48: the teaching vine was not grabbed or let go")
	await _shot("186_level48_vine")
	# a single-vine gap, the two-vine chain and the three-vine chain, from the bank edge
	var h0: int = player.hearts
	var fell := [false]
	var cb := func(_h): fell[0] = true
	player.hurt.connect(cb)
	for edge in [5000.0, 9200.0, _ox(level, 14400.0)]:
		var far: float = 0.0
		for gi in range(level.GROUND.size()):
			if float(level.GROUND[gi][0]) > edge:
				far = float(level.GROUND[gi][0])
				break
		player.drop_rope()
		_place(player, Vector2(edge - 60.0, level.GY - 5))
		player.invuln = 5.0
		await _wait(0.3)
		var g1: int = player.rope_grabs
		res = await _vine_run(level, player, far + 200.0, 6.0)
		print("LEVEL48 vine gap ", int(edge), ": grabs=", player.rope_grabs - g1, " landed x=", int(player.global_position.x), " far=", int(far))
		_check(not fell[0] and res[0] and player.global_position.x > far and player.is_on_floor(), "level 48: the vines over the gap at %d did not carry Naghi across" % int(edge))
	player.hurt.disconnect(cb)
	_check(player.hearts == h0, "level 48: hurt on the vines")
	# the souvenir ledge is a plain hop from the ground
	player.drop_rope()
	_place(player, Vector2(_ox(level, 16180.0), level.GY - 5))
	await _wait(0.3)
	await _hop_right(player)
	await _wait(0.3)
	_check(level.souvenir_got and Game.souvenirs.has(48), "souvenir 48 not collected")
	player.invuln = 0.0
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 48)
	await _shot("187_level48_victory")


## v0.13: run right, jump at the next edge/vine, let go of each vine once swung forward, until x >= to
## on the ground. Returns [reached].
func _vine_run(level: Node, player: CharacterBody2D, to: float, max_t: float) -> Array:
	Input.action_press("move_right")
	Input.action_press("jump")
	var t := 0.0
	var held := true
	var ok := false
	while t < max_t:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if not player.rope.is_empty():
			var nxt: Dictionary = level.rope_after(float(player.rope.pivot.x))
			var chain: bool = not nxt.is_empty() and float(nxt.pivot.x) - float(player.rope.pivot.x) < 400.0
			if player.rope_th >= (0.3 if chain else 0.45) and player.rope_w > 0.0 and not held:
				Input.action_press("jump")
				held = true
			elif held and player.rope_th < 0.2:
				Input.action_release("jump")
				held = false
		elif held and t > 0.3:
			Input.action_release("jump")
			held = false
		if player.is_on_floor() and player.global_position.x >= to - 200.0 and t > 0.5 and player.rope_grabs > 0:
			ok = true
			if player.global_position.x >= to:
				break
	Input.action_release("jump")
	Input.action_release("move_right")
	return [ok]


## v0.13 level 49 "قایق در خلیج گرگان": the bay is water pits; every wide channel has a boat or a vine
## (level 48), and the vine channels are crossed from the bank edge.
func _level49_checks() -> void:
	_check(Game.pos_of(49) == 49 and Game.next_id(48) == 49, "level 49 not slotted after level 48")
	var level = await _load_level(49)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("188_level49_start")
	_new_level_basics(level, 49, "well")
	_walls_jumpable(level, 49)
	_check(level.PIT_WATER and level.BOATS.size() >= 3 and level._ropes.size() >= 4, "level 49: boats or vines missing")
	for i in range(level.GROUND.size() - 1):
		var a: float = float(level.GROUND[i][1])
		var b: float = float(level.GROUND[i + 1][0])
		if b - a <= 320.0:
			continue
		var boat := false
		for bt in level.BOATS:
			if float(bt[0]) < a and float(bt[1]) > b - 60.0:
				boat = true
		var rp: Dictionary = level.rope_after(a - 10.0)
		var vine: bool = not rp.is_empty() and float(rp.pivot.x) < b
		_check(boat or vine, "level 49: the channel at %d has no boat or vine" % int(a))
	var h0: int = player.hearts
	var fell := [false]
	var cb := func(_h): fell[0] = true
	player.hurt.connect(cb)
	for edge in [_ox(level, 5000.0), _ox(level, 9600.0), _ox(level, 13300.0)]:
		var far: float = 0.0
		for gi in range(level.GROUND.size()):
			if float(level.GROUND[gi][0]) > edge:
				far = float(level.GROUND[gi][0])
				break
		player.drop_rope()
		_place(player, Vector2(edge - 60.0, level.GY - 5))
		player.invuln = 5.0
		await _wait(0.3)
		await _vine_run(level, player, far + 200.0, 6.0)
		print("LEVEL49 vine channel ", int(edge), ": landed x=", int(player.global_position.x), " far=", int(far))
		_check(not fell[0] and player.global_position.x > far and player.is_on_floor(), "level 49: the vines over the channel at %d did not carry Naghi across" % int(edge))
	player.hurt.disconnect(cb)
	_check(player.hearts == h0, "level 49: hurt on the vines")
	await _shot("189_level49_vine")
	player.drop_rope()
	_place(player, Vector2(_ox(level, 16080.0), level.GY - 5))
	await _wait(0.3)
	await _hop_right(player)
	await _wait(0.3)
	_check(level.souvenir_got and Game.souvenirs.has(49), "souvenir 49 not collected")
	player.invuln = 0.0
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 49)
	await _shot("190_level49_victory")


## v0.13 level 50 "فرار از گراز در دره": the vines in a chase - a wild boar (a parked CHASER) wakes past
## its trigger and runs after Naghi until the gorge's end; every ravine has its vine(s).
func _level50_checks() -> void:
	_check(Game.pos_of(50) == 50 and Game.next_id(49) == 50, "level 50 not slotted after level 49")
	var level = await _load_level(50)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("191_level50_start")
	_new_level_basics(level, 50, "well")
	_walls_jumpable(level, 50)
	_check(level._chasers.size() - level.ext_added.get("CHASERS", 0) == 1 and str(level._chasers[0].kind) == "boar" and level._chasers[0].state == "parked", "level 50: the parked boar missing")
	for i in range(level.GROUND.size() - 1):
		var a: float = float(level.GROUND[i][1])
		var b: float = float(level.GROUND[i + 1][0])
		if b - a <= 320.0:
			continue
		var rp: Dictionary = level.rope_after(a - 10.0)
		_check(not rp.is_empty() and float(rp.pivot.x) < b, "level 50: the ravine at %d has no vine" % int(a))
	# the boar wakes past its trigger and stays behind Naghi
	_place(player, Vector2(3100.0, level.GY - 5))
	player.invuln = 5.0
	await _wait(0.2)
	Input.action_press("move_right")
	await _wait(0.8)
	Input.action_release("move_right")
	var ch: Dictionary = level._chasers[0]
	_check(ch.state == "chase" and ch.node.global_position.x < player.global_position.x, "level 50: the boar did not wake behind Naghi")
	await _shot("192_level50_boar")
	# the vine chains outrun the boar: cross the two-vine and three-vine ravines without a hit
	var fell := [false]
	var cb := func(_h): fell[0] = true
	player.hurt.connect(cb)
	for edge in [7800.0, 12000.0]:
		var far: float = 0.0
		for gi in range(level.GROUND.size()):
			if float(level.GROUND[gi][0]) > edge:
				far = float(level.GROUND[gi][0])
				break
		player.drop_rope()
		_place(player, Vector2(edge - 60.0, level.GY - 5))
		level.reset_chasers()
		player.invuln = 5.0
		await _wait(0.3)
		await _vine_run(level, player, far + 200.0, 6.0)
		print("LEVEL50 vine ravine ", int(edge), ": landed x=", int(player.global_position.x), " far=", int(far), " boar x=", int(ch.node.global_position.x))
		_check(not fell[0] and player.global_position.x > far and player.is_on_floor(), "level 50: the vines over the ravine at %d did not carry Naghi across" % int(edge))
	player.hurt.disconnect(cb)
	player.drop_rope()
	_place(player, Vector2(_ox(level, 16380.0), level.GY - 5))
	await _wait(0.3)
	_check(ch.state == "done", "level 50: the boar did not give up at the gorge's end")
	await _hop_right(player)
	await _wait(0.3)
	_check(level.souvenir_got and Game.souvenirs.has(50), "souvenir 50 not collected")
	player.invuln = 0.0
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 50)
	await _shot("193_level50_victory")


## v0.13 level 51 "گراز بزرگ جنگل گلستان": the Golestan world's boss level - vines over the ravines, a
## hop up to the souvenir, then the big wild boar (boss_ram.gd skin "boar") in a flat clearing.
func _level51_checks() -> void:
	_check(Game.pos_of(51) == 51 and Game.next_id(50) == 51, "level 51 not slotted after level 50")
	var level = await _load_level(51)
	if level == null:
		return
	var player: CharacterBody2D = level.player
	await _shot("194_level51_start")
	_new_level_basics(level, 51, "well")
	_walls_jumpable(level, 51)
	_check(level.LEVEL_END - level.ext_len <= 19300.0 and level.BOSS.size() == 2 and level.BOSS[0] > level.CHECKPOINTS[level.CHECKPOINTS.size() - 1], "level 51: boss yard missing or before the last checkpoint")
	for i in range(level.GROUND.size() - 1):
		var a: float = float(level.GROUND[i][1])
		var b: float = float(level.GROUND[i + 1][0])
		_check(a < float(level.BOSS[0]) - 300.0 or b - a <= 1.0, "level 51: a gap in the boss clearing")
		if b - a <= 320.0:
			continue
		var rp: Dictionary = level.rope_after(a - 10.0)
		_check(not rp.is_empty() and float(rp.pivot.x) < b, "level 51: the ravine at %d has no vine" % int(a))
	_place(player, Vector2(_ox(level, 14780.0), level.GY - 5))
	player.invuln = 5.0
	await _wait(0.3)
	await _hop_right(player)
	await _wait(0.3)
	_check(level.souvenir_got and Game.souvenirs.has(51), "souvenir 51 not collected")
	var lines: Array = level.boss.LINES.get("boar", [])
	_check(lines.size() == 4, "level 51: the boar boss needs four lines")
	await _skin_boss_checks(level, player, 51, "boar")
	player.hearts = 3
	level.hud.set_hearts(3)
	await _finish_level(level, player, 51)
	await _shot("195_level51_victory")


## v1.0 festival screenshots (1280x720, --shots only). Taken first, before the long check run, so
## CI's screenshot time limit never cuts them: the menu (version 1.0.0), the level 51 boar boss,
## Golestan bees, Nowruz petals, a balloon ride, swimming, a meteor ring (+ icicles as a spare).
func _festival_shots() -> void:
	await _wait(0.9)
	await _shot("festival_1_menu")
	var keep_tut: bool = Game.tutorial_seen
	var keep_intro: Dictionary = Game.intro_seen.duplicate()
	Game.tutorial_seen = true   # no first-play hint or world card over the pictures
	for wi in 20:
		Game.intro_seen[wi] = true
	var lv = await _load_level(51)
	if lv != null:
		var p: CharacterBody2D = lv.player
		p.invuln = 60.0
		_place(p, Vector2(float(lv.BOSS[0]) + 100.0, lv.GY - 5))
		await _wait(1.6)
		if lv.boss != null:
			var side := 320.0 if lv.boss.global_position.x < (float(lv.BOSS[0]) + float(lv.BOSS[1])) * 0.5 else -320.0
			_place(p, Vector2(lv.boss.global_position.x + side, lv.GY - 5))
			p.invuln = 60.0
			for _f in 3:
				await get_tree().physics_frame
		await _fest_shot(p, "festival_2_boss51")
	for spec in [[48, "festival_3_bees"], [15, "festival_3b_icicles"]]:
		lv = await _load_level(int(spec[0]))
		if lv == null:
			continue
		var g: Array = lv.GADGETS[0]
		lv.player.invuln = 60.0
		_place(lv.player, Vector2(float(g[1]) + 260.0, lv.GY - 5))
		await _wait(1.2)
		lv.player.invuln = 60.0
		await _fest_shot(lv.player, str(spec[1]))
	var keep_t: int = Game.tickets
	var keep_y: int = Game.nowruz_year
	Game.daily_date_override = "2027-03-21"
	Game.goto_level(1)
	await _wait(1.5)
	await _shot("festival_4_nowruz")
	Game.daily_date_override = ""
	Game.tickets = keep_t
	Game.nowruz_year = keep_y
	lv = await _load_level(12)
	if lv != null:
		var bs := get_tree().get_nodes_in_group("balloons")
		if bs.size() > 0:
			lv.player.invuln = 60.0
			_place(lv.player, (bs[0] as Node2D).global_position + Vector2(0, -30))
			await _wait(1.8)
		await _fest_shot(lv.player, "festival_5_balloon")
	lv = await _load_level(23)
	if lv != null:
		lv.player.invuln = 60.0
		_place(lv.player, Vector2(3900, 700))   # the lagoon, as in the level 23 checks
		await _wait(1.0)
		await _tap_action("jump", 0.05)
		await _wait(0.15)
		await _fest_shot(lv.player, "festival_6_swim")
	lv = await _load_level(25)
	if lv != null and not lv._meteors.is_empty():
		var m: Dictionary = lv._meteors[0]
		lv.player.invuln = 60.0
		_place(lv.player, Vector2(float(m.x) - 160.0, lv.GY - 5))
		await _wait(0.6)
		m.t = float(m.period) - lv.METEOR_FALL - 0.3
		await _wait(0.4)
		await _fest_shot(lv.player, "festival_7_meteor")
	# store set: a world-one level mid-run and the shop screen
	lv = await _load_level(3)
	if lv != null:
		lv.player.invuln = 60.0
		_place(lv.player, Vector2(1400, lv.GY - 5))
		await _wait(1.0)
		await _fest_shot(lv.player, "store_world1")
	Game.tutorial_seen = keep_tut
	Game.intro_seen = keep_intro
	Game._save()
	Game.goto_menu()
	await _wait(1.0)
	var menu: Node = get_tree().current_scene
	var sb: Node = menu.find_child("ShopButton", true, false) if menu else null
	if sb:
		sb.pressed.emit()
		await _wait(0.6)
		await _shot("store_shop")
		var sp: Node = menu.find_child("ShopPanel", true, false)
		if sp:
			sp.queue_free()
		await _wait(0.3)


## A festival picture with Naghi drawn: the invulnerability blink can hide his sprite on the frame.
func _fest_shot(p: CharacterBody2D, name: String) -> void:
	p.invuln = 0.0
	await get_tree().physics_frame
	p.sprite.visible = true
	await _shot(name)
	p.invuln = 60.0


## v1.0 test store driver whose price_of() gives "" (the shop must show "—").
class EmptyPriceStore extends RefCounted:
	func purchase(_sku: String, done: Callable) -> void:
		done.call("unavailable")

	func owned_skus() -> Array:
		return []

	func price_of(_sku: String) -> String:
		return ""


## The text of a shop button's label ("" when missing).
func _btn_text(root: Node, nm: String) -> String:
	var b: Node = root.find_child(nm, true, false)
	if b == null or b.get_child_count() == 0 or not (b.get_child(0) is Label):
		return ""
	return (b.get_child(0) as Label).text


## v1.0: empty owner config keeps the fake drivers (release: "—" prices); a filled config without the
## plugin singleton also keeps them; the shipped store_config.cfg must stay empty.
func _driver_config_checks() -> void:
	var D = preload("res://scripts/store/drivers.gd")
	var shipped: Dictionary = D.read_config()
	_check(shipped.rsa == "" and shipped.ad_app == "" and shipped.ad_rewarded == "", "drivers: store_config.cfg in the repo is not empty")
	_check(D.store_state(shipped) == "empty_config" and D.ads_state(shipped) == "empty_config", "drivers: empty config state wrong")
	var missing: Dictionary = D.read_config("res://no_such_config.cfg")
	_check(D.store_state(missing) == "empty_config", "drivers: missing config not empty")
	var filled := {"rsa": "MIIB-test", "ad_app": "app-test", "ad_rewarded": "zone-test"}
	_check(D.store_state(filled) == "no_plugin" and D.ads_state(filled) == "no_plugin", "drivers: filled config without plugin: %s %s" % [D.store_state(filled), D.ads_state(filled)])
	var s1 = D.make_store(shipped)
	var a1 = D.make_ads(shipped)
	_check(s1 != null and s1.has_method("purchase") and s1.has_method("consume") and s1.has_method("owned_skus") and s1.has_method("price_of") and a1 != null and a1.has_method("show_rewarded"), "drivers: empty config gave no fake driver")
	_check(Game.store != null and Game.store.get_script() == preload("res://scripts/store/fake_store.gd"), "drivers: Game.store is not the fake driver")
	_check(not Game.INTERSTITIAL_ENABLED, "drivers: interstitial turned on")
	print("DRIVER CONFIG CHECKS ", "OK" if _fail == "" else "FAIL")


## v1.0 ticket packs are consumed: buy tickets_5, consume, buy again (10 tickets); an unconsumed pack
## can't be bought twice; restore gives back only the full version and never tickets.
func _consume_checks() -> void:
	var keep_store = Game.store
	var keep_t: int = Game.tickets
	var keep_fv: bool = Game.full_version
	var fs = preload("res://scripts/store/fake_store.gd").new()
	Game.store = fs
	Game.tickets = 0
	var r := []
	Game.buy_tickets("tickets_5", func(x): r.append(x))
	_check(r == [""] and Game.tickets == 5 and fs.unconsumed.is_empty(), "consume: first tickets_5 %s -> %d, unconsumed %s" % [str(r), Game.tickets, str(fs.unconsumed)])
	Game.buy_tickets("tickets_5", func(x): r.append(x))
	_check(r == ["", ""] and Game.tickets == 10 and fs.unconsumed.is_empty(), "consume: second tickets_5 %s -> %d" % [str(r), Game.tickets])
	# straight to the driver: a pack that was not consumed can't be bought again
	var d := []
	fs.purchase("tickets_15", func(x): d.append(x))
	fs.purchase("tickets_15", func(x): d.append(x))
	_check(d == ["", "owned"] and fs.unconsumed == ["tickets_15"], "consume: unconsumed pack bought twice %s" % str(d))
	fs.consume("tickets_15", func(x): d.append(x))
	fs.purchase("tickets_15", func(x): d.append(x))
	fs.consume("tickets_15", func(x): d.append(x))
	fs.consume("tickets_15", func(x): d.append(x))
	_check(d == ["", "owned", "", "", "", "not_owned"] and fs.unconsumed.is_empty(), "consume: consume / buy again %s" % str(d))
	# restore: only FULL_SKU, an unconsumed pack gives no tickets
	fs.purchase("tickets_5", func(x): d.append(x))
	fs.purchase(Game.FULL_SKU, func(x): d.append(x))
	Game.full_version = false
	Game.tickets = 10
	_check(Game.restore_purchases() and Game.full_version and Game.tickets == 10, "consume: restore gave tickets or no full version (%d)" % Game.tickets)
	_check(not Game.restore_purchases() and Game.tickets == 10, "consume: second restore changed something")
	print("CONSUME CHECKS ", "OK" if _fail == "" else "FAIL", " tickets ", Game.tickets)
	Game.store = keep_store
	Game.tickets = keep_t
	Game.full_version = keep_fv
	Game._save()


## v0.15 test store driver: owned_skus() answers what the test sets.
class RestoreStore extends RefCounted:
	var skus: Array = []

	func purchase(_sku: String, done: Callable) -> void:
		done.call("unavailable")

	func owned_skus() -> Array:
		return skus


## v0.15 rollers (worlds 1-2): every rolling stretch lies on one ground segment with nothing solid in it.
func _roller_zone_checks(level: Node, n: int) -> void:
	var zones: Array = []
	for rl in level.ROLLERS:
		zones.append([float(rl[0]), float(rl[1])])
	for gd in level.GADGETS:   # v0.16 second world mechanics use the same clear-stretch rule
		if str(gd[0]) == "portal":   # a portal pair: both mouths on clear ground (it skips what is between)
			zones.append([float(gd[1]) - 80.0, float(gd[1]) + 80.0])
			zones.append([float(gd[2]) - 80.0, float(gd[2]) + 250.0])
		else:
			zones.append([float(gd[1]), float(gd[2])])
		_check(["lantern", "pad", "icicle", "belt", "crab", "portal", "devil", "boost", "spear", "bees"].has(str(gd[0])), "level %d: unknown gadget %s" % [n, str(gd[0])])
	for rl in zones:
		var x0 := float(rl[0])
		var x1 := float(rl[1])
		var on_one := false
		for g in level.GROUND:
			if x0 >= float(g[0]) and x1 <= float(g[1]):
				on_one = true
		_check(on_one, "level %d: roller stretch %d..%d crosses a pit" % [n, int(x0), int(x1)])
		for c in level.CRATES:
			_check(float(c[0]) < x0 - 50.0 or float(c[0]) > x1 + 50.0, "level %d: crate in roller stretch at %d" % [n, int(c[0])])
		for p in level.PILLARS:
			_check(float(p[0]) < x0 - 50.0 or float(p[0]) > x1 + 50.0, "level %d: pillar in roller stretch at %d" % [n, int(p[0])])
		for p in level.PIPES:
			_check(float(p[0]) < x0 - 50.0 or float(p[0]) > x1 + 50.0, "level %d: pipe in roller stretch at %d" % [n, int(p[0])])
		for w in level.STONE_WALLS:
			_check(float(w[1]) < x0 or float(w[0]) > x1, "level %d: wall in roller stretch at %d" % [n, int(w[0])])
		_check(x1 < level.GOAL_X - 300.0, "level %d: roller at the goal" % n)


## v0.15: rollers, world card mechanic line, goal chips, Nowruz event, souvenir count, chase climaxes.
func _v15_checks() -> void:
	# a roller: side = hit, from above while falling = bonk, far = nothing
	var ro := Node2D.new()
	ro.set_script(preload("res://scripts/roller.gd"))
	add_child(ro)
	ro.setup(0.0, 1000.0, 10.0, "melon", 0.0)
	_check(ro.tick(0.0, Vector2(1000, 600), false) == "hit", "roller: side contact is not a hit")
	_check(ro.tick(0.0, Vector2(1000, 600 - 2.0 * ro.r - 4.0), true) == "bonk", "roller: landing on it is not a bounce")
	_check(ro.tick(0.0, Vector2(1400, 600), false) == "", "roller: hits from afar")
	_check(ro.tick(2.0, Vector2(1000, 600), false) == "" and absf(ro.position.x - (1000.0 - 2.0 * ro.SPEED)) < 1.0, "roller: does not roll left")
	ro.queue_free()
	# v0.16 gadgets: a low lantern hits, a pad launches, a falling icicle hits, a belt carries
	var G = preload("res://scripts/gadget.gd")
	var ga := Node2D.new()
	ga.set_script(G)
	add_child(ga)
	ga.setup("lantern", 1000.0, 1000.0, 3.0, 0.0)
	_check(ga.tick(0.0, Vector2(1000, 600), 0.0, true) == "hit", "gadget: a lantern at the bottom of its swing misses Naghi")
	ga.t = 0.75 - 0.0001   # a quarter swing: up on a side
	_check(ga.tick(0.0, Vector2(1000, 600), 0.0, true) == "", "gadget: a lantern up on its side still hits")
	ga.setup("pad", 2000.0, 2000.0, 600.0, 0.0)
	_check(ga.tick(0.0, Vector2(2000, 600), 0.0, true) == "launch", "gadget: a pad does not launch")
	_check(ga.tick(0.0, Vector2(2200, 600), 0.0, true) == "", "gadget: a pad launches from afar")
	ga.setup("icicle", 3000.0, 3000.0, 400.0, 0.0)
	ga.tick(0.0, Vector2(2800, 600), 0.0, true)
	var got := ""
	for i in 120:
		var r: String = ga.tick(1.0 / 60.0, Vector2(3000, 600), 0.0, true)
		if r == "hit":
			got = r
			break
	_check(got == "hit", "gadget: an icicle never fell on Naghi standing under it")
	ga.setup("belt", 4000.0, 4800.0, -130.0, 0.0)
	ga.tick(0.1, Vector2(4400, 600), 0.0, true)
	_check(ga.push == -130.0, "gadget: a belt does not carry Naghi")
	ga.tick(0.1, Vector2(4400, 500), -300.0, false)
	_check(ga.push == 0.0, "gadget: a belt carries Naghi in the air")
	ga.setup("crab", 5000.0, 5000.0, 400.0, 0.0)
	_check(ga.tick(0.0, Vector2(5000, 600), 0.0, true) == "hit", "gadget: a crab side does not hit")
	_check(ga.tick(0.0, Vector2(5000, 560), 300.0, false) == "bonk", "gadget: landing on a crab does not bounce")
	_check(ga.tick(0.0, Vector2(5000, 600), 0.0, true) == "", "gadget: a flipped crab still hits")
	ga.setup("portal", 6000.0, 7000.0, 0.0, 0.0)
	_check(ga.tick(0.0, Vector2(6000, 600), 0.0, true) == "teleport", "gadget: a portal does not teleport")
	_check(ga.tick(0.1, Vector2(6000, 600), 0.0, true) == "", "gadget: a portal has no cool-down")
	ga.setup("devil", 8000.0, 8000.0, 4.0, 0.0)
	_check(ga.tick(0.0, Vector2(8000, 600), 0.0, true) == "whirl", "gadget: a dust devil does not throw Naghi up")
	ga.setup("boost", 9000.0, 9000.0, 300.0, 0.0)
	_check(ga.tick(0.0, Vector2(9000, 600), 0.0, true) == "boost" and ga.push > 0.0, "gadget: a boost tile does not push")
	ga.setup("spear", 10000.0, 10000.0, 300.0, 0.0)
	_check(ga.spear_state(0) == "in" and ga.tick(0.0, Vector2(10000, 600), 0.0, true) == "", "gadget: spears start out")
	_check(ga.tick(2.0, Vector2(10000, 600), 0.0, true) == "hit", "gadget: spears out do not hit")
	ga.setup("bees", 11000.0, 11000.0, 400.0, 0.0)
	var bee_hit := false
	for i in 200:
		if ga.tick(1.0 / 60.0, Vector2(11000, 600), 0.0, true) == "hit":
			bee_hit = true
	_check(bee_hit, "gadget: bees never reach Naghi standing under them")
	ga.queue_free()
	# in a level: standing in its stretch costs a heart
	var level = await _load_level(1)
	if level != null:
		var player: CharacterBody2D = level.player
		var rl: Array = level.ROLLERS[0]
		_place(player, Vector2(float(rl[0]) + 120.0, level.GY - 5))
		player.invuln = 0.0
		var h0: int = player.hearts
		var t := 0.0
		while level.roller_hits == 0 and t < float(rl[2]) + 6.0:
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		print("V15 roller hit after ", snappedf(t, 0.1), " s hearts ", h0, " -> ", player.hearts)
		_check(level.roller_hits >= 1 and player.hearts < h0, "roller never hit Naghi standing in its stretch")
		player.hearts = 3
		player.invuln = 3.0
	# world card: every world names its mechanic
	var Story = preload("res://scripts/story.gd")
	_check(Story.MECH_LINES.size() == 12, "world card: mechanic lines for 12 worlds")
	if level != null:
		var wc: Control = Story.world_card(level.hud.root, 4)
		var ml: Label = wc.find_child("WorldMech", true, false)
		_check(ml != null and ml.text.contains("یخ"), "world card: no mechanic line")
		wc.queue_free()
		var row: HBoxContainer = level.hud.objectives_row(Game.STAR_COINS, Game.BIT_NOHIT, 95.0)
		_check(row.get_child_count() == 4 and _latin_digits(row) == "", "goal chips: wrong count or Latin digits")
		row.free()
	# snow world: ice in every level; desert worlds keep their sand
	for id in [15, 16, 17, 18]:
		var lv = load("res://scripts/level%d.gd" % id).new()
		lv._setup()
		_check(not lv.ICE.is_empty(), "snow world: level %d has no ice" % id)
		lv.free()
	# souvenirs: SOUVENIR_TOTAL levels hide one, and every world has at least one
	var with_sv := 0
	var worlds_sv := {}
	for id in range(1, Game.LEVEL_COUNT + 1):
		var lv = load("res://scripts/level%d.gd" % id).new()
		lv._setup()
		if not lv.SOUVENIR.is_empty():
			with_sv += 1
			worlds_sv[Game.world_of_id(id)] = true
			_check(ResourceLoader.exists(str(lv.SOUVENIR[2])), "souvenir art missing in level %d" % id)
		lv.free()
	_check(with_sv == Game.SOUVENIR_TOTAL and worlds_sv.size() == 12, "souvenirs: %d levels / %d worlds" % [with_sv, worlds_sv.size()])
	# Nowruz: 20 Mar .. 2 Apr, one عیدی per year, nothing while the clock was turned back
	var keep_t: int = Game.tickets
	var keep_y: int = Game.nowruz_year
	Game.nowruz_year = 0
	Game.daily_date_override = "2027-03-10"
	_check(not Game.nowruz_active() and not Game.claim_nowruz_eidi(), "nowruz: active before 20 March")
	Game.daily_date_override = "2027-03-21"
	_check(Game.nowruz_active() and Game.claim_nowruz_eidi() and Game.tickets == keep_t + Game.NOWRUZ_EIDI, "nowruz: no عیدی")
	_check(not Game.claim_nowruz_eidi() and Game.tickets == keep_t + Game.NOWRUZ_EIDI, "nowruz: عیدی given twice")
	Game.daily_date_override = "2027-04-03"
	_check(not Game.nowruz_active(), "nowruz: still on after 2 April")
	Game.clock_test = true
	Game.last_seen = "2028-04-10"
	Game.daily_date_override = "2028-03-25"
	_check(not Game.nowruz_active() and not Game.claim_nowruz_eidi(), "nowruz: turned-back clock gave the عیدی")
	Game.last_seen = ""
	_check(Game.claim_nowruz_eidi() and Game.nowruz_year == 2028, "nowruz: next year's عیدی missing")
	Game.clock_test = false
	Game.daily_date_override = ""
	Game.tickets = keep_t
	Game.nowruz_year = keep_y
	Game._save()
	# end-of-world chases: Turkey and Syria now end with one, parked until the run-in to the goal
	for id in [31, 33]:
		var lv = load("res://scripts/level%d.gd" % id).new()
		lv._setup()
		lv._apply_ext()
		_check(lv.CHASERS.size() == 1 and float(lv.CHASERS[0][2]) > lv.GOAL_X - 4000.0 and float(lv.CHASERS[0][3]) < lv.GOAL_X, "level %d: no end chase before the goal" % id)
		lv.free()
