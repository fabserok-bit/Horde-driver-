extends Node2D
## Hauptszene: steuert eine Runde (Welle) des Spiels.
## Ablauf: 60 Sekunden überleben, Zombies abschießen, Münzen sammeln.

const CAR = preload("res://scripts/car.gd")
const ZOMBIE = preload("res://scripts/zombie.gd")
const FX = preload("res://scripts/effects.gd")
const GROUND = preload("res://scripts/ground.gd")
const HUD = preload("res://scripts/hud.gd")
const SAVE = preload("res://scripts/save.gd")
const UPG = preload("res://scripts/upgrades.gd")
const UI_ORANGE := Color("f07c22")
const UI_GREY := Color("6c757e")
const TRACKS = preload("res://scripts/tracks.gd")
const POWERUP = preload("res://scripts/powerup.gd")

const ARENA := Rect2(0, 0, 4400, 6400)
const ROUND_TIME := 60.0
const MAX_ZOMBIES := 70
const CELL := 120.0              # Rastergröße für das Zombie-Gedränge

enum State { PLAY, PAUSED, CHOICE, OVER }

# Werte, die später in der Garage verbessert werden
var damage: float = 10.0          # Schaden pro Schuss
var fire_rate: float = 3.0        # Schüsse pro Sekunde
var fire_range: float = 560.0     # Reichweite des Turms

var state: int = State.PLAY
var risk: bool = false            # läuft gerade die Risiko-Runde?
var secured: int = 0              # Münzen vor dem Risiko
var difficulty: float = 1.0       # Risiko-Runde: schwerer
var wave: int = 1
var money: int = 0
var earned: int = 0
var round_time: float = ROUND_TIME
var time_left: float = ROUND_TIME
var _auto_t: float = 0.0
var _perf_t: float = 0.0
var _perf_frames: int = 0
var spawn_acc: float = 0.0
var fire_cd: float = 0.0
var autopilot: bool = "--autopilot" in OS.get_cmdline_user_args()

var ground
var car
var hud
var decals: Node2D
var actors: Node2D
var fx_layer: Node2D
var zombies: Array = []
var effects: Array = []
var coins: Array = []
var props: Array = []
var tracks
var powerups: Array = []
var boosts: Dictionary = {}     # aktive Power-ups: Name -> Restzeit
var base_speed: float = 0.0
var magnet_range: float = 220.0


func _ready() -> void:
    randomize()
    ground = GROUND.new()
    ground.arena = ARENA
    add_child(ground)
    tracks = TRACKS.new()
    add_child(tracks)
    decals = Node2D.new()
    add_child(decals)
    actors = Node2D.new()
    add_child(actors)
    fx_layer = Node2D.new()
    add_child(fx_layer)
    props = ground.spawn_props(decals)

    car = CAR.new()
    car.position = ARENA.get_center()
    actors.add_child(car)
    # Werte aus der Garage übernehmen
    wave = SAVE.current_wave()
    car.armor_max = UPG.value("armor")
    car.armor = car.armor_max
    car.max_speed = UPG.value("speed")
    damage = UPG.value("damage")
    fire_rate = UPG.value("rate")
    base_speed = car.max_speed

    var cam := Camera2D.new()
    cam.limit_left = int(ARENA.position.x - 200)
    cam.limit_top = int(ARENA.position.y - 200)
    cam.limit_right = int(ARENA.end.x + 200)
    cam.limit_bottom = int(ARENA.end.y + 200)
    cam.position_smoothing_enabled = true
    cam.position_smoothing_speed = 6.0
    car.add_child(cam)
    cam.make_current()

    hud = HUD.new()
    add_child(hud)
    hud.menu_pressed.connect(_on_menu)
    hud.pause_pressed.connect(_set_paused.bind(true))
    hud.resume_pressed.connect(_set_paused.bind(false))

    if autopilot:
        round_time = 15.0
        time_left = round_time
        # Nur für Test-Bilder: zwei Power-ups direkt einsammeln, eins liegt herum
        for k in ["turbo", "rapid"]:
            _drop_powerup(car.position)
            powerups[-1].kind = k
        _drop_powerup(car.position + Vector2(-260, -420))
        powerups[-1].kind = "magnet"
    # Ein paar Zombies gleich zu Beginn
    for i in 5:
        _spawn_zombie(0.0)


func _process(delta: float) -> void:
    if autopilot:
        _perf_t += delta
        _perf_frames += 1
        if _perf_t >= 5.0:
            print("PERF fps=%.1f skript_ms=%.2f objekte=%d zombies=%d" % [_perf_frames / _perf_t, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), zombies.size()])
            _perf_t = 0.0
            _perf_frames = 0
    if state == State.PAUSED:
        return
    _tick_effects(delta)
    if autopilot and state == State.CHOICE:
        # Nur für Test-Bilder: nach kurzer Zeit automatisch das Risiko wählen
        _auto_t += delta
        if _auto_t > 1.5:
            _start_risk()
    if state != State.PLAY:
        return

    time_left -= delta
    if time_left <= 0.0:
        time_left = 0.0
        _end(true)
        return
    var elapsed: float = round_time - time_left
    if risk:
        elapsed = round_time   # Risiko-Runde: gleich volle Stärke

    # Steuerung: Daumen-Joystick (oder Pfeiltasten am PC)
    var stick: Vector2 = hud.joystick.vec
    var keys: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if keys != Vector2.ZERO:
        stick = keys
    if autopilot:
        # Nur für automatische Test-Bilder: fährt langsam im Kreis
        stick = Vector2.from_angle(elapsed * 0.6) * 0.8
    car.drive(stick, delta)
    _keep_car_inside()
    if car.velocity.length() > 30.0:
        var w: Array = car.rear_wheels()
        tracks.add(w[0], w[1])
    tracks.prune(car.position)
    _update_boosts(delta)

    # Neue Zombies kommen immer schneller
    spawn_acc += delta
    var interval: float = lerpf(1.0, 0.3, elapsed / round_time) / difficulty / (1.0 + 0.08 * float(wave - 1))
    while spawn_acc >= interval:
        spawn_acc -= interval
        if zombies.size() < MAX_ZOMBIES:
            _spawn_zombie(elapsed)

    _update_props(delta)
    _move_zombies(delta)
    _shoot(delta)
    _collect_coins(delta)
    _collect_powerups(delta)

    if car.armor <= 0.0:
        _end(false)
        return
    hud.set_values(money, wave, time_left, car.armor, car.armor_max)


func _keep_car_inside() -> void:
    var margin := Vector2(70, 70)
    car.position = car.position.clamp(ARENA.position + margin, ARENA.end - margin)
    for ob in ground.obstacles:
        var c: Vector2 = ob[0]
        var r: float = ob[1] + car.radius * 0.8
        var d: Vector2 = car.position - c
        if d.length() < r and d.length() > 0.01:
            car.position = c + d.normalized() * r
            car.velocity *= 0.6


func _update_props(delta: float) -> void:
    var bounds := ARENA.grow(-50.0)
    for pr in props:
        pr.tick(delta, bounds)
        # Auto fährt gegen den Gegenstand
        var d: Vector2 = pr.position - car.position
        var reach: float = pr.radius + car.radius * 0.75
        var dist: float = d.length()
        if dist < reach:
            var away: Vector2 = d / dist if dist > 0.01 else Vector2.UP.rotated(car.rotation)
            pr.position = car.position + away * reach
            if pr.cooldown <= 0.0 and car.velocity.length() > 40.0:
                car.bump(pr.knock(car.velocity, away))
        # Fliegende Gegenstände treffen Zombies
        if pr.is_flying():
            for z in zombies.duplicate():
                if pr.position.distance_to(z.position) < pr.radius + z.radius:
                    if z.hit(35.0):
                        _kill(z)
                    pr.vel *= 0.6


func _spawn_zombie(elapsed: float) -> void:
    var z = ZOMBIE.new()
    var big: bool = (risk or elapsed > 12.0) and randf() < (0.25 if risk else 0.15)
    z.setup(big)
    # Spätere Wellen: Zombies halten mehr aus und sind etwas schneller
    var w: float = float(wave - 1)
    z.hp *= 1.0 + 0.3 * w
    z.speed *= minf(1.0 + 0.04 * w, 1.5)
    z.contact_dps *= 1.0 + 0.1 * w
    if risk:
        z.speed *= 1.25
        z.contact_dps *= 1.3
    var pos: Vector2 = car.position + Vector2.from_angle(randf() * TAU) * randf_range(820.0, 1000.0)
    pos = pos.clamp(ARENA.position + Vector2(40, 40), ARENA.end - Vector2(40, 40))
    if pos.distance_to(car.position) < 600.0:
        pos = car.position + (pos - car.position).normalized() * -900.0
        pos = pos.clamp(ARENA.position + Vector2(40, 40), ARENA.end - Vector2(40, 40))
    z.position = pos
    actors.add_child(z)
    zombies.append(z)


func _move_zombies(delta: float) -> void:
    var car_speed: float = car.velocity.length()
    # Zombies in ein Raster einsortieren: So muss jeder Zombie nur seine
    # direkten Nachbarn prüfen statt alle anderen (viel schneller).
    var grid: Dictionary = {}
    for z in zombies:
        var key := Vector2i(int(z.position.x / CELL), int(z.position.y / CELL))
        if grid.has(key):
            grid[key].append(z)
        else:
            grid[key] = [z]
    for z in zombies.duplicate():
        # Zombies schubsen sich gegenseitig weg, damit sie nicht übereinander stehen
        var push := Vector2.ZERO
        var zp: Vector2 = z.position
        var zr: float = z.radius
        var cx: int = int(zp.x / CELL)
        var cy: int = int(zp.y / CELL)
        for gx in range(cx - 1, cx + 2):
            for gy in range(cy - 1, cy + 2):
                var cell = grid.get(Vector2i(gx, gy))
                if cell == null:
                    continue
                for o in cell:
                    if o == z:
                        continue
                    var d: Vector2 = zp - o.position
                    var min_d: float = zr + o.radius
                    var dl2: float = d.length_squared()
                    if dl2 < min_d * min_d and dl2 > 0.0001:
                        var dl: float = sqrt(dl2)
                        push += d / dl * (min_d - dl) * 5.0
        z.step(car.position, delta, push)

        var to_car: Vector2 = car.position - z.position
        var reach: float = z.radius + car.radius
        var dist: float = to_car.length()
        if dist < reach:
            if dist > 0.01:
                z.position -= to_car / dist * (reach - dist) * 0.5
            # Steht der Zombie vor dem Auto? (vorne = Stachel-Stoßstange)
            var forward: Vector2 = Vector2.UP.rotated(car.rotation)
            var frontal: bool = dist > 0.01 and forward.dot(-to_car / dist) > 0.45
            if frontal and car_speed > 90.0:
                # Frontal überfahren: kein Schaden fürs Auto, die Stacheln erledigen den Zombie
                if z.hit(maxf(car_speed, 200.0) * 0.8 * delta):
                    _kill(z)
                    car.add_blood(0.1 if z.big else 0.06)
                    continue
            else:
                car.armor -= z.contact_dps * delta


func _shoot(delta: float) -> void:
    fire_cd -= delta
    var target = _nearest_zombie(fire_range)
    if target == null:
        return
    var aim: float = (target.position - car.turret.global_position).angle() + PI / 2.0
    car.turret.global_rotation = lerp_angle(car.turret.global_rotation, aim, clampf(14.0 * delta, 0.0, 1.0))
    if fire_cd <= 0.0:
        fire_cd = 1.0 / (fire_rate * (3.0 if boosts.has("rapid") else 1.0))
        var from: Vector2 = car.muzzle_position()
        var dir: Vector2 = (target.position - from).normalized()
        var b = FX.new().as_bullet(from, dir)
        fx_layer.add_child(b)
        effects.append(b)
        car.turret.fire()


func _nearest_zombie(max_dist: float):
    var best = null
    var best_d: float = max_dist
    for z in zombies:
        var d: float = z.position.distance_to(car.position)
        if d < best_d:
            best_d = d
            best = z
    return best


func _tick_effects(delta: float) -> void:
    for e in effects.duplicate():
        var alive: bool = e.tick(delta)
        if alive and e.kind == FX.Kind.BULLET:
            for z in zombies:
                if e.position.distance_to(z.position) < z.radius + 10.0:
                    if z.hit(damage):
                        _kill(z)
                    alive = false
                    break
        if not alive:
            effects.erase(e)
            e.queue_free()
    for c in coins.duplicate():
        if not c.tick(delta):
            coins.erase(c)
            c.queue_free()


func _kill(z) -> void:
    zombies.erase(z)
    var splat = FX.new().as_splat(z.position, z.big)
    decals.add_child(splat)
    effects.append(splat)
    for i in z.coins:
        var c = FX.new().as_coin(z.position + Vector2(randf_range(-30, 30), randf_range(-30, 30)), coin_value())
        decals.add_child(c)
        coins.append(c)
    # Große Zombies lassen oft ein Power-up fallen
    if z.big and randf() < 0.7:
        _drop_powerup(z.position)
    z.queue_free()


func _drop_powerup(at: Vector2) -> void:
    var pu = POWERUP.new()
    var kinds: Array = POWERUP.KINDS.duplicate()
    if car.armor > car.armor_max * 0.8:
        kinds.erase("repair")      # Reparatur nur, wenn sie auch hilft
    pu.kind = kinds[randi() % kinds.size()]
    pu.position = at
    decals.add_child(pu)
    powerups.append(pu)


func _collect_powerups(delta: float) -> void:
    for pu in powerups.duplicate():
        var alive: bool = pu.tick(delta)
        if alive and pu.position.distance_to(car.position) < 90.0:
            var k: String = pu.kind
            if k == "repair":
                car.armor = minf(car.armor + car.armor_max * 0.4, car.armor_max)
            else:
                boosts[k] = POWERUP.DURATION[k]
            var t = FX.new().as_text(pu.position + Vector2(0, -50), POWERUP.NAMES[k], POWERUP.COLORS[k].lightened(0.3))
            t.life = 1.4
            fx_layer.add_child(t)
            effects.append(t)
            alive = false
        if not alive:
            powerups.erase(pu)
            pu.queue_free()


func _update_boosts(delta: float) -> void:
    for k in boosts.keys():
        boosts[k] -= delta
        if boosts[k] <= 0.0:
            boosts.erase(k)
    car.max_speed = base_speed * (1.5 if boosts.has("turbo") else 1.0)
    magnet_range = 900.0 if boosts.has("magnet") else 220.0
    hud.set_boosts(boosts)


func _collect_coins(delta: float) -> void:
    for c in coins.duplicate():
        var d: Vector2 = car.position - c.position
        var dist: float = d.length()
        if dist < 70.0:
            money += c.value
            earned += c.value
            var t = FX.new().as_text(c.position + Vector2(0, -30), "+%d" % c.value, Color("ffd23f"))
            fx_layer.add_child(t)
            effects.append(t)
            coins.erase(c)
            c.queue_free()
        elif dist < magnet_range:
            c.position += d / dist * 650.0 * delta


func _end(won: bool) -> void:
    hud.set_values(money, wave, time_left, car.armor, car.armor_max)
    car.velocity = Vector2.ZERO
    if not won:
        car.modulate = Color(0.45, 0.45, 0.45)

    if won and not risk:
        # Welle geschafft: kassieren oder alles riskieren?
        state = State.CHOICE
        hud.show_dialog("WELLE %d GESCHAFFT!" % wave,
            "Du hast %s Münzen.\nNoch 60 Sekunden überleben (schwerer!) und alles VERDREIFACHEN? Wenn dein Auto zerstört wird, ist alles weg." % HUD.fmt(earned),
            [["RISIKO: ×3 = %s" % HUD.fmt(earned * 3), Color("d63a2a"), _start_risk],
             ["KASSIEREN: %s" % HUD.fmt(earned), Color("3fbf4f"), _cash_out.bind(earned, "GELD KASSIERT!", true)]])
        return

    state = State.OVER
    if won and risk:
        _cash_out(earned * 3, "VERDREIFACHT!", true)
    elif risk:
        hud.show_dialog("ALLES VERLOREN!",
            "Dein Auto wurde in der Risiko-Runde zerstört.\nSchau ein Video und hol dir deine %s Münzen zurück." % HUD.fmt(secured),
            [["VIDEO: %s ZURÜCK" % HUD.fmt(secured), Color("7c5cff"), _watch_ad_refund],
             ["GARAGE (OHNE MÜNZEN)", UI_ORANGE, _on_garage],
             ["HAUPTMENÜ", UI_GREY, _on_menu]])
        SAVE.record_round(0, 1)
    else:
        _cash_out(earned, "AUTO ZERSTÖRT!", false)


func _start_risk() -> void:
    secured = earned
    risk = true
    difficulty = 1.6
    hud.wave_title = "RISIKO ×3"
    time_left = round_time
    spawn_acc = 0.0
    state = State.PLAY
    hud.hide_dialog()
    var t = FX.new().as_text(car.position + Vector2(0, -120), "RISIKO!", Color("ff5a3a"))
    t.life = 1.6
    fx_layer.add_child(t)
    effects.append(t)


## Münzen gutschreiben und das Ergebnis zeigen.
func _cash_out(amount: int, title: String, completed: bool) -> void:
    state = State.OVER
    SAVE.add_coins(amount)
    if completed:
        SAVE.set_wave(wave + 1)
    var new_best: bool = SAVE.record_round(amount, wave)
    var text := "+%s Münzen\nDu hast jetzt %s Münzen." % [HUD.fmt(amount), HUD.fmt(SAVE.total_coins())]
    if new_best:
        text += "\nNEUER BESTWERT!"
    if completed:
        text += "\nAls Nächstes: Welle %d" % (wave + 1)
    hud.show_dialog(title, text, [["GARAGE", UI_ORANGE, _on_garage],
        ["NOCHMAL", Color("3fbf4f"), _on_restart], ["HAUPTMENÜ", UI_GREY, _on_menu]])


func _watch_ad_refund() -> void:
    hud.hide_dialog()
    hud.play_rewarded_ad(_cash_out.bind(secured, "MÜNZEN ZURÜCK!", true))


func _set_paused(on: bool) -> void:
    if on and state == State.PLAY:
        state = State.PAUSED
        hud.show_pause(true)
    elif not on and state == State.PAUSED:
        state = State.PLAY
        hud.show_pause(false)


func _notification(what: int) -> void:
    # Zurück-Taste am Handy oder App im Hintergrund: Pause
    if what == NOTIFICATION_WM_GO_BACK_REQUEST:
        if state == State.PLAY:
            _set_paused(true)
        elif state == State.PAUSED:
            _set_paused(false)
        elif state == State.CHOICE:
            _cash_out(earned, "GELD KASSIERT!", true)
        else:
            _on_menu()
    elif what == NOTIFICATION_APPLICATION_PAUSED:
        _set_paused(true)


func _on_restart() -> void:
    get_tree().reload_current_scene()


func coin_value() -> int:
    return 10 + 3 * (wave - 1)


func _on_garage() -> void:
    get_tree().change_scene_to_file("res://garage.tscn")


func _on_menu() -> void:
    get_tree().change_scene_to_file("res://menu.tscn")
