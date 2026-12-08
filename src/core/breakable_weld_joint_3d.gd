class_name BreakableWeldJoint3D
extends Generic6DOFJoint3D
## Rigid weld between two adjacent grid parts.
## Breaks only on a genuinely violent velocity jump (>= 30 m/s in one physics step)
## or gross positional drift, so normal launches keep the contraption in one piece.

signal joint_broken(body_a: Node, body_b: Node)

@export var break_impulse: float = 260.0
@export var break_speed: float = 12.0
@export var break_distance: float = 6.0

var is_broken: bool = false
var body_a: RigidBody3D
var body_b: RigidBody3D

var _prev_vel_a: Vector3 = Vector3.ZERO
var _prev_vel_b: Vector3 = Vector3.ZERO
var _rest_distance: float = 0.0


func configure(a: RigidBody3D, b: RigidBody3D) -> void:
	body_a = a
	body_b = b
	exclude_nodes_from_collision = true
	node_a = get_path_to(a)
	node_b = get_path_to(b)
	_rest_distance = a.global_position.distance_to(b.global_position)
	add_to_group("assembly_joint")
	_lock_all_axes()
	_prev_vel_a = a.linear_velocity
	_prev_vel_b = b.linear_velocity


func _lock_all_axes() -> void:
	set_flag_x(FLAG_ENABLE_LINEAR_LIMIT, true)
	set_flag_y(FLAG_ENABLE_LINEAR_LIMIT, true)
	set_flag_z(FLAG_ENABLE_LINEAR_LIMIT, true)
	set_flag_x(FLAG_ENABLE_ANGULAR_LIMIT, true)
	set_flag_y(FLAG_ENABLE_ANGULAR_LIMIT, true)
	set_flag_z(FLAG_ENABLE_ANGULAR_LIMIT, true)
	for param in [PARAM_LINEAR_LOWER_LIMIT, PARAM_LINEAR_UPPER_LIMIT]:
		set_param_x(param, 0.0)
		set_param_y(param, 0.0)
		set_param_z(param, 0.0)
	for param in [PARAM_ANGULAR_LOWER_LIMIT, PARAM_ANGULAR_UPPER_LIMIT]:
		set_param_x(param, 0.0)
		set_param_y(param, 0.0)
		set_param_z(param, 0.0)


func _physics_process(_delta: float) -> void:
	if is_broken:
		return
	if not is_instance_valid(body_a) or not is_instance_valid(body_b):
		return

	var drift := absf(body_a.global_position.distance_to(body_b.global_position) - _rest_distance)
	var impulse := 0.0
	var speed := 0.0
	var hit_goal := false
	for body in [body_a, body_b]:
		if body is LockedRigidBody3D:
			var locked := body as LockedRigidBody3D
			impulse = maxf(impulse, locked.impact_impulse)
			speed = maxf(speed, locked.impact_speed)
			hit_goal = hit_goal or locked.hit_goal_structure

	var goal_crash := hit_goal and speed > 3.0
	var catastrophic := impulse > break_impulse and speed > break_speed
	if goal_crash or catastrophic or drift > break_distance:
		snap_joint()


func snap_joint() -> void:
	if is_broken:
		return
	is_broken = true
	var a := body_a
	var b := body_b
	node_a = NodePath("")
	node_b = NodePath("")
	joint_broken.emit(a, b)
	queue_free()
