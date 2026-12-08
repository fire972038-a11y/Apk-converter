extends AnimatedSprite
# Character polish (art ko chhue bina): idle saans, chalte waqt halka bounce, kadam par dhool.
# sprite_util.gd -> make_sprite(prefix, true) ye script lagata hai (Player aur NPC mein).
# Scale/rotation nahi badalte (pixel-art hilta nahi), sirf offset.y ko pixel-step mein.

const DustPuff = preload("res://scripts/dust_puff.gd")
const INDOOR = ["room", "room_morning", "house", "house_bag"]   # in scenes mein dhool nahi

var base_offset_y = 0.0
var bob_px = 1.0        # extra bounce (naye walk frames mein bounce pehle se hai)
var breathe_px = 1.0    # khade hone par saans (screen px)
var dust = true
var _t = 0.0
var _last_frame = -1

func polish_setup(prefix):
    base_offset_y = offset.y
    if prefix == "fire_mini":      # ye pehle se hover karta hai
        bob_px = 0.0
        breathe_px = 0.0
        dust = false
    elif prefix == "fire":
        dust = false

func _process(delta):
    _t += delta
    var sc = max(abs(scale.y), 0.01)
    var walking = playing and speed_scale > 0.01
    var dy = 0.0
    if walking:
        var n = frames.get_frame_count(animation)
        var s = abs(sin(float(frame) / float(n) * TAU))
        dy = -round(s * bob_px)
        if dust and frame != _last_frame and (frame == 0 or frame == int(n / 2)) and _dust_ok():
            _puff()
    elif sin(_t * 2.2) > 0.25:
        dy = breathe_px
    offset.y = base_offset_y + dy / sc
    _last_frame = frame

func _dust_ok():
    var sc = get_tree().current_scene
    if sc == null:
        return false
    var n = sc.filename.get_file().get_basename()
    return not (n in INDOOR)

func _puff():
    var host = get_parent()
    if host == null:
        return
    var p = DustPuff.new()
    host.add_child(p)
    host.move_child(p, 0)          # character ke peeche draw ho
    p.set_as_toplevel(true)        # character ke saath na chale
    p.global_position = global_position + Vector2(rand_range(-5.0, 5.0), -2.0)
