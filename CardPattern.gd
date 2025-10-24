extends Node
class_name CardPattern

# 牌型枚举
enum PatternType {
	INVALID,      # 无效牌型
	SINGLE,       # 单牌
	PAIR,         # 对子
	TRIPLE,       # 三张
	TRIPLE_PAIR,  # 三带二
	STRAIGHT,     # 顺子（至少5张）
	PAIR_STRAIGHT,# 连对（至少3对）
	STEEL_PLATE,  # 钢板（两组三张，点数连续）
	BOMB,         # 炸弹（4张或更多）
	STRAIGHT_FLUSH# 同花顺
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
		if sorted_cards[0].rank == sorted_cards[1].rank:
			return CardPattern.new(PatternType.PAIR, sorted_cards, sorted_cards[0].get_weight(current_level))
	
	# 三张
	if count == 3:
		if sorted_cards[0].rank == sorted_cards[1].rank and sorted_cards[1].rank == sorted_cards[2].rank:
			return CardPattern.new(PatternType.TRIPLE, sorted_cards, sorted_cards[0].get_weight(current_level))
	
	# 炸弹（4张或更多相同点数）
	if count >= 4:
		var all_same = true
		for i in range(1, count):
			if sorted_cards[i].rank != sorted_cards[0].rank:
				all_same = false
				break
		if all_same:
			return CardPattern.new(PatternType.BOMB, sorted_cards, sorted_cards[0].get_weight(current_level))
	
	# 三带二
	if count == 5:
		var rank_count = {}
		for card in sorted_cards:
			var r = card.rank
			rank_count[r] = rank_count.get(r, 0) + 1
		
		if rank_count.size() == 2:
			var has_three = false
			var has_two = false
			var three_rank = 0
			for r in rank_count.keys():
				if rank_count[r] == 3:
					has_three = true
					three_rank = r
				elif rank_count[r] == 2:
					has_two = true
			
			if has_three and has_two:
				return CardPattern.new(PatternType.TRIPLE_PAIR, sorted_cards, Card.new(Card.Suit.SPADE, three_rank).get_weight(current_level))
	
	# 钢板（两组三张，点数连续）
	if count == 6:
		var steel_pattern = check_steel_plate(sorted_cards, current_level)
		if steel_pattern.type != PatternType.INVALID:
			return steel_pattern
	
	# 顺子（至少5张连续的牌）
	if count >= 5:
		var straight_pattern = check_straight(sorted_cards, current_level)
		if straight_pattern.type != PatternType.INVALID:
			return straight_pattern
	
	# 连对（至少3对连续的对子）
	if count >= 6 and count % 2 == 0:
		var pair_straight = check_pair_straight(sorted_cards, current_level)
		if pair_straight.type != PatternType.INVALID:
			return pair_straight
	
	# 同花顺
	if count >= 5:
		var flush_pattern = check_straight_flush(sorted_cards, current_level)
		if flush_pattern.type != PatternType.INVALID:
			return flush_pattern
	
	return CardPattern.new(PatternType.INVALID, sorted_cards)

# 检查是否是顺子
static func check_straight(sorted_cards: Array[Card], current_level: int) -> CardPattern:
	if sorted_cards.size() < 5:
		return CardPattern.new(PatternType.INVALID, [])
	
	# 移除王和级牌，顺子不能包含它们
	var valid_cards = []
	for card in sorted_cards:
		if card.rank != Card.Rank.SMALL_JOKER and card.rank != Card.Rank.BIG_JOKER and card.rank != current_level:
			valid_cards.append(card)
	
	if valid_cards.size() != sorted_cards.size():
		return CardPattern.new(PatternType.INVALID, [])
	
	# 检查是否连续
	for i in range(1, valid_cards.size()):
		if valid_cards[i].rank != valid_cards[i-1].rank - 1:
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

# 检查是否是同花顺
static func check_straight_flush(sorted_cards: Array[Card], current_level: int) -> CardPattern:
	if sorted_cards.size() < 5:
		return CardPattern.new(PatternType.INVALID, [])
	
	# 检查是否同花
	var first_suit = sorted_cards[0].suit
	for card in sorted_cards:
		if card.suit != first_suit:
			return CardPattern.new(PatternType.INVALID, [])
	
	# 检查是否是顺子
	var straight = check_straight(sorted_cards, current_level)
	if straight.type == PatternType.STRAIGHT:
		return CardPattern.new(PatternType.STRAIGHT_FLUSH, sorted_cards, sorted_cards[0].get_weight(current_level))
	
	return CardPattern.new(PatternType.INVALID, [])

# 比较两个牌型，返回true表示pattern1可以打过pattern2
static func can_beat(pattern1: CardPattern, pattern2: CardPattern, _current_level: int) -> bool:
	# 如果pattern2是INVALID，说明是首次出牌，任何有效牌型都可以
	if pattern2.type == PatternType.INVALID:
		return pattern1.type != PatternType.INVALID
	
	# 炸弹和同花顺特殊处理
	if pattern1.type == PatternType.BOMB or pattern1.type == PatternType.STRAIGHT_FLUSH:
		if pattern2.type == PatternType.BOMB or pattern2.type == PatternType.STRAIGHT_FLUSH:
			# 炸弹之间比较：先比牌型（同花顺>炸弹），再比长度，最后比大小
			if pattern1.type != pattern2.type:
				return pattern1.type == PatternType.STRAIGHT_FLUSH
			if pattern1.length != pattern2.length:
				return pattern1.length > pattern2.length
			return pattern1.value > pattern2.value
		else:
			return true  # 炸弹可以打任何非炸弹牌型（包括钢板）
	elif pattern2.type == PatternType.BOMB or pattern2.type == PatternType.STRAIGHT_FLUSH:
		return false  # 非炸弹（包括钢板）不能打炸弹
	
	# 相同牌型才能比较
	if pattern1.type != pattern2.type:
		return false
	
	# 长度必须相同（钢板固定6张）
	if pattern1.length != pattern2.length:
		return false
	
	# 比较大小
	return pattern1.value > pattern2.value

