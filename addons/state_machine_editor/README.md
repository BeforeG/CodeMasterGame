# State Machine Editor

## 前置改动（必须）
1. `base_state.gd` 加：`@export_storage var graph_pos: Vector2 = Vector2.ZERO`
2. `animation_state.gd`：`anim_data` 改为 `@export var anim_data: AnimationStateData`
3. `AnimationStateData` 的 `conditionlist_list` 必须是 `@export`

## 使用
1. 启用插件（项目设置 → 插件）
2. 场景树选中 `StateMachine` 节点，底部会出现 "State Machine" 面板
3. 添加状态 → 选择 BaseState 子类 → 在状态机的子节点中生成状态
4. 双击节点 → 右侧 Inspector 编辑该状态
5. 从 out 端口拖到另一个节点 in → 创建一条 ConditionList（next_state 自动填目标名）
6. 拖到空白 → 弹目标状态菜单
7. 选中节点 → 右侧列表显示所有 ConditionList，点击打开 Inspector 编辑条件
8. 右键连线 / 拖到外部断开 → 删除对应 ConditionList
9. Ctrl+S 保存场景，节点位置、转换、状态配置全部随场景保存

## 注意
- `anim_data` 如果是外部 .tres（多个实例共享），编辑转换会修改共享资源
- 状态改名会导致指向它的 `next_state` 失效，改名前请手动改转换
- 无 UndoRedo（Ctrl+Z 不会撤销图操作），后续可加
