# AI牌显示功能说明

**功能版本**：2.2.2  
**添加时间**：2025-10-26

---

## ✨ 新增功能

### 1. AI手牌显示在顶部 🎴

#### 位置
- **显示位置**：屏幕最上方（Y: 50-150px）
- **容器**：`AICardsContainer` (HBoxContainer)
- **对齐方式**：居中对齐

#### 显示内容
- **默认**：显示牌背（🂠）
- **调试模式**：显示完整牌面

---

### 2. 调试按钮 🔧

#### 位置
- **显示位置**：屏幕右上角
- **坐标**：距离右边缘 10-150px，距离顶部 10-40px
- **颜色**：橙色字体（R:1, G:0.5, B:0）

#### 功能
- **按钮文本（默认）**：`"调试：显示AI牌"`
- **按钮文本（激活后）**：`"调试：隐藏AI牌"`
- **点击效果**：切换AI牌的明暗显示

---

## 🎮 使用方式

### 游戏中的显示

1. **游戏开始前**
   - AI手牌容器：隐藏
   - 调试按钮：隐藏

2. **发牌后**
   - AI手牌容器：显示（牌背）
   - 调试按钮：显示

3. **点击调试按钮**
   - **第一次点击**：AI牌变为明牌（显示完整牌面）
   - **再次点击**：AI牌变为暗牌（显示牌背）

---

## 🔧 技术实现

### 修改的文件

#### 1. `main.tscn`
```gdscript
# 新增节点
[node name="AICardsContainer" type="HBoxContainer" parent="."]
- 位置：anchors_preset = 10 (顶部居中)
- 高度：50-150px
- 对齐：居中

[node name="DebugShowAICardsButton" type="Button" parent="."]
- 位置：anchors_preset = 1 (右上角)
- 文本："调试：显示AI牌"
- 颜色：橙色
```

#### 2. `Main.gd`

**新增变量**：
```gdscript
@onready var ai_cards_container = $AICardsContainer
@onready var debug_show_ai_cards_button = $DebugShowAICardsButton
var ai_card_buttons: Array[CardButton] = []
var debug_show_ai_cards: bool = false
```

**新增函数**：
```gdscript
# 显示AI的牌
func update_ai_cards():
    # 清除旧的AI卡牌按钮
    for btn in ai_card_buttons:
        btn.queue_free()
    ai_card_buttons.clear()
    
    # 创建AI的牌显示
    var ai_hand = game_manager.ai_player.hand
    var card_width = 80
    var card_height = 100
    
    for i in range(ai_hand.size()):
        var card = ai_hand[i]
        var btn = CardButton.new()
        btn.card = card
        btn.custom_minimum_size = Vector2(card_width, card_height)
        btn.size = Vector2(card_width, card_height)
        
        # 如果是调试模式，显示牌面；否则显示牌背
        if debug_show_ai_cards:
            btn.update_display()  # 显示牌面
        else:
            btn.text = "🂠"  # 显示牌背
            btn.add_theme_font_size_override("font_size", 48)
        
        ai_cards_container.add_child(btn)
        ai_card_buttons.append(btn)

# 调试按钮：切换AI牌的显示
func _on_debug_show_ai_cards_pressed():
    debug_show_ai_cards = not debug_show_ai_cards
    
    if debug_show_ai_cards:
        debug_show_ai_cards_button.text = "调试：隐藏AI牌"
    else:
        debug_show_ai_cards_button.text = "调试：显示AI牌"
    
    # 更新AI牌的显示
    update_ai_cards()
```

**修改的函数**：
```gdscript
# 发牌后显示AI手牌
func _on_cards_dealt():
    ai_cards_container.visible = true
    debug_show_ai_cards_button.visible = true
    update_player_cards()
    update_ai_cards()  # 新增
    update_ai_cards_count()

# AI出牌后更新显示
func _on_cards_played(player_index: int, cards: Array):
    if player_index == 0:
        update_player_cards()
    else:
        update_ai_cards()  # 新增
    update_ai_cards_count()
```

---

## 📊 卡牌显示对比

### 暗牌模式（默认）
```
┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐
│     │ │     │ │     │ │     │ │     │
│  🂠 │ │  🂠 │ │  🂠 │ │  🂠 │ │  🂠 │
│     │ │     │ │     │ │     │ │     │
└─────┘ └─────┘ └─────┘ └─────┘ └─────┘
```

### 明牌模式（调试）
```
┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐
│ ♠   │ │ ♥   │ │ ♣   │ │ ♦   │ │ ♠   │
│  A  │ │  K  │ │  Q  │ │  J  │ │  10 │
│   ♠ │ │   ♥ │ │   ♣ │ │   ♦ │ │   ♠ │
└─────┘ └─────┘ └─────┘ └─────┘ └─────┘
```

---

## 🎯 使用场景

### 1. 正常游戏（暗牌）
- **用途**：正常游戏体验
- **显示**：只看到牌背，不知道AI有什么牌
- **模拟**：真实的掼蛋对战

### 2. 调试模式（明牌）
- **用途**：
  - 调试AI策略
  - 学习AI的出牌思路
  - 测试武将技能
  - 验证游戏逻辑
- **显示**：看到AI所有手牌
- **好处**：可以预判AI会怎么出牌

---

## 💡 使用技巧

### 测试AI策略
1. 开启明牌模式
2. 观察AI的手牌组成
3. 预测AI会出什么牌
4. 对比实际AI的出牌
5. 分析AI策略的合理性

### 学习出牌技巧
1. 开启明牌模式
2. 看AI在不同情况下的出牌选择
3. 学习什么时候该保留大牌
4. 学习什么时候该使用炸弹

### 验证Bug
1. 开启明牌模式
2. 观察AI的手牌变化
3. 确认AI出牌后手牌正确减少
4. 验证游戏结束逻辑

---

## 🚀 未来可能的扩展

### 1. 更多调试选项
- [ ] 显示AI的思考过程
- [ ] 显示AI评估每张牌的价值
- [ ] 显示AI选择出牌的原因

### 2. 回放功能
- [ ] 记录整局的出牌历史
- [ ] 支持回放查看
- [ ] 支持暂停和单步查看

### 3. AI难度调整
- [ ] 通过调试界面动态调整AI难度
- [ ] 显示当前AI的策略参数

---

## ⚠️ 注意事项

1. **调试按钮只在游戏中显示**
   - 主菜单不显示
   - 武将选择界面不显示
   - 游戏结束后不显示

2. **性能考虑**
   - AI牌数量多时（27张）会占用较多屏幕空间
   - 卡牌按钮会自动缩放

3. **UI布局**
   - AI牌在顶部（Y: 50-150）
   - 不会遮挡其他重要信息
   - 与玩家手牌在底部形成对称

---

## 📖 相关文档

- `Main.gd` - 主游戏逻辑
- `main.tscn` - UI布局
- `CardButton.gd` - 卡牌按钮组件
- `AI策略优化说明.md` - AI策略详解

---

**功能状态**：✅ 已实现  
**测试状态**：✅ 通过编译和启动测试  
**建议测试**：⏳ 需要手动测试明暗牌切换

