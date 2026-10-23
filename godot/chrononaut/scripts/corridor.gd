extends Node3D
const WALK_SPEED := 6.0 / 3.6
const RUN_SPEED := 12.0 / 3.6
# ISS SSLA general illumination reference: 4500 K. Display-white-balanced approximation,
# not a calibrated spectral simulation (NASA NTRS 20160005080).
const TASK_WHITE := Color(1.0, .96, .90)
var mesh_cache: Dictionary = {}
var integrated := false
## Standalone material/lighting study. Fixed local gravity is an art-test convention.
var player: CharacterBody3D
var camera: Camera3D
var overlay: Label
var menu: PanelContainer
var yaw := 0.0
var pitch := 0.0
var active := false
var testing := false
var elapsed := 0.0
var frame_total := 0.0
var frame_count := 0
var mats: Dictionary = {}

func material(id: String, color: Color, metal: float, rough: float, texture_scale: float = 8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metal
	m.roughness = rough
	var noise := FastNoiseLite.new()
	noise.seed = 18
	noise.frequency = .07
	var tex := NoiseTexture2D.new()
	tex.width = 256
	tex.height = 256
	tex.noise = noise
	tex.as_normal_map = true
	tex.bump_strength = .15
	tex.generate_mipmaps = true
	m.normal_enabled = true
	m.normal_texture = tex
	m.normal_scale = .018 if metal>.6 else .025
	m.uv1_scale = Vector3.ONE*texture_scale
	# Subtle manufactured surface variation, with deterministic scuffing and grain.
	var surface := Image.create(256,256,false,Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 47
	for y in 256:
		for x in 256:
			var value := rng.randf_range(.94,1.0)
			if id=="floor":
				var dx := x%32
				var dy := y%32
				var ridge := absf(float(dx-dy))<2 and dx>6 and dx<25
				value = rng.randf_range(.7,.84) if not ridge else 1.2
			surface.set_pixel(x,y,Color(value,value,value))
	for i in 100:
		var x := rng.randi_range(0,250)
		var y := rng.randi_range(0,255)
		for dx in rng.randi_range(2,6):
			surface.set_pixel(x+dx,y,Color(.68,.68,.68))
	surface.generate_mipmaps()
	m.albedo_texture=ImageTexture.create_from_image(surface)
	if metal>.6:
		var brushed := Image.create(256,256,false,Image.FORMAT_RGB8)
		for y in 256:
			var grain := rng.randf_range(.8,1.0)
			for x in 256:
				brushed.set_pixel(x,y,Color(grain,grain,grain))
		brushed.generate_mipmaps()
		m.roughness_texture=ImageTexture.create_from_image(brushed)
		m.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mats[id] = m
	return m

func box(id: String, p: Vector3, size: Vector3, mat: String, solid := false, roll := 0.0) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.name = id
	mesh.mesh = bevel_mesh(size)
	mesh.material_override = mats[mat]
	mesh.position = p
	mesh.rotation.z = roll
	add_child(mesh)
	if solid:
		var body := StaticBody3D.new()
		mesh.add_child(body)
		var collision := CollisionShape3D.new()
		var bounds := BoxShape3D.new()
		bounds.size = size
		collision.shape = bounds
		body.add_child(collision)
	return mesh

func bevel_mesh(size: Vector3) -> Mesh:
	var cache_key := str(size)
	if mesh_cache.has(cache_key): return mesh_cache[cache_key]
	var half := size*.5
	var bevel := minf(.045,minf(size.x,minf(size.y,size.z))*.18)
	var inner := half-Vector3.ONE*bevel
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Six broad faces, twelve bevel strips, eight clipped corners.
	for axis in 3:
		var u := (axis+1)%3
		var v := (axis+2)%3
		for sign_value in [-1,1]:
			var points: Array[Vector3] = []
			for pair in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
				var p := Vector3.ZERO
				p[axis]=half[axis]*sign_value
				p[u]=inner[u]*pair.x
				p[v]=inner[v]*pair.y
				points.append(p)
			var normal := Vector3.ZERO
			normal[axis]=sign_value
			mesh_face(surface,points,normal)
		for su in [-1,1]:
			for sv in [-1,1]:
				var points: Array[Vector3] = []
				for pair in [Vector2(-1,0),Vector2(1,0),Vector2(1,1),Vector2(-1,1)]:
					var p := Vector3.ZERO
					p[axis]=inner[axis]*pair.x
					p[u]=(half[u] if pair.y==0 else inner[u])*su
					p[v]=(inner[v] if pair.y==0 else half[v])*sv
					points.append(p)
				var normal := Vector3.ZERO
				normal[u]=su
				normal[v]=sv
				mesh_face(surface,points,normal.normalized())
	for sx in [-1,1]:
		for sy in [-1,1]:
			for sz in [-1,1]:
				var signs := Vector3(sx,sy,sz)
				var points: Array[Vector3] = []
				for axis in 3:
					var p := inner*signs
					p[axis]=half[axis]*signs[axis]
					points.append(p)
				mesh_face(surface,points,signs.normalized())
	surface.generate_tangents()
	var result := surface.commit()
	mesh_cache[cache_key]=result
	return result

func mesh_face(surface: SurfaceTool, points: Array[Vector3], normal: Vector3) -> void:
	if (points[1]-points[0]).cross(points[2]-points[0]).dot(normal)>0: points.reverse()
	for i in range(1,points.size()-1):
		for p in [points[0],points[i],points[i+1]]:
			surface.set_normal(normal)
			var abs_n := normal.abs()
			var uv := Vector2(p.x,p.z)
			if abs_n.x>abs_n.y and abs_n.x>abs_n.z: uv=Vector2(p.z,p.y)
			elif abs_n.z>abs_n.y: uv=Vector2(p.x,p.y)
			surface.set_uv(uv)
			surface.add_vertex(p)

func pipe(p: Vector3, length: float, radius: float, mat: String, along_z := true) -> void:
	var instance := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius=radius
	cylinder.bottom_radius=radius
	cylinder.height=length
	cylinder.radial_segments=12
	instance.mesh=cylinder
	instance.material_override=mats[mat]
	instance.position=p
	if along_z: instance.rotation.x=PI/2
	add_child(instance)

func sign_label(words: String, pos: Vector3, scale_px: float, color := Color("bacbcf"), turn := 0.0) -> void:
	var label := Label3D.new()
	label.text = words
	label.font_size = 64
	label.pixel_size = scale_px
	label.outline_size = 0
	label.modulate = color
	label.position = pos
	label.rotation.y = turn
	add_child(label)

func _ready() -> void:
	testing = "--corridor-test" in OS.get_cmdline_user_args()
	get_viewport().msaa_3d = Viewport.MSAA_4X
	get_viewport().positional_shadow_atlas_size = 4096
	configure_materials()
	if not integrated:
		var env := WorldEnvironment.new()
		env.environment = Environment.new()
		env.environment.background_mode = Environment.BG_COLOR
		env.environment.background_color = Color("101923")
		env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.environment.ambient_light_color = Color("9dabb8")
		env.environment.ambient_light_energy = .12
		add_child(env)
	# Clear walking envelope: 1.8 m wide x 2.2 m high; 28 m between end walls.
	# Fittings are recessed beyond that envelope, not scaled with the player.
	box("Pressure deck",Vector3(0,-.15,-12),Vector3(2.4,.3,28.6),"rubber",true)
	box("Ceiling",Vector3(0,2.3,-12),Vector3(2.4,.2,28.6),"ceramic",true)
	for side in [-1,1]:
		box("Pressure wall",Vector3(side*1.12,1.1,-12),Vector3(.2,2.2,28.6),"rubber",true)
		pipe(Vector3(side*.96,1.02,-12),27.8,.035,"amber")
		box("Floor boundary",Vector3(side*.73,.006,-12),Vector3(.025,.012,27.8),"amber")
		pipe(Vector3(side*.98,2.08,-12),27.8,.035,"silver")
	# Panels remain manageable sizes while structural ribs repeat every six metres.
	for bay in 14:
		var z := 1.0-bay*2.0
		for side in [-1,1]:
			box("Wall panel",Vector3(side*1.03,1.1,z),Vector3(.1,2.16,1.96),"ceramic")
			for height in [.65,1.65]:
				box("Panel joint",Vector3(side*.974,height,z),Vector3(.008,.012,1.94),"frame")
			box("Service identity strip",Vector3(side*.969,1.86,z+.35),Vector3(.012,.07,.5),"frame")
			for offset in [-.85,.85]:
				for height in [.18,1.98]:
					box("Captive fastener",Vector3(side*.967,height,z+offset),Vector3(.015,.026,.026),"silver")
			if bay%3==1:
				box("Recessed equipment frame",Vector3(side*.956,1.36,z),Vector3(.04,.65,.9),"frame",true)
				box("Equipment cover",Vector3(side*.93,1.36,z),Vector3(.018,.55,.8),"floor")
				box("Equipment latch",Vector3(side*.912,1.36,z+.3),Vector3(.02,.14,.035),"silver")
			if bay%2==0:
				box("Vent backing",Vector3(side*.971,.36,z),Vector3(.018,.28,.8),"rubber")
				for louver in 6:
					box("Vent blade",Vector3(side*.947,.36,z-.32+louver*.12),Vector3(.04,.22,.025),"silver")
			box("Foot light bezel",Vector3(side*.956,.16,z),Vector3(.06,.09,.42),"frame")
			box("Foot light",Vector3(side*.92,.16,z),Vector3(.012,.027,.3),"warm")
		box("Ceiling panel",Vector3(0,2.24,z),Vector3(1.96,.08,1.96),"ceramic")
		for section in 2:
			var floor_z := z+.5-section
			box("Deck tile",Vector3(0,-.025,floor_z),Vector3(1.4,.05,.975),"floor")
			for lane in [-1,1]:
				box("Floor grate",Vector3(lane*.84,-.02,floor_z),Vector3(.15,.04,.975),"frame")
				for slot in 6:
					box("Grate slot",Vector3(lane*.84,.004,floor_z-.4+slot*.14),Vector3(.12,.008,.035),"rubber")
	for frame_z in [2.0,-4.0,-10.0,-16.0,-22.0]:
		for side in [-1,1]:
			box("Structural upright",Vector3(side*.98,1.1,frame_z),Vector3(.16,2.2,.17),"frame",true)
			box("Rib face",Vector3(side*.92,1.1,frame_z),Vector3(.04,2.2,.24),"silver")
			for height in [.2,2.0]:
				box("Rib gusset",Vector3(side*.97,height,frame_z),Vector3(.14,.18,.3),"frame")
		box("Structural lintel",Vector3(0,2.28,frame_z),Vector3(2.12,.16,.2),"frame",true)
		box("Lintel face",Vector3(0,2.225,frame_z),Vector3(1.8,.05,.24),"silver")
	# More compact luminaires and shorter-range light for the human-scale passage.
	for bay in 9:
		var z := .5-bay*3.0
		box("Luminaire housing",Vector3(0,2.25,z),Vector3(.7,.1,.5),"frame")
		box("Diffuser",Vector3(0,2.19,z),Vector3(.55,.01,.35),"warm")
		var light := SpotLight3D.new()
		light.position=Vector3(0,2.17,z)
		light.rotation.x=-PI/2
		light.light_color=TASK_WHITE
		light.light_energy=1.1
		light.spot_range=3.8
		light.spot_angle=70
		light.spot_attenuation=.7
		light.shadow_enabled=true
		light.shadow_bias=.025
		light.shadow_normal_bias=.15
		light.light_size=.06
		add_child(light)
		var bounce := OmniLight3D.new()
		bounce.position=Vector3(0,.7,z)
		bounce.omni_range=2.6
		bounce.light_color=Color(.83,.9,1)
		bounce.light_energy=.1
		add_child(bounce)
	for z in ([] if integrated else [2.15,-26.15]):
		box("End bulkhead",Vector3(0,1.1,z),Vector3(2.4,2.4,.3),"frame",true)
		var face_z: float = z+(.16 if z<0 else -.16)
		for side in [-1,1]:
			box("Door leaf",Vector3(side*.36,1.0,face_z),Vector3(.71,2.0,.02),"ceramic")
		box("Door status",Vector3(0,2.08,face_z),Vector3(.5,.025,.02),"green")
	if not integrated:
		sign_label("FLIGHT OPERATIONS",Vector3(0,1.85,-25.975),.0018,Color("46515a"))
	if not integrated:
		sign_label("02",Vector3(0,1.35,-25.975),.004,Color("46515a"))
	if not integrated:
		sign_label("PRESSURE SEALED",Vector3(0,.9,-25.975),.0013,Color("46515a"))
	box("Recessed systems console",Vector3(.966,1.4,-17),Vector3(.1,.6,.9),"frame",true)
	box("Console face",Vector3(.91,1.4,-17),Vector3(.012,.48,.78),"screen")
	for i in 5:
		box("Console indicator",Vector3(.9,1.54-i*.06,-17),Vector3(.008,.012,.5-i*.06),"cool")
	var fill := OmniLight3D.new()
	fill.position=Vector3(.75,1.4,-17)
	fill.light_color=Color(.45,.7,1)
	fill.light_energy=.12
	fill.omni_range=1.4
	add_child(fill)
	for z in [-2,-12,-22]:
		var probe := ReflectionProbe.new()
		probe.position=Vector3(0,1.1,z)
		probe.size=Vector3(2.05,2.2,12)
		probe.interior=true
		probe.box_projection=true
		probe.intensity=.85
		add_child(probe)
	sign_label("WAYFARER / TRANSFER 02",Vector3(-.965,1.7,-9),.0015,Color("303e47"),PI/2)
	if integrated:
		set_process(false)
		set_physics_process(false)
		set_process_unhandled_input(false)
		return
	player = CharacterBody3D.new()
	add_child(player)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = .32
	capsule.height = 1.75
	collision.shape = capsule
	collision.position.y = .875
	player.add_child(collision)
	player.position = Vector3(0,.08,.6)
	camera = Camera3D.new()
	camera.position.y = 1.7
	camera.fov = 74
	player.add_child(camera)
	camera.current = true
	build_ui()
	if testing:
		menu.hide()
		run_test()

func build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	overlay = Label.new()
	overlay.position = Vector2(22,18)
	overlay.add_theme_font_size_override("font_size",16)
	overlay.add_theme_color_override("font_shadow_color",Color.BLACK)
	overlay.add_theme_constant_override("shadow_offset_x",1)
	overlay.add_theme_constant_override("shadow_offset_y",1)
	layer.add_child(overlay)
	menu = PanelContainer.new()
	menu.position = Vector2(245,155)
	menu.custom_minimum_size = Vector2(470,230)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("101b25")
	style.content_margin_left=24
	style.content_margin_top=22
	style.content_margin_right=24
	style.content_margin_bottom=22
	menu.add_theme_stylebox_override("panel",style)
	layer.add_child(menu)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation",16)
	menu.add_child(list)
	var label := Label.new()
	label.text="CHRONONAUT / CORRIDOR STUDY\n\nBevelled metal. White operational lighting.\nISS reference: 4500 K general illumination.\n\nWASD walk 6 km/h   Shift run 12 km/h\nMouse look   Esc pause   R reset\n\nEnd doors remain sealed."
	list.add_child(label)
	var button := Button.new()
	button.text="Walk through corridor"
	button.pressed.connect(func(): active=true; menu.hide(); Input.mouse_mode=Input.MOUSE_MODE_CAPTURED)
	list.add_child(button)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:
			active=not active
			menu.visible=not active
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if active else Input.MOUSE_MODE_VISIBLE
		if event.keycode==KEY_R:
			player.position=Vector3(0,.08,.6)
			player.velocity=Vector3.ZERO
			yaw=0
			pitch=0
	if event is InputEventMouseMotion and active:
		yaw-=event.relative.x*.002
		pitch=clampf(pitch-event.relative.y*.002,-1.3,1.3)

func key(code: int) -> float:
	return 1.0 if Input.is_physical_key_pressed(code) else 0.0

func walk(direction: Vector3, delta: float, speed: float) -> void:
	var movement := Basis(Vector3.UP,yaw)*direction.normalized()*speed
	player.velocity.x=move_toward(player.velocity.x,movement.x,18*delta)
	player.velocity.z=move_toward(player.velocity.z,movement.z,18*delta)
	player.velocity.y-=9.8*delta
	player.move_and_slide()

func _physics_process(delta: float) -> void:
	if active and not testing:
		walk(Vector3(key(KEY_D)-key(KEY_A),0,key(KEY_S)-key(KEY_W)),delta,RUN_SPEED if key(KEY_SHIFT)>0 else WALK_SPEED)
	player.rotation.y=yaw
	camera.rotation.x=pitch

func _process(delta: float) -> void:
	elapsed+=delta
	if elapsed>2:
		frame_total+=delta
		frame_count+=1
	overlay.text="CHRONONAUT  /  MATERIAL & LIGHTING STUDY\nWASD move   Mouse look   Esc pause   R reset\n%.0f FPS  |  Native 3D + 4x MSAA" % Engine.get_frames_per_second()

func capture(file_name: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://tests/"+file_name+".png")

func run_test() -> void:
	await get_tree().create_timer(3).timeout
	await capture("corridor-entry")
	# Verify steady-state travel after initial acceleration using the real controller.
	for speed in [WALK_SPEED,RUN_SPEED]:
		player.position=Vector3(0,.08,.6)
		player.velocity=Vector3.ZERO
		for i in 30:
			walk(Vector3.FORWARD,1.0/60,speed)
			await get_tree().physics_frame
		var start_z := player.position.z
		for i in 120:
			walk(Vector3.FORWARD,1.0/60,speed)
			await get_tree().physics_frame
		var measured := (start_z-player.position.z)/2.0
		assert(absf(measured-speed)<.02,"Measured speed differs from requested speed")
		print("SPEED PASS: %.4f m/s measured, %.4f m/s requested" % [measured,speed])
	player.position=Vector3(0,.08,.6)
	player.velocity=Vector3.ZERO
	for i in 600:
		walk(Vector3.FORWARD,1.0/60,WALK_SPEED)
		await get_tree().physics_frame
	assert(player.position.z < -15,"Corridor path blocked")
	yaw=-.5
	await capture("corridor-materials")
	yaw=0
	for i in 350:
		walk(Vector3.FORWARD,1.0/60,RUN_SPEED)
		await get_tree().physics_frame
	assert(player.position.z > -26,"End bulkhead collision failed")
	assert(player.position.z < -24,"End of corridor unreachable")
	for i in 140:
		walk(Vector3.LEFT,1.0/60,RUN_SPEED)
		await get_tree().physics_frame
	assert(player.position.x > -.71,"Side wall collision failed")
	yaw=PI
	await capture("corridor-return")
	# Check the tighter route at both sides, including every structural rib and console.
	for lane in [-.5,.5]:
		player.position=Vector3(lane,.08,.6)
		player.velocity=Vector3.ZERO
		yaw=0
		for i in 540:
			walk(Vector3.FORWARD,1.0/60,RUN_SPEED)
			await get_tree().physics_frame
		assert(player.position.z < -25,"Narrow corridor side route blocked")
	print("CORRIDOR PASS: entrance-to-end traversal; end and side collisions. Mean render frame %.1f ms" % (1000*frame_total/maxi(frame_count,1)))
	get_tree().quit()

func configure_materials() -> void:
	material("ceramic",Color("b5bfc3"),.05,.42,1)
	material("frame",Color("677987"),.8,.29,1)
	material("floor",Color("65717a"),.7,.38,2)
	material("rubber",Color("141e24"),.05,.86)
	material("silver",Color("aab6bf"),.95,.23,1)
	material("amber",Color("c89948"),.45,.5)
	material("screen",Color("1e505a"),.3,.25)
	for pair in [["warm",TASK_WHITE],["cool",Color(.48,.74,1)],["green",Color(.36,.85,.7)]]:
		var lamp := StandardMaterial3D.new()
		lamp.albedo_color = pair[1]
		lamp.emission_enabled = true
		lamp.emission = pair[1]
		lamp.emission_energy_multiplier = 1.8
		mats[pair[0]] = lamp
