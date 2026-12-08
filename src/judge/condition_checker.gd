class_name ConditionChecker
extends Node
## Atomic literal compliance condition evaluator.
## Supports the 5 MVP rule types: ZoneTrigger, PeakValueCheck, HitCounter, PartCheck, TimeWindow.

enum RuleType {
	ZONE_TRIGGER,
	PEAK_VALUE_CHECK,
	HIT_COUNTER,
	PART_CHECK,
	TIME_WINDOW
}

@export var rule_type: RuleType = RuleType.ZONE_TRIGGER
@export var requirement_label: String = "9:00 前打卡签到 (<= 3.0s)"
@export var target_tag: StringName = &"dummy_core"
@export var threshold_value: float = 1.0
@export var time_limit_sec: float = 3.0
@export var forbidden_part_ids: Array[StringName] = []

var is_satisfied: bool = false
var _zone_stay_timer: float = 0.0
var _target_in_zone: bool = false


func reset_check() -> void:
	is_satisfied = false
	_zone_stay_timer = 0.0
	_target_in_zone = false


func evaluate_part_list(used_part_ids: Array[StringName]) -> bool:
	if rule_type != RuleType.PART_CHECK:
		return is_satisfied
	for forbidden in forbidden_part_ids:
		if used_part_ids.has(forbidden):
			is_satisfied = false
			return false
	is_satisfied = true
	return true


func evaluate_body_metrics(body: LockedRigidBody3D, elapsed_time: float) -> bool:
	if elapsed_time > time_limit_sec and time_limit_sec > 0.0:
		return is_satisfied

	match rule_type:
		RuleType.PEAK_VALUE_CHECK:
			if body.peak_linear_speed >= threshold_value:
				is_satisfied = true
		RuleType.HIT_COUNTER:
			if float(body.hit_count) >= threshold_value:
				is_satisfied = true
		RuleType.TIME_WINDOW:
			is_satisfied = elapsed_time <= time_limit_sec

	return is_satisfied


func notify_zone_state(in_zone: bool, delta: float, elapsed_time: float) -> bool:
	if rule_type != RuleType.ZONE_TRIGGER:
		return is_satisfied
	if time_limit_sec > 0.0 and elapsed_time > time_limit_sec:
		return is_satisfied

	_target_in_zone = in_zone
	if _target_in_zone:
		_zone_stay_timer += delta
		if _zone_stay_timer >= threshold_value:
			is_satisfied = true
	else:
		_zone_stay_timer = 0.0
	return is_satisfied
