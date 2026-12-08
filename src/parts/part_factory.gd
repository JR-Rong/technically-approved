class_name PartFactory
extends RefCounted
## Builds every part (and the dummy) from pure code: no imported art assets required.

static func create(part_id: StringName, params: Dictionary = {}) -> Node3D:
	match part_id:
		&"wood_box":
			var box := WoodBoxPart.new()
			box.setup(part_id, params)
			return box
		&"free_wheel":
			var wheel := FreeWheelPart.new()
			wheel.setup(part_id, params)
			return wheel
		&"motor":
			var motor := MotorPart.new()
			motor.setup(part_id, params)
			return motor
		&"rocket":
			var rocket := RocketPart.new()
			rocket.setup(part_id, params)
			return rocket
		&"spring_punch":
			var punch := SpringPunchPart.new()
			punch.setup(part_id, params)
			return punch
		&"screaming_prop":
			var prop := ScreamingPropPart.new()
			prop.setup(part_id, params)
			return prop
		&"ragdoll_dummy":
			var dummy := RagdollDummy.new()
			dummy.setup(params)
			return dummy
	push_warning("PartFactory: unknown part id %s" % part_id)
	return null
