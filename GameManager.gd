extends Node

enum GameState {
	MENU,
	GENERAL_SELECT,  # 武将选择
	STAGE_SELECT,    # 关卡选择
	PLAYING,
	REWARD,          # 奖励结算
	EVENT,           # 随机事件
	GAME_OVER
}

var state: GameState = GameState.MENU
var current_level: int = 2

# 存档系统
var current_save_slot: int = -1  # 当前使用的存档槽位（-1表示未选择）

# 玩家相关
var player_hand: Array[Card] = []
var player_deck: Array[Card] = []  # 玩家的独立牌库（补充牌堆）
var selected_cards: Array[Card] = []
var current_general: General = null  # 当前武将

# AI相关
var ai_hand: Array[Card] = []
var ai_deck: Array[Card] = []  # AI的独立牌库
var ai_player: AIPlayer = null

# 游戏流程相关
var last_pattern: CardPattern = CardPattern.new(CardPattern.PatternType.INVALID, [])
var current_turn: int = 0  # 0 = 玩家, 1 = AI
var last_played_by: int = -1  # 上一次出牌的玩家
var turn_count: int = 0  # 当前回合数

# 关卡相关
var current_chapter: Stage.Chapter = Stage.Chapter.YELLOW_TURBAN
var current_stage: Stage = null
var stage_history: Array[Stage] = []
var stages_cleared: int = 0
var stage_manager: StageManager = null

# 遗物系统
var player_relics: Array[Relic] = []
var max_relics: int = 6  # 最多携带6个遗物

# 金币系统
var player_coins: int = 0  # 玩家持有的金币

# 卡组调整系统
var card_modifier: CardModification = CardModification.new()
var pending_modifications: int = 0  # 待使用的调整次数
var pending_modification_type: CardModification.ModificationType = CardModification.ModificationType.SINGLE
var pending_wild_modification: bool = false  # 是否有待进行的癞子牌调整

# 持久化卡组配置（记录所有调整）
var player_deck_config: Dictionary = {}  # {index: {rank, suit}}
var ai_deck_config: Dictionary = {}

# 随机事件
var stages_since_last_event: int = 0

# 解锁的武将
var unlocked_generals: Array[General.GeneralType] = [
	General.GeneralType.LIU_BEI,
	General.GeneralType.GUAN_YU,
	General.GeneralType.ZHANG_FEI,
	General.GeneralType.ZHUGE_LIANG,
	General.GeneralType.CAO_CAO,
	General.GeneralType.SUN_QUAN,
	General.GeneralType.LV_BU
]  # 初始解锁所有武将

# 游戏数据统计
var total_games_won: int = 0
var total_straights_played: int = 0
var straight_suppressed_count: int = 0  # 用顺子压制的次数

# 花色进度系统
var suit_progress: Dictionary = {
	Card.Suit.SPADE: 0,
	Card.Suit.HEART: 0,
	Card.Suit.CLUB: 0,
	Card.Suit.DIAMOND: 0
}

signal game_started
signal cards_dealt
signal turn_changed(player_index: int)
signal cards_played(player_index: int, cards: Array)
signal game_over(winner: int)
signal stage_completed(rewards: Dictionary)
signal general_selected(general: General)
signal relic_obtained(relic: Relic)
signal event_triggered(event: RandomEvent)
signal modification_available(mod_type: CardModification.ModificationType)
signal energy_gained(amount: int)
signal suit_progress_changed(suit: Card.Suit, progress: int)
signal suit_effect_triggered(suit: Card.Suit, effect_description: String)
signal coins_changed(amount: int)
signal relic_sold(relic: Relic, coins_gained: int)

func _ready():
	if ai_player == null:
		ai_player = AIPlayer.new()
		ai_player.current_level = current_level
		add_child(ai_player)
	
	card_modifier = CardModification.new()
	add_child(card_modifier)
	
	# 初始化关卡管理器
	stage_manager = StageManager.new()
	add_child(stage_manager)
	stage_manager.load_progress()
	
	# 初始化默认卡组配置
	initialize_default_deck_config()

# 选择武将
func select_general(general_type: General.GeneralType) -> void:
	if not unlocked_generals.has(general_type):
		push_error("武将未解锁：" + General.get_general_name(general_type))
		return
	
	current_general = General.new(general_type)
	general_selected.emit(current_general)
	state = GameState.STAGE_SELECT
	
	# 自动保存进度
	auto_save()

# 选择关卡并开始游戏
func select_stage_by_object(stage: Stage) -> void:
	current_stage = stage
	current_chapter = stage.chapter
	start_game()

# 兼容旧接口（已弃用，使用select_stage_by_object）
func select_stage(stage_type: Stage.StageType) -> void:
	current_stage = Stage.new(stage_type, current_chapter, stages_cleared + 1)
	start_game()

# 开始游戏
func start_game() -> void:
	state = GameState.PLAYING
	turn_count = 0
	
	# 创建独立牌库
	var decks = Deck.create_independent_decks()
	player_deck = decks["player_deck"]
	ai_deck = decks["ai_deck"]
	
	# 应用玩家的卡组配置（之前调整的牌）
	apply_deck_config(player_deck, player_deck_config)
	
	# 调整炸弹生成概率
	if current_stage:
		Deck.adjust_bomb_probability(player_deck, current_stage.bomb_probability)
		Deck.adjust_bomb_probability(ai_deck, current_stage.bomb_probability)
	else:
		Deck.adjust_bomb_probability(player_deck, 0.08)
		Deck.adjust_bomb_probability(ai_deck, 0.08)
	
	# 发牌，每人27张
	player_hand = Deck.deal_from_deck(player_deck, 27)
	ai_hand = Deck.deal_from_deck(ai_deck, 27)
	
	# 应用遗物开局效果
	apply_start_relics()
	
	# 排序
	sort_player_hand()
	ai_player.set_hand(ai_hand)
	
	# 重置武将技能
	if current_general:
		current_general.reset_per_game()
	
	# 重置游戏状态
	last_pattern = CardPattern.new(CardPattern.PatternType.INVALID, [])
	selected_cards.clear()
	
	# 重置花色进度
	suit_progress[Card.Suit.SPADE] = 0
	suit_progress[Card.Suit.HEART] = 0
	suit_progress[Card.Suit.CLUB] = 0
	suit_progress[Card.Suit.DIAMOND] = 0
	
	# 随机决定先手（根据关卡设置或遗物）
	if has_relic(Relic.RelicType.RED_HARE):
		current_turn = 0  # 赤兔马：玩家先手
	else:
		current_turn = randi() % 2
	
	last_played_by = -1
	
	game_started.emit()
	cards_dealt.emit()
	turn_changed.emit(current_turn)

func sort_player_hand() -> void:
	player_hand.sort_custom(func(a, b): return Card.compare(a, b, current_level))

# 玩家选择/取消选择卡牌
func toggle_card_selection(card: Card) -> void:
	var index = -1
	for i in range(selected_cards.size()):
		if selected_cards[i] == card:
			index = i
			break
	
	if index >= 0:
		selected_cards.remove_at(index)
	else:
		selected_cards.append(card)

# 玩家出牌
func player_play_cards() -> bool:
	if current_turn != 0:
		return false
	
	if selected_cards.is_empty():
		# 过牌
		player_pass()
		return true
	
	var pattern = CardPattern.recognize(selected_cards, current_level)
	
	# 检查牌型是否有效
	if pattern.type == CardPattern.PatternType.INVALID:
		return false
	
	# 如果上一次是自己出的牌（对方过牌了），可以出任何牌型
	# 否则需要检查是否能打过对方的牌
	if last_played_by != 0:
		# 检查是否能打过上一手牌
		if not CardPattern.can_beat(pattern, last_pattern, current_level):
			return false
	
	# 出牌成功
	for card in selected_cards:
		player_hand.erase(card)
	
	# 计算并增加能量
	if current_general:
		var energy_gain = EnergyConfig.calculate_energy_gain(selected_cards, pattern.type)
		
		# 【炸弹增效符】炸弹得分翻倍
		if has_relic(Relic.RelicType.BOMB_AMPLIFIER):
			if pattern.type == CardPattern.PatternType.BOMB or pattern.type == CardPattern.PatternType.STRAIGHT_FLUSH:
				energy_gain *= 2
				print("[炸弹增效符] 炸弹能量翻倍！")
		
		current_general.add_energy(energy_gain)
		print("[能量系统] 打出 ", pattern.type, " 获得能量: ", energy_gain, " 当前能量: ", current_general.current_energy, "/", current_general.max_energy)
		
		# 发送能量获得信号（用于显示浮动文字）
		emit_signal("energy_gained", energy_gain)
	
	# 计算并增加花色进度
	var suit_progress_gains = EnergyConfig.calculate_suit_progress(selected_cards)
	
	# 【人头增幅器】检查是否有人头增幅器遗物
	if has_relic(Relic.RelicType.FACE_CARD_BOOSTER):
		# 遍历所有打出的牌，检查是否是人头牌（J、Q、K）
		for card in selected_cards:
			if card is Card:
				# 检查是否是人头牌
				if card.rank == Card.Rank.JACK or card.rank == Card.Rank.QUEEN or card.rank == Card.Rank.KING:
					# 跳过王牌和癞子牌
					if card.suit != Card.Suit.JOKER and card.suit != Card.Suit.WILD_X:
						# 人头牌额外增加1点进度（实现翻倍效果）
						if suit_progress_gains.has(card.suit):
							suit_progress_gains[card.suit] += 1
						else:
							suit_progress_gains[card.suit] = 1
						print("[人头增幅器] ", card.get_display_text(), " 额外获得1点花色进度")
	
	for suit in suit_progress_gains:
		var gain = suit_progress_gains[suit]
		suit_progress[suit] += gain
		print("[花色进度] ", Card.get_suit_name(suit), " 进度 +", gain, " 当前进度: ", suit_progress[suit], "/", EnergyConfig.DEFAULT_SUIT_PROGRESS_GOAL)
		
		# 发送花色进度变化信号
		emit_signal("suit_progress_changed", suit, suit_progress[suit])
		
		# 检查是否满足触发条件
		check_suit_progress_trigger(suit)
	
	last_pattern = pattern
	last_played_by = 0
	cards_played.emit(0, selected_cards.duplicate())
	
	# 统计顺子
	if pattern.type == CardPattern.PatternType.STRAIGHT or pattern.type == CardPattern.PatternType.STRAIGHT_FLUSH:
		total_straights_played += 1
		
		# 应用顺子相关遗物效果
		apply_straight_relics()
	
	selected_cards.clear()
	turn_count += 1
	
	# 检查回合限制
	if current_stage and current_stage.turn_limit > 0 and turn_count >= current_stage.turn_limit:
		end_game(1)  # 超时，AI获胜
		return true
	
	# 检查是否获胜
	if player_hand.is_empty():
		end_game(0)
		return true
	
	# 切换到AI回合
	switch_turn()
	return true

# 玩家过牌
func player_pass() -> void:
	selected_cards.clear()
	
	# 【粗布护腕】应用过牌相关遗物效果
	var game_state = {
		"player_hand": player_hand,
		"player_deck": player_deck,
		"skip_deck_consume": false
	}
	
	for relic in player_relics:
		relic.apply_pass_effect(game_state)
	
	# 检查是否跳过补充牌堆消耗（粗布护腕效果）
	if game_state.get("skip_deck_consume", false):
		print("[粗布护腕] 首次Pass不消耗补充牌堆")
	
	# 如果上一次是自己出的牌，需要继续出
	if last_played_by == 0:
		return
	
	# 注释掉自动触发逻辑 - 刘备技能应该由玩家主动点击使用
	# 如果要保留被动触发，应该改为检查能量是否足够
	# if current_general and current_general.general_type == General.GeneralType.LIU_BEI:
	# 	if not current_general.passive_triggered:
	# 		var drawn_cards = current_general.liu_bei_skill(player_hand, player_deck)
	# 		for card in drawn_cards:
	# 			player_hand.append(card)
	# 		current_general.passive_triggered = true
	# 		sort_player_hand()
	
	# 切换到AI回合
	switch_turn()

# AI出牌
func ai_play_turn() -> void:
	# 检查游戏状态
	if state == GameState.GAME_OVER:
		return
	
	if current_turn != 1:
		return
	
	# 安全检查：AI手牌
	if not ai_player or ai_player.hand.is_empty():
		print("Warning: AI has no cards!")
		end_game(0)  # 玩家获胜
		return
	
	# 【冻结系统】更新冻结计数器
	update_freeze_counters()
	
	# 如果上一次是AI自己出的牌，清空last_pattern
	if last_played_by == 1:
		last_pattern = CardPattern.new(CardPattern.PatternType.INVALID, [])
	
	var cards_to_play = ai_player.play_cards(last_pattern)
	
	if cards_to_play.is_empty():
		# AI过牌
		ai_pass()
	else:
		# AI出牌
		var pattern = CardPattern.recognize(cards_to_play, current_level)
		last_pattern = pattern
		last_played_by = 1
		ai_player.remove_cards(cards_to_play)
		
		cards_played.emit(1, cards_to_play)
		
		turn_count += 1
		
		# 检查回合限制
		if current_stage and current_stage.turn_limit > 0 and turn_count >= current_stage.turn_limit:
			end_game(1)  # 超时，AI获胜
			return
		
		# 检查AI是否获胜
		if ai_player.hand.is_empty():
			end_game(1)
			return
		
		# 切换回玩家回合
		switch_turn()

# AI过牌
func ai_pass() -> void:
	# 如果上一次是AI自己出的牌，清空牌型后切换回玩家（修复无限循环）
	if last_played_by == 1:
		last_pattern = CardPattern.new(CardPattern.PatternType.INVALID, [])
		# 不再递归调用，直接切换
	
	# 发出过牌信号
	cards_played.emit(1, [])
	
	# 切换回玩家回合
	switch_turn()

# 切换回合
func switch_turn() -> void:
	# 检查游戏是否已结束
	if state == GameState.GAME_OVER:
		return
	
	current_turn = 1 - current_turn
	turn_changed.emit(current_turn)

# 结束游戏
func end_game(winner: int) -> void:
	# 防止重复调用
	if state == GameState.GAME_OVER:
		return
	
	state = GameState.GAME_OVER
	
	print("Game Over! Winner: ", "Player" if winner == 0 else "AI")
	print("Player hand: ", player_hand.size(), " AI hand: ", ai_player.hand.size() if ai_player else 0)
	
	if winner == 0:
		# 玩家获胜
		total_games_won += 1
		
		# 武将获得经验
		if current_general and current_stage:
			current_general.add_experience(current_stage.rewards.get("experience", 10))
		
		# 标记关卡完成并保存进度
		if current_stage and stage_manager:
			stage_manager.mark_stage_completed(current_stage.chapter, current_stage.stage_number)
			stage_manager.save_progress()
			stages_cleared += 1
		
		# 自动保存游戏进度
		auto_save()
		
		# 进入奖励结算
		if current_stage:
			stage_completed.emit(current_stage.rewards)
	
	game_over.emit(winner)

# 处理关卡奖励
func process_stage_rewards() -> void:
	if not current_stage:
		return
	
	var rewards = current_stage.rewards
	
	# 卡组调整次数（按照design2，统一为SINGLE类型）
	if rewards.has("card_modification"):
		pending_modifications = rewards["card_modification"]
		pending_modification_type = CardModification.ModificationType.SINGLE
		pending_wild_modification = true  # 标记有待进行的癞子牌调整
		
		# 记忆碎片：额外1次调整机会
		if has_relic(Relic.RelicType.MEMORY_FRAGMENT):
			pending_modifications += 1
		
		modification_available.emit(pending_modification_type)
	
	# 遗物奖励
	if rewards.has("relic"):
		var relic_rarity = rewards["relic"] as Relic.Rarity
		var new_relic = generate_random_relic(relic_rarity)
		if new_relic and player_relics.size() < max_relics:
			player_relics.append(new_relic)
			relic_obtained.emit(new_relic)
	
	# 章节解锁
	if rewards.has("chapter_unlock") and rewards["chapter_unlock"]:
		unlock_next_chapter()
	
	# 检查是否触发随机事件
	stages_since_last_event += 1
	if stages_since_last_event >= 2:
		trigger_random_event()
		stages_since_last_event = 0
	
	stages_cleared += 1
	stage_history.append(current_stage)

# 生成随机遗物
func generate_random_relic(rarity: Relic.Rarity) -> Relic:
	var available_relics = []
	
	match rarity:
		Relic.Rarity.WHITE:
			# Design2新增的10种遗物 + 旧的白色遗物 + 花色进度条系统遗物
			available_relics = [
				Relic.RelicType.BRONZE_TOKEN, 
				Relic.RelicType.CLOTH_WRISTBAND,
				Relic.RelicType.SUIT_CALIBRATOR,
				Relic.RelicType.NUMBER_ADJUSTER,
				Relic.RelicType.PERSPECTIVE_LENS,
				Relic.RelicType.BOMB_AMPLIFIER,
				Relic.RelicType.CARD_CONVERTER,
				Relic.RelicType.STRAIGHT_CONNECTOR,
				Relic.RelicType.SINGLE_ENHANCER,
				Relic.RelicType.MEMORY_FRAGMENT,
				Relic.RelicType.BOMB_DETECTOR,
				Relic.RelicType.PATTERN_SOLIDIFIER,
				# 花色进度条系统遗物
				Relic.RelicType.FACE_CARD_BOOSTER,
				Relic.RelicType.DIAMOND_CATALYST,
				Relic.RelicType.CLUB_CATALYST,
				Relic.RelicType.HEART_CATALYST,
				Relic.RelicType.SPADE_CATALYST,
				Relic.RelicType.DIAMOND_SINGLE_PURGE,
				Relic.RelicType.DIAMOND_PAIR_PURGE,
				Relic.RelicType.DIAMOND_LOW_CHAIN,
				Relic.RelicType.CLUB_FREEZE_PLUS,
				Relic.RelicType.CLUB_FREEZE_EXTEND,
				Relic.RelicType.FREEZE_VISUALIZER,
				Relic.RelicType.FULL_FREEZE_CONTROL
			]
		Relic.Rarity.BLUE:
			available_relics = [Relic.RelicType.RED_HARE, Relic.RelicType.JIANGDONG_SHIP]
		Relic.Rarity.PURPLE:
			available_relics = [Relic.RelicType.ZHUGE_CROSSBOW, Relic.RelicType.WEI_KING_SEAL]
		Relic.Rarity.GOLD:
			available_relics = [Relic.RelicType.BAGUA_ARRAY, Relic.RelicType.BRONZE_SPARROW]
	
	if available_relics.is_empty():
		return null
	
	# 过滤掉已拥有的遗物（避免重复）
	var owned_types = []
	for relic in player_relics:
		owned_types.append(relic.relic_type)
	
	var filtered_relics = []
	for relic_type in available_relics:
		if not owned_types.has(relic_type):
			filtered_relics.append(relic_type)
	
	# 如果所有遗物都已拥有，返回null
	if filtered_relics.is_empty():
		return null
	
	var random_type = filtered_relics[randi() % filtered_relics.size()]
	return Relic.new(random_type)

# 触发随机事件
func trigger_random_event() -> void:
	var event = RandomEvent.get_random_event()
	state = GameState.EVENT
	event_triggered.emit(event)

# 应用开局遗物效果
func apply_start_relics() -> void:
	var game_state = {
		"player_hand": player_hand,
		"player_deck": player_deck,
		"ai_hand": ai_hand,
		"ai_deck": ai_deck
	}
	
	for relic in player_relics:
		relic.reset_per_game()
		relic.apply_start_effect(game_state)
	
	# 透视镜片/八卦阵：查看AI手牌中的1张关键牌
	if has_relic(Relic.RelicType.PERSPECTIVE_LENS) or has_relic(Relic.RelicType.BAGUA_ARRAY):
		show_ai_key_card()

# 应用过牌遗物效果
func apply_pass_relics() -> void:
	var game_state = {
		"player_hand": player_hand,
		"player_deck": player_deck
	}
	
	for relic in player_relics:
		relic.apply_pass_effect(game_state)

# 应用顺子遗物效果
func apply_straight_relics() -> void:
	var game_state = {
		"ai_suppressed": false
	}
	
	for relic in player_relics:
		relic.apply_straight_effect(game_state)

# 检查是否拥有特定遗物
func has_relic(relic_type: Relic.RelicType) -> bool:
	for relic in player_relics:
		if relic.relic_type == relic_type:
			return true
	return false

# 解锁下一章节
func unlock_next_chapter() -> void:
	match current_chapter:
		Stage.Chapter.YELLOW_TURBAN:
			current_chapter = Stage.Chapter.GUANDU
			# 解锁关羽
			if not unlocked_generals.has(General.GeneralType.GUAN_YU):
				unlocked_generals.append(General.GeneralType.GUAN_YU)
		Stage.Chapter.GUANDU:
			current_chapter = Stage.Chapter.CHIBI
			# 解锁张飞
			if not unlocked_generals.has(General.GeneralType.ZHANG_FEI):
				unlocked_generals.append(General.GeneralType.ZHANG_FEI)
		Stage.Chapter.CHIBI:
			# 解锁诸葛亮、曹操、孙权
			if not unlocked_generals.has(General.GeneralType.ZHUGE_LIANG):
				unlocked_generals.append(General.GeneralType.ZHUGE_LIANG)
			if not unlocked_generals.has(General.GeneralType.CAO_CAO):
				unlocked_generals.append(General.GeneralType.CAO_CAO)
			if not unlocked_generals.has(General.GeneralType.SUN_QUAN):
				unlocked_generals.append(General.GeneralType.SUN_QUAN)

# 检查是否解锁吕布（隐藏武将）
func check_lv_bu_unlock() -> void:
	# 完成隐藏任务：用顺子压制10次同花顺
	if straight_suppressed_count >= 10:
		if not unlocked_generals.has(General.GeneralType.LV_BU):
			unlocked_generals.append(General.GeneralType.LV_BU)

# 重新开始游戏
func restart_game() -> void:
	if current_stage:
		start_game()
	else:
		state = GameState.STAGE_SELECT

# 退出游戏
func quit_game() -> void:
	get_tree().quit()

# 返回主菜单
func return_to_menu() -> void:
	state = GameState.MENU
	current_stage = null
	player_hand.clear()
	ai_hand.clear()
	selected_cards.clear()

# ========== 卡组配置系统 ==========

# 初始化默认卡组配置
func initialize_default_deck_config(load_saved: bool = true) -> void:
	# 玩家默认卡组：2副标准扑克牌（108张）
	var card_index = 0
	
	# 创建两副牌（108张）
	for deck_num in range(2):
		# 每副牌52张 + 2张王
		for suit in [Card.Suit.SPADE, Card.Suit.HEART, Card.Suit.CLUB, Card.Suit.DIAMOND]:
			for rank in range(Card.Rank.TWO, Card.Rank.ACE + 1):
				player_deck_config[card_index] = {
					"rank": rank,
					"suit": suit,
					"spirit": Card.SpiritType.NONE
				}
				card_index += 1
		
		# 添加大小王
		player_deck_config[card_index] = {
			"rank": Card.Rank.SMALL_JOKER,
			"suit": Card.Suit.JOKER,
			"spirit": Card.SpiritType.NONE
		}
		card_index += 1
		
		player_deck_config[card_index] = {
			"rank": Card.Rank.BIG_JOKER,
			"suit": Card.Suit.JOKER,
			"spirit": Card.SpiritType.NONE
		}
		card_index += 1
	
	# AI使用默认配置（不需要调整）
	ai_deck_config = player_deck_config.duplicate(true)
	
	# 如果需要，尝试加载保存的配置
	if load_saved:
		load_deck_config()

# 应用卡组配置到实际牌堆
func apply_deck_config(deck: Array[Card], config: Dictionary) -> void:
	for i in range(min(deck.size(), 108)):
		if config.has(i):
			var card_data = config[i]
			var rank = card_data["rank"]
			var suit = card_data["suit"]
			var spirit = card_data.get("spirit", Card.SpiritType.NONE)
			
			# 验证rank和suit的有效性
			if rank >= Card.Rank.TWO and rank <= Card.Rank.ACE:
				deck[i].rank = rank as Card.Rank
			else:
				# 无效rank，使用默认值
				deck[i].rank = ((i % 13) + 2) as Card.Rank
				push_warning("Invalid rank value %d for card %d, using default" % [rank, i])
			
			if suit >= Card.Suit.SPADE and suit <= Card.Suit.DIAMOND:
				deck[i].suit = suit as Card.Suit
			else:
				# 无效suit，使用默认值
				deck[i].suit = (int(i / 13) % 4) as Card.Suit
				push_warning("Invalid suit value %d for card %d, using default" % [suit, i])
			
			# 应用牌灵属性
			if spirit >= Card.SpiritType.NONE and spirit <= Card.SpiritType.SUIT_SPIRIT:
				deck[i].spirit = spirit as Card.SpiritType
			else:
				# 无效spirit，使用默认值
				deck[i].spirit = Card.SpiritType.NONE
				push_warning("Invalid spirit value %d for card %d, using default" % [spirit, i])

# 更新玩家卡组配置
func update_player_deck_config(new_config: Dictionary) -> void:
	player_deck_config = new_config.duplicate(true)
	save_deck_config()

# 保存卡组配置
func save_deck_config() -> void:
	var save_data = {
		"player_deck_config": player_deck_config
	}
	
	var save_file = FileAccess.open("user://deck_config.save", FileAccess.WRITE)
	if save_file:
		save_file.store_var(save_data)
		save_file.close()

# 加载卡组配置
func load_deck_config() -> void:
	if not FileAccess.file_exists("user://deck_config.save"):
		return
	
	var save_file = FileAccess.open("user://deck_config.save", FileAccess.READ)
	if save_file:
		var save_data = save_file.get_var()
		if save_data.has("player_deck_config"):
			var loaded_config = save_data["player_deck_config"]
			# 验证并清理加载的配置
			if validate_deck_config(loaded_config):
				player_deck_config = loaded_config
			else:
				push_warning("Loaded deck config is invalid, using default")
				# 保持默认配置，不加载无效数据
		save_file.close()

# 验证卡组配置的有效性
func validate_deck_config(config: Dictionary) -> bool:
	if config.is_empty():
		return false
	
	# 检查是否有足够的牌
	if config.size() < 108:
		return false
	
	# 验证每张牌的数据
	for i in range(108):
		if not config.has(i):
			push_warning("Deck config missing card at index %d" % i)
			return false
		
		var card_data = config[i]
		if not card_data.has("rank") or not card_data.has("suit"):
			push_warning("Card data at index %d missing rank or suit" % i)
			return false
		
		var rank = card_data["rank"]
		var suit = card_data["suit"]
		
		# 验证rank范围（2-14，即TWO到ACE）
		if rank < Card.Rank.TWO or rank > Card.Rank.ACE:
			push_warning("Invalid rank %d at card %d" % [rank, i])
			return false
		
		# 验证suit范围（0-3，即SPADE到DIAMOND）
		if suit < Card.Suit.SPADE or suit > Card.Suit.DIAMOND:
			push_warning("Invalid suit %d at card %d" % [suit, i])
			return false
	
	return true

# 重置卡组配置
func reset_deck_config() -> void:
	var card_index = 0
	
	# 创建两副牌（108张）
	for deck_num in range(2):
		# 每副牌52张 + 2张王
		for suit in [Card.Suit.SPADE, Card.Suit.HEART, Card.Suit.CLUB, Card.Suit.DIAMOND]:
			for rank in range(Card.Rank.TWO, Card.Rank.ACE + 1):
				player_deck_config[card_index] = {
					"rank": rank,
					"suit": suit,
					"spirit": Card.SpiritType.NONE
				}
				card_index += 1
		
		# 添加大小王
		player_deck_config[card_index] = {
			"rank": Card.Rank.SMALL_JOKER,
			"suit": Card.Suit.JOKER,
			"spirit": Card.SpiritType.NONE
		}
		card_index += 1
		
		player_deck_config[card_index] = {
			"rank": Card.Rank.BIG_JOKER,
			"suit": Card.Suit.JOKER,
			"spirit": Card.SpiritType.NONE
		}
		card_index += 1
	
	save_deck_config()

# ========== Design2新增遗物效果函数 ==========

# 透视镜片：显示AI的一张关键牌
func show_ai_key_card() -> void:
	if ai_hand.is_empty():
		return
	
	# 查找关键牌（优先级：炸弹 > A > K > Q > J）
	var key_card: Card = null
	
	# 检查是否有炸弹
	var rank_counts = {}
	for card in ai_hand:
		if not rank_counts.has(card.rank):
			rank_counts[card.rank] = 0
		rank_counts[card.rank] += 1
	
	# 找炸弹
	for rank in rank_counts:
		if rank_counts[rank] >= 4:
			for card in ai_hand:
				if card.rank == rank:
					key_card = card
					break
			break
	
	# 如果没有炸弹，找最大的牌
	if key_card == null:
		for card in ai_hand:
			if key_card == null or card.rank > key_card.rank:
				key_card = card
	
	# TODO: 在UI上显示这张牌（可以通过信号传递）
	print("[透视镜片] AI的关键牌: ", key_card.get_display_text())

# 检查AI是否即将打出炸弹（炸弹预警器）
func check_ai_bomb_warning() -> bool:
	if not has_relic(Relic.RelicType.BOMB_DETECTOR):
		return false
	
	if ai_hand.is_empty():
		return false
	
	# 检查AI手牌中是否有炸弹
	var rank_counts = {}
	for card in ai_hand:
		if not rank_counts.has(card.rank):
			rank_counts[card.rank] = 0
		rank_counts[card.rank] += 1
	
	for count in rank_counts.values():
		if count >= 4:
			# TODO: 在UI上显示警告
			print("[炸弹预警器] 敌方有强力牌型准备！")
			return true
	
	return false

# 检查是否有遗物可以增强卡组调整
func get_modification_bonus() -> Dictionary:
	var bonus = {
		"extra_suit_change": false,  # 花色校准器
		"number_range": 1,           # 数字微调仪（默认±1，有遗物时±2）
		"can_convert": false         # 废牌转换器
	}
	
	if has_relic(Relic.RelicType.SUIT_CALIBRATOR):
		bonus["extra_suit_change"] = true
	
	if has_relic(Relic.RelicType.NUMBER_ADJUSTER):
		bonus["number_range"] = 2
	
	if has_relic(Relic.RelicType.CARD_CONVERTER):
		bonus["can_convert"] = true
	
	return bonus

# ========== 花色进度效果系统 ==========

# 获取指定花色的进度目标值（考虑遗物影响）
func get_suit_progress_goal(suit: Card.Suit) -> int:
	var goal = EnergyConfig.DEFAULT_SUIT_PROGRESS_GOAL
	
	# 【催化剂遗物】根据遗物调整目标值
	match suit:
		Card.Suit.DIAMOND:
			if has_relic(Relic.RelicType.DIAMOND_CATALYST):
				goal -= 1
		Card.Suit.CLUB:
			if has_relic(Relic.RelicType.CLUB_CATALYST):
				goal -= 1
		Card.Suit.HEART:
			if has_relic(Relic.RelicType.HEART_CATALYST):
				goal -= 1
		Card.Suit.SPADE:
			if has_relic(Relic.RelicType.SPADE_CATALYST):
				goal -= 1
	
	# 确保目标值至少为1
	return max(1, goal)

# 检查花色进度是否满足触发条件
func check_suit_progress_trigger(suit: Card.Suit) -> void:
	var goal = get_suit_progress_goal(suit)
	
	if suit_progress[suit] >= goal:
		trigger_suit_effect(suit)
		# 重置进度（扣除目标值，保留超出的部分）
		suit_progress[suit] -= goal
		# 发送重置后的进度信号
		emit_signal("suit_progress_changed", suit, suit_progress[suit])

# 触发花色效果
func trigger_suit_effect(suit: Card.Suit) -> void:
	match suit:
		Card.Suit.HEART:
			trigger_heart_effect()
		Card.Suit.DIAMOND:
			trigger_diamond_effect()
		Card.Suit.CLUB:
			trigger_club_effect()
		Card.Suit.SPADE:
			trigger_spade_effect()

# 红桃效果：复制最大的牌
func trigger_heart_effect() -> void:
	if player_hand.is_empty():
		print("[红桃效果] 手牌为空，无法复制")
		return
	
	# 找到最大的牌
	var max_card: Card = null
	for card in player_hand:
		if max_card == null or card.get_weight(current_level) > max_card.get_weight(current_level):
			max_card = card
	
	if max_card:
		# 复制这张牌（创建一个新的Card对象）
		var copied_card = Card.new(max_card.suit, max_card.rank)
		player_hand.append(copied_card)
		sort_player_hand()
		
		var effect_desc = "复制了最大的牌：%s" % max_card.get_display_text()
		print("[红桃效果] ", effect_desc)
		emit_signal("suit_effect_triggered", Card.Suit.HEART, effect_desc)

# 方块效果：丢弃最小的牌
func trigger_diamond_effect() -> void:
	if player_hand.is_empty():
		print("[方块效果] 手牌为空，无法丢弃")
		return
	
	# 【方块单牌清除】优先丢弃没有配对的单张
	var min_card: Card = null
	if has_relic(Relic.RelicType.DIAMOND_SINGLE_PURGE):
		# 统计每个点数的牌数
		var rank_counts = {}
		for card in player_hand:
			if not rank_counts.has(card.rank):
				rank_counts[card.rank] = []
			rank_counts[card.rank].append(card)
		
		# 找到最小的单张牌
		for card in player_hand:
			if rank_counts[card.rank].size() == 1:  # 单张
				if min_card == null or card.get_weight(current_level) < min_card.get_weight(current_level):
					min_card = card
		
		# 如果没有单张，就找普通的最小牌
		if min_card == null:
			for card in player_hand:
				if min_card == null or card.get_weight(current_level) < min_card.get_weight(current_level):
					min_card = card
	else:
		# 普通逻辑：找到最小的牌
		for card in player_hand:
			if min_card == null or card.get_weight(current_level) < min_card.get_weight(current_level):
				min_card = card
	
	if min_card:
		var cards_to_discard = [min_card]
		var effect_desc = "丢弃了最小的牌：%s" % min_card.get_display_text()
		
		# 【方块对子清除】若最小牌是对子，则全部丢弃
		if has_relic(Relic.RelicType.DIAMOND_PAIR_PURGE):
			var pair_cards = []
			for card in player_hand:
				if card.rank == min_card.rank:
					pair_cards.append(card)
			
			if pair_cards.size() >= 2:
				cards_to_discard = pair_cards
				effect_desc = "丢弃了对子：%s × %d" % [min_card.get_display_text(), pair_cards.size()]
		
		# 执行丢弃
		for card in cards_to_discard:
			player_hand.erase(card)
		
		print("[方块效果] ", effect_desc)
		emit_signal("suit_effect_triggered", Card.Suit.DIAMOND, effect_desc)
		
		# 【方块连锁清除】若丢弃的牌小于10，再触发一次
		if has_relic(Relic.RelicType.DIAMOND_LOW_CHAIN):
			if min_card.rank < Card.Rank.TEN:
				print("[方块连锁清除] 触发连锁效果")
				# 防止无限递归，只触发一次
				if not has_meta("diamond_chain_triggered"):
					set_meta("diamond_chain_triggered", true)
					# 延迟触发，让UI有时间更新
					await get_tree().create_timer(0.5).timeout
					trigger_diamond_effect()
					remove_meta("diamond_chain_triggered")

# 梅花效果：随机冻结对手三张牌
func trigger_club_effect() -> void:
	if ai_player == null or ai_player.hand.is_empty():
		print("[梅花效果] AI无牌，无法冻结")
		return
	
	# 【梅花冻结强化】多冻结一张
	var base_freeze_count = 3
	if has_relic(Relic.RelicType.CLUB_FREEZE_PLUS):
		base_freeze_count += 1
	
	# 随机选择最多N张AI的牌进行冻结
	var cards_to_freeze = min(base_freeze_count, ai_player.hand.size())
	var shuffled_hand = ai_player.hand.duplicate()
	shuffled_hand.shuffle()
	
	# 获取或创建冻结卡牌列表
	if not ai_player.has_meta("frozen_cards"):
		ai_player.set_meta("frozen_cards", {})  # 改为字典，存储{card: remaining_turns}
	
	var frozen_cards = ai_player.get_meta("frozen_cards")
	
	# 【梅花冻结延长】多持续一回合
	var freeze_duration = 2  # 基础持续2回合
	if has_relic(Relic.RelicType.CLUB_FREEZE_EXTEND):
		freeze_duration += 1
	
	var newly_frozen = 0
	for i in range(cards_to_freeze):
		var card = shuffled_hand[i]
		# 添加到冻结列表（如果已冻结则延长时间）
		if not frozen_cards.has(card):
			frozen_cards[card] = freeze_duration
			newly_frozen += 1
		else:
			# 已冻结的牌，刷新冻结时间
			frozen_cards[card] = freeze_duration
	
	# 更新元数据
	ai_player.set_meta("frozen_cards", frozen_cards)
	
	var effect_desc = "冻结了对手 %d 张牌（持续%d回合）" % [newly_frozen, freeze_duration]
	print("[梅花效果] ", effect_desc)
	emit_signal("suit_effect_triggered", Card.Suit.CLUB, effect_desc)

# 黑桃效果：让对方随机摸一张牌
func trigger_spade_effect() -> void:
	if ai_deck.is_empty():
		print("[黑桃效果] AI牌堆为空，无法摸牌")
		return
	
	# 从AI牌堆顶摸一张牌
	var drawn_card = ai_deck.pop_front()
	if drawn_card and ai_player:
		ai_player.hand.append(drawn_card)
		
		var effect_desc = "让对手摸了一张牌"
		print("[黑桃效果] ", effect_desc)
		emit_signal("suit_effect_triggered", Card.Suit.SPADE, effect_desc)

# ========== 冻结系统 ==========

# 更新冻结计数器（每个AI回合调用）
func update_freeze_counters() -> void:
	if not ai_player or not ai_player.has_meta("frozen_cards"):
		return
	
	var frozen_cards = ai_player.get_meta("frozen_cards")
	if not frozen_cards is Dictionary:
		return
	
	# 减少所有冻结牌的剩余回合数
	var cards_to_unfreeze = []
	for card in frozen_cards:
		frozen_cards[card] -= 1
		if frozen_cards[card] <= 0:
			cards_to_unfreeze.append(card)
	
	# 移除已解冻的牌
	for card in cards_to_unfreeze:
		frozen_cards.erase(card)
		print("[冻结系统] ", card.get_display_text(), " 已解冻")
	
	# 更新元数据
	ai_player.set_meta("frozen_cards", frozen_cards)
	
	# 【完全冻结控制】检查是否所有AI手牌都被冻结
	if has_relic(Relic.RelicType.FULL_FREEZE_CONTROL):
		check_full_freeze_control()

# 检查完全冻结控制效果
func check_full_freeze_control() -> void:
	if not ai_player or not ai_player.has_meta("frozen_cards"):
		return
	
	var frozen_cards = ai_player.get_meta("frozen_cards")
	if not frozen_cards is Dictionary or frozen_cards.is_empty():
		return
	
	# 检查是否所有AI手牌都被冻结
	if frozen_cards.size() >= ai_player.hand.size():
		print("[完全冻结控制] AI所有手牌都被冻结！")
		# TODO: 在UI上提示玩家可以选择丢弃一张AI的牌
		# 这需要在Main.gd中实现UI交互
		# 暂时自动丢弃最大的牌
		var max_card: Card = null
		for card in frozen_cards:
			if max_card == null or card.get_weight(current_level) > max_card.get_weight(current_level):
				max_card = card
		
		if max_card and ai_player.hand.has(max_card):
			ai_player.hand.erase(max_card)
			frozen_cards.erase(max_card)
			ai_player.set_meta("frozen_cards", frozen_cards)
			print("[完全冻结控制] 强制丢弃AI的牌：", max_card.get_display_text())

# 获取当前冻结的牌列表（用于UI显示）
func get_frozen_cards() -> Array:
	if not ai_player or not ai_player.has_meta("frozen_cards"):
		return []
	
	var frozen_cards = ai_player.get_meta("frozen_cards")
	if not frozen_cards is Dictionary:
		return []
	
	return frozen_cards.keys()

# ========== 金币和遗物管理系统 ==========

# 添加金币
func add_coins(amount: int) -> void:
	player_coins += amount
	coins_changed.emit(player_coins)
	print("[金币系统] 获得金币: ", amount, " 当前金币: ", player_coins)

# 消费金币
func spend_coins(amount: int) -> bool:
	if player_coins >= amount:
		player_coins -= amount
		coins_changed.emit(player_coins)
		print("[金币系统] 消费金币: ", amount, " 剩余金币: ", player_coins)
		return true
	else:
		print("[金币系统] 金币不足！需要: ", amount, " 拥有: ", player_coins)
		return false

# 卖出遗物
func sell_relic(relic: Relic) -> bool:
	# 检查是否拥有该遗物
	var index = player_relics.find(relic)
	if index < 0:
		push_warning("尝试卖出未拥有的遗物")
		return false
	
	# 获取售价
	var sell_price = Relic.get_sell_price(relic.rarity)
	
	# 移除遗物
	player_relics.remove_at(index)
	
	# 增加金币
	add_coins(sell_price)
	
	# 发出信号
	relic_sold.emit(relic, sell_price)
	
	print("[遗物系统] 卖出遗物: ", relic.relic_name, " 获得金币: ", sell_price)
	return true

# 添加遗物（调试用）
func add_relic(relic_type: Relic.RelicType) -> bool:
	# 检查是否已满
	if player_relics.size() >= max_relics:
		push_warning("遗物槽位已满，无法添加遗物")
		return false
	
	# 检查是否已拥有该遗物
	for existing_relic in player_relics:
		if existing_relic.relic_type == relic_type:
			push_warning("已拥有该遗物，无法重复添加")
			return false
	
	# 创建并添加遗物
	var new_relic = Relic.new(relic_type)
	player_relics.append(new_relic)
	relic_obtained.emit(new_relic)
	
	print("[遗物系统] 添加遗物: ", new_relic.relic_name)
	return true

# ========== 存档系统 ==========

# 自动保存游戏
func auto_save() -> void:
	if current_save_slot < 0:
		return  # 没有选择存档槽位，不保存
	
	SaveSystem.save_game(current_save_slot, self)

# 手动保存游戏
func save_game() -> bool:
	if current_save_slot < 0:
		push_warning("没有选择存档槽位")
		return false
	
	return SaveSystem.save_game(current_save_slot, self)

# 加载游戏
func load_game(slot_id: int) -> bool:
	if SaveSystem.load_game(slot_id, self):
		current_save_slot = slot_id
		return true
	return false

# 新建游戏
func new_game_from_slot(slot_id: int) -> void:
	SaveSystem.new_game(self)
	current_save_slot = slot_id
	# 保存初始状态
	auto_save()
