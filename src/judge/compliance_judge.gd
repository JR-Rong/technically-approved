class_name ComplianceJudge
extends Node
## Evaluates all atomic ConditionCheckers in a level and issues the [勉强合规] stamp verdict.

signal level_approved(elapsed_sec: float, sarcastic_comment: String)

@export var checkers: Array[ConditionChecker] = []
@export var sarcastic_comments: PackedStringArray = [
	"虽然测试员只剩半截身子飞进了打卡机，但考勤系统确实显示 08:59:59 签到成功。尾款结你了！",
	"车架当场解体，但推拿次数超额完成。甲方表示脊柱很刺激，勉强合规！"
]

var approved: bool = false


func are_all_conditions_met() -> bool:
	if checkers.is_empty():
		return false
	for checker in checkers:
		if not checker.is_satisfied:
			return false
	return true


func check_and_finalize(elapsed_sec: float) -> void:
	if approved:
		return
	if are_all_conditions_met():
		approved = true
		var comment := sarcastic_comments[randi() % sarcastic_comments.size()] if not sarcastic_comments.is_empty() else "勉强合规！"
		GameManager.trigger_verdict()
		level_approved.emit(elapsed_sec, comment)
