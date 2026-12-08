class_name SpringPunchPart
extends PartBase
## Spring-loaded boxing glove. Punches forward (+X) after a delay,
## optionally repeating on an interval for SPA-style percussive therapy.

signal punch_landed

var active: bool = false
var delay: float = 0.0
var interval: float = 0.0
var punch_impulse: float = 420.0
var max_punches: int = 30

var _elapsed: float = 0.0
var _next_punch: float = 0.0
var _punches_done: int = 0
var _forward: Vector3 = Vector3.RIGHT
var _piston: MeshInstance3D


func _build() -> void:
	mass = 5.0
	delay = clampf(float(params.get("delay", 0.0)), 0.0, 3.0)
	interval = maxf(0.0, float(params.get("interval", 0.0)))
	punch_impulse = float(params.get("impulse", punch_impulse))

	add_box_mesh(Vector3(0.8, 0.8, 0.5), Color(0.35, 0.37, 0.42))
	add_box_collider(Vector3(0.8, 0.8, 0.5))
	add_box_mesh(Vector3(0.12, 0.55, 0.4), Color(0.6, 0.62, 0.68), Vector3(0.42, 0.0, 0.0))

	var glove := SphereMesh.new()
	glove.radius = 0.24
	glove.height = 0.48
	_piston = MeshInstance3D.new()
	_piston.mesh = glove
	_piston.position = Vector3(0.62, 0.0, 0.0)
	_piston.material_override = make_material(Color(0.9, 0.2, 0.25))
	add_child(_piston)


func on_delivered() -> void:
	super()
	active = true
	_elapsed = 0.0
	_punches_done = 0
	_next_punch = delay + 0.12
	_forward = global_transform.basis.x.normalized()


func _physics_process(delta: float) -> void:
	super(delta)
	if not active:
		return
	_elapsed += delta
	if _elapsed >= _next_punch and _punches_done < max_punches:
		var landed := _do_punch()
		_punches_done += 1
		if interval > 0.0:
			_next_punch += interval
		elif landed or _punches_done >= 8:
			active = false
		else:
			_next_punch += 0.15


func _do_punch() -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(3.0, 2.4, 1.0)
	query.shape = shape
	query.transform = Transform3D(Basis(), global_position + _forward * 1.4)
	query.collide_with_bodies = true
	query.exclude = [get_rid()]

	var hits := get_world_3d().direct_space_state.intersect_shape(query, 8)
	var target: RigidBody3D = null
	for hit in hits:
		var body: Object = hit.get("collider")
		if body is RigidBody3D and body.is_in_group("dummy_core"):
			if String(body.name) == "torso":
				target = body
				break
			if target == null:
				target = body
	if target != null:
		var bodies := PartBase.connected_bodies(self, target)
		if bodies.is_empty():
			bodies = [target]
		var total_mass := 0.0
		for body in bodies:
			total_mass += body.mass
		if total_mass <= 0.0:
			total_mass = 1.0
		for body in bodies:
			body.apply_central_impulse(_forward * punch_impulse * (body.mass / total_mass))
		punch_landed.emit()
		Audio.play("punch")
	return target != null
	if is_instance_valid(_piston):
		_piston.position.x = 0.82
		var tween := create_tween()
		tween.tween_property(_piston, "position:x", 0.62, 0.12)
