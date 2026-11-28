extends RefCounted
## Das Upgrade-System der Garage. Jede Verbesserung hat 8 Stufen.
## Hier stehen alle Zahlen an einer Stelle, damit man sie leicht anpassen kann.

const SAVE = preload("res://scripts/save.gd")
const P = preload("res://scripts/paint.gd")

const MAX_LEVEL := 8
const IDS := ["armor", "damage", "rate", "speed"]

const NAMES := {"armor": "Panzerung", "damage": "Schaden", "rate": "Feuerrate", "speed": "Tempo"}
const COLORS := {"armor": Color("9aa3ab"), "damage": Color("ff6b5a"), "rate": Color("ffd23f"), "speed": Color("7fd3f0")}
# Preis für Stufe 1, jede weitere Stufe kostet 70 % mehr
const BASE_COST := {"armor": 100, "damage": 120, "rate": 150, "speed": 80}
const COST_GROWTH := 1.7


static func level(id: String) -> int:
    return int(SAVE.get_val("upgrades", id, 0))


## Wert des Upgrades auf einer Stufe (Stufe -1 = aktuelle Stufe)
static func value(id: String, lvl: int = -1) -> float:
    if lvl < 0:
        lvl = level(id)
    match id:
        "armor":
            return 100.0 + 30.0 * lvl       # Panzerung
        "damage":
            return 10.0 + 4.0 * lvl         # Schaden pro Schuss
        "rate":
            return 3.0 + 0.6 * lvl          # Schüsse pro Sekunde
        "speed":
            return 340.0 + 25.0 * lvl       # Höchsttempo
    return 0.0


static func value_text(id: String, lvl: int) -> String:
    var v: float = value(id, lvl)
    match id:
        "rate":
            return "%.1f/s" % v
        "speed":
            return "%d km/h" % int(v / 4.0)
    return str(int(v))


static func cost(id: String) -> int:
    var lvl: int = level(id)
    var c: float = BASE_COST[id] * pow(COST_GROWTH, lvl)
    return int(round(c / 10.0)) * 10


static func can_buy(id: String) -> bool:
    return level(id) < MAX_LEVEL and SAVE.total_coins() >= cost(id)


static func buy(id: String) -> bool:
    if level(id) >= MAX_LEVEL:
        return false
    if not SAVE.spend_coins(cost(id)):
        return false
    SAVE.set_val("upgrades", id, level(id) + 1)
    return true


## Symbol für die Garage-Karten
static func draw_icon(ci: CanvasItem, id: String, c: Vector2, s: float) -> void:
    var ink := Color("1e140b")
    P.box(ci, Rect2(c - Vector2(30, 30) * s, Vector2(60, 60) * s), COLORS[id], 14 * s, ink, 4 * s)
    match id:
        "armor":
            var shield := PackedVector2Array([Vector2(0, -20), Vector2(17, -13), Vector2(15, 6), Vector2(0, 20),
                Vector2(-15, 6), Vector2(-17, -13)])
            for i in shield.size():
                shield[i] = c + shield[i] * s
            P.poly(ci, shield, Color("dfe6ea"), ink, 3 * s)
            P.circle(ci, c + Vector2(0, -2) * s, 5 * s, Color("6c757e"))
        "damage":
            var star := PackedVector2Array()
            for i in 16:
                var r: float = 21.0 if i % 2 == 0 else 9.0
                star.append(c + Vector2.from_angle(TAU * i / 16.0) * r * s)
            P.poly(ci, star, Color("ffd23f"), ink, 3 * s)
            P.circle(ci, c, 6 * s, Color("fff6c4"))
        "rate":
            for i in 3:
                var x: float = (float(i) - 1.0) * 13.0
                P.box(ci, Rect2(c + Vector2(x - 5, -18) * s, Vector2(10, 32) * s), Color("b5820b"), 5 * s, ink, 3 * s)
        "speed":
            for i in 2:
                var x: float = -10.0 + i * 14.0
                var chev := PackedVector2Array([c + Vector2(x - 6, -16) * s, c + Vector2(x + 8, 0) * s,
                    c + Vector2(x - 6, 16) * s, c + Vector2(x - 1, 0) * s])
                P.poly(ci, chev, Color.WHITE, ink, 3 * s)
