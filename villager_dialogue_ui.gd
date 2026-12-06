class_name VillagerDialogueUI
extends CanvasLayer

const InvScript = preload("res://player_inventory.gd")

static var instance: VillagerDialogueUI

var _panel: PanelContainer
var _title_lbl: Label
var _body_lbl: Label
var _active_npc: Node = null

static func ensure(tree: SceneTree) -> VillagerDialogueUI:
	if is_instance_valid(instance):
		return instance
	var ui := VillagerDialogueUI.new()
	ui.name = "VillagerDialogueUI"
	tree.root.add_child(ui)
	instance = ui
	return ui

func _ready() -> void:
	layer = 40
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.offset_left = -290.0; _panel.offset_right = 290.0
	_panel.offset_top = -185.0; _panel.offset_bottom = 175.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.12, 0.95)
	sb.border_color = Color(0.85, 0.68, 0.28, 0.95)
	sb.set_border_width_all(2); sb.set_content_margin_all(14)
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.visible = false
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_panel.add_child(vbox)

	_title_lbl = Label.new()
	_title_lbl.add_theme_font_size_override("font_size", 19)
	_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.36))
	vbox.add_child(_title_lbl)

	_body_lbl = Label.new()
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_lbl.custom_minimum_size = Vector2(540.0, 175.0)
	_body_lbl.add_theme_font_size_override("font_size", 14)
	vbox.add_child(_body_lbl)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	vbox.add_child(row)

	row.add_child(_make_btn("Досье Sims [1]", func(): _ask("dossier")))
	row.add_child(_make_btn("Поболтать [2]", func(): _ask("chat")))
	row.add_child(_make_btn("Подарок [3]", func(): _ask("gift")))
	row.add_child(_make_btn("Поспорить [4]", func(): _ask("argue")))
	row.add_child(_make_btn("Уйти [X]", close))

func _make_btn(txt: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0.0, 38.0)
	b.pressed.connect(cb)
	return b

func is_open() -> bool:
	return is_instance_valid(_panel) and _panel.visible

func open_for(npc: Node) -> void:
	if not is_instance_valid(npc): return
	_active_npc = npc
	_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_ask("dossier")

func close() -> void:
	_active_npc = null
	if is_instance_valid(_panel): _panel.visible = false
	if not get_tree().paused:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	if not is_open(): return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_1: _ask("dossier")
			KEY_2: _ask("chat")
			KEY_3: _ask("gift")
			KEY_4: _ask("argue")
			KEY_X, KEY_TAB: close()

func _ask(topic: String) -> void:
	if not is_instance_valid(_active_npc) or not ("sim" in _active_npc):
		close(); return
	var s = _active_npc.sim
	_title_lbl.text = "%s (%s) • %s | %s" % [s.npc_name, s.job, s.mood, s.get_relation_label("Игрок")]
	var reply: String = ""
	match topic:
		"dossier":
			var tr_str: String = ", ".join(s.traits)
			reply = "✨ Цель жизни: %s  |  ♈ Знак: %s  |  💰 Золото: %d\n🎭 Черты: %s\n🍲 Любимая еда: %s  |  💭 Мудлет: %s\n📊 Потребности: Голод %d%% • Бодрость %d%% • Общение %d%% • Досуг %d%% • Гигиена %d%%\n🛠 Навыки: Ремесло %d • Харизма %d • Кулинария %d • Бой %d\n📝 Последнее событие: %s" % [
				s.aspiration, s.zodiac, s.gold, tr_str, s.fav_food, s.moodlet,
				int(s.hunger), int(s.energy), int(s.social), int(s.fun), int(s.hygiene),
				s.skills["craft"], s.skills["charisma"], s.skills["cooking"], s.skills["combat"], s.last_event
			]
		"chat":
			var delta_rel: int = 12 if (s.has_trait("Весельчак") or s.has_trait("Романтик")) else 7
			s.change_relation("Игрок", delta_rel)
			s.social = minf(100.0, s.social + 20.0); s.fun = minf(100.0, s.fun + 14.0)
			s.current_thought = "Душевно поболтали с путником!"
			reply = "«Рад тебя видеть! Я как раз мечтал про %s. Кстати, моя главная цель — %s. Спасибо, что заглянул!»" % [s.fav_food, s.aspiration.to_lower()]
		"gift":
			var inv := InvScript.ensure(get_tree())
			var item: String = inv.consume_selected()
			if item != "":
				s.change_relation("Игрок", 22)
				s.fun = minf(100.0, s.fun + 25.0); s.current_thought = "Щедрый подарок от путника!"
				reply = "«Ого, подарок (%s)! Это пригодится мне в ремесле (%s). Теперь мы настоящие друзья!»" % [item, s.job.to_lower()]
			else:
				reply = "«У тебя в рюкзаке пока пусто, но мне всё равно приятно твоё внимание!»"
		"argue":
			s.change_relation("Игрок", -18)
			s.fun = maxf(0.0, s.fun - 12.0); s.current_thought = "Неприятный разговор..."
			reply = "«Следи за словами, путник! Я этого так просто не забуду!»"
	s._recalc_mood()
	_title_lbl.text = "%s (%s) • %s | %s" % [s.npc_name, s.job, s.mood, s.get_relation_label("Игрок")]
	if _active_npc.has_method("_refresh_bubble"): _active_npc._refresh_bubble()
	_body_lbl.text = reply
