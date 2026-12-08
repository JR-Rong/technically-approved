class_name PartRegistry
extends RefCounted
## The 7 MVP starter parts. Single source of truth for palette, sizes and colours.

const ORDER := [
	&"wood_box",
	&"free_wheel",
	&"motor",
	&"rocket",
	&"spring_punch",
	&"screaming_prop",
	&"ragdoll_dummy",
]

static var DEFS := {
	&"wood_box": {
		"name": "木箱 / 木板",
		"hotkey": "1",
		"hint": "1x1 硬质承重件；按 L 切换为 2x1 木板",
		"size": Vector2i(1, 1),
		"mass": 8.0,
		"color": Color(0.78, 0.57, 0.32),
		"axis": Vector3.RIGHT,
	},
	&"free_wheel": {
		"name": "自由轮",
		"hotkey": "2",
		"hint": "无动力自由轮，受外力顺滑滚动",
		"size": Vector2i(1, 1),
		"mass": 3.0,
		"color": Color(0.2, 0.22, 0.26),
		"axis": Vector3.RIGHT,
	},
	&"motor": {
		"name": "电机",
		"hotkey": "3",
		"hint": "交付后持续输出旋转扭矩",
		"size": Vector2i(1, 1),
		"mass": 6.0,
		"color": Color(0.85, 0.35, 0.25),
		"axis": Vector3.RIGHT,
	},
	&"rocket": {
		"name": "窜天猴",
		"hotkey": "4",
		"hint": "0~3s 延时点火，向右喷（R 可改向）",
		"size": Vector2i(1, 1),
		"mass": 8.0,
		"color": Color(0.95, 0.45, 0.15),
		"axis": Vector3.UP,
	},
	&"spring_punch": {
		"name": "弹簧拳套",
		"hotkey": "5",
		"hint": "延时后向前挥拳，可调连击间隔",
		"size": Vector2i(1, 1),
		"mass": 5.0,
		"color": Color(0.9, 0.2, 0.25),
		"axis": Vector3.RIGHT,
	},
	&"screaming_prop": {
		"name": "尖叫鸡 / 西瓜",
		"hotkey": "6",
		"hint": "碰撞惨叫或碎裂的软性缓冲件（按 L 切换）",
		"size": Vector2i(1, 1),
		"mass": 2.5,
		"color": Color(0.95, 0.82, 0.2),
		"axis": Vector3.RIGHT,
	},
	&"ragdoll_dummy": {
		"name": "测试假人",
		"hotkey": "7",
		"hint": "2x3 Ragdoll，断肢也能算交付（头/躯干触达即可）",
		"size": Vector2i(2, 3),
		"mass": 80.0,
		"color": Color(0.83, 0.72, 0.6),
		"axis": Vector3.RIGHT,
	},
}


static func get_def(part_id: StringName) -> Dictionary:
	return DEFS.get(part_id, {})


static func has_part(part_id: StringName) -> bool:
	return DEFS.has(part_id)


static func display_name(part_id: StringName) -> String:
	var def := get_def(part_id)
	return String(def.get("name", String(part_id)))


static func color_of(part_id: StringName) -> Color:
	var def := get_def(part_id)
	return def.get("color", Color.WHITE)


static func action_axis(part_id: StringName) -> Vector3:
	var def := get_def(part_id)
	return def.get("axis", Vector3.RIGHT)


static func get_size(part_id: StringName, params: Dictionary = {}) -> Vector2i:
	var def := get_def(part_id)
	var size: Vector2i = def.get("size", Vector2i.ONE)
	if part_id == &"wood_box" and bool(params.get("long", false)):
		size = Vector2i(2, 1)
	return size


static func get_mass(part_id: StringName, params: Dictionary = {}) -> float:
	var def := get_def(part_id)
	var mass := float(def.get("mass", 5.0))
	if part_id == &"wood_box" and bool(params.get("long", false)):
		mass = 9.0
	return mass
