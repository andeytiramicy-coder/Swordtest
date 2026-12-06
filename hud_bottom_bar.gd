class_name HudBottomBar
extends Control

const PortraitScript = preload("res://wc3_portrait.gd")
const GridScript = preload("res://wc3_command_grid.gd")

var player: Node
var _portrait: VBoxContainer
var _stats_lbl: Label
var _grid: GridContainer
var _enemy_bar: ColorRect
var _enemy_fill: ColorRect

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sync_size()
	get_viewport().size_changed.connect(_sync_size)
	_build_wc3_console()
	_build_enemy_bar()

func _sync_size() -> void:
	position = Vector2.ZERO
	size = get_viewport().get_visible_rect().size

func _build_wc3_console() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	panel.offset_left = -380.0; panel.offset_right = 380.0
	panel.offset_top = -174.0; panel.offset_bottom = -8.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.08, 0.11, 0.94)
	sb.border_color = Color(0.78, 0.6, 0.22, 0.95)
	sb.set_border_width_all(2); sb.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	panel.add_child(hbox)

	_portrait = PortraitScript.new(); hbox.add_child(_portrait)
	var mid := VBoxContainer.new(); mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL; hbox.add_child(mid)
	var title := Label.new(); title.text = "ПАЛАДИН АРЕНЫ • УР. 1"
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35)); mid.add_child(title)
	_stats_lbl = Label.new(); _stats_lbl.add_theme_font_size_override("font_size", 14); mid.add_child(_stats_lbl)
	_grid = GridScript.new(); hbox.add_child(_grid)

func _build_enemy_bar() -> void:
	_enemy_bar = ColorRect.new(); _enemy_bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_enemy_bar.offset_left = -160.0; _enemy_bar.offset_right = 160.0; _enemy_bar.offset_top = 18.0; _enemy_bar.offset_bottom = 36.0
	_enemy_bar.color = Color(0.08, 0.08, 0.1, 0.85); add_child(_enemy_bar)
	_enemy_fill = ColorRect.new(); _enemy_fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _enemy_fill.color = Color(0.95, 0.45, 0.15)
	_enemy_bar.add_child(_enemy_fill)

func _process(delta: float) -> void:
	if is_instance_valid(player):
		_grid.player = player
		var hm = player.get("health_module"); var res = player.get("resources")
		_portrait.update_bars(hm.current_hp if hm else 100, hm.max_hp if hm else 100, res.stamina if res else 100.0, 100.0, res.mana if res else 100.0, 100.0, delta)
		var sw = player.get("weapon_switcher")
		var cur: String = sw.current_weapon if is_instance_valid(sw) else "sword"
		_grid.update_highlight(cur)
		var dmg := "65 (Топор)" if cur == "axe" else ("48 (Копьё)" if cur == "spear" else "52 (Меч)")
		_stats_lbl.text = "⚔️ Атака: %s\n🛡️ Броня: %s\n⚡ Стамина: %d | 🔮 Мана: %d" % [dmg, "8 (Щит)" if cur == "shield" else "3 (Латы)", int(res.stamina) if res else 100, int(res.mana) if res else 100]
	var enemies := get_tree().get_nodes_in_group("enemies")
	var en = enemies[0] if enemies.size() > 0 else null
	_enemy_bar.visible = is_instance_valid(en) and en.get("hp") > 0
	if _enemy_bar.visible: _enemy_fill.anchor_right = clampf(float(en.hp) / 100.0, 0.0, 1.0)
