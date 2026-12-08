class_name LevelDefinitions
extends RefCounted
## Authoritative level data for the vertical slice. Geometry is whitebox on purpose,
## but staged to feel like a city block / a SPA room, not a 4m box.

const LEVELS := [
	{
		"id": "level_01_clock",
		"index": 0,
		"title": "关卡 1 · 早八生死时速",
		"client": "甲方 · 王总",
		"brief": "9:00 前必须打卡签到！迟到一次扣全勤，今天可是发薪日。",
		"requirement": "5 秒内，让测试假人的头或躯干进入对街打卡塔的感应区。",
		"time_limit": 5.0,
		"fail_after": 7.0,
		"payment": 4800,
		"comment": "虽然假人只剩半截身子飞进了打卡塔，但考勤系统确实显示 08:59:59 签到成功。尾款结你了！",
		"stage": "city",
		"camera": {
			"position": Vector3(1.0, 7.6, 26.0),
			"pitch": -4.0,
			"fov": 32.0,
			"follow": true,
			"follow_min": -7.0,
			"follow_max": 8.0,
		},
		"platform": {"x0": -10.0, "x1": -3.0, "top": 6.0, "depth": 3.2},
		"workbench": {"origin": Vector3(-10.0, 6.0, 0.0)},
		"goal": {"position": Vector3(5.2, 2.2, 0.0), "size": Vector3(3.0, 4.4, 1.6), "label": "打卡塔"},
		"fixtures": [
			{"position": Vector3(6.9, 4.5, 0.0), "size": Vector3(1.2, 9.0, 2.4), "color": Color(0.2, 0.23, 0.3)},
			{"position": Vector3(-10.0, 5.5, -1.2), "size": Vector3(7.4, 1.0, 0.4), "color": Color(0.22, 0.24, 0.3)},
		],
		"conditions": [
			{"type": "time_window", "limit": 5.0, "label": "5.0 秒内完成验收"},
			{"type": "zone_trigger", "stay": 0.05, "limit": 5.0, "label": "头 / 躯干进入打卡区"},
		],
		"reference_solution": [
			{"x": 2, "y": 0, "id": "ragdoll_dummy", "r": 0, "p": {}},
			{"x": 1, "y": 1, "id": "spring_punch", "r": 0, "p": {"delay": 0.0, "interval": 0.0, "impulse": 800.0}},
		],
	},
	{
		"id": "level_02_spa",
		"index": 1,
		"title": "关卡 2 · 纯手工深层 SPA",
		"client": "甲方 · 李太",
		"brief": "5 秒内享受至少 20 次深层高频背部叩击理疗，必须纯手工手法！",
		"requirement": "5 秒内，测试假人累计受击 20 次（真实碰撞，含四肢）。",
		"time_limit": 5.0,
		"fail_after": 7.0,
		"payment": 6600,
		"comment": "车架当场解体，但推拿次数超额完成。甲方表示脊柱很刺激，勉强合规！",
		"stage": "spa",
		"camera": {
			"position": Vector3(-6.0, 5.6, 21.0),
			"pitch": -4.0,
			"fov": 32.0,
			"follow": true,
			"follow_min": -9.0,
			"follow_max": -3.0,
		},
		"platform": {"x0": -11.0, "x1": -3.0, "top": 3.0, "depth": 3.2},
		"workbench": {"origin": Vector3(-10.0, 3.0, 0.0)},
		"goal": {},
		"fixtures": [
			{"position": Vector3(-7.0, 9.2, 0.0), "size": Vector3(9.0, 0.6, 3.2), "color": Color(0.26, 0.29, 0.36)},
			{"position": Vector3(-11.6, 6.0, 0.0), "size": Vector3(0.4, 6.4, 3.2), "color": Color(0.24, 0.22, 0.26)},
			{"position": Vector3(-2.4, 6.0, 0.0), "size": Vector3(0.4, 6.4, 3.2), "color": Color(0.24, 0.22, 0.26)},
			{"position": Vector3(-7.0, 6.0, -1.6), "size": Vector3(9.0, 6.4, 0.4), "color": Color(0.18, 0.2, 0.26)},
		],
		"conditions": [
			{"type": "time_window", "limit": 5.0, "label": "5.0 秒内完成理疗"},
			{"type": "hit_counter", "count": 20, "limit": 5.0, "label": "假人累计受击 20 次"},
		],
		"reference_solution": [
			{"x": 2, "y": 0, "id": "ragdoll_dummy", "r": 0, "p": {}},
			{"x": 0, "y": 0, "id": "spring_punch", "r": 0, "p": {"delay": 0.0, "interval": 0.3, "impulse": 160.0}},
			{"x": 5, "y": 0, "id": "spring_punch", "r": 2, "p": {"delay": 0.15, "interval": 0.3, "impulse": 160.0}},
		],
	},
]


static func count() -> int:
	return LEVELS.size()


static func get_level(index: int) -> Dictionary:
	if index < 0 or index >= LEVELS.size():
		return {}
	return LEVELS[index]


static func get_level_by_id(level_id: String) -> Dictionary:
	for level in LEVELS:
		if String(level["id"]) == level_id:
			return level
	return {}


static func has_next(index: int) -> bool:
	return index + 1 < LEVELS.size()
