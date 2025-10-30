extends Node
class_name Deck

# 创建两副牌（独立牌库，每个玩家有自己的2副牌）
static func create_deck() -> Array[Card]:
	var cards: Array[Card] = []
	
	# 创建两副牌（108张）
	for deck_index in range(2):
		# 每副牌52张 + 2张王
		for suit in [Card.Suit.SPADE, Card.Suit.HEART, Card.Suit.CLUB, Card.Suit.DIAMOND]:
			for rank in range(Card.Rank.TWO, Card.Rank.ACE + 1):
				cards.append(Card.new(suit, rank))
		
		# 添加大小王
		cards.append(Card.new(Card.Suit.JOKER, Card.Rank.SMALL_JOKER))
		cards.append(Card.new(Card.Suit.JOKER, Card.Rank.BIG_JOKER))
	
	return cards

# 洗牌
static func shuffle(cards: Array[Card]) -> void:
	cards.shuffle()

# 发牌（从独立牌库随机发牌）
# randomness: 随机范围参数，从牌堆最后N张中随机选择，默认50张（较大的随机性）
static func deal_from_deck(deck: Array[Card], cards_count: int, randomness: int = 50) -> Array[Card]:
	var hand: Array[Card] = []
	
	for i in range(min(cards_count, deck.size())):
		if deck.size() == 0:
			break
		
		# 计算实际随机范围（不超过剩余牌数）
		var actual_range = min(randomness, deck.size())
		
		# 从牌堆的最后actual_range张牌中随机选择一张
		var random_offset = randi() % actual_range
		var selected_index = deck.size() - 1 - random_offset
		
		# 取出选中的牌
		var selected_card = deck[selected_index]
		deck.remove_at(selected_index)
		hand.append(selected_card)
	
	return hand

# 创建玩家和AI的独立牌库
static func create_independent_decks() -> Dictionary:
	var player_deck = create_deck()
	var ai_deck = create_deck()
	
	shuffle(player_deck)
	shuffle(ai_deck)
	
	return {
		"player_deck": player_deck,
		"ai_deck": ai_deck
	}

# 调整炸弹生成概率（降低自然4张炸弹的概率到8%）
static func adjust_bomb_probability(deck: Array[Card], target_probability: float = 0.08):
	# 统计每个数字的牌数
	var rank_count = {}
	for card in deck:
		if card.rank != Card.Rank.SMALL_JOKER and card.rank != Card.Rank.BIG_JOKER:
			rank_count[card.rank] = rank_count.get(card.rank, 0) + 1
	
	# 找出有4张或以上的牌
	var bomb_ranks = []
	for rank in rank_count.keys():
		if rank_count[rank] >= 4:
			bomb_ranks.append(rank)
	
	# 如果炸弹过多，随机打散一些
	var current_bomb_count = bomb_ranks.size()
	var total_possible_ranks = 13  # 2到A共13种
	var current_probability = float(current_bomb_count) / float(total_possible_ranks)
	
	if current_probability > target_probability:
		# 需要打散一些炸弹
		var bombs_to_remove = int((current_probability - target_probability) * total_possible_ranks)
		
		for i in range(min(bombs_to_remove, bomb_ranks.size())):
			var rank_to_disperse = bomb_ranks[i]
			
			# 找到这个数字的所有牌
			var cards_with_rank = []
			for j in range(deck.size()):
				if deck[j].rank == rank_to_disperse:
					cards_with_rank.append(j)
			
			# 将其中一张改为相邻数字
			if cards_with_rank.size() >= 4:
				var card_index = cards_with_rank[randi() % cards_with_rank.size()]
				var new_rank = rank_to_disperse + 1 if rank_to_disperse < Card.Rank.ACE else rank_to_disperse - 1
				deck[card_index].rank = new_rank

