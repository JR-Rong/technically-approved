# 垂直切片实现说明（MVP / 工单 GD-00041）

> 本文记录 2026-12 交付的 MVP 可玩垂直切片：实现范围、架构职责、运行与验收方式、已知限制与下一步。
> 设计决策的最终权威仍是 [01_mvp_master_plan.md](01_mvp_master_plan.md)。

## 1. 交付范围

| 模块 | 实现 |
| --- | --- |
| 工作台 | 7×5 网格（1m 格），多格占用（2×1 木板、2×3 假人），邻格自动焊接图 |
| 交互 | 鼠标点击放置 / 右键删除 / R 旋转 / L 切换 / C 清空 / Space 交付 / H 隐藏 HUD |
| 零件 | 木箱/木板、自由轮、电机、窜天猴（0~3s 延时）、弹簧拳套（延时+连击+冲量参数）、尖叫鸡/西瓜、Ragdoll 假人 |
| 物理 | 全部 `LockedRigidBody3D` 锁轴；`Generic6DOFJoint3D` 焊接；加速度/位移阈值断裂；假人四肢可断 |
| 判定 | ZoneTrigger、PeakValueCheck、HitCounter、PartCheck、TimeWindow 全部接入；受击只统计假人真实碰撞（头/躯干/四肢），不含拳套挥击 |
| 躺平保护 | 假人静止 1.2s 仍不达标 → 自动回到建造阶段并保留蓝图，避免干等超时 |
| 结算 | 验收单：逐条打勾、血红【勉强合规】印章、讽刺评语、尾款、重试/下一关/菜单 |
| 关卡 | 关卡 1《早八生死时速》、关卡 2《纯手工深层 SPA》，均含参考解 |
| 蓝图 | 版本化 JSON，<1KB，本地存档/读档 |
| 验收 | Headless 套件 78 断言全绿（含两关参考解物理通关 + 躺平重开） |

## 2. 目录与职责

```text
src/core/game_manager.gd            # autoload GameManager（GameState 单例）：阶段机 BUILD/SIMULATE/VERDICT、关卡路由
src/core/locked_rigid_body_3d.gd    # 2.5D 锁轴刚体基类：锁 Z 位移/XY 旋转，统计峰值速度、高度、碰撞次数
src/core/breakable_weld_joint_3d.gd # 邻格硬焊：全轴锁定；加速度/位移超阈值解体
src/core/blueprint_serializer.gd    # 蓝图 JSON：版本校验、字段清洗、文件读写
src/workbench/workbench_grid.gd     # 纯数据层：占格、旋转、邻接对、导入导出
src/workbench/workbench_view.gd     # 建造可视化：背板、网格线、冻结预览、悬停高亮
src/parts/part_registry.gd          # 7 大零件定义（名称/尺寸/质量/颜色/提示）
src/parts/part_base.gd              # 零件基类：材质、网格、碰撞体、交付钩子
src/parts/*.gd                      # 各零件行为
src/parts/part_factory.gd           # 按 id 构造实体
src/ragdoll/ragdoll_dummy.gd        # 头/躯干/双臂/双腿；可断肢关节；核心部位分组
src/ragdoll/ragdoll_joint.gd        # 肢体关节：限位摆动 + 冲击断裂
src/judge/condition_checker.gd      # 原子判定器（纯逻辑）
src/judge/compliance_judge.gd       # 聚合判定
src/levels/level_definitions.gd     # 两关配置 + 参考解
src/levels/level.gd                 # 关卡场景：白模、相机、工作台、交付、物理判定循环
src/ui/hud.gd                       # HUD + 验收单
src/ui/ui_theme.gd                  # 统一主题与中文字体（SystemFont 兜底）
src/ui/main_menu.gd                 # 主菜单
tests/test_runner.gd                # Headless 验收套件
tools/capture_screenshots.gd        # 截图自检
```

## 3. 玩法流程

1. 选关 → HUD 展示甲方需求与硬指标。
2. 在 7×5 网格放置零件；预览为冻结刚体，不参与物理。
3. 按 Space 交付：
   - 网格数据实例化为真实刚体（按占格中心定位、按旋转绕 Z 轴旋转）；
   - 邻格生成 `BreakableWeldJoint3D`；
   - 判定期开始（TimeWindow 从 0 计时）。
4. 物理自动演出；判定器实时更新（区域停留、受击次数、峰值速度、零件黑白名单、时间窗）。
5. 全部条件满足 → 验收单通过；超过 `fail_after` → 驳回。

## 4. 关卡与参考解

### 关卡 1《早八生死时速》
- 需求：3 秒内让假人头/躯干进入打卡机感应区。
- 参考解：假人 (2,0) + 弹簧拳套 (1,1)（冲量 500，朝右）。
- Headless 实测通关：**0.53s**。

### 关卡 2《纯手工深层 SPA》
- 需求：5 秒内假人累计受击 20 次（仅统计真实碰撞，不含拳套挥击）。
- 参考解：假人 (2,0) + 左右各一台弹簧拳套 (0,0)/(5,0) 相对夹击（0.3s 间隔、120 冲量、相位错开 0.15s）。
- Headless 实测通关：**0.77s**（夹击瞬间产生大量真实接触，属于"暴力达标"式恶意合规）。
- 若假人躺平不再产生接触，1.2s 后自动重开本关并保留蓝图。

> 参考解同时作为回归测试用例；物理参数（冲量、质量、阈值）调整后必须重跑 `tests/test_runner.tscn`。

## 5. 验收方式

```bash
GODOT="/path/to/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --path . --fixed-fps 60 res://tests/test_runner.tscn
```

覆盖：
- 零件注册表（7 件、尺寸、工厂可构造）；
- 网格占用/边界/旋转/多格删除/焊接对/导入导出；
- 蓝图序列化（<1KB、往返、非法 JSON、版本拒绝）；
- 5 类判定器边界与聚合裁判；
- 两关参考解可放置；
- 交付实例化（假人、刚体、焊接关节）；
- 两关参考解完整物理通关。

当前结果：`checks=78 failures=0 / ALL TESTS PASSED`。

## 6. 已知限制

1. **视觉为程序化白模**：暂无 `.glb` 模型、贴图；音效钩子已就绪（放入 `assets/audio` 即响）。
   - 假人崩坏现按**接触冲量 + 撞击目标**判定：飞行/落地保持完整，撞上打卡塔时断肢，仍有误判空间待调。
2. **放置为点击落格**，没有拖拽/吸附预览的连续手感；旋转以 90° 步进。
3. **2.5D 锁轴**依赖 `axis_lock_* + Jolt`；侧向（Z）不应有外力，后续若加入斜视角演出需复核。
4. **蓝图存档在 `user://`**，未做剪贴板分享/云同步。
5. **Headless 验收不覆盖渲染与 UI 布局**；截图脚本为人工自检辅助，需图形环境。
6. 冲刺计划中第 4 周的"Top 3 蓝图展台 / 创意工坊"未纳入本切片。

## 7. 下一步

- 引入 Low-Poly 模型与音效；补齐印章音效与碎裂粒子。
- 拖拽放置 + 幽灵预览贴格；手机/手柄输入适配。
- 关卡 3~5 与多解法兼容性测试。
- 导出试玩包、录制开发日志。
