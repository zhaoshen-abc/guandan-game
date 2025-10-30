extends Control

@onready var game_manager = $GameManager
@onready var background_image = $BackgroundImage
@onready var player_cards_container = $PlayerCardsContainer
@onready var ai_cards_container = $AICardsContainer
@onready var ai_cards_count_label = $AICardsCountLabel
@onready var debug_panel = $DebugPanel
var debug_show_ai_cards_button: Button
var gain_energy_button: Button
var reset_deck_button: Button
var get_modification_button: Button
var get_relic_button: Button
var add_coins_button: Button

# 金币显示UI
@onready var coin_display_label = $CoinDisplayLabel
@onready var deck_preview_button = $DeckPreviewButton
@onready var play_button = $PlayButton
@onready var pass_button = $PassButton
@onready var start_button = $StartButton
@onready var center_info_label = $CenterInfoLabel
@onready var last_played_label = $LastPlayedLabel
@onready var error_label = $ErrorLabel
@onready var game_over_panel = $GameOverPanel
@onready var winner_label = $GameOverPanel/WinnerLabel
@onready var restart_button = $GameOverPanel/RestartButton
@onready var quit_button = $GameOverPanel/QuitButton

# 武将选择UI
@onready var general_select_ui = $GeneralSelectUI

# 关卡选择UI
@onready var stage_select_ui = $StageSelectUI

# 奖励UI
@onready var reward_ui = $RewardUI

# 卡组调整UI
@onready var card_modification_ui = $CardModificationUI

# 癞子牌调整UI
@onready var wild_card_modification_ui = $WildCardModificationUI

# 卡组预览UI  
@onready var deck_preview_ui = $DeckPreviewUI

# 遗物显示UI
@onready var relic_display_ui = $RelicDisplayUI

# 存档选择UI
@onready var save_slot_ui = $SaveSlotUI

# 主菜单UI
@onready var main_menu_ui = $MainMenuUI

# 武将技能UI
@onready var general_info_panel = $GeneralInfoPanel
@onready var floating_text_container = $FloatingTextContainer

# 屏幕角落能量显示
@onready var energy_display_corner = $EnergyDisplayCorner
@onready var energy_value_corner = $EnergyDisplayCorner/VBoxContainer/EnergyValueCorner
@onready var energy_max_corner = $EnergyDisplayCorner/VBoxContainer/EnergyMaxCorner
@onready var general_portrait_small = $GeneralInfoPanel/VBoxContainer/GeneralPortraitSmall
@onready var general_avatar_label = $GeneralInfoPanel/VBoxContainer/GeneralAvatarLabel
@onready var passive_skill_label = $GeneralInfoPanel/VBoxContainer/PassiveSkillLabel
@onready var active_skill_button = $GeneralInfoPanel/VBoxContainer/ActiveSkillButton
@onready var skill_uses_label = $GeneralInfoPanel/VBoxContainer/SkillUsesLabel
@onready var energy_bar = $GeneralInfoPanel/VBoxContainer/EnergyBar
@onready var energy_value_label = $GeneralInfoPanel/VBoxContainer/EnergyDisplay/EnergyVBox/EnergyValueLabel
@onready var energy_max_label = $GeneralInfoPanel/VBoxContainer/EnergyDisplay/EnergyVBox/EnergyMaxLabel

# 花色进度UI
@onready var heart_bar = $"SuitProgressPanel_VBox_HeartRow#HeartBar"
@onready var heart_value_label = $"SuitProgressPanel_VBox_HeartRow#HeartValueLabel"
@onready var spade_bar = $"SuitProgressPanel_VBox_SpadeRow#SpadeBar"
@onready var spade_value_label = $"SuitProgressPanel_VBox_SpadeRow#SpadeValueLabel"
@onready var diamond_bar = $"SuitProgressPanel_VBox_DiamondRow#DiamondBar"
@onready var diamond_value_label = $"SuitProgressPanel_VBox_DiamondRow#DiamondValueLabel"
@onready var club_bar = $"SuitProgressPanel_VBox_ClubRow#ClubBar"
@onready var club_value_label = $"SuitProgressPanel_VBox_ClubRow#ClubValueLabel"

# 游戏日志UI
@onready var game_log_panel = $GameLogPanel
@onready var log_container = $GameLogPanel/VBox/ScrollContainer/LogContainer
@onready var log_scroll_container = $GameLogPanel/VBox/ScrollContainer

# 花色效果提示UI
@onready var suit_tooltip_panel = $SuitTooltipPanel
@onready var suit_tooltip_title = $SuitTooltipPanel/VBoxContainer/TitleLabel
@onready var suit_tooltip_description = $SuitTooltipPanel/VBoxContainer/DescriptionLabel

var card_buttons: Array[CardButton] = []
var ai_card_buttons: Array[CardButton] = []

# 调试模式：是否显示AI的牌面
var debug_show_ai_cards: bool = false

# 拖选相关变量
var is_dragging: bool = false
var drag_start_pos: Vector2 = Vector2.ZERO
var drag_end_pos: Vector2 = Vector2.ZERO

# 游戏日志相关
const MAX_LOG_ENTRIES = 50  # 最多保留的日志条数
var log_entries: Array = []  # 存储所有日志条目

func _ready():
	# 连接GameManager信号
	game_manager.game_started.connect(_on_game_started)
	game_manager.cards_dealt.connect(_on_cards_dealt)
	game_manager.turn_changed.connect(_on_turn_changed)
	game_manager.cards_played.connect(_on_cards_played)
	game_manager.game_over.connect(_on_game_over)
	game_manager.general_selected.connect(_on_general_selected)
	game_manager.stage_completed.connect(_on_stage_completed)
	game_manager.suit_progress_changed.connect(_on_suit_progress_changed)
	game_manager.suit_effect_triggered.connect(_on_suit_effect_triggered)
	
	# 连接按钮信号
	start_button.pressed.connect(_on_start_button_pressed)
	play_button.pressed.connect(_on_play_button_pressed)
	pass_button.pressed.connect(_on_pass_button_pressed)
	restart_button.pressed.connect(_on_restart_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	active_skill_button.pressed.connect(_on_active_skill_pressed)
	deck_preview_button.pressed.connect(_on_deck_preview_button_pressed)
	# 安全获取调试按钮，避免节点路径不同导致报错
	debug_show_ai_cards_button = get_node_or_null("DebugPanel/VBox/DebugShowAICardsButton")
	gain_energy_button = get_node_or_null("DebugPanel/VBox/GainEnergyButton")
	reset_deck_button = get_node_or_null("DebugPanel/VBox/ResetDeckButton")
	get_modification_button = get_node_or_null("DebugPanel/VBox/GetModificationButton")
	get_relic_button = get_node_or_null("DebugPanel/VBox/GetRelicButton")
	add_coins_button = get_node_or_null("DebugPanel/VBox/AddCoinsButton")
	
	if debug_show_ai_cards_button:
		debug_show_ai_cards_button.pressed.connect(_on_debug_show_ai_cards_pressed)
	else:
		push_warning("DebugShowAICardsButton not found under DebugPanel/VBox")
	if gain_energy_button:
		gain_energy_button.pressed.connect(_on_gain_energy_pressed)
	else:
		push_warning("GainEnergyButton not found under DebugPanel/VBox")
	if reset_deck_button:
		reset_deck_button.pressed.connect(_on_reset_deck_pressed)
	else:
		push_warning("ResetDeckButton not found under DebugPanel/VBox")
	if get_modification_button:
		get_modification_button.pressed.connect(_on_get_modification_pressed)
	else:
		push_warning("GetModificationButton not found under DebugPanel/VBox")
	if get_relic_button:
		get_relic_button.pressed.connect(_on_get_relic_pressed)
	else:
		push_warning("GetRelicButton not found under DebugPanel/VBox")
	if add_coins_button:
		add_coins_button.pressed.connect(_on_add_coins_pressed)
	else:
		push_warning("AddCoinsButton not found under DebugPanel/VBox")
	
	# 连接武将选择UI信号
	general_select_ui.general_confirmed.connect(_on_general_confirmed)
	
	# 连接关卡选择UI信号
	stage_select_ui.stage_selected.connect(_on_stage_selected)
	stage_select_ui.back_to_menu.connect(_on_stage_select_back)
	stage_select_ui.deck_preview_requested.connect(_on_deck_preview_requested)
	
	# 连接奖励UI信号
	reward_ui.continue_pressed.connect(_on_reward_continue)
	reward_ui.reward_claimed.connect(_on_reward_claimed)  # 连接奖励领取信号
	
	# 连接卡组调整UI信号
	card_modification_ui.modification_completed.connect(_on_modification_completed)
	
	# 连接癞子牌调整UI信号
	wild_card_modification_ui.wild_modification_completed.connect(_on_wild_modification_completed)
	
	# 连接卡组预览UI信号
	deck_preview_ui.closed.connect(_on_deck_preview_closed)
	
	# 连接遗物获得信号
	game_manager.relic_obtained.connect(_on_relic_obtained)
	
	# 连接能量获得信号
	game_manager.energy_gained.connect(_on_energy_gained)
	
	# 连接金币系统信号
	game_manager.coins_changed.connect(_on_coins_changed)
	game_manager.relic_sold.connect(_on_relic_sold)
	
	# 连接存档选择UI信号
	if save_slot_ui:
		save_slot_ui.save_selected.connect(_on_save_slot_selected)
		save_slot_ui.back_pressed.connect(_on_save_slot_back)
	
	# 连接主菜单UI信号
	if main_menu_ui:
		main_menu_ui.new_game_pressed.connect(_on_main_menu_new_game)
		main_menu_ui.continue_game_pressed.connect(_on_main_menu_continue)
		main_menu_ui.quit_pressed.connect(_on_main_menu_quit)
	
	# 设置遗物UI的GameManager引用
	if relic_display_ui:
		relic_display_ui.game_manager = game_manager
	
	# 加载背景图
	load_background_image()
	
	# 初始化UI - 显示主菜单
	show_main_menu()
	
	# 初始化遗物UI
	if relic_display_ui:
		relic_display_ui.update_relics(game_manager.player_relics)
	
	# 初始化花色进度UI
	initialize_suit_progress_ui()
	
	# 能量条已隐藏，只使用数字显示
	
	# 调试面板始终可见
	if debug_panel:
		debug_panel.visible = true
	
	# 初始化游戏日志
	if game_log_panel:
		game_log_panel.visible = false  # 初始隐藏，游戏开始后显示
	
	# 初始化金币显示
	update_coin_display()
	
	# 初始化花色效果提示
	setup_suit_tooltips()

func _input(event: InputEvent) -> void:
	if not player_cards_container.visible:
		return
	
	# 处理触摸屏拖选（长按拖动）和鼠标右键拖选
	if event is InputEventScreenTouch:
		# 触摸屏事件
		if event.pressed:
			# 开始触摸，启动长按检测
			is_dragging = false
			drag_start_pos = event.position
			drag_end_pos = event.position
			# 延迟启动拖选模式（避免与点击冲突）
			await get_tree().create_timer(0.3).timeout
			if drag_start_pos.distance_to(drag_end_pos) < 20:
				is_dragging = true
		else:
			# 结束触摸
			if is_dragging:
				is_dragging = false
				select_cards_in_rect()
				queue_redraw()
	
	elif event is InputEventScreenDrag:
		# 触摸拖动
		if is_dragging:
			drag_end_pos = event.position
			queue_redraw()
	
	elif event is InputEventMouseButton:
		# 鼠标右键拖选（桌面端）
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				is_dragging = true
				drag_start_pos = event.position
				drag_end_pos = event.position
			else:
				if is_dragging:
					is_dragging = false
					select_cards_in_rect()
					queue_redraw()
	
	elif event is InputEventMouseMotion:
		# 鼠标拖动
		if is_dragging:
			drag_end_pos = event.position
			queue_redraw()

func _draw() -> void:
	# 绘制拖选框
	if is_dragging:
		var rect = get_drag_rect()
		draw_rect(rect, Color(0.3, 0.6, 1.0, 0.2), true)
		draw_rect(rect, Color(0.3, 0.6, 1.0, 0.8), false, 2.0)

func get_drag_rect() -> Rect2:
	var min_x = min(drag_start_pos.x, drag_end_pos.x)
	var min_y = min(drag_start_pos.y, drag_end_pos.y)
	var max_x = max(drag_start_pos.x, drag_end_pos.x)
	var max_y = max(drag_start_pos.y, drag_end_pos.y)
	return Rect2(min_x, min_y, max_x - min_x, max_y - min_y)

func select_cards_in_rect() -> void:
	var drag_rect = get_drag_rect()
	
	# 检查拖选框是否太小（小于10像素认为是点击而非拖选）
	if drag_rect.size.x < 10 and drag_rect.size.y < 10:
		return
	
	# 遍历所有卡牌，检查是否在拖选范围内
	for btn in card_buttons:
		var card_global_pos = player_cards_container.global_position + btn.position
		var card_rect = Rect2(card_global_pos, Vector2(btn.CARD_WIDTH, btn.CARD_HEIGHT))
		
		# 如果卡牌与拖选框相交，则选中
		if drag_rect.intersects(card_rect):
			if btn.card not in game_manager.selected_cards:
				game_manager.toggle_card_selection(btn.card)
	
	update_card_selection()

func show_main_menu():
	"""显示主菜单"""
	start_button.visible = false
	play_button.visible = false
	pass_button.visible = false
	player_cards_container.visible = false
	ai_cards_count_label.visible = false
	center_info_label.visible = false
	last_played_label.visible = false
	error_label.visible = false
	game_over_panel.visible = false
	general_select_ui.visible = false
	stage_select_ui.visible = false
	general_info_panel.visible = false
	deck_preview_button.visible = false
	if relic_display_ui:
		relic_display_ui.visible = false
	if coin_display_label:
		coin_display_label.visible = false
	if energy_display_corner:
		energy_display_corner.visible = false
	if game_log_panel:
		game_log_panel.visible = false
	if save_slot_ui:
		save_slot_ui.visible = false
	
	# 显示主菜单UI
	if main_menu_ui:
		main_menu_ui.visible = true
		main_menu_ui.update_continue_button()

func show_save_slot_select():
	"""显示存档选择界面"""
	start_button.visible = false
	play_button.visible = false
	pass_button.visible = false
	player_cards_container.visible = false
	ai_cards_count_label.visible = false
	center_info_label.visible = false
	last_played_label.visible = false
	error_label.visible = false
	game_over_panel.visible = false
	general_select_ui.visible = false
	stage_select_ui.visible = false
	general_info_panel.visible = false
	deck_preview_button.visible = false
	if main_menu_ui:
		main_menu_ui.visible = false
	if relic_display_ui:
		relic_display_ui.visible = false
	if coin_display_label:
		coin_display_label.visible = false
	if energy_display_corner:
		energy_display_corner.visible = false
	if game_log_panel:
		game_log_panel.visible = false
	
	# 显示存档选择UI
	if save_slot_ui:
		save_slot_ui.visible = true
		save_slot_ui.refresh_slots()

func show_menu():
	start_button.visible = true
	play_button.visible = false
	pass_button.visible = false
	player_cards_container.visible = false
	ai_cards_count_label.visible = false
	center_info_label.visible = false
	last_played_label.visible = false
	error_label.visible = false
	game_over_panel.visible = false
	general_select_ui.visible = false
	stage_select_ui.visible = false
	general_info_panel.visible = false
	deck_preview_button.visible = false
	if save_slot_ui:
		save_slot_ui.visible = false
	if main_menu_ui:
		main_menu_ui.visible = false
	if relic_display_ui:
		relic_display_ui.visible = false
	if coin_display_label:
		coin_display_label.visible = false
	
	# 隐藏屏幕角落能量显示
	if energy_display_corner:
		energy_display_corner.visible = false
	
	# 隐藏游戏日志
	if game_log_panel:
		game_log_panel.visible = false

func show_general_select():
	start_button.visible = false
	play_button.visible = false
	pass_button.visible = false
	player_cards_container.visible = false
	ai_cards_count_label.visible = false
	center_info_label.visible = false
	last_played_label.visible = false
	error_label.visible = false
	game_over_panel.visible = false
	general_select_ui.visible = true
	stage_select_ui.visible = false
	general_info_panel.visible = false
	deck_preview_button.visible = false
	if save_slot_ui:
		save_slot_ui.visible = false
	if main_menu_ui:
		main_menu_ui.visible = false
	if relic_display_ui:
		relic_display_ui.visible = false
	if coin_display_label:
		coin_display_label.visible = false
	
	# 设置可用的武将
	general_select_ui.setup_generals(game_manager.unlocked_generals)

func show_stage_select():
	start_button.visible = false
	play_button.visible = false
	pass_button.visible = false
	player_cards_container.visible = false
	ai_cards_count_label.visible = false
	center_info_label.visible = false
	last_played_label.visible = false
	error_label.visible = false
	game_over_panel.visible = false
	general_select_ui.visible = false
	stage_select_ui.visible = true
	general_info_panel.visible = false
	if save_slot_ui:
		save_slot_ui.visible = false
	if main_menu_ui:
		main_menu_ui.visible = false
	if relic_display_ui:
		relic_display_ui.visible = true
	deck_preview_button.visible = false
	if coin_display_label:
		coin_display_label.visible = true
	
	# 设置关卡数据
	stage_select_ui.setup(game_manager.stage_manager)
	
	# 更新遗物UI
	update_relic_ui()

func show_game():
	start_button.visible = false
	play_button.visible = true
	pass_button.visible = true
	player_cards_container.visible = true
	ai_cards_count_label.visible = true
	center_info_label.visible = true
	last_played_label.visible = true
	error_label.visible = true
	error_label.text = ""
	game_over_panel.visible = false
	general_select_ui.visible = false
	stage_select_ui.visible = false
	general_info_panel.visible = true
	ai_cards_container.visible = false
	deck_preview_button.visible = true
	if relic_display_ui:
		relic_display_ui.visible = true
	if coin_display_label:
		coin_display_label.visible = true
	
	# 显示屏幕角落能量显示
	if energy_display_corner:
		energy_display_corner.visible = true
	
	# 显示游戏日志
	if game_log_panel:
		game_log_panel.visible = true
	
	# 更新武将技能UI
	update_general_ui()
	
	# 更新遗物UI
	update_relic_ui()

func _on_start_button_pressed():
	# 显示武将选择界面
	show_general_select()

func _on_game_started():
	show_game()
	center_info_label.text = "游戏开始！"
	
	# 重置花色进度UI
	initialize_suit_progress_ui()
	
	# 清空并初始化游戏日志
	clear_game_log()
	add_game_log("=== 游戏开始 ===", Color(0.5, 1, 0.5))

func _on_cards_dealt():
	ai_cards_container.visible = true
	update_player_cards()
	update_ai_cards()
	update_ai_cards_count()

func update_player_cards():
	# 清除旧的卡牌按钮
	for btn in card_buttons:
		btn.queue_free()
	card_buttons.clear()
	
	# 按点数分组
	var rank_groups = {}
	for card in game_manager.player_hand:
		var rank = card.rank
		if not rank_groups.has(rank):
			rank_groups[rank] = []
		rank_groups[rank].append(card)
	
	# 获取所有点数并排序（从大到小）
	var ranks = rank_groups.keys()
	ranks.sort_custom(func(a, b): 
		var card_a = Card.new(Card.Suit.SPADE, a)
		var card_b = Card.new(Card.Suit.SPADE, b)
		return Card.compare(card_a, card_b, game_manager.current_level)
	)
	
	# 计算卡牌位置
	const HORIZONTAL_SPACING = 90  # 不同点数之间的横向间距
	const VERTICAL_OVERLAP = 25    # 相同点数之间的纵向重叠
	
	# 计算所有卡牌组的总宽度
	var total_width = (ranks.size() - 1) * HORIZONTAL_SPACING + CardButton.CARD_WIDTH
	
	# 居中显示：计算起始X位置
	var container_width = get_viewport_rect().size.x
	var start_x = (container_width - total_width) / 2.0
	var current_x = start_x
	
	# 为每组点数创建卡牌
	for rank in ranks:
		var cards = rank_groups[rank]
		
		# 按花色排序（让同花色的牌聚在一起）
		cards.sort_custom(func(a, b): return a.suit < b.suit)
		
		var current_y = 0.0
		for i in range(cards.size()):
			var card = cards[i]
			var btn = CardButton.new()
			btn.setup(card)
			btn.card_clicked.connect(_on_card_clicked)
			
			# 设置位置（相同点数的牌竖着叠放）
			btn.position = Vector2(current_x, current_y)
			btn.base_y = current_y
			
			player_cards_container.add_child(btn)
			card_buttons.append(btn)
			
			# 下一张牌向下偏移（重叠显示）
			current_y += VERTICAL_OVERLAP
		
		# 下一组点数向右偏移
		current_x += HORIZONTAL_SPACING

func update_ai_cards_count():
	ai_cards_count_label.text = "AI剩余牌数: " + str(game_manager.ai_player.hand.size())

# 显示AI的牌
func update_ai_cards():
	# 清除旧的AI卡牌按钮
	for btn in ai_card_buttons:
		btn.queue_free()
	ai_card_buttons.clear()
	
	# 创建AI的牌显示
	var ai_hand = game_manager.ai_player.hand
	var card_width = 80
	var card_height = 100
	var overlap = 25  # 重叠宽度，每张牌只露出25px
	
	# 计算总宽度和起始位置
	var total_width = card_width + (ai_hand.size() - 1) * overlap
	var start_x = (get_viewport_rect().size.x - total_width) / 2.0
	
	for i in range(ai_hand.size()):
		var card = ai_hand[i]
		var btn = CardButton.new()
		btn.card = card
		btn.custom_minimum_size = Vector2(card_width, card_height)
		btn.size = Vector2(card_width, card_height)
		btn.position = Vector2(start_x + i * overlap, 0)
		
		# 如果是调试模式，显示牌面；否则显示牌背
		if debug_show_ai_cards:
			btn.set_show_back(false)  # 显示牌面
		else:
			btn.set_show_back(true)  # 显示牌背
		
		btn.update_display()
		
		ai_cards_container.add_child(btn)
		ai_card_buttons.append(btn)

# 调试按钮：切换AI牌的显示
func _on_debug_show_ai_cards_pressed():
	debug_show_ai_cards = not debug_show_ai_cards
	
	if debug_show_ai_cards:
		debug_show_ai_cards_button.text = "调试：隐藏AI牌"
	else:
		debug_show_ai_cards_button.text = "调试：显示AI牌"
	
	# 更新AI牌的显示
	update_ai_cards()

# 调试按钮：获得100能量
func _on_gain_energy_pressed():
	if not game_manager.current_general:
		return
	game_manager.current_general.add_energy(100)

	# 触发浮动文字
	game_manager.energy_gained.emit(100)
	# 刷新UI
	update_general_ui()

# 调试按钮：还原卡组到初始状态
func _on_reset_deck_pressed():
	game_manager.reset_deck_config()
	center_info_label.text = "卡组已还原到初始状态！"
	print("[调试] 卡组已还原到初始状态")

# 调试按钮：获得一次卡组调整机会
func _on_get_modification_pressed():
	# 设置一次单牌调整机会
	game_manager.pending_modifications = 1
	game_manager.pending_modification_type = CardModification.ModificationType.SINGLE
	
	# 显示卡组调整界面
	card_modification_ui.show_modification(
		game_manager.player_deck_config,
		game_manager.pending_modification_type,
		game_manager.pending_modifications
	)
	
	center_info_label.text = "获得一次卡组调整机会！"
	print("[调试] 获得一次卡组调整机会")

func _on_card_clicked(card: Card):
	game_manager.toggle_card_selection(card)
	update_card_selection()

func update_card_selection():
	for btn in card_buttons:
		var is_selected = btn.card in game_manager.selected_cards
		if btn.is_selected != is_selected:
			btn.set_selected(is_selected)

func _on_play_button_pressed():
	error_label.text = ""
	
	# 检查回合
	if game_manager.current_turn != 0:
		error_label.text = "错误：现在不是你的回合！"
		return
	
	# 检查是否选择了牌
	if game_manager.selected_cards.is_empty():
		error_label.text = "错误：请先选择要出的牌！"
		return
	
	# 检查牌型
	var pattern = CardPattern.recognize(game_manager.selected_cards, game_manager.current_level)
	if pattern.type == CardPattern.PatternType.INVALID:
		error_label.text = "错误：选择的牌型无效！"
		return
	
	# 如果上一次不是自己出的牌，需要检查是否能打过对方
	if game_manager.last_played_by != 0:
		if not CardPattern.can_beat(pattern, game_manager.last_pattern, game_manager.current_level):
			if game_manager.last_pattern.type == CardPattern.PatternType.INVALID:
				error_label.text = "错误：牌型识别失败！"
			else:
				error_label.text = "错误：无法打过上一手牌！需要：" + get_pattern_name(game_manager.last_pattern.type)
			return
	
	if game_manager.player_play_cards():
		update_player_cards()
		update_card_selection()
	else:
		error_label.text = "错误：出牌失败！"

func get_pattern_name(pattern_type: CardPattern.PatternType) -> String:
	match pattern_type:
		CardPattern.PatternType.SINGLE:
			return "单牌"
		CardPattern.PatternType.PAIR:
			return "对子"
		CardPattern.PatternType.TRIPLE:
			return "三张"
		CardPattern.PatternType.TRIPLE_PAIR:
			return "三带二"
		CardPattern.PatternType.STRAIGHT:
			return "顺子"
		CardPattern.PatternType.PAIR_STRAIGHT:
			return "连对"
		CardPattern.PatternType.STEEL_PLATE:
			return "钢板"
		CardPattern.PatternType.BOMB:
			return "炸弹"
		CardPattern.PatternType.STRAIGHT_FLUSH:
			return "同花顺"
		_:
			return "未知"

func _on_pass_button_pressed():
	game_manager.player_pass()

func _on_turn_changed(player_index: int):
	# 检查游戏是否已结束
	if game_manager.state == game_manager.GameState.GAME_OVER:
		return
	
	if player_index == 0:
		center_info_label.text = "你的回合"
		play_button.disabled = false
		pass_button.disabled = false
	else:
		center_info_label.text = "AI的回合"
		play_button.disabled = true
		pass_button.disabled = true
		# 延迟执行AI回合
		await get_tree().create_timer(1.0).timeout
		# 再次检查游戏状态（可能在等待期间结束了）
		if game_manager.state != game_manager.GameState.GAME_OVER:
			game_manager.ai_play_turn()

func _on_cards_played(player_index: int, cards: Array):
	var player_name = "玩家" if player_index == 0 else "AI"
	
	if cards.is_empty():
		# 过牌
		last_played_label.text = player_name + " 过牌"
	else:
		# 出牌
		var card_texts = []
		for card in cards:
			card_texts.append(card.get_display_text())
		last_played_label.text = player_name + "出牌: " + " ".join(card_texts)
	
	if player_index == 0:
		update_player_cards()
		# 更新能量UI
		update_general_ui()
	else:
		update_ai_cards()
	update_ai_cards_count()

func _on_game_over(winner: int):
	if winner == 0:
		# 玩家胜利，显示奖励界面（不显示game_over_panel）
		if game_manager.current_stage:
			reward_ui.show_rewards(game_manager.current_stage)
	else:
		# AI胜利，显示失败界面
		game_over_panel.visible = true
		winner_label.text = "AI获胜！再接再厉！"

func _on_restart_button_pressed():
	# 返回关卡选择界面而不是直接重新开始
	game_over_panel.visible = false
	show_stage_select()

func _on_quit_button_pressed():
	# 返回主菜单
	game_over_panel.visible = false
	show_main_menu()

# 武将选择确认
func _on_general_confirmed(general_type: General.GeneralType):
	game_manager.select_general(general_type)
	# 显示关卡选择界面
	show_stage_select()

# 关卡选择确认
func _on_stage_selected(stage: Stage):
	game_manager.select_stage_by_object(stage)

# 关卡选择返回
func _on_stage_select_back():
	# 保存当前进度
	game_manager.auto_save()
	# 返回武将选择
	show_general_select()

# 关卡完成
func _on_stage_completed(_rewards: Dictionary):
	# 这里可以处理奖励逻辑
	pass

# 奖励被领取（信号接收函数）
func _on_reward_claimed(reward_type: String, reward_data):
	match reward_type:
		"card_modification":
			# 卡组调整奖励
			var mod_count = reward_data["count"]
			game_manager.pending_modifications = mod_count
			game_manager.pending_modification_type = CardModification.ModificationType.SINGLE
			game_manager.pending_wild_modification = true
			
			# 记忆碎片：额外1次调整机会
			if game_manager.has_relic(Relic.RelicType.MEMORY_FRAGMENT):
				game_manager.pending_modifications += 1
			
			# 立即隐藏奖励UI并显示卡组调整界面
			reward_ui.visible = false
			card_modification_ui.show_modification(
				game_manager.player_deck_config,
				game_manager.pending_modification_type,
				game_manager.pending_modifications
			)
		
		"relic":
			# 遗物奖励
			var relic_rarity = reward_data as Relic.Rarity
			var new_relic = game_manager.generate_random_relic(relic_rarity)
			if new_relic and game_manager.player_relics.size() < game_manager.max_relics:
				game_manager.player_relics.append(new_relic)
				game_manager.relic_obtained.emit(new_relic)
				
				# 更新遗物显示
				relic_display_ui.update_relics(game_manager.player_relics)
		
		"experience":
			# 经验奖励
			if game_manager.current_general:
				var experience_amount = reward_data as int
				game_manager.current_general.add_experience(experience_amount)
				
				# 更新武将UI
				update_general_ui()

# 奖励界面继续按钮
func _on_reward_continue():
	# 检查是否有待使用的卡组调整
	if game_manager.pending_modifications > 0:
		# 显示卡组调整界面
		card_modification_ui.show_modification(
			game_manager.player_deck_config,
			game_manager.pending_modification_type,
			game_manager.pending_modifications
		)
	else:
		# 直接返回关卡选择界面
		show_stage_select()

# 卡组调整完成
func _on_modification_completed(new_config: Dictionary):
	game_manager.update_player_deck_config(new_config)
	game_manager.pending_modifications = 0
	
	# 检查RewardUI是否还有未领取的奖励
	if reward_ui.has_unclaimed_rewards():
		# 返回奖励界面继续领取其他奖励
		reward_ui.visible = true
	else:
		# 所有奖励都已领取，检查是否需要癞子牌调整
		if game_manager.pending_wild_modification:
			# 显示癞子牌调整界面
			wild_card_modification_ui.show_wild_modification(game_manager.player_deck_config)
		else:
			# 直接返回关卡选择界面
			show_stage_select()

# 癞子牌调整完成
func _on_wild_modification_completed(new_config: Dictionary):
	game_manager.update_player_deck_config(new_config)
	game_manager.pending_wild_modification = false
	# 返回关卡选择界面
	show_stage_select()

# 卡组预览关闭
func _on_deck_preview_closed():
	# 不需要特殊处理，界面已经自动隐藏了
	pass

# 卡组预览请求（从关卡选择界面）
func _on_deck_preview_requested():
	deck_preview_ui.show_deck(game_manager.player_deck_config)

# 卡组预览按钮点击（从对战界面）
func _on_deck_preview_button_pressed():
	deck_preview_ui.show_deck(game_manager.player_deck_config)

# 武将选择后
func _on_general_selected(_general: General):
	update_general_ui()

# 更新武将技能UI
func update_general_ui():
	if not game_manager.current_general:
		return
	
	var general = game_manager.current_general
	general_avatar_label.text = general.general_name + " LV." + str(general.level)
	
	# 加载并显示武将插画
	if general_portrait_small:
		var portrait_texture = GeneralArtManager.get_general_portrait(general.general_type)
		if portrait_texture:
			general_portrait_small.texture = portrait_texture
		else:
			push_warning("Failed to load portrait for general: " + general.general_name)
	
	# 显示被动技能
	var skills = get_general_skills_info(general.general_type)
	passive_skill_label.text = "【被动】" + skills["passive"]
	
	# 更新主动技能按钮
	active_skill_button.text = skills["active_name"]
	active_skill_button.disabled = not general.can_use_skill()
	
	# 显示能量值
	var energy_percentage = general.get_energy_percentage()
	
	# 更新能量数值显示（大字体）
	if energy_value_label:
		energy_value_label.text = str(general.current_energy)
		
		# 根据能量值设置颜色
		var energy_color: Color
		if general.can_use_skill():
			energy_color = Color(0, 1, 0)  # 绿色：可释放
		elif energy_percentage >= 50:
			energy_color = Color(1, 1, 0)  # 黄色：充能中
		else:
			energy_color = Color(1, 0, 0)  # 红色：能量不足
		
		# 更新数值颜色
		energy_value_label.add_theme_color_override("font_color", energy_color)
	else:
		print("警告：energy_value_label 未找到！")
	
	# 更新最大能量标签
	if energy_max_label:
		energy_max_label.text = "/ %d" % general.max_energy
	
	# 更新屏幕角落的能量显示
	if energy_value_corner:
		energy_value_corner.text = str(general.current_energy)
		# 与主显示使用相同的颜色逻辑
		var corner_energy_color: Color
		if general.can_use_skill():
			corner_energy_color = Color(0, 1, 0)  # 绿色：可释放
		elif energy_percentage >= 50:
			corner_energy_color = Color(1, 1, 0)  # 黄色：充能中
		else:
			corner_energy_color = Color(1, 0, 0)  # 红色：能量不足
		energy_value_corner.add_theme_color_override("font_color", corner_energy_color)
	
	if energy_max_corner:
		energy_max_corner.text = "/ %d" % general.max_energy
	
	# 调试输出（可选）
	# print("[能量UI] 当前能量: %d/%d, 百分比: %.1f%%" % [general.current_energy, general.max_energy, energy_percentage])
	
	# 显示技能消耗
	var skill_cost = EnergyConfig.get_skill_cost(general.general_type)
	skill_uses_label.text = "消耗: %d 能量" % skill_cost

# 获取武将技能信息
func get_general_skills_info(general_type: General.GeneralType) -> Dictionary:
	match general_type:
		General.GeneralType.LIU_BEI:
			return {
				"active_name": "仁德补牌",
				"passive": "补牌容错性高，适合新手"
			}
		General.GeneralType.GUAN_YU:
			return {
				"active_name": "青龙破阵",
				"passive": "对方出顺子/钢板时可用4张炸弹压制"
			}
		General.GeneralType.ZHANG_FEI:
			return {
				"active_name": "咆哮速出",
				"passive": "无"
			}
		General.GeneralType.ZHUGE_LIANG:
			return {
				"active_name": "锦囊妙计",
				"passive": "可查看牌堆顶3张牌"
			}
		General.GeneralType.CAO_CAO:
			return {
				"active_name": "唯才是举",
				"passive": "自动检测顺子潜力"
			}
		General.GeneralType.SUN_QUAN:
			return {
				"active_name": "江东稳固",
				"passive": "无"
			}
		General.GeneralType.LV_BU:
			return {
				"active_name": "无双乱舞",
				"passive": "3张相同数字可压制同花顺"
			}
	
	return {"active_name": "未知技能", "passive": "无"}

# 主动技能按钮点击
func _on_active_skill_pressed():
	if not game_manager.current_general:
		return
	
	if not game_manager.current_general.can_use_skill():
		var skill_cost = EnergyConfig.get_skill_cost(game_manager.current_general.general_type)
		error_label.text = "能量不足！需要 %d 能量" % skill_cost
		return
	
	# 根据武将类型执行不同的技能
	var general = game_manager.current_general
	match general.general_type:
		General.GeneralType.LIU_BEI:
			activate_liu_bei_skill()
		General.GeneralType.GUAN_YU:
			activate_guan_yu_skill()
		General.GeneralType.ZHANG_FEI:
			activate_zhang_fei_skill()
		General.GeneralType.ZHUGE_LIANG:
			activate_zhuge_liang_skill()
		General.GeneralType.CAO_CAO:
			activate_cao_cao_skill()
		General.GeneralType.SUN_QUAN:
			activate_sun_quan_skill()
		General.GeneralType.LV_BU:
			activate_lv_bu_skill()
	
	# 更新UI
	update_general_ui()
	update_player_cards()

# 刘备技能
func activate_liu_bei_skill():
	# 先检查能量
	# if not game_manager.current_general.can_use_skill():
	# 	var skill_cost = EnergyConfig.get_skill_cost(game_manager.current_general.general_type)
	# 	return
	if not game_manager.current_general.consume_energy():
		error_label.text = "能量不足"
		return
	
	# 检查牌堆
	if game_manager.player_deck.size() < 2:
		error_label.text = "牌堆不足2张牌，无法使用技能！"
		return
	
	# 使用技能（内部会消耗能量）
	var drawn_cards = game_manager.current_general.liu_bei_skill(game_manager.player_hand, game_manager.player_deck)
	
	# 检查是否成功摸牌
	if drawn_cards.is_empty():
		error_label.text = "技能使用失败！"
		return
	
	# 将摸到的牌加入手牌
	for card in drawn_cards:
		game_manager.player_hand.append(card)
	game_manager.sort_player_hand()
	
	# 显示成功信息
	center_info_label.text = "使用仁德补牌！摸了" + str(drawn_cards.size()) + "张牌"
	error_label.text = ""
	
	# 添加到游戏日志
	add_game_log("[刘备技能] 仁德补牌：摸了%d张牌" % drawn_cards.size(), Color(0.5, 0.8, 1))

# 关羽技能（简化：提升选中的第一张牌）
func activate_guan_yu_skill():
	if game_manager.selected_cards.is_empty():
		error_label.text = "请先选择一张要改变的牌！"
		return
	
	if not game_manager.current_general.consume_energy():
		error_label.text = "能量不足！"
		return
	
	var target_card = game_manager.selected_cards[0]
	if game_manager.current_general.guan_yu_active_skill(game_manager.player_hand, target_card):
		center_info_label.text = "使用青龙破阵！将一张牌改为J"
		game_manager.sort_player_hand()
		add_game_log("[关羽技能] 青龙破阵：将一张牌改为J", Color(1, 0.5, 0.5))

# 张飞技能
func activate_zhang_fei_skill():
	if not game_manager.current_general.consume_energy():
		error_label.text = "能量不足！"
		return
	
	var result = game_manager.current_general.zhang_fei_skill(game_manager.player_hand)
	if result.is_empty():
		error_label.text = "手牌数量不符或没有连续牌！"
		return
	center_info_label.text = "使用咆哮速出！"
	add_game_log("[张飞技能] 咆哮速出", Color(1, 0.8, 0.3))

# 诸葛亮技能
func activate_zhuge_liang_skill():
	if game_manager.selected_cards.is_empty():
		error_label.text = "请先选择一张要改变的牌！"
		return
	
	if not game_manager.current_general.consume_energy():
		error_label.text = "能量不足！"
		return
	
	# 简化：改为A
	var target_card = game_manager.selected_cards[0]
	if game_manager.current_general.zhuge_liang_active_skill(game_manager.player_hand, target_card, Card.Rank.ACE):
		center_info_label.text = "使用锦囊妙计！调整了一张牌"
		game_manager.sort_player_hand()
		add_game_log("[诸葛亮技能] 锦囊妙计：调整了一张牌为A", Color(0.7, 0.5, 1))

# 曹操技能
func activate_cao_cao_skill():
	if game_manager.selected_cards.size() < 3:
		error_label.text = "请先选择3张连贯的牌！"
		return
	
	if not game_manager.current_general.consume_energy():
		error_label.text = "能量不足！"
		return
	
	var drawn_cards = game_manager.current_general.cao_cao_active_skill(game_manager.player_hand, game_manager.selected_cards, game_manager.player_deck)
	for card in drawn_cards:
		game_manager.player_hand.append(card)
	center_info_label.text = "使用唯才是举！摸了2张牌"
	game_manager.sort_player_hand()
	add_game_log("[曹操技能] 唯才是举：摸了2张牌", Color(0.8, 0.3, 0.8))

# 孙权技能
func activate_sun_quan_skill():
	if game_manager.selected_cards.is_empty():
		error_label.text = "请先选择一张要改变的牌！"
		return
	
	if not game_manager.current_general.consume_energy():
		error_label.text = "能量不足！"
		return
	
	var target_card = game_manager.selected_cards[0]
	# 简化：将目标牌改为King，这是常用的高牌
	# 实际游戏中可以添加UI让玩家选择要改成什么点数
	var new_rank = target_card.rank + 1
	if game_manager.current_general.sun_quan_skill(game_manager.player_hand, target_card, new_rank):
		center_info_label.text = "使用江东稳固！准备将一张牌调整为%d" % new_rank
		game_manager.sort_player_hand()
		add_game_log("[孙权技能] 江东稳固：调整牌点数", Color(0.3, 0.8, 0.8))

# 吕布技能
func activate_lv_bu_skill():
	if game_manager.selected_cards.size() != 5:
		error_label.text = "请先选择5张顺子！"
		return
	
	if not game_manager.current_general.consume_energy():
		error_label.text = "能量不足！"
		return
	
	var result = game_manager.current_general.lv_bu_active_skill(game_manager.selected_cards)
	if not result.is_empty():
		center_info_label.text = "使用无双乱舞！将顺子改为临时炸弹"
		game_manager.sort_player_hand()
		add_game_log("[吕布技能] 无双乱舞：将顺子改为临时炸弹", Color(1, 0.3, 0.3))

# 加载背景图
func load_background_image():
	if background_image:
		var bg_texture = GeneralArtManager.get_background_image()
		if bg_texture:
			background_image.texture = bg_texture
		else:
			push_warning("Failed to load background image")

# 更新遗物UI
func update_relic_ui():
	if relic_display_ui:
		relic_display_ui.update_relics(game_manager.player_relics)

# 获得遗物时
func _on_relic_obtained(relic: Relic):
	if relic_display_ui:
		relic_display_ui.update_relics(game_manager.player_relics)
		center_info_label.text = "获得遗物: " + relic.relic_name
	
	# 如果是催化剂遗物，刷新花色进度条UI
	if relic.relic_type in [
		Relic.RelicType.DIAMOND_CATALYST,
		Relic.RelicType.CLUB_CATALYST,
		Relic.RelicType.HEART_CATALYST,
		Relic.RelicType.SPADE_CATALYST
	]:
		refresh_suit_progress_ui()

# 获得能量时显示浮动文字
func _on_energy_gained(amount: int):
	if not floating_text_container:
		return
	
	# 计算浮动文字起始位置（武将面板右上角）
	var start_pos = Vector2.ZERO
	if general_info_panel:
		# 从武将面板的右上角开始
		start_pos = general_info_panel.global_position + Vector2(general_info_panel.size.x, 0)
		# 添加一些随机偏移，避免文字重叠
		start_pos.x += randf_range(-20, 20)
		start_pos.y += randf_range(0, 30)
	else:
		# 备用位置
		start_pos = Vector2(250, 500)
	
	# 创建浮动文字
	var floating_text = preload("res://FloatingText.gd").new()
	floating_text_container.add_child(floating_text)
	
	# 根据能量数量设置颜色
	var color: Color
	if amount >= 50:
		color = Color(1, 0.8, 0)  # 金色：大量能量
	elif amount >= 20:
		color = Color(0, 1, 0.5)  # 青绿色：中等能量
	else:
		color = Color(0.5, 1, 0.5)  # 浅绿色：少量能量
	
	floating_text.setup("+%d 能量" % amount, start_pos, color)

# 刷新花色进度条UI（当遗物影响目标值时调用）
func refresh_suit_progress_ui():
	# 刷新所有花色的进度显示
	for suit in [Card.Suit.HEART, Card.Suit.SPADE, Card.Suit.DIAMOND, Card.Suit.CLUB]:
		var progress = game_manager.suit_progress.get(suit, 0)
		_on_suit_progress_changed(suit, progress)

# 初始化花色进度UI
func initialize_suit_progress_ui():
	# 获取每个花色的目标值（考虑遗物影响）
	var heart_goal = game_manager.get_suit_progress_goal(Card.Suit.HEART)
	var spade_goal = game_manager.get_suit_progress_goal(Card.Suit.SPADE)
	var diamond_goal = game_manager.get_suit_progress_goal(Card.Suit.DIAMOND)
	var club_goal = game_manager.get_suit_progress_goal(Card.Suit.CLUB)
	
	# 设置所有进度条的最大值
	if heart_bar:
		heart_bar.max_value = heart_goal
		heart_bar.value = 0
	if spade_bar:
		spade_bar.max_value = spade_goal
		spade_bar.value = 0
	if diamond_bar:
		diamond_bar.max_value = diamond_goal
		diamond_bar.value = 0
	if club_bar:
		club_bar.max_value = club_goal
		club_bar.value = 0
	
	# 初始化显示文本
	if heart_value_label:
		heart_value_label.text = "0/%d" % heart_goal
	if spade_value_label:
		spade_value_label.text = "0/%d" % spade_goal
	if diamond_value_label:
		diamond_value_label.text = "0/%d" % diamond_goal
	if club_value_label:
		club_value_label.text = "0/%d" % club_goal

# 花色进度变化时更新UI
func _on_suit_progress_changed(suit: Card.Suit, progress: int):
	# 获取该花色的目标值（考虑遗物影响）
	var max_value = game_manager.get_suit_progress_goal(suit)
	
	match suit:
		Card.Suit.HEART:
			if heart_bar:
				heart_bar.max_value = max_value  # 动态更新最大值
				heart_bar.value = progress
			if heart_value_label:
				heart_value_label.text = "%d/%d" % [progress, max_value]
		Card.Suit.SPADE:
			if spade_bar:
				spade_bar.max_value = max_value  # 动态更新最大值
				spade_bar.value = progress
			if spade_value_label:
				spade_value_label.text = "%d/%d" % [progress, max_value]
		Card.Suit.DIAMOND:
			if diamond_bar:
				diamond_bar.max_value = max_value  # 动态更新最大值
				diamond_bar.value = progress
			if diamond_value_label:
				diamond_value_label.text = "%d/%d" % [progress, max_value]
		Card.Suit.CLUB:
			if club_bar:
				club_bar.max_value = max_value  # 动态更新最大值
				club_bar.value = progress
			if club_value_label:
				club_value_label.text = "%d/%d" % [progress, max_value]

# 花色效果触发时
func _on_suit_effect_triggered(suit: Card.Suit, effect_description: String):
	# 显示效果提示
	var suit_name = Card.get_suit_name(suit)
	center_info_label.text = "[%s效果] %s" % [suit_name, effect_description]
	
	# 添加到游戏日志
	add_game_log("[%s效果] %s" % [suit_name, effect_description], Color(1, 0.8, 0.3))
	
	# 更新手牌显示（因为红桃和方块会改变手牌）
	if suit == Card.Suit.HEART or suit == Card.Suit.DIAMOND:
		update_player_cards()
	
	# 更新AI手牌数量（因为黑桃会增加AI手牌）
	if suit == Card.Suit.SPADE:
		update_ai_cards_count()
	
	print("[花色效果触发] %s: %s" % [suit_name, effect_description])

# ========== 游戏日志系统 ==========

# 添加游戏日志
func add_game_log(message: String, color: Color = Color.WHITE):
	if not log_container:
		return
	
	# 创建日志标签
	var log_label = Label.new()
	log_label.text = message
	log_label.add_theme_color_override("font_color", color)
	log_label.add_theme_font_size_override("font_size", 14)
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.custom_minimum_size = Vector2(360, 0)
	
	# 添加到容器
	log_container.add_child(log_label)
	log_entries.append(log_label)
	
	# 限制日志条数
	if log_entries.size() > MAX_LOG_ENTRIES:
		var old_label = log_entries.pop_front()
		if old_label and is_instance_valid(old_label):
			old_label.queue_free()
	
	# 自动滚动到底部
	await get_tree().process_frame
	if log_scroll_container:
		log_scroll_container.scroll_vertical = int(log_scroll_container.get_v_scroll_bar().max_value)

# 清空游戏日志
func clear_game_log():
	if not log_container:
		return
	
	for label in log_entries:
		if label and is_instance_valid(label):
			label.queue_free()
	
	log_entries.clear()

# ========== 金币系统 ==========

# 更新金币显示
func update_coin_display():
	if coin_display_label:
		coin_display_label.text = "金币: " + str(game_manager.player_coins)

# 金币变化时
func _on_coins_changed(amount: int):
	update_coin_display()

# 遗物卖出时
func _on_relic_sold(relic: Relic, coins_gained: int):
	center_info_label.text = "卖出遗物 " + relic.relic_name + "，获得 " + str(coins_gained) + " 金币"
	update_coin_display()
	update_relic_ui()

# ========== 调试功能 ==========

# 调试按钮：获得遗物
func _on_get_relic_pressed():
	# 创建遗物选择对话框
	show_relic_selection_dialog()

# 调试按钮：获得100金币
func _on_add_coins_pressed():
	game_manager.add_coins(100)
	center_info_label.text = "获得100金币！"
	print("[调试] 获得100金币")

# 显示遗物选择对话框
func show_relic_selection_dialog():
	var popup = PopupMenu.new()
	popup.name = "RelicSelectionPopup"
	add_child(popup)
	
	# 自动读取所有遗物类型（无需手动维护）
	var relic_types = Relic.RelicType.values()
	
	for i in range(relic_types.size()):
		var relic_type = relic_types[i]
		var relic_name = Relic.get_relic_name(relic_type)
		var rarity = Relic.get_relic_rarity(relic_type)
		var rarity_text = ""
		match rarity:
			Relic.Rarity.WHITE:
				rarity_text = "[白]"
			Relic.Rarity.BLUE:
				rarity_text = "[蓝]"
			Relic.Rarity.PURPLE:
				rarity_text = "[紫]"
			Relic.Rarity.GOLD:
				rarity_text = "[金]"
		
		popup.add_item(rarity_text + " " + relic_name, i)
	
	# 连接选择信号
	popup.id_pressed.connect(func(id):
		var selected_type = relic_types[id]
		if game_manager.add_relic(selected_type):
			var relic_name = Relic.get_relic_name(selected_type)
			center_info_label.text = "获得遗物: " + relic_name
			update_relic_ui()
		else:
			center_info_label.text = "无法添加遗物（槽位已满或已拥有）"
		popup.queue_free()
	)
	
	# 显示在鼠标位置
	popup.position = get_viewport().get_mouse_position()
	popup.popup()
	
	# 设置弹窗在关闭时自动删除
	popup.popup_hide.connect(func():
		if is_instance_valid(popup):
			popup.queue_free()
	)

# ========== 花色效果提示系统 ==========

# 设置花色进度条的tooltip功能
func setup_suit_tooltips():
	if not suit_tooltip_panel:
		return
	
	# 设置tooltip为顶层显示，避免被其他UI遮挡
	suit_tooltip_panel.top_level = true
	suit_tooltip_panel.visible = false
	
	# 为每个花色进度条添加鼠标事件
	if heart_bar:
		heart_bar.mouse_entered.connect(_on_suit_bar_mouse_entered.bind(Card.Suit.HEART))
		heart_bar.mouse_exited.connect(_on_suit_bar_mouse_exited)
	
	if spade_bar:
		spade_bar.mouse_entered.connect(_on_suit_bar_mouse_entered.bind(Card.Suit.SPADE))
		spade_bar.mouse_exited.connect(_on_suit_bar_mouse_exited)
	
	if diamond_bar:
		diamond_bar.mouse_entered.connect(_on_suit_bar_mouse_entered.bind(Card.Suit.DIAMOND))
		diamond_bar.mouse_exited.connect(_on_suit_bar_mouse_exited)
	
	if club_bar:
		club_bar.mouse_entered.connect(_on_suit_bar_mouse_entered.bind(Card.Suit.CLUB))
		club_bar.mouse_exited.connect(_on_suit_bar_mouse_exited)

# 鼠标进入花色进度条
func _on_suit_bar_mouse_entered(suit: Card.Suit):
	if not suit_tooltip_panel:
		return
	
	# 获取花色名称和颜色
	var suit_name = Card.get_suit_name(suit)
	var suit_symbol = ""
	var suit_color = Color.WHITE
	
	match suit:
		Card.Suit.HEART:
			suit_symbol = "♥"
			suit_color = Color.RED
		Card.Suit.SPADE:
			suit_symbol = "♠"
			suit_color = Color(0.3, 0.3, 0.3)
		Card.Suit.DIAMOND:
			suit_symbol = "♦"
			suit_color = Color(1, 0.4, 0.4)
		Card.Suit.CLUB:
			suit_symbol = "♣"
			suit_color = Color(0.2, 0.6, 0.2)
	
	# 设置标题
	suit_tooltip_title.text = "%s %s效果" % [suit_symbol, suit_name]
	suit_tooltip_title.add_theme_color_override("font_color", suit_color)
	
	# 设置效果描述
	var description = get_suit_effect_description(suit)
	var goal = game_manager.get_suit_progress_goal(suit)  # 获取受遗物影响的目标值
	suit_tooltip_description.text = "每打出 %d 张%s牌，触发效果：\n\n%s" % [goal, suit_name, description]
	
	# 更新tooltip位置并显示
	update_suit_tooltip_position()
	suit_tooltip_panel.visible = true

# 鼠标离开花色进度条
func _on_suit_bar_mouse_exited():
	if suit_tooltip_panel:
		suit_tooltip_panel.visible = false

# 获取花色效果描述
func get_suit_effect_description(suit: Card.Suit) -> String:
	match suit:
		Card.Suit.HEART:
			return "复制你手牌中最大的一张牌"
		Card.Suit.DIAMOND:
			return "丢弃你手牌中最小的一张牌"
		Card.Suit.CLUB:
			return "随机冻结对手3张牌（冻结的牌AI无法出）"
		Card.Suit.SPADE:
			return "让对手从牌堆摸一张牌"
		_:
			return "未知效果"

# 更新花色tooltip位置（跟随鼠标）
func update_suit_tooltip_position():
	if not suit_tooltip_panel:
		return
	
	var mouse_pos = get_viewport().get_mouse_position()
	var viewport_size = get_viewport_rect().size
	var tooltip_size = suit_tooltip_panel.size
	
	# 默认在鼠标右下方
	var new_pos = mouse_pos + Vector2(15, 15)
	
	# 检查是否超出右边界
	if new_pos.x + tooltip_size.x > viewport_size.x:
		new_pos.x = mouse_pos.x - tooltip_size.x - 15
	
	# 检查是否超出下边界
	if new_pos.y + tooltip_size.y > viewport_size.y:
		new_pos.y = mouse_pos.y - tooltip_size.y - 15
	
	# 确保不会超出左边界和上边界
	new_pos.x = max(10, new_pos.x)
	new_pos.y = max(10, new_pos.y)
	
	suit_tooltip_panel.position = new_pos

# ========== 存档系统回调 ==========

# 存档槽位选择
func _on_save_slot_selected(slot_id: int, is_new_game: bool):
	if is_new_game:
		# 新建游戏
		game_manager.new_game_from_slot(slot_id)
		show_general_select()
	else:
		# 加载游戏
		if game_manager.load_game(slot_id):
			# 根据当前状态决定显示哪个界面
			if game_manager.current_general:
				# 已选择武将，显示关卡选择界面
				show_stage_select()
			else:
				# 未选择武将，显示武将选择界面
				show_general_select()
		else:
			# 加载失败
			push_error("加载存档失败")

# 存档选择界面返回
func _on_save_slot_back():
	# 返回主菜单
	show_main_menu()

# ========== 主菜单回调 ==========

# 主菜单：新游戏
func _on_main_menu_new_game():
	# 显示存档选择界面（用于选择新建存档的槽位）
	show_save_slot_select()

# 主菜单：继续游戏
func _on_main_menu_continue():
	# 显示存档选择界面（用于选择要继续的存档）
	show_save_slot_select()

# 主菜单：退出游戏
func _on_main_menu_quit():
	get_tree().quit()
