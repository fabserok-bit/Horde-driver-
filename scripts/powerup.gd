extends Node2D
## Power-up, das große Zombies manchmal fallen lassen.
## REPAIR: Panzerung auffüllen, TURBO: schneller fahren,
## RAPID: Dauerfeuer, MAGNET: Münzen von weit weg anziehen.

const P = preload("res://scripts/paint.gd")

const KINDS := ["repair", "turbo", "rapid", "magnet"]
const NAMES := {"repair": "REPARATUR!", "turbo": "TURBO!", "rapid": "DAUERFEUER!", "magnet": "MÜNZ-MAGNET!"}
const COLORS := {"repair": Color("3fbf4f"), "turbo": Color("2f8cff"), "rapid": Color("ff5a3a"), "magnet": Color("9b5cff")}
const DURATION := {"repair": 0.0, "turbo": 7.0, "rapid": 7.0, "magnet": 10.0}

var kind: String = "repair"
var life: float = 15.0
var t: float = 0.0


func tick(delta: float) -> bool:
    life -= delta
    t += delta
    # kurz vor dem Verschwinden blinken
    visible = life > 3.0 or fmod(t, 0.3) < 0.18
    queue_redraw()
    return life > 0.0


func _draw() -> void:
    var bob: float = sin(t * 4.0) * 6.0
    var pulse: float = 1.0 + sin(t * 6.0) * 0.08
    P.ellipse(self, Vector2(4, 30), 34, 12, Color(0, 0, 0, 0.2))
    draw_arc(Vector2(0, bob), 46 * pulse, 0, TAU, 40, Color(1, 1, 1, 0.6), 5, true)
    draw_icon(self, kind, Vector2(0, bob), 1.0)


## Zeichnet das runde Symbol (auch für die Anzeige oben im Bildschirm).
static func draw_icon(ci: CanvasItem, k: String, c: Vector2, s: float) -> void:
    var ink := Color("1e140b")
    P.circle(ci, c, 36 * s, COLORS[k], ink, 4 * s)
    P.circle(ci, c + Vector2(-10, -12) * s, 9 * s, Color(1, 1, 1, 0.35))
    var w := Color.WHITE
    match k:
        "repair":
            P.box(ci, Rect2(c + Vector2(-7, -22) * s, Vector2(14, 44) * s), w, 4 * s, ink, 3 * s)
            P.box(ci, Rect2(c + Vector2(-22, -7) * s, Vector2(44, 14) * s), w, 4 * s, ink, 3 * s)
            ci.draw_rect(Rect2(c + Vector2(-5, -5) * s, Vector2(10, 10) * s), w)
        "turbo":
            var bolt := PackedVector2Array([Vector2(4, -26), Vector2(-14, 4), Vector2(-1, 4), Vector2(-6, 26),
                Vector2(14, -6), Vector2(1, -6), Vector2(8, -26)])
            for i in bolt.size():
                bolt[i] = c + bolt[i] * s
            P.poly(ci, bolt, Color("ffd23f"), ink, 3 * s)
        "rapid":
            for i in 3:
                var x: float = (float(i) - 1.0) * 14.0
                P.box(ci, Rect2(c + Vector2(x - 5, -20) * s, Vector2(10, 34) * s), Color("ffd23f"), 5 * s, ink, 3 * s)
                P.circle(ci, c + Vector2(x, -18) * s, 4 * s, Color("fff6c4"))
        "magnet":
            ci.draw_arc(c + Vector2(0, -2) * s, 15 * s, 0.0, PI, 20, ink, 16 * s, true)
            ci.draw_arc(c + Vector2(0, -2) * s, 15 * s, 0.0, PI, 20, Color("ff4d5e"), 10 * s, true)
            for x in [-15.0, 15.0]:
                P.box(ci, Rect2(c + Vector2(x - 6, -20) * s, Vector2(12, 16) * s), Color("dfe6ea"), 2 * s, ink, 3 * s)
