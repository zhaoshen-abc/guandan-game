extends Node
class_name RandomEvent

# 事件类型枚举
enum EventType {
	SUPPLY,    # 补给事件
	BATTLE,    # 战斗事件
	CHOICE     # 抉择事件
}

var event_type: EventType
var event_name: String
var event_description: String
var options: Array[Dictionary] = []

func _init(type: EventType):
	event_type = type
	setup_event()

# 设置事件
func setup_event():
	match event_type:
		EventType.SUPPLY:
			setup_supply_event()
		EventType.BATTLE:
			setup_battle_event()
		EventType.CHOICE:
			setup_choice_event()

# 补给事件（偶遇粮草队）
func setup_supply_event():
	event_name = "偶遇粮草队"
	event_description = "你在路上遇到了一支运送粮草的队伍..."
	
	options = [
		{
			"text": "帮助运输",
			"reward": {
				"card_modifications": 2,  # 获得2次卡组调整机会
			},
			"penalty": {
				"ai_buff": "extra_pair"  # 下局AI手牌多1组对子
			}
		},
		{
			"text": "直接获取",
			"reward": {
				"relic": Relic.Rarity.WHITE,  # 获得1个白色遗物
			},
			"penalty": {
				"deck_reduction": 5  # 自身补充牌堆减少5张
			}
		}
	]

# 战斗事件（遭遇斥候）
func setup_battle_event():
	event_name = "遭遇斥候"
	event_description = "敌军斥候发现了你！准备战斗！"
	
	options = [
		{
			"text": "迎战",
			"battle": {
				"ai_difficulty": 7,  # 高难度AI
				"ai_has_bomb": true,  # AI有1个4张炸弹
			},
			"reward": {
				"relic": Relic.Rarity.BLUE,  # 胜利获得蓝色遗物
			},
			"penalty": {
				"lose_relic": Relic.Rarity.WHITE  # 失败失去白色遗物
			}
		},
		{
			"text": "逃跑",
			"reward": {},
			"penalty": {}
		}
	]

# 抉择事件（救赵云/保粮草）
func setup_choice_event():
	event_name = "危急时刻"
	event_description = "赵云被困，但你的粮草也危在旦夕！你该如何抉择？"
	
	options = [
		{
			"text": "救赵云",
			"reward": {
				"skill_boost": true,  # 临时提升武将顺子技能效果1次
			},
			"penalty": {}
		},
		{
			"text": "保粮草",
			"reward": {
				"fixed_cards": [2, 3, 4],  # 获得固定连贯牌（2、3、4）
			},
			"penalty": {}
		}
	]

# 应用事件选项
func apply_option(option_index: int, game_state: Dictionary) -> Dictionary:
	if option_index < 0 or option_index >= options.size():
		return {}
	
	var option = options[option_index]
	var result = {
		"rewards": option.get("reward", {}),
		"penalties": option.get("penalty", {}),
		"battle": option.get("battle", null)
	}
	
	# 处理奖励
	if option.has("reward"):
		var reward = option["reward"]
		
		# 卡组调整次数
		if reward.has("card_modifications"):
			game_state["card_modifications"] = game_state.get("card_modifications", 0) + reward["card_modifications"]
		
		# 遗物
		if reward.has("relic"):
			if not game_state.has("pending_relic"):
				game_state["pending_relic"] = []
			game_state["pending_relic"].append(reward["relic"])
		
		# 技能提升
		if reward.has("skill_boost"):
			game_state["skill_boost"] = true
		
		# 固定牌
		if reward.has("fixed_cards"):
			game_state["fixed_cards_to_add"] = reward["fixed_cards"]
	
	# 处理惩罚
	if option.has("penalty"):
		var penalty = option["penalty"]
		
		# AI增强
		if penalty.has("ai_buff"):
			game_state["ai_buff"] = penalty["ai_buff"]
		
		# 牌堆减少
		if penalty.has("deck_reduction"):
			game_state["deck_reduction"] = penalty["deck_reduction"]
		
		# 失去遗物
		if penalty.has("lose_relic"):
			game_state["lose_relic"] = penalty["lose_relic"]
	
	return result

# 获取随机事件
static func get_random_event() -> RandomEvent:
	var event_types = [EventType.SUPPLY, EventType.BATTLE, EventType.CHOICE]
	var random_type = event_types[randi() % event_types.size()]
	return RandomEvent.new(random_type)

