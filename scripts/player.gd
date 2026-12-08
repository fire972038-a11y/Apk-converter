extends KinematicBody2D
# Riya (player). RPG-style movement: smooth accelerate/decelerate, Shift = daudna,
# footstep sound animation ke contact frames se sync (0 aur 4).

const SU = preload("res://scripts/sprite_util.gd")
const INDOOR = ["room", "room_morning", "house", "house_bag"]   # in scenes mein lakdi/floor wali awaaz

export var speed = 160.0        # chalne ki speed (pehle 230 thi)
export var run_mult = 1.7       # Shift dabane par speed * run_mult
export var accel = 800.0        # rukne se full speed tak (px/s^2)
export var decel = 1300.0       # chhodne par rukne tak
var anim
var can_move = true
var outfit = "tara"        # sprite prefix: "tara" (red dress), "tara_futaba" (naya outfit)
var scripted = false       # True: cutscene mein walk_to() chal raha hai, input/idle-reset band
var vel = Vector2.ZERO
var running = false
var facing = "south"
var _last_frame = -1
var _step_i = 0

func _ready():
    anim = SU.make_sprite(outfit, true)
    add_child(anim)
    var cs = CollisionShape2D.new()
    var circ = CircleShape2D.new()
    circ.radius = 20.0
    cs.shape = circ
    cs.position = Vector2(0, -10)
    add_child(cs)
    add_child(Util.foot_occluder())

# Outfit badlo (almira): sheets assets/sprites/<prefix>_south/north/east/west.png chahiye
func set_outfit(prefix):
    outfit = prefix
    GameState.outfit = prefix
    var old = anim
    var a_name = old.animation
    var a_frame = old.frame
    anim = SU.make_sprite(prefix, true)
    anim.animation = a_name
    anim.frame = a_frame
    add_child(anim)
    move_child(anim, 0)
    old.queue_free()

# Cutscene walk (NPC.walk_to jaisa). Khatam hone par scene player.face(dir) bulaye (scripted band karne ke liye).
func walk_to(target, duration):
    scripted = true
    vel = Vector2.ZERO
    facing = SU.dir_of(target - position)
    anim.speed_scale = SU.anim_speed_for((target - position).length(), duration)
    anim.play(facing)
    var tw = create_tween()
    tw.tween_property(self, "position", target, duration)
    yield(tw, "finished")

func face(n):
    scripted = false
    vel = Vector2.ZERO
    facing = n
    anim.stop()
    anim.speed_scale = 1.0
    anim.animation = n
    anim.frame = 2

# Diagonal dabane par purani direction pakad ke rakho (sprite baar-baar palatta nahi)
func _pick_dir(d):
    var ax = abs(d.x)
    var ay = abs(d.y)
    if abs(ax - ay) < 0.25:
        if (facing == "east" or facing == "west") and ax > 0.1:
            return "east" if d.x > 0.0 else "west"
        if (facing == "north" or facing == "south") and ay > 0.1:
            return "south" if d.y > 0.0 else "north"
    return SU.dir_of(d)

func _physics_process(delta):
    if scripted:
        return
    var dir = Vector2.ZERO
    if can_move and not Dialog.busy:
        dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
    var moving = dir != Vector2.ZERO
    running = moving and Input.is_action_pressed("run")
    var top = speed * (run_mult if running else 1.0)
    var rate = accel if moving else decel
    if moving and vel.length() > top:
        rate = decel * 0.5              # run se walk par aate waqt dheere slow
    vel = vel.move_toward(dir * top, rate * delta)
    vel = move_and_slide(vel)
    if not moving and vel.length() < 20.0:
        vel = Vector2.ZERO
        anim.stop()
        anim.speed_scale = 1.0
        anim.frame = 2
        _last_frame = -1
        return
    facing = _pick_dir(dir if moving else vel)
    if anim.animation != facing or not anim.playing:
        var f = anim.frame
        anim.play(facing)
        anim.frame = f
    # kadam ki speed zameen ki speed se match (pair phisalte nahi)
    anim.speed_scale = clamp(vel.length() / speed, 0.55, 1.8)
    if anim.frame != _last_frame:
        _last_frame = anim.frame
        if anim.frame == 0 or anim.frame == 4:       # pair zameen par laga
            _step_sound()

func _step_sound():
    var sc = get_tree().current_scene
    var n = ""
    if sc != null:
        n = sc.filename.get_file().get_basename()
    var base = "step_floor_" if n in INDOOR else "step_ground_"
    var i = randi() % 3
    if i == _step_i:
        i = (i + 1) % 3
    _step_i = i
    var k = clamp(vel.length() / speed, 0.4, 1.8)
    var vol = -17.0 + 4.0 * clamp(k - 0.5, 0.0, 1.3)         # dheere chalo = halki awaaz
    Music.sfx(base + str(i + 1), vol, rand_range(0.93, 1.07) * (1.06 if running else 1.0))
