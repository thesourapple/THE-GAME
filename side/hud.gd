extends Control

const Stage := preload("res://side/stage.gd")
const Combat := preload("res://combat.gd")
const WARM := Color("#ffce81")
const LIGHT := Color("#eceede")
const DARK := Color("#091619d9")
@onready var road: Stage = $"../Frame/Pixels/Road"
var cursor_visible := false

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT and is_node_ready() and not road.busy():
		road.pause = true

func _process(_dt: float) -> void:
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		road.cursor = event.position/5.0
		road.using_mouse = true
		cursor_visible = true
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT: road.fire(road.target())
			MOUSE_BUTTON_RIGHT: road.slash(road.target())
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_SPACE:
				var right := Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
				var left := Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
				road.dodge(int(right)-int(left))
			KEY_R: road.load_clip()
			KEY_E: road.interact()
			KEY_F2: road.reset(true)
			KEY_F3: road.toggle_survivor()
			KEY_ESCAPE:
				if road.hero.hp>0 and not road.finished and road.crossing<=0:
					road.pause = not road.pause
			KEY_ENTER, KEY_KP_ENTER:
				if road.finished or not road.hero.hp:
					road.reset(road.inside and not road.finished)

func caption(at: Vector2, message: String, size_px: int, color := LIGHT, centered := true) -> void:
	var font := ThemeDB.fallback_font
	if centered:
		at.x -= roundf(font.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x/2.0)
	draw_string(font,at+Vector2(2,2),message,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,DARK)
	draw_string(font,at,message,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,color)

func hint() -> String:
	if road.pause or (Input.is_key_pressed(KEY_TAB) and not road.busy()):
		return "ЛКМ   Огонь        ПКМ   Нож        R   Перезарядка        E   Действие        F2   В узел связи        F3   Внешность героя"
	if road.busy():
		return ""
	if road.inside:
		if road.at_panel():
			return "E    Подать питание на ворота"
		if road.hall.powered:
			return "К выходу   →"
		if road.cleared():
			return "Щиток рядом с воротами   →" if road.hero.position.x < road.Hall.PANEL else "←   Щиток у ворот"
		if not road.hall.raised and road.hero.position.x>265:
			return "Под створкой     Ctrl / S   Пригнуться        Пробел   Перекат"
		if road.age<3:
			return "07    /    Узел связи"
	elif road.door>0:
		return "К воротам   →"
	if not road.walked and not road.fired:
		return "A / D   Шаг        Shift   Спринт        Ctrl   Присед        Пробел   Перекат"
	if not road.fired and not road.cut_once:
		return "ЛКМ    Выстрел                     ПКМ    Удар ножом"
	if road.ammo==0 and road.combat.reserve==0:
		return "Добей противника ножом, чтобы получить патроны"
	if road.age<9:
		return "ПКМ    Нож                 R    Перезарядка                 Tab    Управление"
	return ""

func _draw() -> void:
	if road.crossing>0:
		draw_rect(Rect2(0,0,1920,1080),Color(0.02,0.06,0.07,1-road.crossing/0.30))
		return
	if road.inside and road.age<0.25:
		draw_rect(Rect2(0,0,1920,1080),Color(0.02,0.06,0.07,1-road.age/0.25))
	if road.protection>0.57:
		draw_rect(Rect2(0,0,1920,1080),Color(0.8,0.18,0.08,(road.protection-0.57)*0.70))
	if road.busy():
		var title := "Пауза" if road.pause else ("Пост пройден" if road.finished else "Вы погибли")
		var line := "Esc    Продолжить" if road.pause else ("Enter    С начала" if road.finished else "Enter    Повторить комнату")
		if not road.pause and not road.finished and road.hero.death<0.63:
			return
		draw_rect(Rect2(0,0,1920,1080),Color("#071217a6"))
		caption(Vector2(960,460),"ПОСТ СВЯЗИ   /   07",23,WARM)
		caption(Vector2(960,550),title,61)
		caption(Vector2(960,624),line,27,WARM)
	else:
		draw_rect(Rect2(51,47,44,14),LIGHT)
		draw_rect(Rect2(66,32,14,44),LIGHT)
		for i in 4:
			draw_rect(Rect2(114+i*48,42,42,24),DARK)
			if road.hero.hp>i*Combat.HIT:
				draw_rect(Rect2(118+i*48,46,34,16),Color("#e78263"))
				draw_rect(Rect2(118+i*48,46,34,4),Color("#ffbd84"))
		for i in Combat.CLIP:
			var x := 1649+i*23
			var color := WARM if road.ammo>i else DARK
			draw_rect(Rect2(x,41,14,24),color)
			draw_rect(Rect2(x+3,37,8,4),color)
			draw_rect(Rect2(x,68,14,4),color)
		caption(Vector2(1801,66),"/  %02d"%road.combat.reserve,29,LIGHT,false)
		if road.reload_time>0:
			draw_rect(Rect2(1649,81,134*(1-road.reload_time/Combat.LOAD_TIME),4),WARM)
		if road.combat.notice>0:
			caption(Vector2(1812,105),"+%d"%road.combat.collected,21,WARM,false)
		if cursor_visible:
			var p := road.cursor*5
			for dir in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
				draw_line(p+dir*8,p+dir*20,DARK,7)
				draw_line(p+dir*9,p+dir*18,LIGHT,3)
			draw_circle(p,2.5,WARM)
	var text := hint()
	if road.pause or Input.is_key_pressed(KEY_TAB):
		caption(Vector2(960,979),"A / D   Шаг        Shift   Спринт        Ctrl или S   Присед        Пробел   Перекат",26,WARM)
	if not text.is_empty():
		caption(Vector2(960,1020),text,26)
