extends SceneTree

var game
var failures=0

func check(ok,description):
	print("PASS " if ok else "FAIL ",description)
	if not ok:
		failures+=1

func touch(pos,down,index=0):
	var event=InputEventScreenTouch.new()
	event.position=pos
	event.pressed=down
	event.index=index
	game._input(event)

func tap(pos):
	touch(pos,true)
	touch(pos,false)

func press(key):
	if not game.hud.buttons.has(key):
		check(false,"Missing HUD action "+key)
		return
	tap(game.hud.buttons[key].get_center())

func _init():
	run.call_deferred()

func run():
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	press("Barracks")
	await process_frame
	var location=Vector2(44,74)
	tap(game.screen(location))
	await process_frame
	check(game.site==location,"screen projection to valid site")
	press("Place")
	await process_frame
	check(game.sim.group(0,"Barracks").size()==1,"touch confirms construction")
	for i in 110:
		game.sim.step()
	tap(game.screen(location,1.0))
	await process_frame
	press("Militia")
	await process_frame
	check(game.sim.population(0).x==6,"touch starts training")
	press("Pause")
	var ticks=game.sim.ticks
	await process_frame
	game.sim.step()
	check(game.sim.ticks==ticks,"pause holds the simulation")
	press("Pause")
	press("Army")
	await process_frame
	press("Assault")
	check(game.sim.group(0,"Scout")[0].target==game.sim.group(1,"Keep")[0].id,"army can assault")
	var original=game.camera.size
	touch(Vector2(300,200),true)
	touch(Vector2(500,200),true,1)
	game.motion(1,Vector2(600,200))
	touch(Vector2(600,200),false,1)
	touch(Vector2(300,200),false)
	check(game.camera.size<original,"pinch zoom")
	press("Menu")
	await process_frame
	press("Surrender")
	await process_frame
	check(game.sim.winner==1,"surrender")
	press("Restart")
	await process_frame
	check(game.sim.winner==-1 and game.sim.population(0).x==5,"clean restart")
	quit(failures)
