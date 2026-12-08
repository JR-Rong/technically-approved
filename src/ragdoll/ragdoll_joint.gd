class_name RagdollJoint3D
extends Generic6DOFJoint3D
## Breakable limb joint: locks translation, allows a small angular swing,
## and detaches the limb when the impact stress is too rude.

signal limb_detached(limb_name: StringName)

@export var limb_name: StringName = &"limb"
@export var break_acceleration_threshold: float = 70.0
@export var break_distance_threshold: float = 1.0

var is_broken: bool = false
var body_a: RigidBody3D
var body_b: RigidBody3D

var _prev_vel_a: Vector3 = Vector3.ZERO
var _prev_vel_b: Vector3 = Vector3.ZERO
var _rest_distance: float = 0.0


func configure(a: RigidBody3D, b: RigidBody3D, joint_name: StringName) -> void:
	body_a = a
	body_b = b
	limb_name = joint_name
	exclude_nodes_from_collision = true
	node_a = get_path_to(a)
	node_b = get_path_to(b)
	_rest_distance = a.position.distance_to(b.position)
	_prev_vel_a = a.linear_velocity
	_prev_vel_b = b.linear_velocity
	_configure_axes()


func _configure_axes() -> void:
	set_flag_x(FLAG_ENABLE_LINEAR_LIMIT, true)
	set_flag_y(FLAG_ENABLE_LINEAR_LIMIT, true)
	set_flag_z(FLAG_ENABLE_LINEAR_LIMIT, true)
	for param in [PARAM_LINEAR_LOWER_LIMIT, PARAM_LINEAR_UPPER_LIMIT]:
		set_param_x(param, 0.0)
		set_param_y(param, 0.0)
		set_param_z(param, 0.0)

	set_flag_x(FLAG_ENABLE_ANGULAR_LIMIT, true)
	set_flag_y(FLAG_ENABLE_ANGULAR_LIMIT, true)
	set_flag_z(FLAG_ENABLE_ANGULAR_LIMIT, true)
	set_param_x(PARAM_ANGULAR_LOWER_LIMIT, -0.45)
	set_param_x(PARAM_ANGULAR_UPPER_LIMIT, 0.45)
	set_param_y(PARAM_ANGULAR_LOWER_LIMIT, -0.45)
	set_param_y(PARAM_ANGULAR_UPPER_LIMIT, 0.45)
	set_param_z(PARAM_ANGULAR_LOWER_LIMIT, -0.45)
	set_param_z(PARAM_ANGULAR_UPPER_LIMIT, 0.45)


func _physics_process(delta: float) -> void:
	if is_broken or delta <= 0.0:
		return
	if not is_instance_valid(body_a) or not is_instance_valid(body_b):
		return

	var accel_a := (body_a.linear_velocity - _prev_vel_a).length() / delta
	var accel_b := (body_b.linear_velocity - _prev_vel_b).length() / delta
	var drift := absf(body_a.global_position.distance_to(body_b.global_position) - _rest_distance)

	_prev_vel_a = body_a.linear_velocity
	_prev_vel_b = body_b.linear_velocity

	if maxf(accel_a, accel_b) > break_acceleration_threshold or drift > break_distance_threshold:
		detach()


func detach() -> void:
	if is_broken:
		return
	is_broken = true
	node_a = NodePath("")
	node_b = NodePath("")
	limb_detached.emit(limb_name)
	queue_free()
