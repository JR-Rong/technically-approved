# 《甲方说这很合理》(Technically Approved) 设计与技术文档索引

本目录完整收录了项目的立项策划初稿、MVP 全案技术决策汇总与五大专题论证文档。

## 📌 阅读与开发参考优先级（Single Source of Truth）

1. **[`01_mvp_master_plan.md`](01_mvp_master_plan.md)（最高优先级 / 现行研发标准）**
   - 汇总了全部已拍板的 MVP 工程与策划决策（Godot 4.x + Jolt 3D 锁轴物理、7×5 邻格自动焊接工作台、全零件独立刚体 + 可断裂关节、7 大首发零件、5 大原子判定器、2 个首发黄金关卡及 4 周排期）。
   - **注意**：当早期初稿或议题草案与本文件存在差异时（例如早期初稿曾探讨过纯 2D Box2D 物理，后在议题 01 正式拍板为 **3D 刚体锁轴 + Godot-Jolt**），一律以 `01_mvp_master_plan.md` 为准。

2. **[`02_mvp_vertical_slice.md`](02_mvp_vertical_slice.md)（垂直切片实现说明）**
   - 记录 2026-12 MVP 垂直切片的实现范围、目录职责、操作方式、Headless 验收命令、两关参考解与已知限制。

3. **[`00_project_pitch.md`](00_project_pitch.md)（立项愿景与长线规划）**
   - 记录游戏核心卖点、职场聊天接单氛围、单人开发减负策略、与《祖宗别抖！》跨项目资产复用规划，以及 EA/正式版阶段的功能储备（如“乙方暴走模式”、Steam 创意工坊、15~20 种完整荒诞零件池）。

4. **[`topics/`](topics/)（五大 MVP 专题论证档案）**
   - `topic_01_tech_stack_and_2_5d_physics.md`：引擎选型与 2.5D 物理桥接方案对比
   - `topic_02_grid_and_breakable_joints.md`：网格拼接数据结构与连接断裂规则
   - `topic_03_starter_parts_and_matrix.md`：极简首发零件库裁剪与交互矩阵探讨
   - `topic_04_malicious_compliance_judge.md`：恶意合规“裁判系统”原子判定器架构
   - `topic_05_golden_test_levels.md`：黄金测试关卡白模设计与候选方案
