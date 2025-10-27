extends Control

signal continue_pressed

@onready var reward_title = $Panel/VBoxContainer/RewardTitle
@onready var reward_description = $Panel/VBoxContainer/RewardDescription
@onready var modification_label = $Panel/VBoxContainer/ModificationLabel
@onready var relic_label = $Panel/VBoxContainer/RelicLabel
@onready var exp_label = $Panel/VBoxContainer/ExpLabel
@onready var continue_button = $Panel/VBoxContainer/ContinueButton

func _ready():
	continue_button.pressed.connect(_on_continue_pressed)

# 显示奖励
func show_rewards(stage: Stage):
	visible = true
	
	# 设置标题
	reward_title.text = "关卡完成！"
	
	# 显示关卡名称
	reward_description.text = "通过 " + stage.get_stage_name()
	
	# 显示奖励
	var rewards = stage.rewards
	
	# 卡组调整次数
	if rewards.has("card_modification"):
		var mod_count = rewards["card_modification"]
		var mod_type_text = ""
		match stage.stage_type:
			Stage.StageType.NORMAL:
				mod_type_text = "单牌调整"
			Stage.StageType.ELITE:
				mod_type_text = "组合调整"
			Stage.StageType.BOSS:
				mod_type_text = "顺子强化调整"
		modification_label.text = "✦ 获得 %d 次 %s" % [mod_count, mod_type_text]
		modification_label.visible = true
	else:
		modification_label.visible = false
	
	# 遗物奖励
	if rewards.has("relic"):
		var relic_text = ""
		match rewards["relic"]:
			Relic.Rarity.BLUE:
				relic_text = "蓝色遗物"
			Relic.Rarity.PURPLE:
				relic_text = "紫色遗物"
			Relic.Rarity.GOLD:
				relic_text = "金色遗物"
		relic_label.text = "✦ 获得 " + relic_text
		relic_label.visible = true
	else:
		relic_label.visible = false
	
	# 经验
	if rewards.has("experience"):
		exp_label.text = "✦ 获得 %d 经验值" % rewards["experience"]
		exp_label.visible = true
	else:
		exp_label.visible = false
	
	# 章节解锁
	if rewards.has("chapter_unlock") and rewards["chapter_unlock"]:
		reward_description.text += "\n🎉 解锁新章节！"

func _on_continue_pressed():
	visible = false
	continue_pressed.emit()

