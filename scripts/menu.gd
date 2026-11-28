extends Node2D
## Hauptmenü: Wüste im Hintergrund, das Auto in der Mitte wehrt ein paar
## Zombies ab, darüber Titel und Knöpfe.

const CAR = preload("res://scripts/car.gd")
const ZOMBIE = preload("res://scripts/zombie.gd")
const FX = preload("res://scripts/effects.gd")
const GROUND = preload("res://scripts/ground.gd")
const UI = preload("res://scripts/ui.gd")
const SAVE = preload("res://scripts/save.gd")

const ARENA := Rect2(0, 0, 4400, 6400)

var car
var zombies: Array = []
var effects: Array = []
var fire_cd: float = 1.0
var spawn_cd: float = 0.0
var t: float = 0.0
var center: Vector2


func _ready() -> void:
    randomize()
    center = ARENA.get_center()
    var ground = GROUND.new()
    ground.arena = ARENA
    add_child(ground)
    var decals := Node2D.new()
    add_child(decals)
    ground.spawn_props(decals)

    car = CAR.new()
    add_child(car)
    car.position = center + Vector2(0, -30)
    car.rotation = -0.35
    car.scale = Vector2(1.9, 1.9)
    car.add_blood(0.25)

    var cam := Camera2D.new()
    cam.position = center
    add_child(cam)
    cam.make_current()

    for i in 4:
        _spawn_zombie()

    _build_ui()


func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var root := Control.new()
    root.set_anchors_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(root)

    # Titel
    var title := UI.label(root, "HORDE", 128, Color("ffd23f"), Rect2(0, 110, 720, 140), HORIZONTAL_ALIGNMENT_CENTER, 22)
    title.rotation = -0.04
    UI.label(root, "DRIVER", 110, Color("f07c22"), Rect2(0, 235, 720, 130), HORIZONTAL_ALIGNMENT_CENTER, 22)
    UI.label(root, "Überlebe die Zombie-Wüste", 32, Color.WHITE, Rect2(0, 360, 720, 50), HORIZONTAL_ALIGNMENT_CENTER, 8)

    # Knöpfe
    var play := UI.button(root, "SPIELEN: WELLE %d" % SAVE.current_wave(), Rect2(110, 860, 500, 120), UI.ORANGE, 46)
    play.pressed.connect(func(): get_tree().change_scene_to_file("res://main.tscn"))
    var garage := UI.button(root, "GARAGE", Rect2(130, 1000, 460, 90), Color("6c757e"), 40)
    garage.pressed.connect(func(): get_tree().change_scene_to_file("res://garage.tscn"))

    # Bestwerte
    var best_c: int = SAVE.best_coins()
    var best_w: int = SAVE.best_wave()
    var txt := "Noch kein Bestwert. Los geht's!"
    if best_c > 0 or best_w > 0:
        txt = "Bestwert: %s Münzen  ·  Welle %d" % [preload("res://scripts/hud.gd").fmt(best_c), best_w]
    UI.label(root, txt, 28, Color.WHITE, Rect2(0, 1120, 720, 50), HORIZONTAL_ALIGNMENT_CENTER, 8)
    var bank: String = preload("res://scripts/hud.gd").fmt(SAVE.total_coins())
    UI.label(root, "Deine Münzen: %s" % bank, 36, Color("ffd23f"), Rect2(0, 790, 720, 50), HORIZONTAL_ALIGNMENT_CENTER, 10)
    UI.label(root, "v0.6.1", 22, Color(1, 1, 1, 0.7), Rect2(0, 1220, 700, 40), HORIZONTAL_ALIGNMENT_RIGHT, 6)


func _spawn_zombie() -> void:
    var z = ZOMBIE.new()
    z.setup(randf() < 0.15)
    z.position = car.position + Vector2.from_angle(randf_range(-PI * 0.9, -PI * 0.1)) * randf_range(560, 700)
    if randf() < 0.4:
        z.position = car.position + Vector2.from_angle(randf_range(0.2, PI - 0.2)) * randf_range(520, 600)
    z.speed *= 0.6
    add_child(z)
    zombies.append(z)


func _process(delta: float) -> void:
    t += delta
    # Zombies schlurfen langsam heran
    for z in zombies:
        z.step(car.position, delta, Vector2.ZERO)
        if z.position.distance_to(car.position) < 260.0:
            z.position -= (car.position - z.position).normalized() * z.speed * delta
    # Turm zielt und schießt ab und zu
    fire_cd -= delta
    if not zombies.is_empty():
        var target = zombies[0]
        var aim: float = (target.position - car.turret.global_position).angle() + PI / 2.0
        car.turret.global_rotation = lerp_angle(car.turret.global_rotation, aim, clampf(6.0 * delta, 0.0, 1.0))
        if fire_cd <= 0.0 and absf(angle_difference(car.turret.global_rotation, aim)) < 0.15:
            fire_cd = 0.45
            var from: Vector2 = car.muzzle_position()
            var b = FX.new().as_bullet(from, (target.position - from).normalized())
            add_child(b)
            effects.append(b)
            car.turret.fire()
    for e in effects.duplicate():
        var alive: bool = e.tick(delta)
        if alive and e.kind == FX.Kind.BULLET:
            for z in zombies:
                if e.position.distance_to(z.position) < z.radius + 10.0:
                    if z.hit(10.0):
                        zombies.erase(z)
                        var s = FX.new().as_splat(z.position, z.big)
                        add_child(s)
                        effects.append(s)
                        z.queue_free()
                    alive = false
                    break
        if not alive:
            effects.erase(e)
            e.queue_free()
    spawn_cd -= delta
    if zombies.size() < 4 and spawn_cd <= 0.0:
        spawn_cd = 1.2
        _spawn_zombie()


func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_GO_BACK_REQUEST:
        get_tree().quit()
