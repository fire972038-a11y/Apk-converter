extends Node2D
# Sar ke upar "shocked" emoji. fx_layer mein add karo, phir emoji.dismiss()
# Sprite badalna ho: assets/ui/emoji_shock.png

var spr
var t = 0.0

func _ready():
    spr = Sprite.new()
    spr.texture = Util.tex("res://assets/ui/emoji_shock.png")
    spr.scale = Vector2(0.05, 0.05)
    add_child(spr)
    var tw = create_tween()
    tw.tween_property(spr, "scale", Vector2(1.5, 1.5), 0.18)
    tw.tween_property(spr, "scale", Vector2(1.0, 1.0), 0.12)

func _process(delta):
    t += delta
    spr.position.y = sin(t * 14.0) * 2.0
    spr.rotation_degrees = sin(t * 18.0) * 6.0

func dismiss():
    var tw = create_tween()
    tw.tween_property(self, "modulate:a", 0.0, 0.3)
    yield(tw, "finished")
    queue_free()
