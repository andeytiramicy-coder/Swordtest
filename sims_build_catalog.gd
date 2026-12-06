class_name SimsBuildCatalog
extends Control

const Factory = preload("res://furniture_factory.gd")

signal selection_changed(item_data: Dictionary)

var selected_idx: int = 0
var yaw_steps: int = 0
var _ghost_node: Node3D
var _ghost_id: String = ""
var _info_lbl: Label

func _ready() -> void:
	set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top = -96.0; offset_bottom = -8.0
	offset_left = 180.0; offset_right = -180.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.11, 0.92)
	sb.border_color = Color(0.85, 0.68, 0.28, 0.9)
	sb.set_border_width_all(2); sb.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	panel.add_child(vbox)

	_info_lbl = Label.new()
	_info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info_lbl.add_theme_font_size_override("font_size", 14)
	_info_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42))
	vbox.add_child(_info_lbl)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	vbox.add_child(row)

	for i in range(Factory.CATALOG.size()):
		var it: Dictionary = Factory.CATALOG[i]
		var lbl := Label.new()
		lbl.name = "Slot_%d" % i
		lbl.text = "%d.%s" % [i + 1, it["name"].split(" ")[0]]
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 12)
		row.add_child(lbl)

	_sync_ui()

func get_selected_item() -> Dictionary:
	return Factory.CATALOG[selected_idx]

func handle_key(keycode: Key) -> bool:
	if keycode == KEY_R:
		yaw_steps = (yaw_steps + 1) % 8
		return true
	if keycode == KEY_Q or keycode == KEY_BRACKETLEFT:
		selected_idx = posmod(selected_idx - 1, Factory.CATALOG.size())
		_sync_ui(); return true
	if keycode == KEY_E or keycode == KEY_BRACKETRIGHT:
		selected_idx = posmod(selected_idx + 1, Factory.CATALOG.size())
		_sync_ui(); return true
	return false

func _sync_ui() -> void:
	var it: Dictionary = get_selected_item()
	var cost_parts: Array[String] = []
	var names := {"wood": "Дерево", "stone": "Камень", "dirt": "Земля", "ore": "Руда"}
	for k in it["cost"].keys():
		cost_parts.append("%s: %d" % [names.get(k, k), it["cost"][k]])
	if is_instance_valid(_info_lbl):
		_info_lbl.text = "🏗 КАТАЛОГ SIMS: %s  (%s)  |  [Q/E] Выбор  •  [R] Поворот  •  [ПКМ] Построить" % [
			it["name"], ", ".join(cost_parts)
		]
	var row := get_child(0).get_child(0).get_child(1)
	for i in range(row.get_child_count()):
		var lbl := row.get_child(i) as Label
		if lbl:
			lbl.add_theme_color_override("font_color", Color(0.35, 1.0, 0.5) if i == selected_idx else Color(0.75, 0.78, 0.82))
	selection_changed.emit(it)

func update_ghost(active: bool, world_pos: Vector3) -> void:
	var it: Dictionary = get_selected_item()
	var id: String = it["id"]
	if not active:
		if is_instance_valid(_ghost_node): _ghost_node.visible = false
		return
	if not is_instance_valid(_ghost_node) or _ghost_id != id:
		if is_instance_valid(_ghost_node): _ghost_node.queue_free()
		_ghost_node = Factory.build_item(id, true)
		_ghost_id = id
		get_tree().root.add_child(_ghost_node)
	_ghost_node.visible = true
	_ghost_node.global_position = world_pos
	_ghost_node.rotation.y = float(yaw_steps) * (PI * 0.25)

func place_at(parent_node: Node, world_pos: Vector3) -> bool:
	var it: Dictionary = get_selected_item()
	var obj: Node3D = Factory.build_item(it["id"], false)
	parent_node.add_child(obj)
	obj.global_position = world_pos
	obj.rotation.y = float(yaw_steps) * (PI * 0.25)
	return true
