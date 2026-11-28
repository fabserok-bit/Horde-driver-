extends Node2D
## Kleine Effekte: Kugel, Münze, Zombie-Fleck und schwebender Text.
## kind bestimmt, was gezeichnet wird.

const P = preload("res://scripts/paint.gd")

enum Kind { BULLET, COIN, SPLAT, TEXT }

var kind: int = Kind.BULLET
var dir: Vector2 = Vector2.UP
var speed: float = 0.0
var life: float = 1.0
var value: int = 0
var text: String = ""
var color: Color = Color.WHITE
var t: float = 0.0
var shape := PackedVector2Array()


func as_bullet(from: Vector2, direction: Vector2) -> Node2D:
    var e = self
    e.kind = Kind.BULLET
    e.position = from
    e.dir = direction
    e.speed = 1000.0
    e.life = 0.9
    e.rotation = direction.angle() + PI / 2.0
    return e


func as_coin(at: Vector2, coin_value: int) -> Node2D:
    var e = self
    e.kind = Kind.COIN
    e.position = at
    e.value = coin_value
    e.life = 12.0
    e.t = randf() * TAU
    return e


func as_splat(at: Vector2, big: bool) -> Node2D:
    var e = self
    e.kind = Kind.SPLAT
    e.position = at
    e.rotation = randf() * TAU
    e.z_index = -1
    e.scale = Vector2.ONE * (2.6 if big else 1.8)
    e.life = 5.0
    return e


func as_text(at: Vector2, msg: String, col: Color) -> Node2D:
    var e = self
    e.kind = Kind.TEXT
    e.position = at
    e.text = msg
    e.color = col
    e.life = 0.9
    return e


func _ready() -> void:
    if kind == Kind.SPLAT:
        for i in 14:
            var a: float = TAU * float(i) / 14.0
            var r: float = 20.0 if i % 2 == 0 else randf_range(8.0, 12.0)
            shape.append(Vector2.from_angle(a) * r)


## Gibt false zurück, wenn der Effekt vorbei ist.
func tick(delta: float) -> bool:
    life -= delta
    t += delta
    match kind:
        Kind.BULLET:
            position += dir * speed * delta
        Kind.COIN:
            queue_redraw()
        Kind.SPLAT:
            if life < 1.0:
                modulate.a = maxf(life, 0.0)
        Kind.TEXT:
            position.y -= 70.0 * delta
            modulate.a = clampf(life / 0.4, 0.0, 1.0)
    return life > 0.0


func _draw() -> void:
    match kind:
        Kind.BULLET:
            draw_line(Vector2(0, -14), Vector2(0, 14), Color("ffe14d"), 10.0, true)
            draw_line(Vector2(0, -12), Vector2(0, 12), Color.WHITE, 4.0, true)
        Kind.COIN:
            var bob: float = sin(t * 5.0) * 4.0
            P.coin(self, Vector2(0, bob), 1.7)
        Kind.SPLAT:
            P.poly(self, shape, Color("a31d1d"), Color("5a0c0c"), 2.5)
            P.circle(self, Vector2(-4, -4), 6, Color("c93a3a"))
            P.circle(self, Vector2(22, -18), 4, Color("a31d1d"))
            P.circle(self, Vector2(-23, 14), 3, Color("a31d1d"))
        Kind.TEXT:
            var font: Font = ThemeDB.fallback_font
            var size: int = 34 if text.length() < 6 else 44
            draw_string_outline(font, Vector2(-250, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 500, size, 10, Color("3a2a1a"))
            draw_string(font, Vector2(-250, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 500, size, color)
