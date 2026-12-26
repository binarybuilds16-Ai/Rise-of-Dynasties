extends RefCounted

# Static grid and continuous movement share one world unit per logical cell.
const KEEP = [Vector2(44, 66), Vector2(84, 62)]
const GOODS = ["Food", "Wood", "Stone", "Gold"]
const COST = {"House":[0,40,0,0], "Barracks":[0,120,20,0],
	"Worker":[50,0,0,0], "Militia":[45,0,0,10], "Archer":[30,35,0,15]}
const HP = {"Keep":850, "House":180, "Barracks":280, "Worker":45, "Militia":115, "Archer":65, "Scout":85}
const RADIUS = {"Keep":3, "Barracks":2, "House":1}
const TICK = 0.1
var bank = [[200,180,100,80],[200,180,100,80]]
var grid = AStarGrid2D.new()
var entities = {}
var next_id = 1
var ticks = 0
var winner = -1
var paused = false
var pending = []
var last_error = ""
var benchmark = false

static func river(z):
	return 64.0 + 2.7*sin((z-64)*0.16)

static func water(x,z):
	return abs(x-river(z)) < 2.6 and abs(z-64)>2

func _init(stress=false):
	benchmark = stress
	grid.region = Rect2i(0,0,128,128)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for z in 128:
		for x in 128:
			if water(x,z):
				grid.set_point_solid(Vector2i(x,z))
	for side in 2:
		var d = 1-2*side
		var home = KEEP[side]
		_spawn("Keep",side,home)
		var offsets = [Vector2(-10,4),Vector2(-9,-6),Vector2(6,-8),Vector2(12,4)]
		for i in 4:
			var node = _spawn(GOODS[i],-1,home+offsets[i]*d)
			if not stress:
				var worker = _spawn("Worker",side,home+offsets[i].normalized()*5*d)
				_order(worker,node)
		if not stress:
			_spawn("Scout",side,home+Vector2(5,3)*d)
		else:
			for i in 14:
				_spawn("House" if i%3 else "Barracks",side,home+Vector2(i%7*5-16,10 if i<7 else -12)*d)
			for i in 50:
				_spawn("Militia" if i%2 else "Archer",side,home+Vector2(i%10-5,i/10+4)*d)

func _spawn(kind,side,pos):
	var e = {"id":next_id,"kind":kind,"side":side,"pos":pos,"hp":HP.get(kind,2000),
		"radius":RADIUS.get(kind,0),"path":PackedVector2Array(),"target":0,"cargo":0,
		"load_type":"","source":0,"delay":0,"queue":"","timer":0,"moving":false}
	entities[next_id] = e
	next_id += 1
	if e.radius:
		_block(e,true)
	return e

func _block(e,solid):
	var r = e.radius
	for x in range(-r,r+1):
		for z in range(-r,r+1):
			grid.set_point_solid(Vector2i(e.pos)+Vector2i(x,z),solid)

func group(side,kind=""):
	var out = []
	for e in entities.values():
		if e.side==side and (kind=="" or e.kind==kind):
			out.append(e)
	return out

func population(side):
	var used = 0
	var cap = 10
	for e in group(side):
		if not e.radius or e.queue!="":
			used += 1
		if e.kind=="House" and e.timer==0:
			cap += 5
	return Vector2i(used,cap)

func placement(kind,pos):
	if kind not in ["House","Barracks"]:
		return "Invalid building"
	var r = RADIUS[kind]
	for x in range(-r,r+1):
		for z in range(-r,r+1):
			var cell = Vector2i(pos)+Vector2i(x,z)
			if not grid.is_in_boundsv(cell) or grid.is_point_solid(cell) or abs(cell.x-river(cell.y))<5:
				return "Choose open land away from the river"
	for e in entities.values():
		if not e.radius and max(abs(e.pos.x-pos.x),abs(e.pos.y-pos.y))<r+1:
			return "Site occupied"
	return ""

func command(side,ids,action,pos=Vector2.ZERO,target=0):
	if winner!=-1 or benchmark:
		return "Match closed"
	if paused:
		pending.append([side,ids.duplicate(),action,pos,target])
		return "Order queued"
	var units = []
	for id in ids:
		if not entities.has(id) or entities[id].side!=side:
			return "Select your own units"
		units.append(entities[id])
	if units.is_empty():
		return "Select a unit first"
	var first = units[0]
	if action=="Cancel":
		if not first.queue:
			return "Queue empty"
		_pay(side,first.queue,-1)
		first.queue=""
		first.timer=0
		return ""
	if COST.has(action):
		if RADIUS.has(action):
			pos = pos.round()
			if not pos.is_finite() or not units.any(func(u):return u.kind=="Worker" and u.pos.distance_to(pos)<=15):
				return "Choose a site near a worker"
			var reason = placement(action,pos)
			if reason:
				return reason
		else:
			if first.kind!=("Keep" if action=="Worker" else "Barracks") or first.timer:
				return "Production unavailable"
			var pop = population(side)
			if pop.x>=pop.y:
				return "Build a house for more population"
		for i in 4:
			if bank[side][i]<COST[action][i]:
				return "Need more "+GOODS[i].to_lower()
		_pay(side,action,1)
		if RADIUS.has(action):
			var site = _spawn(action,side,pos)
			site.timer = 60 if action=="House" else 100
			# Existing paths may now pass through the footprint.
			for e in entities.values():
				if not e.path.is_empty():
					e.path = _route(e,e.path[-1])
		else:
			first.queue=action
			first.timer=55
		return ""
	if action!="Order" or not pos.is_finite():
		return "Invalid order"
	var obj = entities.get(target)
	if target and not obj:
		return "Target gone"
	if not obj and (not grid.is_in_boundsv(Vector2i(pos.round())) or grid.is_point_solid(Vector2i(pos.round()))):
		return "Destination blocked"
	var accepted = false
	for e in units:
		if e.radius or (obj and (obj.side==side or (obj.side<0 and e.kind!="Worker"))):
			continue
		if obj:
			_order(e,obj)
		else:
			e.target=0
			e.path=_route(e,pos)
		accepted=true
	return "" if accepted else "Choose a suitable unit"

func _pay(side,kind,factor):
	for i in 4:
		bank[side][i]-=COST[kind][i]*factor

func _route(e,dest):
	return grid.get_point_path(Vector2i(e.pos.round()),Vector2i(dest.round()),true)

func _order(e,obj):
	e.target=obj.id
	if obj.side<0:
		e.source=obj.id
		if e.cargo:
			e.target=group(e.side,"Keep")[0].id
	e.path=PackedVector2Array()

func _perimeter(r):
	var offsets=[]
	for i in range(-r,r):
		offsets.append(Vector2(i,r))
		offsets.append(Vector2(r,-i))
		offsets.append(Vector2(-i,-r))
		offsets.append(Vector2(-r,i))
	return offsets

func _approach(e,obj):
	var r=obj.radius+1
	var candidates=_perimeter(r)
	candidates.sort_custom(func(a,b):return e.pos.distance_squared_to(obj.pos+a)<e.pos.distance_squared_to(obj.pos+b))
	for offset in candidates:
		var cell=Vector2i(obj.pos+offset)
		if grid.is_in_boundsv(cell) and not grid.is_point_solid(cell):
			return Vector2(cell)
	return obj.pos

func _advance(e):
	e.moving=false
	if e.radius:
		if e.timer>0:
			e.timer-=1
			if e.timer==0 and e.queue:
				for offset in _perimeter(e.radius+1):
					var point = e.pos+offset
					if entities.values().any(func(u):return point.distance_to(u.pos)<.85):
						continue
					if grid.is_in_boundsv(Vector2i(point)) and not grid.is_point_solid(Vector2i(point)):
						_spawn(e.queue,e.side,point)
						e.queue=""
						return
				e.timer=10
		return
	var obj=entities.get(e.target)
	if e.target and not obj:
		e.target=0
		e.path.clear()
	if e.delay>0:
		e.delay-=1
	if obj:
		var distance = (obj.pos-e.pos).abs()
		var reach = 5.5 if e.kind=="Archer" else 1.5
		if max(distance.x,distance.y)<=obj.radius+reach:
			e.path.clear()
			if e.delay:
				return
			if obj.side<0:
				e.cargo=min(10,obj.hp)
				e.load_type=obj.kind
				obj.hp-=e.cargo
				e.target=group(e.side,"Keep")[0].id
				e.delay=12
			elif obj.side==e.side:
				if e.cargo:
					bank[e.side][GOODS.find(e.load_type)]+=e.cargo
					e.cargo=0
				e.target=e.source
			else:
				obj.hp-= {"Militia":14,"Archer":10,"Scout":6,"Worker":3}[e.kind]
				e.delay=10
			if obj.hp<=0:
				if obj.radius:
					_block(obj,false)
				entities.erase(obj.id)
				if obj.kind=="Keep":
					winner=e.side
			return
		if e.path.is_empty() or (not obj.radius and ticks%15==e.id%15):
			var goal=_approach(e,obj) if obj.radius else obj.pos
			e.path=_route(e,goal)
			if e.path.size()<=1 and not e.moving:
				e.target=0
				e.path.clear()
				if e.side==0:
					last_error="Route blocked"
	if e.path.is_empty():
		if not obj and e.kind!="Worker" and ticks%8==e.id%8:
			for other in group(1-e.side):
				if e.pos.distance_to(other.pos)<6:
					_order(e,other)
					break
		return
	while not e.path.is_empty() and e.pos.distance_to(e.path[0])<0.05:
		e.path.remove_at(0)
	if not e.path.is_empty():
		e.pos=e.pos.move_toward(e.path[0],0.45 if e.kind=="Scout" else 0.32)
		e.moving=true

func _rival():
	var rival=group(1)
	var camps=group(1,"Barracks")
	if not camps:
		var workers=group(1,"Worker")
		if workers:
			command(1,[workers[0].id],"Barracks",KEEP[1]+Vector2(-6,2))
	elif ticks%240==0:
		command(1,[camps[0].id],"Militia")
	if ticks>=1400:
		for e in rival:
			if e.kind in ["Militia","Scout"] and not e.target:
				command(1,[e.id],"Order",Vector2.ZERO,group(0,"Keep")[0].id)

func benchmark_pose(seconds):
	for e in entities.values():
		if not e.radius and e.side>=0:
			e.moving=true
			e.pos=KEEP[e.side]+Vector2(sin(seconds*.25+e.id)*14,(4+e.id%5)*(-1 if e.id%2 else 1))

func step():
	if paused or winner!=-1:
		return
	ticks+=1
	if benchmark:
		benchmark_pose(ticks*TICK)
		return
	for args in pending:
		var reason=command.callv(args)
		if reason:
			last_error=reason
	pending.clear()
	if ticks%20==0:
		_rival()
	for e in entities.values():
		if winner!=-1:
			break
		if e.side>=0 and entities.has(e.id):
			_advance(e)
