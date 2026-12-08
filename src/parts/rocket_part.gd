class_name RocketPart
extends PartBase
## 0~3s delayed firework thruster. Points along local +Y by default;
## rotate the part (R) to aim it right / left / down.

var active: bool = false
var delay: float = 1.0
var burn_time: float = 1.6
var thrust_force: float = 760.0

var _elapsed: float = 0.0
var _thrust_dir: Vector3 = Vector3.UP
var _ignited: bool = false


func _build() -> void:
	mass = 8.0
	delay = clampf(float(params.get("delay", 1.0)), 0.0, 3.0)
	thrust_force = float(params.get("thrust", thrust_force))
	burn_time = maxf(0.2, float(params.get("burn", burn_time)))

	var rocket_body := CylinderMesh.new()
	rocket_body.top_radius = 0.1
	rocket_body.bottom_radius = 0.22
	rocket_body.height = 0.86
	rocket_body.radial_segments = 10
	var body_instance := MeshInstance3D.new()
	body_instance.mesh = rocket_body
	body_instance.material_override = make_material(Color(0.95, 0.45, 0.15))
	add_child(body_instance)

	var tip := CylinderMesh.new()
	tip.top_radius = 0.0
	tip.bottom_radius = 0.12
	tip.height = 0.26
	tip.radial_segments = 8
	var tip_instance := MeshInstance3D.new()
	tip_instance.mesh = tip
	tip_instance.position = Vector3(0.0, 0.56, 0.0)
	tip_instance.material_override = make_material(Color(0.95, 0.9, 0.75))
	add_child(tip_instance)

	for side in [-1.0, 1.0]:
		add_box_mesh(Vector3(0.06, 0.28, 0.34), Color(0.85, 0.3, 0.2), Vector3(side * 0.2, -0.35, 0.0))

	var shape := CylinderShape3D.new()
	shape.radius = 0.26
	shape.height = 0.95
	var collider := CollisionShape3D.new()
	collider.shape = shape
	add_child(collider)


func on_delivered() -> void:
	super()
	active = true
	_elapsed = 0.0
	_thrust_dir = global_transform.basis.y.normalized()


func _physics_process(delta: float) -> void:
	super(delta)
	if not active:
		return
	_elapsed += delta
	if _elapsed >= delay and _elapsed <= delay + burn_time:
		if not _ignited:
			_ignited = true
			Audio.play("rocket")
		var bodies := PartBase.connected_bodies(self, self)
		if bodies.is_empty():
			bodies = [self]
		var total_mass := 0.0
		for body in bodies:
			total_mass += body.mass
		if total_mass <= 0.0:
			total_mass = 1.0
		for body in bodies:
			body.apply_central_force(_thrust_dir * thrust_force * (body.mass / total_mass))
