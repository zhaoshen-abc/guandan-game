extends Control

# 遗物显示UI - 6个槽位显示玩家持有的遗物

@onready var relic_slots_container = $HBoxContainer
@onready var tooltip_panel = $TooltipPanel
@onready var tooltip_name = $TooltipPanel/VBoxContainer/NameLabel
@onready var tooltip_description = $TooltipPanel/VBoxContainer/DescriptionLabel

const MAX_RELICS = 6
var relic_slots: Array[Control] = []
var current_relics: Array[Relic] = []

func _ready():
	# 创建6个遗物槽位
	for i in range(MAX_RELICS):
		var slot = create_relic_slot(i)
		relic_slots_container.add_child(slot)
		relic_slots.append(slot)
	
	# 初始化tooltip为隐藏
	tooltip_panel.visible = false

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
	
	var relic = current_relics[index]
	
	# 显示tooltip
	tooltip_name.text = relic.relic_name
	tooltip_description.text = relic.description
	
	# 设置tooltip颜色
	var color = Relic.get_rarity_color(relic.rarity)
	tooltip_name.add_theme_color_override("font_color", color)
	
	# 定位tooltip（在鼠标位置附近）
	var mouse_pos = get_viewport().get_mouse_position()
	tooltip_panel.position = mouse_pos + Vector2(10, 10)
	tooltip_panel.visible = true

# 鼠标离开槽位
func _on_slot_mouse_exited():
	tooltip_panel.visible = false

# 添加遗物
func add_relic(relic: Relic):
	if current_relics.size() < MAX_RELICS:
		current_relics.append(relic)
		update_relics(current_relics)

# 清空所有遗物
func clear_relics():
	current_relics.clear()
	update_relics(current_relics)

