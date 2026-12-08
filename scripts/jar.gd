extends Control
# Dil ka Ghada ki drawing

var fill = 0.0

func _process(_delta):
    update()

func _draw():
    var line = Color(0.95, 0.85, 0.7)
    var top_y = 118.0 - 92.0 * fill
    if fill > 0.001:
        draw_rect(Rect2(17.0, top_y, 46.0, 118.0 - top_y), Color(1.0, 0.72, 0.28, 0.9))
        draw_rect(Rect2(17.0, top_y, 46.0, 3.0), Color(1.0, 0.9, 0.55, 0.95))
    draw_rect(Rect2(14.0, 24.0, 52.0, 96.0), line, false, 3.0)
    draw_rect(Rect2(22.0, 8.0, 36.0, 16.0), Color(0.55, 0.36, 0.22))
    draw_string(Util.font(14), Vector2(-6.0, 140.0), "Dil ka Ghada", Color(1, 0.9, 0.75))
