extends RefCounted

# Bake small primitives into one vertex-colored surface per reusable model.
const Match = preload("res://scripts/match.gd")
const TEAM = ["19738b","a33127"]
const STONE = "d2c19e"
const WOOD = "70462e"
const GOLD = "ffc865"
var rng = RandomNumberGenerator.new()
var st = SurfaceTool.new()
var cache = {}

func begin():
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

func finish():
	st.generate_normals()
	var mesh=st.commit()
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=0.92
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(0,mat)
	return mesh

func tri(a,b,c,tint):
	st.set_color(tint)
	st.set_smooth_group(-1)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)

func quad(a,b,c,d,tint):
	tri(a,b,c,tint)
	tri(c,d,a,tint)

func box(p,s,col,top=1.0):
	var color=Color(col)
	var a=Vector3(s.x,0,s.z)*0.5
	var b=Vector3(-s.x,0,s.z)*0.5
	var lo=p-Vector3.UP*s.y*0.5
	var hi=p+Vector3.UP*s.y*0.5
	var corners=[a,b,-a,-b]
	for i in 4:
		var u=corners[i]
		var v=corners[(i+1)%4]
		quad(lo+u,lo+v,hi+v*top,hi+u*top,color)
	quad(hi+a*top,hi+b*top,hi-a*top,hi-b*top,color)

func cone(p,r,h,col,n=7,tip=0.0):
	for i in n:
		var a=Vector3(cos(i*TAU/n),0,sin(i*TAU/n))
		var b=Vector3(cos((i+1)*TAU/n),0,sin((i+1)*TAU/n))
		var t=p+Vector3.UP*h
		var c=Color(col).darkened(.045*(i%3))
		quad(p+a*r,p+b*r,t+b*tip,t+a*tip,c)
		if tip:
			tri(t,t+a*tip,t+b*tip,c)

func pine(p,h):
	cone(p,.11*h/3,h*.55,WOOD,5,.05)
	for i in 3:
		cone(p+Vector3.UP*h*(.16+.19*i),h*(.265-.05*i),h*.55,["254939","335b3b","507141"][i])

func rock(p,r,col):
	cone(p,r,r*.86,col,6,r*.55)

func ground():
	rng.seed=172
	begin()
	var noise=FastNoiseLite.new()
	noise.frequency=.09
	for z in range(-8,136):
		for x in range(-8,136):
			var p=Vector3(x,0,z)
			var tone=noise.get_noise_2d(x,z)*.52+.5
			var c=Color("708441").lerp(Color("a8aa5d"),tone)
			if (abs(z-64+sin(x*.21)*1.6)<1.25 and abs(x-64)<24) or min(p.distance_to(Vector3(44,0,66)),p.distance_to(Vector3(84,0,62)))<5:
				c=Color("bc9a65")
			quad(p,p+Vector3.RIGHT,p+Vector3.RIGHT+Vector3.BACK,p+Vector3.BACK,c.darkened(rng.randf_range(0,.032)))
		var banks=[-3.2,-2.55,-2.31,-1.7,1.7,2.31,2.55,3.2]
		for i in 7:
			var c=Color(["b59e74","90b5a1","508e85","36787c","508e85","90b5a1","b59e74"][i])
			var start=Vector3(Match.river(z),.014,z)
			var end=Vector3(Match.river(z+1),.014,z+1)
			var left=Vector3.RIGHT*banks[i]
			var right=Vector3.RIGHT*banks[i+1]
			quad(start+left,start+right,end+right,end+left,c.darkened(rng.randf_range(0,.03)))
	# Separate scenery batches allow off-camera forest to be culled.
	var meshes=[finish()]
	var batches=[]
	for index in 64:
		begin()
		batches.append(st)
	for i in 8500:
		var p=Vector3(rng.randf_range(0,128),0,rng.randf_range(0,128))
		st=batches[clampi(int(p.x/16),0,7)+8*clampi(int(p.z/16),0,7)]
		var dist=abs(p.x-Match.river(p.z))
		if dist<2.3:
			if i%2:
				box(p+Vector3.UP*.02,Vector3(.045,.028,rng.randf_range(.15,.94)),"85b8ac")
		elif dist<3.1 and abs(p.z-64)>3:
			rock(p,rng.randf_range(.1,.5),"938a72")
		elif dist>4 and min(p.distance_to(Vector3(44,0,66)),p.distance_to(Vector3(84,0,62)))>5:
			if (p.z<51 or p.z>81 or p.x<25 or p.x>103) and noise.get_noise_2d(p.x,p.z)>.09:
				pine(p,rng.randf_range(1.7,4.7))
			elif abs(p.z-64)>3:
				for k in 3:
					var a=p+Vector3(k*.11,0,rng.randf()*.3)
					tri(a,a+Vector3(.08,.22,0),a+Vector3(.14,0,0),Color("b1b451") if k else Color("627337"))
	begin()
	for i in 32:
		var x=60.125+i*.25
		box(Vector3(x,.08,64),Vector3(.24,.16,4.85),"986443" if i%3 else "ac7952")
	for z in [61.6,66.4]:
		box(Vector3(64,.63,z),Vector3(8,.12,.16),WOOD)
		for x in range(60,69,2):
			box(Vector3(x,.42,z),Vector3(.24,.85,.24),WOOD)
	meshes.append(finish())
	for batch in batches:
		st=batch
		meshes.append(finish())
	return meshes

func flag(p,team):
	box(p+Vector3.UP*.95,Vector3(.07,1.9,.07),WOOD)
	cone(p+Vector3.UP*1.9,.105,.21,GOLD)
	box(p+Vector3(.61,1.46,0),Vector3(1.2,.72,.055),team)
	box(p+Vector3(.55,1.46,.033),Vector3(.14,.55,.035),GOLD)
	box(p+Vector3(.55,1.46,.04),Vector3(.49,.14,.035),GOLD)

func tower(p,h,team):
	box(p+Vector3.UP*h*.5,Vector3(1.4,h,1.4),STONE,.92)
	for y in [.22,h-.24]:
		box(p+Vector3.UP*y,Vector3(1.52,.26,1.52),"a59985")
	for i in 3:
		for signum in [-1,1]:
			box(p+Vector3((i-1)*.57,h+.13,.57*signum),Vector3(.34,.43,.34),STONE)
			if i==1:
				box(p+Vector3(.57*signum,h+.13,0),Vector3(.34,.43,.34),STONE)
	box(p+Vector3(0,h-.96,.7),Vector3(.52,1.15,.08),team)
	box(p+Vector3(0,h-.96,.75),Vector3(.10,.76,.05),GOLD)

func hall(p,w,h,team):
	box(p+Vector3.UP*h*.5,Vector3(w,h,w*.76),"e4ca99")
	box(p+Vector3.UP*.16,Vector3(w+.19,.32,w*.76+.19),"948775")
	for i in 5:
		box(p+Vector3((i-2)*w*.24,h*.51,w*.38),Vector3(.12,h,.14),WOOD)
		if i%2:
			box(p+Vector3((i-2)*w*.25,h*.62,w*.385),Vector3(.38,.48,.18),"392d25")
	box(p+Vector3(0,.61,w*.39),Vector3(.7,1.22,.18),WOOD)
	for i in 5:
		var s=1.0-i*.14
		box(p+Vector3(0,h+.12+i*.23,0),Vector3((w+.58)*s,.31,(w*.76+.58)*s),["89372a","ad4930","b95834","c56841","d17a4b"][i],1-.15/s)
	box(p+Vector3(0,h+1.24,0),Vector3(w*.38,.18,.22),WOOD)
	flag(p+Vector3.UP*(h+1.2),team)

func model(kind,side):
	var key=kind+str(side)
	if cache.has(key):
		return cache[key]
	begin()
	var team=TEAM[max(0,side)]
	var p=Vector3.ZERO
	match kind:
		"Keep":
			box(Vector3(0,.1,0),Vector3(6.8,.2,6.8),"96846c")
			hall(Vector3(0,.2,-.55),4.1,3.1,team)
			for i in [-1,1]:
				tower(Vector3(2.52*i,0,-2.45),3.8,team)
				tower(Vector3(2.52*i,0,2.45),2.55,team)
				box(Vector3(i*2.56,.85,0),Vector3(.55,1.7,4.2),STONE)
				box(Vector3(i*1.44,.82,2.56),Vector3(1.4,1.64,.58),STONE)
				for k in 6:
					box(Vector3(i*2.56,1.86,-1.75+k*.7),Vector3(.55,.46,.37),STONE)
			box(Vector3(0,1.79,2.55),Vector3(4.2,.38,.8),WOOD)
			box(Vector3(0,.22,2.6),Vector3(1.45,.38,1.1),"ad9575")
		"House","Barracks":
			hall(p,2.45 if kind=="House" else 3.7,1.6 if kind=="House" else 2.2,team)
		"Wood":
			for i in 11:
				pine(Vector3(sin(i*2.4),0,cos(i*2.4))*sqrt(i)*.76,2.7+i%4*.53)
		"Food":
			box(p,Vector3(4,.1,3.45),"805330")
			for i in 7:
				box(Vector3(-1.65+.55*i,.27,0),Vector3(.42,.54,3.26),"e3ae43",.82)
			for j in [-1,1]:
				for i in [-1,0,1]:
					box(Vector3(1.96*i,.43,1.73*j),Vector3(.12,.86,.12),WOOD)
				box(Vector3(0,.54,1.73*j),Vector3(4,.14,.14),"a67a4b")
		"Stone","Gold":
			for i in 12:
				p=Vector3(sin(i*2.4),0,cos(i*2.4))*sqrt(i)*.55
				rock(p,1.5-i*.075,["838284","a4a39e","777473"][i%3])
				if kind=="Gold":
					rock(p+Vector3.UP*(1.15-i*.06),.44,"efb737")
		_:
			for i in [-1,1]:
				box(Vector3(.155*i,.23,0),Vector3(.2,.46,.24),"4c3829")
			cone(Vector3(0,.37,0),.43,.76,team,8,.3)
			box(Vector3(0,1.25,0),Vector3(.45,.45,.44),"d99a68")
			cone(Vector3(0,1.39,0),.48 if kind=="Worker" else .35,.34,"e8b860" if kind=="Worker" else "94a2a7",8,.13)
			box(Vector3(.49,.97,0),Vector3(.08,1.94,.09),WOOD)
			if kind=="Worker":
				box(Vector3(.49,1.88,0),Vector3(.64,.14,.16),"65584b")
			else:
				cone(Vector3(.49,1.94,0),.135,.42,"d5d5cb")
				if kind=="Archer":
					box(Vector3(-.34,1.3,0),Vector3(.13,1.44,.13),WOOD)
				else:
					box(Vector3(-.25,.84,.27),Vector3(.53,.67,.14),GOLD,.85)
					box(Vector3(-.25,.84,.36),Vector3(.43,.57,.08),team,.85)
	cache[key]=finish()
	return cache[key]
