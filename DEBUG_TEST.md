# 调试指南：选择武将刘备后报错

## 可能的问题原因

### 1. 场景节点引用问题

检查 `GeneralSelectUI.tscn` 中是否包含以下节点：
- MainPortrait
- PortraitBackground
- InfoPanel
- GeneralsPanel

### 2. GeneralArtManager 类引用

`GeneralArtManager` 是一个 class_name，应该可以全局访问。

### 3. 如何调试

**步骤1：查看 Godot 错误信息**

在 Godot 编辑器中：
1. 点击"输出"标签页
2. 运行游戏
3. 选择刘备
4. 查看红色错误信息

**步骤2：常见错误类型**

如果看到类似：
- `Invalid get index 'texture'` → 节点不存在
- `Identifier not declared` → 类未正确加载
- `Null` 错误 → 对象未初始化

**步骤3：临时修复**

如果问题在于 GeneralArtManager，可以临时注释掉：

在 `GeneralSelectUI.gd` 的 `update_general_info()` 函数中：

```gdscript
# 临时注释这部分
# var portrait_texture = GeneralArtManager.get_general_portrait(general_type)
# 
# if play_animation:
#     play_switch_animation(portrait_texture)
# else:
#     main_portrait.texture = portrait_texture
#     portrait_background.texture = portrait_texture
```

这样至少可以进入游戏，但不会显示武将插画。

## 请提供的信息

为了更好地帮助调试，请提供：

1. **完整的错误信息**（从 Godot 输出窗口复制）
2. **错误发生的具体时刻**（选择武将时？确认后？）
3. **Godot 版本**（项目使用的是 Godot 4.5）

## 快速测试

运行游戏，跳过武将选择直接测试：

在 `Main.gd` 的 `_ready()` 函数中临时添加：

```gdscript
func _ready():
    # ... 现有代码 ...
    
    # 临时：直接开始游戏，跳过武将选择
    # game_manager.select_general(General.GeneralType.LIU_BEI)
    # game_manager.start_game()
```

如果这样可以运行，说明问题在武将选择界面。

