extends Node3D
## Whitebox Test Bay (Week 1 foundation verification).
## Press SPACE to drop/impulse the demo locked-axis crate and verify 2.5D physics.

@onready var demo_crate: LockedRigidBody3D = $DemoCrate
@onready var workbench_grid: WorkbenchGrid = $WorkbenchGrid


func _ready() -> void:
	print("[Technically Approved] Test Bay initialized. Low-FOV Camera = 30 deg, 7x5 Workbench ready.")
	print("[Technically Approved] Press SPACE to launch demo crate along X/Y plane (Z-locked).")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE and is_instance_valid(demo_crate):
			demo_crate.apply_central_impulse(Vector3(18.0, 22.0, 0.0))
			print("[Test Bay] Applied launch impulse! Peak speed so far: %.2f m/s" % demo_crate.peak_linear_speed)
