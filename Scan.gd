@tool
extends EditorScript

## 扫描 res:// 下没有被任何文件引用的资源。
## 运行方式：在 Godot 编辑器中打开此脚本，按 Ctrl+Shift+X。

const SCAN_ROOT := "res://"
const EXCLUDE_DIRS := [".godot", ".import", ".uid_cache"]

var _all_files: Dictionary = {}      # 所有文件路径 -> true
var _used_files: Dictionary = {}     # 被引用到的文件路径 -> true
var _visited: Dictionary = {}        # 已处理过的文件，防止循环
var _regex_ext_resource: RegEx
var _regex_load: RegEx


func _run() -> void:
	_setup_regex()
	_collect_all_files(SCAN_ROOT)
	print("共发现 %d 个文件" % _all_files.size())

	# 1. 标记已知入口：project.godot、所有场景和资源文件
	_mark_used("res://project.godot")
	for path in _all_files:
		if path.get_extension() in ["tscn", "tres", "res"]:
			_mark_used(path)

	# 2. 从入口出发，递归追踪依赖
	for path in _used_files.keys():
		_trace_references(path)

	# 3. 输出未被引用的文件
	var orphans: Array[String] = []
	for path in _all_files:
		if not _used_files.has(path):
			orphans.append(path)

	orphans.sort()
	print("\n=== 未被引用的文件（%d 个）===" % orphans.size())
	for path in orphans:
		print(path)
	print("=== 扫描结束 ===")


func _setup_regex() -> void:
	_regex_ext_resource = RegEx.new()
	# 匹配 [ext_resource ... path="res://..." ...]
	_regex_ext_resource.compile('path="(res://[^"]+)"')

	_regex_load = RegEx.new()
	# 匹配 load("res://...") / preload("res://...") 以及 uid:// 形式
	_regex_load.compile('(?:load|preload)\\s*\\(\\s*"(res://[^"]+|uid://[^"]+)"')


## 递归收集 SCAN_ROOT 下的所有文件（跳过隐藏目录和 Godot 缓存目录）
func _collect_all_files(dir_path: String) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if file_name.begins_with("."):
			file_name = dir.get_next()
			continue

		var full_path := dir_path.path_join(file_name)
		if dir.current_is_dir():
			if file_name not in EXCLUDE_DIRS:
				_collect_all_files(full_path)
		else:
			# 忽略 .import 文件本身（它是在源文件旁的元数据）
			if not file_name.ends_with(".import"):
				_all_files[full_path] = true

		file_name = dir.get_next()

	dir.list_dir_end()


## 标记一个文件为“被使用”，如果它是可追踪的文件，则递归追踪其引用
func _mark_used(path: String) -> void:
	if path.is_empty():
		return
	# 处理 uid:// 路径
	if path.begins_with("uid://"):
		path = ResourceUID.get_id_path(ResourceUID.text_to_id(path))
	if path.is_empty() or not path.begins_with("res://"):
		return
	if _used_files.has(path):
		return
	_used_files[path] = true

	if _visited.has(path):
		return
	_visited[path] = true

	_trace_references(path)


## 追踪单个文件的引用
func _trace_references(path: String) -> void:
	var ext := path.get_extension()

	# 文本场景/资源：解析 [ext_resource] 条目
	if ext in ["tscn", "tres", "res"]:
		_trace_text_resource(path)
		return

	# GDScript / C#：解析 load/preload
	if ext in ["gd", "cs"]:
		_trace_script(path)
		return

	# 其他资源（图片、音频等）：用 ResourceLoader.get_dependencies 兜底
	# 注意：get_dependencies 对非资源文件或某些情况可能返回空，这是已知限制
	if ResourceLoader.exists(path):
		for dep in ResourceLoader.get_dependencies(path):
			var dep_path := _extract_path_from_dependency(dep)
			if not dep_path.is_empty():
				_mark_used(dep_path)


func _trace_text_resource(path: String) -> void:
	var content := _read_file(path)
	if content.is_empty():
		return
	for m in _regex_ext_resource.search_all(content):
		_mark_used(m.get_string(1))


func _trace_script(path: String) -> void:
	var content := _read_file(path)
	if content.is_empty():
		return

	# load("res://...") 和 preload("res://...")
	for m in _regex_load.search_all(content):
		_mark_used(m.get_string(1))

	# 处理脚本中直接写的 uid:// 字符串（可选，视项目情况）
	# 有些项目会用 @"uid://..." 或直接字符串
	var uid_regex := RegEx.new()
	uid_regex.compile('"uid://([^"]+)"')
	for m in uid_regex.search_all(content):
		var uid_text := "uid://" + m.get_string(1)
		var uid := ResourceUID.text_to_id(uid_text)
		if uid != ResourceUID.INVALID_ID:
			var uid_path := ResourceUID.get_id_path(uid)
			if not uid_path.is_empty():
				_mark_used(uid_path)


## ResourceLoader.get_dependencies 返回的依赖可能带 :: 分段，提取实际路径
func _extract_path_from_dependency(dep: String) -> String:
	if dep.contains("::"):
		# 优先取 fallback path（第 3 段）；没有则取第 1 段（通常是 UID）
		var fallback := dep.get_slice("::", 2)
		if not fallback.is_empty():
			return fallback
		var uid_part := dep.get_slice("::", 0)
		if uid_part.begins_with("uid://"):
			var id := ResourceUID.text_to_id(uid_part)
			if id != ResourceUID.INVALID_ID:
				return ResourceUID.get_id_path(id)
		return ""
	return dep


func _read_file(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	var content := file.get_as_text()
	file.close()
	return content
