class_name LevelDefinitions
extends RefCounted
## Authoritative level data for the vertical slice. Geometry is whitebox on purpose.

const LEVELS := [
	{
		"id": "level_01_clock",
		"index": 0,
		"title": "关卡 1 · 早八生死时速",
		"client": "甲方 · 王总",
		"brief": "9:00 前必须打卡签到！迟到一次扣全勤，今天可是发薪日。",
		"requirement": "3 秒内，让测试假人的头或躯干进入对面楼的打卡机感应区。",
		"time_limit": 3.0,
		"fail_after": 5.0,
		"payment": 4800,
		"comment": "虽然假人只剩半截身子飞进了打卡机，但考勤系统确实显示 08:59:59 签到成功。尾款结你了！",
		"camera": {"position": Vector3(-0.5, 5.2, 20.0), "pitch": -7.0},
		"platform": {"x0": -9.0, "x1": -1.0, "top": 3.0, "depth": 3.0},
		"workbench": {"origin": Vector3(-9.0, 3.0, 0.0)},
		"goal": {"position": Vector3(0.5, 1.7, 0.0), "size": Vector3(2.6, 4.0, 1.4), "label": "打卡机"},
		"conditions": [
			{"type": "time_window", "limit": 3.0, "label": "3.0 秒内完成验收"},
			{"type": "zone_trigger", "stay": 0.05, "limit": 3.0, "label": "头 / 躯干进入打卡区"},
		],
		"reference_solution": [
			{"x": 2, "y": 0, "id": "ragdoll_dummy", "r": 0, "p": {}},
			{"x": 1, "y": 1, "id": "spring_punch", "r": 0, "p": {"delay": 0.0, "interval": 0.0, "impulse": 500.0}},
		],
	},
	{
		"id": "level_02_spa",
		"index": 1,
		"title": "关卡 2 · 纯手工深层 SPA",
		"client": "甲方 · 李太",
		"brief": "5 秒内享受至少 20 次深层高频背部叩击理疗，必须纯手工手法！",
		"requirement": "5 秒内，测试假人躯干累计受击 20 次。",
		"time_limit": 5.0,
		"fail_after": 7.0,
		"payment": 6600,
		"comment": "车架当场解体，但推拿次数超额完成。甲方表示脊柱很刺激，勉强合规！",
		"camera": {"position": Vector3(-2.0, 5.0, 18.0), "pitch": -5.0},
		"platform": {"x0": -9.0, "x1": -1.0, "top": 3.0, "depth": 3.0},
		"workbench": {"origin": Vector3(-9.0, 3.0, 0.0)},
		"goal": {},
		"conditions": [
			{"type": "time_window", "limit": 5.0, "label": "5.0 秒内完成理疗"},
			{"type": "hit_counter", "count": 20, "limit": 5.0, "label": "假人累计受击 20 次"},
		],
		"reference_solution": [
			{"x": 2, "y": 0, "id": "ragdoll_dummy", "r": 0, "p": {}},
			{"x": 0, "y": 0, "id": "spring_punch", "r": 0, "p": {"delay": 0.0, "interval": 0.3, "impulse": 120.0}},
			{"x": 5, "y": 0, "id": "spring_punch", "r": 2, "p": {"delay": 0.15, "interval": 0.3, "impulse": 120.0}},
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
