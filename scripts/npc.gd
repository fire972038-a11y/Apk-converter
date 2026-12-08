extends Node2D
# Simple NPC (Fire, chhota Fire, Kou ...). prefix set karke add_child karo.
# Sheets: assets/sprites/<prefix>_south/north/east/west.png  (8 frames each)

const SU = preload("res://scripts/sprite_util.gd")

var prefix = "fire"
var anim
var t = 0.0
var _moving = false

func _ready():
    anim = SU.make_sprite(prefix, true)
    add_child(anim)
    add_child(Util.foot_occluder())
    if prefix.begins_with("fire"):
        var big = (prefix == "fire")
        var gl = Util.make_light(Color(1.0, 0.5, 0.2), 0.7 if big else 0.5, 260.0 if big else 190.0, false)
        gl.position = Vector2(0, -90 if big else -70)
        add_child(gl)

func _process(delta):
    t += delta
    # chhota Fire udta hua halka upar-neeche hilta hai
    if prefix == "fire_mini" and anim != null:
        anim.position.y = sin(t * 3.0) * 4.0

func face(n):
    anim.animation = n
    if prefix == "fire_mini":
        anim.speed_scale = 0.5
        anim.play(n)
    else:
        anim.stop()
        anim.frame = 2

func face_toward(p):
    face(SU.dir_of(p - position))

func walk_to(target, duration):
    anim.speed_scale = SU.anim_speed_for((target - position).length(), duration)
    anim.play(SU.dir_of(target - position))
    var tw = create_tween()
    tw.tween_property(self, "position", target, duration)
    yield(tw, "finished")
    face(SU.dir_of(target - position))

func fly_to(target, duration):
    yield(walk_to(target, duration), "completed")

# Player ke peeche-peeche udna (street scene).  _process mein: mini.follow(player.position + Vector2(-80, 6), delta)
func follow(target, delta, k = 4.0):
    var old = position
    position = position.linear_interpolate(target, clamp(k * delta, 0.0, 1.0))
    var v = (position - old) / max(delta, 0.0001)
    if v.length() > 25.0:
        var d = SU.dir_of(v)
        if anim.animation != d or not anim.playing:
            anim.speed_scale = clamp(v.length() / 160.0, 0.6, 1.8)
            anim.play(d)
        _moving = true
    elif _moving:
        _moving = false
        face("south")
