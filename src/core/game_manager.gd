class_name GameState
extends Node
## Autoload singleton: session state, phase machine, level routing.

signal phase_changed(phase: int)
signal run_started()
signal run_finished(result: Dictionary)

enum Phase { BUILD, SIMULATE, VERDICT }

const LEVEL_SCENE := "res://src/levels/level.tscn"
const MENU_SCENE := "res://src/ui/main_menu.tscn"

var phase: int = Phase.BUILD
var elapsed_sim_time: float = 0.0
var current_level_index: int = 0
var last_result: Dictionary = {}


func set_phase(next_phase: int) -> void:
	if phase == next_phase:
		return
	phase = next_phase
	phase_changed.emit(phase)


func begin_simulation() -> void:
	elapsed_sim_time = 0.0
	last_result = {}
	set_phase(Phase.SIMULATE)
	run_started.emit()


func finish_run(result: Dictionary) -> void:
	last_result = result
	set_phase(Phase.VERDICT)
	run_finished.emit(result)


func reset_run() -> void:
	elapsed_sim_time = 0.0
	last_result = {}
	set_phase(Phase.BUILD)


func start_level(index: int) -> void:
	current_level_index = maxi(0, index)
	reset_run()
	get_tree().change_scene_to_file(LEVEL_SCENE)


func next_level() -> void:
	start_level(current_level_index + 1)


func back_to_menu() -> void:
	reset_run()
	get_tree().change_scene_to_file(MENU_SCENE)
