extends Node
## Automated smoke test. Loads the menu, starts level 1, drives the hero with
## simulated input, exercises pause, then teleports to the goal and checks the
## victory flow. Prints "SMOKE OK" and exits 0, or "SMOKE FAIL: ..." and exits 1.
## With --shots=<dir> it also saves PNG screenshots (needs a real renderer).

var shots_dir := ""
var _fail := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
			Game.screenshot_mode = true
	_run.call_deferred()


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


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
	var menu := get_tree().current_scene
	_check(menu != null and menu.name == "MainMenu", "main menu not loaded")
	_check(menu.find_child("PlayButton", true, false) != null, "play button missing")
	await _shot("01_main_menu")

	Game.goto_level()
	await _wait(1.0)
	var level := get_tree().current_scene
	_check(level != null and level.name == "Level", "level not loaded")
	var player: CharacterBody2D = level.get("player")
	_check(player != null, "player missing")
	_check(level.total_coins >= 60, "too few coins: %d" % level.total_coins)
	var x0 := player.global_position.x
	_check(player.is_on_floor(), "player not on floor at start")

	# run right and hop over the first obstacles
	Input.action_press("move_right")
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
	print("player moved from ", x0, " to ", x1, ", coins ", level.coins, ", hearts ", player.hearts)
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
	player.camera.reset_smoothing()
	await _wait(0.8)
	player.power_up()
	await _wait(0.4)
	await _shot("04_tea_powerup")

	# goal
	player.global_position = Vector2(level.GOAL_X - 300, level.GY - 20)
	player.velocity = Vector2.ZERO
	player.camera.reset_smoothing()
	Input.action_press("move_right")
	await _wait(2.0)
	Input.action_release("move_right")
	_check(level.finished, "victory not triggered")
	await _wait(2.4)
	_check(Game.last_result.has("stars"), "no level result")
	await _shot("05_victory")

	if _fail == "":
		print("SMOKE OK result=", Game.last_result)
		get_tree().quit(0)
	else:
		print("SMOKE FAIL: ", _fail)
		get_tree().quit(1)
