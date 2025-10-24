extends Node

enum GameState {
	MENU,
	PLAYING,
	GAME_OVER
}

var state: GameState = GameState.MENU
var current_level: int = 2

var player_hand: Array[Card] = []
var ai_hand: Array[Card] = []
var ai_player: AIPlayer = AIPlayer.new()

var last_pattern: CardPattern = CardPattern.new(CardPattern.PatternType.INVALID, [])
var selected_cards: Array[Card] = []

var current_turn: int = 0  # 0 = 玩家, 1 = AI
var last_played_by: int = -1  # 上一次出牌的玩家

signal game_started
signal cards_dealt
signal turn_changed(player_index: int)
signal cards_played(player_index: int, cards: Array)
signal game_over(winner: int)

func _ready():
	ai_player.current_level = current_level
	add_child(ai_player)

# 开始游戏
func start_game() -> void:
	state = GameState.PLAYING
	current_level = 2
	
	# 创建并洗牌
	var deck = Deck.create_deck()
	Deck.shuffle(deck)
	
	# 发牌，每人27张
	var hands = Deck.deal(deck, 2, 27)
	player_hand = hands[0]
	ai_hand = hands[1]
	
	# 排序
	sort_player_hand()
	ai_player.set_hand(ai_hand)
	
	# 重置游戏状态
	last_pattern = CardPattern.new(CardPattern.PatternType.INVALID, [])
	selected_cards.clear()
	current_turn = 0  # 玩家先手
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
	
	last_pattern = pattern
	last_played_by = 0
	cards_played.emit(0, selected_cards.duplicate())
	selected_cards.clear()
	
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
	
	# 如果上一次是自己出的牌，需要继续出
	if last_played_by == 0:
		return
	
	# 切换到AI回合
	switch_turn()

# AI出牌
func ai_play_turn() -> void:
	if current_turn != 1:
		return
	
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
		
		# 检查AI是否获胜
		if ai_player.hand.is_empty():
			end_game(1)
			return
		
		# 切换回玩家回合
		switch_turn()

# AI过牌
func ai_pass() -> void:
	# 如果上一次是AI自己出的牌，需要继续出（不应该发生）
	if last_played_by == 1:
		last_pattern = CardPattern.new(CardPattern.PatternType.INVALID, [])
		ai_play_turn()
		return
	
	# 发出过牌信号
	cards_played.emit(1, [])
	
	# 切换回玩家回合
	switch_turn()

# 切换回合
func switch_turn() -> void:
	current_turn = 1 - current_turn
	turn_changed.emit(current_turn)

# 结束游戏
func end_game(winner: int) -> void:
	state = GameState.GAME_OVER
	game_over.emit(winner)

# 重新开始游戏
func restart_game() -> void:
	start_game()

# 退出游戏
func quit_game() -> void:
	get_tree().quit()

