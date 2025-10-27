extends Control

signal stage_selected(stage: Stage)
signal back_to_menu
signal deck_preview_requested

@onready var chapter_tabs = $VBoxContainer/ChapterTabs
@onready var stage_grid = $VBoxContainer/ScrollContainer/StageGrid
@onready var chapter_title = $VBoxContainer/ChapterTitle
@onready var chapter_progress_label = $VBoxContainer/ChapterProgressLabel
@onready var back_button = $BackButton
@onready var deck_preview_button = $DeckPreviewButton

var stage_manager: StageManager
var current_chapter: Stage.Chapter = Stage.Chapter.YELLOW_TURBAN
var stage_buttons: Array = []

func _ready():
	back_button.pressed.connect(_on_back_button_pressed)
	deck_preview_button.pressed.connect(_on_deck_preview_button_pressed)

func setup(manager: StageManager):
	stage_manager = manager
	setup_chapter_tabs()
	show_chapter(Stage.Chapter.YELLOW_TURBAN)

# 设置章节标签
func setup_chapter_tabs():
	# 清除现有标签
	for child in chapter_tabs.get_children():
		child.queue_free()
	
	# 为每个章节创建按钮
	for chapter in [Stage.Chapter.YELLOW_TURBAN, Stage.Chapter.GUANDU, Stage.Chapter.CHIBI]:
		var btn = Button.new()
		btn.text = stage_manager.get_chapter_name(chapter)
		btn.custom_minimum_size = Vector2(150, 50)
		
		# 检查是否解锁
		if not stage_manager.is_chapter_unlocked(chapter):
			btn.disabled = true
			btn.text += "\n(未解锁)"
		
		btn.pressed.connect(_on_chapter_selected.bind(chapter))
		chapter_tabs.add_child(btn)

# 显示指定章节的关卡
func show_chapter(chapter: Stage.Chapter):
	current_chapter = chapter
	
	# 更新标题
	chapter_title.text = stage_manager.get_chapter_name(chapter)
	
	# 更新进度
	var progress = stage_manager.get_chapter_progress(chapter)
	chapter_progress_label.text = "进度: %d/%d" % [progress["cleared"], progress["total"]]
	if progress["completed"]:
		chapter_progress_label.text += " ✓已通关"
	
	# 清除现有关卡按钮
	for btn in stage_buttons:
		btn.queue_free()
	stage_buttons.clear()
	
	# 创建关卡按钮
	var stages = stage_manager.get_chapter_stages(chapter)
	for stage in stages:
		var stage_btn = create_stage_button(stage)
		stage_grid.add_child(stage_btn)
		stage_buttons.append(stage_btn)

# 创建单个关卡按钮
func create_stage_button(stage: Stage) -> Panel:
	var panel = Panel.new()
	panel.custom_minimum_size = Vector2(200, 150)
	
	var vbox = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 5)
	panel.add_child(vbox)
	
	# 关卡名称
	var name_label = Label.new()
	name_label.text = stage.get_stage_name()
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 18)
	vbox.add_child(name_label)
	
	# 关卡类型图标/颜色
	var type_label = Label.new()
	match stage.stage_type:
		Stage.StageType.NORMAL:
			type_label.text = "⚪ 普通"
			type_label.add_theme_color_override("font_color", Color.WHITE)
		Stage.StageType.ELITE:
			type_label.text = "🔵 精英"
			type_label.add_theme_color_override("font_color", Color.CYAN)
		Stage.StageType.BOSS:
			type_label.text = "🔴 BOSS"
			type_label.add_theme_color_override("font_color", Color.RED)
	type_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(type_label)
	
	# 分隔线
	var separator = HSeparator.new()
	vbox.add_child(separator)
	
	# 难度信息
	var diff_label = Label.new()
	diff_label.text = "难度: %d/10" % stage.ai_difficulty
	diff_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	diff_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(diff_label)
	
	# 奖励信息
	var reward_label = Label.new()
	var reward_text = "奖励: "
	if stage.rewards.has("card_modification"):
		reward_text += "调整x%d " % stage.rewards["card_modification"]
	if stage.rewards.has("relic"):
		match stage.rewards["relic"]:
			Relic.Rarity.BLUE:
				reward_text += "蓝色遗物"
			Relic.Rarity.PURPLE:
				reward_text += "紫色遗物"
	reward_label.text = reward_text
	reward_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reward_label.add_theme_font_size_override("font_size", 12)
	reward_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(reward_label)
	
	# 挑战按钮
	var challenge_btn = Button.new()
	var is_unlocked = stage_manager.is_stage_unlocked(stage.chapter, stage.stage_number)
	var is_cleared = stage.stage_number <= stage_manager.stage_progress[stage.chapter]["cleared_stages"]
	
	if is_cleared:
		challenge_btn.text = "✓ 重新挑战"
		panel.modulate = Color(0.7, 1.0, 0.7)  # 绿色表示已完成
	elif is_unlocked:
		challenge_btn.text = "开始挑战"
	else:
		challenge_btn.text = "🔒 未解锁"
		challenge_btn.disabled = true
		panel.modulate = Color(0.5, 0.5, 0.5)  # 灰色表示未解锁
	
	challenge_btn.pressed.connect(_on_stage_selected.bind(stage))
	vbox.add_child(challenge_btn)
	
	return panel

# 章节选择
func _on_chapter_selected(chapter: Stage.Chapter):
	if stage_manager.is_chapter_unlocked(chapter):
		show_chapter(chapter)

# 关卡选择
func _on_stage_selected(stage: Stage):
	stage_selected.emit(stage)

# 返回按钮
func _on_back_button_pressed():
	back_to_menu.emit()

# 卡组预览按钮
func _on_deck_preview_button_pressed():
	deck_preview_requested.emit()

