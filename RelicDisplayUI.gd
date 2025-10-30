extends Control

# 遗物显示UI - 6个槽位显示玩家持有的遗物

@onready var relic_slots_container = $HBoxContainer
@onready var tooltip_panel = $TooltipPanel
@onready var tooltip_name = $TooltipPanel/VBoxContainer/NameLabel
@onready var tooltip_description = $TooltipPanel/VBoxContainer/DescriptionLabel
@onready var tooltip_rarity = $TooltipPanel/VBoxContainer/RarityLabel

const MAX_RELICS = 6
var relic_slots: Array[Control] = []
var current_relics: Array[Relic] = []
var current_tooltip_index: int = -1  # 当前显示tooltip的遗物索引
var game_manager: Node = null  # GameManager引用

signal relic_sell_requested(relic: Relic)

func _ready():
	# 创建6个遗物槽位
	for i in range(MAX_RELICS):
		var slot = create_relic_slot(i)
		relic_slots_container.add_child(slot)
		relic_slots.append(slot)
	
	# 初始化tooltip为隐藏
	tooltip_panel.visible = false
	
	# 设置tooltip为顶层显示，避免被其他UI遮挡
	tooltip_panel.top_level = true

# 创建单个遗物槽位
func create_relic_slot(index: int) -> Control:
	var slot = Panel.new()
	slot.custom_minimum_size = Vector2(80, 80)
	slot.name = "RelicSlot" + str(index)
	
	# 添加背景和图标容器
	var vbox = VBoxContainer.new()
	vbox.name = "VBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	slot.add_child(vbox)
	
	# 遗物图标/名称
	var label = Label.new()
	label.name = "RelicLabel"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text = "空"
	label.add_theme_font_size_override("font_size", 12)
	vbox.add_child(label)
	
	# 鼠标事件
	slot.mouse_entered.connect(_on_slot_mouse_entered.bind(index))
	slot.mouse_exited.connect(_on_slot_mouse_exited)
	slot.gui_input.connect(_on_slot_gui_input.bind(index))
	
	return slot

# 更新遗物显示
func update_relics(relics: Array[Relic]):
	current_relics = relics
	
	# 更新所有槽位
	for i in range(MAX_RELICS):
		var slot = relic_slots[i]
		var label = slot.get_node("VBox/RelicLabel") as Label
		
		if i < relics.size():
			var relic = relics[i]
			label.text = relic.relic_name
			
			# 根据品质设置颜色
			var color = Relic.get_rarity_color(relic.rarity)
			label.add_theme_color_override("font_color", color)
			
			# 设置槽位背景颜色
			var style = StyleBoxFlat.new()
			style.bg_color = Color(color.r * 0.3, color.g * 0.3, color.b * 0.3, 0.5)
			style.border_width_left = 2
			style.border_width_right = 2
			style.border_width_top = 2
			style.border_width_bottom = 2
			style.border_color = color
			slot.add_theme_stylebox_override("panel", style)
		else:
			label.text = "空"
			label.remove_theme_color_override("font_color")
			
			# 恢复默认样式
			var style = StyleBoxFlat.new()
			style.bg_color = Color(0.2, 0.2, 0.2, 0.5)
			style.border_width_left = 1
			style.border_width_right = 1
			style.border_width_top = 1
			style.border_width_bottom = 1
			style.border_color = Color(0.5, 0.5, 0.5)
			slot.add_theme_stylebox_override("panel", style)

# 鼠标进入槽位
func _on_slot_mouse_entered(index: int):
	if index >= current_relics.size():
		return
	
	current_tooltip_index = index
	var relic = current_relics[index]
	
	# 显示tooltip
	tooltip_name.text = relic.relic_name
	
	# 添加售价信息到描述
	var sell_price = Relic.get_sell_price(relic.rarity)
	tooltip_description.text = relic.description + "\n\n[右键点击卖出，获得 " + str(sell_price) + " 金币]"
	
	# 显示品质
	var rarity_text = ""
	match relic.rarity:
		Relic.Rarity.WHITE:
			rarity_text = "品质：普通"
		Relic.Rarity.BLUE:
			rarity_text = "品质：稀有"
		Relic.Rarity.PURPLE:
			rarity_text = "品质：史诗"
		Relic.Rarity.GOLD:
			rarity_text = "品质：传说"
	
	if tooltip_rarity:
		tooltip_rarity.text = rarity_text
		tooltip_rarity.add_theme_color_override("font_color", Relic.get_rarity_color(relic.rarity))
	
	# 设置tooltip标题颜色
	var color = Relic.get_rarity_color(relic.rarity)
	tooltip_name.add_theme_color_override("font_color", color)
	
	# 定位tooltip
	update_tooltip_position()
	tooltip_panel.visible = true

# 鼠标离开槽位
func _on_slot_mouse_exited():
	current_tooltip_index = -1
	tooltip_panel.visible = false

# 更新tooltip位置（避免超出屏幕）
func update_tooltip_position():
	var mouse_pos = get_viewport().get_mouse_position()
	var viewport_size = get_viewport_rect().size
	var tooltip_size = tooltip_panel.size
	
	# 默认在鼠标右下方
	var new_pos = mouse_pos + Vector2(15, 15)
	
	# 检查是否超出右边界
	if new_pos.x + tooltip_size.x > viewport_size.x:
		new_pos.x = mouse_pos.x - tooltip_size.x - 15
	
	# 检查是否超出下边界
	if new_pos.y + tooltip_size.y > viewport_size.y:
		new_pos.y = mouse_pos.y - tooltip_size.y - 15
	
	# 确保不会超出左边界和上边界
	new_pos.x = max(10, new_pos.x)
	new_pos.y = max(10, new_pos.y)
	
	tooltip_panel.position = new_pos

# 每帧更新tooltip位置（实时跟随鼠标）
func _process(_delta: float):
	if tooltip_panel.visible and current_tooltip_index >= 0:
		update_tooltip_position()

# 添加遗物
func add_relic(relic: Relic):
	if current_relics.size() < MAX_RELICS:
		current_relics.append(relic)
		update_relics(current_relics)

# 清空所有遗物
func clear_relics():
	current_relics.clear()
	update_relics(current_relics)

# 处理槽位点击事件（右键卖出）
func _on_slot_gui_input(event: InputEvent, index: int):
	if index >= current_relics.size():
		return
	
	# 检测右键点击
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			var relic = current_relics[index]
			
			# 如果有 GameManager 引用，直接卖出
			if game_manager:
				var sell_price = Relic.get_sell_price(relic.rarity)
				if game_manager.sell_relic(relic):
					# 卖出成功，更新显示
					update_relics(game_manager.player_relics)
					print("[遗物UI] 卖出遗物: ", relic.relic_name, " 获得金币: ", sell_price)
			else:
				# 否则发出信号
				relic_sell_requested.emit(relic)
