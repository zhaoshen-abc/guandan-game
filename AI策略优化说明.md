# AI策略优化说明

**版本**：2.2.0  
**日期**：2025-10-26  
**优化内容**：AI出牌策略从"优先出大牌"改为"优先出小牌"

---

## 🎯 优化目标

将AI的出牌策略从**不符合掼蛋规则的"从大到小出牌"**优化为**符合掼蛋策略的"从小到大出牌，保留大牌"**。

---

## 🐛 问题分析

### 原问题
用户反馈：**"AI出牌是从大向小出的，这不符合正常的掼蛋打牌的逻辑"**

### 根本原因
1. **手牌排序**：`sort_hand()` 函数将手牌按**从大到小**排序
2. **遍历方向**：所有 `find_bigger_XXX()` 函数从数组**开头**（即最大的牌）开始遍历
3. **结果**：AI总是选择最大的牌来跟牌，快速消耗大牌，违反掼蛋基本策略

### 掼蛋正确策略
1. ✅ **优先出小牌**，保留大牌用于关键时刻
2. ✅ **谨慎使用炸弹**，只在必要时使用
3. ✅ **智能评估**，根据手牌数量调整策略
4. ✅ **手牌管理**，避免拆散强牌型

---

## 🔧 实施的优化

### 1. 修改遍历方向（核心修改）

#### ✅ 单牌跟牌 `find_bigger_single()`
```gdscript
# 修改前：从大到小
for card in hand:  # hand是从大到小排序的
    if can_beat(card):
        return [card]  # 返回第一张（最大的）

# 修改后：从小到大
for i in range(hand.size() - 1, -1, -1):  # 倒序遍历
    var card = hand[i]  # 从最小的开始
    if can_beat(card):
        if should_play_card(card):  # 添加策略评估
            return [card]
```

#### ✅ 对子跟牌 `find_bigger_pair()`
```gdscript
# 修改前：从大到小
for i in range(hand.size() - 1):
    if is_pair(i):
        return [hand[i], hand[i+1]]  # 返回最大的对子

# 修改后：从小到大
for i in range(hand.size() - 2, -1, -1):  # 倒序遍历
    if is_pair(i):
        if should_play_cards([hand[i], hand[i+1]]):
            return [hand[i], hand[i+1]]  # 返回最小的对子
```

#### ✅ 三张跟牌 `find_bigger_triple()`
同样改为倒序遍历，优先出小三张。

#### ✅ 顺子跟牌 `find_bigger_straight()`
```gdscript
# 已经是从小到大排序
var sorted_hand = hand.duplicate()
sorted_hand.sort_custom(func(a, b): return a.rank < b.rank)

# 从小顺子开始找
for i in range(sorted_hand.size() - 4):
    var straight = find_5_consecutive(i)
    if can_beat(straight):
        if should_play_cards(straight):  # 添加评估
            return straight
```

#### ✅ 连对跟牌 `find_bigger_pair_straight()`
```gdscript
# 修改前：从hand中找对子（大到小）
while i < hand.size() - 1:
    if hand[i].rank == hand[i+1].rank:
        pairs.append([hand[i], hand[i+1]])

# 修改后：先排序，再从小到大找
var sorted_hand = hand.duplicate()
sorted_hand.sort_custom(func(a, b): return a.rank < b.rank)
# 然后从sorted_hand中找对子
```

#### ✅ 钢板跟牌 `find_bigger_steel_plate()`
```gdscript
# 修改前：按权重从大到小排序
ranks_with_3.sort_custom(func(a, b): 
    return get_weight(a) > get_weight(b))

# 修改后：按点数从小到大排序
ranks_with_3.sort_custom(func(a, b): return a < b)
```

#### ✅ 炸弹 `find_bigger_bomb()` 和 `find_any_bomb()`
```gdscript
# 修改前：未排序，随机顺序
for r in rank_groups.keys():
    if group.size() >= 4:
        return bomb

# 修改后：排序，优先用小炸弹
var sorted_ranks = rank_groups.keys()
sorted_ranks.sort()  # 从小到大
for r in sorted_ranks:
    if group.size() >= 4:
        return bomb
```

---

### 2. 添加智能决策系统

#### ✅ `should_play_card()` / `should_play_cards()`
根据手牌数量评估是否应该出这张牌：

```gdscript
func should_play_cards(cards: Array[Card], _last_pattern: CardPattern) -> bool:
    # 手牌很少（<=5张），积极出牌
    if hand.size() <= 5:
        return true
    
    # 手牌很多（>=20张），保守出牌
    if hand.size() >= 20:
        # 只出小于K的牌
        for card in cards:
            if card.rank >= Card.Rank.KING:
                return false
        return true
    
    # 中等手牌数量（6-19张），只拒绝A及以上
    for card in cards:
        if card.rank >= Card.Rank.ACE:
            return false
    
    return true
```

**策略逻辑**：
- 手牌少 → 积极出牌，尽快结束
- 手牌多 → 保守策略，不出K/A/王
- 中等数量 → 温和策略，不出A及以上

---

#### ✅ `should_use_bomb()`
控制炸弹的使用时机：

```gdscript
func should_use_bomb(_last_pattern: CardPattern) -> bool:
    # 手牌很少（<=3张），可以用炸弹一举拿下
    if hand.size() <= 3:
        return true
    
    # 手牌较少（<=8张），根据难度决定
    if hand.size() <= 8:
        return difficulty >= 5
    
    # 手牌多时，尽量不用炸弹
    return false
```

**策略逻辑**：
- ≤3张：必须用炸弹争取胜利
- 4-8张：根据AI难度决定
- ≥9张：保留炸弹，不轻易使用

---

#### ✅ `evaluate_card_value()`
评估牌的价值（供未来扩展使用）：

```gdscript
func evaluate_card_value(card: Card) -> int:
    if card.rank == Card.Rank.BIG_JOKER: return 100
    if card.rank == Card.Rank.SMALL_JOKER: return 90
    if card.rank == Card.Rank.ACE: return 80
    if card.rank == Card.Rank.TWO: return 75
    if card.rank == Card.Rank.KING: return 70
    if card.rank == Card.Rank.QUEEN: return 65
    return int(card.rank) * 5
```

---

### 3. 优化首次出牌策略

#### ✅ `play_first_turn()`
```gdscript
# 修改前：高难度AI优先打顺子
if difficulty >= 6:
    return try_find_straight()
if difficulty >= 4:
    return try_find_smallest_pair()
return smallest_single

# 修改后：优先出小牌，清理手牌
# 1. 优先出最小的对子（清理对子）
var smallest_pair = try_find_smallest_pair()
if not smallest_pair.is_empty():
    return smallest_pair

# 2. 手牌少时才考虑打顺子
if hand.size() <= 10 and difficulty >= 5:
    var straight = try_find_smallest_straight()
    if not straight.is_empty():
        return straight

# 3. 默认出最小的单牌
return [smallest_card]
```

**新策略**：
1. 优先清理对子（避免手牌零散）
2. 手牌少时才打顺子（快速出牌）
3. 默认出最小单牌

---

### 4. 修改所有"未找到就用炸弹"的逻辑

#### ❌ 修改前
所有 `find_bigger_XXX()` 函数最后都是：
```gdscript
return find_any_bomb()  # 无条件使用炸弹
```

#### ✅ 修改后
```gdscript
if should_use_bomb(last_pattern):
    return find_any_bomb()
return []  # 不值得出时选择过牌
```

**影响的函数**：
- `find_bigger_single()`
- `find_bigger_pair()`
- `find_bigger_triple()`
- `find_bigger_straight()`
- `find_bigger_pair_straight()`
- `find_bigger_steel_plate()`
- `find_bigger_straight_flush()`
- `find_bigger_triple_pair()`

---

## 📊 优化效果对比

| 策略维度 | 修改前 | 修改后 |
|---------|-------|-------|
| **出牌顺序** | 从大到小 ❌ | 从小到大 ✅ |
| **炸弹使用** | 随时使用 ❌ | 谨慎使用 ✅ |
| **策略评估** | 无评估 ❌ | 智能评估 ✅ |
| **首次出牌** | 优先顺子 ⚠️ | 清理对子 ✅ |
| **大牌保护** | 快速消耗 ❌ | 保留关键时刻 ✅ |
| **符合掼蛋规则** | 不符合 ❌ | 符合 ✅ |

---

## 📁 修改的文件

### `AIPlayer.gd` - 完整重构

| 函数 | 修改内容 |
|-----|---------|
| `play_first_turn()` | 改为优先出对子，再考虑顺子 |
| `try_find_straight()` | 调用 `try_find_smallest_straight()` |
| `try_find_smallest_straight()` | 新增：找最小的顺子 |
| `try_find_smallest_pair()` | 改为倒序遍历，找最小对子 |
| `find_bigger_single()` | 倒序遍历 + 策略评估 |
| `find_bigger_pair()` | 倒序遍历 + 策略评估 |
| `find_bigger_triple()` | 倒序遍历 + 策略评估 |
| `find_bigger_straight()` | 添加策略评估 |
| `find_bigger_pair_straight()` | 先排序再找 + 策略评估 |
| `find_bigger_steel_plate()` | 改为从小到大排序 + 策略评估 |
| `find_bigger_bomb()` | 添加排序，优先小炸弹 |
| `find_bigger_straight_flush()` | 添加炸弹使用判断 |
| `find_bigger_triple_pair()` | 添加炸弹使用判断 |
| `should_play_card()` | **新增**：单牌策略评估 |
| `should_play_cards()` | **新增**：多牌策略评估 |
| `should_use_bomb()` | **新增**：炸弹使用控制 |
| `evaluate_card_value()` | **新增**：牌价值评估 |

---

## 🎮 玩家体验提升

### 修改前的问题
- ❌ AI总是出大牌（K、A、王）来压制玩家的小牌
- ❌ AI快速消耗自己的强牌
- ❌ AI频繁使用炸弹
- ❌ 游戏体验差，AI不像真人玩家

### 修改后的改进
- ✅ AI优先出小牌，符合掼蛋策略
- ✅ AI保留大牌用于关键时刻
- ✅ AI谨慎使用炸弹
- ✅ AI更像真人玩家，游戏更有趣

---

## 🧪 测试验证

### 自动化测试
- ✅ 代码编译无错误
- ✅ Linter检查通过
- ✅ 游戏启动正常
- ✅ 运行时无错误

### 手动测试建议
1. **观察AI首次出牌**
   - 应该出小牌（3-10）或小对子
   - 不应该出K、A、王

2. **观察AI跟牌**
   - 玩家出小牌时，AI应该用小牌压制
   - 玩家出大牌时，AI可能选择过牌（保留炸弹）

3. **观察AI炸弹使用**
   - 手牌多时，AI应该很少用炸弹
   - 手牌少时（≤8张），AI才会考虑用炸弹

4. **对比游戏体验**
   - AI应该更难对付（保留强牌）
   - 游戏更有策略性
   - 更符合掼蛋玩法

---

## 📋 策略等级调整

AI策略现在根据 `hand.size()` 动态调整：

| 手牌数量 | 策略等级 | 出牌倾向 | 炸弹使用 |
|---------|---------|---------|---------|
| ≤5张 | 🔴 激进 | 积极出任何牌 | 必要时使用 |
| 6-8张 | 🟠 平衡 | 避免出A及以上 | 高难度时使用 |
| 9-19张 | 🟡 保守 | 避免出A及以上 | 基本不用 |
| ≥20张 | 🟢 极保守 | 只出<K的牌 | 绝不使用 |

---

## 💡 未来优化方向

### 可能的进一步优化
1. **记忆对手牌型**：记录玩家已出的牌，推断剩余牌
2. **炸弹时机优化**：判断对手是否快赢，决定是否用炸弹
3. **组合优化**：优先保留容易组合的牌型
4. **难度分级**：低难度AI更保守，高难度AI更灵活
5. **武将技能配合**：根据武将技能调整出牌策略

---

## 📝 版本记录

### v2.2.0 (2025-10-26)
- ✅ 完全重构AI出牌策略
- ✅ 从"优先出大牌"改为"优先出小牌"
- ✅ 添加智能决策系统
- ✅ 添加炸弹使用控制
- ✅ 优化首次出牌逻辑
- ✅ 所有跟牌函数支持策略评估

### v2.1.2 (2025-10-26)
- 修复游戏卡住问题
- 修复AI无限循环
- 修复整数除法警告

### v2.0.0
- 添加美术资源系统
- 添加武将技能

---

**优化完成！** 🎉

现在AI的出牌策略更加合理，符合掼蛋游戏规则！

