extends Node
class_name Stage

# 关卡类型枚举
enum StageType {
	NORMAL,    # 普通关
	ELITE,     # 精英关
	BOSS       # BOSS关
}

# 章节枚举
enum Chapter {
	YELLOW_TURBAN,  # 黄巾之乱
	GUANDU,         # 官渡之战
	CHIBI           # 赤壁之战
}

var stage_type: StageType
var chapter: Chapter
var stage_number: int  # 章节内的关卡序号
var ai_count: int      # AI数量
var ai_difficulty: int # AI难度（1-10）
var bomb_probability: float  # 炸弹生成概率
var turn_limit: int = 0      # 回合限制（0表示无限制）
var has_steel_plate: bool = false  # AI是否可以组钢板
var has_triple_pair: bool = false  # AI是否可以组三连对

# 奖励
var rewards: Dictionary = {}

func _init(type: StageType, chap: Chapter, num: int):
	stage_type = type
	chapter = chap
	stage_number = num
	setup_stage()

# 设置关卡参数
func setup_stage():
	match stage_type:
		StageType.NORMAL:
			setup_normal_stage()
		StageType.ELITE:
			setup_elite_stage()
		StageType.BOSS:
			setup_boss_stage()

# 设置普通关
func setup_normal_stage():
	ai_count = 1
	ai_difficulty = 3
	bomb_probability = 0.08  # 8%
	has_steel_plate = false
	has_triple_pair = false
	turn_limit = 0
	
	rewards = {
		"card_modification": 1,  # 1次单牌调整
		"experience": 10,
		"relic": Relic.Rarity.WHITE  # 每局固定获得1个遗物（普通品质）
	}

# 设置精英关
func setup_elite_stage():
	ai_count = 1
	ai_difficulty = 6
	bomb_probability = 0.15  # 15%
	has_steel_plate = true
	has_triple_pair = true
	turn_limit = 30  # 30轮限制
	
	rewards = {
		"card_modification": 1,  # 按照design2：每关1次调整
		"experience": 20,
		"relic": Relic.Rarity.WHITE  # 每局固定获得1个遗物
	}

# 设置BOSS关
func setup_boss_stage():
	ai_count = 1  # 1个BOSS
	ai_difficulty = 9
	bomb_probability = 0.20  # 20%
	has_steel_plate = true
	has_triple_pair = true
	turn_limit = 0
	
	rewards = {
		"card_modification": 1,  # 按照design2：每关1次调整
		"experience": 50,
		"relic": Relic.Rarity.WHITE,  # 每局固定获得1个遗物
		"chapter_unlock": true  # 章节解锁道具
	}

# 获取关卡名称
func get_stage_name() -> String:
	var chapter_name = ""
	match chapter:
		Chapter.YELLOW_TURBAN:
			chapter_name = "黄巾之乱"
		Chapter.GUANDU:
			chapter_name = "官渡之战"
		Chapter.CHIBI:
			chapter_name = "赤壁之战"
	
	var type_name = ""
	match stage_type:
		StageType.NORMAL:
			type_name = "普通关"
		StageType.ELITE:
			type_name = "精英关"
		StageType.BOSS:
			type_name = "BOSS关"
	
	return "%s - %s %d" % [chapter_name, type_name, stage_number]

# 获取关卡描述
func get_stage_description() -> String:
	var desc = "AI数量: %d\n" % ai_count
	desc += "AI难度: %d/10\n" % ai_difficulty
	desc += "炸弹概率: %.0f%%\n" % (bomb_probability * 100)
	
	if turn_limit > 0:
		desc += "回合限制: %d轮\n" % turn_limit
	
	if has_steel_plate:
		desc += "AI可使用钢板\n"
	
	if has_triple_pair:
		desc += "AI可使用三连对\n"
	
	return desc

# 获取奖励描述
func get_rewards_description() -> String:
	var desc = ""
	
	if rewards.has("card_modification"):
		desc += "卡组调整次数: %d\n" % rewards["card_modification"]
	
	if rewards.has("experience"):
		desc += "经验: %d\n" % rewards["experience"]
	
	if rewards.has("relic"):
		match rewards["relic"]:
			Relic.Rarity.WHITE:
				desc += "奖励: 随机遗物 x1\n"
			Relic.Rarity.BLUE:
				desc += "奖励: 蓝色遗物\n"
			Relic.Rarity.PURPLE:
				desc += "奖励: 紫色遗物\n"
			Relic.Rarity.GOLD:
				desc += "奖励: 金色遗物\n"
	
	if rewards.has("chapter_unlock") and rewards["chapter_unlock"]:
		desc += "解锁下一章节\n"
	
	return desc

