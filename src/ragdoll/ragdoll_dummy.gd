class_name RagdollDummy
extends LockedRigidBody3D
## The 2.5D test dummy, currently a single compound rigid body so it can never
## spontaneously disassemble mid-flight. Limb meshes are welded to the body;
## detachable-limb comedy returns once impact-energy-aware joints are in place.

signal limb_detached(limb_name: StringName)
signal core_collided(body: Node, impact_speed: float)

var bodies: Dictionary = {}
var intact: bool = true
var require_intact: bool = false

const SKIN := Color(0.94, 0.79, 0.64)
const SHIRT := Color(0.29, 0.49, 0.74)
const PANTS := Color(0.19, 0.21, 0.27)
const HAIR := Color(0.16, 0.12, 0.1)


func setup(_params: Dictionary = {}) -> void:
	mass = 62.0
	part_tag = &"dummy_core"
	continuous_cd = true
	linear_damp = 0.08
	angular_damp = 0.5
	add_to_group("test_dummy")
	add_to_group("dummy_core")
	_build()


func _build() -> void:
	_add_torso()
	_add_head()
	_add_limb(&"arm_left", Vector3(-0.5, 0.48, 0.0), 0.1, 0.8, SKIN)
	_add_limb(&"arm_right", Vector3(0.5, 0.48, 0.0), 0.1, 0.8, SKIN)
	_add_limb(&"leg_left", Vector3(-0.2, -0.58, 0.0), 0.12, 0.92, PANTS)
	_add_limb(&"leg_right", Vector3(0.2, -0.58, 0.0), 0.12, 0.92, PANTS)
	body_entered.connect(_on_body_entered_core)


func _ready() -> void:
	super()
	body_shape_entered.connect(_on_shape_entered_core)


func _on_shape_entered_core(_body_rid: RID, body: Node, _body_shape: int, _local_shape: int) -> void:
	# Count per-collision-shape contacts: a tumbling dummy accumulates "受击" fast.
	hit_count += 1
	core_collided.emit(body, linear_velocity.length())


func _add_torso() -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.32
	mesh.height = 1.0
	mesh.radial_segments = 14
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = Vector3(0.0, 0.3, 0.0)
	instance.material_override = PartBase.make_material(SHIRT)
	add_child(instance)

	var shape := BoxShape3D.new()
	shape.size = Vector3(0.62, 0.92, 0.46)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3(0.0, 0.3, 0.0)
	add_child(collider)

	var tie := MeshInstance3D.new()
	var tie_mesh := BoxMesh.new()
	tie_mesh.size = Vector3(0.09, 0.5, 0.03)
	tie.mesh = tie_mesh
	tie.position = Vector3(0.0, 0.48, 0.24)
	tie.material_override = PartBase.make_material(Color(0.75, 0.13, 0.16))
	add_child(tie)

	var belt := MeshInstance3D.new()
	var belt_mesh := BoxMesh.new()
	belt_mesh.size = Vector3(0.63, 0.1, 0.47)
	belt.mesh = belt_mesh
	belt.position = Vector3(0.0, 0.02, 0.0)
	belt.material_override = PartBase.make_material(PANTS.darkened(0.2))
	add_child(belt)


func _add_head() -> void:
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.25
	head_mesh.height = 0.5
	head_mesh.radial_segments = 18
	head_mesh.rings = 10
	head.mesh = head_mesh
	head.position = Vector3(0.0, 1.02, 0.0)
	head.material_override = PartBase.make_material(SKIN)
	add_child(head)

	var head_shape := SphereShape3D.new()
	head_shape.radius = 0.25
	var head_collider := CollisionShape3D.new()
	head_collider.shape = head_shape
	head_collider.position = Vector3(0.0, 1.02, 0.0)
	add_child(head_collider)

	for side in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.038
		eye_mesh.height = 0.076
		eye.mesh = eye_mesh
		eye.position = Vector3(0.085 * side, 1.065, 0.228)
		eye.material_override = PartBase.make_material(Color(0.09, 0.09, 0.1))
		add_child(eye)

	var mouth := MeshInstance3D.new()
	var mouth_mesh := BoxMesh.new()
	mouth_mesh.size = Vector3(0.1, 0.025, 0.02)
	mouth.mesh = mouth_mesh
	mouth.position = Vector3(0.0, 0.945, 0.24)
	mouth.material_override = PartBase.make_material(Color(0.35, 0.1, 0.1))
	add_child(mouth)

	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.255
	hair_mesh.height = 0.51
	hair.mesh = hair_mesh
	hair.position = Vector3(0.0, 1.09, -0.02)
	hair.scale = Vector3(1.02, 0.55, 1.02)
	hair.material_override = PartBase.make_material(HAIR)
	add_child(hair)


func _add_limb(limb_name: StringName, limb_position: Vector3, radius: float, height: float, color: Color) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = maxf(height, radius * 2.0)
	mesh.radial_segments = 12
	mesh.rings = 4
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = limb_position
	instance.material_override = PartBase.make_material(color)
	add_child(instance)

	var shape := CapsuleShape3D.new()
	shape.radius = radius
	shape.height = maxf(height, radius * 2.0)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = limb_position
	add_child(collider)
	bodies[limb_name] = self


func _on_body_entered_core(other: Node) -> void:
	core_collided.emit(other, linear_velocity.length())


func _on_limb_detached(limb_name: StringName) -> void:
	intact = false
	limb_detached.emit(limb_name)


func get_core_bodies() -> Array[LockedRigidBody3D]:
	return [self]


func get_torso() -> LockedRigidBody3D:
	return self


func get_weld_body() -> RigidBody3D:
	return self


func get_all_bodies() -> Array[LockedRigidBody3D]:
	return [self]
