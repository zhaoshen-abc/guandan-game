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
		if sorted_cards[0].rank == sorted_cards[1].rank:
			return CardPattern.new(PatternType.PAIR, sorted_cards, sorted_cards[0].get_weight(current_level))
	
	# 三张
	if count == 3:
		if sorted_cards[0].rank == sorted_cards[1].rank and sorted_cards[1].rank == sorted_cards[2].rank:
			return CardPattern.new(PatternType.TRIPLE, sorted_cards, sorted_cards[0].get_weight(current_level))
	
	# 四大天王（特殊检查，最高优先级）
	if count == 4:
		var four_jokers = check_four_jokers(sorted_cards)
		if four_jokers.type == PatternType.FOUR_JOKERS:
			return four_jokers
	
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
	
	# 移除王和级牌，顺子不能包含它们
	var valid_cards = []
	for card in sorted_cards:
		if card.rank != Card.Rank.SMALL_JOKER and card.rank != Card.Rank.BIG_JOKER and card.rank != current_level:
			valid_cards.append(card)
	
	if valid_cards.size() != sorted_cards.size():
		return CardPattern.new(PatternType.INVALID, [])
	
	# 检查是否有重复的牌（顺子必须是单牌）
	for i in range(1, valid_cards.size()):
		if valid_cards[i].rank == valid_cards[i-1].rank:
			return CardPattern.new(PatternType.INVALID, [])
	
	# 检查是否连续
	for i in range(1, valid_cards.size()):
		if valid_cards[i].rank != valid_cards[i-1].rank - 1:
			return CardPattern.new(PatternType.INVALID, [])
	
	# 特殊处理：A可作1（组成A-2-3-4-5）或13（组成10-J-Q-K-A），不可组成J-Q-K-A-2
	# 检查是否是非法的环绕顺子
	var has_ace = false
	var has_two = false
	var _has_king = false
	var has_jack = false
	
	for card in valid_cards:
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

# 检查是否是同花顺（策划案：5张同花色连续牌）
static func check_straight_flush(sorted_cards: Array[Card], current_level: int) -> CardPattern:
	# 同花顺必须是5张
	if sorted_cards.size() != 5:
		return CardPattern.new(PatternType.INVALID, [])
	
	# 检查是否同花
	var first_suit = sorted_cards[0].suit
	for card in sorted_cards:
		if card.suit != first_suit or card.suit == Card.Suit.JOKER:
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

