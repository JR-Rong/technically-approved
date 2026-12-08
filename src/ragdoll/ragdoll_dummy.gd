class_name RagdollDummy
extends Node3D
## Manages the 2.5D test dummy segments (Head, Torso, Limbs) and breakable limb joints.
## Supports "extreme malicious compliance": even if detached, Head or Torso reaching the goal counts!

signal limb_detached(limb_name: StringName)

@export var require_intact: bool = false
@export var head_body: LockedRigidBody3D
@export var torso_body: LockedRigidBody3D

var intact: bool = true


func get_core_bodies() -> Array[LockedRigidBody3D]:
	var list: Array[LockedRigidBody3D] = []
	if is_instance_valid(head_body):
		list.append(head_body)
	if is_instance_valid(torso_body):
		list.append(torso_body)
	return list


func notify_joint_snapped(limb_name: StringName) -> void:
	intact = false
	limb_detached.emit(limb_name)
