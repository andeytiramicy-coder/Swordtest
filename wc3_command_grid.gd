class_name Wc3CommandGrid
extends GridContainer

var player: Node
var _btns: Dictionary = {}

const SLOTS := [
	["⚔️ Меч", "1", "sword"], ["🪓 Топор", "2", "axe"],
	["🔱 Копьё", "3", "spear"], ["🛡️ Щит", "4", "shield"],
	["🌀 Перекат", "Ctrl", "roll"], ["🦘 Прыжок", "Space", "jump"],
	["🔰 Блок", "Q", "block"], ["⚡ Ярость", "R", "rage"]
]

func _ready() -> void:
	columns = 4
	add_theme_constant_override("h_separation", 6)
	add_theme_constant_override("v_separation", 6)
	for s in SLOTS:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(78.0, 56.0)
		btn.focus_mode = FOCUS_NONE
		btn.text = "%s\n[%s]" % [s[0], s[1]]
		btn.add_theme_font_size_override("font_size", 12)
		var act: String = s[2]
		btn.pressed.connect(func() -> void: _on_slot_pressed(act))
		add_child(btn)
		_btns[act] = btn

func _on_slot_pressed(act: String) -> void:
	if not is_instance_valid(player): return
	var sw = player.get("weapon_switcher")
	var ab = player.get("abilities")
	if act in ["sword", "axe", "spear", "shield"] and is_instance_valid(sw): sw.equip(act)
	elif act == "roll" and is_instance_valid(ab): ab.trigger_roll(player.global_transform.basis.z)
	elif act == "jump" and is_instance_valid(ab): ab.try_jump()
	elif act == "rage": _cast_rage()

func _cast_rage() -> void:
	var res = player.get("resources")
	var hm = player.get("health_module")
	if is_instance_valid(res) and res.spend_mana(35.0):
		res.stamina = res.max_stamina
		if is_instance_valid(hm): hm.current_hp = min(hm.current_hp + 25, hm.max_hp)

func update_highlight(cur_weapon: String) -> void:
	for k in _btns.keys():
		if k in ["sword", "axe", "spear", "shield"]:
			_btns[k].modulate = Color(1.35, 1.15, 0.55) if k == cur_weapon else Color(0.82, 0.85, 0.92)
