extends Node
class_name Deck

# 创建两副牌
static func create_deck() -> Array[Card]:
	var cards: Array[Card] = []
	
	# 创建两副牌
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

# 发牌
static func deal(cards: Array[Card], num_players: int, cards_per_player: int) -> Array:
	var hands: Array = []
	for i in range(num_players):
		var hand: Array[Card] = []
		hands.append(hand)
	
	for i in range(cards_per_player * num_players):
		var player_index = i % num_players
		hands[player_index].append(cards[i])
	
	return hands

