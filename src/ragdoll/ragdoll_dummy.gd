class_name RagdollDummy
extends Node3D
## 2.5D test dummy: head / torso / 2 arms / 2 legs, breakable limb joints.
## Malicious compliance rule: even a detached head or torso touching the goal counts.

signal limb_detached(limb_name: StringName)
signal core_collided(body: Node, impact_speed: float)

var bodies: Dictionary = {}
var joints: Array[RagdollJoint3D] = []
var intact: bool = true
var require_intact: bool = false


func setup(_params: Dictionary = {}) -> void:
	_build()


func _build() -> void:
	var skin := Color(0.83, 0.72, 0.6)
	var shirt := Color(0.35, 0.55, 0.75)

	var torso := _make_body(&"torso", Vector3(0.7, 0.92, 0.5), Vector3(0.0, 0.3, 0.0), shirt, true, 26.0)
	var head := _make_body(&"head", Vector3(0.46, 0.46, 0.46), Vector3(0.0, 1.02, 0.0), skin, true, 6.0)
	var arm_left := _make_body(&"arm_left", Vector3(0.2, 0.78, 0.3), Vector3(-0.5, 0.48, 0.0), skin, false, 4.0)
	var arm_right := _make_body(&"arm_right", Vector3(0.2, 0.78, 0.3), Vector3(0.5, 0.48, 0.0), skin, false, 4.0)
	var leg_left := _make_body(&"leg_left", Vector3(0.26, 0.9, 0.34), Vector3(-0.2, -0.58, 0.0), Color(0.25, 0.27, 0.33), false, 8.0)
	var leg_right := _make_body(&"leg_right", Vector3(0.26, 0.9, 0.34), Vector3(0.2, -0.58, 0.0), Color(0.25, 0.27, 0.33), false, 8.0)

	# Face marker helps readability on the whitebox.
	var face := MeshInstance3D.new()
	var face_mesh := BoxMesh.new()
	face_mesh.size = Vector3(0.08, 0.08, 0.05)
	face.mesh = face_mesh
	face.position = Vector3(0.2, 0.06, 0.24)
	face.material_override = PartBase.make_material(Color(0.1, 0.1, 0.1))
	head.add_child(face)

	torso.part_collided.connect(func(other: Node, speed: float) -> void: core_collided.emit(other, speed))

	_add_joint(&"head", torso, head, 0.55)
	_add_joint(&"arm_left", torso, arm_left, 0.75)
	_add_joint(&"arm_right", torso, arm_right, 0.75)
	_add_joint(&"leg_left", torso, leg_left, 0.9)
	_add_joint(&"leg_right", torso, leg_right, 0.9)


func _make_body(body_name: StringName, size: Vector3, pos: Vector3, color: Color, core: bool, body_mass: float) -> LockedRigidBody3D:
	var body := LockedRigidBody3D.new()
	body.name = String(body_name)
	body.position = pos
	body.mass = body_mass
	body.part_tag = &"dummy_core" if core else &"dummy_limb"
	body.add_to_group("test_dummy")
	if core:
		body.add_to_group("dummy_core")

	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)

	var mesh := BoxMesh.new()
	mesh.size = size
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = mesh
	mesh_instance.material_override = PartBase.make_material(color)
	body.add_child(mesh_instance)

	add_child(body)
	bodies[body_name] = body
	return body


func _add_joint(joint_name: StringName, parent_body: RigidBody3D, child_body: RigidBody3D, break_threshold: float) -> void:
	var joint := RagdollJoint3D.new()
	joint.name = String(joint_name) + "_joint"
	joint.break_acceleration_threshold = break_threshold
	add_child(joint)
	joint.configure(parent_body, child_body, joint_name)
	joint.position = (parent_body.position + child_body.position) * 0.5
	joint.limb_detached.connect(_on_limb_detached)
	joints.append(joint)


func _on_limb_detached(limb_name: StringName) -> void:
	intact = false
	limb_detached.emit(limb_name)
	if require_intact:
		pass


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
