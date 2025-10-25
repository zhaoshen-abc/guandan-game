extends Node
class_name CardModification

# 调整类型枚举
enum ModificationType {
	SINGLE,        # 单牌调整 - 改1张牌的数字或花色
	COMBO,         # 组合调整 - 改2张牌的数字或花色
	STRAIGHT_BOOST # 顺子强化 - 选3张连贯牌，补全5张顺子
}

# 修改记录
class ModificationRecord:
	var card_index: int
	var original_rank: Card.Rank = Card.Rank.TWO
	var original_suit: Card.Suit = Card.Suit.SPADE
	var new_rank: Card.Rank = Card.Rank.TWO
	var new_suit: Card.Suit = Card.Suit.SPADE
	
	func _init(idx: int, o_rank: Card.Rank, o_suit: Card.Suit, n_rank: Card.Rank, n_suit: Card.Suit):
		card_index = idx
		original_rank = o_rank
		original_suit = o_suit
		new_rank = n_rank
		new_suit = n_suit

var modification_type: ModificationType
var modifications_used: int = 0
var max_modifications_per_game: int = 3  # 每局最多3张牌经永久调整

# 记录已修改的牌
var modified_cards: Array[ModificationRecord] = []

func _init():
	pass

# 检查是否可以进行调整
func can_modify(hand: Array[Card], mod_type: ModificationType) -> bool:
	# 检查是否达到每局修改上限
	if modifications_used >= max_modifications_per_game:
		return false
	
	match mod_type:
		ModificationType.SINGLE:
			return hand.size() > 0
		ModificationType.COMBO:
			return hand.size() >= 2
		ModificationType.STRAIGHT_BOOST:
			return hand.size() >= 3
	
	return false

# 单牌调整
func modify_single_card(hand: Array[Card], card_index: int, new_rank: int = -1, new_suit: int = -1) -> bool:
	if card_index < 0 or card_index >= hand.size():
		return false
	
	var card = hand[card_index]
	var original_rank = card.rank
	var original_suit = card.suit
	
	# 调整数字（向连贯方向）
	if new_rank != -1:
		var target_rank = new_rank as Card.Rank
		# 检查调整后同一数字手牌是否≤3张
		var same_rank_count = count_same_rank(hand, target_rank)
		if same_rank_count >= 3:
			return false
		
		card.rank = target_rank
	
	# 调整花色（仅用于组顺子）
	if new_suit != -1:
		var target_suit = new_suit as Card.Suit
		if target_suit != Card.Suit.JOKER:
			card.suit = target_suit
	
	# 记录修改
	var record = ModificationRecord.new(card_index, original_rank, original_suit, card.rank, card.suit)
	modified_cards.append(record)
	modifications_used += 1
	
	return true

# 组合调整
func modify_combo_cards(hand: Array[Card], card_indices: Array[int], new_rank: int = -1, new_suit: int = -1) -> bool:
	if card_indices.size() != 2:
		return false
	
	for idx in card_indices:
		if idx < 0 or idx >= hand.size():
			return false
	
	# 不可改为同一数字
	if new_rank != -1:
		var _card1 = hand[card_indices[0]]
		var _card2 = hand[card_indices[1]]
		var target_rank = new_rank as Card.Rank
		
		# 检查是否会导致同数字牌过多
		var same_rank_count = count_same_rank(hand, target_rank)
		if same_rank_count >= 2:
			return false
	
	# 统一数字（连贯方向）或花色
	for i in range(card_indices.size()):
		var idx = card_indices[i]
		var card = hand[idx]
		var original_rank = card.rank
		var original_suit = card.suit
		
		if new_rank != -1 and i == 0:
			card.rank = new_rank as Card.Rank
		elif new_rank != -1 and i == 1:
			# 第二张牌改为连贯数字
			var target_rank = new_rank as Card.Rank
			var next_rank_value = (target_rank + 1) if target_rank < Card.Rank.ACE else (target_rank - 1)
			card.rank = next_rank_value as Card.Rank
		
		if new_suit != -1:
			var target_suit = new_suit as Card.Suit
			if target_suit != Card.Suit.JOKER:
				card.suit = target_suit
		
		var record = ModificationRecord.new(idx, original_rank, original_suit, card.rank, card.suit)
		modified_cards.append(record)
	
	modifications_used += min(2, max_modifications_per_game - modifications_used)
	
	return true

# 顺子强化调整
func modify_straight_boost(hand: Array[Card], card_indices: Array[int], deck: Array[Card]) -> bool:
	if card_indices.size() < 3:
		return false
	
	# 检查是否是3张连贯牌
	var cards_to_boost: Array[Card] = []
	for idx in card_indices:
		if idx < 0 or idx >= hand.size():
			return false
		cards_to_boost.append(hand[idx])
	
	# 排序检查连贯性
	cards_to_boost.sort_custom(func(a, b): return a.rank < b.rank)
	
	for i in range(1, cards_to_boost.size()):
		if cards_to_boost[i].rank != cards_to_boost[i-1].rank + 1:
			return false
	
	# 从牌堆补充2张延伸数
	if deck.size() < 2:
		return false
	
	var min_rank = cards_to_boost[0].rank
	var max_rank = cards_to_boost[cards_to_boost.size() - 1].rank
	var target_suit = cards_to_boost[0].suit
	
	# 补充低位牌
	if deck.size() > 0 and min_rank > Card.Rank.TWO:
		var low_card = deck.pop_back()
		low_card.rank = min_rank - 1
		low_card.suit = target_suit
		hand.append(low_card)
	
	# 补充高位牌
	if deck.size() > 0 and max_rank < Card.Rank.ACE:
		var high_card = deck.pop_back()
		high_card.rank = max_rank + 1
		high_card.suit = target_suit
		hand.append(high_card)
	
	# 统一花色
	for card in cards_to_boost:
		card.suit = target_suit
	
	modifications_used += 1
	
	return true

# 统计手牌中同一数字的牌数
func count_same_rank(hand: Array[Card], rank: Card.Rank) -> int:
	var count = 0
	for card in hand:
		if card.rank == rank:
			count += 1
	return count

# 检查是否成功组成顺子（奖励额外摸牌）
func check_straight_formed(hand: Array[Card]) -> bool:
	# 简化检查：寻找5张连续的牌
	var sorted_hand = hand.duplicate()
	sorted_hand.sort_custom(func(a, b): return a.rank < b.rank)
	
	for i in range(sorted_hand.size() - 4):
		var is_straight = true
		for j in range(1, 5):
			if sorted_hand[i + j].rank != sorted_hand[i + j - 1].rank + 1:
				is_straight = false
				break
		
		if is_straight:
			return true
	
	return false

# 重置修改次数（新的一局）
func reset():
	modifications_used = 0
	modified_cards.clear()

