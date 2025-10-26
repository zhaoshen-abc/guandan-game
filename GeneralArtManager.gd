extends Node
class_name GeneralArtManager

# 武将插画资源管理器
# 负责加载和管理武将的美术资源

const GENERALS_PATH = "res://resources/generals/"
const BACKGROUNDS_PATH = "res://resources/backgrounds/"

# 武将插画文件名映射
const GENERAL_PORTRAITS = {
	General.GeneralType.LIU_BEI: "liu_bei.png",
	General.GeneralType.GUAN_YU: "guan_yu.png",
	General.GeneralType.ZHANG_FEI: "zhang_fei.png",
	General.GeneralType.ZHUGE_LIANG: "zhuge_liang.png",
	General.GeneralType.CAO_CAO: "cao_cao.png",
	General.GeneralType.SUN_QUAN: "sun_quan.png",
	General.GeneralType.LV_BU: "lv_bu.png"
}

# 背景图文件名
const BACKGROUND_FILES = [
	"game_background.png",
	"game_background.jpg"
]

# 缓存加载的纹理
var cached_textures: Dictionary = {}

# 静态缓存
static var _static_cache: Dictionary = {}

# 获取武将插画纹理
static func get_general_portrait(general_type: General.GeneralType) -> Texture2D:
	var manager = GeneralArtManager.new()
	manager.cached_textures = _static_cache
	var texture = manager._load_portrait(general_type)
	_static_cache = manager.cached_textures
	return texture

# 内部加载函数
func _load_portrait(general_type: General.GeneralType) -> Texture2D:
	# 检查缓存
	if cached_textures.has(general_type):
		return cached_textures[general_type]
	
	# 获取文件路径
	var filename = GENERAL_PORTRAITS.get(general_type, "")
	if filename.is_empty():
		return _get_fallback_texture(general_type)
	
	var full_path = GENERALS_PATH + filename
	
	# 尝试加载纹理
	if ResourceLoader.exists(full_path):
		var texture = load(full_path) as Texture2D
		if texture:
			cached_textures[general_type] = texture
			return texture
	
	# 如果加载失败，返回占位图
	return _get_fallback_texture(general_type)

# 创建占位图纹理（当没有找到美术资源时使用）
func _get_fallback_texture(general_type: General.GeneralType) -> Texture2D:
	# 创建一个简单的渐变色图像作为占位符
	var image = Image.create(512, 512, false, Image.FORMAT_RGBA8)
	
	# 根据武将类型使用不同的颜色
	var color = _get_general_color(general_type)
	
	# 填充渐变色
	for y in range(512):
		for x in range(512):
			var brightness = 1.0 - (y / 512.0) * 0.3  # 从上到下渐变
			var pixel_color = Color(
				color.r * brightness,
				color.g * brightness,
				color.b * brightness,
				1.0
			)
			image.set_pixel(x, y, pixel_color)
	
	# 转换为纹理
	var texture = ImageTexture.create_from_image(image)
	cached_textures[general_type] = texture
	return texture

# 获取武将对应的主题颜色
func _get_general_color(general_type: General.GeneralType) -> Color:
	match general_type:
		General.GeneralType.LIU_BEI:
			return Color(0.4, 0.6, 0.9)  # 蓝色（仁德）
		General.GeneralType.GUAN_YU:
			return Color(0.8, 0.2, 0.2)  # 红色（忠义）
		General.GeneralType.ZHANG_FEI:
			return Color(0.2, 0.2, 0.2)  # 黑色（勇猛）
		General.GeneralType.ZHUGE_LIANG:
			return Color(0.9, 0.9, 0.9)  # 白色（智慧）
		General.GeneralType.CAO_CAO:
			return Color(0.5, 0.2, 0.6)  # 紫色（奸雄）
		General.GeneralType.SUN_QUAN:
			return Color(0.2, 0.6, 0.6)  # 青色（江东）
		General.GeneralType.LV_BU:
			return Color(0.8, 0.1, 0.1)  # 深红色（无双）
	
	return Color(0.5, 0.5, 0.5)  # 默认灰色

# 预加载所有武将插画
func preload_all_portraits():
	for general_type in General.GeneralType.values():
		_load_portrait(general_type)

# 清除缓存
func clear_cache():
	cached_textures.clear()

# 检查武将插画是否存在
static func portrait_exists(general_type: General.GeneralType) -> bool:
	var filename = GENERAL_PORTRAITS.get(general_type, "")
	if filename.is_empty():
		return false
	
	var full_path = GENERALS_PATH + filename
	return ResourceLoader.exists(full_path)

# 获取所有缺失的武将插画列表
static func get_missing_portraits() -> Array:
	var missing = []
	for general_type in General.GeneralType.values():
		if not portrait_exists(general_type):
			missing.append(General.get_general_name(general_type))
	return missing

# ============ 背景图管理 ============

# 静态背景图缓存
static var _background_cache: Texture2D = null

# 获取游戏背景图
static func get_background_image() -> Texture2D:
	# 检查缓存
	if _background_cache:
		return _background_cache
	
	# 尝试加载背景图
	for filename in BACKGROUND_FILES:
		var full_path = BACKGROUNDS_PATH + filename
		if ResourceLoader.exists(full_path):
			var texture = load(full_path) as Texture2D
			if texture:
				_background_cache = texture
				return texture
	
	# 如果没有找到，返回默认背景
	return _create_default_background()

# 创建默认背景（桌面纹理效果）
static func _create_default_background() -> Texture2D:
	var image = Image.create(1920, 1080, false, Image.FORMAT_RGBA8)
	
	# 创建深绿色棋盘格背景（模拟扑克桌）
	var color1 = Color(0.12, 0.35, 0.12)  # 深绿色
	var color2 = Color(0.15, 0.40, 0.15)  # 稍亮的绿色
	
	var tile_size = 64
	
	for y in range(1080):
		for x in range(1920):
			var tile_x = int(x / float(tile_size))
			var tile_y = int(y / float(tile_size))
			var is_even = (tile_x + tile_y) % 2 == 0
			
			var color = color1 if is_even else color2
			
			# 添加一些噪点效果
			var noise = randf() * 0.02 - 0.01
			color = Color(
				color.r + noise,
				color.g + noise,
				color.b + noise,
				1.0
			)
			
			image.set_pixel(x, y, color)
	
	# 添加中心高光效果
	for y in range(1080):
		for x in range(1920):
			var center_x = 1920 / 2.0
			var center_y = 1080 / 2.0
			var dist = Vector2(x - center_x, y - center_y).length()
			var max_dist = Vector2(center_x, center_y).length()
			var brightness = 1.0 - (dist / max_dist) * 0.3
			
			var pixel = image.get_pixel(x, y)
			pixel = Color(
				pixel.r * brightness,
				pixel.g * brightness,
				pixel.b * brightness,
				1.0
			)
			image.set_pixel(x, y, pixel)
	
	var texture = ImageTexture.create_from_image(image)
	_background_cache = texture
	return texture

# 检查背景图是否存在
static func background_exists() -> bool:
	for filename in BACKGROUND_FILES:
		var full_path = BACKGROUNDS_PATH + filename
		if ResourceLoader.exists(full_path):
			return true
	return false

# 清除背景缓存
static func clear_background_cache():
	_background_cache = null

