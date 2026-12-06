class_name Wc3Portrait
extends VBoxContainer

var _head: Node3D
var _hp_fill: ColorRect
var _hp_lbl: Label
var _stam_fill: ColorRect
var _mana_fill: ColorRect

func _ready() -> void:
	custom_minimum_size = Vector2(148.0, 0.0)
	add_theme_constant_override("separation", 3)

	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(148.0, 118.0)
	add_child(frame)

	var svc := SubViewportContainer.new()
	svc.stretch = true
	frame.add_child(svc)

	var vp := SubViewport.new()
	vp.size = Vector2i(140, 110)
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	svc.add_child(vp)

	_build_3d_scene(vp)
	_hp_fill = _add_bar(Color(0.15, 0.78, 0.25), true)
	_stam_fill = _add_bar(Color(0.92, 0.72, 0.12), false)
	_mana_fill = _add_bar(Color(0.18, 0.48, 0.96), false)

func _build_3d_scene(vp: SubViewport) -> void:
	var cam := Camera3D.new()
	cam.position = Vector3(0.0, 0.06, 1.05)
	vp.add_child(cam)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-30.0, 35.0, 0.0)
	vp.add_child(light)

	_head = Node3D.new()
	vp.add_child(_head)
	var armor := StandardMaterial3D.new(); armor.albedo_color = Color(0.2, 0.55, 1.0)
	var helm := MeshInstance3D.new(); var box := BoxMesh.new(); box.size = Vector3(0.52, 0.54, 0.52); box.material = armor
	helm.mesh = box; _head.add_child(helm)
	var visor := StandardMaterial3D.new(); visor.albedo_color = Color(1.0, 0.9, 0.3); visor.emission_enabled = true; visor.emission = Color(1.0, 0.8, 0.2)
	var eye := MeshInstance3D.new(); var ebox := BoxMesh.new(); ebox.size = Vector3(0.42, 0.12, 0.08); ebox.material = visor
	eye.mesh = ebox; eye.position = Vector3(0.0, 0.04, 0.26); _head.add_child(eye)

func _add_bar(col: Color, with_text: bool) -> ColorRect:
	var bg := ColorRect.new(); bg.custom_minimum_size = Vector2(0.0, 15.0 if with_text else 9.0); bg.color = Color(0.05, 0.05, 0.07)
	add_child(bg)
	var fill := ColorRect.new(); fill.set_anchors_preset(PRESET_FULL_RECT); fill.color = col; bg.add_child(fill)
	if with_text:
		_hp_lbl = Label.new(); _hp_lbl.set_anchors_preset(PRESET_FULL_RECT); _hp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_hp_lbl.add_theme_font_size_override("font_size", 11); _hp_lbl.text = "100 / 100"; bg.add_child(_hp_lbl)
	return fill

func update_bars(hp: int, max_hp: int, stam: float, max_stam: float, mana: float, max_mana: float, delta: float) -> void:
	if is_instance_valid(_head): _head.rotation.y = sin(Time.get_ticks_msec() * 0.002) * 0.35
	_hp_fill.anchor_right = clampf(float(hp) / maxf(float(max_hp), 1.0), 0.0, 1.0)
	if is_instance_valid(_hp_lbl): _hp_lbl.text = "%d / %d" % [max(hp, 0), max_hp]
	_stam_fill.anchor_right = clampf(stam / maxf(max_stam, 1.0), 0.0, 1.0)
	_mana_fill.anchor_right = clampf(mana / maxf(max_mana, 1.0), 0.0, 1.0)
