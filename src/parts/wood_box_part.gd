class_name WoodBoxPart
extends PartBase


func _build() -> void:
	var long_mode := bool(params.get("long", false))
	var size := Vector2(1.9, 0.8) if long_mode else Vector2(0.92, 0.86)
	var color := Color(0.78, 0.57, 0.32)
	add_box_mesh(Vector3(size.x, size.y, 0.5), color)
	add_box_collider(Vector3(size.x, size.y, 0.5))
	# simple plank lines for readability
	if long_mode:
		for offset_x in [-0.6, 0.0, 0.6]:
			add_box_mesh(Vector3(0.05, 0.7, 0.52), Color(0.55, 0.38, 0.2), Vector3(offset_x, 0.0, 0.0))
