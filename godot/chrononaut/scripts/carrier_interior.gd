extends "res://scripts/corridor.gd"
## Connected rooms share the corridor's mesh and material construction.
var outer_door: MeshInstance3D

func _ready() -> void:
	configure_materials()
	build_bay()
	build_navigation()
	set_process(false)
	set_physics_process(false)
	set_process_unhandled_input(false)

func lamp(p: Vector3, energy: float, reach: float) -> void:
	var light := SpotLight3D.new()
	light.position=p
	light.rotation.x=-PI/2
	light.light_color=TASK_WHITE
	light.light_energy=energy
	light.spot_range=reach
	light.spot_angle=68
	light.spot_attenuation=.7
	light.shadow_enabled=true
	light.shadow_bias=.08
	light.shadow_normal_bias=.6
	add_child(light)

func reflection(p: Vector3, bounds: Vector3) -> void:
	var probe := ReflectionProbe.new()
	probe.position=p
	probe.size=bounds
	probe.interior=true
	probe.box_projection=true
	probe.intensity=.85
	add_child(probe)

func build_bay() -> void:
	# 16 m wide x 7 m high x 36 m long, accommodating the 7.8 m scout collider.
	box("Bay deck",Vector3(0,-.15,18),Vector3(16.4,.3,36.4),"rubber",true)
	box("Bay ceiling",Vector3(0,7.15,18),Vector3(16.4,.3,36.4),"frame",true)
	for side in [-1,1]:
		box("Bay wall",Vector3(side*8.15,3.5,18),Vector3(.3,7,36.4),"frame",true)
		# Rear wall leaves the corridor's 1.8 m wide, 2.2 m high opening.
		box("Transfer bulkhead",Vector3(side*4.55,3.5,-.12),Vector3(7.3,7,.24),"ceramic",true)
		box("Pedestrian lane",Vector3(side*5.15,.012,18),Vector3(.06,.024,35.8),"amber")
		box("Berth boundary",Vector3(side*4.3,.012,21),Vector3(.05,.024,15),"amber")
		for z in [6,12,18,24,30]:
			box("Bay rib",Vector3(side*7.8,3.5,z),Vector3(.35,7,.3),"silver",true)
			box("Service panel",Vector3(side*7.94,2.1,z-2),Vector3(.1,3.8,3.6),"ceramic")
			box("Access cabinet",Vector3(side*7.65,1.4,z-2),Vector3(.4,1.6,1.3),"frame",true)
			box("Cabinet face",Vector3(side*7.4,1.4,z-2),Vector3(.08,1.4,1.1),"floor")
			box("Service latch",Vector3(side*7.34,1.4,z-1.6),Vector3(.08,.3,.06),"silver")
			pipe(Vector3(side*7.7,5.7,z-3),5.8,.1,"silver")
			box("Luminaire",Vector3(side*4,6.9,z-2),Vector3(1.1,.15,2.0),"frame")
			box("Light diffuser",Vector3(side*4,6.8,z-2),Vector3(.9,.04,1.8),"warm")
			lamp(Vector3(side*4,6.65,z-2),2.8,9)
	box("Transfer header",Vector3(0,4.6,-.12),Vector3(1.8,4.8,.24),"frame",true)
	for z in range(0,36,2):
		for x in [-6,-3,0,3,6]:
			box("Bay floor tile",Vector3(x,-.025,z+1),Vector3(2.97,.05,1.97),"floor")
	for z in [13,29]: box("Berth end marking",Vector3(0,.012,z),Vector3(8.6,.024,.05),"amber")
	for z in [8,11,14,17,20,23,26,29,32]:
		box("Approach marker",Vector3(0,.015,z),Vector3(.1,.03,.8),"warm")
	# Side machinery remains behind the walking lane.
	for z in [9,15]:
		box("Cargo restraint base",Vector3(-6.5,.08,z),Vector3(1.8,.16,2.6),"frame",true)
		box("Secured cargo",Vector3(-6.5,.85,z),Vector3(1.6,1.4,2.2),"ceramic",true)
		for offset in [-.7,.7]: box("Cargo strap",Vector3(-6.5,1.57,z+offset),Vector3(1.65,.05,.12),"amber")
	sign_label("NAVIGATION",Vector3(0,2.65,.04),.004)
	sign_label("TRANSFER 02",Vector3(0,2.35,.04),.002)
	sign_label("01",Vector3(-4,3,.04),.025)
	sign_label("BAY CONTROL",Vector3(4,2,.04),.004)
	outer_door=box("Outer bay door",Vector3(0,10.8,36.15),Vector3(16,7,.3),"frame",true)
	for side in [-1,1]:
		box("Entrance jamb",Vector3(side*8.4,3.5,36.1),Vector3(.6,7.6,.8),"silver",true)
	box("Entrance lintel",Vector3(0,7.4,36.1),Vector3(17.4,.8,.8),"silver",true)
	for z in [7,19,31]: reflection(Vector3(0,3,z),Vector3(16,7,14))
	for z in [6,18,30]:
		var fill := OmniLight3D.new()
		fill.position=Vector3(0,2,z)
		fill.omni_range=12
		fill.light_energy=.35
		fill.light_color=Color(.85,.92,1)
		add_child(fill)

func build_navigation() -> void:
	# Human-scale control room: 7 x 10 m, 2.2 m ceiling, connected at z=-28.
	box("Navigation deck",Vector3(0,-.15,-33),Vector3(7.3,.3,10.3),"rubber",true)
	box("Navigation ceiling",Vector3(0,2.3,-33),Vector3(7.3,.2,10.3),"ceramic",true)
	for side in [-1,1]:
		box("Navigation side",Vector3(side*3.6,1.1,-33),Vector3(.2,2.2,10.3),"frame",true)
		box("Navigation entry",Vector3(side*2.2,1.1,-28),Vector3(2.6,2.2,.2),"ceramic",true)
		for z in [-29,-32,-35,-37]:
			box("Nav wall panel",Vector3(side*3.46,1.1,z),Vector3(.08,2.12,1.85),"ceramic")
			box("Nav upright",Vector3(side*3.4,1.1,z+.95),Vector3(.12,2.2,.12),"silver")
		for z in [-30.5,-34]:
			box("Instrument desk",Vector3(side*2.8,.5,z),Vector3(.9,1,1.8),"frame",true)
			box("Instrument worktop",Vector3(side*2.8,1.03,z),Vector3(1,.08,1.9),"silver")
			box("Instrument display",Vector3(side*3.1,1.4,z),Vector3(.08,.55,1.5),"screen")
			for i in 4: box("Display trace",Vector3(side*3.05,1.57-i*.1,z),Vector3(.025,.018,1.1-i*.18),"cool")
		for z in [-30,-33,-36]:
			box("Nav light bezel",Vector3(side*1.6,2.25,z),Vector3(.6,.1,.8),"frame")
			box("Nav light",Vector3(side*1.6,2.19,z),Vector3(.45,.01,.65),"warm")
			lamp(Vector3(side*1.6,2.17,z),.85,4)
	box("Forward bulkhead",Vector3(0,1.1,-38.1),Vector3(7.3,2.2,.2),"frame",true)
	box("External camera display",Vector3(0,1.2,-37.97),Vector3(4.2,1.2,.08),"screen")
	sign_label("FLIGHT OPERATIONS",Vector3(0,1.85,-37.89),.003)
	sign_label("PROXIMA   /   BARNARD   /   EPSILON ERIDANI",Vector3(0,1.28,-37.88),.0015)
	sign_label("DESTINATION PLANNING",Vector3(0,.9,-37.88),.002)
	box("Navigation plinth",Vector3(0,.45,-35),Vector3(1.8,.9,1.1),"frame",true)
	box("Navigation worktop",Vector3(0,.95,-35),Vector3(2,.1,1.3),"silver")
	box("Navigation screen",Vector3(0,1.015,-35),Vector3(1.7,.03,1),"screen")
	sign_label("E / SELECT DESTINATION",Vector3(0,1.1,-34.3),.0015)
	for point in [Vector3(-.6,1.3,-35),Vector3(.15,1.45,-35.1),Vector3(.6,1.2,-35.25)]:
		var star := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius=.055
		sphere.height=.11
		star.mesh=sphere
		star.position=point
		star.material_override=mats["cool"]
		add_child(star)
	var fill := OmniLight3D.new()
	fill.position=Vector3(0,1.7,-33)
	fill.omni_range=7
	fill.light_color=Color(.85,.92,1)
	fill.light_energy=.35
	add_child(fill)
	for z in range(-38,-28):
		for x in [-2,0,2]: box("Nav floor tile",Vector3(x,-.025,z+.5),Vector3(1.97,.05,.975),"floor")
	reflection(Vector3(0,1.1,-33),Vector3(7,2.2,10))

func seal_bay() -> void:
	var tween := create_tween()
	tween.tween_property(outer_door,"position:y",3.5,2.0)
	await tween.finished
	# Pressure transition is a prototype state change, not a gas-flow simulation.
	await get_tree().create_timer(1.0).timeout
