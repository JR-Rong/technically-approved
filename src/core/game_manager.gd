extends Node
## Global state machine managing Build -> Simulate (Watch) -> Verdict loop.

enum Phase {
	WORKBENCH_BUILD,
	SIMULATING,
	VERDICT
}

signal phase_changed(new_phase: Phase)
signal simulation_tick(elapsed_time: float)

var current_phase: Phase = Phase.WORKBENCH_BUILD
var elapsed_sim_time: float = 0.0


func _process(delta: float) -> void:
	if current_phase == Phase.SIMULATING:
		elapsed_sim_time += delta
		simulation_tick.emit(elapsed_sim_time)


func start_simulation() -> void:
	elapsed_sim_time = 0.0
	_set_phase(Phase.SIMULATING)


func stop_and_return_to_build() -> void:
	elapsed_sim_time = 0.0
	_set_phase(Phase.WORKBENCH_BUILD)


func trigger_verdict() -> void:
	if current_phase == Phase.SIMULATING:
		_set_phase(Phase.VERDICT)


func _set_phase(next_phase: Phase) -> void:
	if current_phase == next_phase:
		return
	current_phase = next_phase
	phase_changed.emit(current_phase)
