class_name LockedRigidBody3D
extends RigidBody3D
## Base 2.5D physics body. Locks Linear Z and Angular X/Y so gameplay stays planar,
## while tracking peak speed / height / hits for the malicious-compliance judge.

signal part_collided(other_body: Node, impact_speed: float)

@export var part_tag: StringName = &"generic_part"
@export var lock_z_plane: float = 0.0

var peak_linear_speed: float = 0.0
var peak_height: float = -INF
var peak_angular_speed: float = 0.0
var hit_count: int = 0
var impact_impulse: float = 0.0
var peak_impact_impulse: float = 0.0
var impact_speed: float = 0.0
var hit_goal_structure: bool = false

var _prev_velocity: Vector3 = Vector3.ZERO


func _ready() -> void:
	axis_lock_linear_z = true
	axis_lock_angular_x = true
	axis_lock_angular_y = true
	contact_monitor = true
	if max_contacts_reported < 8:
		max_contacts_reported = 8
	body_entered.connect(_on_body_entered)
	if absf(global_position.z - lock_z_plane) > 0.001:
		global_position.z = lock_z_plane
	_prev_velocity = linear_velocity


func _physics_process(_delta: float) -> void:
	var speed := linear_velocity.length()
	if speed > peak_linear_speed:
		peak_linear_speed = speed
	if absf(angular_velocity.z) > peak_angular_speed:
		peak_angular_speed = absf(angular_velocity.z)
	if global_position.y > peak_height:
		peak_height = global_position.y
	_prev_velocity = linear_velocity


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	impact_impulse = 0.0
	impact_speed = 0.0
	hit_goal_structure = false
	var contacts := state.get_contact_count()
	if contacts > 0:
		impact_speed = _prev_velocity.length()
	for i in contacts:
		var impulse := state.get_contact_impulse(i).length()
		if impulse > impact_impulse:
			impact_impulse = impulse
		var collider := state.get_contact_collider_object(i)
		if collider is Node and (collider as Node).is_in_group("goal_structure"):
			hit_goal_structure = true
	if impact_impulse > peak_impact_impulse:
		peak_impact_impulse = impact_impulse


func reset_metrics() -> void:
	peak_linear_speed = 0.0
	peak_angular_speed = 0.0
	peak_height = global_position.y
	hit_count = 0


func _on_body_entered(body: Node) -> void:
	hit_count += 1
	part_collided.emit(body, _prev_velocity.length())
