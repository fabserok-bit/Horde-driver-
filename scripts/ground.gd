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
    _build_tiles()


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


const TILE := 1100.0

var _tiles: Dictionary = {}   # Kachel-Index -> Liste von Zeichen-Befehlen


## Der Boden wird in Kacheln aufgeteilt. Godot zeichnet dann nur die Kacheln,
## die gerade auf dem Bildschirm zu sehen sind. Das spart viel Leistung.
func _build_tiles() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 1234
    var patches: int = int(arena.get_area() / 30000.0)
    for i in patches:
        var p := Vector2(rng.randf_range(arena.position.x, arena.end.x), rng.randf_range(arena.position.y, arena.end.y))
        var col := Color("d9ab5e") if rng.randf() > 0.5 else Color("efcb86")
        col.a = 0.7
        _add(p, ["patch", p, rng.randf_range(50, 140), rng.randf_range(25, 65), col])
    for frac in [0.18, 0.5, 0.82]:
        var road := PackedVector2Array()
        var base_y: float = arena.position.y + arena.size.y * frac
        var phase: float = rng.randf() * TAU
        for i in 41:
            var x: float = arena.position.x - 100 + (arena.size.x + 200) * float(i) / 40.0
            road.append(Vector2(x, base_y + sin(float(i) * 0.35 + phase) * 160))
        for i in 40:
            var mid: Vector2 = (road[i] + road[i + 1]) * 0.5
            _add(mid, ["road", road[i], road[i + 1], i % 2 == 0])
    var cracks: int = int(arena.get_area() / 90000.0)
    for i in cracks:
        var p := Vector2(rng.randf_range(arena.position.x, arena.end.x), rng.randf_range(arena.position.y, arena.end.y))
        var crack := PackedVector2Array([p])
        for j in 3:
            p += Vector2(rng.randf_range(-24, 24), rng.randf_range(-24, 24))
            crack.append(p)
        _add(crack[0], ["crack", crack])
    var x := arena.position.x
    while x <= arena.end.x:
        _add(Vector2(x, arena.position.y), ["rock", Vector2(x, arena.position.y), rng.randf_range(26, 40)])
        _add(Vector2(x, arena.end.y), ["rock", Vector2(x, arena.end.y), rng.randf_range(26, 40)])
        x += 64.0
    var y := arena.position.y
    while y <= arena.end.y:
        _add(Vector2(arena.position.x, y), ["rock", Vector2(arena.position.x, y), rng.randf_range(26, 40)])
        _add(Vector2(arena.end.x, y), ["rock", Vector2(arena.end.x, y), rng.randf_range(26, 40)])
        y += 64.0
    # Straßen zuerst, dann Flecken und Risse darüber, Felsen zuletzt
    var order := {"road": 0, "patch": 1, "crack": 2, "rock": 3}
    for key in _tiles.keys():
        var list: Array = _tiles[key]
        list.sort_custom(func(a, b): return order[a[0]] < order[b[0]])
        var tile := Node2D.new()
        add_child(tile)
        tile.draw.connect(_draw_tile.bind(tile, list))


func _add(at: Vector2, cmd: Array) -> void:
    var key := Vector2i(int(floor(at.x / TILE)), int(floor(at.y / TILE)))
    if not _tiles.has(key):
        _tiles[key] = []
    _tiles[key].append(cmd)


func _draw_tile(tile: Node2D, list: Array) -> void:
    for cmd in list:
        match cmd[0]:
            "patch":
                P.ellipse(tile, cmd[1], cmd[2], cmd[3], cmd[4])
            "road":
                tile.draw_line(cmd[1], cmd[2], Color(0.79, 0.64, 0.4), 130)
                tile.draw_circle(cmd[2], 65, Color(0.79, 0.64, 0.4))
                if cmd[3]:
                    tile.draw_line(cmd[1], cmd[2], Color(0.95, 0.89, 0.69, 0.7), 7)
            "crack":
                tile.draw_polyline(cmd[1], Color("a57d45"), 4)
            "rock":
                P.rock(tile, cmd[1], cmd[2])


func _draw() -> void:
    # Außerhalb der Arena dunkler Sand, innen heller (der Rest liegt in den Kacheln)
    draw_rect(arena.grow(1400), Color("c4955a"))
    draw_rect(arena, Color("e6bd72"))
