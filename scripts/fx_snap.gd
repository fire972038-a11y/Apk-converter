extends Node2D
# Fire ki chutki: phailta hua ring + chamakti kirnein. fx_layer mein add karo.
#   var fx = SnapFx.new(); fx.position = screen_pos; fx_layer.add_child(fx)

var t = 0.0
var dur = 0.7

func _process(delta):
    t += delta
    update()
    if t >= dur:
        queue_free()

func _draw():
    var k = clamp(t / dur, 0.0, 1.0)
    var a = 1.0 - k
    draw_arc(Vector2.ZERO, 8.0 + 90.0 * k, 0.0, TAU, 40, Color(1.0, 0.85, 0.4, a), 3.0)
    draw_arc(Vector2.ZERO, 4.0 + 50.0 * k, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, a), 2.0)
    for i in range(10):
        var ang = float(i) / 10.0 * TAU + 0.3
        var r0 = 16.0 + 40.0 * k
        var r1 = r0 + 22.0 * a
        draw_line(Vector2(cos(ang), sin(ang)) * r0, Vector2(cos(ang), sin(ang)) * r1, Color(1.0, 0.95, 0.6, a), 3.0)
