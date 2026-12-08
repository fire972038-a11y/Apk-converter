extends Node2D
# Girti hui sakura ki pankhudiyan (fx_layer mein add karo).
#   count = kitni pankhudiyan, wind = hawa ki raftaar (px/sec)

var count = 70
var wind = 34.0
var area = Rect2(-40, -40, 1360, 780)
var petals = []
var rnd = RandomNumberGenerator.new()
var t = 0.0

func _ready():
    rnd.randomize()
    for i in range(count):
        petals.append(_make(true))

func _make(anywhere):
    var y = area.position.y
    if anywhere:
        y = rnd.randf_range(area.position.y, area.end.y)
    # [pos, fall speed, phase, size]
    return [Vector2(rnd.randf_range(area.position.x, area.end.x), y), rnd.randf_range(26.0, 64.0), rnd.randf_range(0.0, 6.28), rnd.randf_range(2.5, 5.5)]

func _process(delta):
    t += delta
    for i in range(petals.size()):
        var p = petals[i]
        var pos = p[0]
        pos.y += p[1] * delta
        pos.x += (wind + sin(t * 1.3 + p[2]) * 20.0) * delta
        if pos.y > area.end.y or pos.x > area.end.x:
            petals[i] = _make(false)
        else:
            p[0] = pos
            petals[i] = p
    update()

func _draw():
    for p in petals:
        var pos = p[0]
        var s = p[3]
        var ang = p[2] + t * 2.0
        var c = Color(1.0, 0.74 + 0.1 * sin(p[2]), 0.84, 0.92)
        var pts = PoolVector2Array()
        for k in range(4):
            var a = ang + float(k) * TAU / 4.0
            var r = s
            if k % 2 == 1:
                r = s * 0.55
            pts.append(pos + Vector2(cos(a), sin(a)) * r)
        draw_colored_polygon(pts, c)
