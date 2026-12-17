extends ColorRect
## v0.13 «کمد لباس»: choose an outfit (or «پیش‌فرض دنیا») and a hat. Outfits never cost coins: each
## row says how it opens (stars, an achievement, the login streak, ads, tickets or the full version).
## Opened from the shop (WardrobeButton). Node names are used by tests/smoke.gd.

const Outfits = preload("res://scripts/outfits.gd")
var _msg: Label
var _list: VBoxContainer
var _stars: HBoxContainer
var _tickets: HBoxContainer


func _ready() -> void:
	name = "WardrobePanel"
	color = Color(0, 0, 0, 0.7)
	Game.full(self)
	var panel := Game.make_panel(Vector2(1140, 700))
	Game.place(panel, [0.5, 0.5, 0.5, 0.5], [-570, -350, 570, 350])
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	Game.place(box, [0, 0, 1, 1], [36, 20, -36, -20])
	panel.add_child(box)
	box.add_child(Game.make_label("کمد لباس", Game.FS.head, Color(1.0, 0.86, 0.35), 8))
	var head := HBoxContainer.new()   # v0.13.2 star and ticket counters with icons
	head.name = "WardrobeHead"
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 48)
	box.add_child(head)
	_stars = Game.make_counter("star", "", Game.FS.body)
	_stars.name = "StarCounter"
	head.add_child(_stars)
	_tickets = Game.make_counter("ticket", "", Game.FS.body)
	_tickets.name = "TicketCounter"
	head.add_child(_tickets)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(1060, 420)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(sc)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 6)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(_list)
	_msg = Game.make_label("لباس‌ها با سکه خریده نمی‌شوند؛ با ستاره، دستاورد، بلیت یا تبلیغ باز می‌شوند.", Game.FS.tiny, Color(1, 1, 1, 0.85), 6)
	_msg.name = "WardrobeMessage"
	_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_msg.custom_minimum_size = Vector2(1000, 0)
	box.add_child(_msg)
	var close := Game.make_button("بستن", Vector2(200, 64))
	close.name = "WardrobeClose"
	close.pressed.connect(queue_free)
	box.add_child(close)
	refresh()


func refresh() -> void:
	(_stars.get_node("Value") as Label).text = "%s از %s" % [Game.fa(Game.total_stars()), Game.fa(Game.STAR_MAX)]
	(_tickets.get_node("Value") as Label).text = Game.fa(Game.tickets)
	for c in _list.get_children():
		c.queue_free()
	_list.add_child(_row("", "پیش‌فرض دنیا (هر دنیا لباس خودش)", "outfit"))
	for id in Outfits.ITEMS:
		if Outfits.ITEMS[id].slot == "outfit":
			_list.add_child(_row(id, str(Outfits.ITEMS[id].name), "outfit"))
	_list.add_child(_row("", "بدون کلاه", "hat"))
	for id in Outfits.ITEMS:
		if Outfits.ITEMS[id].slot == "hat":
			_list.add_child(_row(id, str(Outfits.ITEMS[id].name), "hat"))


func _row(id: String, title: String, slot: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "Row_%s_%s" % [slot, id if id != "" else "none"]
	row.add_theme_constant_override("separation", 12)
	var open := id == "" or Game.item_unlocked(id)
	var worn := (Game.outfit if slot == "outfit" else Game.hat) == id
	var l := Game.make_label(title + ("" if id == "" else Game.SEP + (("باز است" if open else Outfits.unlock_text(id)))), Game.FS.small, Color.WHITE if open else Color(1, 1, 1, 0.6), 4)
	l.custom_minimum_size = Vector2(740, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(l)
	var b: TextureButton
	if worn:
		b = Game.make_button("پوشیده‌ای", Vector2(220, 58))
		b.disabled = true
	elif open:
		b = Game.make_button("بپوش" if slot == "outfit" else "بگذار", Vector2(220, 58))
		b.pressed.connect(func(): wear(id, slot))
	elif str(Outfits.ITEMS[id].unlock[0]) == "tickets":
		b = Game.make_button("باز کن", Vector2(220, 58))
		b.pressed.connect(func(): try_unlock(id))
	elif str(Outfits.ITEMS[id].unlock[0]) == "ads":   # v0.13: 3 rewarded ads, progress kept
		b = Game.make_button("تبلیغ (%s از %s)" % [Game.fa(int(Game.ad_items.get(id, 0))), Game.fa(int(Outfits.ITEMS[id].unlock[1]))], Vector2(220, 58))
		b.pressed.connect(func(): watch_ad(id))
	else:
		b = Game.make_button("قفل", Vector2(220, 58))
		b.disabled = true
		b.modulate = Color(0.65, 0.65, 0.65)
	b.name = "Btn_%s_%s" % [slot, id if id != "" else "none"]
	(b.get_child(0) as Label).add_theme_font_size_override("font_size", 22)
	row.add_child(b)
	return row


func wear(id: String, slot: String) -> bool:
	var ok: bool = Game.wear(id) if slot == "outfit" else Game.wear_hat(id)
	_msg.text = "پوشیدی!" if ok else "این هنوز قفل است."
	refresh()
	return ok


## Opens a ticket item. Returns Game.unlock_item's answer ("" = opened).
func try_unlock(id: String) -> String:
	var r := Game.unlock_item(id)
	match r:
		"":
			_msg.text = "باز شد: %s" % str(Outfits.ITEMS[id].name)
			Game.play_sfx("powerup")
		"tickets":
			_msg.text = "بلیت‌هات کافی نیست؛ هدیهٔ روزانه، دستاوردها یا تبلیغ بلیت می‌دهند."
		"owned":
			_msg.text = "این را داری."
		_:
			_msg.text = "این با بلیت باز نمی‌شود: %s" % Outfits.unlock_text(id)
	refresh()
	return r


func watch_ad(id: String) -> void:
	Game.watch_ad_for_item(id, func(r: String):
		match r:
			"":
				_msg.text = "باز شد: %s" % str(Outfits.ITEMS[id].name) if Game.item_unlocked(id) else "یکی دیگر! %s از %s" % [Game.fa(int(Game.ad_items.get(id, 0))), Game.fa(int(Outfits.ITEMS[id].unlock[1]))]
			"limit":
				_msg.text = "تبلیغ‌های امروز تمام شد؛ فردا دوباره."
			_:
				_msg.text = "الان تبلیغی در دسترس نیست."
		if is_inside_tree():
			refresh())
