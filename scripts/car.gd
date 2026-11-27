extends Node2D
## Das Auto des Spielers. Die Werte hier werden später in der Garage verbessert.

const P = preload("res://scripts/paint.gd")
const TURRET = preload("res://scripts/turret.gd")

var velocity: Vector2 = Vector2.ZERO
var max_speed: float = 340.0      # Tempo
var turn_speed: float = 4.5
var armor_max: float = 100.0      # Panzerung
var armor: float = 100.0
var radius: float = 58.0          # Größe für Zusammenstöße
var turret: Node2D


func _ready() -> void:
    scale = Vector2(1.35, 1.35)
    turret = TURRET.new()
    turret.position = Vector2(0, -6)
    add_child(turret)


## stick: Richtung vom Daumen-Joystick (Länge 0 bis 1)
func drive(stick: Vector2, delta: float) -> void:
    if stick.length() > 0.12:
        var target_angle: float = stick.angle() + PI / 2.0
        rotation = lerp_angle(rotation, target_angle, clampf(turn_speed * delta, 0.0, 1.0))
        var forward: Vector2 = Vector2.UP.rotated(rotation)
        var want: Vector2 = forward * max_speed * minf(stick.length(), 1.0)
        velocity = velocity.lerp(want, clampf(3.0 * delta, 0.0, 1.0))
    else:
        velocity = velocity.lerp(Vector2.ZERO, clampf(2.5 * delta, 0.0, 1.0))
    position += velocity * delta


func muzzle_position() -> Vector2:
    return turret.global_position + Vector2.UP.rotated(turret.global_rotation) * 66.0 * scale.x


func _draw() -> void:
    var steel_out := Color("3b4148")
    var orange_out := Color("5a2a08")
    # Schatten
    P.ellipse(self, Vector2(6, 8), 44, 70, Color(0, 0, 0, 0.22))
    # Räder
    for r in [Rect2(-46, -52, 16, 30), Rect2(30, -52, 16, 30), Rect2(-46, 26, 16, 32), Rect2(30, 26, 16, 32)]:
        P.box(self, r, Color("2b2b2b"), 5, Color("111111"))
    # Stachel-Stoßstange
    var spikes := PackedVector2Array([
        Vector2(-36, -66), Vector2(-30, -80), Vector2(-22, -66), Vector2(-14, -80), Vector2(-6, -66),
        Vector2(2, -80), Vector2(10, -66), Vector2(18, -80), Vector2(26, -66), Vector2(32, -80), Vector2(38, -66)])
    P.poly(self, spikes, Color("cfd6dc"), steel_out, 3)
    P.box(self, Rect2(-40, -70, 80, 12), Color("8c959e"), 4, steel_out)
    # Karosserie
    P.box(self, Rect2(-36, -62, 72, 128), Color("f07c22"), 18, orange_out, 3.5)
    draw_rect(Rect2(-8, -60, 16, 40), Color("ffd23f"))
    # Panzerplatten an der Seite
    P.box(self, Rect2(-42, -16, 12, 38), Color("9aa3ab"), 3, steel_out)
    P.box(self, Rect2(30, -16, 12, 38), Color("9aa3ab"), 3, steel_out)
    for b in [Vector2(-36, -10), Vector2(-36, 16), Vector2(36, -10), Vector2(36, 16)]:
        P.circle(self, b, 2, steel_out)
    # Frontscheibe und Fahrerhaus
    var glass := PackedVector2Array([Vector2(-26, -22), Vector2(-13, -26), Vector2(0, -27), Vector2(13, -26),
        Vector2(26, -22), Vector2(22, 0), Vector2(-22, 0)])
    P.poly(self, glass, Color("7fd3f0"), Color("24414d"), 3)
    P.poly(self, PackedVector2Array([Vector2(-18, -20), Vector2(-6, -24), Vector2(-12, -6)]), Color(0.84, 0.96, 1.0, 0.8))
    P.box(self, Rect2(-24, 0, 48, 44), Color("d96a16"), 8, orange_out)
    P.box(self, Rect2(-30, 50, 60, 12), Color("8c959e"), 4, steel_out)
    # Scheinwerfer
    P.circle(self, Vector2(-24, -56), 5, Color("fff7c2"), orange_out, 2)
    P.circle(self, Vector2(24, -56), 5, Color("fff7c2"), orange_out, 2)
