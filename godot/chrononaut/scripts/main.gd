extends Node3D

const BERTH := Vector3(0, 2, 20)
const WALK_SPEED := 6.0 / 3.6
const RUN_SPEED := 12.0 / 3.6
var interior: Node3D
var ship: CharacterBody3D
var pilot: CharacterBody3D
var camera: Camera3D
var hud: Label
var comms: Label
var panel: PanelContainer
var stage := "flight"
var assist := true
var yaw := 0.0
var pitch := 0.0
var message := "PORT CONTROL / Approach Bay 01. Match alignment and reduce relative speed before docking."
var world: Node3D
var viewport: Viewport
var paused := true
var test_mode := false
var chosen_destination := "Proxima Centauri"
var journey_console: CanvasLayer

func _ready() -> void:
	test_mode = "--smoke-test" in OS.get_cmdline_user_args()
	viewport = get_viewport()
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.positional_shadow_atlas_size = 4096
	world = Node3D.new()
	add_child(world)
	interior = load("res://scripts/carrier_interior.gd").new()
	world.add_child(interior)
	var passage = load("res://scripts/corridor.gd").new()
	passage.integrated = true
	passage.position.z = -2
	world.add_child(passage)
	# Retain the Blender exterior only; old rooms and collisions are not instantiated.
	var exterior: Node3D = load("res://assets/carrier.glb").instantiate()
	for part in exterior.get_children():
		if not (str(part.name).begins_with("Armoured") or str(part.name).begins_with("Orange service") or str(part.name).begins_with("Hull radiator") or str(part.name).begins_with("Habitat") or str(part.name).begins_with("Continuous") or str(part.name).begins_with("Drive")):
			exterior.remove_child(part)
			part.queue_free()
	exterior.scale=Vector3(.55,.55,.7)
	set_exterior_layer(exterior)
	world.add_child(exterior)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("080f21")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("8daeb5")
	env.environment.ambient_light_energy = .12
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35,-30,0)
	sun.light_energy = .6
	sun.shadow_enabled = true
	sun.light_cull_mask = 2
	world.add_child(sun)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var star_material := StandardMaterial3D.new()
	star_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	star_material.albedo_color = Color("b9d4df")
	for i in 280:
		var star := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = rng.randf_range(.4,1.2)
		mesh.height = mesh.radius*2
		mesh.radial_segments = 4
		mesh.rings = 2
		star.mesh = mesh
		star.material_override = star_material
		star.position = Vector3(rng.randf_range(-1,1),rng.randf_range(-1,1),rng.randf_range(-1,1)).normalized()*650
		world.add_child(star)
	ship = CharacterBody3D.new()
	ship.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	world.add_child(ship)
	ship.position = Vector3(0,2,90)
	ship.add_child(load("res://assets/scout.glb").instantiate())
	set_exterior_layer(ship)
	var hull := CollisionShape3D.new()
	var hull_shape := BoxShape3D.new()
	hull_shape.size = Vector3(7.8,2.8,7.5)
	hull.shape = hull_shape
	ship.add_child(hull)
	pilot = CharacterBody3D.new()
	pilot.collision_layer=0
	pilot.collision_mask=0
	world.add_child(pilot)
	var capsule := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = .32
	capsule_shape.height = 1.75
	capsule.shape = capsule_shape
	capsule.position.y = .875
	pilot.add_child(capsule)
	pilot.position = Vector3(5,.08,20)
	camera = Camera3D.new()
	camera.far = 1000
	camera.fov = 74
	world.add_child(camera)
	camera.current = true
	sign_text("WAYFARER / BAY 01",Vector3(0,6,36.2),.014)
	sign_text("BERTH / SLOW BELOW 2 m/s",Vector3(0,4.3,20),.006)
	build_ui()
	journey_console = preload("res://scripts/journey_console.gd").new()
	add_child(journey_console)
	journey_console.closed.connect(func():
		stage = "complete"
		message = "NAVIGATION / Journey console ready. E to plan another expedition."
		resume())
	update_camera()
	if "--navigation" in OS.get_cmdline_user_args():
		start_at_navigation()
	if "--journey-test" in OS.get_cmdline_user_args():
		run_journey_test()
	if test_mode:
		paused = false
		panel.hide()
		run_test()

func vec(a: Array) -> Vector3:
	return Vector3(a[0],a[1],a[2])

func set_exterior_layer(node: Node) -> void:
	if node is MeshInstance3D: node.layers=2
	for child in node.get_children(): set_exterior_layer(child)

func sign_text(words: String, pos: Vector3, pixel: float) -> void:
	var label := Label3D.new()
	label.text = words
	label.position = pos
	label.font_size = 48
	label.pixel_size = pixel
	label.modulate = Color("a5ffdf")
	label.outline_size = 0
	world.add_child(label)

func build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	for rect in [Rect2(12,12,936,100),Rect2(12,432,936,96)]:
		var backing := ColorRect.new()
		backing.position = rect.position
		backing.size = rect.size
		backing.color = Color(.02,.04,.07,.82)
		backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(backing)
	hud = Label.new()
	hud.position = Vector2(24,20)
	hud.add_theme_font_size_override("font_size",18)
	hud.add_theme_color_override("font_color",Color("a5ffdf"))
	layer.add_child(hud)
	comms = Label.new()
	comms.position = Vector2(24,442)
	comms.size = Vector2(912,90)
	comms.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	comms.add_theme_font_size_override("font_size",17)
	layer.add_child(comms)
	panel = PanelContainer.new()
	panel.position = Vector2(210,110)
	panel.size = Vector2(540,320)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("101e2b")
	panel_style.border_color = Color("4d9c90")
	panel_style.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel",panel_style)
	layer.add_child(panel)
	show_menu("CHRONONAUT / WELCOME ABOARD", "Fly the Minnow into Wayfarer's open bay.\nBrake near the berth, dock, then walk to navigation.\n\nW/S thrust   A/D strafe   Space/Ctrl rise/lower\nMouse steer   Shift brake   F flight assist\nE dock / interact   R recover   Esc pause\n\nOn foot: walk 6 km/h, Shift run 12 km/h.", "Begin approach", resume)
	var start_button := Button.new()
	start_button.text = "Start in navigation / round trip"
	start_button.pressed.connect(start_at_navigation)
	panel.get_child(0).get_child(0).add_child(start_button)

func start_at_navigation() -> void:
	stage = "walk"
	ship.position = BERTH
	ship.velocity = Vector3.ZERO
	interior.outer_door.position.y = 3.5
	pilot.collision_layer = 1
	pilot.collision_mask = 1
	pilot.position = Vector3(0, .08, -32.5)
	pilot.velocity = Vector3.ZERO
	yaw = 0
	pitch = 0
	message = "NAVIGATION / Press E at the console to plan a round trip."
	resume()

func show_menu(title: String, body: String, button_text: String, action: Callable) -> void:
	for child in panel.get_children():
		panel.remove_child(child)
		child.queue_free()
	var margin := MarginContainer.new()
	for side in ["left","top","right","bottom"]:
		margin.add_theme_constant_override("margin_"+side,24)
	panel.add_child(margin)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation",16)
	margin.add_child(list)
	var title_label := Label.new()
	title_label.text = title
	title_label.add_theme_color_override("font_color",Color("a5ffdf"))
	list.add_child(title_label)
	var body_label := Label.new()
	body_label.text = body
	list.add_child(body_label)
	var button := Button.new()
	button.text = button_text
	button.pressed.connect(action)
	list.add_child(button)
	panel.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	paused = true

func resume() -> void:
	paused = false
	panel.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if journey_console != null and journey_console.active:
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			journey_console.toggle_pause()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if paused: resume()
			else: show_menu("SIMULATION PAUSED", "WASD move   Mouse look   E interact\nSpace/Ctrl altitude   Shift brake/run\nF flight assist   R recover to checkpoint", "Resume", resume)
		if paused: return
		if event.keycode == KEY_F: assist = not assist
		if event.keycode == KEY_R: recover()
		if event.keycode == KEY_E: interact()
	if event is InputEventMouseMotion and not paused:
		yaw -= event.relative.x*.0025
		pitch = clampf(pitch-event.relative.y*.0025,-1.2,1.2)

func key(code: int) -> float:
	return 1.0 if Input.is_physical_key_pressed(code) else 0.0

func _physics_process(delta: float) -> void:
	if not paused and not test_mode:
		if stage == "flight":
			ship.rotation = Vector3(pitch,yaw,0)
			flight_step(Vector3(key(KEY_D)-key(KEY_A),key(KEY_SPACE)-key(KEY_CTRL),key(KEY_S)-key(KEY_W)),key(KEY_SHIFT)>0,delta)
		elif stage == "walk" or stage == "complete":
			walk_step(Vector3(key(KEY_D)-key(KEY_A),0,key(KEY_S)-key(KEY_W)),delta,key(KEY_SHIFT)>0)
	update_camera()
	var objective := "01 / ENTER BAY & DOCK"
	var status := "Berth %.0f m   Relative speed %.1f m/s   Assist %s" % [ship.position.distance_to(BERTH),ship.velocity.length(),"ON" if assist else "OFF"]
	if stage == "docked":
		objective = "02 / E TO LEAVE THE MINNOW"
		status = "Docking clamps secured. Ready to disembark."
	elif stage == "sealing":
		objective = "02 / SECURING BAY"
		status = "Outer door closing. Wait for transfer clearance."
	elif stage == "walk" or stage == "complete":
		objective = "03 / WALK TO NAVIGATION" if stage == "walk" else "NAVIGATION / PLAN AN EXPEDITION"
		status = "Follow NAVIGATION signs. E at the console. Walk 6 / run 12 km/h."
	hud.text = "CHRONONAUT     /     WAYFARER\n"+objective+"\n"+status
	comms.text = message+"\n"+("E: dock available" if can_dock() else "E interact   /   Esc pause   /   R recover")

func flight_step(thrust: Vector3, brake: bool, delta: float) -> void:
	ship.velocity += ship.basis*thrust.limit_length()*10*delta
	if brake: ship.velocity = ship.velocity.move_toward(Vector3.ZERO,22*delta)
	elif assist and thrust.length()<.1: ship.velocity = ship.velocity.move_toward(Vector3.ZERO,6*delta)
	ship.velocity = ship.velocity.limit_length(22)
	ship.move_and_slide()
	if ship.get_slide_collision_count()>0:
		message = "PORT CONTROL / Hull contact detected. Reduce thrust and check clearance."
	if ship.position.length()>1200: recover()

func walk_step(direction: Vector3, delta: float, fast := false) -> void:
	var motion := Basis(Vector3.UP,yaw)*direction.normalized()*(RUN_SPEED if fast else WALK_SPEED)
	pilot.velocity.x = move_toward(pilot.velocity.x,motion.x,18*delta)
	pilot.velocity.z = move_toward(pilot.velocity.z,motion.z,18*delta)
	pilot.velocity.y -= 9.8*delta
	pilot.move_and_slide()
	if pilot.position.y < -10: recover()

func can_dock() -> bool:
	return stage == "flight" and ship.position.distance_to(BERTH)<5 and ship.velocity.length()<2 and (-ship.basis.z).dot(Vector3.FORWARD)>.94

func interact() -> void:
	if stage == "flight":
		if can_dock():
			stage = "docking"
			ship.velocity = Vector3.ZERO
			var tween := create_tween().set_parallel(true)
			tween.tween_property(ship,"position",BERTH,1.5)
			tween.tween_property(ship,"rotation",Vector3.ZERO,1.5)
			tween.finished.connect(secure_bay)
			message = "DOCKING CONTROL / Capture sequence engaged. Wait for bay closure before disembarking."
		else: message = "DOCKING CONTROL / Approach within 5 m, below 2 m/s, facing toward navigation."
	elif stage == "docked":
		stage = "walk"
		pilot.collision_layer=1
		pilot.collision_mask=1
		yaw = 0
		pitch = 0
		message = "SHIP SYSTEMS / Follow the marked corridor to flight operations."
	elif stage == "walk" or stage == "complete":
		if pilot.position.distance_to(Vector3(0,0,-35))<2.7:
			show_destinations()

func secure_bay() -> void:
	stage="sealing"
	message="BAY CONTROL / Closing outer door. Simulated pressure equalisation in progress."
	await interior.seal_bay()
	stage="docked"
	message="BAY CONTROL / Bay secured. Press E to disembark and proceed to navigation."

func show_destinations() -> void:
	show_menu("NAVIGATION / DESTINATION SELECTION", "Choose a nearby star for a complete round trip.\nDistances are rounded catalogue values.\n\nPreview Earth and ship clocks before departure.", "Proxima Centauri / 4.24 light-years", func(): choose("Proxima Centauri"))
	var list: VBoxContainer = panel.get_child(0).get_child(0)
	for destination in [["Barnard's Star", "5.96"],["Epsilon Eridani", "10.45"]]:
		var button := Button.new()
		button.text = destination[0]+" / "+destination[1]+" light-years"
		button.pressed.connect(choose.bind(destination[0]))
		list.add_child(button)

func choose(destination: String) -> void:
	chosen_destination = destination
	stage = "complete"
	paused = true
	panel.hide()
	journey_console.open(destination)

func finish() -> void:
	stage = "complete"
	message = "COURSE FILED / "+chosen_destination+". Explore freely, or R to return to the bay."
	resume()

func recover() -> void:
	if stage == "flight":
		ship.position = Vector3(0,2,70)
		ship.velocity = Vector3.ZERO
	else:
		pilot.position = Vector3(5,.08,20)
		pilot.velocity = Vector3.ZERO
	yaw = 0
	pitch = 0

func update_camera() -> void:
	if stage in ["flight","docking","sealing","docked"]:
		camera.position = ship.position+ship.basis*Vector3(0,1.8,9)
		camera.look_at(ship.position-ship.basis.z*15)
	else:
		camera.position = pilot.position+Vector3(0,1.7,0)
		camera.rotation = Vector3(pitch,yaw,0)

func run_test() -> void:
	await get_tree().physics_frame
	await capture("approach")
	# Traverse using the real movement/collision functions, not stage injection.
	for i in 1200:
		var distance := ship.position.z-BERTH.z
		flight_step(Vector3(0,0,-1) if distance>12 else Vector3.ZERO,distance<=12,1.0/60)
		await get_tree().physics_frame
		if can_dock(): break
	assert(can_dock(),"Flight could not reach docking envelope")
	ship.velocity = Vector3(0,0,-3)
	assert(not can_dock(),"Unsafe approach speed accepted")
	ship.velocity = Vector3.ZERO
	ship.rotation.y = PI
	assert(not can_dock(),"Backwards docking accepted")
	ship.rotation.y = 0
	interact()
	interact()
	assert(stage=="docking","Disembarkation allowed before bay closure")
	await get_tree().create_timer(5.5).timeout
	assert(stage=="docked")
	assert(absf(interior.outer_door.position.y-3.5)<.01,"Outer door did not close")
	interact()
	assert(stage=="walk")
	await capture("hangar")
	for target in [Vector3(5,0,4),Vector3(0,0,4),Vector3(0,0,-12),Vector3(0,0,-29),Vector3(0,0,-32.5)]:
		for i in 1500:
			var direction: Vector3 = target-pilot.position
			direction.y=0
			if direction.length()<.2: break
			walk_step(direction,1.0/60,true)
			await get_tree().physics_frame
		assert(Vector2(pilot.position.x-target.x,pilot.position.z-target.z).length()<.3,"Connected walking route blocked")
		if target.z==-12: await capture("connected-corridor")
	assert(pilot.position.z < -32,"Navigation room unreachable")
	interact()
	assert(paused,"Console did not activate")
	await capture("destination-menu")
	choose("Epsilon Eridani")
	assert(stage=="complete")
	assert(chosen_destination=="Epsilon Eridani")
	print("SMOKE PASS: flight -> low-speed docking -> disembark -> collision walk -> navigation")
	await capture("navigation")
	get_tree().quit()

func capture(image_name: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://tests/"+image_name+".png")

func run_journey_test() -> void:
	start_at_navigation()
	interact()
	assert(paused, "Navigation console unreachable from start")
	choose("Proxima Centauri")
	assert(journey_console.active)
	await capture("journey-preview")
	journey_console.depart()
	journey_console.next_event()
	assert(journey_console.delivered.size() == 1, "First signal not delivered")
	journey_console.send_reply()
	await capture("journey-message")
	journey_console.advance(journey_console.m.total)
	assert(journey_console.mode == "arrival", "Outbound skip bypassed destination decision")
	var original_total: float = journey_console.m.total
	journey_console.return_home(2.0)
	assert(absf(journey_console.m.total - original_total - 2) < 1e-8)
	journey_console.advance(journey_console.m.total)
	assert(journey_console.mode == "complete")
	assert(journey_console.replies[0].arrived)
	await capture("journey-reunion")
	# Compression must not change receptions or the result, including immediate return.
	journey_console.reset()
	journey_console.depart()
	journey_console.advance(journey_console.m.leg.earth)
	journey_console.return_home(0.0)
	journey_console.advance(journey_console.m.total)
	assert(absf(journey_console.earth - original_total) < 1e-8)
	var direct_deliveries: Dictionary = journey_console.delivered.duplicate()
	journey_console.reset()
	journey_console.depart()
	journey_console.toggle_pause()
	var before: float = journey_console.earth
	journey_console._process(10.0)
	assert(journey_console.earth == before, "Paused clock advanced")
	while journey_console.mode == "outbound":
		journey_console.advance(journey_console.earth + .017)
	journey_console.return_home(0.0)
	while journey_console.mode == "inbound":
		journey_console.advance(journey_console.earth + .017)
	assert(journey_console.delivered == direct_deliveries, "Compression changed signal delivery")
	journey_console.close()
	assert(not paused and stage == "complete")
	print("JOURNEY PASS: navigation -> preview -> delayed signal -> reply -> survey choice -> Earth reunion -> navigation")
	get_tree().quit()
