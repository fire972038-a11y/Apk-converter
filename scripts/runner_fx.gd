extends Node2D
# Runner ka HUD: dil (lives), progress bar, countdown, messages, hint, sakura ki patti.

var r = null
var msg = ""
var msg_t = 0.0
var big = ""
var big_t = 0.0
var hint_t = 0.0
var petals = []
var t = 0.0

func _ready():
    var q = RandomNumberGenerator.new()
    q.seed = 21
    for i in range(60):
        petals.append(Vector3(q.randf() * 1280.0, q.randf() * 720.0, q.randf() * 6.28))

func _process(delta):
    t += delta
    msg_t = max(0.0, msg_t - delta)
    big_t = max(0.0, big_t - delta)
    hint_t = max(0.0, hint_t - delta)
    for i in range(petals.size()):
        var p = petals[i]
        var spd = 60.0 + 120.0 * float(r.state == "run") * 1.0
        p.x -= r.dir * spd * delta * (0.6 + sin(p.z) * 0.2)
        p.y += (22.0 + 12.0 * sin(p.z + t)) * delta
        if p.x < -6.0:
            p.x += 1300.0
        if p.x > 1290.0:
            p.x -= 1300.0
        if p.y > 724.0:
            p.y = -4.0
        petals[i] = p
    update()

func _heart(c, size, col):
    var pts = PoolVector2Array()
    for i in range(24):
        var a = float(i) / 24.0 * TAU
        var x = 16.0 * pow(sin(a), 3.0)
        var y = -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))
        pts.append(c + Vector2(x, y) * size)
    draw_colored_polygon(pts, col)

func _draw():
    if r == null:
        return
    for p in petals:
        draw_rect(Rect2(p.x, p.y, 3, 2), Color(1.0, 0.78, 0.86, 0.9))
    # lives
    for i in range(r.max_lives):
        var full = i < r.lives
        _heart(Vector2(46.0 + float(i) * 44.0, 46.0), 1.05, Color(0.95, 0.25, 0.35) if full else Color(0.25, 0.2, 0.28, 0.8))
    # progress bar
    var prog = r.cam / r.MAXC
    if r.dir == -1:
        prog = 1.0 - prog
    draw_rect(Rect2(400, 34, 480, 12), Color(0, 0, 0, 0.55))
    draw_rect(Rect2(400, 34, 480.0 * clamp(prog, 0.0, 1.0), 12), Color(1.0, 0.8, 0.35))
    draw_circle(Vector2(400.0 + 480.0 * clamp(prog, 0.0, 1.0), 40), 9.0, Color(1, 1, 1))
    draw_string(Util.font(16), Vector2(400, 28), "Station" if r.dir == 1 else "Kou ka ghar", Color(1, 1, 1, 0.8))
    draw_string(Util.font(16), Vector2(800, 28), "Kou ka ghar" if r.dir == 1 else "Station", Color(1, 1, 1, 0.8))
    if hint_t > 0.0:
        var s = "Space / Up = JUMP     Down / S = SLIDE (jhuk jao)"
        var w = Util.font(24, 3).get_string_size(s).x
        draw_string(Util.font(24, 3), Vector2((1280.0 - w) / 2.0, 112), s, Color(1, 1, 1, min(1.0, hint_t)))
    if msg_t > 0.0:
        var w2 = Util.font(30, 3).get_string_size(msg).x
        draw_string(Util.font(30, 3), Vector2((1280.0 - w2) / 2.0, 170), msg, Color(1.0, 0.85, 0.4, min(1.0, msg_t)))
    if big_t > 0.0:
        var w3 = Util.font(96, 5).get_string_size(big).x
        draw_string(Util.font(96, 5), Vector2((1280.0 - w3) / 2.0, 380), big, Color(1, 1, 1, min(1.0, big_t * 1.5)))
