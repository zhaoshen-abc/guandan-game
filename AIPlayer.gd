extends Node
class_name AIPlayer

var hand: Array[Card] = []
var current_level: int = 2

func set_hand(cards: Array[Card]) -> void:
	hand = cards.duplicate()
	sort_hand()

func sort_hand() -> void:
	hand.sort_custom(func(a, b): return Card.compare(a, b, current_level))

# AI出牌逻辑
func play_cards(last_pattern: CardPattern) -> Array[Card]:
	if last_pattern.type == CardPattern.PatternType.INVALID:
		# 首次出牌，选择最小的单牌
		return play_first_turn()
	else:
		# 跟牌
		return play_follow(last_pattern)

# 首次出牌
func play_first_turn() -> Array[Card]:
	if hand.is_empty():
		return []
	
	# 尝试找最小的单牌
	var smallest_card = hand[hand.size() - 1]
	return [smallest_card]

# 跟牌
func play_follow(last_pattern: CardPattern) -> Array[Card]:
	# 尝试找到能打过对方的牌
	var best_play = find_best_play(last_pattern)
	
	if best_play.is_empty():
		return []  # 过牌
	
	return best_play

# 寻找最佳出牌
func find_best_play(last_pattern: CardPattern) -> Array[Card]:
	match last_pattern.type:
		CardPattern.PatternType.SINGLE:
			return find_bigger_single(last_pattern)
		CardPattern.PatternType.PAIR:
			return find_bigger_pair(last_pattern)
		CardPattern.PatternType.TRIPLE:
			return find_bigger_triple(last_pattern)
		CardPattern.PatternType.TRIPLE_PAIR:
			return find_bigger_triple_pair(last_pattern)
		CardPattern.PatternType.STRAIGHT:
			return find_bigger_straight(last_pattern)
		CardPattern.PatternType.PAIR_STRAIGHT:
			return find_bigger_pair_straight(last_pattern)
		CardPattern.PatternType.STEEL_PLATE:
			return find_bigger_steel_plate(last_pattern)
		CardPattern.PatternType.BOMB:
			return find_bigger_bomb(last_pattern)
		CardPattern.PatternType.STRAIGHT_FLUSH:
			return find_bigger_straight_flush(last_pattern)
	
	return []

# 找更大的单牌
func find_bigger_single(last_pattern: CardPattern) -> Array[Card]:
	for card in hand:
		var pattern = CardPattern.recognize([card], current_level)
		if CardPattern.can_beat(pattern, last_pattern, current_level):
			return [card]
	# 如果没有更大的单牌，尝试用炸弹
	return find_any_bomb()

# 找更大的对子
func find_bigger_pair(last_pattern: CardPattern) -> Array[Card]:
	for i in range(hand.size() - 1):
		if hand[i].rank == hand[i + 1].rank:
			var pattern = CardPattern.recognize([hand[i], hand[i + 1]], current_level)
			if CardPattern.can_beat(pattern, last_pattern, current_level):
				return [hand[i], hand[i + 1]]
	return find_any_bomb()

# 找更大的三张
func find_bigger_triple(last_pattern: CardPattern) -> Array[Card]:
	for i in range(hand.size() - 2):
		if hand[i].rank == hand[i + 1].rank and hand[i + 1].rank == hand[i + 2].rank:
			var pattern = CardPattern.recognize([hand[i], hand[i + 1], hand[i + 2]], current_level)
			if CardPattern.can_beat(pattern, last_pattern, current_level):
				return [hand[i], hand[i + 1], hand[i + 2]]
	return find_any_bomb()

# 找更大的三带二
func find_bigger_triple_pair(_last_pattern: CardPattern) -> Array[Card]:
	# 简化AI逻辑，直接尝试用炸弹
	return find_any_bomb()

# 找更大的顺子
func find_bigger_straight(_last_pattern: CardPattern) -> Array[Card]:
	# 简化AI逻辑，直接尝试用炸弹
	return find_any_bomb()

# 找更大的连对
func find_bigger_pair_straight(_last_pattern: CardPattern) -> Array[Card]:
	# 简化AI逻辑，直接尝试用炸弹
	return find_any_bomb()

# 找更大的钢板
func find_bigger_steel_plate(last_pattern: CardPattern) -> Array[Card]:
	# 统计每个点数的牌数
	var rank_groups = {}
	for card in hand:
		var r = card.rank
		if not rank_groups.has(r):
			rank_groups[r] = []
		rank_groups[r].append(card)
	
	# 寻找可以组成钢板的点数对
	var ranks_with_3 = []
	for r in rank_groups.keys():
		if rank_groups[r].size() >= 3:
			ranks_with_3.append(r)
	
	# 按权重排序
	ranks_with_3.sort_custom(func(a, b): 
		return Card.new(Card.Suit.SPADE, a).get_weight(current_level) > Card.new(Card.Suit.SPADE, b).get_weight(current_level)
	)
	
	# 尝试找到连续的两个点数
	for i in range(ranks_with_3.size() - 1):
		var rank1 = ranks_with_3[i]
		var rank2 = ranks_with_3[i + 1]
		
		var weight1 = Card.new(Card.Suit.SPADE, rank1).get_weight(current_level)
		var weight2 = Card.new(Card.Suit.SPADE, rank2).get_weight(current_level)
		
		# 检查是否连续
		if abs(weight1 - weight2) == 1:
			# 组成钢板
			var steel_cards: Array[Card] = []
			for j in range(3):
				steel_cards.append(rank_groups[rank1][j])
			for j in range(3):
				steel_cards.append(rank_groups[rank2][j])
			
			var pattern = CardPattern.recognize(steel_cards, current_level)
			if CardPattern.can_beat(pattern, last_pattern, current_level):
				return steel_cards
	
	# 如果没有更大的钢板，尝试用炸弹
	return find_any_bomb()

# 找更大的炸弹
func find_bigger_bomb(last_pattern: CardPattern) -> Array[Card]:
	var rank_groups = {}
	for card in hand:
		var r = card.rank
		if not rank_groups.has(r):
			rank_groups[r] = []
		rank_groups[r].append(card)
	
	for r in rank_groups.keys():
		var group = rank_groups[r]
		if group.size() >= 4:
			var bomb_cards: Array[Card] = []
			for i in range(4):
				bomb_cards.append(group[i])
			var pattern = CardPattern.recognize(bomb_cards, current_level)
			if CardPattern.can_beat(pattern, last_pattern, current_level):
				return bomb_cards
	
	var empty: Array[Card] = []
	return empty

# 找更大的同花顺
func find_bigger_straight_flush(_last_pattern: CardPattern) -> Array[Card]:
	# 简化AI逻辑
	return find_any_bomb()

# 找任意炸弹（最小的）
func find_any_bomb() -> Array[Card]:
	var rank_groups = {}
	for card in hand:
		var r = card.rank
		if not rank_groups.has(r):
			rank_groups[r] = []
		rank_groups[r].append(card)
	
	# 从最小的开始找
	var sorted_ranks = rank_groups.keys()
	sorted_ranks.sort()
	
	for r in sorted_ranks:
		var group = rank_groups[r]
		if group.size() >= 4:
			var bomb_cards: Array[Card] = []
			for i in range(4):
				bomb_cards.append(group[i])
			return bomb_cards
	
	var empty: Array[Card] = []
	return empty

# 移除已出的牌
func remove_cards(cards: Array[Card]) -> void:
	for card in cards:
		for i in range(hand.size()):
			if hand[i].rank == card.rank and hand[i].suit == card.suit:
				hand.remove_at(i)
				break

