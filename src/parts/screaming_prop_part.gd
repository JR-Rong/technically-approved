class_name ScreamingPropPart
extends PartBase
## Screaming chicken (impact squeak) or watermelon (splatter). Pure comedy filler
## that doubles as a soft buffer. Audio is stubbed until asset import lands.

var variant: String = "chicken"


func _build() -> void:
	mass = 2.5
	variant = String(params.get("variant", "chicken"))
	if variant == "watermelon":
		_build_watermelon()
	else:
		_build_chicken()


func _build_chicken() -> void:
	var body := SphereMesh.new()
	body.radius = 0.36
	body.height = 0.72
	var body_instance := MeshInstance3D.new()
	body_instance.mesh = body
	body_instance.material_override = make_material(Color(0.95, 0.82, 0.2))
	add_child(body_instance)

	var beak := CylinderMesh.new()
	beak.top_radius = 0.0
	beak.bottom_radius = 0.1
	beak.height = 0.22
	beak.radial_segments = 6
	var beak_instance := MeshInstance3D.new()
	beak_instance.mesh = beak
	beak_instance.rotation_degrees = Vector3(0, 0, -90)
	beak_instance.position = Vector3(0.34, 0.02, 0.0)
	beak_instance.material_override = make_material(Color(0.95, 0.45, 0.15))
	add_child(beak_instance)

	add_box_mesh(Vector3(0.08, 0.14, 0.08), Color(0.9, 0.2, 0.2), Vector3(0.0, 0.36, 0.0))

	var shape := SphereShape3D.new()
	shape.radius = 0.36
	var collider := CollisionShape3D.new()
	collider.shape = shape
	add_child(collider)


func _build_watermelon() -> void:
	var body := SphereMesh.new()
	body.radius = 0.4
	body.height = 0.8
	var body_instance := MeshInstance3D.new()
	body_instance.mesh = body
	body_instance.material_override = make_material(Color(0.2, 0.62, 0.28))
	add_child(body_instance)

	add_box_mesh(Vector3(0.02, 0.78, 0.78), Color(0.85, 0.15, 0.25), Vector3(0.0, 0.0, 0.0))

	var shape := SphereShape3D.new()
	shape.radius = 0.4
	var collider := CollisionShape3D.new()
	collider.shape = shape
	add_child(collider)
