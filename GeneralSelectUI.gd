extends Control

const GeneralArtManager = preload("res://GeneralArtManager.gd")

signal general_confirmed(general_type: General.GeneralType)

@onready var generals_container = $Panel/VBoxContainer/HBoxContainer/ScrollContainer/GeneralsContainer
@onready var general_name_label = $Panel/VBoxContainer/HBoxContainer/InfoPanel/GeneralNameLabel
@onready var general_desc_label = $Panel/VBoxContainer/HBoxContainer/InfoPanel/GeneralDescLabel
@onready var active_skill_label = $Panel/VBoxContainer/HBoxContainer/InfoPanel/ActiveSkillLabel
@onready var passive_skill_label = $Panel/VBoxContainer/HBoxContainer/InfoPanel/PassiveSkillLabel
@onready var general_portrait = $Panel/VBoxContainer/HBoxContainer/InfoPanel/GeneralPortrait
@onready var confirm_button = $Panel/VBoxContainer/ButtonContainer/ConfirmButton
@onready var back_button = $Panel/VBoxContainer/ButtonContainer/BackButton

var selected_general: General.GeneralType = General.GeneralType.LIU_BEI
var unlocked_generals: Array = []
var general_buttons: Array = []

func _ready():
	confirm_button.pressed.connect(_on_confirm_pressed)
	back_button.pressed.connect(_on_back_pressed)

# 初始化武将列表
func setup_generals(unlocked_list: Array):
	unlocked_generals = unlocked_list
	
	# 清空旧按钮
	for btn in general_buttons:
		btn.queue_free()
	general_buttons.clear()
	
	# 创建武将按钮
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
		var btn = Button.new()
		btn.text = General.get_general_name(general_type)
		btn.custom_minimum_size = Vector2(200, 60)
		btn.disabled = not unlocked_generals.has(general_type)
		
		if not btn.disabled:
			btn.pressed.connect(_on_general_selected.bind(general_type))
		
		generals_container.add_child(btn)
		general_buttons.append(btn)
	
	# 默认选择第一个解锁的武将
	if not unlocked_generals.is_empty():
		_on_general_selected(unlocked_generals[0])

# 武将被选中
func _on_general_selected(general_type: General.GeneralType):
	selected_general = general_type
	
	# 更新高亮
	for i in range(general_buttons.size()):
		if i < len(General.GeneralType.values()):
			var btn = general_buttons[i]
			if not btn.disabled:
				# 使用主题覆盖来高亮选中的按钮
				if General.GeneralType.values()[i] == general_type:
					btn.add_theme_color_override("font_color", Color(1, 1, 0))
				else:
					btn.remove_theme_color_override("font_color")
	
	# 更新信息面板
	update_general_info(general_type)

# 更新武将信息
func update_general_info(general_type: General.GeneralType):
	var general = General.new(general_type)
	
	general_name_label.text = general.general_name
	general_desc_label.text = general.get_description()
	
	# 显示主动技能和被动技能
	var skills = get_general_skills(general_type)
	active_skill_label.text = "【主动技能】\n" + skills["active"]
	passive_skill_label.text = "【被动技能】\n" + skills["passive"]
	
	# 加载并显示武将插画
	if general_portrait:
		var portrait_texture = GeneralArtManager.get_general_portrait(general_type)
		general_portrait.texture = portrait_texture

# 获取武将技能描述
func get_general_skills(general_type: General.GeneralType) -> Dictionary:
	match general_type:
		General.GeneralType.LIU_BEI:
			return {
				"active": "仁德补牌：每局可使用1次，从牌堆摸2张牌。若连贯则统一花色；若不连贯则调整1张",
				"passive": "首次过牌时自动触发仁德补牌"
			}
		General.GeneralType.GUAN_YU:
			return {
				"active": "青龙破阵：将1张单牌改为10/J/Q/K/A",
				"passive": "对方出顺子/钢板时，可用4张同点数牌组成炸弹压制"
			}
		General.GeneralType.ZHANG_FEI:
			return {
				"active": "咆哮速出：手牌≤5张时，将连贯单牌组成5张顺子",
				"passive": "无"
			}
		General.GeneralType.ZHUGE_LIANG:
			return {
				"active": "锦囊妙计：调整1张牌为顺子缺位数",
				"passive": "可查看牌堆顶3张牌"
			}
		General.GeneralType.CAO_CAO:
			return {
				"active": "唯才是举：选3张连贯数字牌，摸2张牌组成顺子",
				"passive": "自动检测顺子潜力牌并标记"
			}
		General.GeneralType.SUN_QUAN:
			return {
				"active": "江东稳固：顺子被压制时，调整1张牌反压制",
				"passive": "无"
			}
		General.GeneralType.LV_BU:
			return {
				"active": "无双乱舞：将5张顺子中1张改为同数，组成临时炸弹",
				"passive": "对方出同花顺时，3张相同数字视为临时炸弹压制"
			}
	
	return {"active": "无", "passive": "无"}

func _on_confirm_pressed():
	general_confirmed.emit(selected_general)

func _on_back_pressed():
	# 返回主菜单
	get_parent().show_menu()
	visible = false
