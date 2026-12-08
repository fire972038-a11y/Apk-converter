extends Node2D
# Kou ki yaad: chhatri ke neeche ek dhundhli parchhai (koi chehra nahi)

func _draw():
    var body = Color(0.07, 0.08, 0.16, 0.92)
    # parchhai
    draw_circle(Vector2(0, -132), 17.0, body)
    draw_colored_polygon(PoolVector2Array([Vector2(-22, -112), Vector2(22, -112), Vector2(28, -38), Vector2(-28, -38)]), body)
    draw_rect(Rect2(-20, -40, 16, 40), body)
    draw_rect(Rect2(4, -40, 16, 40), body)
    draw_line(Vector2(18, -104), Vector2(34, -170), body, 7.0)
    # chhatri (laal)
    var pts = PoolVector2Array()
    for i in range(0, 17):
        var a = PI + float(i) / 16.0 * PI
        pts.append(Vector2(34.0 + cos(a) * 84.0, -170.0 + sin(a) * 40.0))
    draw_colored_polygon(pts, Color(0.72, 0.16, 0.24, 0.95))
    for i in range(1, 4):
        var a2 = PI + float(i) / 4.0 * PI
        draw_line(Vector2(34, -170), Vector2(34.0 + cos(a2) * 84.0, -170.0 + sin(a2) * 40.0), Color(0.45, 0.08, 0.14), 2.0)
    draw_line(Vector2(34, -170), Vector2(34, -204), Color(0.3, 0.2, 0.15), 3.0)
