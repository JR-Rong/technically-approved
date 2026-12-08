class_name ComplianceJudge
extends RefCounted
## Aggregates atomic checkers and decides whether the client is (grudgingly) satisfied.

var checkers: Array[ConditionChecker] = []
var approved: bool = false


func setup(conditions: Array) -> void:
	checkers.clear()
	approved = false
	for cond in conditions:
		checkers.append(ConditionChecker.from_def(cond))


func reset() -> void:
	approved = false
	for checker in checkers:
		checker.reset()


func evaluate_parts(used_part_ids: Array) -> void:
	for checker in checkers:
		checker.evaluate_parts(used_part_ids)


func update(delta: float, elapsed: float, metrics: Dictionary) -> void:
	for checker in checkers:
		checker.update(delta, elapsed, metrics)


func all_met() -> bool:
	if checkers.is_empty():
		return false
	for checker in checkers:
		if not checker.satisfied:
			return false
	return true


func status_rows() -> Array:
	var rows: Array = []
	for checker in checkers:
		rows.append({"label": checker.label, "ok": checker.satisfied})
	return rows
