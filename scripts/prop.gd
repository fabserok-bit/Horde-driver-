extends Node2D
## Ein kleiner Gegenstand in der Wüste (Fass, Reifenstapel, Kaktus, Knochen).
## Das Auto kann ihn umfahren: er fliegt weg, das Auto wird dabei etwas langsamer,
## bleibt aber nie stehen. Autowracks sind schwer und rutschen nur ein Stück.
## Fliegende Gegenstände erwischen auch Zombies.

const P = preload("res://scripts/paint.gd")

var kind: String = "barrel"
var radius: float = 26.0
var slowdown: float = 0.6     # so viel Tempo behält das Auto beim Aufprall
var vel: Vector2 = Vector2.ZERO
var spin: float = 0.0
var cooldown: float = 0.0
var weight: float = 1.0      # schwere Dinge fliegen weniger weit


func setup(k: String, ang: float) -> void:
    kind = k
    rotation = ang
    match kind:
        "barrel":
            radius = 26.0
            slowdown = 0.8
        "barrels":
            radius = 42.0
            slowdown = 0.72
        "tire":
            radius = 34.0
            slowdown = 0.8
        "cactus":
            radius = 34.0
            slowdown = 0.75
        "wreck":
            radius = 60.0
            slowdown = 0.65
            weight = 3.0
        "bone":
            radius = 16.0
            slowdown = 0.95


func is_flying() -> bool:
    return vel.length() > 220.0


## Wird vom Auto angestoßen. Gibt zurück, wie viel Tempo das Auto behält.
func knock(car_vel: Vector2, away: Vector2) -> float:
    cooldown = 0.35
    var power: float = (car_vel.length() * 1.4 + 160.0) / weight
    var side := Vector2(-away.y, away.x) * randf_range(-0.4, 0.4)
    vel = (away + side).normalized() * power
    spin = randf_range(-9.0, 9.0) / weight
    return slowdown


func tick(delta: float, bounds: Rect2) -> void:
    if cooldown > 0.0:
        cooldown -= delta
    if vel.length() > 4.0:
        position += vel * delta
        rotation += spin * delta
        vel = vel.lerp(Vector2.ZERO, clampf(2.4 * delta, 0.0, 1.0))
        spin = lerpf(spin, 0.0, clampf(2.0 * delta, 0.0, 1.0))
        # an den Felsen am Rand abprallen
        if position.x < bounds.position.x or position.x > bounds.end.x:
            vel.x = -vel.x * 0.5
        if position.y < bounds.position.y or position.y > bounds.end.y:
            vel.y = -vel.y * 0.5
        position = position.clamp(bounds.position, bounds.end)
    else:
        vel = Vector2.ZERO


func _draw() -> void:
    match kind:
        "barrel":
            P.barrel(self, Vector2.ZERO, 1.8)
        "barrels":
            P.barrel(self, Vector2(-18, -12), 1.8)
            P.barrel(self, Vector2(22, 16), 1.6)
        "tire":
            P.tire(self, Vector2(-12, -14), 1.8)
            P.tire(self, Vector2(14, 16), 1.5)
            P.tire(self, Vector2(-4, -6), 1.3)
        "cactus":
            P.cactus(self, Vector2.ZERO, 1.8)
        "bone":
            P.bone(self, Vector2.ZERO, 0.0)
        "wreck":
            P.wreck(self, Vector2.ZERO, 0.0)
