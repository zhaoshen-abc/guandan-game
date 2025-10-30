extends Node

# 存档系统（Autoload单例）
# 管理四个存档槽位的保存、加载和删除

const MAX_SAVE_SLOTS = 4
const SAVE_FILE_PREFIX = "user://save_slot_"
const SAVE_FILE_EXTENSION = ".save"

# 存档数据结构
class SaveData:
	var slot_id: int = 0
	var save_time: String = ""  # 保存时间
	var play_time: float = 0.0  # 游玩时间（秒）
	
	# 武将信息
	var current_general_type: int = -1  # General.GeneralType
	var general_level: int = 1
	var general_experience: int = 0
	
	# 进度信息
	var current_chapter: int = 0  # Stage.Chapter
	var stages_cleared: int = 0
	var total_games_won: int = 0
	
	# 卡组配置
	var player_deck_config: Dictionary = {}
	
	# 遗物系统
	var player_relics: Array = []  # 存储遗物类型（int）
	
	# 金币系统
	var player_coins: int = 0
	
	# 解锁的武将
	var unlocked_generals: Array = []  # 存储武将类型（int）
	
	# 统计数据
	var total_straights_played: int = 0
	var straight_suppressed_count: int = 0
	
	func to_dict() -> Dictionary:
		return {
			"slot_id": slot_id,
			"save_time": save_time,
			"play_time": play_time,
			"current_general_type": current_general_type,
			"general_level": general_level,
			"general_experience": general_experience,
			"current_chapter": current_chapter,
			"stages_cleared": stages_cleared,
			"total_games_won": total_games_won,
			"player_deck_config": player_deck_config,
			"player_relics": player_relics,
			"player_coins": player_coins,
			"unlocked_generals": unlocked_generals,
			"total_straights_played": total_straights_played,
			"straight_suppressed_count": straight_suppressed_count
		}
	
	static func from_dict(data: Dictionary) -> SaveData:
		var save = SaveData.new()
		save.slot_id = data.get("slot_id", 0)
		save.save_time = data.get("save_time", "")
		save.play_time = data.get("play_time", 0.0)
		save.current_general_type = data.get("current_general_type", -1)
		save.general_level = data.get("general_level", 1)
		save.general_experience = data.get("general_experience", 0)
		save.current_chapter = data.get("current_chapter", 0)
		save.stages_cleared = data.get("stages_cleared", 0)
		save.total_games_won = data.get("total_games_won", 0)
		save.player_deck_config = data.get("player_deck_config", {})
		save.player_relics = data.get("player_relics", [])
		save.player_coins = data.get("player_coins", 0)
		save.unlocked_generals = data.get("unlocked_generals", [])
		save.total_straights_played = data.get("total_straights_played", 0)
		save.straight_suppressed_count = data.get("straight_suppressed_count", 0)
		return save

# 保存游戏到指定槽位
static func save_game(slot_id: int, game_manager) -> bool:
	if slot_id < 0 or slot_id >= MAX_SAVE_SLOTS:
		push_error("Invalid save slot: %d" % slot_id)
		return false
	
	var save_data = SaveData.new()
	save_data.slot_id = slot_id
	save_data.save_time = Time.get_datetime_string_from_system()
	save_data.play_time = 0.0  # TODO: 添加游玩时间追踪
	
	# 保存武将信息
	if game_manager.current_general:
		save_data.current_general_type = game_manager.current_general.general_type
		save_data.general_level = game_manager.current_general.level
		save_data.general_experience = game_manager.current_general.experience
	
	# 保存进度信息
	save_data.current_chapter = game_manager.current_chapter
	save_data.stages_cleared = game_manager.stages_cleared
	save_data.total_games_won = game_manager.total_games_won
	
	# 保存卡组配置
	save_data.player_deck_config = game_manager.player_deck_config.duplicate(true)
	
	# 保存遗物（只保存类型）
	for relic in game_manager.player_relics:
		save_data.player_relics.append(relic.relic_type)
	
	# 保存金币
	save_data.player_coins = game_manager.player_coins
	
	# 保存解锁的武将
	save_data.unlocked_generals = game_manager.unlocked_generals.duplicate()
	
	# 保存统计数据
	save_data.total_straights_played = game_manager.total_straights_played
	save_data.straight_suppressed_count = game_manager.straight_suppressed_count
	
	# 写入文件
	var file_path = get_save_file_path(slot_id)
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	if not file:
		push_error("Failed to open save file: %s" % file_path)
		return false
	
	file.store_var(save_data.to_dict())
	file.close()
	
	print("[存档系统] 保存成功：槽位 %d" % slot_id)
	return true

# 从指定槽位加载游戏
static func load_game(slot_id: int, game_manager) -> bool:
	if slot_id < 0 or slot_id >= MAX_SAVE_SLOTS:
		push_error("Invalid save slot: %d" % slot_id)
		return false
	
	var file_path = get_save_file_path(slot_id)
	if not FileAccess.file_exists(file_path):
		push_warning("Save file does not exist: %s" % file_path)
		return false
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	if not file:
		push_error("Failed to open save file: %s" % file_path)
		return false
	
	var data = file.get_var()
	file.close()
	
	if not data is Dictionary:
		push_error("Invalid save file format")
		return false
	
	var save_data = SaveData.from_dict(data)
	
	# 恢复武将信息
	if save_data.current_general_type >= 0:
		game_manager.current_general = General.new(save_data.current_general_type as General.GeneralType)
		game_manager.current_general.level = save_data.general_level
		game_manager.current_general.experience = save_data.general_experience
	
	# 恢复进度信息
	game_manager.current_chapter = save_data.current_chapter as Stage.Chapter
	game_manager.stages_cleared = save_data.stages_cleared
	game_manager.total_games_won = save_data.total_games_won
	
	# 恢复卡组配置
	game_manager.player_deck_config = save_data.player_deck_config.duplicate(true)
	
	# 恢复遗物
	game_manager.player_relics.clear()
	for relic_type in save_data.player_relics:
		var relic = Relic.new(relic_type as Relic.RelicType)
		game_manager.player_relics.append(relic)
	
	# 恢复金币
	game_manager.player_coins = save_data.player_coins
	
	# 恢复解锁的武将
	game_manager.unlocked_generals = save_data.unlocked_generals.duplicate()
	
	# 恢复统计数据
	game_manager.total_straights_played = save_data.total_straights_played
	game_manager.straight_suppressed_count = save_data.straight_suppressed_count
	
	# 重新加载关卡管理器进度
	if game_manager.stage_manager:
		game_manager.stage_manager.load_progress()
	
	print("[存档系统] 加载成功：槽位 %d" % slot_id)
	return true

# 删除指定槽位的存档
static func delete_save(slot_id: int) -> bool:
	if slot_id < 0 or slot_id >= MAX_SAVE_SLOTS:
		push_error("Invalid save slot: %d" % slot_id)
		return false
	
	var file_path = get_save_file_path(slot_id)
	if not FileAccess.file_exists(file_path):
		return true  # 文件不存在，视为删除成功
	
	var dir = DirAccess.open("user://")
	if not dir:
		push_error("Failed to open user directory")
		return false
	
	var error = dir.remove(file_path)
	if error != OK:
		push_error("Failed to delete save file: %s" % file_path)
		return false
	
	print("[存档系统] 删除成功：槽位 %d" % slot_id)
	return true

# 检查指定槽位是否有存档
static func has_save(slot_id: int) -> bool:
	if slot_id < 0 or slot_id >= MAX_SAVE_SLOTS:
		return false
	
	return FileAccess.file_exists(get_save_file_path(slot_id))

# 获取存档信息（用于UI显示）
static func get_save_info(slot_id: int) -> Dictionary:
	if slot_id < 0 or slot_id >= MAX_SAVE_SLOTS:
		return {}
	
	var file_path = get_save_file_path(slot_id)
	if not FileAccess.file_exists(file_path):
		return {}
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	if not file:
		return {}
	
	var data = file.get_var()
	file.close()
	
	if not data is Dictionary:
		return {}
	
	var save_data = SaveData.from_dict(data)
	
	# 返回用于UI显示的基本信息
	return {
		"slot_id": save_data.slot_id,
		"save_time": save_data.save_time,
		"play_time": save_data.play_time,
		"general_name": General.get_general_name(save_data.current_general_type as General.GeneralType) if save_data.current_general_type >= 0 else "未选择",
		"general_level": save_data.general_level,
		"stages_cleared": save_data.stages_cleared,
		"total_games_won": save_data.total_games_won,
		"player_coins": save_data.player_coins
	}

# 获取存档文件路径
static func get_save_file_path(slot_id: int) -> String:
	return SAVE_FILE_PREFIX + str(slot_id) + SAVE_FILE_EXTENSION

# 创建新游戏（重置GameManager状态）
static func new_game(game_manager) -> void:
	# 重置武将
	game_manager.current_general = null
	
	# 重置进度
	game_manager.current_chapter = Stage.Chapter.YELLOW_TURBAN
	game_manager.stages_cleared = 0
	game_manager.total_games_won = 0
	
	# 重置卡组配置（不加载保存的配置，使用纯默认配置）
	game_manager.initialize_default_deck_config(false)
	
	# 清空遗物
	game_manager.player_relics.clear()
	
	# 重置金币
	game_manager.player_coins = 0
	
	# 重置解锁的武将（初始解锁所有武将）
	game_manager.unlocked_generals.clear()
	game_manager.unlocked_generals.append_array([
		General.GeneralType.LIU_BEI,
		General.GeneralType.GUAN_YU,
		General.GeneralType.ZHANG_FEI,
		General.GeneralType.ZHUGE_LIANG,
		General.GeneralType.CAO_CAO,
		General.GeneralType.SUN_QUAN,
		General.GeneralType.LV_BU
	])
	
	# 重置统计数据
	game_manager.total_straights_played = 0
	game_manager.straight_suppressed_count = 0
	
	# 重置关卡进度
	if game_manager.stage_manager:
		game_manager.stage_manager.reset_progress()
	
	print("[存档系统] 新游戏已创建")

