extends Control

signal general_confirmed(general_type: General.GeneralType)

@onready var generals_container = $GeneralsPanel/GeneralsHBox
@onready var general_name_label = $InfoPanel/InfoVBox/GeneralNameLabel
@onready var general_desc_label = $InfoPanel/InfoVBox/GeneralDescLabel
@onready var active_skill_label = $InfoPanel/InfoVBox/SkillsHBox/ActiveSkillVBox/ActiveSkillLabel
@onready var passive_skill_label = $InfoPanel/InfoVBox/SkillsHBox/PassiveSkillVBox/PassiveSkillLabel
@onready var main_portrait = $MainPortrait
@onready var portrait_background = $PortraitBackground
@onready var confirm_button = $ButtonPanel/ButtonContainer/ConfirmButton
@onready var back_button = $ButtonPanel/ButtonContainer/BackButton

var selected_general: General.GeneralType = General.GeneralType.LIU_BEI
var unlocked_generals: Array = []
var general_buttons: Array = []

# 动画相关
var shake_tween: Tween
var fade_tween: Tween

func _ready():
	confirm_button.pressed.connect(_on_confirm_pressed)
	back_button.pressed.connect(_on_back_pressed)

# 初始化武将列表
func setup_generals(unlocked_list: Array):
	unlocked_generals = unlocked_list
	
	# 清空旧按钮
	for btn_data in general_buttons:
		if typeof(btn_data) == TYPE_DICTIONARY and btn_data.has("button"):
			btn_data["button"].queue_free()
		elif btn_data is Button:
			btn_data.queue_free()
	general_buttons.clear()
	
	# 创建武将按钮（改为卡片式）
	var all_generals = [
		General.GeneralType.LIU_BEI,
		General.GeneralType.GUAN_YU,
		General.GeneralType.ZHANG_FEI,
		General.GeneralType.ZHUGE_LIANG,
		General.GeneralType.CAO_CAO,
		General.GeneralType.SUN_QUAN,
		General.GeneralType.LV_BU
	]
	
	for general_type in all_generals:
		# 创建一个容器来显示头像和名字
		var card = Button.new()
		card.custom_minimum_size = Vector2(120, 80)
		card.disabled = not unlocked_generals.has(general_type)
		
		# 设置按钮文字
		card.text = General.get_general_name(general_type)
		
		if not card.disabled:
			card.pressed.connect(_on_general_selected.bind(general_type))
		
		generals_container.add_child(card)
		general_buttons.append({"button": card, "type": general_type})
	
	# 默认选择第一个解锁的武将
	if not unlocked_generals.is_empty():
		_on_general_selected(unlocked_generals[0], false)  # 首次不播放动画

# 武将被选中
func _on_general_selected(general_type: General.GeneralType, play_animation: bool = true):
	selected_general = general_type
	
	# 更新高亮
	for btn_data in general_buttons:
		var btn = btn_data["button"]
		var type = btn_data["type"]
		if not btn.disabled:
			# 使用主题覆盖来高亮选中的按钮
			if type == general_type:
				btn.add_theme_color_override("font_color", Color(1, 1, 0))
				btn.modulate = Color(1.2, 1.2, 1.0)
			else:
				btn.remove_theme_color_override("font_color")
				btn.modulate = Color(1, 1, 1)
	
	# 更新信息面板
	update_general_info(general_type, play_animation)

# 更新武将信息
func update_general_info(general_type: General.GeneralType, play_animation: bool = true):
	var general = General.new(general_type)
	
	general_name_label.text = general.general_name
	general_desc_label.text = general.get_description()
	
	# 显示主动技能和被动技能
	var skills = get_general_skills(general_type)
	active_skill_label.text = skills["active"]
	passive_skill_label.text = skills["passive"]
	
	# 加载并显示武将插画
	var portrait_texture = GeneralArtManager.get_general_portrait(general_type)
	
	# 安全检查
	if not main_portrait or not portrait_background:
		push_warning("Portrait nodes not found, skipping portrait update")
		return
	
	if play_animation:
		# 播放切换动画
		play_switch_animation(portrait_texture)
	else:
		# 直接设置
		main_portrait.texture = portrait_texture
		portrait_background.texture = portrait_texture

# 获取武将技能描述
func get_general_skills(general_type: General.GeneralType) -> Dictionary:
	match general_type:
		General.GeneralType.LIU_BEI:
			return {
				"active": "仁德补牌：每局可使用1次，从牌堆摸2张牌。若连贯则统一花色；若不连贯则调整1张牌的点数",
				"passive": "补牌技能容错性高，适合新手"
			}
		General.GeneralType.GUAN_YU:
			return {
				"active": "青龙破阵：将1张单牌改为J（可增强顺子）",
				"passive": "对方出顺子/钢板时，可用4张同点数牌组成炸弹压制"
			}
		General.GeneralType.ZHANG_FEI:
			return {
				"active": "咆哮速出：手牌≤5张时，帮助凑成顺子（寻找连贯牌）",
				"passive": "无"
			}
		General.GeneralType.ZHUGE_LIANG:
			return {
				"active": "锦囊妙计：调整1张牌的点数（用于补全顺子）",
				"passive": "可查看牌堆顶3张牌"
			}
		General.GeneralType.CAO_CAO:
			return {
				"active": "唯才是举：选3张连贯牌后，额外摸2张牌（用于凑顺子）",
				"passive": "自动检测手牌中的顺子潜力"
			}
		General.GeneralType.SUN_QUAN:
			return {
				"active": "江东稳固：调整1张牌的点数（可凑顺子或反压制）",
				"passive": "无"
			}
		General.GeneralType.LV_BU:
			return {
				"active": "无双乱舞：调整5张顺子中1张牌的点数（增强战术灵活性）",
				"passive": "对方出同花顺时，3张相同数字视为临时炸弹压制"
			}
	
	return {"active": "无", "passive": "无"}

func _on_confirm_pressed():
	general_confirmed.emit(selected_general)

func _on_back_pressed():
	# 返回主菜单
	get_parent().show_menu()
	visible = false

# 播放切换武将的震动动画
func play_switch_animation(new_texture: Texture2D):
	# 安全检查
	if not main_portrait or not portrait_background:
		push_error("MainPortrait or PortraitBackground node not found!")
		return
	
	# 取消之前的动画
	if shake_tween:
		shake_tween.kill()
	if fade_tween:
		fade_tween.kill()
	
	# 淡出效果
	fade_tween = create_tween()
	fade_tween.set_parallel(true)
	fade_tween.tween_property(main_portrait, "modulate:a", 0.0, 0.15)
	
	# 等待淡出完成
	await fade_tween.finished
	
	# 更换纹理
	main_portrait.texture = new_texture
	portrait_background.texture = new_texture
	
	# 震动 + 淡入效果
	shake_tween = create_tween()
	shake_tween.set_parallel(true)
	
	# 淡入
	shake_tween.tween_property(main_portrait, "modulate:a", 1.0, 0.2)
	
	# 震动效果 - 旋转
	shake_tween.tween_property(main_portrait, "rotation", deg_to_rad(-3), 0.05)
	shake_tween.chain().tween_property(main_portrait, "rotation", deg_to_rad(3), 0.05)
	shake_tween.chain().tween_property(main_portrait, "rotation", deg_to_rad(-2), 0.05)
	shake_tween.chain().tween_property(main_portrait, "rotation", deg_to_rad(2), 0.05)
	shake_tween.chain().tween_property(main_portrait, "rotation", deg_to_rad(0), 0.05)
	
	# 缩放效果
	main_portrait.scale = Vector2(0.9, 0.9)
	shake_tween.tween_property(main_portrait, "scale", Vector2(1.05, 1.05), 0.2).set_ease(Tween.EASE_OUT)
	shake_tween.chain().tween_property(main_portrait, "scale", Vector2(1.0, 1.0), 0.15).set_ease(Tween.EASE_IN_OUT)
