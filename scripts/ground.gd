extends Node2D
## Der Wüstenboden mit Deko. Wird einmal gezeichnet.
## obstacles: Hindernisse, an denen das Auto abprallt (Position und Radius).

const P = preload("res://scripts/paint.gd")

var arena: Rect2 = Rect2(0, 0, 1800, 2600)
var obstacles: Array = []
var _props: Array = []


func _ready() -> void:
    z_index = -10
    var rng := RandomNumberGenerator.new()
    rng.seed = 4711
    var safe_center: Vector2 = arena.get_center()
    var kinds := ["barrel", "barrels", "tire", "cactus", "wreck", "bone", "bone", "cactus"]
    for i in 34:
        var p := Vector2(rng.randf_range(arena.position.x + 120, arena.end.x - 120),
            rng.randf_range(arena.position.y + 120, arena.end.y - 120))
        if p.distance_to(safe_center) < 260:
            continue
        var k: String = kinds[rng.randi() % kinds.size()]
        var ang: float = rng.randf() * TAU
        _props.append([k, p, ang])
        match k:
            "barrel", "tire":
                obstacles.append([p, 26.0])
            "barrels":
                obstacles.append([p + Vector2(10, 8), 46.0])
            "cactus":
                obstacles.append([p, 36.0])
            "wreck":
                obstacles.append([p, 70.0])


func _draw() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 1234
    # Außerhalb der Arena dunkler Sand, innen heller
    draw_rect(arena.grow(1400), Color("c4955a"))
    draw_rect(arena, Color("e6bd72"))
    # Sandflecken
    for i in 160:
        var p := Vector2(rng.randf_range(arena.position.x, arena.end.x), rng.randf_range(arena.position.y, arena.end.y))
        var col := Color("d9ab5e") if rng.randf() > 0.5 else Color("efcb86")
        col.a = 0.7
        P.ellipse(self, p, rng.randf_range(50, 140), rng.randf_range(25, 65), col)
    # Alte Straße quer durch die Wüste
    var road := PackedVector2Array()
    for i in 21:
        var x: float = arena.position.x - 100 + (arena.size.x + 200) * float(i) / 20.0
        road.append(Vector2(x, arena.position.y + 700 + sin(float(i) * 0.5) * 120))
    draw_polyline(road, Color(0.69, 0.54, 0.32, 0.55), 130, true)
    for i in 20:
        if i % 2 == 0:
            draw_line(road[i], road[i + 1], Color(0.95, 0.89, 0.69, 0.7), 7, true)
    # Risse im Boden
    for i in 50:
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
        match k:
            "barrel":
                P.barrel(self, p, 1.8)
            "barrels":
                P.barrel(self, p, 1.8)
                P.barrel(self, p + Vector2(44, 30), 1.6)
            "tire":
                P.tire(self, p, 1.8)
                P.tire(self, p + Vector2(28, 34), 1.5)
            "cactus":
                P.cactus(self, p, 1.8)
            "wreck":
                P.wreck(self, p, ang)
            "bone":
                P.bone(self, p, ang)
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
