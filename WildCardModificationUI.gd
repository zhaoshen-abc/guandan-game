extends Control

signal wild_modification_completed(modified_deck: Dictionary)

@onready var title_label = $Panel/VBoxContainer/TitleLabel
@onready var description_label = $Panel/VBoxContainer/DescriptionLabel
@onready var cards_container = $Panel/VBoxContainer/ScrollContainer/CardsContainer
@onready var selected_card_label = $Panel/VBoxContainer/SelectedCardLabel
@onready var modify_rank_button = $Panel/VBoxContainer/ButtonsContainer/ModifyRankButton
@onready var modify_suit_button = $Panel/VBoxContainer/ButtonsContainer/ModifySuitButton
@onready var skip_button = $Panel/VBoxContainer/ButtonsContainer/SkipButton

var deck_data: Dictionary = {}  # 卡组数据 {index: {rank, suit}}
var displayed_cards: Array[int] = []  # 显示的10张牌的索引
var selected_card_index: int = -1

func _ready():
	modify_rank_button.pressed.connect(_on_modify_rank_pressed)
	modify_suit_button.pressed.connect(_on_modify_suit_pressed)
	skip_button.pressed.connect(_on_skip_pressed)

# 显示癞子牌调整界面
func show_wild_modification(deck: Dictionary):
	visible = true
	deck_data = deck.duplicate(true)
	
	title_label.text = "癞子牌调整"
	description_label.text = "从下面10张牌中选择1张，将其数字或花色改为X（癞子）\n梅花X可作任意梅花使用，X5可作任意花色的5使用"
	
	# 随机选择10张牌显示
	select_random_cards()
	display_cards()
	reset_selection()

# 随机选择10张牌
func select_random_cards():
	displayed_cards.clear()
	
	# 获取所有可用的卡牌索引
	var available_indices = []
	for i in range(108):
		available_indices.append(i)
	
	# 随机选择10张
	available_indices.shuffle()
	for i in range(min(10, available_indices.size())):
		displayed_cards.append(available_indices[i])

# 显示卡牌
func display_cards():
	# 清除旧的按钮
	for child in cards_container.get_children():
		child.queue_free()
	
	# 创建卡牌按钮
	for card_idx in displayed_cards:
		var card_data = deck_data.get(card_idx, {"rank": 2, "suit": 0})
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(80, 100)
		
		var card_text = get_card_display_text(card_data["rank"], card_data["suit"])
		btn.text = card_text
		
		# 设置红色/黑色
		if card_data["suit"] == Card.Suit.HEART or card_data["suit"] == Card.Suit.DIAMOND:
			btn.add_theme_color_override("font_color", Color.RED)
		elif card_data["suit"] == Card.Suit.WILD_X or card_data["rank"] == Card.Rank.WILD_X:
			btn.add_theme_color_override("font_color", Color.ORANGE)
		
		btn.pressed.connect(_on_card_selected.bind(card_idx))
		cards_container.add_child(btn)

# 获取卡牌显示文本
func get_card_display_text(rank: int, suit: int) -> String:
	var suit_text = ""
	match suit:
		Card.Suit.WILD_X: suit_text = "X"
		Card.Suit.SPADE: suit_text = "♠"
		Card.Suit.HEART: suit_text = "♥"
		Card.Suit.CLUB: suit_text = "♣"
		Card.Suit.DIAMOND: suit_text = "♦"
		Card.Suit.JOKER: suit_text = ""
	
	var rank_text = ""
	match rank:
		Card.Rank.WILD_X: rank_text = "X"
		Card.Rank.TWO: rank_text = "2"
		Card.Rank.THREE: rank_text = "3"
		Card.Rank.FOUR: rank_text = "4"
		Card.Rank.FIVE: rank_text = "5"
		Card.Rank.SIX: rank_text = "6"
		Card.Rank.SEVEN: rank_text = "7"
		Card.Rank.EIGHT: rank_text = "8"
		Card.Rank.NINE: rank_text = "9"
		Card.Rank.TEN: rank_text = "10"
		Card.Rank.JACK: rank_text = "J"
		Card.Rank.QUEEN: rank_text = "Q"
		Card.Rank.KING: rank_text = "K"
		Card.Rank.ACE: rank_text = "A"
		Card.Rank.SMALL_JOKER: return "小王"
		Card.Rank.BIG_JOKER: return "大王"
		_: rank_text = str(rank)
	
	return suit_text + rank_text

# 选择卡牌
func _on_card_selected(index: int):
	selected_card_index = index
	var card_data = deck_data[index]
	selected_card_label.text = "已选择: " + get_card_display_text(card_data["rank"], card_data["suit"])
	
	# 检查是否已经是癞子牌
	var is_rank_wild = (card_data["rank"] == Card.Rank.WILD_X)
	var is_suit_wild = (card_data["suit"] == Card.Suit.WILD_X)
	
	# 如果点数已经是X，则不能再改点数为X
	modify_rank_button.disabled = is_rank_wild
	# 如果花色已经是X，则不能再改花色为X
	modify_suit_button.disabled = is_suit_wild
	
	# 如果两者都是X，则不能修改（虽然这种情况不应该出现）
	if is_rank_wild and is_suit_wild:
		modify_rank_button.disabled = true
		modify_suit_button.disabled = true

func reset_selection():
	selected_card_index = -1
	selected_card_label.text = "请选择要调整为癞子牌的卡牌"
	modify_rank_button.disabled = true
	modify_suit_button.disabled = true

# 将点数改为X
func _on_modify_rank_pressed():
	if selected_card_index < 0:
		return
	
	var card_data = deck_data[selected_card_index]
	
	# 检查花色是否已经是X
	if card_data["suit"] == Card.Suit.WILD_X:
		selected_card_label.text = "❌ 该牌花色已经是X，不能再将点数改为X！"
		selected_card_label.add_theme_color_override("font_color", Color.RED)
		await get_tree().create_timer(1.5).timeout
		selected_card_label.remove_theme_color_override("font_color")
		reset_selection()
		return
	
	# 修改点数为X
	deck_data[selected_card_index]["rank"] = Card.Rank.WILD_X
	
	# 完成修改
	finish_modification()

# 将花色改为X
func _on_modify_suit_pressed():
	if selected_card_index < 0:
		return
	
	var card_data = deck_data[selected_card_index]
	
	# 检查点数是否已经是X
	if card_data["rank"] == Card.Rank.WILD_X:
		selected_card_label.text = "❌ 该牌点数已经是X，不能再将花色改为X！"
		selected_card_label.add_theme_color_override("font_color", Color.RED)
		await get_tree().create_timer(1.5).timeout
		selected_card_label.remove_theme_color_override("font_color")
		reset_selection()
		return
	
	# 修改花色为X
	deck_data[selected_card_index]["suit"] = Card.Suit.WILD_X
	
	# 完成修改
	finish_modification()

# 完成修改
func finish_modification():
	visible = false
	wild_modification_completed.emit(deck_data)

# 跳过
func _on_skip_pressed():
	visible = false
	wild_modification_completed.emit(deck_data)

