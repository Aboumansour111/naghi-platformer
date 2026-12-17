extends Node
## Dumps every level's own data (as its script sets it, before scripts/level_ext.gd) to JSON for
## tools/level_remix.py:  godot --headless --path . res://tools/dump_levels.tscn -- out.json

func _ready() -> void:
	var out := {}
	var keys := ["LEVEL_END", "GOAL_X", "CHECKPOINT_X", "GRAVITY_MUL", "BIKE", "AUTO_RUN", "DASH", "WALL_JUMP",
		"PIT_WATER", "NIGHT", "THIRST", "SOUVENIR", "PIPE_STYLE", "WALL_TEX"]
	for id in range(1, 52):
		var s: Script = load("res://scripts/level%d.gd" % id)
		var lv = s.new()
		lv._capturing = true
		lv._setup()
		lv._build_coins()
		var d := {}
		for k in lv.get_script().get_script_property_list():
			pass
		for k in lv._XF.keys():
			d[k] = _j(lv.get(k))
		for k in keys:
			d[k] = _j(lv.get(k))
		var cs := []
		for p in lv._captured:
			cs.append([p.x, p.y])
		d["COINS"] = cs
		out[str(id)] = d
		lv.free()
	var args := OS.get_cmdline_user_args()
	var f := FileAccess.open(args[0], FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()
	print("DUMP OK ", out.size())
	get_tree().quit()


func _j(v):
	if v is Vector2:
		return [v.x, v.y]
	if v is Array:
		var a := []
		for e in v:
			a.append(_j(e))
		return a
	if v is Color:
		return [v.r, v.g, v.b, v.a]
	return v
