extends Node2D
# Barsaat ki boondein + ripples (fx layer mein)

var intensity = 1.0
var t = 0.0

func _process(delta):
    t += delta
    update()

func _draw():
    var n = int(260.0 * intensity)
    for i in range(n):
        var x = fposmod(float(i) * 83.7, 1320.0) - 20.0
        var spd = 800.0 + fmod(float(i), 5.0) * 90.0
        var y = fposmod(float(i) * 51.3 + t * spd, 760.0) - 20.0
        draw_line(Vector2(x, y), Vector2(x - 5.0, y + 24.0), Color(0.72, 0.82, 1.0, 0.30))
    for i in range(int(16.0 * intensity)):
        var p = Vector2(fposmod(float(i) * 131.0, 1280.0), 560.0 + fmod(float(i) * 37.0, 140.0))
        var r = fposmod(t * 22.0 + float(i) * 7.0, 26.0)
        draw_arc(p, r, 0.0, TAU, 14, Color(0.75, 0.85, 1.0, 0.35 * (1.0 - r / 26.0)), 1.5)
