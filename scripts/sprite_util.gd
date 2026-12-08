extends Reference
# 8-frame, ek-row sprite sheet -> AnimatedSprite.
# Files: res://assets/sprites/<prefix>_<south|north|east|west>.png
# Frame width = sheet width / 8. Koi bhi size chalega (Riya abhi 96x141).

const FRAMES = 8
const FX = preload("res://scripts/char_fx.gd")   # idle saans / dhool
# Har character ka size multiplier (bada/chhota karna ho to yahan badlo)
const EXTRA_SCALE = {"tara": 1.0, "tara_futaba": 1.0, "fire": 1.0, "fire_mini": 0.72, "kou": 1.0, "kou_jacket": 1.0, "kou_uniform": 1.0}

static func make_frames(prefix, fps = 10.0):
    var sf = SpriteFrames.new()
    if sf.has_animation("default"):
        sf.remove_animation("default")
    for dn in ["south", "north", "east", "west"]:
        var tex = Util.tex("res://assets/sprites/%s_%s.png" % [prefix, dn])
        sf.add_animation(dn)
        sf.set_animation_speed(dn, fps)
        sf.set_animation_loop(dn, true)
        var fw = int(float(tex.get_width()) / float(FRAMES))
        var fh = tex.get_height()
        for i in range(FRAMES):
            var at = AtlasTexture.new()
            at.atlas = tex
            at.region = Rect2(float(i * fw), 0.0, float(fw), float(fh))
            sf.add_frame(dn, at)
    return sf

static func make_sprite(prefix, polish = false):
    # polish = true -> Player/NPC ko saans + dhool milti hai (char_fx.gd)
    var spr = FX.new() if polish else AnimatedSprite.new()
    spr.frames = make_frames(prefix)
    spr.centered = false
    var tex = spr.frames.get_frame("south", 0)
    var w = float(tex.get_width())
    var h = float(tex.get_height())
    # pair node ke origin par (zameen ki line ~97% height par)
    spr.offset = Vector2(-w / 2.0, -h * 0.97)
    spr.animation = "south"
    spr.frame = 2
    var sc = EXTRA_SCALE.get(prefix, 1.0)
    spr.scale = Vector2(sc, sc)
    if polish:
        spr.polish_setup(prefix)
    # halka ambient blob shadow (realtime shadow isse alag hai)
    var sh = Polygon2D.new()
    var pts = PoolVector2Array()
    for i in range(20):
        var a = float(i) / 20.0 * TAU
        pts.append(Vector2(cos(a) * 26.0, sin(a) * 8.0 - 2.0))
    sh.polygon = pts
    sh.color = Color(0, 0, 0, 0.28)
    sh.show_behind_parent = true
    spr.add_child(sh)
    return spr

static func dir_of(d):
    if abs(d.x) > abs(d.y):
        return "east" if d.x > 0.0 else "west"
    return "south" if d.y > 0.0 else "north"

# Cutscene walk mein pair zameen par na phisle: tween ki speed ke hisaab se animation speed
static func anim_speed_for(dist, duration, ref = 160.0):
    return clamp((dist / max(duration, 0.01)) / ref, 0.5, 1.8)
