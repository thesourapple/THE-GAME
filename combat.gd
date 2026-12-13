extends RefCounted

const HP := 100
const HIT := 25
const SHOT := 40
const CLIP := 6
const START_RESERVE := 24
const LOAD_TIME := 0.65
const RESTART := Rect2(243,191,154,32)
var hp := HP
var reserve := START_RESERVE
var drops: Array[Dictionary] = []
var collected := 0
var notice := 0.0

static func blade_damage(remaining: int) -> int:
	return 30+roundi((HP-remaining)*0.5)

func drop(at: Vector2) -> void:
	drops.append({"pos":at, "age":0.0})

func tick(dt: float, hero: Vector2) -> void:
	notice-=dt
	if notice<=0:
		collected=0
	for i in range(drops.size()-1,-1,-1):
		var d := drops[i]
		d.age+=dt
		if d.age<0.22:
			continue
		var p: Vector2=d.pos
		if p.distance_to(hero)<=68:
			d.pos=p.move_toward(hero,245*dt)
			if d.pos.distance_to(hero)<10:
				reserve+=2
				collected+=2
				notice=0.68
				drops.remove_at(i)

func draw_loot(room) -> void:
	for d in drops:
		var p: Vector2=d.pos+Vector2(0,10-9*sin(PI*minf(1,d.age/0.28)))
		p=p.round()
		room.draw_rect(Rect2(p-Vector2(7,5),Vector2(14,11)),Color("#192429"))
		for i in 2:
			var corner := p+Vector2(-5+i*6,-3)
			room.draw_rect(Rect2(corner,Vector2(4,7)),Color("#edac4b"))
			room.draw_rect(Rect2(corner,Vector2(4,2)),Color("#fff7ad"))
		if d.age<0.22:
			room.draw_circle(p,10,Color("#ffed902b"))
	if notice>0:
		room.label(room.hero+Vector2(-9,-48+notice*18),"+%d"%collected,13,Color("#ffe488"))

func draw_hud(room) -> void:
	var gold := Color("#ffd688")
	var white := Color("#f5efdd")
	var muted := Color("#a0b8b4")
	room.draw_rect(Rect2(0,326,640,34),Color("#132224"))
	room.draw_rect(Rect2(0,326,640,1),Color("#45605b"))
	var shape := ["0110110","1111111","1111111","0111110","0011100","0001000"]
	for i in 4:
		var full := hp>i*HIT
		for y in shape.size():
			for x in 7:
				if shape[y][x]=="1":
					var tint := Color("#ee5661") if full else Color("#445558")
					if full and y<2:
						tint=Color("#ff9190")
					room.draw_rect(Rect2(11+i*18+x*2,337+y*2,2,2),tint)
	room.label(Vector2(99,341),"WASD  ходьба    ЛКМ  огонь    ПКМ  нож    R  зарядить    Пробел  кувырок",10,white)
	var mode := "Один зомби" if room.solo else "%d/%d   %s"%[room.stage+1,room.route.size(),room.encounter.layout.title]
	if room.route_number>0:
		mode+="  ·  #%d   F6 повтор   F7 новый   F2 режим"%room.route_number
	else:
		mode+="    ·    F2 сменить режим"
	room.label(Vector2(99,354),mode,10,muted)
	for i in CLIP:
		room.draw_rect(Rect2(487+i*9,337,6,12),gold if i<room.ammo else Color("#405352"))
	room.label(Vector2(549,347),"%d / %d"%[room.ammo,reserve],14,gold)
	if room.reload_time>0:
		room.draw_rect(Rect2(487,354,106*(1-room.reload_time/LOAD_TIME),2),gold)
	elif room.ammo+reserve==0:
		room.draw_rect(Rect2(91,344,382,15),Color("#132224"))
		room.label(Vector2(99,355),"Нет патронов. Добей зомби ножом, чтобы получить ещё два.",10,gold)
	if hp==0:
		room.draw_rect(Rect2(0,0,640,360),Color("#07141be0"))
		room.label(Vector2(252,153),"Вы погибли",24,white)
		room.label(Vector2(219,176),"Уклоняйся или сбивай замах ножом",11,muted)
		room.draw_rect(RESTART,gold)
		room.label(Vector2(257,212),"Ещё раз    [Enter]",14,Color("#162626"))

