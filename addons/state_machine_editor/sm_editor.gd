@tool
extends Control

@onready var graph: GraphEdit = $VBox/HSplit/GraphEdit
@onready var add_state_btn: Button = $VBox/Toolbar/AddStateBtn
@onready var delete_state_btn: Button = $VBox/Toolbar/DeleteStateBtn
@onready var refresh_btn: Button = $VBox/Toolbar/RefreshBtn
@onready var selected_label: Label = $VBox/HSplit/RightPanel/SelectedLabel
@onready var transitions_list: ItemList = $VBox/HSplit/RightPanel/TransitionsList

var _sm: StateMachine = null
var _selected_key: StringName = &""
var _key_to_state: Dictionary = {}   # StringName -> BaseState
var _key_to_node: Dictionary = {}    # StringName -> GraphNode

func _ready() -> void:
	if not Engine.is_editor_hint():
		return
	graph.show_grid = true
	graph.snapping_enabled = true
	graph.snapping_distance = 20
	graph.right_disconnects = true
	graph.connection_request.connect(_on_connection_request)
	graph.disconnection_request.connect(_on_disconnection_request)
	graph.node_selected.connect(_on_node_selected)
	graph.delete_nodes_request.connect(_on_delete_nodes_request)
	graph.connection_to_empty.connect(_on_connection_to_empty)
	add_state_btn.pressed.connect(_on_add_state_pressed)
	delete_state_btn.pressed.connect(_on_delete_selected_pressed)
	refresh_btn.pressed.connect(rebuild)
	transitions_list.item_activated.connect(_on_transition_activated)

func open_state_machine(sm: StateMachine) -> void:
	_sm = sm
	_selected_key = &""
	rebuild()

# ---------------- 重建图 ----------------

func rebuild() -> void:
	graph.clear_connections()
	for c in graph.get_children():
		if c is GraphNode:
			c.queue_free()
	_key_to_state.clear()
	_key_to_node.clear()

	if not is_instance_valid(_sm) or _sm.states == null:
		_update_transitions_panel()
		return

	# 节点
	for key in _sm.states.keys():
		var state: BaseState = _sm.states[key]
		if state == null:
			continue
		_key_to_state[key] = state
		_create_graph_node(key, state)

	# 连线：每个 state 的 conditionlist_list 里的 ConditionList.next_state
	for key in _sm.states.keys():
		var state: BaseState = _sm.states[key]
		if state == null:
			continue
		for cl in state.conditionlist_list:
			if cl == null:
				continue
			var target: StringName = cl.next_state
			if target == &"" or not _key_to_state.has(target):
				continue
			_connect_visual(key, target)

	_update_transitions_panel()

func _create_graph_node(key: StringName, state: BaseState) -> GraphNode:
	var n := GraphNode.new()
	n.name = key
	n.title = String(key)
	n.position_offset = state.graph_pos
	n.resizable = false

	var in_label := Label.new()
	in_label.text = "in"
	n.add_child(in_label)
	n.set_slot(0, true, 0, Color.WHITE, false, 0, Color.WHITE)

	var out_label := Label.new()
	out_label.text = "out"
	n.add_child(out_label)
	n.set_slot(1, false, 0, Color.WHITE, true, 0, Color.WHITE)

	# 起始状态高亮
	if _sm.start_state == key:
		n.self_modulate = Color(1.15, 1.05, 0.6)

	n.gui_input.connect(_on_node_input.bind(key))
	n.dragged.connect(_on_node_dragged.bind(key))

	graph.add_child(n)
	_key_to_node[key] = n
	return n

func _connect_visual(from_key: StringName, to_key: StringName) -> void:
	var src_gn: GraphNode = _key_to_node.get(from_key)
	if src_gn == null:
		return
	var used := _used_out_ports(String(from_key))
	var out_port := 1
	while used.has(out_port):
		out_port += 1
	_ensure_out_slot(src_gn, out_port)
	graph.connect_node(from_key, out_port, to_key, 0)

func _used_out_ports(node_name: String) -> Array[int]:
	var result: Array[int] = []
	for c in graph.get_connection_list():
		if String(c.from_node) == node_name:
			result.append(c.from_port)
	return result

func _ensure_out_slot(gn: GraphNode, port: int) -> void:
	var row := port + 1
	while gn.get_child_count() <= row:
		var idx := gn.get_child_count()
		var lbl := Label.new()
		lbl.text = "out%d" % (idx - 1)
		gn.add_child(lbl)
		gn.set_slot(idx, false, 0, Color.WHITE, true, 0, Color.WHITE)

# ---------------- 节点交互 ----------------

func _on_node_input(event: InputEvent, key: StringName) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT and event.double_click:
			var state: BaseState = _key_to_state.get(key)
			if state:
				EditorInterface.edit_resource(state)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_show_node_context_menu(key)

func _show_node_context_menu(key: StringName) -> void:
	var menu := PopupMenu.new()
	menu.add_item("设为起始状态", 0)
	menu.add_item("编辑该状态", 1)
	menu.add_separator()
	menu.add_item("删除状态", 2)
	menu.id_pressed.connect(func(id: int):
		match id:
			0:
				_sm.start_state = key
				_mark_dirty()
				rebuild()
			1:
				var state: BaseState = _key_to_state.get(key)
				if state:
					EditorInterface.edit_resource(state)
			2:
				_delete_state(key)
		menu.queue_free()
	)
	add_child(menu)
	menu.popup(Rect2i(get_viewport().get_mouse_position(), Vector2i.ZERO))

func _on_node_dragged(_from: Vector2, to: Vector2, key: StringName) -> void:
	var state: BaseState = _key_to_state.get(key)
	if state:
		state.graph_pos = to
		_mark_dirty()

func _on_node_selected(node: Node) -> void:
	if node is GraphNode:
		_selected_key = StringName(node.name)
	else:
		_selected_key = &""
	_update_transitions_panel()

# ---------------- 右侧转换列表 ----------------

func _update_transitions_panel() -> void:
	transitions_list.clear()
	if _selected_key == &"" or not _key_to_state.has(_selected_key):
		selected_label.text = "未选中"
		return
	var state: BaseState = _key_to_state[_selected_key]
	selected_label.text = "选中: " + String(_selected_key)
	for i in range(state.conditionlist_list.size()):
		var cl: ConditionList = state.conditionlist_list[i]
		var target := String(cl.next_state) if cl and cl.next_state != &"" else "(未设置)"
		var ncond := cl.conditions.size() if cl else 0
		transitions_list.add_item("[%d] → %s  (%d 条件)" % [i, target, ncond])
		transitions_list.set_item_metadata(i, cl)

func _on_transition_activated(index: int) -> void:
	var cl = transitions_list.get_item_metadata(index)
	if cl is Resource:
		EditorInterface.edit_resource(cl)

# ---------------- 连线操作 ----------------

func _on_connection_request(from_node: StringName, _from_port: int,
		to_node: StringName, _to_port: int) -> void:
	var from_state: BaseState = _key_to_state.get(from_node)
	var to_state: BaseState = _key_to_state.get(to_node)
	if from_state == null or to_state == null or from_node == to_node:
		return
	var cl := ConditionList.new()
	cl.next_state = to_node
	from_state.conditionlist_list.append(cl)
	_connect_visual(from_node, to_node)
	_mark_dirty()
	if _selected_key == from_node:
		_update_transitions_panel()

func _on_disconnection_request(from_node: StringName, _from_port: int,
		to_node: StringName, _to_port: int) -> void:
	var from_state: BaseState = _key_to_state.get(from_node)
	if from_state == null:
		return
	# 移除第一条指向 to 的 ConditionList
	for i in range(from_state.conditionlist_list.size()):
		if from_state.conditionlist_list[i].next_state == to_node:
			from_state.conditionlist_list.remove_at(i)
			break
	for c in graph.get_connection_list():
		if String(c.from_node) == String(from_node) and String(c.to_node) == String(to_node):
			graph.disconnect_node(c.from_node, c.from_port, c.to_node, c.to_port)
	_mark_dirty()
	if _selected_key == from_node:
		_update_transitions_panel()

func _on_connection_to_empty(from_node: StringName, _from_port: int, _release_pos: Vector2) -> void:
	var from_state: BaseState = _key_to_state.get(from_node)
	if from_state == null:
		return
	var menu := PopupMenu.new()
	var targets: Array[StringName] = []
	for key in _sm.states.keys():
		if key == from_node:
			continue
		targets.append(key)
		menu.add_item(String(key), targets.size() - 1)
	if targets.is_empty():
		menu.queue_free()
		return
	menu.id_pressed.connect(func(id: int):
		var target: StringName = targets[id]
		var cl := ConditionList.new()
		cl.next_state = target
		from_state.conditionlist_list.append(cl)
		_connect_visual(from_node, target)
		_mark_dirty()
		if _selected_key == from_node:
			_update_transitions_panel()
		menu.queue_free()
	)
	add_child(menu)
	menu.popup(Rect2i(get_viewport().get_mouse_position(), Vector2i.ZERO))

# ---------------- 添加/删除状态 ----------------

func _on_add_state_pressed() -> void:
	if not is_instance_valid(_sm):
		return
	var scripts := _get_state_scripts()
	if scripts.is_empty():
		push_warning("[SM Editor] 没有找到 BaseState 子类")
		return
	var menu := PopupMenu.new()
	for i in range(scripts.size()):
		menu.add_item(scripts[i].get_global_name(), i)
	menu.id_pressed.connect(func(id: int):
		_add_state(scripts[id])
		menu.queue_free()
	)
	add_child(menu)
	menu.popup(Rect2i(get_viewport().get_mouse_position(), Vector2i.ZERO))

func _get_state_scripts() -> Array[Script]:
	var result: Array[Script] = []
	var all := ProjectSettings.get_global_class_list()
	for c in all:
		var cls: String = String(c.get("class", ""))
		var base: String = String(c.get("base", ""))
		if cls == "":
			continue
		if base == "BaseState" or _inherits_from(cls, "BaseState", all):
			var path: String = String(c.get("path", ""))
			var s: Script = load(path) as Script
			if s != null:
				result.append(s)
	return result

func _inherits_from(cls: String, base: String, all: Array) -> bool:
	var cur := cls
	var guard := 0
	while cur != "" and guard < 32:
		if cur == base:
			return true
		var found := false
		for c in all:
			if String(c.get("class", "")) == cur:
				cur = String(c.get("base", ""))
				found = true
				break
		if not found:
			break
		guard += 1
	return false

func _add_state(script: Script) -> void:
	var key := _gen_state_key(script.get_global_name())
	var state: BaseState = script.new()
	state.graph_pos = graph.scroll_offset + graph.size * 0.5
	_sm.states[key] = state
	_mark_dirty()
	rebuild()

func _gen_state_key(base: String) -> StringName:
	var counter := 1
	while _sm.states.has(StringName("%s_%d" % [base, counter])):
		counter += 1
	return StringName("%s_%d" % [base, counter])

func _on_delete_selected_pressed() -> void:
	if _selected_key == &"" or not is_instance_valid(_sm):
		return
	_delete_state(_selected_key)

func _on_delete_nodes_request(nodes: Array) -> void:
	for n in nodes:
		var key := StringName(n)
		if _key_to_state.has(key):
			_delete_state(key)

func _delete_state(key: StringName) -> void:
	if not _sm.states.has(key):
		return
	# 清理所有其他 state 中指向它的 ConditionList
	for other_key in _sm.states.keys():
		if other_key == key:
			continue
		var other: BaseState = _sm.states[other_key]
		if other == null:
			continue
		for i in range(other.conditionlist_list.size() - 1, -1, -1):
			if other.conditionlist_list[i].next_state == key:
				other.conditionlist_list.remove_at(i)
	# 如果它是起始状态，清空
	if _sm.start_state == key:
		_sm.start_state = &""
	_sm.states.erase(key)
	_mark_dirty()
	call_deferred("rebuild")

# ---------------- 保存 ----------------

func _mark_dirty() -> void:
	if not Engine.is_editor_hint():
		return
	EditorInterface.mark_scene_as_unsaved()
