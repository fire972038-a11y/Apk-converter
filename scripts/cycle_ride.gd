extends Node2D
# Mini-game 1: Cycle Ride.  Space / Up = jump.  Puddles se bacho, taare batoro.
# Taare Dil ka Ghada bharte hain. Game-over nahi, bas thoda stumble.

const SU = preload("res://scripts/sprite_util.gd")
const W = 1280.0
const GY = 610.0
const PX = 330.0
const BASE_SPEED = 380.0
const DURATION = 36.0
const RIDER_SCALE = 0.75     # Riya ka size cycle par

var anim
var state = 0      # 0 intro, 1 run, 2 end
var t_left = DURATION
var scroll = 0.0
var speed = 0.0
var stumble = 0.0
var jump_h = 0.0
var jump_v = 0.0
var obstacles = []
var stars = []
var spawn_cd = 1.5
var collected = 0
var hits = 0
var wheel = 0.0
var flash = 0.0
var hint_t = 4.0
var t = 0.0
var rnd = RandomNumberGenerator.new()

func _ready():
    rnd.randomize()
    WorldFx.set_saturation_instant(GameState.rang)
    Hud.show_hud(true)
    Music.play("ride")
    anim = SU.make_sprite("tara")
    anim.scale = Vector2(RIDER_SCALE, RIDER_SCALE)
    anim.position = Vector2(PX + 4.0, GY - 34.0)
    add_child(anim)
    anim.animation = "east"
    anim.frame = 2
    yield(get_tree().create_timer(0.8), "timeout")
    yield(Dialog.narr("Cycle ki ghanti. Raasta khaali hai, aur hawa thandi."), "completed")
    yield(Dialog.say("Fire", "Space ya Up dabao: cycle uchhalegi. Puddles se bacho, taare batoro!"), "completed")
    state = 1
    anim.play("east")

func _process(delta):
    t += delta
    if state == 1:
        var target = BASE_SPEED
        if stumble > 0.0:
            target = BASE_SPEED * 0.5
        speed = move_toward(speed, target, 600.0 * delta)
        t_left -= delta
        hint_t -= delta
        stumble = max(0.0, stumble - delta)
        flash = max(0.0, flash - delta * 2.0)
        _update_player(delta)
        _update_world(delta)
        anim.speed_scale = clamp(speed / BASE_SPEED, 0.3, 1.5)
        if t_left <= 0.0:
            _finish()
    elif state == 2:
        speed = move_toward(speed, 0.0, 500.0 * delta)
    scroll += speed * delta
    wheel += speed * delta / 24.0
    update()

func _update_player(delta):
    var on_ground = jump_h <= 0.0 and jump_v <= 0.0
    if on_ground and (Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("move_up")):
        jump_v = 820.0
        Music.sfx("jump", -6.0)
    if jump_v != 0.0 or jump_h > 0.0:
        jump_h += jump_v * delta
        jump_v -= 2200.0 * delta
        if jump_h <= 0.0:
            jump_h = 0.0
            jump_v = 0.0
    anim.position.y = GY - 34.0 - jump_h

func _update_world(delta):
    spawn_cd -= delta
    if spawn_cd <= 0.0:
        _spawn()
        spawn_cd = rnd.randf_range(1.3, 2.3)
    for o in obstacles:
        o["x"] = float(o["x"]) - speed * delta
        var ox = o["x"]
        var ow = o["w"]
        if (not o["hit"]) and abs(ox - PX) < ow * 0.5 + 16.0 and jump_h < 34.0:
            o["hit"] = true
            hits += 1
            stumble = 1.0
            flash = 1.0
            speed *= 0.4
            Music.sfx("hit", -4.0)
    var body = Vector2(PX, GY - 34.0 - jump_h - 40.0)
    for s in stars:
        s["x"] = float(s["x"]) - speed * delta
        if (not s["got"]) and Vector2(float(s["x"]), float(s["y"])).distance_to(body) < 48.0:
            s["got"] = true
            collected += 1
            Music.sfx("star", -6.0)
    var keep_o = []
    for o in obstacles:
        if float(o["x"]) > -200.0:
            keep_o.append(o)
    obstacles = keep_o
    var keep_s = []
    for s in stars:
        if float(s["x"]) > -100.0 and not s["got"]:
            keep_s.append(s)
    stars = keep_s

func _spawn():
    var x = W + 80.0
    var puddle = rnd.randf() < 0.6
    var w = 56.0
    if puddle:
        w = 110.0
    obstacles.append({"x": x, "puddle": puddle, "w": w, "hit": false})
    if rnd.randf() < 0.8:
        for k in range(3):
            var sy = GY - 150.0
            if k == 1:
                sy -= 30.0
            stars.append({"x": x - 70.0 + float(k) * 70.0, "y": sy, "got": false})
    else:
        stars.append({"x": x + 260.0, "y": GY - 80.0, "got": false})

func _finish():
    state = 2
    GameState.flags["cycle_done"] = true
    GameState.change_dil(float(collected) * 3.0)
    GameState.intezaar += float(hits) * 2.0
    anim.stop()
    anim.frame = 2
    yield(get_tree().create_timer(1.0), "timeout")
    yield(Dialog.narr("Tum %d taare batorti ho. Ghada thoda aur bhar jaata hai." % collected), "completed")
    yield(Dialog.say("Riya", "Hawa ne baal bikher diye... par mujhe achha laga."), "completed")
    GameState.goto("res://scenes/school.tscn")

func _ellipse(c, rx, ry, col):
    var pts = PoolVector2Array()
    for i in range(24):
        var a = float(i) / 24.0 * TAU
        pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
    draw_colored_polygon(pts, col)

func _hills(par, base, amp, period, col):
    var pts = PoolVector2Array()
    var x = 0.0
    while x <= W + 20.0:
        var u = (x + scroll * par) / period
        var y = base - amp * (0.5 + 0.5 * sin(u)) - amp * 0.4 * sin(u * 2.7)
        pts.append(Vector2(x, y))
        x += 20.0
    pts.append(Vector2(W + 20.0, 540.0))
    pts.append(Vector2(0.0, 540.0))
    draw_colored_polygon(pts, col)

func _center_text(font, y, text, col):
    var w = font.get_string_size(text).x
    draw_string(font, Vector2((W - w) / 2.0, y), text, col)

func _draw():
    # sky
    for i in range(24):
        var f = float(i) / 23.0
        draw_rect(Rect2(0.0, float(i) * 22.0, W, 23.0), Color(0.03, 0.04, 0.12).linear_interpolate(Color(0.22, 0.14, 0.34), f))
    for i in range(60):
        var sx = fposmod(float(i) * 173.0 - scroll * 0.02, W)
        var sy = fmod(float(i) * 97.0, 330.0)
        var a = 0.4 + 0.6 * abs(sin(t + float(i)))
        draw_rect(Rect2(sx, sy, 3, 3), Color(1, 0.95, 0.85, a))
    draw_circle(Vector2(1020, 110), 40.0, Color(0.5, 0.55, 0.8, 0.25))
    draw_circle(Vector2(1020, 110), 32.0, Color(0.9, 0.92, 1.0))
    _hills(0.08, 450.0, 60.0, 260.0, Color(0.08, 0.09, 0.20))
    _hills(0.22, 500.0, 40.0, 170.0, Color(0.06, 0.12, 0.17))
    # trees
    for k in range(8):
        var tx = fposmod(float(k) * 220.0 - scroll * 0.5, W + 200.0) - 100.0
        draw_rect(Rect2(tx - 4.0, 470.0, 8.0, 60.0), Color(0.1, 0.07, 0.07))
        draw_circle(Vector2(tx, 458.0), 40.0, Color(0.04, 0.14, 0.14))
        draw_circle(Vector2(tx + 18.0, 470.0), 28.0, Color(0.05, 0.17, 0.16))
    # road
    draw_rect(Rect2(0.0, 520.0, W, 200.0), Color(0.16, 0.15, 0.20))
    draw_rect(Rect2(0.0, 520.0, W, 14.0), Color(0.28, 0.26, 0.32))
    for k in range(12):
        var dx = fposmod(float(k) * 140.0 - scroll, W + 140.0) - 70.0
        draw_rect(Rect2(dx, 660.0, 70.0, 6.0), Color(0.7, 0.65, 0.5, 0.7))
    # lamp posts
    for k in range(4):
        var lx = fposmod(float(k) * 420.0 - scroll * 0.9, W + 300.0) - 100.0
        draw_line(Vector2(lx, 520.0), Vector2(lx, 380.0), Color(0.15, 0.15, 0.2), 6.0)
        draw_circle(Vector2(lx, 376.0), 80.0, Color(1.0, 0.8, 0.4, 0.06))
        draw_circle(Vector2(lx, 376.0), 44.0, Color(1.0, 0.8, 0.4, 0.10))
        draw_circle(Vector2(lx, 376.0), 12.0, Color(1.0, 0.88, 0.55))
    # obstacles
    for o in obstacles:
        var ox = o["x"]
        if o["puddle"]:
            _ellipse(Vector2(ox, GY + 8.0), float(o["w"]) * 0.5, 12.0, Color(0.12, 0.2, 0.36, 0.95))
            draw_line(Vector2(ox - 30.0, GY + 6.0), Vector2(ox + 10.0, GY + 6.0), Color(0.5, 0.6, 0.85, 0.6), 2.0)
        else:
            var rock = PoolVector2Array([Vector2(ox - 28.0, GY + 8.0), Vector2(ox - 18.0, GY - 22.0), Vector2(ox + 6.0, GY - 30.0), Vector2(ox + 26.0, GY - 6.0), Vector2(ox + 28.0, GY + 8.0)])
            draw_colored_polygon(rock, Color(0.3, 0.3, 0.36))
    # stars
    for s in stars:
        var c = Vector2(float(s["x"]), float(s["y"]))
        draw_circle(c, 26.0, Color(1.0, 0.85, 0.3, 0.15))
        var d = PoolVector2Array([c + Vector2(0, -16), c + Vector2(6, -5), c + Vector2(16, 0), c + Vector2(6, 5), c + Vector2(0, 16), c + Vector2(-6, 5), c + Vector2(-16, 0), c + Vector2(-6, -5)])
        draw_colored_polygon(d, Color(1.0, 0.9, 0.4))
    # bike
    var cy = GY - 24.0 - jump_h
    var rear = Vector2(PX - 34.0, cy)
    var front = Vector2(PX + 34.0, cy)
    for wc in [rear, front]:
        draw_arc(wc, 24.0, 0.0, TAU, 28, Color(0.85, 0.85, 0.9), 3.0)
        for sp in range(4):
            var ang = wheel + float(sp) * PI / 2.0
            var dv = Vector2(cos(ang), sin(ang)) * 22.0
            draw_line(wc - dv, wc + dv, Color(0.6, 0.6, 0.68), 1.0)
    var seat = Vector2(PX - 10.0, cy - 46.0)
    var crank = Vector2(PX, cy)
    var bar = Vector2(PX + 28.0, cy - 48.0)
    var fcol = Color(0.75, 0.2, 0.28)
    draw_line(rear, crank, fcol, 4.0)
    draw_line(rear, seat, fcol, 4.0)
    draw_line(seat, crank, fcol, 4.0)
    draw_line(seat, bar, fcol, 4.0)
    draw_line(bar, front, fcol, 4.0)
    draw_rect(Rect2(seat.x - 10.0, seat.y - 5.0, 20.0, 5.0), Color(0.15, 0.1, 0.1))
    # hud
    draw_string(Util.font(28), Vector2(30, 50), "Taare: %d" % collected, Color(1, 0.9, 0.5))
    draw_rect(Rect2(30, 66, 300, 10), Color(0, 0, 0, 0.5))
    draw_rect(Rect2(30, 66, 300.0 * (1.0 - t_left / DURATION), 10), Color(1.0, 0.75, 0.3))
    if state == 1 and hint_t > 0.0:
        _center_text(Util.font(34), 250.0, "Space / Up = jump", Color(1, 1, 1, 0.85))
    if flash > 0.0:
        draw_rect(Rect2(0, 0, W, 720), Color(1, 1, 1, flash * 0.22))
