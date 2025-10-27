# 关卡系统使用指南

## 系统概述

游戏现在已经实现了完整的线性闯关系统，包括：
- 3个章节（黄巾之乱、官渡之战、赤壁之战）
- 每个章节7个关卡（普通关、精英关、BOSS关）
- 关卡进度保存和解锁系统
- 关卡选择界面
- 奖励结算界面

## 文件结构

### 新增文件

1. **StageManager.gd** - 关卡管理系统
   - 管理所有章节和关卡配置
   - 处理关卡进度和解锁逻辑
   - 保存/加载进度

2. **StageSelectUI.gd / StageSelectUI.tscn** - 关卡选择界面
   - 显示所有章节
   - 显示每个章节的关卡列表
   - 显示关卡解锁状态和进度

3. **RewardUI.gd / RewardUI.tscn** - 奖励结算界面
   - 显示关卡完成奖励
   - 显示卡组调整次数、遗物、经验

### 修改文件

1. **GameManager.gd**
   - 添加了 `stage_manager` 
   - 添加了 `select_stage_by_object()` 方法
   - 在 `end_game()` 中添加了关卡进度保存

2. **Main.gd**
   - 添加了关卡选择界面的显示/隐藏逻辑
   - 添加了奖励界面的显示逻辑
   - 修改了游戏流程：主菜单 → 武将选择 → 关卡选择 → 游戏

3. **main.tscn**
   - 添加了 StageSelectUI 和 RewardUI 节点

## 游戏流程

```
开始游戏
    ↓
武将选择
    ↓
关卡选择 (显示章节和关卡，根据进度解锁)
    ↓
选择关卡
    ↓
开始游戏
    ↓
胜利 → 奖励结算 → 返回关卡选择 (进度已保存)
失败 → 返回关卡选择
```

## 关卡配置

### 章节配置

每个章节在 `StageManager.CHAPTER_CONFIGS` 中配置：

```gdscript
Stage.Chapter.YELLOW_TURBAN: {
    "name": "黄巾之乱",
    "stages": [
        {"type": Stage.StageType.NORMAL, "number": 1},
        {"type": Stage.StageType.NORMAL, "number": 2},
        {"type": Stage.StageType.NORMAL, "number": 3},
        {"type": Stage.StageType.ELITE, "number": 4},
        {"type": Stage.StageType.NORMAL, "number": 5},
        {"type": Stage.StageType.NORMAL, "number": 6},
        {"type": Stage.StageType.BOSS, "number": 7}
    ]
}
```

### 关卡类型和奖励

- **普通关**：1次单牌调整，10经验
- **精英关**：2次组合调整，蓝色遗物，20经验
- **BOSS关**：3次顺子强化调整，紫色遗物，50经验，解锁下一章节

## 进度保存

- 进度自动保存在 `user://stage_progress.save`
- 每次通关后自动保存
- 包括每个章节的解锁状态和通关数

## 使用说明

1. **启动游戏**
   - 点击"开始游戏"
   - 选择武将
   - 进入关卡选择界面

2. **选择关卡**
   - 点击章节标签切换章节
   - 未解锁的章节显示为灰色
   - 未解锁的关卡显示"🔒 未解锁"
   - 已完成的关卡显示"✓ 重新挑战"

3. **挑战关卡**
   - 点击"开始挑战"按钮
   - 进入游戏，按正常流程进行

4. **完成关卡**
   - 胜利后显示奖励结算界面
   - 点击"继续"返回关卡选择
   - 下一关自动解锁

## 关卡解锁规则

- **线性解锁**：必须完成前一关才能解锁下一关
- **章节解锁**：
  - 黄巾之乱：初始解锁
  - 官渡之战：通关黄巾之乱所有关卡后解锁
  - 赤壁之战：通关官渡之战所有关卡后解锁

## 调试功能

如需重置进度，在Godot编辑器中：
1. 打开调试控制台
2. 调用 `game_manager.stage_manager.reset_progress()`
3. 调用 `game_manager.stage_manager.save_progress()`

或直接删除 `user://stage_progress.save` 文件。

## 注意事项

1. 关卡配置在 `StageManager.gd` 中，可根据需要调整章节数量和关卡分布
2. 关卡奖励在 `Stage.gd` 中配置，每种类型的关卡有固定奖励
3. 进度文件存储在用户目录，不会随游戏卸载而删除

## 未来扩展

可以添加的功能：
- 关卡星级评分（根据回合数、牌型使用等）
- 隐藏关卡和隐藏章节
- 关卡重玩奖励递减
- 关卡难度选择
- 每日挑战关卡

