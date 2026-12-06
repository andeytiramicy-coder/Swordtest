class_name PlayerInventory
extends CanvasLayer

const CatalogScript = preload("res://sims_build_catalog.gd")
const RustBuild = preload("res://rust_build_system.gd")
const VoxelWeight = preload("res://voxel_weight_helper.gd")

static var instance: PlayerInventory

var items: Dictionary = {"wood": 10000, "dirt": 10000, "stone": 10000, "ore": 10000}
var selected_type: String = "dirt"
var build_mode: int = 0 # 0 = Rust, 1 = Мебель Sims, 2 = Блоки
var rust_idx: int = 0
var rust_yaw: int = 0
var _label: Label
var _preview_box: MeshInstance3D
var _rust_ghost: Node3D
var _rust_ghost_id: String = ""
var _catalog: SimsBuildCatalog
var _build_cooldown: float = 0.0

static func ensure(tree: SceneTree) -> PlayerInventory:
	if is_instance_valid(instance): return instance
	var inv := PlayerInventory.new(); inv.name = "PlayerInventoryHUD"
	tree.root.add_child(inv); instance = inv; return inv

func _ready() -> void:
	layer = 25
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -310.0; panel.offset_right = -16.0
	panel.offset_top = 16.0; panel.offset_bottom = 175.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.11, 0.88); sb.border_color = Color(0.45, 0.72, 0.38, 0.9)
	sb.set_border_width_all(2); sb.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", sb); add_child(panel)

	_label = Label.new(); _label.add_theme_font_size_override("font_size", 13)
	_label.add_theme_color_override("font_color", Color(0.94, 0.96, 0.92)); panel.add_child(_label)
	_catalog = CatalogScript.new(); add_child(_catalog)
	_create_preview_box(); _refresh_ui()

func _create_preview_box() -> void:
	_preview_box = MeshInstance3D.new(); var mesh := BoxMesh.new(); mesh.size = Vector3.ONE * 1.01
	var mat := StandardMaterial3D.new(); mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mat.albedo_color = Color(0.35, 0.95, 0.45, 0.38)
	mesh.material = mat; _preview_box.mesh = mesh; _preview_box.visible = false; get_tree().root.add_child(_preview_box)

func _is_empty_hands(player: Node) -> bool:
	var sw = player.get("weapon_switcher") if is_instance_valid(player) else null
	return is_instance_valid(sw) and sw.current_weapon == "hands"

func _get_aim_hit(player: Node3D) -> Dictionary:
	var cam := get_viewport().get_camera_3d(); var space := player.get_world_3d().direct_space_state
	if is_instance_valid(cam) and space and cam.has_method("get_aim_ray"):
		var ray_data: Dictionary = cam.get_aim_ray()
		var q := PhysicsRayQueryParameters3D.create(ray_data["origin"], ray_data["origin"] + ray_data["dir"] * 11.0, 1)
		q.exclude = [player.get_rid()]; var hit: Dictionary = space.intersect_ray(q)
		if not hit.is_empty() and hit["position"].distance_to(player.global_position + Vector3.UP) <= 8.0: return hit
	return {}

func _process(delta: float) -> void:
	if _build_cooldown > 0.0: _build_cooldown -= delta
	var players: Array[Node] = get_tree().get_nodes_in_group("players")
	if players.is_empty() or not is_instance_valid(players[0]): _hide_all_ghosts(); return
	var p: Node3D = players[0]; var empty: bool = _is_empty_hands(p)
	var hit: Dictionary = _get_aim_hit(p) if empty else {}; var has_spot: bool = not hit.is_empty()

	_update_rust_ghost(empty and build_mode == 0 and has_spot, hit)
	if is_instance_valid(_catalog):
		_catalog.visible = empty and build_mode == 1
		var sp := Vector3(snappedf(hit["position"].x, 0.5), hit["position"].y, snappedf(hit["position"].z, 0.5)) if has_spot else Vector3.ZERO
		_catalog.update_ghost(empty and build_mode == 1 and has_spot, sp)
	if is_instance_valid(_preview_box):
		_preview_box.visible = empty and build_mode == 2 and has_spot
		if _preview_box.visible:
			var spot: Vector3 = hit["position"] + hit["normal"] * 0.48
			_preview_box.global_position = Vector3(floori(spot.x) + 0.5, floori(spot.y + 0.98) - 0.5, floori(spot.z) + 0.5)

	if empty and has_spot and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and _build_cooldown <= 0.0:
		_build_cooldown = 0.25; _try_place(hit)

func _hide_all_ghosts() -> void:
	if is_instance_valid(_preview_box): _preview_box.visible = false
	if is_instance_valid(_rust_ghost): _rust_ghost.visible = false
	if is_instance_valid(_catalog): _catalog.visible = false; _catalog.update_ghost(false, Vector3.ZERO)

func _update_rust_ghost(active: bool, hit: Dictionary) -> void:
	if not active:
		if is_instance_valid(_rust_ghost): _rust_ghost.visible = false
		return
	var p_id: String = RustBuild.PIECES[rust_idx]["id"]
	if not is_instance_valid(_rust_ghost) or _rust_ghost_id != p_id:
		if is_instance_valid(_rust_ghost): _rust_ghost.queue_free()
		_rust_ghost = RustBuild.build_piece(p_id, "wood", true); _rust_ghost_id = p_id; get_tree().root.add_child(_rust_ghost)
	_rust_ghost.visible = true
	_rust_ghost.global_transform = RustBuild.snap_transform(p_id, hit["position"], rust_yaw)

func add_resource(res_type: String, amount: int = 1) -> void: items[res_type] = items.get(res_type, 0) + amount; _refresh_ui()
func consume_selected() -> String:
	for k in ["wood", "stone", "dirt", "ore"]:
		if items.get(k, 0) > 0: items[k] -= 1; _refresh_ui(); return k
	return ""

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_B: build_mode = (build_mode + 1) % 3; _refresh_ui()
		elif build_mode == 0:
			if event.physical_keycode == KEY_Q: rust_idx = posmod(rust_idx - 1, RustBuild.PIECES.size()); _refresh_ui()
			elif event.physical_keycode == KEY_E: rust_idx = posmod(rust_idx + 1, RustBuild.PIECES.size()); _refresh_ui()
			elif event.physical_keycode == KEY_R: rust_yaw = (rust_yaw + 1) % 4
			elif event.physical_keycode == KEY_U: _try_upgrade_rust()
		elif build_mode == 1 and is_instance_valid(_catalog): _catalog.handle_key(event.physical_keycode)
		elif build_mode == 2 and event.physical_keycode == KEY_TAB:
			var order: Array[String] = ["dirt", "stone", "wood", "ore"]; selected_type = order[(order.find(selected_type) + 1) % order.size()]; _refresh_ui()

func _try_upgrade_rust() -> void:
	var players := get_tree().get_nodes_in_group("players")
	if players.is_empty(): return
	var hit := _get_aim_hit(players[0])
	if not hit.is_empty() and hit.get("collider") is StaticBody3D and items.get("stone", 0) >= 3:
		if RustBuild.upgrade_structure(hit["collider"]) != "": items["stone"] -= 3; _refresh_ui()

func _try_place(hit: Dictionary) -> void:
	var terrains := get_tree().get_nodes_in_group("diggable_terrain")
	if terrains.is_empty(): return
	if build_mode == 0:
		var it: Dictionary = RustBuild.PIECES[rust_idx]; var cost: int = int(it["cost"]["wood"])
		if items.get("wood", 0) >= cost:
			items["wood"] -= cost; _refresh_ui()
			var obj := RustBuild.build_piece(it["id"], "wood", false); terrains[0].get_parent().add_child(obj)
			obj.global_transform = RustBuild.snap_transform(it["id"], hit["position"], rust_yaw)
	elif build_mode == 1 and is_instance_valid(_catalog):
		var it: Dictionary = _catalog.get_selected_item()
		if items.get("wood", 0) >= int(it["cost"].get("wood", 0)) and items.get("stone", 0) >= int(it["cost"].get("stone", 0)):
			items["wood"] -= int(it["cost"].get("wood", 0)); items["stone"] -= int(it["cost"].get("stone", 0)); _refresh_ui()
			_catalog.place_at(terrains[0].get_parent(), Vector3(snappedf(hit["position"].x, 0.5), hit["position"].y, snappedf(hit["position"].z, 0.5)))
	elif build_mode == 2 and items.get(selected_type, 0) > 0 and terrains[0].place_block_at(hit["position"] + hit["normal"] * 0.48, selected_type):
		items[selected_type] -= 1; _refresh_ui()

func _refresh_ui() -> void:
	if not is_instance_valid(_label): return
	var w_kg: float = items["wood"] * 1.2 + items["dirt"] * 0.8 + items["stone"] * 2.4 + items["ore"] * 3.8
	var m_txt: String = "Rust: %s [Q/E/R | U-апгрейд]" % RustBuild.PIECES[rust_idx]["name"] if build_mode == 0 else ("Мебель Sims [Q/E/R]" if build_mode == 1 else "Блоки: %s [Tab]" % selected_type)
	_label.text = "🎒 РЮКЗАК (Вес: %.1f кг) [5-Руки | B-Режим]\n🪵 Дерево: %d   🟫 Земля: %d   🪨 Камень: %d   🪙 Руда: %d\n🏗 %s" % [
		w_kg, items["wood"], items["dirt"], items["stone"], items["ore"], m_txt
	]
