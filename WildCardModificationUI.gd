extends Control

signal wild_modification_completed(modified_deck: Dictionary)

@onready var title_label = $Panel/VBoxContainer/TitleLabel
@onready var description_label = $Panel/VBoxContainer/DescriptionLabel
@onready var cards_container = $Panel/VBoxContainer/ScrollContainer/CardsContainer
@onready var selected_card_label = $Panel/VBoxContainer/SelectedCardLabel
@onready var modify_rank_button = $Panel/VBoxContainer/ButtonsContainer/ModifyRankButton
@onready var modify_suit_button = $Panel/VBoxContainer/ButtonsContainer/ModifySuitButton
@onready var skip_button = $Panel/VBoxContainer/ButtonsContainer/SkipButton

var deck_data: Dictionary = {}  # 卡组数据 {index: {rank, suit, spirit}}
var displayed_cards: Array[int] = []  # 显示的10张牌的索引
var selected_card_index: int = -1

func _ready():
	modify_rank_button.pressed.connect(_on_modify_rank_pressed)
	modify_suit_button.pressed.connect(_on_modify_suit_pressed)
	skip_button.pressed.connect(_on_skip_pressed)

# 显示牌灵调整界面
func show_wild_modification(deck: Dictionary):
	visible = true
	deck_data = deck.duplicate(true)
	
	title_label.text = "牌灵赋予"
	description_label.text = "从下面10张牌中选择1张，为其赋予牌灵\n数字牌灵（红色三角）：可代替同花色不同数字的牌（除炸弹外）\n花色牌灵（蓝色三角）：可代替同数字不同花色的牌（除炸弹外）"
	
	# 更新按钮文本
	modify_rank_button.text = "赋予数字牌灵"
	modify_suit_button.text = "赋予花色牌灵"
	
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
		var card_data = deck_data.get(card_idx, {"rank": 2, "suit": 0, "spirit": Card.SpiritType.NONE})
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(80, 100)
		
		var card_text = get_card_display_text(card_data["rank"], card_data["suit"])
		
		# 添加牌灵指示
		var spirit_type = card_data.get("spirit", Card.SpiritType.NONE)
		if spirit_type == Card.SpiritType.NUMBER_SPIRIT:
			card_text += " 🔺"  # 红色三角指示
		elif spirit_type == Card.SpiritType.SUIT_SPIRIT:
			card_text += " 🔹"  # 蓝色菱形指示
		
		btn.text = card_text
		
		# 设置颜色
		if card_data["suit"] == Card.Suit.HEART or card_data["suit"] == Card.Suit.DIAMOND:
			btn.add_theme_color_override("font_color", Color.RED)
		elif card_data["suit"] == Card.Suit.WILD_X or card_data["rank"] == Card.Rank.WILD_X:
			btn.add_theme_color_override("font_color", Color.ORANGE)
		elif spirit_type != Card.SpiritType.NONE:
			btn.add_theme_color_override("font_color", Color(0.8, 0.5, 1.0))  # 紫色表示有牌灵
		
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
	
	# 检查是否已经有牌灵
	var current_spirit = card_data.get("spirit", Card.SpiritType.NONE)
	
	# 如果已经有牌灵，则不能再赋予
	if current_spirit != Card.SpiritType.NONE:
		modify_rank_button.disabled = true
		modify_suit_button.disabled = true
		selected_card_label.text += " （已有牌灵，无法再次赋予）"
	else:
		modify_rank_button.disabled = false
		modify_suit_button.disabled = false

func reset_selection():
	selected_card_index = -1
	selected_card_label.text = "请选择要赋予牌灵的卡牌"
	modify_rank_button.disabled = true
	modify_suit_button.disabled = true

# 赋予数字牌灵
func _on_modify_rank_pressed():
	if selected_card_index < 0:
		return
	
	var card_data = deck_data[selected_card_index]
	
	# 检查是否已经有牌灵
	if card_data.get("spirit", Card.SpiritType.NONE) != Card.SpiritType.NONE:
		selected_card_label.text = "❌ 该牌已经有牌灵，不能再次赋予！"
		selected_card_label.add_theme_color_override("font_color", Color.RED)
		await get_tree().create_timer(1.5).timeout
		selected_card_label.remove_theme_color_override("font_color")
		reset_selection()
		return
	
	# 赋予数字牌灵
	if not deck_data[selected_card_index].has("spirit"):
		deck_data[selected_card_index]["spirit"] = Card.SpiritType.NONE
	deck_data[selected_card_index]["spirit"] = Card.SpiritType.NUMBER_SPIRIT
	
	# 完成修改
	finish_modification()

# 赋予花色牌灵
func _on_modify_suit_pressed():
	if selected_card_index < 0:
		return
	
	var card_data = deck_data[selected_card_index]
	
	# 检查是否已经有牌灵
	if card_data.get("spirit", Card.SpiritType.NONE) != Card.SpiritType.NONE:
		selected_card_label.text = "❌ 该牌已经有牌灵，不能再次赋予！"
		selected_card_label.add_theme_color_override("font_color", Color.RED)
		await get_tree().create_timer(1.5).timeout
		selected_card_label.remove_theme_color_override("font_color")
		reset_selection()
		return
	
	# 赋予花色牌灵
	if not deck_data[selected_card_index].has("spirit"):
		deck_data[selected_card_index]["spirit"] = Card.SpiritType.NONE
	deck_data[selected_card_index]["spirit"] = Card.SpiritType.SUIT_SPIRIT
	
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

