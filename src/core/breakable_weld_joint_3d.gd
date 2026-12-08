class_name BreakableWeldJoint3D
extends Generic6DOFJoint3D
## Breakable rigid weld joint between two adjacent grid parts.
## Snaps apart when relative velocity jump / impact impulse exceeds threshold.

signal joint_broken(node_a_path: NodePath, node_b_path: NodePath)

@export var break_distance_threshold: float = 0.35
@export var break_velocity_delta_threshold: float = 14.0

var is_broken: bool = false
var _body_a: RigidBody3D
var _body_b: RigidBody3D
var _initial_distance: float = 1.0


func setup_weld(body_a: RigidBody3D, body_b: RigidBody3D) -> void:
	_body_a = body_a
	_body_b = body_b
	node_a = body_a.get_path()
	node_b = body_b.get_path()
	_initial_distance = body_a.global_position.distance_to(body_b.global_position)

	# Lock all 6 degrees of freedom to act as a rigid weld
	set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	set_flag_z(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	set_flag_z(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)


func _physics_process(_delta: float) -> void:
	if is_broken or not is_instance_valid(_body_a) or not is_instance_valid(_body_b):
		return

	var current_dist := _body_a.global_position.distance_to(_body_b.global_position)
	var rel_vel := (_body_a.linear_velocity - _body_b.linear_velocity).length()

	if absf(current_dist - _initial_distance) > break_distance_threshold or rel_vel > break_velocity_delta_threshold:
		snap_joint()


func snap_joint() -> void:
	if is_broken:
		return
	is_broken = true
	var path_a := node_a
	var path_b := node_b
	node_a = NodePath("")
	node_b = NodePath("")
	joint_broken.emit(path_a, path_b)
	queue_free()
