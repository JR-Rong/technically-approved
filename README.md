# Technically Approved: The Client Is Always Right
### 《甲方说这很合理》

> *"The rig exploded and the dummy lost three limbs, but its head touched the punch clock within 3 seconds. Approved!"*

一款死抠字面指标的 **2.5D 恶意合规（Malicious Compliance）物理造物沙盒**。在 7×5 的网格工作台上用离谱零件手搓奇葩装置，不管过程多惨烈，只要卡住触发器就算完美交付。

---

## ✅ 当前状态：MVP 可玩垂直切片（工单 GD-00041）

从白模脚手架推进到**可完整通关的垂直切片**：

- **7×5 建造工作台**：零件面板、点击放置、`R` 旋转、右键删除、`L` 切换木板/西瓜、清空、交付。
- **7 大首发零件**：木箱/木板（1×1 / 2×1）、自由轮、独立电机、0~3s 延时窜天猴、弹簧拳套（可连击）、尖叫鸡/西瓜、2×3 Ragdoll 测试假人（断肢仍可过关）。
- **交付即看戏**：网格数据一键实例化为刚体，邻格自动生成 `Generic6DOFJoint3D` 硬焊接，冲量超标自动解体。
- **躺平保护**：假人静止仍凑不满指标时自动重开本关（保留蓝图），不用干等超时。
- **大场景与演出**：关卡 1 为高空写字楼到对街打卡塔（相机跟随 + 撞击震屏），夜空城市、窗灯、雾与辉光；关卡 2 为带顶棚的 SPA 理疗房。
- **朝向反馈**：悬停即显示旋转箭头，HUD 同步「朝向 ↑/→/↓/← (角度)」，按 R 有脉冲动画。
- **恰到好处的崩坏**：假人由 6 段刚体 + 可断肢关节组成，平时整只飞行，**撞上打卡塔的瞬间**才按接触冲量断头断肢；焊接件同样只在撞目标/极限冲击时散开，并显示铆钉。
- **音效钩子**：`assets/audio/{punch,hit,break,stamp,rocket,rotate,place,deliver}.ogg|wav|mp3` 放入即响。
- **5 大原子判定器**：`ZoneTrigger` / `PeakValueCheck` / `HitCounter` / `PartCheck` / `TimeWindow` 全部接入裁判与结算。
- **验收单结算**：血红【勉强合规】公章、逐条打勾、甲方讽刺评语、尾款金额、重试/下一关/返回菜单。
- **2 个黄金关卡**：《早八生死时速》《纯手工深层 SPA》，均带一条可通关的恶意解法参考。
- **蓝图 JSON 存档/读档**（<1KB），支持 `user://` 本地存档。
- **Headless 自动化验收**：80 项断言（数据层 + 判定器 + 焊接保持 + 场景实例化 + 物理通关 + 躺平重开）全绿。

> 垂直切片细节、目录职责与测试方式见 [docs/02_mvp_vertical_slice.md](docs/02_mvp_vertical_slice.md)。

---

## 🎮 操作

| 输入 | 行为 |
| --- | --- |
| `1` ~ `7` | 选择零件 |
| 鼠标左键 | 在网格上放置 |
| 鼠标右键 | 删除悬停格零件 |
| `R` | 旋转 90° |
| `L` | 木箱 ↔ 木板 / 尖叫鸡 ↔ 西瓜 |
| `Space` | 交付，进入自动物理演出 |
| `C` | 清空工作台 |
| `H` | 隐藏/显示 HUD（方便观察高排格子） |
| `Esc` | 返回主菜单 |

---

## 🛠 Tech Stack & Architecture

- **Engine**: Godot 4.4.1（Forward+，MIT License，内置 Jolt Physics）
- **Physics**: 3D 锁轴 2.5D —— 所有运动件继承 `LockedRigidBody3D`（锁定 `Linear Z` / `Angular X/Y`），邻格用 `BreakableWeldJoint3D` 硬焊并在冲击超标时断裂。
- **Camera**: 低 FOV（30°）小角度俯视透视相机，保留 2D 平面操作同时展示 Low-Poly 体块。
- **Workbench**: 7×5 网格（1m 单格，支持 2×1 / 2×3 多格占用）+ 邻格自动焊接图。
- **Part pipeline**: 纯代码构建（无导入美术依赖），`PartRegistry`（数据）→ `PartFactory`（实体）→ `PartBase` 子类（行为）。
- **Judge**: `ConditionChecker`（原子规则，纯逻辑可单测）→ `ComplianceJudge`（聚合）→ 关卡结算。
- **Blueprint**: `{"v":1,"lvl":"...","parts":[...]}`，<1KB JSON，带版本与字段校验。

---

## 🚀 Quick Start

1. 用 Godot **4.4.1** 打开 `project.godot`（Jolt 已通过 `physics/3d/physics_engine` 启用）。
2. 主菜单选关，或按 F5 运行。
3. Headless 验收（无需显卡）：

```
GODOT=/path/to/Godot.app/Contents/MacOS/Godot
"$GODOT" --headless --path . --fixed-fps 60 res://tests/test_runner.tscn
```

期望输出末行：`ALL TESTS PASSED`，退出码 `0`。

4. 截图自检（需要图形环境，输出到 `/tmp/technically-approved-shots`）：

```
"$GODOT" --path . --resolution 1600x900 res://tools/capture_screenshots.tscn
```

---

## 📚 Design Documentation (`docs/`)

- [docs/README.md](docs/README.md) — 文档索引
- [docs/01_mvp_master_plan.md](docs/01_mvp_master_plan.md) — **【最高优先级】MVP 全案决策与 4 周研发执行计划**
- [docs/00_project_pitch.md](docs/00_project_pitch.md) — 立项策划初稿
- [docs/02_mvp_vertical_slice.md](docs/02_mvp_vertical_slice.md) — **垂直切片实现说明、操作、测试与已知限制**
- [docs/topics/](docs/topics/) — 五大核心议题（01~05）方案对比与拍板归档

---

## 📂 Directory Structure

```text
res://
├── addons/             # 第三方扩展（预留）
├── assets/             # 模型/音效/材质（当前全部程序化生成）
├── docs/               # 立项策划、MVP 决策、垂直切片说明与专题文档
├── src/
│   ├── core/           # 游戏状态机、2.5D 锁轴刚体、可断裂焊接、蓝图序列化
│   ├── workbench/      # 7×5 网格数据层与建造可视化
│   ├── parts/          # 零件注册表、工厂与 7 大零件行为
│   ├── ragdoll/        # 测试假人布娃娃与可断肢关节
│   ├── judge/          # 5 大原子判定器与裁判聚合
│   ├── levels/         # 关卡数据、白模场景与通关流程控制
│   └── ui/             # HUD、验收单、主菜单、统一主题
├── tests/              # Headless 验收套件（74 项断言）
├── tools/              # 截图自检脚本
└── project.godot
```

---

## 🗺 Next Steps（后续排期）

- [ ] 接入 Low-Poly `.glb` 模型与音效（尖叫鸡/西瓜碎裂、印章音效）
- [ ] 零件拖拽放置与网格预览高亮升级（当前点击落格）
- [ ] 蓝图剪贴板分享 + Top 3 展台
- [ ] 第 3~5 关与更多恶意解法调优
- [ ] 导出 macOS/Windows 试玩包与实机录制

---

## License

MIT（引擎与当前全部程序化代码）。
