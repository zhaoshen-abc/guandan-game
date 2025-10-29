extends Node
class_name General

# 武将类型枚举
enum GeneralType {
	LIU_BEI,      # 刘备 - 辅助型·顺子适配
	GUAN_YU,      # 关羽 - 攻击型·炸弹压制+顺子辅助
	ZHANG_FEI,    # 张飞 - 爆发型·顺子速出
	ZHUGE_LIANG,  # 诸葛亮 - 策略型·顺子规划
	CAO_CAO,      # 曹操 - 策略型·顺子掌控
	SUN_QUAN,     # 孙权 - 辅助型·顺子容错
	LV_BU         # 吕布 - 爆发型·精准压制
}

# 武将基本信息
var general_type: GeneralType
var general_name: String
var level: int = 1
var experience: int = 0
var max_level: int = 30

# 技能使用次数（每局重置）
var skill_used_count: int = 0
var skill_max_uses: int = 100  # 主动技能每局可使用次数

# 被动技能触发次数
var passive_triggered: bool = false

# 能量系统（每局重置）
var current_energy: int = 0     # 当前能量值
var max_energy: int = 100       # 最大能量值

func _init(type: GeneralType):
	general_type = type
	general_name = get_general_name(type)

# 获取武将名称
static func get_general_name(type: GeneralType) -> String:
	match type:
		GeneralType.LIU_BEI:
			return "刘备"
		GeneralType.GUAN_YU:
			return "关羽"
		GeneralType.ZHANG_FEI:
			return "张飞"
		GeneralType.ZHUGE_LIANG:
			return "诸葛亮"
		GeneralType.CAO_CAO:
			return "曹操"
		GeneralType.SUN_QUAN:
			return "孙权"
		GeneralType.LV_BU:
			return "吕布"
	return ""

# 获取武将描述
func get_description() -> String:
	match general_type:
		GeneralType.LIU_BEI:
			return "仁德为本，新手友好，侧重手牌容错与顺子凑齐"
		GeneralType.GUAN_YU:
			return "忠义勇猛，核心炸弹武将，兼顾顺子输出"
		GeneralType.ZHANG_FEI:
			return "勇猛善战，侧重快速出完手牌，核心为顺子爆发"
		GeneralType.ZHUGE_LIANG:
			return "神机妙算，侧重精准控牌与顺子预判"
		GeneralType.CAO_CAO:
			return "雄才大略，侧重长线顺子布局与手牌联动"
		GeneralType.SUN_QUAN:
			return "江东稳固，侧重顺子反压制与灵活调整"
		GeneralType.LV_BU:
			return "无双战力，次核心炸弹武将，兼顾顺子破局"
	return ""

# 重置每局技能次数
func reset_per_game():
	skill_used_count = 0
	passive_triggered = false
	current_energy = EnergyConfig.INITIAL_ENERGY
	max_energy = EnergyConfig.get_max_energy(general_type)

# 增加经验
func add_experience(experience_points: int):
	experience += experience_points
	check_level_up()

# 检查升级
func check_level_up():
	var exp_needed = get_exp_for_next_level()
	while experience >= exp_needed and level < max_level:
		level += 1
		experience -= exp_needed
		exp_needed = get_exp_for_next_level()
		on_level_up()

# 获取下一级所需经验
func get_exp_for_next_level() -> int:
	return level * 20  # 简单的线性成长

# 升级时触发
func on_level_up():
	# 每5级提升技能效果
	if level % 5 == 0:
		improve_skill()

# 提升技能效果
func improve_skill():
	# 子类可重写此方法
	pass

# 检查是否可以使用主动技能（需要足够能量）
func can_use_skill() -> bool:
	var skill_cost = EnergyConfig.get_skill_cost(general_type)
	print("current_energy: %d" % current_energy)
	print("skill_cost: %d" % skill_cost)

	return current_energy >= skill_cost

# 使用主动技能
func use_skill():
	if can_use_skill():
		skill_used_count += 1

# 增加能量
func add_energy(amount: int) -> void:
	current_energy += amount
	
	# 限制能量上限
	if not EnergyConfig.ENERGY_OVERFLOW_ENABLED:
		current_energy = min(current_energy, max_energy)

# 消耗能量（释放技能时）
func consume_energy() -> bool:
	var skill_cost = EnergyConfig.get_skill_cost(general_type)
	if current_energy >= skill_cost:
		current_energy -= skill_cost
		skill_used_count += 1
		return true
	return false

# 获取能量百分比（用于UI显示）
func get_energy_percentage() -> float:
	if max_energy <= 0:
		return 0.0
	return float(current_energy) / float(max_energy) * 100.0

# 刘备技能：仁德补牌
# 主动技能：从牌堆摸2张牌，若连贯则统一花色；若不连贯则调整1张牌的数字
func liu_bei_skill(hand: Array[Card], deck: Array[Card]) -> Array[Card]:
	# 检查能量是否足够
	if not can_use_skill():
		print("刘备技能失败：能量不足 (当前: %d, 需要: %d)" % [current_energy, EnergyConfig.get_skill_cost(general_type)])
		return []
	
	# 检查牌堆是否有足够的牌
	if deck.size() < 2:
		print("刘备技能失败：牌堆不足2张 (剩余: %d)" % deck.size())
		return []
	
	# 消耗能量（在use_skill()中）
	use_skill()
	
	# 从牌堆摸2张牌
	var drawn_cards: Array[Card] = []
	drawn_cards.append(deck.pop_back())
	drawn_cards.append(deck.pop_back())
	
	print("刘备摸到牌：%s, %s" % [drawn_cards[0].get_display_text(), drawn_cards[1].get_display_text()])
	
	# 检查是否连贯
	if abs(drawn_cards[0].rank - drawn_cards[1].rank) == 1:
		# 连贯，统一花色为手牌中最多的花色
		var most_common_suit = get_most_common_suit(hand)
		drawn_cards[0].suit = most_common_suit
		drawn_cards[1].suit = most_common_suit
		print("两张牌连贯，统一花色为: %s" % Card.get_suit_name(most_common_suit))
	else:
		# 不连贯，调整其中1张牌的数字使其连贯
		# 将第二张牌调整为第一张牌+1或-1
		var target_rank: int
		if drawn_cards[0].rank < Card.Rank.KING:
			target_rank = drawn_cards[0].rank + 1
		else:
			target_rank = drawn_cards[0].rank - 1
		
		print("两张牌不连贯，将 %s 调整为 %s" % [
			drawn_cards[1].get_display_text(),
			Card.get_rank_name(target_rank as Card.Rank)
		])
		
		drawn_cards[1].rank = target_rank as Card.Rank
	
	return drawn_cards

# 获取手牌中最多的花色
func get_most_common_suit(hand: Array[Card]) -> Card.Suit:
	var suit_count = {}
	for card in hand:
		if card.suit != Card.Suit.JOKER:
			suit_count[card.suit] = suit_count.get(card.suit, 0) + 1
	
	var max_count = 0
	var most_common = Card.Suit.SPADE
	for suit in suit_count.keys():
		if suit_count[suit] > max_count:
			max_count = suit_count[suit]
			most_common = suit
	
	return most_common

# 关羽技能：青龙破阵
# 被动：对子可组成4张炸弹压制顺子/钢板
# 主动：将1张单牌改为10/J/Q/K/A
func guan_yu_passive_check(hand: Array[Card], last_pattern: CardPattern) -> Array[Card]:
	if passive_triggered:
		return []
	
	# 检查对方是否出了顺子或钢板
	if last_pattern.type != CardPattern.PatternType.STRAIGHT and last_pattern.type != CardPattern.PatternType.STEEL_PLATE:
		return []
	
	# 统计对子
	var rank_count = {}
	for card in hand:
		rank_count[card.rank] = rank_count.get(card.rank, 0) + 1
	
	# 找到有2对的牌（可以组成4张）
	for rank in rank_count.keys():
		if rank_count[rank] >= 4:
			# 找到这4张牌
			var bomb_cards: Array[Card] = []
			for card in hand:
				if card.rank == rank:
					bomb_cards.append(card)
					if bomb_cards.size() == 4:
						break
			
			passive_triggered = true
			return bomb_cards
	
	return []

func guan_yu_active_skill(_hand: Array[Card], target_card: Card) -> bool:
	if not can_use_skill():
		return false
	
	use_skill()
	
	# 将目标牌改为10-A之间的任意牌
	# 简化：改为Jack
	target_card.rank = Card.Rank.JACK
	return true

# 张飞技能：咆哮速出
# 手牌≤5张时，将连贯单牌组成5张顺子
func zhang_fei_skill(hand: Array[Card]) -> Array[Card]:
	if not can_use_skill():
		return []
	
	if hand.size() > 5:
		return []
	
	use_skill()
	
	# 寻找3张连贯单牌
	var consecutive_cards = find_consecutive_cards(hand, 3)
	if consecutive_cards.is_empty():
		return []
	
	# 将剩余牌改为延伸数
	var result: Array[Card] = []
	result.append_array(consecutive_cards)
	
	# 简化处理：直接返回找到的连续牌
	return result

# 寻找连续的牌
func find_consecutive_cards(hand: Array[Card], count: int) -> Array[Card]:
	var sorted_hand = hand.duplicate()
	sorted_hand.sort_custom(func(a, b): return a.rank < b.rank)
	
	for i in range(sorted_hand.size() - count + 1):
		var consecutive = true
		for j in range(1, count):
			if sorted_hand[i + j].rank != sorted_hand[i + j - 1].rank + 1:
				consecutive = false
				break
		
		if consecutive:
			var result: Array[Card] = []
			for j in range(count):
				result.append(sorted_hand[i + j])
			return result
	
	return []

# 诸葛亮技能：锦囊妙计
# 被动：查看牌堆顶3张牌
# 主动：调整1张牌为顺子缺位数
func zhuge_liang_peek(deck: Array[Card]) -> Array[Card]:
	var peek_cards: Array[Card] = []
	var peek_count = min(3, deck.size())
	for i in range(peek_count):
		peek_cards.append(deck[deck.size() - 1 - i])
	return peek_cards

func zhuge_liang_active_skill(_hand: Array[Card], target_card: Card, new_rank: Card.Rank) -> bool:
	if not can_use_skill():
		return false
	
	use_skill()
	
	target_card.rank = new_rank
	return true

# 曹操技能：唯才是举
# 被动：检测顺子潜力牌并标记
# 主动：选3张连贯数字牌，摸2张牌组成顺子
func cao_cao_detect_potential(hand: Array[Card]) -> Dictionary:
	var potential = {
		"has_potential": false,
		"missing_rank": 0,
		"key_card": null
	}
	
	# 检测是否有3、4、6、7这样的牌（缺5）
	var ranks = []
	for card in hand:
		if not ranks.has(card.rank):
			ranks.append(card.rank)
	
	ranks.sort()
	
	# 寻找缺一张的连续序列
	for i in range(ranks.size() - 2):
		if ranks[i + 1] == ranks[i] + 2 and ranks[i + 2] == ranks[i] + 3:
			# 找到了缺位
			potential.has_potential = true
			potential.missing_rank = ranks[i] + 1
			break
	
	return potential

func cao_cao_active_skill(_hand: Array[Card], consecutive_cards: Array[Card], deck: Array[Card]) -> Array[Card]:
	if not can_use_skill():
		return []
	
	if consecutive_cards.size() < 3:
		return []
	
	use_skill()
	
	# 从牌堆摸2张牌
	var drawn_cards: Array[Card] = []
	if deck.size() >= 2:
		drawn_cards.append(deck.pop_back())
		drawn_cards.append(deck.pop_back())
	
	return drawn_cards

# 孙权技能：江东稳固
# 调整1张牌点数，帮助组成顺子或反压制
func sun_quan_skill(_hand: Array[Card], target_card: Card, new_rank: Card.Rank) -> bool:
	# 此处已经判断过是否能量足够，不需要再次判断，直接使用技能
	# print("使用江东稳固!current_energy: %d" % current_energy)
	
	# if not can_use_skill():
	# 	return false
	
	# print("使用江东稳固!2222")

	use_skill()
	
	# 调整目标牌的点数
	target_card.rank = new_rank
	
	return true

# 吕布技能：无双乱舞
# 被动：3张相同数字视为临时炸弹，压制同花顺
# 主动：将5张顺子中1张改为同数，组成临时炸弹
func lv_bu_passive_check(hand: Array[Card], last_pattern: CardPattern) -> Array[Card]:
	if passive_triggered:
		return []
	
	# 检查对方是否出了同花顺
	if last_pattern.type != CardPattern.PatternType.STRAIGHT_FLUSH:
		return []
	
	# 统计每个数字的牌数
	var rank_count = {}
	for card in hand:
		rank_count[card.rank] = rank_count.get(card.rank, 0) + 1
	
	# 找到3张相同数字的牌
	for rank in rank_count.keys():
		if rank_count[rank] >= 3:
			var triple_cards: Array[Card] = []
			for card in hand:
				if card.rank == rank:
					triple_cards.append(card)
					if triple_cards.size() == 3:
						break
			
			passive_triggered = true
			return triple_cards
	
	return []

func lv_bu_active_skill(straight_cards: Array[Card]) -> Array[Card]:
	if not can_use_skill():
		return []
	
	if straight_cards.size() != 5:
		return []
	
	use_skill()
	
	# 将其中1张改为与另一张同数
	# 简化：将最后一张改为与第一张同数
	straight_cards[4].rank = straight_cards[0].rank
	
	return straight_cards

