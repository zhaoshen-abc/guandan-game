extends Node
class_name CardPattern

# 牌型枚举
enum PatternType {
	INVALID,      # 无效牌型
	SINGLE,       # 单牌
	PAIR,         # 对子
	TRIPLE,       # 三张
	TRIPLE_PAIR,  # 三带二
	PAIR_STRAIGHT,# 连对/木板（至少3对）
	STEEL_PLATE,  # 钢板（两组三张，点数连续，固定6张）
	STRAIGHT,     # 顺子（仅限5张）
	BOMB,         # 炸弹（4张或更多）
	STRAIGHT_FLUSH,# 同花顺（5张同花色连续牌）
	FOUR_JOKERS   # 四大天王（四张大小王）
}

var type: PatternType
var cards: Array[Card]
var value: int  # 牌型的主要值（用于比较）
var length: int # 牌型长度

func _init(t: PatternType, c: Array[Card], v: int = 0):
	type = t
	cards = c.duplicate()
	value = v
	length = c.size()

# 识别牌型
static func recognize(selected_cards: Array[Card], current_level: int) -> CardPattern:
	if selected_cards.is_empty():
		return CardPattern.new(PatternType.INVALID, [])
	
	var sorted_cards = selected_cards.duplicate()
	sorted_cards.sort_custom(func(a, b): return Card.compare(a, b, current_level))
	
	var count = sorted_cards.size()
	
	# 单牌
	if count == 1:
		return CardPattern.new(PatternType.SINGLE, sorted_cards, sorted_cards[0].get_weight(current_level))
	
	# 对子
	if count == 2:
		if are_same_rank_with_wild(sorted_cards):
			var base_rank = get_base_rank_from_wilds(sorted_cards)
			return CardPattern.new(PatternType.PAIR, sorted_cards, Card.new(Card.Suit.SPADE, base_rank).get_weight(current_level))
	
	# 三张
	if count == 3:
		if are_same_rank_with_wild(sorted_cards):
			var base_rank = get_base_rank_from_wilds(sorted_cards)
			return CardPattern.new(PatternType.TRIPLE, sorted_cards, Card.new(Card.Suit.SPADE, base_rank).get_weight(current_level))
	
	# 四大天王（特殊检查，最高优先级）
	if count == 4:
		var four_jokers = check_four_jokers(sorted_cards)
		if four_jokers.type == PatternType.FOUR_JOKERS:
			return four_jokers
	
	# 炸弹（4张或更多相同点数）
	if count >= 4:
		if are_same_rank_with_wild(sorted_cards):
			var base_rank = get_base_rank_from_wilds(sorted_cards)
			return CardPattern.new(PatternType.BOMB, sorted_cards, Card.new(Card.Suit.SPADE, base_rank).get_weight(current_level))
	
	# 三带二
	if count == 5:
		var triple_pair_pattern = check_triple_pair_with_wild(sorted_cards, current_level)
		if triple_pair_pattern.type != PatternType.INVALID:
			return triple_pair_pattern
	
	# 钢板（两组三张，点数连续）
	if count == 6:
		var steel_pattern = check_steel_plate(sorted_cards, current_level)
		if steel_pattern.type != PatternType.INVALID:
			return steel_pattern
	
	# 连对（木板，至少3对连续的对子）
	if count >= 6 and count % 2 == 0:
		var pair_straight = check_pair_straight(sorted_cards, current_level)
		if pair_straight.type != PatternType.INVALID:
			return pair_straight
	
	# 顺子（仅限5张）
	if count == 5:
		# 先检查同花顺
		var flush_pattern = check_straight_flush(sorted_cards, current_level)
		if flush_pattern.type != PatternType.INVALID:
			return flush_pattern
		
		# 再检查普通顺子
		var straight_pattern = check_straight(sorted_cards, current_level)
		if straight_pattern.type != PatternType.INVALID:
			return straight_pattern
	
	return CardPattern.new(PatternType.INVALID, sorted_cards)

# 检查是否是顺子（策划案规定：仅限5张连续单牌）
static func check_straight(sorted_cards: Array[Card], current_level: int) -> CardPattern:
	# 顺子必须是5张
	if sorted_cards.size() != 5:
		return CardPattern.new(PatternType.INVALID, [])
	
	# 分离癞子牌和普通牌
	var wild_cards = []
	var normal_cards = []
	
	for card in sorted_cards:
		# 移除王和级牌，顺子不能包含它们
		if card.rank == Card.Rank.SMALL_JOKER or card.rank == Card.Rank.BIG_JOKER or card.rank == current_level:
			return CardPattern.new(PatternType.INVALID, [])
		
		if card.rank == Card.Rank.WILD_X:
			wild_cards.append(card)
		else:
			normal_cards.append(card)
	
	# 没有癞子的简单情况
	if wild_cards.is_empty():
		# 检查是否有重复的牌（顺子必须是单牌）
		for i in range(1, normal_cards.size()):
			if normal_cards[i].rank == normal_cards[i-1].rank:
				return CardPattern.new(PatternType.INVALID, [])
		
		# 检查是否连续
		for i in range(1, normal_cards.size()):
			if normal_cards[i].rank != normal_cards[i-1].rank - 1:
				return CardPattern.new(PatternType.INVALID, [])
		
		# 特殊处理：A可作1（组成A-2-3-4-5）或13（组成10-J-Q-K-A），不可组成J-Q-K-A-2
		var has_ace = false
		var has_two = false
		var _has_king = false
		var has_jack = false
		
		for card in normal_cards:
			if card.rank == Card.Rank.ACE:
				has_ace = true
			if card.rank == Card.Rank.TWO:
				has_two = true
			if card.rank == Card.Rank.KING:
				_has_king = true
			if card.rank == Card.Rank.JACK:
				has_jack = true
		
		# 不允许J-Q-K-A-2这样的环绕顺子
		if has_ace and has_two and has_jack:
			return CardPattern.new(PatternType.INVALID, [])
		
		return CardPattern.new(PatternType.STRAIGHT, sorted_cards, sorted_cards[0].get_weight(current_level))
	
	# 有癞子的情况
	if normal_cards.is_empty():
		# 全是癞子点数，无法判断是否是顺子
		return CardPattern.new(PatternType.INVALID, [])
	
	# 检查普通牌是否有重复
	for i in range(1, normal_cards.size()):
		if normal_cards[i].rank == normal_cards[i-1].rank:
			return CardPattern.new(PatternType.INVALID, [])
	
	# 检查癞子能否填充空缺形成顺子
	var min_rank = normal_cards[normal_cards.size() - 1].rank  # 最小点数
	var max_rank = normal_cards[0].rank  # 最大点数
	
	# 计算点数范围
	var rank_range = max_rank - min_rank + 1
	
	# 范围必须正好是5（包含癞子填充的空位）
	if rank_range > 5:
		return CardPattern.new(PatternType.INVALID, [])
	
	# 计算需要的癞子数
	var needed_wilds = rank_range - normal_cards.size()
	if needed_wilds != wild_cards.size():
		return CardPattern.new(PatternType.INVALID, [])
	
	# 检查是否有非法的A-2环绕
	var has_ace = false
	var has_two = false
	for card in normal_cards:
		if card.rank == Card.Rank.ACE:
			has_ace = true
		if card.rank == Card.Rank.TWO:
			has_two = true
	
	if has_ace and has_two and max_rank - min_rank > 3:
		return CardPattern.new(PatternType.INVALID, [])
	
	return CardPattern.new(PatternType.STRAIGHT, sorted_cards, sorted_cards[0].get_weight(current_level))

# 检查是否是钢板（两组三张，点数连续）
static func check_steel_plate(sorted_cards: Array[Card], current_level: int) -> CardPattern:
	if sorted_cards.size() != 6:
		return CardPattern.new(PatternType.INVALID, [])
	
	# 统计每个点数的牌数
	var rank_count = {}
	for card in sorted_cards:
		var r = card.rank
		rank_count[r] = rank_count.get(r, 0) + 1
	
	# 必须有且仅有两种点数
	if rank_count.size() != 2:
		return CardPattern.new(PatternType.INVALID, [])
	
	# 两种点数都必须是3张
	var ranks = rank_count.keys()
	if rank_count[ranks[0]] != 3 or rank_count[ranks[1]] != 3:
		return CardPattern.new(PatternType.INVALID, [])
	
	# 检查两个点数是否连续
	# 按权重排序点数
	var rank1_weight = Card.new(Card.Suit.SPADE, ranks[0]).get_weight(current_level)
	var rank2_weight = Card.new(Card.Suit.SPADE, ranks[1]).get_weight(current_level)
	
	# 相差必须为1（连续）
	if abs(rank1_weight - rank2_weight) != 1:
		return CardPattern.new(PatternType.INVALID, [])
	
	# 返回钢板牌型，值为较大的那张牌的权重
	var max_weight = max(rank1_weight, rank2_weight)
	return CardPattern.new(PatternType.STEEL_PLATE, sorted_cards, max_weight)

# 检查是否是连对
static func check_pair_straight(sorted_cards: Array[Card], current_level: int) -> CardPattern:
	if sorted_cards.size() < 6 or sorted_cards.size() % 2 != 0:
		return CardPattern.new(PatternType.INVALID, [])
	
	# 检查每两张是否是对子
	for i in range(0, sorted_cards.size(), 2):
		if sorted_cards[i].rank != sorted_cards[i+1].rank:
			return CardPattern.new(PatternType.INVALID, [])
	
	# 检查对子是否连续
	for i in range(2, sorted_cards.size(), 2):
		if sorted_cards[i].rank != sorted_cards[i-2].rank - 1:
			return CardPattern.new(PatternType.INVALID, [])
	
	return CardPattern.new(PatternType.PAIR_STRAIGHT, sorted_cards, sorted_cards[0].get_weight(current_level))

# 检查是否是同花顺（策划案：5张同花色连续牌，可使用花色牌灵）
static func check_straight_flush(sorted_cards: Array[Card], current_level: int) -> CardPattern:
	# 同花顺必须是5张
	if sorted_cards.size() != 5:
		return CardPattern.new(PatternType.INVALID, [])
	
	# 检查是否同花（考虑癞子花色和花色牌灵）
	if not are_same_suit_with_wild(sorted_cards) and not are_same_suit_with_spirit(sorted_cards, true):
		return CardPattern.new(PatternType.INVALID, [])
	
	# 检查是否包含王牌
	for card in sorted_cards:
		if card.suit == Card.Suit.JOKER:
			return CardPattern.new(PatternType.INVALID, [])
	
	# 检查是否是顺子
	var straight = check_straight(sorted_cards, current_level)
	if straight.type == PatternType.STRAIGHT:
		return CardPattern.new(PatternType.STRAIGHT_FLUSH, sorted_cards, sorted_cards[0].get_weight(current_level))
	
	return CardPattern.new(PatternType.INVALID, [])

# 检查是否是四大天王（四张大小王）
static func check_four_jokers(sorted_cards: Array[Card]) -> CardPattern:
	if sorted_cards.size() != 4:
		return CardPattern.new(PatternType.INVALID, [])
	
	var joker_count = 0
	for card in sorted_cards:
		if card.suit == Card.Suit.JOKER:
			joker_count += 1
	
	if joker_count == 4:
		return CardPattern.new(PatternType.FOUR_JOKERS, sorted_cards, 10000)  # 最高权重
	
	return CardPattern.new(PatternType.INVALID, [])

# 比较两个牌型，返回true表示pattern1可以打过pattern2
# 策划案牌型强度：单张 < 对子 < 三张 < 三带二 < 三连对(木板) < 钢板 < 顺子 < 4张炸弹 < 5张炸弹 < 同花顺 < 6张及以上炸弹 < 四大天王
static func can_beat(pattern1: CardPattern, pattern2: CardPattern, _current_level: int) -> bool:
	# 如果pattern2是INVALID，说明是首次出牌，任何有效牌型都可以
	if pattern2.type == PatternType.INVALID:
		return pattern1.type != PatternType.INVALID
	
	# 获取牌型强度等级
	var strength1 = get_pattern_strength(pattern1)
	var strength2 = get_pattern_strength(pattern2)
	
	# 如果强度等级不同，直接比较强度
	if strength1 > strength2:
		return true
	elif strength1 < strength2:
		return false
	
	# 相同牌型才能比较大小
	if pattern1.type != pattern2.type:
		return false
	
	# 对于炸弹，先比长度，再比大小
	if pattern1.type == PatternType.BOMB:
		if pattern1.length != pattern2.length:
			return pattern1.length > pattern2.length
		return pattern1.value > pattern2.value
	
	# 长度必须相同（除炸弹外）
	if pattern1.length != pattern2.length:
		return false
	
	# 比较大小
	return pattern1.value > pattern2.value

# 获取牌型强度等级
static func get_pattern_strength(pattern: CardPattern) -> int:
	match pattern.type:
		PatternType.SINGLE:
			return 1
		PatternType.PAIR:
			return 2
		PatternType.TRIPLE:
			return 3
		PatternType.TRIPLE_PAIR:
			return 4
		PatternType.PAIR_STRAIGHT:
			return 5  # 木板
		PatternType.STEEL_PLATE:
			return 6  # 钢板
		PatternType.STRAIGHT:
			return 7  # 顺子
		PatternType.BOMB:
			# 炸弹的强度取决于张数
			if pattern.length == 4:
				return 8  # 4张炸弹
			elif pattern.length == 5:
				return 9  # 5张炸弹
			else:
				return 11  # 6张及以上炸弹
		PatternType.STRAIGHT_FLUSH:
			return 10  # 同花顺（介于5张炸弹和6张炸弹之间）
		PatternType.FOUR_JOKERS:
			return 12  # 四大天王（最强）
	return 0

# ===== 癞子牌/牌灵辅助函数 =====

# 检查牌组是否是同一点数（考虑癞子和数字牌灵，用于炸弹等）
static func are_same_rank_with_wild(cards: Array[Card]) -> bool:
	if cards.is_empty():
		return false
	
	# 找到第一个非癞子点数牌
	var base_rank: Card.Rank = Card.Rank.WILD_X
	for card in cards:
		if card.rank != Card.Rank.WILD_X:
			if base_rank == Card.Rank.WILD_X:
				base_rank = card.rank
			elif card.rank != base_rank:
				return false
	
	return true

# 检查牌组是否是同一点数（考虑牌灵，但牌灵不能用于炸弹）
static func are_same_rank_with_spirit(cards: Array[Card], allow_spirit: bool = true) -> bool:
	if cards.is_empty():
		return false
	
	# 找到第一个基础点数（非WILD_X且无数字牌灵或allow_spirit=false时）
	var base_rank: Card.Rank = Card.Rank.WILD_X
	for card in cards:
		# 如果是旧系统的WILD_X，跳过
		if card.rank == Card.Rank.WILD_X:
			continue
		
		# 如果是数字牌灵且允许，可以匹配任意点数
		if allow_spirit and card.spirit == Card.SpiritType.NUMBER_SPIRIT:
			continue
		
		# 普通牌，检查是否匹配
		if base_rank == Card.Rank.WILD_X:
			base_rank = card.rank
		elif card.rank != base_rank:
			return false
	
	return true

# 从包含癞子的牌组中获取基础点数
static func get_base_rank_from_wilds(cards: Array[Card]) -> Card.Rank:
	for card in cards:
		if card.rank != Card.Rank.WILD_X and card.spirit != Card.SpiritType.NUMBER_SPIRIT:
			return card.rank
	# 如果全是X点数或数字牌灵，返回第一张牌的点数
	return cards[0].rank

# 检查牌组是否是同一花色（考虑癞子）
static func are_same_suit_with_wild(cards: Array[Card]) -> bool:
	if cards.is_empty():
		return false
	
	# 找到第一个非癞子花色牌
	var base_suit: Card.Suit = Card.Suit.WILD_X
	for card in cards:
		if card.suit != Card.Suit.WILD_X:
			if base_suit == Card.Suit.WILD_X:
				base_suit = card.suit
			elif card.suit != base_suit:
				return false
	
	return true

# 检查牌组是否是同一花色（考虑花色牌灵，但牌灵不能用于炸弹）
static func are_same_suit_with_spirit(cards: Array[Card], allow_spirit: bool = true) -> bool:
	if cards.is_empty():
		return false
	
	# 找到第一个基础花色
	var base_suit: Card.Suit = Card.Suit.WILD_X
	for card in cards:
		# 如果是旧系统的WILD_X，跳过
		if card.suit == Card.Suit.WILD_X:
			continue
		
		# 如果是花色牌灵且允许，可以匹配任意花色
		if allow_spirit and card.spirit == Card.SpiritType.SUIT_SPIRIT:
			continue
		
		# 普通牌，检查是否匹配
		if base_suit == Card.Suit.WILD_X:
			base_suit = card.suit
		elif card.suit != base_suit:
			return false
	
	return true

# 从包含癞子的牌组中获取基础花色
static func get_base_suit_from_wilds(cards: Array[Card]) -> Card.Suit:
	for card in cards:
		if card.suit != Card.Suit.WILD_X and card.spirit != Card.SpiritType.SUIT_SPIRIT:
			return card.suit
	# 如果全是X花色或花色牌灵，返回第一张牌的花色
	return cards[0].suit

# 检查三带二（考虑癞子）
static func check_triple_pair_with_wild(sorted_cards: Array[Card], current_level: int) -> CardPattern:
	if sorted_cards.size() != 5:
		return CardPattern.new(PatternType.INVALID, [])
	
	# 统计每个真实点数的出现次数
	var rank_groups = {}  # {rank: [cards]}
	var wild_x_cards = []  # X点数的牌
	
	for card in sorted_cards:
		if card.rank == Card.Rank.WILD_X:
			wild_x_cards.append(card)
		else:
			if not rank_groups.has(card.rank):
				rank_groups[card.rank] = []
			rank_groups[card.rank].append(card)
	
	# 没有癞子时的简单情况
	if wild_x_cards.is_empty():
		if rank_groups.size() != 2:
			return CardPattern.new(PatternType.INVALID, [])
		
		var ranks = rank_groups.keys()
		var count1 = rank_groups[ranks[0]].size()
		var count2 = rank_groups[ranks[1]].size()
		
		if (count1 == 3 and count2 == 2) or (count1 == 2 and count2 == 3):
			var three_rank = ranks[0] if count1 == 3 else ranks[1]
			return CardPattern.new(PatternType.TRIPLE_PAIR, sorted_cards, Card.new(Card.Suit.SPADE, three_rank).get_weight(current_level))
		
		return CardPattern.new(PatternType.INVALID, [])
	
	# 有癞子的情况
	var wild_count = wild_x_cards.size()
	
	# 只有一种非癞子点数
	if rank_groups.size() == 1:
		var rank = rank_groups.keys()[0]
		var count = rank_groups[rank].size()
		# 需要组成3+2的形式
		if count + wild_count == 5:
			# 癞子可以填充到3或者2
			if count >= 2 or wild_count >= 2:
				return CardPattern.new(PatternType.TRIPLE_PAIR, sorted_cards, Card.new(Card.Suit.SPADE, rank).get_weight(current_level))
	
	# 有两种非癞子点数
	elif rank_groups.size() == 2:
		var ranks = rank_groups.keys()
		var count1 = rank_groups[ranks[0]].size()
		var count2 = rank_groups[ranks[1]].size()
		
		# 检查是否可以用癞子填充成3+2
		if (count1 <= 3 and count2 <= 2) or (count1 <= 2 and count2 <= 3):
			if count1 + count2 + wild_count == 5:
				var three_rank = ranks[0] if count1 >= count2 else ranks[1]
				return CardPattern.new(PatternType.TRIPLE_PAIR, sorted_cards, Card.new(Card.Suit.SPADE, three_rank).get_weight(current_level))
	
	return CardPattern.new(PatternType.INVALID, [])

