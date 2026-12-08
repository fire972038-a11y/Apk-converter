extends Node2D
# Kadam par chhota dhool ka puff (apne aap khatam ho jata hai)

var t = 0.0
var life = 0.45
var dots = []

func _ready():
    for i in range(4):
        dots.append({"v": Vector2(rand_range(-14.0, 14.0), rand_range(-10.0, -2.0)), "r": rand_range(2.0, 4.0)})

func _process(delta):
    t += delta
    if t >= life:
        queue_free()
        return
    update()

func _draw():
    var k = t / life
    for d in dots:
        draw_circle(d["v"] * k, d["r"] * (0.6 + k), Color(0.85, 0.8, 0.75, 0.35 * (1.0 - k)))
