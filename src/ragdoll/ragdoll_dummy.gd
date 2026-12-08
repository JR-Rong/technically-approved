class_name RagdollDummy
extends Node3D
## 2.5D test dummy with breakable limb joints.
## Limbs only fly off on a real, hard contact (measured by contact impulse),
## so the dummy survives the launch and disassembles exactly at the crash.

signal limb_detached(limb_name: StringName)
signal core_collided(body: Node, impact_speed: float)

var bodies: Dictionary = {}
var joints: Array[RagdollJoint3D] = []
var intact: bool = true
var require_intact: bool = false

const SKIN := Color(0.94, 0.79, 0.64)
const SHIRT := Color(0.29, 0.49, 0.74)
const PANTS := Color(0.19, 0.21, 0.27)
const HAIR := Color(0.16, 0.12, 0.1)


func setup(_params: Dictionary = {}) -> void:
	_build()


func _build() -> void:
	var torso := _make_body(&"torso", Vector3(0.0, 0.3, 0.0), 26.0, true)
	_add_capsule_visual(torso, 0.32, 1.0, SHIRT)
	_add_box_collider(torso, Vector3(0.62, 0.92, 0.46))
	_add_tie(torso)

	var head := _make_body(&"head", Vector3(0.0, 1.02, 0.0), 6.0, true)
	_add_sphere_visual(head, 0.25, SKIN)
	_add_face(head)
	_add_hair(head)
	_add_sphere_collider(head, 0.25)

	var arm_left := _make_body(&"arm_left", Vector3(-0.5, 0.48, 0.0), 4.0, false)
	_add_capsule_visual(arm_left, 0.1, 0.8, SKIN)
	_add_capsule_collider(arm_left, 0.1, 0.8)

	var arm_right := _make_body(&"arm_right", Vector3(0.5, 0.48, 0.0), 4.0, false)
	_add_capsule_visual(arm_right, 0.1, 0.8, SKIN)
	_add_capsule_collider(arm_right, 0.1, 0.8)

	var leg_left := _make_body(&"leg_left", Vector3(-0.2, -0.58, 0.0), 8.0, false)
	_add_capsule_visual(leg_left, 0.12, 0.92, PANTS)
	_add_capsule_collider(leg_left, 0.12, 0.92)

	var leg_right := _make_body(&"leg_right", Vector3(0.2, -0.58, 0.0), 8.0, false)
	_add_capsule_visual(leg_right, 0.12, 0.92, PANTS)
	_add_capsule_collider(leg_right, 0.12, 0.92)

	torso.part_collided.connect(func(other: Node, speed: float) -> void: core_collided.emit(other, speed))

	_add_joint(&"head", torso, head, 230.0)
	_add_joint(&"arm_left", torso, arm_left, 95.0)
	_add_joint(&"arm_right", torso, arm_right, 95.0)
	_add_joint(&"leg_left", torso, leg_left, 150.0)
	_add_joint(&"leg_right", torso, leg_right, 150.0)


func _make_body(body_name: StringName, pos: Vector3, body_mass: float, core: bool) -> LockedRigidBody3D:
	var body := LockedRigidBody3D.new()
	body.name = String(body_name)
	body.position = pos
	body.mass = body_mass
	body.part_tag = &"dummy_core" if core else &"dummy_limb"
	body.linear_damp = 0.1
	body.angular_damp = 0.55
	body.continuous_cd = core
	body.add_to_group("test_dummy")
	if core:
		body.add_to_group("dummy_core")
	add_child(body)
	bodies[body_name] = body
	return body


func _add_capsule_visual(body: Node3D, radius: float, height: float, color: Color) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = maxf(height, radius * 2.0)
	mesh.radial_segments = 14
	mesh.rings = 4
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = PartBase.make_material(color)
	body.add_child(instance)


func _add_sphere_visual(body: Node3D, radius: float, color: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 18
	mesh.rings = 10
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = PartBase.make_material(color)
	body.add_child(instance)


func _add_face(head: Node3D) -> void:
	for side in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.038
		eye_mesh.height = 0.076
		eye.mesh = eye_mesh
		eye.position = Vector3(0.085 * side, 0.045, 0.228)
		eye.material_override = PartBase.make_material(Color(0.09, 0.09, 0.1))
		head.add_child(eye)

	var mouth := MeshInstance3D.new()
	var mouth_mesh := BoxMesh.new()
	mouth_mesh.size = Vector3(0.1, 0.025, 0.02)
	mouth.mesh = mouth_mesh
	mouth.position = Vector3(0.0, -0.075, 0.24)
	mouth.material_override = PartBase.make_material(Color(0.35, 0.1, 0.1))
	head.add_child(mouth)

	for side in [-1.0, 1.0]:
		var brow := MeshInstance3D.new()
		var brow_mesh := BoxMesh.new()
		brow_mesh.size = Vector3(0.09, 0.02, 0.02)
		brow.mesh = brow_mesh
		brow.position = Vector3(0.085 * side, 0.115, 0.228)
		brow.rotation.z = -0.18 * side
		brow.material_override = PartBase.make_material(HAIR)
		head.add_child(brow)


func _add_hair(head: Node3D) -> void:
	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.255
	hair_mesh.height = 0.51
	hair.mesh = hair_mesh
	hair.position = Vector3(0.0, 0.07, -0.02)
	hair.scale = Vector3(1.02, 0.55, 1.02)
	hair.material_override = PartBase.make_material(HAIR)
	head.add_child(hair)


func _add_tie(torso: Node3D) -> void:
	var tie := MeshInstance3D.new()
	var tie_mesh := BoxMesh.new()
	tie_mesh.size = Vector3(0.09, 0.5, 0.03)
	tie.mesh = tie_mesh
	tie.position = Vector3(0.0, 0.18, 0.24)
	tie.material_override = PartBase.make_material(Color(0.75, 0.13, 0.16))
	torso.add_child(tie)


func _add_box_collider(body: Node3D, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)


func _add_sphere_collider(body: Node3D, radius: float) -> void:
	var shape := SphereShape3D.new()
	shape.radius = radius
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)


func _add_capsule_collider(body: Node3D, radius: float, height: float) -> void:
	var shape := CapsuleShape3D.new()
	shape.radius = radius
	shape.height = maxf(height, radius * 2.0)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)


func _add_joint(joint_name: StringName, parent_body: RigidBody3D, child_body: RigidBody3D, break_impulse: float) -> void:
	var joint := RagdollJoint3D.new()
	joint.name = String(joint_name) + "_joint"
	joint.break_impulse = break_impulse
	add_child(joint)
	joint.configure(parent_body, child_body, joint_name)
	joint.position = (parent_body.position + child_body.position) * 0.5
	joint.limb_detached.connect(_on_limb_detached)
	joints.append(joint)


func _on_limb_detached(limb_name: StringName) -> void:
	intact = false
	limb_detached.emit(limb_name)


func get_core_bodies() -> Array[LockedRigidBody3D]:
	var list: Array[LockedRigidBody3D] = []
	for key in [&"head", &"torso"]:
		if bodies.has(key) and is_instance_valid(bodies[key]):
			list.append(bodies[key])
	return list


func get_torso() -> LockedRigidBody3D:
	return bodies.get(&"torso", null)


func get_weld_body() -> RigidBody3D:
	return get_torso()


func get_all_bodies() -> Array[LockedRigidBody3D]:
	var list: Array[LockedRigidBody3D] = []
	for body in bodies.values():
		if is_instance_valid(body):
			list.append(body)
	return list
