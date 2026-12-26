extends Node3D
const Match=preload("res://scripts/match.gd")
const Art=preload("res://scripts/art.gd")
const Hud=preload("res://scripts/hud.gd")
var art=Art.new()
var sim
var camera=Camera3D.new()
var hud=Hud.new()
var center=Vector2(46,66)
var models={}
var selected=[]
var build=""
var site=null
var message=""
var message_time=0.0
var menu=false
var elapsed=0.0
var accumulator=0.0
var fingers={}
var pressed_at=Vector2.ZERO
var dragged=false
var button=""
var frames=[]
var report=""
var frame_time=0
var measured_ms=0.0
var snapshot=false

func _ready():
	var world=WorldEnvironment.new()
	world.environment=Environment.new()
	world.environment.background_mode=Environment.BG_COLOR
	world.environment.background_color=Color("aec5cd")
	world.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color=Color("f1f4ff")
	world.environment.ambient_light_energy=.39
	add_child(world)
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-41,-50,0)
	sun.light_color=Color("fff2d7")
	sun.light_energy=.76
	sun.shadow_enabled=true
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=122
	add_child(sun)
	for mesh in art.ground():
		var land=MeshInstance3D.new()
		land.mesh=mesh
		add_child(land)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation_degrees=Vector3(-48,14,0)
	add_child(camera)
	var layer=CanvasLayer.new()
	add_child(layer)
	hud.game=self
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	restart("--benchmark" in OS.get_cmdline_user_args())

func restart(stress=false):
	for node in models.values():
		node.queue_free()
	models.clear()
	sim=Match.new(stress)
	elapsed=0.0
	accumulator=0.0
	frames.clear()
	measured_ms=0.0
	report=""
	frame_time=0
	camera.size=38 if stress else 32
	center=Vector2(46,66)
	menu=false
	build=""
	site=null
	selected=[] if stress else [sim.group(0,"Worker")[0].id]
	note("Tap Barracks, then choose a site near your workers." if not stress else "Benchmark   •   100 troops   /   30 buildings")
	_update_camera()
	_present()

func _update_camera():
	var extent=Vector2(get_viewport().get_visible_rect().size.aspect()*.5,.68)*camera.size
	var half_w=extent.x*.971+extent.y*.242
	var half_h=extent.y*.971+extent.x*.242
	center.x=clamp(center.x,min(64,half_w),max(64,127-half_w))
	center.y=clamp(center.y,half_h,127-half_h)
	camera.position=Vector3(center.x,0,center.y)+camera.transform.basis.z*72

func _present():
	for id in models.keys():
		if not sim.entities.has(id):
			models[id].queue_free()
			models.erase(id)
	for e in sim.entities.values():
		if not models.has(e.id):
			var visual=MeshInstance3D.new()
			visual.mesh=art.model(e.kind,e.side)
			add_child(visual)
			models[e.id]=visual
		var node=models[e.id]
		var pos=Vector3(e.pos.x,0,e.pos.y)
		if e.moving:
			pos.y=.115*abs(sin(elapsed*10+e.id))
		if not e.radius and e.side>=0:
			# Preserve each unit silhouette when a group shares its route.
			var spread=.42 if e.kind!="Worker" else .13
			pos+=Vector3(cos(e.id*2.4),0,sin(e.id*2.4))*spread
			if e.delay>=8 and e.kind!="Worker" and sim.entities.has(e.target):
				var aim=e.pos.direction_to(sim.entities[e.target].pos)
				pos+=Vector3(aim.x,0,aim.y)*.34
		node.position=node.position.lerp(pos,.42) if e.moving and node.position.distance_to(pos)<1 else pos
		node.scale.y=.45 if e.radius and e.timer and not e.queue else 1.0
	selected=selected.filter(func(id):return sim.entities.has(id))
	if selected.is_empty():
		build=""
	hud.queue_redraw()

func _process(delta):
	if menu or sim.paused or sim.winner!=-1:
		if sim.paused and not menu:
			_update_camera()
		message_time-=delta
		hud.queue_redraw()
		frame_time=0
		return
	message_time-=delta
	if sim.benchmark:
		var now=Time.get_ticks_usec()
		if frame_time:
			var ms=(now-frame_time)/1000.0
			if elapsed>=2.0:
				frames.append(ms)
				measured_ms+=ms
			elapsed+=ms/1000.0
		frame_time=now
		center=Vector2(64-17*cos(elapsed*.22),64+4*sin(elapsed*.44))
		sim.benchmark_pose(elapsed)
		if measured_ms>=600000 or ("--quick" in OS.get_cmdline_user_args() and measured_ms>=3000):
			finish_benchmark()
	else:
		elapsed+=delta
		accumulator+=min(delta,.3)
		while accumulator>=Match.TICK:
			sim.step()
			accumulator-=Match.TICK
		if sim.last_error:
			note(sim.last_error)
			sim.last_error=""
	_update_camera()
	_present()
	if not snapshot and "--capture" in OS.get_cmdline_user_args():
		snapshot=true
		capture()

func capture():
	for i in 5:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://capture.png")
	get_tree().quit()

func finish_benchmark():
	if frames.is_empty():
		return
	frames.sort()
	var total=frames.reduce(func(a,b):return a+b,0.0)
	report="%.1f FPS   /   %.1f ms p95   /   %.1f s" % [1000*frames.size()/total,frames[int(ceil(frames.size()*.95))-1],total/1000]
	print(report)
	var file=FileAccess.open("user://benchmark.json",FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"version":Engine.get_version_info().string,"os":OS.get_name(),"gpu":RenderingServer.get_video_adapter_name(),"renderer":RenderingServer.get_current_rendering_method(),"size":str(hud.size),"result":report,"frame_ms":frames}))
	menu=true
	if "--quick" in OS.get_cmdline_user_args():
		get_tree().quit()

func screen(pos,h=0.0):
	return camera.unproject_position(Vector3(pos.x,h,pos.y))

func terrain(point):
	var v=Plane(Vector3.UP,0).intersects_ray(camera.project_ray_origin(point),camera.project_ray_normal(point))
	return Vector2(v.x,v.z)

func note(text):
	message=text
	message_time=5

func select_group(army):
	selected=[]
	for e in sim.group(0):
		if not e.radius and (e.kind!="Worker")==army:
			selected.append(e.id)
	note("Tap the enemy keep or choose Assault." if army else "Tap a resource to gather, or choose a building.")

func issue(action,pos=Vector2.ZERO,id=0):
	var error=sim.command(0,selected,action,pos,id)
	if error:
		note(error)
	else:
		note({"Order":"Orders issued","Cancel":"Training cancelled"}.get(action,action+" started"))
	return not error or error=="Order queued"

func act(key):
	match key:
		"Menu":
			menu=not menu
			frame_time=0
		"Resume":
			menu=false
		"Benchmark":
			restart(true)
		"Restart":
			restart()
		"Surrender":
			menu=false
			sim.winner=1
		"Pause":
			sim.paused=not sim.paused
			note("Paused   •   Orders will run on resume" if sim.paused else "Resumed")
		"Home":
			center=Match.KEEP[0]
			selected=[sim.group(0,"Keep")[0].id]
			build=""
		"Workers","Army":
			build=""
			select_group(key=="Army")
		"Assault":
			var enemy=sim.group(1,"Keep")[0]
			if issue("Order",Vector2.ZERO,enemy.id):
				center=enemy.pos
		"House","Barracks":
			build=key
			site=null
			note("Tap open ground near your selected worker.")
		"Place":
			if site!=null and issue(build,site):
				build=""
				site=null
		"Back":
			build=""
			site=null
		"Worker","Militia","Archer","Cancel":
			issue(key)

func tap(point):
	if menu or sim.benchmark or sim.winner!=-1:
		return
	if hud.map_rect.has_point(point):
		center=(point-hud.map_rect.position)/hud.map_rect.size*128
		return
	if build:
		site=terrain(point).round()
		var reason=sim.placement(build,site)
		note(reason if reason else "Confirm to build "+build)
		return
	var closest=null
	var score=INF
	for e in sim.entities.values():
		var dist=screen(e.pos,1.0).distance_to(point)
		var radius=max(25.0,(e.radius+1 if e.radius else (2.1 if e.side<0 else .98))*hud.size.y/camera.size)
		if e.side<0:
			dist=min(dist,screen(e.pos,4.7 if e.kind=="Wood" else 2.55).distance_to(point))
		if dist<radius and dist/radius<score:
			closest=e
			score=dist/radius
	if closest and closest.side==0:
		selected=[closest.id]
		message_time=0
	elif not selected.is_empty() and sim.entities.has(selected[0]) and not sim.entities[selected[0]].radius:
		issue("Order",terrain(point),closest.id if closest else 0)
	elif closest and closest.side==-1:
		note("Select workers to gather "+closest.kind.to_lower())
	else:
		selected=[]

func pointer(id,point,down):
	if down:
		if fingers.is_empty():
			pressed_at=point
			dragged=false
			button=hud.hit(point)
		else:
			dragged=true
		fingers[id]=point
	elif fingers.has(id):
		fingers.erase(id)
		if fingers.is_empty() and not dragged and pressed_at.distance_to(point)<13:
			if button:
				if hud.hit(point)==button:
					act(button)
			else:
				tap(point)

func motion(id,point):
	if not fingers.has(id):
		return
	var old=fingers[id]
	fingers[id]=point
	if menu or sim.benchmark or sim.winner!=-1:
		return
	if fingers.size()==2:
		var other=fingers.values()[1 if fingers.keys()[0]==id else 0]
		camera.size=clamp(camera.size*max(10,old.distance_to(other))/max(10,point.distance_to(other)),18,47)
	elif not button and (dragged or pressed_at.distance_to(point)>12):
		dragged=true
		center+=terrain(old)-terrain(point)
	_update_camera()

func _input(e):
	if e is InputEventScreenTouch:
		if e.canceled:
			dragged=true
		pointer(e.index,e.position,e.pressed)
	elif e is InputEventScreenDrag:
		motion(e.index,e.position)
	elif e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_LEFT:
			pointer(-1,e.position,e.pressed)
		elif e.pressed and not sim.benchmark and not menu:
			camera.size=clamp(camera.size+(2 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -2),18,47)
	elif e is InputEventMouseMotion:
		motion(-1,e.position)
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE and sim.winner==-1:
			act("Menu")
		if e.keycode==KEY_SPACE and not menu and not sim.benchmark:
			act("Pause")

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_GO_BACK_REQUEST,NOTIFICATION_APPLICATION_FOCUS_OUT] and sim and sim.winner==-1 and not "--quick" in OS.get_cmdline_user_args():
		menu=true
		fingers.clear()
