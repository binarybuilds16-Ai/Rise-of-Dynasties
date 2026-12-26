extends Control
const Match=preload("res://scripts/match.gd")
const DARK=Color("10272af8")
const INK=Color("091b1ef5")
const GOLD=Color("efc47b")
const LIGHT=Color("fff4df")
const MUTED=Color("b3cbc4")
const EDGE=Color("977d52")
var game
var buttons={}
var map_rect=Rect2()
var font=ThemeDB.fallback_font

func label(p,text,sz=20,col=LIGHT,width=-1):
	draw_string(font,p,str(text),HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,sz,col)

func plate(rect,fill=DARK,border=EDGE):
	var style=StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=border
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.shadow_color=Color(0,0,0,.28)
	style.shadow_size=4
	style.shadow_offset=Vector2(0,3)
	draw_style_box(style,rect)

func btn(key,title,x,y,w,accent=false,sub=""):
	var r=Rect2(x,y,w,68)
	buttons[key]=r
	var fill=Color("dcb275") if accent else Color("224247")
	if game.button==key and not game.fingers.is_empty():
		fill=fill.lightened(.22)
	plate(r,fill,GOLD if accent else Color("547170"))
	label(Vector2(x,y+(30 if sub else 42)),title,21,INK if accent else LIGHT,w)
	if sub:
		label(Vector2(x,y+53),sub,15,INK if accent else MUTED,w)

func hit(p):
	for key in buttons:
		if buttons[key].has_point(p):
			return key
	return ""

func gem(p,kind):
	match kind:
		0:
			draw_circle(p,12,Color("da6745"))
			draw_line(p+Vector2(0,-10),p+Vector2(8,-17),Color("a8c877"),5)
			draw_circle(p+Vector2(-4,-4),3,Color("ffa764"))
		1:
			for shift in [Vector2(3,-5),Vector2(-3,5)]:
				draw_line(p+shift+Vector2(-9,6),p+shift+Vector2(9,-6),Color("b37641"),10)
				draw_circle(p+shift+Vector2(-9,6),5,Color("ffc582"))
		2:
			draw_colored_polygon([p+Vector2(-14,7),p+Vector2(-6,-10),p+Vector2(8,-12),p+Vector2(15,8),p+Vector2(3,13)],Color("a7b4b7"))
			draw_colored_polygon([p+Vector2(-14,7),p+Vector2(-6,-10),p+Vector2(8,-12),p],Color("dfe0d4"))
		3:
			draw_circle(p,13,Color("d48325"))
			draw_circle(p,10,Color("ffd46b"))
			draw_arc(p,6,0,TAU,20,Color("b77825"),2,true)
		4:
			draw_circle(p-Vector2(0,7),7,MUTED)
			draw_arc(p+Vector2(0,12),9,PI,TAU,16,MUTED,7,true)

func markers():
	var sim=game.sim
	for e in sim.entities.values():
		var p=game.screen(e.pos)
		if e.id in game.selected:
			draw_set_transform(p,0,Vector2(1,.76))
			draw_arc(Vector2.ZERO,(e.radius+1)*size.y/game.camera.size,0,TAU,48,GOLD,3,true)
			draw_set_transform(Vector2.ZERO)
		if e.side<0:
			var point=game.screen(e.pos,4.7 if e.kind=="Wood" else 2.55)
			draw_circle(point,20,INK)
			draw_arc(point,20,0,TAU,32,EDGE,2,true)
			gem(point,Match.GOODS.find(e.kind))
		elif e.hp<Match.HP[e.kind] or e.timer or e.kind=="Keep":
			var point=game.screen(e.pos,7.9 if e.kind=="Keep" else (5.5 if e.radius else 2.45))
			var tint=Color("58d7d3") if e.side==0 else Color("ff7954")
			draw_rect(Rect2(point-Vector2(32,4),Vector2(64,8)),INK)
			draw_rect(Rect2(point-Vector2(30,2),Vector2(60*e.hp/Match.HP[e.kind],4)),tint)
			if e.timer:
				label(point+Vector2(-40,-10),"%ds"%ceil(e.timer/10.0),18,LIGHT,80)
	if game.build and game.site!=null:
		var poly=PackedVector2Array()
		for v in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1),Vector2(-1,-1)]:
			poly.append(game.screen(game.site+v*(Match.RADIUS[game.build]+.5)))
		var color=Color("ff573f") if sim.placement(game.build,game.site) else Color("4bedd0")
		draw_colored_polygon(poly,Color(color,.4))
		draw_polyline(poly,color,3)

func minimap():
	var p=Vector2(24,size.y-268)
	map_rect=Rect2(p,Vector2(142,142))
	plate(map_rect.grow(5))
	draw_rect(map_rect,Color("495e40"))
	for i in 128:
		draw_line(p+Vector2(Match.river(i),i)*1.11,p+Vector2(Match.river(i+1),i+1)*1.11,Color("588e9c"),6)
	for e in game.sim.entities.values():
		if e.side>=0:
			draw_circle(p+e.pos*1.11,5 if e.radius else 2,Color("69ede2") if e.side==0 else Color("ff7152"))
	var outline=PackedVector2Array()
	for corner in [Vector2.ZERO, Vector2(size.x,0),size,Vector2(0,size.y),Vector2.ZERO]:
		outline.append(p+game.terrain(corner)*1.11)
	draw_polyline(outline,LIGHT,1.5)

func panel():
	var sim=game.sim
	var y=size.y-94
	plate(Rect2(15,y-12,size.x-30,92))
	btn("Home","Keep",28,y,102)
	btn("Workers","Workers",139,y,124)
	btn("Army","Army",272,y,104)
	var x=size.x-417
	var e=sim.entities.get(game.selected[0]) if game.selected else null
	var title="Select a unit"
	var detail="Drag to pan   •   Pinch or scroll to zoom"
	if e:
		title=e.kind if game.selected.size()==1 else "%d units selected"%game.selected.size()
		detail="%d / %d HP" % [e.hp,Match.HP[e.kind]]
		if game.build:
			title="Place "+game.build
			detail="Tap open land to preview the site"
			btn("Back","Cancel",x,y,175)
			if game.site!=null:
				btn("Place","Build",x+185,y,202,true)
		elif e.timer:
			detail=("Training "+e.queue if e.queue else "Building")+"   •   %d s"%ceil(e.timer/10.0)
			if e.queue:
				btn("Cancel","Cancel training",x+168,y,219)
		elif e.kind=="Worker":
			detail="Tap a resource to gather or a location to move"
			btn("House","House",x,y,151,false,"40 wood")
			btn("Barracks","Barracks",x+161,y,226,true,"120 wood  /  20 stone")
		elif e.kind=="Keep":
			btn("Worker","Train worker",x+168,y,219,true,"50 food")
		elif e.kind=="Barracks":
			btn("Militia","Militia",x,y,177,true,"45 food  /  10 gold")
			btn("Archer","Archer",x+187,y,200,false,"30 F   35 W   15 G")
		elif not e.radius:
			btn("Assault","Assault",x+157,y,230,true,"Attack enemy keep")
	label(Vector2(410,y+28),title,24,GOLD)
	label(Vector2(410,y+55),detail,17,MUTED)

func overlay():
	buttons.clear()
	var x=size.x/2-265
	var y=size.y/2-225
	draw_rect(Rect2(Vector2.ZERO,size),Color(0,.04,.05,.63))
	plate(Rect2(x,y,530,450))
	label(Vector2(x,y+53),"R I S E   O F   D Y N A S T I E S",19,GOLD,530)
	label(Vector2(x,y+105),"C O N Q U E S T",36,LIGHT,530)
	var sim=game.sim
	var title="Skirmish paused"
	if sim.winner!=-1:
		title="Victory" if sim.winner==0 else "Defeat"
	elif sim.benchmark:
		title=game.report if game.report else "Benchmark paused"
	label(Vector2(x,y+159),title,22,MUTED,530)
	if sim.winner==-1 and not game.report:
		btn("Resume","Resume",x+35,y+186,460,true)
	btn("Restart","New skirmish",x+35,y+266,460,sim.winner!=-1 or game.report!="")
	btn("Benchmark","Run benchmark",x+35,y+346,242)
	if sim.winner==-1 and not sim.benchmark:
		btn("Surrender","Surrender",x+288,y+346,207)

func _draw():
	buttons.clear()
	var sim=game.sim
	if game.menu or sim.winner!=-1:
		overlay()
		return
	if not sim.benchmark:
		markers()
		minimap()
		panel()
		plate(Rect2(18,15,707,68))
		var pop=sim.population(0)
		for i in 5:
			var p=Vector2(48+139*i,49)
			gem(p,i)
			label(p+Vector2(24,-6),Match.GOODS[i].to_upper() if i<4 else "PEOPLE",14,MUTED)
			label(p+Vector2(24,21),sim.bank[0][i] if i<4 else "%d / %d"%[pop.x,pop.y],23)
		btn("Pause","Resume" if sim.paused else "Pause",size.x-253,15,119,sim.paused)
	else:
		plate(Rect2(18,15,675,68))
		label(Vector2(40,58),"100 troops   /   30 buildings        %d FPS        %d / 602 s"%[Engine.get_frames_per_second(),game.elapsed],22)
	btn("Menu","Menu",size.x-122,15,104)
	if not sim.benchmark:
		plate(Rect2(size.x-516,15,252,68))
		label(Vector2(size.x-516,43),"Destroy the rival keep",19,GOLD,252)
		label(Vector2(size.x-516,69),"%02d : %02d"%[sim.ticks/600,(sim.ticks/10)%60],17,LIGHT,252)
	if game.message_time>0 or sim.paused:
		var txt=game.message if game.message_time>0 else "Paused   •   Orders will run on resume"
		var width=font.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+44
		plate(Rect2((size.x-width)/2,size.y-169,width,46),INK)
		label(Vector2(0,size.y-139),txt,19,LIGHT,size.x)
