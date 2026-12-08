class_name PartData
extends Resource
## Metadata resource defining each of the 7 MVP starter parts.

enum PartType {
	WOOD_BOX,          # 1. 标准木箱/木板 (1x1 / 2x1 承重连接骨架)
	FREE_WHEEL,        # 2. 自由轮 (无动力自由旋转轮)
	MOTOR,             # 3. 独立电机/马达 (恒定旋转扭矩)
	FIREWORK_ROCKET,   # 4. 窜天猴火箭 (0~3s 延时点火推力)
	SPRING_PUNCH,      # 5. 弹簧拳套/弹簧板 (瞬时定向冲量)
	SCREAMING_PROP,    # 6. 尖叫鸡/西瓜 (受压惨叫或碎裂缓冲)
	RAGDOLL_DUMMY      # 7. 测试假人 (核心受测目标)
}

@export var part_id: StringName = &"wood_box"
@export var display_name: String = "标准木箱"
@export var part_type: PartType = PartType.WOOD_BOX
@export var grid_size: Vector2i = Vector2i(1, 1)
@export var mass_kg: float = 5.0
@export var break_threshold: float = 14.0
@export var supports_delay_slider: bool = false
@export_range(0.0, 3.0, 0.1) var default_delay_sec: float = 0.0
@export var entity_scene: PackedScene
