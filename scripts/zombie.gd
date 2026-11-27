extends Node2D
## Ein Zombie. Er läuft stur auf das Auto zu.
## big = true ist der dicke, langsame Brocken mit viel mehr Leben.

const P = preload("res://scripts/paint.gd")

var big: bool = false
var hp: float = 30.0
var speed: float = 75.0
var radius: float = 34.0
var contact_dps: float = 9.0     # Schaden pro Sekunde, wenn er am Auto klebt
var coins: int = 1
var hit_t: float = 0.0
var walk_t: float = 0.0


func setup(is_big: bool) -> void:
    big = is_big
    if big:
        hp = 140.0
        speed = 48.0
        radius = 56.0
        contact_dps = 22.0
        coins = 4
        scale = Vector2(1.9, 1.9)
    else:
        speed = randf_range(65.0, 95.0)
        scale = Vector2(1.8, 1.8)
    walk_t = randf() * TAU


## Gibt true zurück, wenn der Zombie dabei umfällt.
func hit(dmg: float) -> bool:
    hp -= dmg
    hit_t = 0.08
    modulate = Color(1.0, 0.45, 0.45)
    return hp <= 0.0


func step(target: Vector2, delta: float, push: Vector2) -> void:
    var dir: Vector2 = (target - position).normalized()
    position += (dir * speed + push) * delta
    walk_t += delta * 9.0
    rotation = dir.angle() + PI / 2.0 + sin(walk_t) * 0.12
    if hit_t > 0.0:
        hit_t -= delta
        if hit_t <= 0.0:
            modulate = Color.WHITE


func _draw() -> void:
    if big:
        P.ellipse(self, Vector2(3, 6), 30, 20, Color(0, 0, 0, 0.18))
        P.box(self, Rect2(-28, -30, 12, 30), Color("6aa646"), 6, Color("26401a"))
        P.box(self, Rect2(16, -30, 12, 30), Color("6aa646"), 6, Color("26401a"))
        P.ellipse(self, Vector2(0, 3), 28, 16, Color("9c4a3a"), Color("4a2018"), 3)
        P.circle(self, Vector2(0, -4), 13, Color("7fbf52"), Color("26401a"), 3)
        P.circle(self, Vector2(-5, -8), 2.6, Color("ff5a3a"))
        P.circle(self, Vector2(5, -8), 2.6, Color("ff5a3a"))
    else:
        P.ellipse(self, Vector2(2, 4), 20, 14, Color(0, 0, 0, 0.18))
        P.box(self, Rect2(-17, -24, 7, 22), Color("7dbb4f"), 3, Color("2f4a1c"), 2.5)
        P.box(self, Rect2(10, -26, 7, 24), Color("7dbb4f"), 3, Color("2f4a1c"), 2.5)
        P.ellipse(self, Vector2(0, 2), 19, 11, Color("6b5a9e"), Color("2f2a4a"), 2.5)
        P.circle(self, Vector2(0, -3), 10, Color("8fcf5c"), Color("2f4a1c"), 2.5)
        P.circle(self, Vector2(-4, -6), 2.2, Color("ffef7a"))
        P.circle(self, Vector2(4, -6), 2.2, Color("ffef7a"))
