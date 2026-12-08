class_name RagdollJoint3D
extends Generic6DOFJoint3D
## Limber limb joint: locks translation, allows a small angular swing,
## and only detaches on a truly brutal velocity jump (so the dummy does not
## spontaneously disassemble on delivery).

signal limb_detached(limb_name: StringName)

@export var limb_name: StringName = &"limb"
@export var break_impulse: float = 250.0
@export var break_speed: float = 12.0
@export var break_distance: float = 99999.0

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
	add_to_group("assembly_joint")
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
	set_param_x(PARAM_ANGULAR_LOWER_LIMIT, -0.55)
	set_param_x(PARAM_ANGULAR_UPPER_LIMIT, 0.55)
	set_param_y(PARAM_ANGULAR_LOWER_LIMIT, -0.55)
	set_param_y(PARAM_ANGULAR_UPPER_LIMIT, 0.55)
	set_param_z(PARAM_ANGULAR_LOWER_LIMIT, -0.55)
	set_param_z(PARAM_ANGULAR_UPPER_LIMIT, 0.55)


func _physics_process(_delta: float) -> void:
	if is_broken:
		return
	if not is_instance_valid(body_a) or not is_instance_valid(body_b):
		return

	var impulse := 0.0
	var speed := 0.0
	var hit_goal := false
	for body in [body_a, body_b]:
		if body is LockedRigidBody3D:
			var locked := body as LockedRigidBody3D
			impulse = maxf(impulse, locked.impact_impulse)
			speed = maxf(speed, locked.impact_speed)
			hit_goal = hit_goal or locked.hit_goal_structure
	var drift := absf(body_a.position.distance_to(body_b.position) - _rest_distance)

	var goal_crash := hit_goal and speed > 3.0
	var catastrophic := impulse > break_impulse and speed > break_speed
	if goal_crash or catastrophic or drift > break_distance:
		detach()


func detach() -> void:
	if is_broken:
		return
	is_broken = true
	node_a = NodePath("")
	node_b = NodePath("")
	limb_detached.emit(limb_name)
	queue_free()
