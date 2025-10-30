extends Node
class_name Card

# 花色枚举
enum Suit {
	SPADE,    # 黑桃
	HEART,    # 红桃
	CLUB,     # 梅花
	DIAMOND,  # 方块
	JOKER,    # 王
	WILD_X    # X花色（癞子花色，已弃用）
}

# 点数枚举
enum Rank {
	WILD_X = 0,        # X点数（癞子点数，已弃用）
	TWO = 2,
	THREE = 3,
	FOUR = 4,
	FIVE = 5,
	SIX = 6,
	SEVEN = 7,
	EIGHT = 8,
	NINE = 9,
	TEN = 10,
	JACK = 11,
	QUEEN = 12,
	KING = 13,
	ACE = 14,
	SMALL_JOKER = 15,  # 小王
	BIG_JOKER = 16     # 大王
}

# 牌灵类型枚举
enum SpiritType {
	NONE,          # 无牌灵
	NUMBER_SPIRIT, # 数字牌灵（红色三角）- 可代替同花色不同数字的牌
	SUIT_SPIRIT    # 花色牌灵（蓝色三角）- 可代替同数字不同花色的牌
}

var suit: Suit
var rank: Rank = Rank.TWO
var level_rank: int = 2  # 当前级牌，默认从2开始
var spirit: SpiritType = SpiritType.NONE  # 牌灵类型

func _init(s: Suit, r: Rank):
	suit = s
	rank = r

# 检查是否是癞子牌（已弃用，保留用于兼容）
func is_wild() -> bool:
	return suit == Suit.WILD_X or rank == Rank.WILD_X

# 检查是否有牌灵
func has_spirit() -> bool:
	return spirit != SpiritType.NONE

# 检查花色是否匹配（考虑牌灵）
func suit_matches(target_suit: Suit) -> bool:
	# 旧系统的癞子兼容
	if suit == Suit.WILD_X:
		return true
	if target_suit == Suit.WILD_X:
		return true
	
	# 花色牌灵可以匹配任意花色
	if spirit == SpiritType.SUIT_SPIRIT:
		return true
	
	return suit == target_suit

# 检查点数是否匹配（考虑牌灵）
func rank_matches(target_rank: Rank) -> bool:
	# 旧系统的癞子兼容
	if rank == Rank.WILD_X:
		return true
	if target_rank == Rank.WILD_X:
		return true
	
	# 数字牌灵可以匹配任意点数
	if spirit == SpiritType.NUMBER_SPIRIT:
		return true
	
	return rank == target_rank

# 检查花色是否可以用于组合（考虑花色牌灵，但排除炸弹）
func can_substitute_suit_for(target_suit: Suit, is_bomb_pattern: bool = false) -> bool:
	# 炸弹不能使用牌灵
	if is_bomb_pattern:
		return suit == target_suit
	
	# 花色牌灵可以代替同数字的其他花色
	if spirit == SpiritType.SUIT_SPIRIT and suit != target_suit:
		return true
	
	return suit == target_suit

# 检查点数是否可以用于组合（考虑数字牌灵，但排除炸弹）
func can_substitute_rank_for(target_rank: Rank, is_bomb_pattern: bool = false) -> bool:
	# 炸弹不能使用牌灵
	if is_bomb_pattern:
		return rank == target_rank
	
	# 数字牌灵可以代替同花色的其他数字
	if spirit == SpiritType.NUMBER_SPIRIT and rank != target_rank:
		return true
	
	return rank == target_rank

# 获取卡牌显示文本
func get_display_text() -> String:
	if rank == Rank.SMALL_JOKER:
		return "小王"
	elif rank == Rank.BIG_JOKER:
		return "大王"
	
	var rank_str = ""
	match rank:
		Rank.WILD_X:
			rank_str = "X"
		Rank.JACK:
			rank_str = "J"
		Rank.QUEEN:
			rank_str = "Q"
		Rank.KING:
			rank_str = "K"
		Rank.ACE:
			rank_str = "A"
		_:
			rank_str = str(rank)
	
	var suit_str = ""
	match suit:
		Suit.WILD_X:
			suit_str = "X"
		Suit.SPADE:
			suit_str = "♠"
		Suit.HEART:
			suit_str = "♥"
		Suit.CLUB:
			suit_str = "♣"
		Suit.DIAMOND:
			suit_str = "♦"
	
	return suit_str + rank_str

# 获取卡牌权重（用于比较大小）
func get_weight(current_level: int) -> int:
	# 大王 > 小王 > 级牌 > A > K > ... > 3 > 2
	if rank == Rank.BIG_JOKER:
		return 1000
	elif rank == Rank.SMALL_JOKER:
		return 900
	elif rank == current_level:
		return 800  # 级牌
	elif rank == Rank.ACE:
		return 14
	elif rank == Rank.KING:
		return 13
	elif rank == Rank.QUEEN:
		return 12
	elif rank == Rank.JACK:
		return 11
	else:
		return rank

# 比较两张牌的大小
static func compare(a: Card, b: Card, current_level: int) -> bool:
	return a.get_weight(current_level) > b.get_weight(current_level)

# 获取花色名称（静态方法）
static func get_suit_name(card_suit: Suit) -> String:
	match card_suit:
		Suit.WILD_X:
			return "X花色"
		Suit.SPADE:
			return "黑桃"
		Suit.HEART:
			return "红桃"
		Suit.CLUB:
			return "梅花"
		Suit.DIAMOND:
			return "方块"
		Suit.JOKER:
			return "王"
	return "未知"

# 获取点数名称（静态方法）
static func get_rank_name(card_rank: Rank) -> String:
	match card_rank:
		Rank.WILD_X:
			return "X"
		Rank.TWO:
			return "2"
		Rank.THREE:
			return "3"
		Rank.FOUR:
			return "4"
		Rank.FIVE:
			return "5"
		Rank.SIX:
			return "6"
		Rank.SEVEN:
			return "7"
		Rank.EIGHT:
			return "8"
		Rank.NINE:
			return "9"
		Rank.TEN:
			return "10"
		Rank.JACK:
			return "J"
		Rank.QUEEN:
			return "Q"
		Rank.KING:
			return "K"
		Rank.ACE:
			return "A"
		Rank.SMALL_JOKER:
			return "小王"
		Rank.BIG_JOKER:
			return "大王"
	return "未知"

