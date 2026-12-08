extends Node
## Headless acceptance suite. Run with:
##   Godot --headless --path <project> --fixed-fps 60 res://tests/test_runner.tscn

var checks: int = 0
var failures: Array = []


func _ready() -> void:
	await get_tree().process_frame
	print("=== technically-approved headless acceptance suite ===")
	_test_registry()
	_test_grid()
	_test_serializer()
	_test_checkers()
	_test_judge()
	_test_level_defs()
	await _test_weld_holds()
	await _test_delivery_smoke()
	await _test_reference_solutions()
	await _test_auto_restart()
	_report()


func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures.append(label)
		print("  FAIL: " + label)


func _report() -> void:
	print("---")
	print("checks=%d failures=%d" % [checks, failures.size()])
	if failures.is_empty():
		print("ALL TESTS PASSED")
		get_tree().quit(0)
	else:
		for failure in failures:
			print("  - " + String(failure))
		get_tree().quit(1)


func _test_registry() -> void:
	check(PartRegistry.ORDER.size() == 7, "registry: exactly 7 starter parts")
	for part_id in PartRegistry.ORDER:
		check(PartRegistry.has_part(part_id), "registry: %s defined" % part_id)
		check(PartRegistry.get_size(part_id).x > 0, "registry: %s has positive size" % part_id)
		var node := PartFactory.create(part_id, {})
		check(node != null, "registry: %s factory builds" % part_id)
		if node != null:
			node.free()
	check(PartRegistry.get_size(&"wood_box", {"long": true}) == Vector2i(2, 1), "registry: plank is 2x1")


func _test_grid() -> void:
	var grid := WorkbenchGrid.new()
	check(grid.width == 7 and grid.height == 5, "grid: 7x5")

	check(grid.place(Vector2i(0, 0), &"wood_box"), "grid: place box")
	check(not grid.place(Vector2i(0, 0), &"wood_box"), "grid: overlap rejected")
	check(not grid.place(Vector2i(6, 4), &"ragdoll_dummy"), "grid: dummy overflow rejected")
	check(grid.place(Vector2i(0, 2), &"ragdoll_dummy"), "grid: dummy 2x3 placed")
	check(grid.get_used_part_ids().size() == 2, "grid: used ids deduped")

	check(grid.place(Vector2i(1, 0), &"wood_box", 0), "grid: adjacent box placed")
	check(grid.place(Vector2i(3, 0), &"wood_box", 1, {"long": true}), "grid: rotated plank placed")
	var cells := grid.footprint_cells(Vector2i(3, 0), &"wood_box", 1, {"long": true})
	check(cells.size() == 2 and cells[1] == Vector2i(3, 1), "grid: rotated plank occupies 1x2")

	var pairs := grid.get_weld_pairs()
	check(pairs.size() >= 1, "grid: weld pairs detected")

	grid.remove_at_cell(Vector2i(1, 3))
	check(grid.anchor_at_cell(Vector2i(0, 2)) == Vector2i(-1, -1), "grid: multi-cell remove clears footprint")

	var exported := grid.export_placements()
	check(exported.size() == 3, "grid: export placements")
	var clone := WorkbenchGrid.new()
	check(clone.import_placements(exported), "grid: import placements")
	check(clone.parts.size() == grid.parts.size(), "grid: import round trip size")


func _test_serializer() -> void:
	var placements := [
		{"x": 2, "y": 1, "id": "ragdoll_dummy", "r": 0, "p": {}},
		{"x": 1, "y": 1, "id": "spring_punch", "r": 3, "p": {"delay": 0.2}},
	]
	var text := BlueprintSerializer.serialize("level_01_clock", placements)
	check(text.length() < 1024, "blueprint: <1KB")
	var parsed := BlueprintSerializer.deserialize(text)
	check(String(parsed.get("level_id", "")) == "level_01_clock", "blueprint: level id round trip")
	var list: Array = parsed.get("placements", [])
	check(list.size() == 2, "blueprint: part count round trip")
	check(int(list[1]["r"]) == 3, "blueprint: rotation round trip")
	check(BlueprintSerializer.deserialize("{not json").is_empty(), "blueprint: malformed rejected")
	check(BlueprintSerializer.deserialize("{\"v\":99,\"parts\":[]}").is_empty(), "blueprint: version rejected")


func _test_checkers() -> void:
	var time_checker := ConditionChecker.from_def({"type": "time_window", "limit": 3.0, "label": "3s"})
	time_checker.update(0.1, 2.0, {})
	check(time_checker.satisfied, "checker: time window inside")
	time_checker.update(0.1, 3.5, {})
	check(not time_checker.satisfied, "checker: time window expired")

	var zone_checker := ConditionChecker.from_def({"type": "zone_trigger", "stay": 0.3, "limit": 3.0, "label": "zone"})
	zone_checker.update(0.2, 0.5, {"zone_inside": true})
	check(not zone_checker.satisfied, "checker: zone needs stay time")
	zone_checker.update(0.2, 0.7, {"zone_inside": true})
	check(zone_checker.satisfied, "checker: zone satisfied after stay")
	zone_checker.update(0.2, 0.9, {"zone_inside": false})
	check(not zone_checker.satisfied, "checker: zone resets when left")

	var hit_checker := ConditionChecker.from_def({"type": "hit_counter", "count": 20, "limit": 5.0, "label": "hits"})
	hit_checker.update(0.1, 1.0, {"hits": 19})
	check(not hit_checker.satisfied, "checker: 19 hits not enough")
	hit_checker.update(0.1, 1.1, {"hits": 20})
	check(hit_checker.satisfied, "checker: 20 hits satisfied")

	var peak_checker := ConditionChecker.from_def({"type": "peak_value", "value": 12.0, "limit": 5.0, "label": "peak"})
	peak_checker.update(0.1, 1.0, {"peak_speed": 11.9})
	check(not peak_checker.satisfied, "checker: peak below threshold")
	peak_checker.update(0.1, 1.2, {"peak_speed": 12.0})
	check(peak_checker.satisfied, "checker: peak at threshold")

	var part_checker := ConditionChecker.from_def({"type": "part_check", "forbidden": ["rocket"], "label": "no rocket"})
	check(part_checker.evaluate_parts([&"wood_box"]), "checker: part whitelist ok")
	check(not part_checker.evaluate_parts([&"wood_box", &"rocket"]), "checker: forbidden part rejected")


func _test_judge() -> void:
	var judge := ComplianceJudge.new()
	judge.setup([
		{"type": "time_window", "limit": 3.0, "label": "time"},
		{"type": "hit_counter", "count": 2, "limit": 3.0, "label": "hits"},
	])
	judge.update(0.1, 1.0, {"hits": 1})
	check(not judge.all_met(), "judge: not met yet")
	judge.update(0.1, 1.1, {"hits": 2})
	check(judge.all_met(), "judge: all conditions met")
	check(judge.status_rows().size() == 2, "judge: status rows")


func _test_level_defs() -> void:
	check(LevelDefinitions.count() >= 2, "levels: two golden levels")
	for level in LevelDefinitions.LEVELS:
		check(not level.is_empty(), "levels: defined")
		check(not level.get("conditions", []).is_empty(), "levels: %s has conditions" % level.get("id", ""))
		var grid := WorkbenchGrid.new()
		for placement in level.get("reference_solution", []):
			var anchor := Vector2i(int(placement.get("x", 0)), int(placement.get("y", 0)))
			var part_id := StringName(String(placement.get("id", "")))
			var rot := int(placement.get("r", 0))
			var params: Dictionary = placement.get("p", {})
			check(grid.place(anchor, part_id, rot, params), "levels: %s reference placement %s" % [level.get("id", ""), part_id])


func _spawn_level(index: int) -> Node:
	GameManager.current_level_index = index
	var level_scene: PackedScene = load("res://src/levels/level.tscn")
	var level := level_scene.instantiate()
	add_child(level)
	return level


func _test_weld_holds() -> void:
	var root := Node3D.new()
	add_child(root)
	var a := LockedRigidBody3D.new()
	a.mass = 10.0
	a.position = Vector3(0.0, 0.0, 0.0)
	var a_shape := BoxShape3D.new()
	a_shape.size = Vector3(0.8, 0.8, 0.5)
	var a_col := CollisionShape3D.new()
	a_col.shape = a_shape
	a.add_child(a_col)
	root.add_child(a)

	var b := LockedRigidBody3D.new()
	b.mass = 10.0
	b.position = Vector3(1.0, 0.0, 0.0)
	var b_shape := BoxShape3D.new()
	b_shape.size = Vector3(0.8, 0.8, 0.5)
	var b_col := CollisionShape3D.new()
	b_col.shape = b_shape
	b.add_child(b_col)
	root.add_child(b)

	var joint := BreakableWeldJoint3D.new()
	root.add_child(joint)
	joint.configure(a, b)
	joint.global_position = Vector3(0.5, 0.0, 0.0)
	await get_tree().physics_frame

	a.apply_central_impulse(Vector3(0.0, 300.0, 0.0))
	for i in 30:
		await get_tree().physics_frame
	var distance := a.global_position.distance_to(b.global_position)
	print("[weld-test] distance=%.2f broken=%s" % [distance, joint.is_broken])
	check(distance < 2.0, "weld: holds two bodies together after impulse")
	check(not joint.is_broken, "weld: does not break at 30 m/s impulse")
	root.queue_free()
	await get_tree().process_frame


func _test_delivery_smoke() -> void:
	var level := _spawn_level(0)
	await get_tree().process_frame
	await get_tree().physics_frame
	level.debug_apply_placements([
		{"x": 2, "y": 1, "id": "ragdoll_dummy", "r": 0, "p": {}},
		{"x": 1, "y": 1, "id": "spring_punch", "r": 0, "p": {"delay": 0.0}},
	])
	level.debug_deliver()
	await get_tree().physics_frame
	check(level.get_dummy() != null, "delivery: dummy instantiated")
	check(level.contraption_root != null, "delivery: contraption root exists")
	var children: int = level.contraption_root.get_child_count()
	check(children >= 3, "delivery: bodies + weld joints created (%d)" % children)
	level.get_judge().update(0.1, 0.1, {"hits": 0, "zone_inside": false})
	check(level.get_judge() != null, "delivery: judge wired")
	level.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


func _test_auto_restart() -> void:
	# 只有假人、没有任何发力件：交付后假人躺平，应自动回到建造阶段且蓝图保留。
	var level := _spawn_level(1)
	await get_tree().process_frame
	await get_tree().physics_frame
	level.debug_apply_placements([
		{"x": 2, "y": 0, "id": "ragdoll_dummy", "r": 0, "p": {}},
	])
	level.debug_deliver()
	var frames := 0
	while frames < 360 and GameManager.phase != GameState.Phase.BUILD:
		await get_tree().physics_frame
		frames += 1
	print("[auto-restart] frames=%d phase=%d" % [frames, GameManager.phase])
	check(GameManager.phase == GameState.Phase.BUILD, "auto-restart: back to build after dummy settles")
	check(level.get_dummy() == null, "auto-restart: contraption cleared")
	check(level.get_workbench().grid.parts.size() == 1, "auto-restart: blueprint kept")
	level.queue_free()
	GameManager.reset_run()
	await get_tree().process_frame
	await get_tree().process_frame


func _test_reference_solutions() -> void:
	for level_index in LevelDefinitions.count():
		var level_def := LevelDefinitions.get_level(level_index)
		var level := _spawn_level(level_index)
		await get_tree().process_frame
		await get_tree().physics_frame

		level.debug_apply_placements(level_def.get("reference_solution", []))
		level.debug_deliver()

		var frames := 0
		while not level.is_finished() and frames < 600:
			await get_tree().physics_frame
			frames += 1
			if frames % 60 == 0:
				var torso_pos := Vector3.ZERO
				var hit_total := 0
				var live_dummy: RagdollDummy = level.get_dummy()
				if live_dummy != null and live_dummy.get_torso() != null:
					torso_pos = live_dummy.get_torso().global_position
					for body in live_dummy.get_core_bodies():
						hit_total += body.hit_count
				print("    t=%.2f torso=%s hits=%d" % [float(frames) / 60.0, torso_pos, hit_total])

		if level_index == 0 and level.get_dummy() != null:
			check(not level.get_dummy().intact, "reference: dummy breaks apart at the clock tower")
		var result: Dictionary = GameManager.last_result
		var elapsed := float(result.get("elapsed", -1.0))
		print("[level %d] frames=%d finished=%s passed=%s elapsed=%.2f" % [
			level_index, frames, level.is_finished(), bool(result.get("passed", false)), elapsed
		])
		if level.get_judge() != null:
			for row in level.get_judge().status_rows():
				print("    %s %s" % ["OK" if row["ok"] else "--", row["label"]])
		check(level.is_finished(), "reference: level %d finishes" % level_index)
		check(bool(result.get("passed", false)), "reference: level %d approved" % level_index)

		level.queue_free()
		GameManager.reset_run()
		await get_tree().process_frame
		await get_tree().process_frame
