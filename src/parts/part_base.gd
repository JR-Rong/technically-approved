class_name PartBase
extends LockedRigidBody3D
## Shared construction helpers for the 7 starter parts.

var part_id: StringName = &""
var params: Dictionary = {}
var def: Dictionary = {}
var delivered: bool = false


func setup(id: StringName, extra: Dictionary = {}) -> void:
	part_id = id
	params = extra
	def = PartRegistry.get_def(id)
	mass = PartRegistry.get_mass(id, extra)
	part_tag = id
	_build()


func _build() -> void:
	pass


func on_delivered() -> void:
	delivered = true


func facing_dir() -> Vector3:
	return global_transform.basis.x.normalized()


static func connected_bodies(from: Node, start: RigidBody3D) -> Array[RigidBody3D]:
	## Walk weld joints to find the rigid sub-assembly that a punch/rocket actually pushes.
	var result: Array[RigidBody3D] = [start]
	if from.get_tree() == null:
		return result
	var frontier: Array[RigidBody3D] = [start]
	while not frontier.is_empty():
		var current: RigidBody3D = frontier.pop_back()
		for node in from.get_tree().get_nodes_in_group("assembly_joint"):
			if bool(node.get("is_broken")):
				continue
			var joint_a: RigidBody3D = node.get("body_a")
			var joint_b: RigidBody3D = node.get("body_b")
			var other: RigidBody3D = null
			if joint_a == current:
				other = joint_b
			elif joint_b == current:
				other = joint_a
			if other != null and not result.has(other):
				result.append(other)
				frontier.append(other)
	return result


static func make_material(color: Color, emission_strength: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.72
	mat.metallic = 0.05
	if emission_strength > 0.0:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = emission_strength
	return mat


func add_box_mesh(size: Vector3, color: Color, offset: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = size
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = box
	mesh_instance.material_override = make_material(color)
	mesh_instance.position = offset
	add_child(mesh_instance)
	return mesh_instance


func add_box_collider(size: Vector3, offset: Vector3 = Vector3.ZERO) -> CollisionShape3D:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = offset
	add_child(collider)
	return collider
