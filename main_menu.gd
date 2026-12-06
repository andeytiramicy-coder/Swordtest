class_name MainMenu
extends CanvasLayer

signal play_requested
signal restart_requested
signal world_requested
signal load_requested
signal settings_changed(sword_sensitivity: float)

const SAVE_PATH: String = "user://savegame.json"
const MIN_SENS: float = 0.006
const MAX_SENS: float = 0.030

var sword_sensitivity: float = 0.014
var _root: Control
var _main_page: VBoxContainer
var _settings_page: VBoxContainer
var _sens_slider: HSlider
var _sens_val_lbl: Label
var _status_lbl: Label
var _world_btn: Button

func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100

func _ready() -> void:
	_build_ui()

func is_open() -> bool:
	return visible and is_instance_valid(_root) and _root.visible

func open(is_open_world: bool = false) -> void:
	visible = true
	if is_instance_valid(_root): _root.visible = true
	if is_instance_valid(_world_btn):
		_world_btn.text = "Мир: Открытый (на Арену)" if is_open_world else "Мир: Арена (в Открытый мир)"
	_show_main_page()

func close() -> void:
	visible = false
	if is_instance_valid(_root): _root.visible = false

func _build_ui() -> void:
	_root = Control.new(); _root.name = "Root"; _root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP; add_child(_root)

	var bg := ColorRect.new(); bg.color = Color(0.03, 0.04, 0.07, 0.86)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT); bg.mouse_filter = Control.MOUSE_FILTER_STOP; _root.add_child(bg)

	var center := CenterContainer.new(); center.set_anchors_preset(Control.PRESET_FULL_RECT); _root.add_child(center)
	var col := VBoxContainer.new(); col.custom_minimum_size = Vector2(390.0, 0.0)
	col.add_theme_constant_override("separation", 12); center.add_child(col)

	var title := Label.new(); title.text = "SWORD ARENA 3D"; title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38); title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35)); col.add_child(title)

	_main_page = VBoxContainer.new(); _main_page.add_theme_constant_override("separation", 10); col.add_child(_main_page)
	_main_page.add_child(_make_btn("Продолжить [Esc]", func(): play_requested.emit()))
	_main_page.add_child(_make_btn("↻ Рестарт уровня", func(): restart_requested.emit()))
	_world_btn = _make_btn("🌍 Сменить мир", func(): world_requested.emit())
	_main_page.add_child(_world_btn)
	_main_page.add_child(_make_btn("Загрузка", _on_load_pressed))
	_main_page.add_child(_make_btn("Настройки", _show_settings_page))
	_main_page.add_child(_make_btn("Выход", func(): get_tree().quit()))

	_status_lbl = Label.new(); _status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_size_override("font_size", 15); _status_lbl.add_theme_color_override("font_color", Color(1.0, 0.55, 0.55))
	_main_page.add_child(_status_lbl)

	_settings_page = VBoxContainer.new(); _settings_page.add_theme_constant_override("separation", 14); _settings_page.visible = false; col.add_child(_settings_page)
	var s_title := Label.new(); s_title.text = "Чувствительность меча"; s_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _settings_page.add_child(s_title)
	_sens_slider = HSlider.new(); _sens_slider.min_value = MIN_SENS; _sens_slider.max_value = MAX_SENS; _sens_slider.step = 0.001
	_sens_slider.custom_minimum_size = Vector2(0.0, 40.0); _settings_page.add_child(_sens_slider)
	_sens_val_lbl = Label.new(); _sens_val_lbl.text = "%.3f" % sword_sensitivity; _sens_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _settings_page.add_child(_sens_val_lbl)
	_settings_page.add_child(_make_btn("Назад", _show_main_page))

	_sens_slider.value = sword_sensitivity
	_sens_slider.value_changed.connect(_on_sens_changed)

func _make_btn(txt: String, cb: Callable) -> Button:
	var btn := Button.new(); btn.text = txt; btn.custom_minimum_size = Vector2(0.0, 44.0)
	btn.add_theme_font_size_override("font_size", 19); btn.pressed.connect(cb); return btn

func _show_main_page() -> void:
	if is_instance_valid(_main_page): _main_page.visible = true
	if is_instance_valid(_settings_page): _settings_page.visible = false
	if is_instance_valid(_status_lbl): _status_lbl.text = ""

func _show_settings_page() -> void:
	if is_instance_valid(_main_page): _main_page.visible = false
	if is_instance_valid(_settings_page): _settings_page.visible = true
	if is_instance_valid(_status_lbl): _status_lbl.text = ""

func _on_load_pressed() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		if is_instance_valid(_status_lbl): _status_lbl.text = ""
		load_requested.emit()
	elif is_instance_valid(_status_lbl):
		_status_lbl.text = "Сохранение не найдено"

func _on_sens_changed(val: float) -> void:
	sword_sensitivity = val
	if is_instance_valid(_sens_val_lbl): _sens_val_lbl.text = "%.3f" % val
	settings_changed.emit(val)
