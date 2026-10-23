extends CanvasLayer
## Presentation advances a single Earth-frame time; all clocks/events derive from it.
signal closed
const Physics = preload("res://scripts/relativity.gd")
const DISTANCES := {"Proxima Centauri": 4.24, "Barnard's Star": 5.96, "Epsilon Eridani": 10.45}
const LETTERS := [
	[0.5, "Departure follow-up", "Earth control: your quarters have been sealed for your return. Send a status report when this reaches you."],
	[2.0, "New assignment", "Earth control: the navigation team has changed shifts and appointed a new mission coordinator. Your original flight plan remains on file."],
	[5.0, "Terminal works", "Earth control: reconstruction of your departure terminal has begun. The old arrivals hall is closing."],
	[10.0, "A decade at home", "Earth control: ten years since departure. A new intake of flight trainees is studying your expedition."],
	[15.0, "New arrivals hall", "Earth control: the replacement terminal is operational. Your return berth will be in the new hall."],
	[20.0, "Next generation", "Earth control: people born after your departure are joining the mission programme."],
	[30.0, "Long watch", "Earth control: the expedition remains active in our records. We are still listening."]]
var active := false
var mode := "preview"
var destination := ""
var beta := .8
var m: Dictionary
var earth := 0.0
var running := false
var rate := .1
var delivered: Dictionary = {}
var replies: Array = []
var log_lines: Array[String] = []
var root: PanelContainer
var heading: Label
var clocks: Label
var detail: Label
var timeline: ProgressBar
var inbox: RichTextLabel
var actions: HBoxContainer
var profiles: HBoxContainer
var pause_button: Button
var next_button: Button
var reply_button: Button

func _ready() -> void:
	layer = 10
	root = PanelContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 16
	root.offset_top = 16
	root.offset_right = -16
	root.offset_bottom = -16
	var style := StyleBoxFlat.new()
	style.bg_color = Color("0c1822")
	style.border_color = Color("70bdb5")
	style.set_border_width_all(2)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	root.add_theme_stylebox_override("panel", style)
	add_child(root)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	root.add_child(box)
	heading = label(box, 22)
	heading.add_theme_color_override("font_color", Color("a5ffdf"))
	clocks = label(box, 23)
	timeline = ProgressBar.new()
	timeline.show_percentage = false
	box.add_child(timeline)
	detail = label(box, 16)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	profiles = HBoxContainer.new()
	box.add_child(profiles)
	for speed in [.5, .8, .99]:
		button(profiles, "Cruise cap %.2fc" % speed, set_profile.bind(speed))
	inbox = RichTextLabel.new()
	inbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inbox.custom_minimum_size.y = 100
	inbox.scroll_following = true
	inbox.add_theme_font_size_override("normal_font_size", 16)
	box.add_child(inbox)
	var playback := HBoxContainer.new()
	box.add_child(playback)
	pause_button = button(playback, "Pause", toggle_pause)
	next_button = button(playback, "Next event", next_event)
	reply_button = button(playback, "Send status to Earth", send_reply)
	var speed_select := OptionButton.new()
	for speed in ["Playback: 0.02 Earth yr/s", "Playback: 0.10 Earth yr/s", "Playback: 0.50 Earth yr/s"]:
		speed_select.add_item(speed)
	speed_select.select(1)
	speed_select.item_selected.connect(func(i: int): rate = [.02, .1, .5][i])
	playback.add_child(speed_select)
	actions = HBoxContainer.new()
	box.add_child(actions)
	var foot := label(box, 13)
	foot.text = "MODEL / Flat spacetime • stationary Earth and destination • ideal 1 g propulsion • rounded distances\nNo fuel, gravity or stellar motion. Earth clock is a reference-frame calculation, not live news. Years = 365.25 days."
	root.hide()

func label(parent: Node, size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	parent.add_child(l)
	return l

func button(parent: Node, title: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = title
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func open(name_of_star: String) -> void:
	destination = name_of_star
	active = true
	root.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	reset()

func reset() -> void:
	earth = 0
	delivered.clear()
	replies.clear()
	log_lines.clear()
	running = false
	mode = "preview"
	m = Physics.mission(DISTANCES[destination], beta)
	log_lines.append("MISSION PREVIEW / Both clocks start at departure. The carrier accelerates at 1 g, coasts if distance allows, then brakes to rest. The scout shares this journey while docked.")
	log_lines.append("Earth messages and terminal changes in this slice are authored fictional events. No observations of actual societies at the destination are implied.")
	set_actions()
	refresh()

func set_profile(value: float) -> void:
	if mode != "preview": return
	beta = value
	reset()

func set_actions() -> void:
	for child in actions.get_children():
		actions.remove_child(child)
		child.queue_free()
	if mode == "preview":
		button(actions, "Depart on round trip", depart)
		button(actions, "Back to navigation", close)
	elif mode == "arrival":
		button(actions, "Return immediately", return_home.bind(0.0))
		button(actions, "Survey for 2 years, then return", return_home.bind(2.0))
	elif mode == "complete":
		button(actions, "Compare another flight profile", reset)
		button(actions, "Return to navigation room", close)

func depart() -> void:
	mode = "outbound"
	running = true
	log_lines.append("DEPARTURE / Earth +0.000 yr • ship +0.000 yr. Outbound course confirmed.")
	set_actions()
	refresh()

func return_home(stay: float) -> void:
	if mode != "arrival": return
	m = Physics.mission(DISTANCES[destination], beta, stay)
	mode = "inbound"
	running = true
	log_lines.append("MISSION DECISION / %s. Revised reunion: Earth +%.3f yr; ship +%.3f yr." % ["Two-year stationary survey, then return" if stay > 0 else "Return now", m.total, m.proper])
	set_actions()
	refresh()

func _process(delta: float) -> void:
	if active and running:
		advance(earth + delta * rate)

func toggle_pause() -> void:
	if mode in ["outbound", "inbound"]:
		running = not running
		refresh()

func advance(target: float) -> void:
	if mode not in ["outbound", "inbound"]: return
	var limit: float = m.leg.earth if mode == "outbound" else m.total
	var next_time := clampf(target, earth, limit)
	# All events crossed by compression/skipping are delivered in physical order.
	var events: Array = []
	for i in LETTERS.size():
		if delivered.has(i): continue
		var received := Physics.reception(m, LETTERS[i][0])
		if received <= next_time + 1e-9:
			events.append({"time": received, "letter": i})
	for i in replies.size():
		if not replies[i].arrived and replies[i].arrival <= next_time + 1e-9:
			events.append({"time": replies[i].arrival, "reply": i})
	events.sort_custom(func(a: Dictionary, b: Dictionary): return a.time < b.time)
	for event in events:
		if event.has("letter"):
			var i: int = event.letter
			delivered[i] = event.time
			log_lines.append("RECEIVED / %s\nEarth sent +%.3f yr → received Earth-frame +%.3f yr / ship +%.3f yr. Signal age %.3f yr.\n%s" % [LETTERS[i][1], LETTERS[i][0], event.time, Physics.at(m, event.time).tau, event.time - LETTERS[i][0], LETTERS[i][2]])
		else:
			replies[event.reply].arrived = true
			log_lines.append("SIGNAL MODEL / Your status reaches Earth at +%.3f yr. This is a calculated delivery event, not an acknowledgement received aboard." % event.time)
	earth = next_time
	if earth >= limit:
		running = false
		if mode == "outbound":
			mode = "arrival"
			log_lines.append("DESTINATION / At rest at %s. Stay two years to survey, or begin the return now. A stationary stay adds the same interval to both clocks in this model." % destination)
		else:
			mode = "complete"
			log_lines.append("EARTH REUNION / %.3f years passed on Earth. You experienced %.3f years. Earth aged %.3f years more than you.\n%s\nThese terminal changes are fictional scenario outcomes; the elapsed times come from your trajectory." % [m.total, m.proper, m.total - m.proper, earth_changes()])
		set_actions()
	refresh()

func earth_changes() -> String:
	if earth >= 20: return "The terminal has been replaced. People born after you left now work in the mission programme. Your original departure hall survives in the archive."
	if earth >= 15: return "The new arrivals hall is open. You return to a different terminal from the one you left."
	if earth >= 10: return "Your old arrivals hall is closed for reconstruction. A new generation of trainees has studied your departure."
	return "Your departure terminal is being rebuilt, and a different coordinator welcomes you home."

func next_event() -> void:
	if mode not in ["outbound", "inbound"]: return
	var target: float = m.leg.earth if mode == "outbound" else m.total
	for i in LETTERS.size():
		if not delivered.has(i):
			var t := Physics.reception(m, LETTERS[i][0])
			if t > earth + 1e-8: target = minf(target, t)
	for reply in replies:
		if not reply.arrived and reply.arrival > earth + 1e-8: target = minf(target, reply.arrival)
	if mode == "inbound" and earth < m.leg.earth + m.stay - 1e-8:
		target = minf(target, m.leg.earth + m.stay)
	running = false
	advance(target)

func send_reply() -> void:
	if mode not in ["outbound", "arrival", "inbound"]: return
	var state := Physics.at(m, earth)
	var arrives: float = earth + state.x
	replies.append({"sent": earth, "arrival": arrives, "arrived": false})
	log_lines.append("SENT / Status: Wayfarer operational. Ship +%.3f yr / Earth-frame +%.3f yr. Earth will receive at +%.3f yr after %.3f years of signal travel. No instant reply." % [state.tau, earth, arrives, state.x])
	refresh()

func refresh() -> void:
	var state := Physics.at(m, earth)
	var phase := mode.to_upper()
	if mode == "inbound" and earth < m.leg.earth + m.stay: phase = "SURVEY / AT REST"
	heading.text = "WAYFARER / %s / %s" % [destination.to_upper(), phase]
	clocks.text = "EARTH +%.3f years     |     SHIP +%.3f years" % [earth, state.tau]
	timeline.max_value = m.total
	timeline.value = earth
	detail.text = "Distance from Earth: %.3f ly • Cruise cap %.2fc (peak %.3fc)\nReunion forecast: Earth %.3f yr / ship %.3f yr • Difference %.3f yr" % [state.x, beta, m.leg.beta, m.total, m.proper, m.total - m.proper]
	if mode == "complete": detail.text += "\nHome again: %.3f more years passed on Earth than aboard." % (m.total - m.proper)
	profiles.visible = mode == "preview"
	pause_button.text = "Pause" if running else "Resume"
	pause_button.disabled = mode not in ["outbound", "inbound"]
	next_button.disabled = pause_button.disabled
	reply_button.disabled = mode not in ["outbound", "arrival", "inbound"]
	var new_text := "\n\n".join(log_lines)
	if inbox.text != new_text:
		inbox.text = new_text

func close() -> void:
	running = false
	active = false
	root.hide()
	closed.emit()
