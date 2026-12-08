class_name FreeWheelPart
extends PartBase


func _build() -> void:
	mass = 3.0
	var radius := 0.46
	var width := 0.22

	var tire := CylinderMesh.new()
	tire.top_radius = radius
	tire.bottom_radius = radius
	tire.height = width
	tire.radial_segments = 20
	var tire_instance := MeshInstance3D.new()
	tire_instance.mesh = tire
	tire_instance.rotation_degrees = Vector3(90, 0, 0)
	tire_instance.material_override = make_material(Color(0.16, 0.17, 0.2))
	add_child(tire_instance)

	var hub := CylinderMesh.new()
	hub.top_radius = 0.18
	hub.bottom_radius = 0.18
	hub.height = width + 0.04
	hub.radial_segments = 12
	var hub_instance := MeshInstance3D.new()
	hub_instance.mesh = hub
	hub_instance.rotation_degrees = Vector3(90, 0, 0)
	hub_instance.material_override = make_material(Color(0.85, 0.85, 0.88))
	add_child(hub_instance)

	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = width
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.rotation_degrees = Vector3(90, 0, 0)
	add_child(collider)

	var material := PhysicsMaterial.new()
	material.friction = 1.0
	material.bounce = 0.05
	physics_material_override = material
	angular_damp = 0.15
