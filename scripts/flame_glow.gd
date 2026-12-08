extends Node2D
# Khidki ke paas jhilmilati roshni (fx layer mein draw hoti hai, light alag).
#   flame.start_grow(2.4)  -> aag badhti hai (scale + sparks + light tez)
#   flame.vanish()         -> turant gayab (flash ke beech mein)
#   flame.burst()          -> phailkar bujhna

var t = 0.0
var light = null
var growing = false
var grow_t = 0.0
var grow_dur = 2.0
var base_light_scale = 1.0
var sparks = null

func _ready():
    sparks = CPUParticles2D.new()
    sparks.emitting = true
    sparks.amount = 12
    sparks.lifetime = 1.1
    sparks.direction = Vector2(0, -1)
    sparks.spread = 28.0
    sparks.initial_velocity = 55.0
    sparks.initial_velocity_random = 0.6
    sparks.gravity = Vector2(0, -20)
    sparks.scale_amount = 3.0
    sparks.scale_amount_random = 0.6
    var g = Gradient.new()
    g.set_color(0, Color(1.0, 0.92, 0.55, 1.0))
    g.set_color(1, Color(1.0, 0.3, 0.05, 0.0))
    sparks.color_ramp = g
    sparks.position = Vector2(0, -18)
    add_child(sparks)

func start_grow(dur):
    growing = true
    grow_t = 0.0
    grow_dur = dur
    if light != null and is_instance_valid(light):
        base_light_scale = light.texture_scale
    if sparks != null:
        sparks.amount = 70

func _process(delta):
    t += delta
    var k = 0.0
    if growing:
        grow_t += delta
        k = clamp(grow_t / grow_dur, 0.0, 1.0)
        var s = 1.0 + pow(k, 2.2) * 2.8
        scale = Vector2(s, s)
    if light != null and is_instance_valid(light):
        light.energy = (1.3 + 0.3 * sin(t * 9.0) + 0.15 * sin(t * 23.0)) * (1.0 + k * 2.2)
        if growing:
            light.texture_scale = base_light_scale * (1.0 + k * 0.8)
    update()

func _draw():
    var f = 1.0 + 0.12 * sin(t * 9.0)
    for r in [70.0, 46.0, 26.0]:
        var a = 0.07 + (70.0 - r) * 0.003
        draw_circle(Vector2(0, -12), r * f, Color(1.0, 0.55, 0.15, a))
    var pts = PoolVector2Array([
        Vector2(-10, 0), Vector2(-6, -18.0 * f), Vector2(-1, -10),
        Vector2(2, -32.0 * f), Vector2(7, -12), Vector2(11, -22.0 * f), Vector2(12, 0)])
    draw_colored_polygon(pts, Color(1.0, 0.45, 0.1, 0.95))
    var inner = PoolVector2Array([
        Vector2(-4, 0), Vector2(-1, -10.0 * f), Vector2(3, -16.0 * f), Vector2(6, 0)])
    draw_colored_polygon(inner, Color(1.0, 0.85, 0.35, 0.95))

func vanish():
    if light != null and is_instance_valid(light):
        light.queue_free()
    queue_free()

func burst():
    var tw = create_tween()
    tw.set_parallel(true)
    tw.tween_property(self, "scale", Vector2(2.6, 2.6), 0.9)
    tw.tween_property(self, "modulate:a", 0.0, 0.9)
    if light != null and is_instance_valid(light):
        tw.tween_property(light, "energy", 0.0, 0.9)
    yield(tw, "finished")
    if light != null and is_instance_valid(light):
        light.queue_free()
    queue_free()
