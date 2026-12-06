class_name SwordSheatheHelper
extends RefCounted

static func get_back_transform(wielder: Node3D) -> Transform3D:
	if not is_instance_valid(wielder):
		return Transform3D.IDENTITY
	var rig := wielder.get_node_or_null("FighterRig")
	if rig and rig.has_method("get_back_mount_transform"):
		return rig.get_back_mount_transform()
	return wielder.global_transform

static func compute_arc_transform(wielder: Node3D, start_tf: Transform3D, hand_offset: Vector3, progress: float, is_putting_away: bool) -> Transform3D:
	var back_tf: Transform3D = get_back_transform(wielder)
	var smooth_t: float = smoothstep(0.0, 1.0, progress)
	var to_tf: Transform3D = back_tf if is_putting_away else Transform3D(wielder.global_transform.basis, wielder.to_global(hand_offset))
	var t_interp: float = smooth_t if is_putting_away else (1.0 - smooth_t)
	var shoulder_arc: Vector3 = (-wielder.global_transform.basis.x * 0.42 + Vector3.UP * 0.48) * sin(t_interp * PI)
	var pos: Vector3 = start_tf.origin.lerp(to_tf.origin, t_interp) + shoulder_arc
	var rot := Basis(start_tf.basis.get_rotation_quaternion().slerp(to_tf.basis.get_rotation_quaternion(), t_interp))
	return Transform3D(rot, pos)
