class_name ConditionChecker
extends RefCounted
## One atomic literal-compliance rule: ZoneTrigger / PeakValueCheck / HitCounter /
## PartCheck / TimeWindow. Pure logic so it can be unit-tested headlessly.

enum RuleType { ZONE_TRIGGER, PEAK_VALUE, HIT_COUNTER, PART_CHECK, TIME_WINDOW }

var rule_type: int = RuleType.ZONE_TRIGGER
var label: String = ""
var threshold: float = 0.0
var stay_required: float = 0.0
var time_limit: float = 0.0
var forbidden_parts: Array = []

var satisfied: bool = false
var expired: bool = false

var _inside: bool = false
var _zone_time: float = 0.0


static func from_def(cond: Dictionary) -> ConditionChecker:
	var checker := ConditionChecker.new()
	checker.label = String(cond.get("label", ""))
	checker.threshold = float(cond.get("value", cond.get("count", 0.0)))
	checker.stay_required = float(cond.get("stay", 0.0))
	checker.time_limit = float(cond.get("limit", 0.0))
	checker.forbidden_parts = cond.get("forbidden", [])

	match String(cond.get("type", "zone_trigger")):
		"zone_trigger":
			checker.rule_type = RuleType.ZONE_TRIGGER
		"peak_value":
			checker.rule_type = RuleType.PEAK_VALUE
		"hit_counter":
			checker.rule_type = RuleType.HIT_COUNTER
		"part_check":
			checker.rule_type = RuleType.PART_CHECK
		"time_window":
			checker.rule_type = RuleType.TIME_WINDOW
		_:
			checker.rule_type = RuleType.ZONE_TRIGGER
	return checker


func reset() -> void:
	satisfied = false
	expired = false
	_inside = false
	_zone_time = 0.0


func update(delta: float, elapsed: float, metrics: Dictionary) -> void:
	if rule_type == RuleType.PART_CHECK:
		return

	if time_limit > 0.0 and elapsed > time_limit:
		expired = true

	match rule_type:
		RuleType.TIME_WINDOW:
			satisfied = time_limit <= 0.0 or elapsed <= time_limit
		RuleType.ZONE_TRIGGER:
			var inside := bool(metrics.get("zone_inside", false))
			if inside:
				_zone_time += delta
			else:
				_zone_time = 0.0
			if stay_required <= 0.0:
				satisfied = inside and not expired
			else:
				satisfied = _zone_time >= stay_required and not expired
		RuleType.HIT_COUNTER:
			satisfied = float(metrics.get("hits", 0)) >= threshold and not expired
		RuleType.PEAK_VALUE:
			satisfied = float(metrics.get("peak_speed", 0.0)) >= threshold and not expired


func evaluate_parts(used_part_ids: Array) -> bool:
	if rule_type != RuleType.PART_CHECK:
		return satisfied
	satisfied = true
	for part_id in used_part_ids:
		for forbidden in forbidden_parts:
			if String(part_id) == String(forbidden) or StringName(part_id) == StringName(forbidden):
				satisfied = false
				return false
	return satisfied


func status_text() -> String:
	return ("[OK] " if satisfied else "[  ] ") + label
