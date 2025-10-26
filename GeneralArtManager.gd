extends Node
class_name GeneralArtManager

# 武将插画资源管理器
# 负责加载和管理武将的美术资源

const GENERALS_PATH = "res://resources/generals/"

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

