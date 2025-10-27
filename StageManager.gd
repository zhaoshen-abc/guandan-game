extends Node
class_name StageManager

# 章节配置
const CHAPTER_CONFIGS = {
	Stage.Chapter.YELLOW_TURBAN: {
		"name": "黄巾之乱",
		"stages": [
			{"type": Stage.StageType.NORMAL, "number": 1},
			{"type": Stage.StageType.NORMAL, "number": 2},
			{"type": Stage.StageType.NORMAL, "number": 3},
			{"type": Stage.StageType.ELITE, "number": 4},
			{"type": Stage.StageType.NORMAL, "number": 5},
			{"type": Stage.StageType.NORMAL, "number": 6},
			{"type": Stage.StageType.BOSS, "number": 7}
		]
	},
	Stage.Chapter.GUANDU: {
		"name": "官渡之战",
		"stages": [
			{"type": Stage.StageType.NORMAL, "number": 1},
			{"type": Stage.StageType.NORMAL, "number": 2},
			{"type": Stage.StageType.ELITE, "number": 3},
			{"type": Stage.StageType.NORMAL, "number": 4},
			{"type": Stage.StageType.NORMAL, "number": 5},
			{"type": Stage.StageType.ELITE, "number": 6},
			{"type": Stage.StageType.BOSS, "number": 7}
		]
	},
	Stage.Chapter.CHIBI: {
		"name": "赤壁之战",
		"stages": [
			{"type": Stage.StageType.NORMAL, "number": 1},
			{"type": Stage.StageType.ELITE, "number": 2},
			{"type": Stage.StageType.NORMAL, "number": 3},
			{"type": Stage.StageType.NORMAL, "number": 4},
			{"type": Stage.StageType.ELITE, "number": 5},
			{"type": Stage.StageType.NORMAL, "number": 6},
			{"type": Stage.StageType.BOSS, "number": 7}
		]
	}
}

# 关卡进度数据
var stage_progress: Dictionary = {
	Stage.Chapter.YELLOW_TURBAN: {
		"unlocked": true,
		"cleared_stages": 0,  # 已通关的关卡数
		"completed": false
	},
	Stage.Chapter.GUANDU: {
		"unlocked": false,
		"cleared_stages": 0,
		"completed": false
	},
	Stage.Chapter.CHIBI: {
		"unlocked": false,
		"cleared_stages": 0,
		"completed": false
	}
}

# 获取章节名称
func get_chapter_name(chapter: Stage.Chapter) -> String:
	if CHAPTER_CONFIGS.has(chapter):
		return CHAPTER_CONFIGS[chapter]["name"]
	return "未知章节"

# 获取章节的所有关卡
func get_chapter_stages(chapter: Stage.Chapter) -> Array[Stage]:
	var stages: Array[Stage] = []
	if not CHAPTER_CONFIGS.has(chapter):
		return stages
	
	var stage_configs = CHAPTER_CONFIGS[chapter]["stages"]
	for config in stage_configs:
		var stage = Stage.new(config["type"], chapter, config["number"])
		stages.append(stage)
	
	return stages

# 获取关卡总数
func get_total_stages_in_chapter(chapter: Stage.Chapter) -> int:
	if not CHAPTER_CONFIGS.has(chapter):
		return 0
	return CHAPTER_CONFIGS[chapter]["stages"].size()

# 检查章节是否解锁
func is_chapter_unlocked(chapter: Stage.Chapter) -> bool:
	return stage_progress[chapter]["unlocked"]

# 检查关卡是否解锁（线性解锁）
func is_stage_unlocked(chapter: Stage.Chapter, stage_number: int) -> bool:
	if not is_chapter_unlocked(chapter):
		return false
	
	var cleared_stages = stage_progress[chapter]["cleared_stages"]
	# 只有前一关通过了，才能解锁下一关
	return stage_number <= cleared_stages + 1

# 标记关卡完成
func mark_stage_completed(chapter: Stage.Chapter, stage_number: int) -> void:
	var cleared = stage_progress[chapter]["cleared_stages"]
	if stage_number > cleared:
		stage_progress[chapter]["cleared_stages"] = stage_number
	
	# 检查是否通关整个章节
	var total_stages = get_total_stages_in_chapter(chapter)
	if stage_number >= total_stages:
		stage_progress[chapter]["completed"] = true
		unlock_next_chapter(chapter)

# 解锁下一个章节
func unlock_next_chapter(current_chapter: Stage.Chapter) -> void:
	match current_chapter:
		Stage.Chapter.YELLOW_TURBAN:
			stage_progress[Stage.Chapter.GUANDU]["unlocked"] = true
		Stage.Chapter.GUANDU:
			stage_progress[Stage.Chapter.CHIBI]["unlocked"] = true
		Stage.Chapter.CHIBI:
			# 已经是最后一个章节
			pass

# 获取章节进度（已通关/总关卡数）
func get_chapter_progress(chapter: Stage.Chapter) -> Dictionary:
	return {
		"cleared": stage_progress[chapter]["cleared_stages"],
		"total": get_total_stages_in_chapter(chapter),
		"completed": stage_progress[chapter]["completed"]
	}

# 重置进度（用于测试或重置游戏）
func reset_progress() -> void:
	stage_progress = {
		Stage.Chapter.YELLOW_TURBAN: {
			"unlocked": true,
			"cleared_stages": 0,
			"completed": false
		},
		Stage.Chapter.GUANDU: {
			"unlocked": false,
			"cleared_stages": 0,
			"completed": false
		},
		Stage.Chapter.CHIBI: {
			"unlocked": false,
			"cleared_stages": 0,
			"completed": false
		}
	}

# 保存进度到文件
func save_progress() -> void:
	var save_data = {
		"stage_progress": stage_progress
	}
	
	var save_file = FileAccess.open("user://stage_progress.save", FileAccess.WRITE)
	if save_file:
		save_file.store_var(save_data)
		save_file.close()

# 从文件加载进度
func load_progress() -> void:
	if not FileAccess.file_exists("user://stage_progress.save"):
		return
	
	var save_file = FileAccess.open("user://stage_progress.save", FileAccess.READ)
	if save_file:
		var save_data = save_file.get_var()
		if save_data.has("stage_progress"):
			stage_progress = save_data["stage_progress"]
		save_file.close()

