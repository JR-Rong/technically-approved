class_name LockedRigidBody3D
extends RigidBody3D
## Base 2.5D physics body: locks Linear Z and Angular X/Y axes,
## and tracks peak speeds & collision hits for the Malicious Compliance Judge.

signal part_collided(other_body: Node, impact_speed: float)

@export var part_tag: StringName = &"generic_part"
@export var lock_z_plane: float = 0.0

var peak_linear_speed: float = 0.0
var peak_height: float = -INF
var hit_count: int = 0
var _prev_linear_velocity: Vector3 = Vector3.ZERO


func _ready() -> void:
	# Enforce 2.5D planar constraints natively on RigidBody3D / Jolt
	axis_lock_linear_z = true
	axis_lock_angular_x = true
	axis_lock_angular_y = true

	contact_monitor = true
	if max_contacts_reported < 4:
		max_contacts_reported = 4

	body_entered.connect(_on_body_entered)
	global_position.z = lock_z_plane


func _physics_process(_delta: float) -> void:
	var speed := linear_velocity.length()
	if speed > peak_linear_speed:
		peak_linear_speed = speed
	if global_position.y > peak_height:
		peak_height = global_position.y
	_prev_linear_velocity = linear_velocity


func reset_metrics() -> void:
	peak_linear_speed = 0.0
	peak_height = global_position.y
	hit_count = 0


func _on_body_entered(body: Node) -> void:
	hit_count += 1
	var approx_impact := (_prev_linear_velocity - linear_velocity).length()
	part_collided.emit(body, approx_impact)
