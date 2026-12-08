extends CanvasLayer
# Autoload "Hud": Dil ka Ghada (top-right)

const JarScript = preload("res://scripts/jar.gd")
var jar
var _root

func _ready():
    layer = 40
    _root = Node2D.new()
    add_child(_root)
    jar = JarScript.new()
    jar.rect_position = Vector2(1170, 14)
    jar.rect_size = Vector2(90, 150)
    jar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _root.add_child(jar)
    _root.visible = false
    GameState.connect("changed", self, "_refresh")

func show_hud(v):
    _root.visible = v
    jar.fill = GameState.dil / 100.0

func _refresh():
    var tw = create_tween()
    tw.tween_property(jar, "fill", GameState.dil / 100.0, 0.9)
