extends Control

signal closed

@onready var title_label = $Panel/VBoxContainer/TitleLabel
@onready var stats_label = $Panel/VBoxContainer/StatsLabel
@onready var cards_container = $Panel/VBoxContainer/ScrollContainer/CardsContainer
@onready var close_button = $Panel/VBoxContainer/CloseButton

var card_buttons: Array[CardButton] = []

func _ready():
	close_button.pressed.connect(_on_close_pressed)

# 显示卡组预览
func show_deck(deck_config: Dictionary):
	visible = true
	display_deck_stats(deck_config)
	display_deck_cards_with_buttons(deck_config)

# 显示卡组统计
func display_deck_stats(deck_config: Dictionary):
	# 统计各点数的数量
	var rank_counts = {}
	for i in range(108):
		var card_data = deck_config.get(i, {"rank": (i % 13) + 2, "suit": int(i / 13) % 4})
		var rank = card_data["rank"]
		rank_counts[rank] = rank_counts.get(rank, 0) + 1
	
	# 统计炸弹数量（4张及以上同点数）
	var bomb_count = 0
	for rank in rank_counts:
		if rank_counts[rank] >= 4:
			bomb_count += 1
	
	# 统计顺子潜力（连续3张以上的点数）
	var consecutive_count = 0
	var sorted_ranks = rank_counts.keys()
	sorted_ranks.sort()
	var current_streak = 1
	for i in range(1, sorted_ranks.size()):
		if sorted_ranks[i] == sorted_ranks[i-1] + 1:
			current_streak += 1
		else:
			if current_streak >= 3:
				consecutive_count += 1
			current_streak = 1
	if current_streak >= 3:
		consecutive_count += 1
	
	stats_label.text = "总牌数: 108 | 潜在炸弹: %d | 顺子可能: %d+" % [bomb_count, consecutive_count]

# 显示卡组卡牌（使用CardButton，类似游戏中的手牌显示）
func display_deck_cards_with_buttons(deck_config: Dictionary):
	# 清除旧的卡牌按钮
	for btn in card_buttons:
		btn.queue_free()
	card_buttons.clear()
	
	# 创建所有Card对象
	var all_cards: Array[Card] = []
	for i in range(108):
		var card_data = deck_config.get(i, {"rank": (i % 13) + 2, "suit": int(i / 13) % 4, "spirit": Card.SpiritType.NONE})
		var card = Card.new(card_data["suit"] as Card.Suit, card_data["rank"] as Card.Rank)
		card.spirit = card_data.get("spirit", Card.SpiritType.NONE) as Card.SpiritType
		all_cards.append(card)
	
	# 按点数分组
	var rank_groups = {}
	for card in all_cards:
		var rank = card.rank
		if not rank_groups.has(rank):
			rank_groups[rank] = []
		rank_groups[rank].append(card)
	
	# 获取所有点数并排序（从大到小）
	var ranks = rank_groups.keys()
	ranks.sort_custom(func(a, b): 
		var card_a = Card.new(Card.Suit.SPADE, a)
		var card_b = Card.new(Card.Suit.SPADE, b)
		return Card.compare(card_a, card_b, 2)  # 使用默认level=2进行排序
	)
	
	# 计算卡牌位置（类似游戏中的手牌布局）
	const HORIZONTAL_SPACING = 90  # 不同点数之间的横向间距
	const VERTICAL_OVERLAP = 25    # 相同点数之间的纵向重叠
	
	# 计算所有卡牌组的总宽度
	var total_width = (ranks.size() - 1) * HORIZONTAL_SPACING + CardButton.CARD_WIDTH
	
	# 起始位置
	var start_x = 50.0
	var current_x = start_x
	
	# 为每组点数创建卡牌
	for rank in ranks:
		var cards = rank_groups[rank]
		
		# 按花色排序（让同花色的牌聚在一起）
		cards.sort_custom(func(a, b): return a.suit < b.suit)
		
		var current_y = 20.0
		for i in range(cards.size()):
			var card = cards[i]
			var card_btn = CardButton.new()
			card_btn.setup(card)
			
			# 设置位置（相同点数的牌竖着叠放）
			card_btn.position = Vector2(current_x, current_y)
			
			cards_container.add_child(card_btn)
			card_buttons.append(card_btn)
			
			# 下一张牌向下偏移（重叠显示）
			current_y += VERTICAL_OVERLAP
		
		# 下一组点数向右偏移
		current_x += HORIZONTAL_SPACING
	
	# 更新容器的最小尺寸以适应所有卡牌
	cards_container.custom_minimum_size = Vector2(total_width + 100, 500)

func get_rank_text(rank: int) -> String:
	match rank:
		Card.Rank.WILD_X: return "X"
		Card.Rank.TWO: return "2"
		Card.Rank.THREE: return "3"
		Card.Rank.FOUR: return "4"
		Card.Rank.FIVE: return "5"
		Card.Rank.SIX: return "6"
		Card.Rank.SEVEN: return "7"
		Card.Rank.EIGHT: return "8"
		Card.Rank.NINE: return "9"
		Card.Rank.TEN: return "10"
		Card.Rank.JACK: return "J"
		Card.Rank.QUEEN: return "Q"
		Card.Rank.KING: return "K"
		Card.Rank.ACE: return "A"
		_: return str(rank)

func get_suit_symbol(suit: int) -> String:
	match suit:
		Card.Suit.WILD_X: return "X"
		Card.Suit.SPADE: return "♠"
		Card.Suit.HEART: return "♥"
		Card.Suit.CLUB: return "♣"
		Card.Suit.DIAMOND: return "♦"
		_: return "?"

func _on_close_pressed():
	visible = false
	closed.emit()

