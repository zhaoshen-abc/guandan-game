extends Control

signal modification_completed

@onready var title_label = $Panel/VBoxContainer/TitleLabel
@onready var description_label = $Panel/VBoxContainer/DescriptionLabel
@onready var cards_grid = $Panel/VBoxContainer/ScrollContainer/CardsGrid
@onready var selected_card_label = $Panel/VBoxContainer/SelectedCardLabel
@onready var rank_selector = $Panel/VBoxContainer/RankSelector
@onready var suit_selector = $Panel/VBoxContainer/SuitSelector
@onready var apply_button = $Panel/VBoxContainer/HBoxContainer/ApplyButton
@onready var skip_button = $Panel/VBoxContainer/HBoxContainer/SkipButton
@onready var remaining_label = $Panel/VBoxContainer/RemainingLabel

var deck_config: Dictionary = {}  # 卡组配置 {index: {rank, suit}}
var selected_card_index: int = -1
var modification_type: CardModification.ModificationType
var remaining_modifications: int = 0
var original_card_data: Dictionary = {}  # 记录原始卡牌数据用于单一维度验证

func _ready():
	apply_button.pressed.connect(_on_apply_pressed)
	skip_button.pressed.connect(_on_skip_pressed)
	
	# 设置点数选择器
	rank_selector.clear()
	for rank in range(Card.Rank.TWO, Card.Rank.ACE + 1):
		var rank_text = get_rank_text_static(rank)
		rank_selector.add_item(rank_text, rank)
	
	# 设置花色选择器
	suit_selector.clear()
	suit_selector.add_item("♠ 黑桃", Card.Suit.SPADE)
	suit_selector.add_item("♥ 红桃", Card.Suit.HEART)
	suit_selector.add_item("♣ 梅花", Card.Suit.CLUB)
	suit_selector.add_item("♦ 方片", Card.Suit.DIAMOND)

# 静态函数：获取点数文本
static func get_rank_text_static(rank: int) -> String:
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

# 显示调整界面
func show_modification(deck: Dictionary, mod_type: CardModification.ModificationType, count: int):
	visible = true
	deck_config = deck.duplicate(true)
	modification_type = mod_type
	remaining_modifications = count
	
	# 设置标题和描述（按照design2的规则）
	title_label.text = "卡组调整"
	description_label.text = "选择1张牌，只能修改花色或数字中的一项（单一维度变更）\n例如：梅花3→黑桃3（仅改花色）或 梅花3→梅花4（仅改数字）"
	
	update_remaining_label()
	display_deck()
	reset_selection()

# 显示卡组
func display_deck():
	# 清除旧的卡牌按钮
	for child in cards_grid.get_children():
		child.queue_free()
	
	# 按索引显示卡组（108张牌）
	for i in range(108):
		if not deck_config.has(i):
			continue  # 跳过不存在的卡牌
		var card_data = deck_config[i]
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(60, 80)
		
		var card_text = get_card_display_text(card_data["rank"], card_data["suit"])
		btn.text = card_text
		
		# 设置颜色
		if card_data["suit"] == Card.Suit.HEART or card_data["suit"] == Card.Suit.DIAMOND:
			btn.add_theme_color_override("font_color", Color.RED)
		
		btn.pressed.connect(_on_card_selected.bind(i))
		cards_grid.add_child(btn)

func get_card_display_text(rank: int, suit: int) -> String:
	var suit_text = ""
	match suit:
		Card.Suit.WILD_X: suit_text = "X"
		Card.Suit.SPADE: suit_text = "♠"
		Card.Suit.HEART: suit_text = "♥"
		Card.Suit.CLUB: suit_text = "♣"
		Card.Suit.DIAMOND: suit_text = "♦"
	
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
		_: rank_text = str(rank)
	
	return suit_text + rank_text

# 选择卡牌
func _on_card_selected(index: int):
	selected_card_index = index
	var card_data = deck_config[index]
	original_card_data = card_data.duplicate()  # 保存原始数据
	selected_card_label.text = "已选择: " + get_card_display_text(card_data["rank"], card_data["suit"])
	
	# 设置当前点数和花色
	for i in range(rank_selector.item_count):
		if rank_selector.get_item_id(i) == card_data["rank"]:
			rank_selector.selected = i
			break
	
	for i in range(suit_selector.item_count):
		if suit_selector.get_item_id(i) == card_data["suit"]:
			suit_selector.selected = i
			break
	
	apply_button.disabled = false

func reset_selection():
	selected_card_index = -1
	selected_card_label.text = "请选择要调整的牌"
	apply_button.disabled = true

# 应用调整
func _on_apply_pressed():
	if selected_card_index < 0:
		return
	
	var new_rank = rank_selector.get_item_id(rank_selector.selected)
	var new_suit = suit_selector.get_item_id(suit_selector.selected)
	
	# 检查单一维度变更规则
	var rank_changed = (new_rank != original_card_data["rank"])
	var suit_changed = (new_suit != original_card_data["suit"])
	
	# 如果花色和数字都改变了，或者都没改变，则不允许
	if (rank_changed and suit_changed) or (not rank_changed and not suit_changed):
		# 显示错误提示
		selected_card_label.text = "❌ 只能修改花色或数字中的一项！"
		selected_card_label.add_theme_color_override("font_color", Color.RED)
		await get_tree().create_timer(1.5).timeout
		selected_card_label.remove_theme_color_override("font_color")
		selected_card_label.text = "已选择: " + get_card_display_text(original_card_data["rank"], original_card_data["suit"])
		return
	
	# 应用调整
	deck_config[selected_card_index] = {"rank": new_rank, "suit": new_suit}
	
	# 减少剩余次数
	remaining_modifications -= 1
	update_remaining_label()
	
	# 刷新显示
	display_deck()
	reset_selection()
	
	# 如果没有剩余次数，自动完成
	if remaining_modifications <= 0:
		_on_skip_pressed()

func update_remaining_label():
	remaining_label.text = "剩余调整次数: %d" % remaining_modifications

# 跳过/完成
func _on_skip_pressed():
	visible = false
	modification_completed.emit(deck_config)

