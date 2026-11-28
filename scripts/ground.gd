extends Node2D
## Der Wüstenboden mit Deko. Wird einmal gezeichnet.
## obstacles: feste Hindernisse (zurzeit keine, damit nichts das Auto stoppt).
## Kleine Gegenstände (Fässer, Reifen, Kakteen, Knochen) sind eigene Objekte
## (prop.gd), die man umfahren kann. spawn_props() legt sie an.

const P = preload("res://scripts/paint.gd")
const PROP = preload("res://scripts/prop.gd")

var arena: Rect2 = Rect2(0, 0, 4400, 6400)
var obstacles: Array = []
var _props: Array = []        # fest gezeichnet (Wracks)
var loose_props: Array = []   # umfahrbar


func _ready() -> void:
    z_index = -10
    var rng := RandomNumberGenerator.new()
    rng.seed = 4711
    var safe_center: Vector2 = arena.get_center()
    var kinds := ["barrel", "barrels", "tire", "cactus", "wreck", "bone", "bone", "cactus"]
    var count: int = int(arena.get_area() / 100000.0)
    for i in count:
        var p := Vector2(rng.randf_range(arena.position.x + 120, arena.end.x - 120),
            rng.randf_range(arena.position.y + 120, arena.end.y - 120))
        if p.distance_to(safe_center) < 260:
            continue
        var k: String = kinds[rng.randi() % kinds.size()]
        var ang: float = rng.randf() * TAU
        loose_props.append([k, p, ang])


## Legt die umfahrbaren Gegenstände als eigene Objekte unter parent an.
func spawn_props(parent: Node) -> Array:
    var list: Array = []
    for lp in loose_props:
        var pr = PROP.new()
        pr.setup(lp[0], lp[2])
        pr.position = lp[1]
        parent.add_child(pr)
        list.append(pr)
    return list


func _draw() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 1234
    # Außerhalb der Arena dunkler Sand, innen heller
    draw_rect(arena.grow(1400), Color("c4955a"))
    draw_rect(arena, Color("e6bd72"))
    # Sandflecken
    var patches: int = int(arena.get_area() / 30000.0)
    for i in patches:
        var p := Vector2(rng.randf_range(arena.position.x, arena.end.x), rng.randf_range(arena.position.y, arena.end.y))
        var col := Color("d9ab5e") if rng.randf() > 0.5 else Color("efcb86")
        col.a = 0.7
        P.ellipse(self, p, rng.randf_range(50, 140), rng.randf_range(25, 65), col)
    # Alte Straßen quer durch die Wüste
    for frac in [0.18, 0.5, 0.82]:
        var road := PackedVector2Array()
        var base_y: float = arena.position.y + arena.size.y * frac
        var phase: float = rng.randf() * TAU
        for i in 41:
            var x: float = arena.position.x - 100 + (arena.size.x + 200) * float(i) / 40.0
            road.append(Vector2(x, base_y + sin(float(i) * 0.35 + phase) * 160))
        draw_polyline(road, Color(0.69, 0.54, 0.32, 0.55), 130, true)
        for i in 40:
            if i % 2 == 0:
                draw_line(road[i], road[i + 1], Color(0.95, 0.89, 0.69, 0.7), 7, true)
    # Risse im Boden
    var cracks: int = int(arena.get_area() / 90000.0)
    for i in cracks:
        var p := Vector2(rng.randf_range(arena.position.x, arena.end.x), rng.randf_range(arena.position.y, arena.end.y))
        var crack := PackedVector2Array([p])
        for j in 3:
            p += Vector2(rng.randf_range(-24, 24), rng.randf_range(-24, 24))
            crack.append(p)
        draw_polyline(crack, Color("a57d45"), 4, true)
    # Deko-Gegenstände
    for prop in _props:
        var k: String = prop[0]
        var p: Vector2 = prop[1]
        var ang: float = prop[2]
        if k == "wreck":
            P.wreck(self, p, ang)
    # Felsen als Rand der Arena
    var step := 64.0
    var x := arena.position.x
    while x <= arena.end.x:
        P.rock(self, Vector2(x, arena.position.y), rng.randf_range(26, 40))
        P.rock(self, Vector2(x, arena.end.y), rng.randf_range(26, 40))
        x += step
    var y := arena.position.y
    while y <= arena.end.y:
        P.rock(self, Vector2(arena.position.x, y), rng.randf_range(26, 40))
        P.rock(self, Vector2(arena.end.x, y), rng.randf_range(26, 40))
        y += step
