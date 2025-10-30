extends Node
class_name AIPlayer

var hand: Array[Card] = []
var current_level: int = 2
var difficulty: int = 5  # AI难度（1-10），影响决策质量
var can_use_steel_plate: bool = false  # 是否可以使用钢板
var can_use_triple_pair: bool = false  # 是否可以使用三连对
var has_guaranteed_bomb: bool = false  # 是否保证有炸弹

# AI类型
enum AIType {
	NORMAL,    # 普通AI
	ELITE,     # 精英AI
	BOSS       # BOSS AI
}

var ai_type: AIType = AIType.NORMAL

func set_hand(cards: Array[Card]) -> void:
	hand = cards.duplicate()
	sort_hand()

func sort_hand() -> void:
	hand.sort_custom(func(a, b): return Card.compare(a, b, current_level))

# 设置AI类型和难度
func set_ai_type(type: AIType) -> void:
	ai_type = type
	
	match type:
		AIType.NORMAL:
			difficulty = 3
			can_use_steel_plate = false
			can_use_triple_pair = false
			has_guaranteed_bomb = false
		AIType.ELITE:
			difficulty = 6
			can_use_steel_plate = true
			can_use_triple_pair = true
			has_guaranteed_bomb = false
		AIType.BOSS:
			difficulty = 9
			can_use_steel_plate = true
			can_use_triple_pair = true
			has_guaranteed_bomb = true

# 根据关卡配置AI
func configure_from_stage(stage: Stage) -> void:
	difficulty = stage.ai_difficulty
	can_use_steel_plate = stage.has_steel_plate
	can_use_triple_pair = stage.has_triple_pair
	
	# BOSS关保证有炸弹
	if stage.stage_type == Stage.StageType.BOSS:
		has_guaranteed_bomb = true
		ensure_bomb_in_hand()

# AI出牌逻辑（根据难度调整策略）
func play_cards(last_pattern: CardPattern) -> Array[Card]:
	# 解除上回合冻结的牌（注意：现在冻结由GameManager管理，这里只是清理）
	if has_meta("frozen_cards"):
		var frozen_cards = get_meta("frozen_cards")
		var count = 0
		if frozen_cards is Array:
			count = frozen_cards.size()
		elif frozen_cards is Dictionary:
			count = frozen_cards.size()
		if count > 0:
			print("[AI冻结] 清理 ", count, " 张牌的冻结记录")
		# 保持现有格式（由GameManager管理）
	
	if last_pattern.type == CardPattern.PatternType.INVALID:
		# 首次出牌
		return play_first_turn()
	else:
		# 跟牌
		return play_follow(last_pattern)

# 首次出牌（根据难度选择策略）
func play_first_turn() -> Array[Card]:
	var available_hand = get_available_hand()
	if available_hand.is_empty():
		return []
	
	# 新策略：优先出小牌，清理手牌
	# 1. 优先出最小的对子（清理对子）
	var smallest_pair = try_find_smallest_pair()
	if not smallest_pair.is_empty():
		return smallest_pair
	
	# 2. 如果手牌很少且有顺子，尝试打顺子快速出牌
	if available_hand.size() <= 10 and difficulty >= 5:
		var straight = try_find_smallest_straight()
		if not straight.is_empty():
			return straight
	
	# 3. 默认出最小的单牌
	var smallest_card = available_hand[available_hand.size() - 1]
	return [smallest_card]

# 尝试找到顺子（优先找小的）
func try_find_straight() -> Array[Card]:
	return try_find_smallest_straight()

# 尝试找到最小的顺子
func try_find_smallest_straight() -> Array[Card]:
	# 寻找5张连续的单牌，从小到大找
	var available_hand = get_available_hand()
	var sorted_hand = available_hand.duplicate()
	sorted_hand.sort_custom(func(a, b): return a.rank < b.rank)
	
	for i in range(sorted_hand.size() - 4):
		var potential_straight: Array[Card] = []
		potential_straight.append(sorted_hand[i])
		
		for j in range(1, 5):
			if i + j < sorted_hand.size() and sorted_hand[i + j].rank == sorted_hand[i].rank + j:
				potential_straight.append(sorted_hand[i + j])
			else:
				break
		
		if potential_straight.size() == 5:
			return potential_straight
	
	return []

# 尝试找到最小的对子
func try_find_smallest_pair() -> Array[Card]:
	# 从后往前找（后面是小牌）
	var available_hand = get_available_hand()
	available_hand.sort_custom(func(a, b): return Card.compare(a, b, current_level))
	
	for i in range(available_hand.size() - 2, -1, -1):
		if i + 1 < available_hand.size() and available_hand[i].rank == available_hand[i + 1].rank:
			return [available_hand[i], available_hand[i + 1]]
	return []

# 确保手牌中有炸弹（BOSS专用）
func ensure_bomb_in_hand() -> void:
	if not has_guaranteed_bomb:
		return
	
	# 统计每个数字的牌数
	var rank_count = {}
	for card in hand:
		if card.rank != Card.Rank.SMALL_JOKER and card.rank != Card.Rank.BIG_JOKER:
			rank_count[card.rank] = rank_count.get(card.rank, 0) + 1
	
	# 检查是否已经有炸弹
	var has_bomb = false
	for count in rank_count.values():
		if count >= 4:
			has_bomb = true
			break
	
	# 如果没有炸弹，创造一个
	if not has_bomb:
		# 找到数量最多的牌
		var max_count = 0
		var max_rank = Card.Rank.TWO
		for rank in rank_count.keys():
			if rank_count[rank] > max_count:
				max_count = rank_count[rank]
				max_rank = rank
		
		# 将其他牌改为这个数字（凑成4张）
		if max_count < 4:
			var cards_to_change = 4 - max_count
			for i in range(hand.size()):
				if cards_to_change <= 0:
					break
				if hand[i].rank != max_rank:
					hand[i].rank = max_rank
					cards_to_change -= 1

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
	var available_hand = get_available_hand()
	# 从小到大遍历，优先出小牌
	for i in range(available_hand.size() - 1, -1, -1):
		var card = available_hand[i]
		var pattern = CardPattern.recognize([card], current_level)
		if CardPattern.can_beat(pattern, last_pattern, current_level):
			# 如果这张牌太大（如A以上），并且手牌还很多，考虑是否值得出
			if should_play_card(card, last_pattern):
				return [card]
	# 如果没有合适的单牌，考虑是否用炸弹（只在必要时）
	if should_use_bomb(last_pattern):
		return find_any_bomb()
	return []

# 找更大的对子
func find_bigger_pair(last_pattern: CardPattern) -> Array[Card]:
	var available_hand = get_available_hand()
	# 从小到大遍历，优先出小对子
	for i in range(available_hand.size() - 2, -1, -1):
		if i + 1 < available_hand.size() and available_hand[i].rank == available_hand[i + 1].rank:
			var pattern = CardPattern.recognize([available_hand[i], available_hand[i + 1]], current_level)
			if CardPattern.can_beat(pattern, last_pattern, current_level):
				# 检查是否值得出这对牌
				if should_play_cards([available_hand[i], available_hand[i + 1]], last_pattern):
					return [available_hand[i], available_hand[i + 1]]
	# 考虑是否用炸弹
	if should_use_bomb(last_pattern):
		return find_any_bomb()
	return []

# 找更大的三张
func find_bigger_triple(last_pattern: CardPattern) -> Array[Card]:
	var available_hand = get_available_hand()
	# 从小到大遍历，优先出小三张
	for i in range(available_hand.size() - 3, -1, -1):
		if i + 2 < available_hand.size() and available_hand[i].rank == available_hand[i + 1].rank and available_hand[i + 1].rank == available_hand[i + 2].rank:
			var pattern = CardPattern.recognize([available_hand[i], available_hand[i + 1], available_hand[i + 2]], current_level)
			if CardPattern.can_beat(pattern, last_pattern, current_level):
				if should_play_cards([available_hand[i], available_hand[i + 1], available_hand[i + 2]], last_pattern):
					return [available_hand[i], available_hand[i + 1], available_hand[i + 2]]
	if should_use_bomb(last_pattern):
		return find_any_bomb()
	return []

# 找更大的三带二
func find_bigger_triple_pair(last_pattern: CardPattern) -> Array[Card]:
	var available_hand = get_available_hand()
	# 统计每个点数的牌数
	var rank_groups = {}
	for card in available_hand:
		var r = card.rank
		if not rank_groups.has(r):
			rank_groups[r] = []
		rank_groups[r].append(card)
	
	# 找所有的三张和对子
	var triples = []  # 存储 [rank, [card1, card2, card3]]
	var pairs = []    # 存储 [rank, [card1, card2]]
	
	for r in rank_groups.keys():
		var group = rank_groups[r]
		if group.size() >= 3:
			triples.append([r, [group[0], group[1], group[2]]])
			# 如果有5张，还可以再组一个对子
			if group.size() >= 5:
				pairs.append([r, [group[3], group[4]]])
		elif group.size() >= 2:
			pairs.append([r, [group[0], group[1]]])
	
	# 尝试组合三带二（从小到大尝试）
	triples.sort_custom(func(a, b): return a[0] < b[0])
	
	for triple in triples:
		var triple_rank = triple[0]
		var triple_cards = triple[1]
		
		# 尝试找一个对子配对（不能是同一个点数）
		for pair in pairs:
			var pair_rank = pair[0]
			var pair_cards = pair[1]
			
			# 对子和三张不能是同一个点数
			if pair_rank == triple_rank:
				continue
			
			# 组成三带二
			var triple_pair_cards: Array[Card] = []
			triple_pair_cards.append_array(triple_cards)
			triple_pair_cards.append_array(pair_cards)
			
			var pattern = CardPattern.recognize(triple_pair_cards, current_level)
			if CardPattern.can_beat(pattern, last_pattern, current_level):
				# 评估是否值得出
				if should_play_cards(triple_pair_cards, last_pattern):
					return triple_pair_cards
	
	# 没找到合适的三带二，考虑是否用炸弹
	if should_use_bomb(last_pattern):
		return find_any_bomb()
	return []

# 找更大的顺子
func find_bigger_straight(last_pattern: CardPattern) -> Array[Card]:
	var available_hand = get_available_hand()
	var sorted_hand = available_hand.duplicate()
	sorted_hand.sort_custom(func(a, b): return a.rank < b.rank)
	
	# 尝试找5张连续的牌（从小到大找）
	for i in range(sorted_hand.size() - 4):
		var potential_straight: Array[Card] = []
		var is_consecutive = true
		
		for j in range(5):
			if i + j >= sorted_hand.size():
				is_consecutive = false
				break
			
			if j == 0:
				potential_straight.append(sorted_hand[i])
			elif sorted_hand[i + j].rank == sorted_hand[i + j - 1].rank + 1:
				potential_straight.append(sorted_hand[i + j])
			else:
				is_consecutive = false
				break
		
		if is_consecutive and potential_straight.size() == 5:
			var pattern = CardPattern.recognize(potential_straight, current_level)
			if CardPattern.can_beat(pattern, last_pattern, current_level):
				# 评估是否值得出这个顺子
				if should_play_cards(potential_straight, last_pattern):
					return potential_straight
	
	# 没找到合适的顺子，考虑是否用炸弹
	if should_use_bomb(last_pattern):
		return find_any_bomb()
	return []

# 找更大的连对
func find_bigger_pair_straight(last_pattern: CardPattern) -> Array[Card]:
	# 检查AI是否可以使用三连对
	if not can_use_triple_pair:
		return find_any_bomb()
	
	var available_hand = get_available_hand()
	# 寻找连续的对子（先整理手牌，从小到大）
	var sorted_hand = available_hand.duplicate()
	sorted_hand.sort_custom(func(a, b): return a.rank < b.rank)
	
	var pairs: Array = []  # 存储 [rank, card1, card2]
	
	var i = 0
	while i < sorted_hand.size() - 1:
		if sorted_hand[i].rank == sorted_hand[i + 1].rank:
			pairs.append([sorted_hand[i].rank, sorted_hand[i], sorted_hand[i + 1]])
			i += 2
		else:
			i += 1
	
	# 需要的对子数量
	var needed_pairs = int(last_pattern.length / 2.0)
	
	# 尝试找到连续的对子（从小到大找）
	for start_idx in range(pairs.size() - needed_pairs + 1):
		var is_consecutive = true
		for j in range(1, needed_pairs):
			if pairs[start_idx + j][0] != pairs[start_idx + j - 1][0] + 1:
				is_consecutive = false
				break
		
		if is_consecutive:
			# 组成连对
			var pair_straight_cards: Array[Card] = []
			for j in range(needed_pairs):
				pair_straight_cards.append(pairs[start_idx + j][1])
				pair_straight_cards.append(pairs[start_idx + j][2])
			
			var pattern = CardPattern.recognize(pair_straight_cards, current_level)
			if CardPattern.can_beat(pattern, last_pattern, current_level):
				# 评估是否值得出
				if should_play_cards(pair_straight_cards, last_pattern):
					return pair_straight_cards
	
	# 没找到合适的连对，考虑是否用炸弹
	if should_use_bomb(last_pattern):
		return find_any_bomb()
	return []

# 找更大的钢板
func find_bigger_steel_plate(last_pattern: CardPattern) -> Array[Card]:
	# 检查AI是否可以使用钢板
	if not can_use_steel_plate:
		if should_use_bomb(last_pattern):
			return find_any_bomb()
		return []
	
	var available_hand = get_available_hand()
	# 统计每个点数的牌数
	var rank_groups = {}
	for card in available_hand:
		var r = card.rank
		if not rank_groups.has(r):
			rank_groups[r] = []
		rank_groups[r].append(card)
	
	# 寻找可以组成钢板的点数对
	var ranks_with_3 = []
	for r in rank_groups.keys():
		if rank_groups[r].size() >= 3:
			ranks_with_3.append(r)
	
	# 按点数从小到大排序（优先出小钢板）
	ranks_with_3.sort_custom(func(a, b): return a < b)
	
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
				# 评估是否值得出钢板
				if should_play_cards(steel_cards, last_pattern):
					return steel_cards
	
	# 如果没有合适的钢板，考虑是否用炸弹
	if should_use_bomb(last_pattern):
		return find_any_bomb()
	return []

# 找更大的炸弹
func find_bigger_bomb(last_pattern: CardPattern) -> Array[Card]:
	var available_hand = get_available_hand()
	var rank_groups = {}
	for card in available_hand:
		var r = card.rank
		if not rank_groups.has(r):
			rank_groups[r] = []
		rank_groups[r].append(card)
	
	# 按点数从小到大排序，优先用小炸弹
	var sorted_ranks = rank_groups.keys()
	sorted_ranks.sort()
	
	for r in sorted_ranks:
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
	# 简化AI逻辑，同花顺太难找，考虑是否用炸弹
	if should_use_bomb(_last_pattern):
		return find_any_bomb()
	return []

# 找任意炸弹（最小的）
func find_any_bomb() -> Array[Card]:
	var available_hand = get_available_hand()
	var rank_groups = {}
	for card in available_hand:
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

# ========== 智能决策辅助函数 ==========

# 获取可用手牌（排除被冻结的牌）
func get_available_hand() -> Array[Card]:
	if not has_meta("frozen_cards"):
		return hand.duplicate()
	
	var frozen_cards = get_meta("frozen_cards")
	
	# 支持旧的Array格式和新的Dictionary格式
	var frozen_list = []
	if frozen_cards is Array:
		frozen_list = frozen_cards
	elif frozen_cards is Dictionary:
		frozen_list = frozen_cards.keys()
	else:
		return hand.duplicate()
	
	if frozen_list.is_empty():
		return hand.duplicate()
	
	var available: Array[Card] = []
	for card in hand:
		if not frozen_list.has(card):
			available.append(card)
	
	return available

# 判断是否应该出这张牌
func should_play_card(card: Card, last_pattern: CardPattern) -> bool:
	return should_play_cards([card], last_pattern)

# 判断是否应该出这些牌
func should_play_cards(cards: Array[Card], last_pattern: CardPattern) -> bool:
	# 如果手牌很少（<=5张），积极出牌
	if hand.size() <= 5:
		return true
	
	# 计算要出的牌中最大的牌
	var max_rank = Card.Rank.TWO
	for card in cards:
		if card.rank > max_rank:
			max_rank = card.rank
	
	# 如果能打过对方，且不是特别大的牌（2/小王/大王），就出
	# 这样可以避免AI过于保守
	if last_pattern.type != CardPattern.PatternType.INVALID:
		# 如果对方的牌也很大（>=Q），那我们可以稍微放宽限制
		var opponent_max_rank = Card.Rank.TWO
		for card in last_pattern.cards:
			if card.rank > opponent_max_rank:
				opponent_max_rank = card.rank
		
		# 如果对方出了Q或以上的牌，我们可以出A来压制
		if opponent_max_rank >= Card.Rank.QUEEN:
			if max_rank <= Card.Rank.ACE:
				return true
	
	# 如果手牌很多（>=20张），保守一些
	if hand.size() >= 20:
		# 只出小于K的牌
		if max_rank >= Card.Rank.KING:
			return false
		return true
	
	# 中等手牌数量（6-19张），只拒绝特别大的牌（2及以上）
	if max_rank >= Card.Rank.TWO:
		return false
	
	return true

# 判断是否应该使用炸弹
func should_use_bomb(_last_pattern: CardPattern) -> bool:
	# 如果手牌很少（<=3张），可以用炸弹一举拿下
	if hand.size() <= 3:
		return true
	
	# 如果手牌较少（<=8张），可以考虑用炸弹
	if hand.size() <= 8:
		# 根据难度决定
		return difficulty >= 5
	
	# 手牌多时，尽量不用炸弹
	return false

# 评估牌的价值（用于决策）
func evaluate_card_value(card: Card) -> int:
	# 基础价值根据点数
	var base_value = int(card.rank)
	
	# 大小王价值最高
	if card.rank == Card.Rank.BIG_JOKER:
		return 100
	if card.rank == Card.Rank.SMALL_JOKER:
		return 90
	
	# A和2价值较高
	if card.rank == Card.Rank.ACE:
		return 80
	if card.rank == Card.Rank.TWO:
		return 75
	
	# K和Q价值中等偏高
	if card.rank == Card.Rank.KING:
		return 70
	if card.rank == Card.Rank.QUEEN:
		return 65
	
	# 其他牌按点数
	return base_value * 5

