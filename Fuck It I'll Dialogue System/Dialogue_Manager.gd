extends Node

@onready var dialogue_ui = preload("res://addons/Fuck It I'll Dialogue System/DialogBox.tscn").instantiate()

signal dialogue_finished
signal dialogue_started
signal var_updated(variable, value)
signal quest_update(quest, update)

var dialogue_active := false
var dialogue_data: Array = []
var dialogue_map := {}
var current_index := 0
var picked_option := ""
var dialogue_vars := {}  # stores global variables for dialogue

var portraits := {} # name -> Texture2D (populated from DialogueBox inspector)

func _ready():
	if dialogue_ui.get_parent() == null:
		add_child(dialogue_ui)
		# ensure DialogueBox builds its map
		if "build_portraits_map" in dialogue_ui:
			dialogue_ui.build_portraits_map()
		# copy portrait map (if any) into the manager
		if "portraits_map" in dialogue_ui:
			portraits = dialogue_ui.portraits_map.duplicate(true)

	dialogue_ui.hide()

	for conn in dialogue_ui.option_chosen.get_connections():
		dialogue_ui.option_chosen.disconnect(conn.callable)
	for conn in dialogue_ui.next_pressed.get_connections():
		dialogue_ui.next_pressed.disconnect(conn.callable)

	dialogue_ui.option_chosen.connect(_on_option_chosen)
	dialogue_ui.next_pressed.connect(_on_next_pressed)

func start(path: String):
	if dialogue_active:
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		push_error("Dialogue file not found: " + path)
		return

	var text := file.get_as_text()
	file.close()

	var parsed = JSON.parse_string(text)
	if parsed == null:
		push_error("Failed to parse dialogue JSON: " + path)
		return

	dialogue_data = parsed
	dialogue_map.clear()
	for i in range(dialogue_data.size()):
		var entry = dialogue_data[i]
		if entry.has("id"):
			dialogue_map[entry["id"]] = i

	current_index = 0
	picked_option = ""
	dialogue_active = true
	dialogue_ui.show()
	emit_signal("dialogue_started")
	_show_line()

func _show_line():
	if not dialogue_active:
		return

	if current_index >= dialogue_data.size():
		_end_dialogue()
		return

	var line: Dictionary = dialogue_data[current_index]

	# Replace placeholders
	for key in line.keys():
		if typeof(line[key]) == TYPE_STRING:
			line[key] = line[key].replace("{picked_option}", picked_option)

	# Determine portrait texture (if any)
	var portrait_texture: Texture2D = null
	if line.has("speaker") and portraits.has(line["speaker"]):
		portrait_texture = portraits[line["speaker"]]

	# Handle setting variables
	if line.has("set_var"):
		for key in line["set_var"].keys():
			dialogue_vars[key] = line["set_var"][key]
			emit_signal("var_updated", key, line["set_var"][key])

	# Handle quest updates
	if line.has("quest_update"):
		for quest in line["quest_update"].keys():
			var update = line["quest_update"][quest]
			emit_signal("quest_update", quest, update)

	# Handle conditional jumps
	if line.has("jump_if"):
		var jump_target = line["jump_if"].get("default", null)
		for var_name in line["jump_if"].keys():
			if var_name == "default":
				continue
			if dialogue_vars.get(var_name, false) == true:
				jump_target = line["jump_if"][var_name]
				break
		line["_conditional_jump"] = jump_target

	# Handle plain jumps
	if line.has("jump") and typeof(line["jump"]) == TYPE_STRING:
		var target = line["jump"]
		if target == "end":
			line["_end_after_read"] = true
		elif dialogue_map.has(target):
			line["_direct_jump"] = target

	# Load dialogue text into UI (pass Texture2D or null)
	dialogue_ui.load_dialogue(line, portrait_texture)

func _on_next_pressed() -> void:
	if not dialogue_active:
		return

	if dialogue_ui.is_typing():
		dialogue_ui.skip_typing()
		return

	var line: Dictionary = dialogue_data[current_index]

	# Conditional jump overrides next line
	if line.has("_conditional_jump"):
		var target = line["_conditional_jump"]
		if target == "end":
			_end_dialogue()
			return
		elif dialogue_map.has(target):
			current_index = dialogue_map[target]
			_show_line()
			return

	# NEW: Direct jump support
	if line.has("_direct_jump"):
		var target = line["_direct_jump"]
		if dialogue_map.has(target):
			current_index = dialogue_map[target]
			_show_line()
			return

	# End after reading if flagged
	if line.has("_end_after_read") and line["_end_after_read"] == true:
		_end_dialogue()
		return

	# Otherwise advance normally
	current_index += 1
	_show_line()

func _on_option_chosen(option_data) -> void:
	var opt_text := ""
	var opt_jump = null
	if typeof(option_data) == TYPE_DICTIONARY:
		opt_text = option_data.get("text", "")
		opt_jump = option_data.get("jump", null)
	else:
		opt_text = str(option_data)

	picked_option = opt_text

	if opt_jump == "end":
		_end_dialogue()
		return

	if opt_jump != null and dialogue_map.has(opt_jump):
		current_index = dialogue_map[opt_jump]
		_show_line()
		return

	current_index += 1
	_show_line()

func _end_dialogue():
	dialogue_active = false
	dialogue_ui.hide()
	emit_signal("dialogue_finished")

func get_var(name: String, default_value = false):
	return dialogue_vars.get(name, default_value)

func set_var(name: String, value):
	dialogue_vars[name] = value
	emit_signal("var_updated", name, value)
