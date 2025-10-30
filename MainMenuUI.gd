extends Control

# 主菜单UI
# 提供新游戏、继续游戏和退出游戏选项

signal new_game_pressed
signal continue_game_pressed
signal quit_pressed

@onready var new_game_button = $CenterContainer/VBox/ButtonsContainer/NewGameButton
@onready var continue_button = $CenterContainer/VBox/ButtonsContainer/ContinueButton
@onready var quit_button = $CenterContainer/VBox/ButtonsContainer/QuitButton

func _ready():
	# 连接按钮信号
	new_game_button.pressed.connect(_on_new_game_pressed)
	continue_button.pressed.connect(_on_continue_game_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
	# 检查是否有存档，如果没有则禁用"继续游戏"按钮
	update_continue_button()

func update_continue_button():
	"""更新继续游戏按钮的可用状态"""
	var has_any_save = false
	for i in range(4):
		if SaveSystem.has_save(i):
			has_any_save = true
			break
	
	continue_button.disabled = not has_any_save
	
	if not has_any_save:
		continue_button.tooltip_text = "暂无存档"
	else:
		continue_button.tooltip_text = ""

func _on_new_game_pressed():
	new_game_pressed.emit()

func _on_continue_game_pressed():
	continue_game_pressed.emit()

func _on_quit_pressed():
	quit_pressed.emit()

