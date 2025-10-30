extends Control

signal closed

@onready var title_label = $Panel/VBoxContainer/TitleLabel
@onready var stats_label = $Panel/VBoxContainer/StatsLabel
@onready var cards_container = $Panel/VBoxContainer/ScrollContainer/VBoxContainer
@onready var close_button = $Panel/VBoxContainer/CloseButton

func _ready():
	close_button.pressed.connect(_on_close_pressed)

# 显示卡组预览
func show_deck(deck_config: Dictionary):
	visible = true
	display_deck_stats(deck_config)
	display_deck_cards(deck_config)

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

# 显示卡组卡牌（按点数分组）
func display_deck_cards(deck_config: Dictionary):
	# 清除旧内容
	for child in cards_container.get_children():
		child.queue_free()
	
	# 按点数分组
	var rank_groups = {}
	for i in range(108):
		var card_data = deck_config.get(i, {"rank": (i % 13) + 2, "suit": int(i / 13) % 4})
		var rank = card_data["rank"]
		if not rank_groups.has(rank):
			rank_groups[rank] = []
		rank_groups[rank].append(card_data)
	
	# 按点数从大到小显示
	var sorted_ranks = rank_groups.keys()
	sorted_ranks.sort()
	sorted_ranks.reverse()
	
	for rank in sorted_ranks:
		var cards = rank_groups[rank]
		
		# 创建一个水平容器显示这个点数的所有牌
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 5)
		cards_container.add_child(hbox)
		
		# 点数标签
		var rank_label = Label.new()
		rank_label.text = get_rank_text(rank) + ":"
		rank_label.custom_minimum_size = Vector2(50, 0)
		rank_label.add_theme_font_size_override("font_size", 18)
		hbox.add_child(rank_label)
		
		# 统计花色
		var suit_counts = {
			Card.Suit.SPADE: 0,
			Card.Suit.HEART: 0,
			Card.Suit.CLUB: 0,
			Card.Suit.DIAMOND: 0
		}
		for card_data in cards:
			var suit = card_data["suit"]
			# 边界检查：确保花色值在有效范围内
			if suit >= 0 and suit <= 3:
				suit_counts[suit] += 1
			else:
				# 无效花色值，记录警告并跳过
				push_warning("Invalid suit value: %d" % suit)
		
		# 显示花色数量
		for suit in [Card.Suit.SPADE, Card.Suit.HEART, Card.Suit.CLUB, Card.Suit.DIAMOND]:
			var count = suit_counts[suit]
			if count > 0:
				var suit_label = Label.new()
				suit_label.text = get_suit_symbol(suit) + "×" + str(count)
				suit_label.custom_minimum_size = Vector2(60, 0)
				suit_label.add_theme_font_size_override("font_size", 16)
				
				# 红色花色用红色
				if suit == Card.Suit.HEART or suit == Card.Suit.DIAMOND:
					suit_label.add_theme_color_override("font_color", Color.RED)
				
				hbox.add_child(suit_label)
		
		# 总数标签
		var total_label = Label.new()
		total_label.text = "（共%d张）" % cards.size()
		total_label.add_theme_font_size_override("font_size", 14)
		total_label.add_theme_color_override("font_color", Color.GRAY)
		hbox.add_child(total_label)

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

