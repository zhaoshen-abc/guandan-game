extends Control

# 存档选择UI
# 显示四个存档槽位，支持新建、继续和删除存档

signal save_selected(slot_id: int, is_new_game: bool)
signal back_pressed

@onready var back_button = $Panel/VBox/BackButton
@onready var confirm_dialog = $ConfirmDialog

var slot_panels: Array = []
var slot_details_labels: Array = []
var select_buttons: Array = []
var delete_buttons: Array = []

var pending_delete_slot: int = -1  # 待删除的存档槽位

func _ready():
	# 获取所有槽位节点
	for i in range(4):
		var slot = get_node("Panel/VBox/SaveSlotsContainer/Slot%d" % i)
		slot_panels.append(slot)
		
		var details_label = slot.get_node("HBox/SlotInfo/SlotDetails")
		slot_details_labels.append(details_label)
		
		var select_btn = slot.get_node("HBox/Buttons/SelectButton")
		select_buttons.append(select_btn)
		select_btn.pressed.connect(_on_slot_selected.bind(i))
		
		var delete_btn = slot.get_node("HBox/Buttons/DeleteButton")
		delete_buttons.append(delete_btn)
		delete_btn.pressed.connect(_on_delete_pressed.bind(i))
	
	# 连接返回按钮
	back_button.pressed.connect(_on_back_pressed)
	
	# 连接确认对话框
	confirm_dialog.confirmed.connect(_on_delete_confirmed)
	
	# 刷新显示
	refresh_slots()

func refresh_slots():
	"""刷新所有存档槽位的显示"""
	for i in range(4):
		refresh_slot(i)

func refresh_slot(slot_id: int):
	"""刷新单个存档槽位的显示"""
	if slot_id < 0 or slot_id >= 4:
		return
	
	var has_save = SaveSystem.has_save(slot_id)
	
	if has_save:
		# 有存档，显示存档信息
		var save_info = SaveSystem.get_save_info(slot_id)
		
		# 格式化存档详情
		var details_text = ""
		details_text += "武将: %s (LV.%d)\n" % [save_info.get("general_name", "未知"), save_info.get("general_level", 1)]
		details_text += "通关关卡: %d | 胜利: %d 场 | 金币: %d\n" % [
			save_info.get("stages_cleared", 0),
			save_info.get("total_games_won", 0),
			save_info.get("player_coins", 0)
		]
		details_text += "保存时间: %s" % format_save_time(save_info.get("save_time", ""))
		
		slot_details_labels[slot_id].text = details_text
		select_buttons[slot_id].text = "继续"
		delete_buttons[slot_id].disabled = false
	else:
		# 空槽位
		slot_details_labels[slot_id].text = "空存档"
		select_buttons[slot_id].text = "新建"
		delete_buttons[slot_id].disabled = true

func format_save_time(time_str: String) -> String:
	"""格式化保存时间为更友好的显示格式"""
	if time_str.is_empty():
		return "未知"
	
	# 时间格式: 2025-10-30T14:30:00
	# 转换为: 2025-10-30 14:30
	return time_str.replace("T", " ").substr(0, 16)

func _on_slot_selected(slot_id: int):
	"""选择存档槽位"""
	var is_new_game = not SaveSystem.has_save(slot_id)
	save_selected.emit(slot_id, is_new_game)

func _on_delete_pressed(slot_id: int):
	"""请求删除存档"""
	pending_delete_slot = slot_id
	confirm_dialog.popup_centered()

func _on_delete_confirmed():
	"""确认删除存档"""
	if pending_delete_slot >= 0:
		if SaveSystem.delete_save(pending_delete_slot):
			refresh_slot(pending_delete_slot)
		pending_delete_slot = -1

func _on_back_pressed():
	"""返回按钮点击"""
	back_pressed.emit()

