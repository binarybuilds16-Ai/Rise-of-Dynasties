extends SceneTree
const Match=preload("res://scripts/match.gd")
var failures=0
func check(ok,label):
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		failures+=1

func _init():
	var sim=Match.new()
	var home=sim.group(0,"Keep")[0]
	var worker=sim.group(0,"Worker")[0]
	var start=sim.bank[0].duplicate()
	check(sim.command(0,[home.id],"Cancel")!="" and sim.bank[0]==start,"empty cancel")
	sim.command(0,[home.id],"Worker")
	check(sim.bank[0][0]==150 and sim.population(0).x==6,"reserve training")
	sim.command(0,[home.id],"Cancel")
	sim.command(0,[home.id],"Cancel")
	check(sim.bank[0]==start,"refund once")
	check(sim.command(0,[worker.id],"House",home.pos)!="" and sim.bank[0]==start,"blocked site")
	check(sim.command(1,[worker.id],"House",Vector2(38,68))!="","ownership")
	sim.paused=true
	sim.command(0,[worker.id],"Barracks",Vector2(44,74))
	sim.step()
	check(sim.bank[0]==start and sim.ticks==0,"pause")
	sim.paused=false
	sim.step()
	check(sim.bank[0][1]==60 and sim.group(0,"Barracks").size()==1,"queued construction")
	for i in 120:
		sim.step()
	check(sim.bank[0][0]>200,"gather and deliver")
	check(sim.group(0,"Barracks")[0].timer==0,"construction finishes")
	for i in 3000:
		sim.step()
	check(sim.winner==1,"rival wins unattended")
	sim=Match.new()
	var enemy=sim.group(1,"Keep")[0]
	sim.command(0,[sim.group(0,"Worker")[0].id],"Barracks",Vector2(44,74))
	for i in 3000:
		if i%60==0 and i>=120:
			sim.command(0,[sim.group(0,"Barracks")[0].id],"Militia")
			for e in sim.group(0,"Militia"):
				if i>=480 and e.target==0:
					sim.command(0,[e.id],"Order",Vector2.ZERO,enemy.id)
		sim.step()
	check(sim.winner==0,"train and win across bridge")
	sim=Match.new(true)
	var buildings=0
	var troops=0
	for e in sim.entities.values():
		if e.radius:
			buildings+=1
		elif e.side>=0:
			troops+=1
	check(buildings==30 and troops==100,"benchmark counts")
	quit(failures)
