extends Control

signal continue_pressed
signal reward_claimed(reward_type: String, reward_data)

@onready var reward_title = $Panel/VBoxContainer/RewardTitle
@onready var reward_description = $Panel/VBoxContainer/RewardDescription
@onready var rewards_container = $Panel/VBoxContainer/RewardsContainer
@onready var continue_button = $Panel/VBoxContainer/ContinueButton

var current_stage: Stage = null
var claimed_rewards: Dictionary = {}  # 记录已领取的奖励

func _ready():
	continue_button.pressed.connect(_on_continue_pressed)

# 显示奖励
func show_rewards(stage: Stage):
	visible = true
	current_stage = stage
	claimed_rewards.clear()
	
	# 设置标题
	reward_title.text = "关卡完成！"
	
	# 显示关卡名称
	reward_description.text = "通过 " + stage.get_stage_name()
	
	# 章节解锁提示
	if stage.rewards.has("chapter_unlock") and stage.rewards["chapter_unlock"]:
		reward_description.text += "\n🎉 解锁新章节！"
	
	# 清空之前的奖励按钮
	for child in rewards_container.get_children():
		child.queue_free()
	
	# 创建奖励按钮
	create_reward_buttons(stage.rewards, stage.stage_type)
	
	# 隐藏继续按钮，等所有奖励领取后显示
	continue_button.visible = false

# 创建奖励按钮
func create_reward_buttons(rewards: Dictionary, stage_type: Stage.StageType):
	# 卡组调整次数
	if rewards.has("card_modification"):
		var mod_count = rewards["card_modification"]
		var mod_type_text = ""
		match stage_type:
			Stage.StageType.NORMAL:
				mod_type_text = "单牌调整"
			Stage.StageType.ELITE:
				mod_type_text = "组合调整"
			Stage.StageType.BOSS:
				mod_type_text = "顺子强化调整"
		
		var btn = create_reward_button(
			"✦ 获得 %d 次 %s" % [mod_count, mod_type_text],
			Color(0.5, 1, 0.5, 1),
			"card_modification",
			{"count": mod_count, "type": stage_type}
		)
		rewards_container.add_child(btn)
	
	# 遗物奖励
	if rewards.has("relic"):
		var relic_text = ""
		var relic_color = Color.WHITE
		match rewards["relic"]:
			Relic.Rarity.BLUE:
				relic_text = "蓝色遗物"
				relic_color = Color(0.5, 0.8, 1, 1)
			Relic.Rarity.PURPLE:
				relic_text = "紫色遗物"
				relic_color = Color(0.8, 0.5, 1, 1)
			Relic.Rarity.GOLD:
				relic_text = "金色遗物"
				relic_color = Color(1, 0.84, 0, 1)
		
		var btn = create_reward_button(
			"✦ 获得 " + relic_text,
			relic_color,
			"relic",
			rewards["relic"]
		)
		rewards_container.add_child(btn)
	
	# 经验
	if rewards.has("experience"):
		var btn = create_reward_button(
			"✦ 获得 %d 经验值" % rewards["experience"],
			Color(1, 1, 0.5, 1),
			"experience",
			rewards["experience"]
		)
		rewards_container.add_child(btn)

# 创建单个奖励按钮
func create_reward_button(text: String, color: Color, reward_type: String, reward_data) -> Button:
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 50)
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", color)
	
	# 连接按钮点击事件
	btn.pressed.connect(_on_reward_button_pressed.bind(btn, reward_type, reward_data))
	
	return btn

# 奖励按钮被点击
func _on_reward_button_pressed(button: Button, reward_type: String, reward_data):
	# 标记为已领取
	claimed_rewards[reward_type] = reward_data
	
	# 改变按钮外观
	button.disabled = true
	button.text = button.text.replace("✦ 获得", "✓ 已获得")
	button.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
	
	# 发送信号通知奖励已领取
	reward_claimed.emit(reward_type, reward_data)
	
	# 检查是否所有奖励都已领取
	check_all_rewards_claimed()

# 检查是否所有奖励都已领取
func check_all_rewards_claimed():
	if not current_stage:
		return
	
	var total_rewards = 0
	var rewards = current_stage.rewards
	
	if rewards.has("card_modification"):
		total_rewards += 1
	if rewards.has("relic"):
		total_rewards += 1
	if rewards.has("experience"):
		total_rewards += 1
	
	# 如果所有奖励都已领取，显示继续按钮
	if claimed_rewards.size() >= total_rewards:
		continue_button.visible = true

# 检查是否还有未领取的奖励
func has_unclaimed_rewards() -> bool:
	if not current_stage:
		return false
	
	var total_rewards = 0
	var rewards = current_stage.rewards
	
	if rewards.has("card_modification"):
		total_rewards += 1
	if rewards.has("relic"):
		total_rewards += 1
	if rewards.has("experience"):
		total_rewards += 1
	
	return claimed_rewards.size() < total_rewards

func _on_continue_pressed():
	visible = false
	continue_pressed.emit()

