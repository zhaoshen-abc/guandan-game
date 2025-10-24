extends Node
class_name Card

# 花色枚举
enum Suit {
	SPADE,    # 黑桃
	HEART,    # 红桃
	CLUB,     # 梅花
	DIAMOND,  # 方块
	JOKER     # 王
}

# 点数枚举
enum Rank {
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

var suit: Suit
var rank: Rank = Rank.TWO
var level_rank: int = 2  # 当前级牌，默认从2开始

func _init(s: Suit, r: Rank):
	suit = s
	rank = r

# 获取卡牌显示文本
func get_display_text() -> String:
	if rank == Rank.SMALL_JOKER:
		return "小王"
	elif rank == Rank.BIG_JOKER:
		return "大王"
	
	var rank_str = ""
	match rank:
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

