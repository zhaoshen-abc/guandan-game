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
	# 旧遗物（保留）
	BRONZE_TOKEN,        # 青铜令牌：多摸1张起始手牌
	CLOTH_WRISTBAND,     # 粗布护腕：首次Pass不消耗补充牌堆
	RED_HARE,            # 赤兔马：出牌顺序提前1位
	JIANGDONG_SHIP,      # 江东战船：顺子压制效果
	ZHUGE_CROSSBOW,      # 诸葛连弩：顺子长度+1
	WEI_KING_SEAL,       # 魏王印：额外触发1次武将技能
	BAGUA_ARRAY,         # 八卦阵：查看AI手牌关键牌
	BRONZE_SPARROW,      # 铜雀台：复制AI顺子牌
	
	# Design2新增遗物（普通品质）
	SUIT_CALIBRATOR,     # 花色校准器：额外调整1张牌的花色
	NUMBER_ADJUSTER,     # 数字微调仪：数字可调整±2
	PERSPECTIVE_LENS,    # 透视镜片：查看AI手牌1张关键牌
	BOMB_AMPLIFIER,      # 炸弹增效符：炸弹得分翻倍
	CARD_CONVERTER,      # 废牌转换器：转化为已有牌
	STRAIGHT_CONNECTOR,  # 顺牌连接器：连接首尾顺子
	SINGLE_ENHANCER,     # 单牌强化剂：J以上单牌压制力提升
	MEMORY_FRAGMENT,     # 记忆碎片：额外1次调整机会
	BOMB_DETECTOR,       # 炸弹预警器：AI炸弹提示
	PATTERN_SOLIDIFIER,  # 牌型固化器：选定牌型优先级提升
	
	# 花色进度条系统遗物
	FACE_CARD_BOOSTER,   # 人头增幅器：人头牌获得双倍花色进度
	DIAMOND_CATALYST,    # 方块催化剂：方块进度条完成需求-1
	CLUB_CATALYST,       # 梅花催化剂：梅花进度条完成需求-1
	HEART_CATALYST,      # 红桃催化剂：红桃进度条完成需求-1
	SPADE_CATALYST,      # 黑桃催化剂：黑桃进度条完成需求-1
	DIAMOND_SINGLE_PURGE,# 方块单牌清除：方块进度完成后优先丢弃单张
	DIAMOND_PAIR_PURGE,  # 方块对子清除：方块进度完成后对子全丢
	DIAMOND_LOW_CHAIN,   # 方块连锁清除：丢弃小于10的牌再触发一次
	CLUB_FREEZE_PLUS,    # 梅花冻结强化：梅花进度完成后多冻结一张
	CLUB_FREEZE_EXTEND,  # 梅花冻结延长：梅花冻结多持续一回合
	FREEZE_VISUALIZER,   # 冻结可视化：被冻结的卡牌变透明
	FULL_FREEZE_CONTROL, # 完全冻结控制：对手全被冻结后可丢弃一张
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
		# Design2新增遗物都是普通品质（每局战斗后都获得）
		RelicType.SUIT_CALIBRATOR, RelicType.NUMBER_ADJUSTER, RelicType.PERSPECTIVE_LENS, \
		RelicType.BOMB_AMPLIFIER, RelicType.CARD_CONVERTER, RelicType.STRAIGHT_CONNECTOR, \
		RelicType.SINGLE_ENHANCER, RelicType.MEMORY_FRAGMENT, RelicType.BOMB_DETECTOR, \
		RelicType.PATTERN_SOLIDIFIER:
			return Rarity.WHITE
		# 花色进度条系统遗物（白色普通品质）
		RelicType.FACE_CARD_BOOSTER, RelicType.DIAMOND_CATALYST, RelicType.CLUB_CATALYST, \
		RelicType.HEART_CATALYST, RelicType.SPADE_CATALYST, RelicType.DIAMOND_SINGLE_PURGE, \
		RelicType.DIAMOND_PAIR_PURGE, RelicType.DIAMOND_LOW_CHAIN, RelicType.CLUB_FREEZE_PLUS, \
		RelicType.CLUB_FREEZE_EXTEND, RelicType.FREEZE_VISUALIZER, RelicType.FULL_FREEZE_CONTROL:
			return Rarity.WHITE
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
		# Design2新增遗物
		RelicType.SUIT_CALIBRATOR:
			return "花色校准器"
		RelicType.NUMBER_ADJUSTER:
			return "数字微调仪"
		RelicType.PERSPECTIVE_LENS:
			return "透视镜片"
		RelicType.BOMB_AMPLIFIER:
			return "炸弹增效符"
		RelicType.CARD_CONVERTER:
			return "废牌转换器"
		RelicType.STRAIGHT_CONNECTOR:
			return "顺牌连接器"
		RelicType.SINGLE_ENHANCER:
			return "单牌强化剂"
		RelicType.MEMORY_FRAGMENT:
			return "记忆碎片"
		RelicType.BOMB_DETECTOR:
			return "炸弹预警器"
		RelicType.PATTERN_SOLIDIFIER:
			return "牌型固化器"
		# 花色进度条系统遗物名称
		RelicType.FACE_CARD_BOOSTER:
			return "人头增幅器"
		RelicType.DIAMOND_CATALYST:
			return "方块催化剂"
		RelicType.CLUB_CATALYST:
			return "梅花催化剂"
		RelicType.HEART_CATALYST:
			return "红桃催化剂"
		RelicType.SPADE_CATALYST:
			return "黑桃催化剂"
		RelicType.DIAMOND_SINGLE_PURGE:
			return "方块单牌清除"
		RelicType.DIAMOND_PAIR_PURGE:
			return "方块对子清除"
		RelicType.DIAMOND_LOW_CHAIN:
			return "方块连锁清除"
		RelicType.CLUB_FREEZE_PLUS:
			return "梅花冻结强化"
		RelicType.CLUB_FREEZE_EXTEND:
			return "梅花冻结延长"
		RelicType.FREEZE_VISUALIZER:
			return "冻结可视化"
		RelicType.FULL_FREEZE_CONTROL:
			return "完全冻结控制"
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
		# Design2新增遗物
		RelicType.SUIT_CALIBRATOR:
			return "使用卡组调整功能时，可额外选择1张卡牌仅修改其花色（不占用原调整次数）"
		RelicType.NUMBER_ADJUSTER:
			return "进行卡牌数字调整时，允许将目标卡牌的数字向上或向下变更2点（例如梅花3→梅花5）"
		RelicType.PERSPECTIVE_LENS:
			return "每局战斗开始前，可查看AI对手初始手牌中的1张关键卡牌（如炸弹、大牌单张）"
		RelicType.BOMB_AMPLIFIER:
			return "本局战斗中，你打出的所有炸弹得分翻倍，快速拉开与AI的得分差距"
		RelicType.CARD_CONVERTER:
			return "卡组调整时，可选择将1张不想要的卡牌直接转化为当前卡组中已有的任意1张卡牌"
		RelicType.STRAIGHT_CONNECTOR:
			return "若手牌中有首尾相连的杂花顺（如45678和8910JQ），可将其视为一个完整顺子打出"
		RelicType.SINGLE_ENHANCER:
			return "手牌中所有J以上的高单牌，在单独打出时压制力提升（可优先于对手同数值单牌出牌）"
		RelicType.MEMORY_FRAGMENT:
			return "每局战斗结束后，额外获得1次卡组调整机会，可用于修改花色或数字"
		RelicType.BOMB_DETECTOR:
			return "当AI对手即将打出炸弹时，界面会弹出模糊提示（如\"敌方有强力牌型准备\"）"
		RelicType.PATTERN_SOLIDIFIER:
			return "选择1种核心牌型（如对子、顺子），本局战斗中该类型牌型的出牌优先级始终高于AI同类型牌型"
		# 花色进度条系统遗物描述
		RelicType.FACE_CARD_BOOSTER:
			return "打出J、Q、K人头牌时，获得双倍的花色进度条增长，快速完成花色进度目标"
		RelicType.DIAMOND_CATALYST:
			return "方块花色进度条的完成需求数量减少1，更容易触发方块进度条完成奖励"
		RelicType.CLUB_CATALYST:
			return "梅花花色进度条的完成需求数量减少1，更容易触发梅花进度条完成奖励"
		RelicType.HEART_CATALYST:
			return "红桃花色进度条的完成需求数量减少1，更容易触发红桃进度条完成奖励"
		RelicType.SPADE_CATALYST:
			return "黑桃花色进度条的完成需求数量减少1，更容易触发黑桃进度条完成奖励"
		RelicType.DIAMOND_SINGLE_PURGE:
			return "方块进度条完成后触发丢弃效果时，优先选择手牌中没有配对的单张卡牌进行丢弃"
		RelicType.DIAMOND_PAIR_PURGE:
			return "方块进度条完成后若要丢弃的最小牌是对子，则将对子的两张牌全部丢弃"
		RelicType.DIAMOND_LOW_CHAIN:
			return "方块进度条完成后，若要丢弃的牌数值小于10，则再触发一次丢弃效果（每次最多触发一次）"
		RelicType.CLUB_FREEZE_PLUS:
			return "梅花进度条完成后触发冻结效果时，额外多冻结对手1张手牌"
		RelicType.CLUB_FREEZE_EXTEND:
			return "梅花进度条完成后触发的冻结效果持续时间额外延长1回合"
		RelicType.FREEZE_VISUALIZER:
			return "对手被冻结的卡牌在界面上显示为半透明状态，方便识别已冻结的牌"
		RelicType.FULL_FREEZE_CONTROL:
			return "当对手的所有手牌都被冻结时，你可以选择并强制丢弃对手的1张已冻结手牌"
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

# 获取遗物售价（根据品质）
static func get_sell_price(relic_rarity: Rarity) -> int:
	match relic_rarity:
		Rarity.WHITE:
			return 10  # 白色遗物售价10金币
		Rarity.BLUE:
			return 30  # 蓝色遗物售价30金币
		Rarity.PURPLE:
			return 60  # 紫色遗物售价60金币
		Rarity.GOLD:
			return 100  # 金色遗物售价100金币
	return 10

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

# Design2新增遗物效果检查

# 检查是否有花色校准器（卡组调整时额外调整1张花色）
func has_suit_calibrator() -> bool:
	return relic_type == RelicType.SUIT_CALIBRATOR

# 检查是否有数字微调仪（数字可调整±2）
func has_number_adjuster() -> bool:
	return relic_type == RelicType.NUMBER_ADJUSTER

# 检查是否有透视镜片（查看AI手牌）
func has_perspective_lens() -> bool:
	return relic_type == RelicType.PERSPECTIVE_LENS and not is_active

# 检查是否有炸弹增效符（炸弹得分翻倍）
func has_bomb_amplifier() -> bool:
	return relic_type == RelicType.BOMB_AMPLIFIER

# 检查是否有废牌转换器（转化为已有牌）
func has_card_converter() -> bool:
	return relic_type == RelicType.CARD_CONVERTER

# 检查是否有顺牌连接器（连接首尾顺子）
func has_straight_connector() -> bool:
	return relic_type == RelicType.STRAIGHT_CONNECTOR

# 检查是否有单牌强化剂（J以上单牌压制力提升）
func has_single_enhancer() -> bool:
	return relic_type == RelicType.SINGLE_ENHANCER

# 检查是否有记忆碎片（额外1次调整机会）
func has_memory_fragment() -> bool:
	return relic_type == RelicType.MEMORY_FRAGMENT

# 检查是否有炸弹预警器（AI炸弹提示）
func has_bomb_detector() -> bool:
	return relic_type == RelicType.BOMB_DETECTOR

# 检查是否有牌型固化器（选定牌型优先级提升）
func has_pattern_solidifier() -> bool:
	return relic_type == RelicType.PATTERN_SOLIDIFIER

# 花色进度条系统遗物效果检查

# 检查是否有人头增幅器（人头牌双倍进度）
func has_face_card_booster() -> bool:
	return relic_type == RelicType.FACE_CARD_BOOSTER

# 检查是否有方块催化剂（方块进度需求-1）
func has_diamond_catalyst() -> bool:
	return relic_type == RelicType.DIAMOND_CATALYST

# 检查是否有梅花催化剂（梅花进度需求-1）
func has_club_catalyst() -> bool:
	return relic_type == RelicType.CLUB_CATALYST

# 检查是否有红桃催化剂（红桃进度需求-1）
func has_heart_catalyst() -> bool:
	return relic_type == RelicType.HEART_CATALYST

# 检查是否有黑桃催化剂（黑桃进度需求-1）
func has_spade_catalyst() -> bool:
	return relic_type == RelicType.SPADE_CATALYST

# 检查是否有方块单牌清除（优先丢弃单张）
func has_diamond_single_purge() -> bool:
	return relic_type == RelicType.DIAMOND_SINGLE_PURGE

# 检查是否有方块对子清除（对子全丢）
func has_diamond_pair_purge() -> bool:
	return relic_type == RelicType.DIAMOND_PAIR_PURGE

# 检查是否有方块连锁清除（小于10再触发一次）
func has_diamond_low_chain() -> bool:
	return relic_type == RelicType.DIAMOND_LOW_CHAIN

# 检查是否有梅花冻结强化（多冻结一张）
func has_club_freeze_plus() -> bool:
	return relic_type == RelicType.CLUB_FREEZE_PLUS

# 检查是否有梅花冻结延长（多冻结一回合）
func has_club_freeze_extend() -> bool:
	return relic_type == RelicType.CLUB_FREEZE_EXTEND

# 检查是否有冻结可视化（被冻结牌变透明）
func has_freeze_visualizer() -> bool:
	return relic_type == RelicType.FREEZE_VISUALIZER

# 检查是否有完全冻结控制（全被冻结后可丢弃一张）
func has_full_freeze_control() -> bool:
	return relic_type == RelicType.FULL_FREEZE_CONTROL

