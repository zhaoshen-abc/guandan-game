extends Control
class_name CardButton

var card: Card
var is_selected: bool = false
var base_y: float = 0.0
var show_back: bool = false  # 是否显示牌背

signal card_clicked(card: Card)

const CARD_WIDTH = 80
const CARD_HEIGHT = 110

func _init(c: Card = null):
	if c != null:
		card = c
	custom_minimum_size = Vector2(CARD_WIDTH, CARD_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_STOP  # 确保能接收鼠标事件

func setup(c: Card) -> void:
	card = c
	update_display()

func update_display() -> void:
	if card == null:
		return
	
	custom_minimum_size = Vector2(CARD_WIDTH, CARD_HEIGHT)
	queue_redraw()

func _draw() -> void:
	if card == null:
		return
	
	# 如果显示牌背
	if show_back:
		draw_card_back()
		return
	
	# 绘制白色背景（扑克牌底）
	draw_rect(Rect2(0, 0, CARD_WIDTH, CARD_HEIGHT), Color.WHITE)
	
	# 绘制边框 - 如果被选中则用高亮颜色
	var border_color = Color(1.0, 0.8, 0.0) if is_selected else Color.BLACK  # 金黄色高亮
	var border_width = 4.0 if is_selected else 2.0
	draw_rect(Rect2(0, 0, CARD_WIDTH, CARD_HEIGHT), border_color, false, border_width)
	
	# 如果被选中，绘制半透明的黄色背景
	if is_selected:
		draw_rect(Rect2(2, 2, CARD_WIDTH - 4, CARD_HEIGHT - 4), Color(1.0, 1.0, 0.7, 0.3))
	
	# 获取花色颜色
	var suit_color = get_suit_color()
	
	# 绘制左上角的点数
	var rank_text = get_rank_text()
	draw_string(ThemeDB.fallback_font, Vector2(8, 20), rank_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, suit_color)
	
	# 绘制左上角的花色符号
	var suit_text = get_suit_symbol()
	draw_string(ThemeDB.fallback_font, Vector2(8, 40), suit_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, suit_color)
	
	# 绘制中间的大花色符号
	draw_string(ThemeDB.fallback_font, Vector2(CARD_WIDTH / 2.0 - 12, CARD_HEIGHT / 2.0 + 12), suit_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 36, suit_color)
	
	# 绘制牌灵指示器（右上角三角形）
	if card.has_spirit():
		draw_spirit_indicator()

# 绘制牌背
func draw_card_back() -> void:
	# 绘制深蓝色背景
	draw_rect(Rect2(0, 0, CARD_WIDTH, CARD_HEIGHT), Color(0.1, 0.2, 0.4))
	
	# 绘制边框
	draw_rect(Rect2(0, 0, CARD_WIDTH, CARD_HEIGHT), Color.BLACK, false, 2.0)
	
	# 绘制牌背图案（简单的斜纹）
	var stripe_color = Color(0.2, 0.3, 0.5)
	for i in range(0, int(CARD_WIDTH + CARD_HEIGHT), 10):
		draw_line(Vector2(i, 0), Vector2(0, i), stripe_color, 2.0)
		draw_line(Vector2(CARD_WIDTH, i), Vector2(i, CARD_HEIGHT), stripe_color, 2.0)
	
	# 绘制中心的牌背符号
	draw_string(ThemeDB.fallback_font, Vector2(CARD_WIDTH / 2.0 - 15, CARD_HEIGHT / 2.0 + 10), "🂠", HORIZONTAL_ALIGNMENT_CENTER, -1, 42, Color.WHITE)

func get_suit_color() -> Color:
	match card.suit:
		Card.Suit.WILD_X:
			return Color.ORANGE  # X花色用橙色
		Card.Suit.HEART:
			return Color.RED
		Card.Suit.DIAMOND:
			return Color(1.0, 0.4, 0.0)  # 橙红色
		Card.Suit.SPADE:
			return Color.BLACK
		Card.Suit.CLUB:
			return Color(0.0, 0.5, 0.0)  # 深绿色
		_:
			return Color.PURPLE  # 王

func get_suit_symbol() -> String:
	match card.suit:
		Card.Suit.WILD_X:
			return "X"
		Card.Suit.SPADE:
			return "♠"
		Card.Suit.HEART:
			return "♥"
		Card.Suit.CLUB:
			return "♣"
		Card.Suit.DIAMOND:
			return "♦"
		_:
			return ""

func get_rank_text() -> String:
	if card.rank == Card.Rank.SMALL_JOKER:
		return "小王"
	elif card.rank == Card.Rank.BIG_JOKER:
		return "大王"
	
	match card.rank:
		Card.Rank.WILD_X:
			return "X"
		Card.Rank.JACK:
			return "J"
		Card.Rank.QUEEN:
			return "Q"
		Card.Rank.KING:
			return "K"
		Card.Rank.ACE:
			return "A"
		_:
			return str(card.rank)

func set_selected(selected: bool) -> void:
	is_selected = selected
	queue_redraw()

func set_show_back(is_back: bool) -> void:
	show_back = is_back
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			card_clicked.emit(card)

# 绘制牌灵指示器（右上角三角形）
func draw_spirit_indicator() -> void:
	if card == null or not card.has_spirit():
		return
	
	# 三角形的位置和大小
	var triangle_size = 16.0
	var offset_x = CARD_WIDTH - triangle_size - 2
	var offset_y = 2
	
	# 三角形顶点
	var points = PackedVector2Array([
		Vector2(offset_x + triangle_size, offset_y),  # 右上角
		Vector2(offset_x, offset_y),                   # 左上角
		Vector2(offset_x + triangle_size, offset_y + triangle_size)  # 右下角
	])
	
	# 根据牌灵类型选择颜色
	var spirit_color = Color.RED  # 默认红色（数字牌灵）
	if card.spirit == Card.SpiritType.SUIT_SPIRIT:
		spirit_color = Color(0.2, 0.5, 1.0)  # 蓝色（花色牌灵）
	
	# 绘制填充三角形
	draw_colored_polygon(points, spirit_color)
	
	# 绘制三角形边框（更明显）
	for i in range(points.size()):
		var start = points[i]
		var end = points[(i + 1) % points.size()]
		draw_line(start, end, Color.BLACK, 1.0)

