extends Node
class_name Relic

# 遗物品质枚举
enum Rarity {
	WHITE,   # 白色 - 普通关掉落
	BLUE,    # 蓝色 - 精英关掉落
	PURPLE,  # 紫色 - BOSS关掉落
	GOLD     # 金色 - 隐藏任务掉落
}

# 遗物类型枚举
enum RelicType {
	# 白色遗物
	BRONZE_TOKEN,        # 青铜令牌：多摸1张起始手牌
	CLOTH_WRISTBAND,     # 粗布护腕：首次Pass不消耗补充牌堆
	
	# 蓝色遗物
	RED_HARE,            # 赤兔马：出牌顺序提前1位
	JIANGDONG_SHIP,      # 江东战船：顺子压制效果
	
	# 紫色遗物
	ZHUGE_CROSSBOW,      # 诸葛连弩：顺子长度+1
	WEI_KING_SEAL,       # 魏王印：额外触发1次武将技能
	
	# 金色遗物
	BAGUA_ARRAY,         # 八卦阵：查看AI手牌关键牌
	BRONZE_SPARROW,      # 铜雀台：复制AI顺子牌
}

var relic_type: RelicType
var rarity: Rarity
var relic_name: String
var description: String
var is_active: bool = false  # 本局是否已激活（某些遗物每局限1次）

func _init(type: RelicType):
	relic_type = type
	rarity = get_relic_rarity(type)
	relic_name = get_relic_name(type)
	description = get_relic_description(type)

# 获取遗物品质
static func get_relic_rarity(type: RelicType) -> Rarity:
	match type:
		RelicType.BRONZE_TOKEN, RelicType.CLOTH_WRISTBAND:
			return Rarity.WHITE
		RelicType.RED_HARE, RelicType.JIANGDONG_SHIP:
			return Rarity.BLUE
		RelicType.ZHUGE_CROSSBOW, RelicType.WEI_KING_SEAL:
			return Rarity.PURPLE
		RelicType.BAGUA_ARRAY, RelicType.BRONZE_SPARROW:
			return Rarity.GOLD
	return Rarity.WHITE

# 获取遗物名称
static func get_relic_name(type: RelicType) -> String:
	match type:
		RelicType.BRONZE_TOKEN:
			return "青铜令牌"
		RelicType.CLOTH_WRISTBAND:
			return "粗布护腕"
		RelicType.RED_HARE:
			return "赤兔马"
		RelicType.JIANGDONG_SHIP:
			return "江东战船"
		RelicType.ZHUGE_CROSSBOW:
			return "诸葛连弩"
		RelicType.WEI_KING_SEAL:
			return "魏王印"
		RelicType.BAGUA_ARRAY:
			return "八卦阵"
		RelicType.BRONZE_SPARROW:
			return "铜雀台"
	return ""

# 获取遗物描述
static func get_relic_description(type: RelicType) -> String:
	match type:
		RelicType.BRONZE_TOKEN:
			return "每局多摸1张起始手牌，优先摸顺子连贯数"
		RelicType.CLOTH_WRISTBAND:
			return "首次Pass不消耗补充牌堆，下次摸牌优先摸顺子缺位数"
		RelicType.RED_HARE:
			return "玩家出牌顺序提前1位，可优先用顺子压制AI"
		RelicType.JIANGDONG_SHIP:
			return "打出顺子后，下轮AI不可出比该顺子大的牌型（持续1轮）"
		RelicType.ZHUGE_CROSSBOW:
			return "顺子长度可视为+1（如4张连贯牌可按5张顺子规则出牌）"
		RelicType.WEI_KING_SEAL:
			return "每局可额外触发1次武将主动技能（限顺子相关技能）"
		RelicType.BAGUA_ARRAY:
			return "查看AI手牌中1张顺子关键牌"
		RelicType.BRONZE_SPARROW:
			return "每局可复制1张AI打出的顺子牌，加入自身手牌组新顺子"
	return ""

# 重置每局状态
func reset_per_game():
	is_active = false

# 获取品质颜色
static func get_rarity_color(relic_rarity: Rarity) -> Color:
	match relic_rarity:
		Rarity.WHITE:
			return Color(0.8, 0.8, 0.8)  # 白色
		Rarity.BLUE:
			return Color(0.3, 0.5, 1.0)  # 蓝色
		Rarity.PURPLE:
			return Color(0.7, 0.3, 1.0)  # 紫色
		Rarity.GOLD:
			return Color(1.0, 0.8, 0.0)  # 金色
	return Color.WHITE

# 应用遗物效果（开局时）
func apply_start_effect(game_state: Dictionary) -> void:
	match relic_type:
		RelicType.BRONZE_TOKEN:
			# 多摸1张起始手牌
			if game_state.has("player_deck") and game_state["player_deck"].size() > 0:
				var deck = game_state["player_deck"] as Array
				if game_state.has("player_hand"):
					var hand = game_state["player_hand"] as Array
					hand.append(deck.pop_back())

# 应用遗物效果（Pass时）
func apply_pass_effect(game_state: Dictionary) -> void:
	match relic_type:
		RelicType.CLOTH_WRISTBAND:
			if not is_active:
				# 首次Pass不消耗补充牌堆
				game_state["skip_deck_consume"] = true
				is_active = true

# 应用遗物效果（出顺子后）
func apply_straight_effect(game_state: Dictionary) -> void:
	match relic_type:
		RelicType.JIANGDONG_SHIP:
			# AI下轮不能出更大的牌
			game_state["ai_suppressed"] = true

# 检查是否可以修改顺子长度
func can_modify_straight_length() -> bool:
	return relic_type == RelicType.ZHUGE_CROSSBOW

# 检查是否可以额外使用技能
func can_use_extra_skill() -> bool:
	return relic_type == RelicType.WEI_KING_SEAL

# 检查是否可以查看AI手牌
func can_peek_ai_hand() -> bool:
	return relic_type == RelicType.BAGUA_ARRAY

# 检查是否可以复制AI顺子
func can_copy_ai_straight() -> bool:
	return relic_type == RelicType.BRONZE_SPARROW and not is_active

