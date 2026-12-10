@abstract
extends Node2D
class_name SpriteGlintEffect

# ---- Shader 参数名，必须与 .gdshader 中的 uniform 名一致 ----
const PROP_GLINT_COLOR    := &"glint_color"
const PROP_SCROLL_SPEED   := &"scroll_speed"
const PROP_DISSOLVE_AMOUNT:= &"dissolve_amount"
const PROP_EDGE_INNER     := &"dissolve_edge_color_inner"
const PROP_EDGE_MID       := &"dissolve_edge_color_mid"
const PROP_EDGE_OUTER     := &"dissolve_edge_color_outer"

@export var character:Character
@export var sprite:Sprite2D
var _mat:ShaderMaterial
@export var show_on_ready:bool
@export var speed_on_ready:float
@export var color_on_ready:Color

func _ready() -> void:
	if sprite and sprite.material:
		_mat = sprite.material
		#_mat = sprite.material.duplicate() as ShaderMaterial
		#sprite.material = _mat
	if show_on_ready:
		set_added_color(color_on_ready)
		set_scroll_speed(speed_on_ready)

func set_dissolve_edge_color(c:Color) -> void:
	if _mat == null: return
	_mat.set_shader_parameter(PROP_EDGE_INNER, c)
	_mat.set_shader_parameter(PROP_EDGE_MID, c)
	_mat.set_shader_parameter(PROP_EDGE_OUTER, c)

func set_added_color(c:Color) -> void:
	if _mat == null: return
	_mat.set_shader_parameter(PROP_GLINT_COLOR, c)

func set_scroll_speed(s:float) -> void:
	if _mat == null: return
	_mat.set_shader_parameter(PROP_SCROLL_SPEED, s)

func set_dissolve(s:float) -> void:
	if _mat == null: return
	_mat.set_shader_parameter(PROP_DISSOLVE_AMOUNT, s)
