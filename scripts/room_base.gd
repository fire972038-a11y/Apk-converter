extends "res://scripts/level_base.gd"
# Kamra ka shared setup: raat (room.gd) aur subah (room_morning.gd) dono yahin se banate hain.
#   rc(x, y) : original photo coords (1408x768)  -> screen
#   lp(x, y) : room_day.png ke andar ke coords (960x700) -> screen
# Kamra ki image badalni ho to assets/bg/room_day.png replace karo (960x700 rakho).
# Darwaza: assets/bg/door_shoji.png  (DOOR_POS se jagah badlo)

const K = 1.0802
const OFF = Vector2(160, 10)
const DOOR_POS = Vector2(916, 305)       # lp() coords

func rc(x, y):
    return Vector2((x - 260.0) * K, (y - 66.0) * K) + OFF

func rr(x1, y1, x2, y2):
    var a = rc(x1, y1)
    var b = rc(x2, y2)
    return Rect2(a, b - a)

func lp(x, y):
    return OFF + Vector2(x, y)

func debug_text(p):
    var ox = (p.x - OFF.x) / K + 260.0
    var oy = (p.y - OFF.y) / K + 66.0
    return "orig image coords: (" + str(int(ox)) + ", " + str(int(oy)) + ")   lp: (" + str(int(p.x - OFF.x)) + ", " + str(int(p.y - OFF.y)) + ")"

# Desk lamp (bg mein shade ~ lp(73, 296)). Roshni yahin se nikalti hai.
const LAMP_POS = Vector2(73, 296)

func add_lamp_light(energy, radius, shadow = true):
    var l = add_light(OFF + LAMP_POS, Color(1.0, 0.72, 0.36), energy, radius, shadow)
    l.shadow_item_cull_mask = 1      # desk (layer 2) ka shadow nahi, baaki furniture ka haan
    return l

func build_room(ambient):
    add_bg("res://assets/bg/room_day.png", OFF)
    # darwaza (shoji) -- dayein deewar par
    var door = Sprite.new()
    door.texture = Util.tex("res://assets/bg/door_shoji.png")
    door.centered = false
    door.position = OFF + DOOR_POS
    door.z_index = -90
    add_child(door)
    setup_lighting(ambient)
    setup_world()
    # collision
    add_wall(rr(-300, -300, 452, 500))      # desk + left wall
    add_wall(rr(-300, 498, 662, 900))       # bed
    add_wall(rr(-300, 706, 1700, 900))      # bottom
    add_wall(rr(1136, -300, 1700, 900))     # right
    add_wall(rr(-300, -300, 1700, 168))     # top / window
    add_wall(rr(733, 137, 895, 245))        # photo shelf
    add_wall(rr(890, 100, 1148, 312))       # guitar + wardrobe
    add_wall(rr(500, 262, 578, 392))        # chair
    add_wall(rr(648, 575, 850, 714))        # plant + bag
    # shadow casters (furniture)
    add_occluder(rr(287, 135, 447, 495), 2)  # desk (layer 2: lamp ki roshni ko nahi rokta)
    add_occluder(rr(288, 505, 655, 710))    # bed
    add_occluder(rr(965, 105, 1147, 300))   # wardrobe
    add_occluder(rr(733, 137, 893, 236))    # shelf
    add_occluder(rr(500, 262, 578, 392))    # chair
    add_occluder(rr(648, 575, 850, 714))    # plant + bag
