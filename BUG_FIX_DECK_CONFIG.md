# 卡组配置错误修复

## 🐛 问题描述

**错误信息**：`Invalid access to property or key '5' on a base object of type 'Dictionary'.`

**发生位置**：
- `DeckPreviewUI.gd:94` - display_deck_cards 函数
- 调用链：StageSelectUI -> Main.gd -> DeckPreviewUI

**问题原因**：
卡组配置中存在无效的花色（suit）值（比如5），超出了预期的范围（0-3）。这可能是由于：
1. 旧版本存档文件中的数据格式不兼容
2. 数据损坏或异常修改
3. 代码bug导致写入了错误的值

## ✅ 修复方案

采用**三层防护机制**，确保无效数据不会导致崩溃：

### 1️⃣ 第一层：显示层防护 (DeckPreviewUI.gd)

```gdscript
for card_data in cards:
    var suit = card_data["suit"]
    # 边界检查：确保花色值在有效范围内
    if suit >= 0 and suit <= 3:
        suit_counts[suit] += 1
    else:
        # 无效花色值，记录警告并跳过
        push_warning("Invalid suit value: %d" % suit)
```

**作用**：在显示卡组时跳过无效的花色值，避免崩溃

### 2️⃣ 第二层：应用层防护 (GameManager.gd - apply_deck_config)

```gdscript
# 验证rank和suit的有效性
if rank >= Card.Rank.TWO and rank <= Card.Rank.ACE:
    deck[i].rank = rank as Card.Rank
else:
    # 无效rank，使用默认值
    deck[i].rank = ((i % 13) + 2) as Card.Rank
    push_warning("Invalid rank value %d for card %d, using default" % [rank, i])

if suit >= Card.Suit.SPADE and suit <= Card.Suit.DIAMOND:
    deck[i].suit = suit as Card.Suit
else:
    # 无效suit，使用默认值
    deck[i].suit = (int(i / 13) % 4) as Card.Suit
    push_warning("Invalid suit value %d for card %d, using default" % [suit, i])
```

**作用**：在将配置应用到实际牌堆时，用默认值替换无效数据

### 3️⃣ 第三层：加载层防护 (GameManager.gd - validate_deck_config)

```gdscript
# 验证卡组配置的有效性
func validate_deck_config(config: Dictionary) -> bool:
    # 检查配置完整性
    if config.is_empty() or config.size() < 108:
        return false
    
    # 验证每张牌的数据
    for i in range(108):
        var rank = card_data["rank"]
        var suit = card_data["suit"]
        
        # 验证rank范围（2-14）
        if rank < Card.Rank.TWO or rank > Card.Rank.ACE:
            return false
        
        # 验证suit范围（0-3）
        if suit < Card.Suit.SPADE or suit > Card.Suit.DIAMOND:
            return false
    
    return true
```

**作用**：在加载存档时验证数据完整性，拒绝加载无效配置

## 📋 修改的文件

1. **DeckPreviewUI.gd**
   - 第93-100行：添加花色值边界检查

2. **GameManager.gd**
   - 第611-631行：在 `apply_deck_config` 中添加数据验证
   - 第649-700行：添加 `validate_deck_config` 函数并在 `load_deck_config` 中调用

## 🎯 有效范围

### 有效的卡牌数据范围：

| 字段 | 类型 | 有效范围 | 说明 |
|------|------|----------|------|
| rank | int | 2-14 | 2到A（TWO到ACE） |
| suit | int | 0-3 | 黑桃、红桃、梅花、方块 |

### 花色枚举值：
- `0` - SPADE (♠ 黑桃)
- `1` - HEART (♥ 红桃)
- `2` - CLUB (♣ 梅花)
- `3` - DIAMOND (♦ 方块)

## 🔍 调试建议

如果再次遇到类似问题，可以：

1. 查看控制台警告信息，找出是哪张牌的数据无效
2. 使用调试按钮"还原卡组到初始状态"来重置配置
3. 删除存档文件：`user://deck_config.save`

## ✨ 优点

- **容错性强**：无效数据不会导致游戏崩溃
- **自动修复**：检测到无效数据时自动使用默认值
- **可追踪**：通过 `push_warning` 输出警告信息，便于调试
- **向后兼容**：可以处理旧版本的存档文件

## 🚀 测试建议

1. 尝试打开卡组预览，确认不再报错
2. 检查控制台是否有关于无效数据的警告
3. 如果有警告，使用"还原卡组到初始状态"功能重置
4. 重新进入游戏，确认问题已解决

---

**修复日期**：2025年10月30日
**严重程度**：高（导致游戏崩溃）
**状态**：✅ 已修复

