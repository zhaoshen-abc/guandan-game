extends Node

# 能量系统配置文件（作为Autoload单例使用）
# 用于平衡调整武将技能的能量积累和消耗

# ========== 牌型能量系数 ==========
# 不同牌型打出后获得的能量系数
const PATTERN_ENERGY_MULTIPLIER = {
	CardPattern.PatternType.SINGLE: 1.0,           # 单牌系数
	CardPattern.PatternType.PAIR: 1.0,             # 对子系数
	CardPattern.PatternType.TRIPLE: 1.0,           # 三张系数
	CardPattern.PatternType.TRIPLE_PAIR: 1.0,      # 三带二系数
	CardPattern.PatternType.STRAIGHT: 1.0,         # 顺子系数
	CardPattern.PatternType.PAIR_STRAIGHT: 1.0,    # 连对系数
	CardPattern.PatternType.STEEL_PLATE: 1.0,      # 钢板系数
	CardPattern.PatternType.BOMB: 1.0,             # 炸弹系数
	CardPattern.PatternType.STRAIGHT_FLUSH: 1.0,   # 同花顺系数
}

# ========== 牌面能量分值 ==========
# 每张牌的能量分值（当前等于牌面数字）
const CARD_ENERGY_VALUE = {
	Card.Rank.TWO: 2,
	Card.Rank.THREE: 3,
	Card.Rank.FOUR: 4,
	Card.Rank.FIVE: 5,
	Card.Rank.SIX: 6,
	Card.Rank.SEVEN: 7,
	Card.Rank.EIGHT: 8,
	Card.Rank.NINE: 9,
	Card.Rank.TEN: 10,
	Card.Rank.JACK: 11,
	Card.Rank.QUEEN: 12,
	Card.Rank.KING: 13,
	Card.Rank.ACE: 14,
}

# ========== 技能能量消耗 ==========
# 每个武将技能释放所需的能量值
const SKILL_ENERGY_COST = {
	General.GeneralType.LIU_BEI: 100,      # 刘备 - 仁德补牌
	General.GeneralType.GUAN_YU: 100,      # 关羽 - 青龙破阵
	General.GeneralType.ZHANG_FEI: 100,    # 张飞 - 咆哮速出
	General.GeneralType.ZHUGE_LIANG: 100,  # 诸葛亮 - 锦囊妙计
	General.GeneralType.CAO_CAO: 100,      # 曹操 - 唯才是举
	General.GeneralType.SUN_QUAN: 100,     # 孙权 - 江东稳固
	General.GeneralType.LV_BU: 100,        # 吕布 - 无双乱舞
}

# ========== 能量系统设置 ==========
const MAX_ENERGY = 100                     # 能量槽上限（默认值）
const INITIAL_ENERGY = 0                   # 初始能量值
const ENERGY_DECAY_ENABLED = false         # 是否启用能量衰减
const ENERGY_DECAY_RATE = 0.0              # 能量衰减速率（每回合）
const ENERGY_OVERFLOW_ENABLED = false      # 是否允许能量溢出

# ========== 花色进度设置 ==========
# 花色进度面板的目标值（默认）
const DEFAULT_SUIT_PROGRESS_GOAL = 10

# 每张牌对应花色进度的贡献值
const SUIT_PROGRESS_PER_CARD = 1

# 获取花色进度目标（可按关卡调整）
static func get_suit_progress_goal(stage: Stage = null) -> int:
	if stage == null:
		return DEFAULT_SUIT_PROGRESS_GOAL
	# 可根据关卡类型或章节进行差异化配置
	match stage.stage_type:
		Stage.StageType.BOSS:
			return DEFAULT_SUIT_PROGRESS_GOAL
		Stage.StageType.ELITE:
			return DEFAULT_SUIT_PROGRESS_GOAL
		Stage.StageType.NORMAL:
			return DEFAULT_SUIT_PROGRESS_GOAL
		_:
			return DEFAULT_SUIT_PROGRESS_GOAL

# ========== 辅助函数 ==========

# 获取牌型能量系数
static func get_pattern_multiplier(pattern_type: CardPattern.PatternType) -> float:
	if PATTERN_ENERGY_MULTIPLIER.has(pattern_type):
		return PATTERN_ENERGY_MULTIPLIER[pattern_type]
	return 1.0

# 获取单张牌的能量分值
static func get_card_energy(card_rank: int) -> int:
	if CARD_ENERGY_VALUE.has(card_rank):
		return CARD_ENERGY_VALUE[card_rank]
	return card_rank  # 默认返回点数

# 获取技能能量消耗
static func get_skill_cost(general_type: General.GeneralType) -> int:
	if SKILL_ENERGY_COST.has(general_type):
		return SKILL_ENERGY_COST[general_type]
	return 100  # 默认消耗

# 计算打出牌型获得的能量
static func calculate_energy_gain(cards: Array, pattern_type: CardPattern.PatternType) -> int:
	# 获取牌型系数
	var multiplier = get_pattern_multiplier(pattern_type)
	
	# 计算牌面总分
	var total_card_value = 0
	for card in cards:
		if card is Card:
			total_card_value += get_card_energy(card.rank)
	
	# 能量 = 牌型系数 × 牌面总分
	var energy_gain = int(multiplier * total_card_value)
	
	return energy_gain

# 获取最大能量值（可根据武将类型调整）
static func get_max_energy(general_type: General.GeneralType = General.GeneralType.LIU_BEI) -> int:
	# 当前所有武将的最大能量都是技能消耗值
	return get_skill_cost(general_type)

# 计算打出牌后各花色进度的增加值
# 返回一个字典: {Card.Suit.SPADE: 进度值, Card.Suit.HEART: 进度值, ...}
static func calculate_suit_progress(cards: Array) -> Dictionary:
	var progress = {}
	
	for card in cards:
		if card is Card:
			# 跳过王牌和癞子牌
			if card.suit == Card.Suit.JOKER or card.suit == Card.Suit.WILD_X:
				continue
			
			# 累加该花色的进度
			if not progress.has(card.suit):
				progress[card.suit] = 0
			progress[card.suit] += SUIT_PROGRESS_PER_CARD
	
	return progress

# ========== 平衡调整说明 ==========
# 
# 1. 调整牌型系数（PATTERN_ENERGY_MULTIPLIER）：
#    - 提高某个牌型系数：鼓励玩家打出该牌型
#    - 降低某个牌型系数：减少该牌型的能量收益
#    例如：炸弹系数改为 2.0，鼓励打炸弹积攒能量
#
# 2. 调整牌面分值（CARD_ENERGY_VALUE）：
#    - 提高大牌分值：鼓励打大牌积攒能量
#    - 降低小牌分值：减少小牌的能量收益
#    例如：A的分值改为 20，打A获得更多能量
#
# 3. 调整技能消耗（SKILL_ENERGY_COST）：
#    - 提高消耗：技能更难释放，需要打更多牌
#    - 降低消耗：技能更容易释放
#    例如：强力技能消耗 150，弱技能消耗 80
#
# 4. 能量系统参数：
#    - MAX_ENERGY：能量槽上限
#    - ENERGY_DECAY_ENABLED：启用能量衰减可增加难度
#    - ENERGY_OVERFLOW_ENABLED：允许溢出可让玩家连续释放技能
#

