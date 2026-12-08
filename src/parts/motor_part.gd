class_name MotorPart
extends PartBase
## Constant-torque motor. Spins around the (planar) Z axis once delivered.

var torque_strength: float = 1400.0


func _build() -> void:
	mass = 6.0
	add_box_mesh(Vector3(0.8, 0.8, 0.55), Color(0.85, 0.35, 0.25))
	add_box_collider(Vector3(0.8, 0.8, 0.55))

	var shaft := CylinderMesh.new()
	shaft.top_radius = 0.16
	shaft.bottom_radius = 0.16
	shaft.height = 0.62
	var shaft_instance := MeshInstance3D.new()
	shaft_instance.mesh = shaft
	shaft_instance.rotation_degrees = Vector3(90, 0, 0)
	shaft_instance.material_override = make_material(Color(0.9, 0.9, 0.92))
	add_child(shaft_instance)

	add_box_mesh(Vector3(0.3, 0.3, 0.6), Color(0.95, 0.75, 0.2), Vector3(0.28, 0.28, 0.0))


func _physics_process(delta: float) -> void:
	super(delta)
	if delivered:
		apply_torque(Vector3(0.0, 0.0, torque_strength))
