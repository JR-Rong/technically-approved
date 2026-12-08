# Technically Approved: The Client Is Always Right
### 《甲方说这很合理》

> *"The rig exploded and the dummy lost three limbs, but its head touched the punch clock within 3 seconds. Approved!"*

一款死抠字面指标的 **2.5D 恶意合规（Malicious Compliance）物理造物沙盒**。在 7×5 的网格工作台上用离谱零件手搓奇葩装置，不管过程多惨烈，只要卡住触发器就算完美交付。

---

## 🛠 Tech Stack & Architecture
- **Engine**: Godot 4.3+ / 4.4+ (Forward Plus, MIT License)
- **Physics Backend**: 3D Locked-Axis (2.5D) powered by **Jolt Physics / Godot-Jolt**
  - All moving parts inherit `LockedRigidBody3D` (`RigidBody3D` locking `Linear Z` and `Angular X/Y`)
  - Adjacent parts connect via `BreakableWeldJoint3D` (`Generic6DOFJoint3D` snapping when impact impulse / relative velocity exceeds threshold)
- **Camera**: Low-FOV Perspective (`30°` FOV, slight top-down angle to showcase Low-Poly 3D thickness while keeping 2D planar controls)
- **Workbench & Blueprint**: `7×5` grid (`1m × 1m` per cell), neighbor auto-weld, lightweight `< 1KB` JSON blueprint serialization
- **Cross-Project Asset Reuse**: Low-Poly `.glb` models, sound effects, and physics presets shared bidirectionally with *《祖宗别抖！》*

---

## 📚 Design Documentation (`docs/`)
完整策划与技术决策文档已归档在 `docs/` 目录（可直接作为 Cursor / Claude Code / Gemini CLI 的本地上下文参考）：
- [`docs/README.md`](docs/README.md) — 文档索引与 AI 辅助开发上下文指引
- [`docs/01_mvp_master_plan.md`](docs/01_mvp_master_plan.md) — **【最高优先级】MVP 全案决策汇总与 4 周研发执行计划**
- [`docs/00_project_pitch.md`](docs/00_project_pitch.md) — 立项策划初稿（核心玩法循环、单人减负策略、长线创意工坊规划）
- [`docs/topics/`](docs/topics/) — MVP 五大核心议题（01~05）前期方案对比与拍板归档：
  - `topic_01_tech_stack_and_2_5d_physics.md`（引擎选型与 2.5D 物理锁轴方案）
  - `topic_02_grid_and_breakable_joints.md`（7×5 网格拼接与连接断裂规则）
  - `topic_03_starter_parts_and_matrix.md`（7 大极简首发零件库与蓝图体系）
  - `topic_04_malicious_compliance_judge.md`（5 大原子级恶意合规裁判系统）
  - `topic_05_golden_test_levels.md`（黄金测试关卡白模设计）

---

## 🚀 Quick Start
1. **Initialize Git & Git LFS** (recommended before adding `.glb` / `.wav` assets):
   ```bash
   git init
   git lfs install
   ```
2. **Open in Godot 4.3+**:
   - Import `project.godot` and press **F5** to run the `test_bay.tscn` whitebox scene (press `SPACE` to test 2.5D locked-axis impulse).
3. **Activate Jolt Physics**:
   - **Godot 4.4+**: Go to `Project -> Project Settings -> General -> Physics -> 3D` (enable *Advanced Settings*) and set `Physics Engine` to `Jolt Physics`.
   - **Godot 4.3**: Open `AssetLib`, search and install **Godot Jolt**, restart the editor, and switch `Physics -> 3D -> Physics Engine` to `Jolt Physics`.

---

## 🎯 MVP 4-Week Sprint Checklist
- [ ] **Week 1: 技术底座与布娃娃物理**
  - [x] 初始化 Godot 4 工程骨架与 2.5D 锁轴刚体基类 (`LockedRigidBody3D`)
  - [x] 搭建白模测试棚 (`test_bay.tscn`) 与低 FOV (`30°`) 透视相机
  - [ ] 完成 3D Ragdoll 测试假人组装与可断裂关节参数调优
- [ ] **Week 2: 7×5 工作台与蓝图数据层**
  - [ ] 7×5 网格放置/拖拽/删除 UI 交互
  - [ ] 邻格自动吸附焊接逻辑与装配树生成
  - [ ] JSON 蓝图序列化/反序列化读写接入 UI
- [ ] **Week 3: 7 大首发零件与物理断裂**
  - [ ] 实装 7 大零件：木箱/木板、自由轮、独立电机、延时窜天猴 (0~3s)、弹簧拳套、尖叫鸡/西瓜、测试假人
  - [ ] “交付看戏”模式切换：工作台网格数据一键实例化为带断裂阈值的物理刚体
- [ ] **Week 4: 恶意合规裁判系统与黄金双关**
  - [ ] 5 大原子判定器联调：`ZoneTrigger` / `PeakValueCheck` / `HitCounter` / `PartCheck` / `TimeWindow`
  - [ ] 血红【勉强合规】盖章验收单结算 UI
  - [ ] 跑通关卡 1《早八生死时速》与关卡 2《纯手工深层 SPA》

## 📂 Directory Structure
```text
res://
├── addons/             # Godot-Jolt 及第三方扩展插件
├── assets/             # Low-Poly 模型(.glb)、音效(.wav/.ogg)、材质
├── docs/               # 立项策划案、MVP 全案技术决策与五大专题文档
├── src/
│   ├── core/           # 全局状态机、2.5D 锁轴刚体基类、可断裂焊接关节、JSON 蓝图读写
│   ├── workbench/      # 7x5 网格吸附与建造数据层
│   ├── parts/          # 7 大首发零件数据定义与实体脚本
│   ├── ragdoll/        # 测试假人(Ragdoll)肢体管理与断肢逻辑
│   ├── judge/          # 5 大原子级验收判定器与结算裁判管理器
│   └── levels/         # 测试棚白模主场景与关卡配置
└── project.godot
```
