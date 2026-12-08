extends Node2D
# QTE bar: marker left-right jaata hai, green zone mein sahi waqt par Space / E / Click dabao.
# result(ok) signal bhejta hai.  Slow-motion (Engine.time_scale) mein bhi real time se chalta hai.

signal result(ok)

const BX = 240.0
const BY = 596.0
const BW = 800.0
const BH = 46.0
const SPEEDS = [1.0, 1.5, 2.1]         # bar-widths per second (round 1,2,3)
const ZONES = [170.0, 115.0, 72.0]      # green zone ki chaudai (px)
const MARKERS = [30.0, 26.0, 22.0]

var active = false
var show = false
var pos = 0.0
var d = 1.0
var speed = 1.0
var zone_w = 170.0
var zone_x = 300.0
var marker_w = 30.0
var round_i = 0
var flash_t = 0.0
var flash_ok = true
var tick_t = 0.0
var grace = 0.0
var t = 0.0
var rnd = RandomNumberGenerator.new()

func _ready():
    rnd.randomize()

func start_round(i):
    round_i = i
    speed = SPEEDS[i]
    zone_w = ZONES[i]
    marker_w = MARKERS[i]
    zone_x = rnd.randf_range(BX + 110.0, BX + BW - 110.0 - zone_w)
    pos = 0.0
    d = 1.0
    grace = 0.3
    active = true
    show = true

func hide_bar():
    show = false
    active = false

func _input(event):
    if active and grace <= 0.0 and event is InputEventMouseButton and event.pressed:
        _press()

func _press():
    var mx = BX + pos * (BW - marker_w)
    var c = mx + marker_w / 2.0
    var ok = c >= zone_x and c <= zone_x + zone_w
    active = false
    flash_t = 0.6
    flash_ok = ok
    if ok:
        Music.sfx("success", -3.0)
    else:
        Music.sfx("fail", -3.0)
    emit_signal("result", ok)

func _process(delta):
    var rdt = delta / max(Engine.time_scale, 0.01)
    t += rdt
    flash_t = max(0.0, flash_t - rdt)
    grace = max(0.0, grace - rdt)
    if active:
        pos += d * speed * rdt
        if pos >= 1.0:
            pos = 1.0
            d = -1.0
        elif pos <= 0.0:
            pos = 0.0
            d = 1.0
        tick_t -= rdt
        if tick_t <= 0.0:
            tick_t = 0.55
            Music.sfx("tick", -6.0)
        if grace <= 0.0 and Input.is_action_just_pressed("interact"):
            _press()
    update()

func _draw():
    if not show and flash_t <= 0.0:
        return
    # cinematic slow-mo: halka andhera + upar/neeche kaali patti
    draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.25))
    draw_rect(Rect2(0, 0, 1280, 64), Color(0, 0, 0, 1))
    draw_rect(Rect2(0, 656, 1280, 64), Color(0, 0, 0, 1))
    if not show:
        return
    var title = "TIMING!   %d / 3" % (round_i + 1)
    var tw = Util.font(34, 4).get_string_size(title).x
    draw_string(Util.font(34, 4), Vector2((1280.0 - tw) / 2.0, 560), title, Color(1, 0.9, 0.5))
    var sub = "Marker ko HARE box mein roko  (Space / E / Click)"
    var sw = Util.font(20, 3).get_string_size(sub).x
    draw_string(Util.font(20, 3), Vector2((1280.0 - sw) / 2.0, 590), sub, Color(1, 1, 1, 0.9))
    draw_rect(Rect2(BX - 6, BY - 6, BW + 12, BH + 12), Color(0.05, 0.05, 0.08, 0.95))
    draw_rect(Rect2(BX, BY, BW, BH), Color(0.18, 0.2, 0.28))
    draw_rect(Rect2(zone_x, BY, zone_w, BH), Color(0.25, 0.85, 0.4))
    draw_rect(Rect2(zone_x, BY, zone_w, 5), Color(0.6, 1.0, 0.7))
    var mx = BX + pos * (BW - marker_w)
    draw_rect(Rect2(mx - 3, BY - 12, marker_w + 6, BH + 24), Color(0, 0, 0, 0.8))
    draw_rect(Rect2(mx, BY - 8, marker_w, BH + 16), Color(1.0, 0.8, 0.3))
    draw_rect(Rect2(mx + 4, BY - 8, 5, BH + 16), Color(1.0, 0.95, 0.7))
    if flash_t > 0.0:
        var msg = "PERFECT!" if flash_ok else "MISS!"
        var col = Color(0.4, 1.0, 0.5, min(1.0, flash_t * 2.0)) if flash_ok else Color(1.0, 0.35, 0.35, min(1.0, flash_t * 2.0))
        var mw = Util.font(72, 5).get_string_size(msg).x
        draw_string(Util.font(72, 5), Vector2((1280.0 - mw) / 2.0, 330), msg, col)
