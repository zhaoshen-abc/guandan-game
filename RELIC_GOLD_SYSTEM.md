# 遗物与金币系统功能说明

## 新增功能

### 1. 金币系统

#### 核心功能
- **金币变量**: 在 `GameManager` 中新增 `player_coins` 变量用于记录玩家持有的金币
- **金币操作函数**:
  - `add_coins(amount: int)`: 添加金币
  - `spend_coins(amount: int) -> bool`: 消费金币（带检查）
- **金币信号**:
  - `coins_changed(amount: int)`: 金币数量变化时触发
  - `relic_sold(relic: Relic, coins_gained: int)`: 遗物卖出时触发

#### UI显示
- 在屏幕右上角（遗物槽下方）显示金币数量
- 金色文字显示，格式：`金币: XXX`
- 实时更新

### 2. 遗物售价系统

#### 售价规则（在 `Relic.gd` 中）
根据遗物品质决定售价：
- **白色（普通）**: 10 金币
- **蓝色（稀有）**: 30 金币
- **紫色（史诗）**: 60 金币
- **金色（传说）**: 100 金币

函数：`static func get_sell_price(relic_rarity: Rarity) -> int`

### 3. 遗物卖出功能

#### 操作方式
1. **鼠标悬停**: 在遗物槽上悬停显示遗物详情
2. **右键点击**: 右键点击遗物槽位即可卖出遗物
3. **提示信息**: 悬停时会显示 `[右键点击卖出，获得 XX 金币]`

#### 功能实现（在 `RelicDisplayUI.gd` 中）
- 添加了 `gui_input` 事件处理
- 检测鼠标右键点击
- 调用 `GameManager.sell_relic()` 卖出遗物
- 自动更新遗物显示和金币数量

### 4. 调试面板增强

#### 新增调试按钮
1. **"调试：获得遗物"按钮**
   - 点击后弹出遗物选择菜单
   - 显示所有18种遗物（包括旧遗物和Design2新增遗物）
   - 每个遗物显示品质标签：`[白] 遗物名称`、`[蓝] 遗物名称` 等
   - 选择后立即添加到玩家遗物栏
   - 自动检查槽位是否已满和是否重复拥有

2. **"调试：获得100金币"按钮**
   - 点击后立即获得100金币
   - 金币显示实时更新

#### 调试功能特点
- 只能在调试模式下使用
- 不影响正常游戏流程
- 遗物槽位仍然限制为6个
- 不能重复添加同一遗物

## 代码修改清单

### 1. GameManager.gd
- 新增变量：`player_coins: int = 0`
- 新增信号：`coins_changed(amount: int)`, `relic_sold(relic: Relic, coins_gained: int)`
- 新增函数：
  - `add_coins(amount: int) -> void`
  - `spend_coins(amount: int) -> bool`
  - `sell_relic(relic: Relic) -> bool`
  - `add_relic(relic_type: Relic.RelicType) -> bool`

### 2. Relic.gd
- 新增函数：`static func get_sell_price(relic_rarity: Rarity) -> int`

### 3. RelicDisplayUI.gd
- 新增变量：`game_manager: Node = null`
- 新增信号：`relic_sell_requested(relic: Relic)`
- 修改函数：
  - `create_relic_slot()`: 添加 `gui_input` 事件连接
  - `_on_slot_mouse_entered()`: 添加售价提示信息
- 新增函数：`_on_slot_gui_input(event: InputEvent, index: int)`

### 4. main.gd
- 新增变量：
  - `get_relic_button: Button`
  - `add_coins_button: Button`
  - `coin_display_label: Label`
- 新增函数：
  - `update_coin_display()`
  - `_on_coins_changed(amount: int)`
  - `_on_relic_sold(relic: Relic, coins_gained: int)`
  - `_on_get_relic_pressed()`
  - `_on_add_coins_pressed()`
  - `show_relic_selection_dialog()`
- 在 `_ready()` 中添加信号连接和初始化

### 5. main.tscn
- 在 `DebugPanel/VBox` 下新增两个按钮：
  - `GetRelicButton`: "调试：获得遗物"
  - `AddCoinsButton`: "调试：获得100金币"
- 新增 `CoinDisplayLabel`: 金币显示标签（右上角）

## 使用指南

### 调试模式
1. **获得遗物**：
   - 点击"调试：获得遗物"按钮
   - 在弹出菜单中选择想要的遗物
   - 遗物会立即添加到遗物栏

2. **获得金币**：
   - 点击"调试：获得100金币"按钮
   - 金币数量立即增加100

### 正常游戏
1. **查看遗物信息**：
   - 鼠标悬停在遗物槽上查看详情
   - 会显示遗物名称、描述、品质和售价

2. **卖出遗物**：
   - 在不需要的遗物上右键点击
   - 遗物会被移除，金币会根据品质增加
   - 屏幕中央会显示确认信息

## 遗物列表（18种）

### 旧版遗物（8种）
1. 青铜令牌（白色）- 10金币
2. 粗布护腕（白色）- 10金币
3. 赤兔马（蓝色）- 30金币
4. 江东战船（蓝色）- 30金币
5. 诸葛连弩（紫色）- 60金币
6. 魏王印（紫色）- 60金币
7. 八卦阵（金色）- 100金币
8. 铜雀台（金色）- 100金币

### Design2新增遗物（10种，均为白色）
9. 花色校准器 - 10金币
10. 数字微调仪 - 10金币
11. 透视镜片 - 10金币
12. 炸弹增效符 - 10金币
13. 废牌转换器 - 10金币
14. 顺牌连接器 - 10金币
15. 单牌强化剂 - 10金币
16. 记忆碎片 - 10金币
17. 炸弹预警器 - 10金币
18. 牌型固化器 - 10金币

## 注意事项

1. **遗物槽位限制**：最多同时拥有6个遗物
2. **不可重复获得**：同一遗物只能拥有一个
3. **卖出操作不可撤销**：右键卖出后立即生效，无法恢复
4. **调试功能**：仅用于测试，正常游戏中遗物通过关卡奖励获得
5. **金币用途**：目前主要用于记录，未来可扩展为购买道具、遗物等功能

## 扩展建议

未来可以基于此系统扩展：
- 商店系统：用金币购买遗物或道具
- 遗物强化：用金币提升遗物效果
- 遗物交换：用金币+旧遗物换取新遗物
- 金币关卡奖励：胜利获得金币
- 金币任务系统：完成特定任务获得金币奖励

