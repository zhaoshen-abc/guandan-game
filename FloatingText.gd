extends Label

# 浮动文字效果
# 用于显示能量获得、伤害数字等浮动提示

var float_speed: float = 50.0  # 向上浮动速度
var fade_speed: float = 1.5    # 淡出速度
var lifetime: float = 1.5      # 生命周期（秒）
var elapsed_time: float = 0.0

func _ready():
	# 设置初始透明度
	modulate.a = 1.0
	
	# 设置为顶层显示
	z_index = 100

func _process(delta: float):
	# 向上移动
	position.y -= float_speed * delta
	
	# 逐渐淡出
	elapsed_time += delta
	var alpha = 1.0 - (elapsed_time / lifetime)
	modulate.a = max(0.0, alpha)
	
	# 生命周期结束后销毁
	if elapsed_time >= lifetime:
		queue_free()

# 设置浮动文字
func setup(text_content: String, start_pos: Vector2, color: Color = Color.WHITE):
	text = text_content
	position = start_pos
	
	# 设置颜色
	add_theme_color_override("font_color", color)
	
	# 设置字体大小
	add_theme_font_size_override("font_size", 24)
	
	# 设置描边（让文字更清晰）
	add_theme_color_override("font_outline_color", Color.BLACK)
	add_theme_constant_override("outline_size", 2)

# 创建浮动文字的静态工厂方法
static func create(parent: Node, text_content: String, start_pos: Vector2, color: Color = Color.WHITE):
	var floating_text = Label.new()
	floating_text.set_script(preload("res://FloatingText.gd"))
	parent.add_child(floating_text)
	floating_text.setup(text_content, start_pos, color)
	return floating_text

# 预定义的能量浮动文字
static func create_energy_gain(parent: Node, energy_amount: int, start_pos: Vector2):
	var color = Color(0, 1, 0.5)  # 青绿色
	var text = "+%d 能量" % energy_amount
	return create(parent, text, start_pos, color)

# 预定义的技能释放文字
static func create_skill_used(parent: Node, skill_name: String, start_pos: Vector2):
	var color = Color(1, 0.8, 0)  # 金色
	var text = "✦ %s ✦" % skill_name
	return create(parent, text, start_pos, color)

