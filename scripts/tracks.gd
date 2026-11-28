extends Node2D
## Reifenspuren hinter dem Auto. Alte Spuren verblassen langsam.

const MAX_POINTS := 260
const STEP := 14.0                 # alle 14 Pixel ein neuer Spurpunkt
const COLOR := Color(0.55, 0.4, 0.22)

var _left := PackedVector2Array()
var _right := PackedVector2Array()
var _last := Vector2.INF


func _ready() -> void:
    z_index = -5


## Mit der Position der beiden Hinterräder aufrufen.
func add(left: Vector2, right: Vector2) -> void:
    var mid: Vector2 = (left + right) * 0.5
    if _last != Vector2.INF and mid.distance_to(_last) < STEP:
        return
    # Große Sprünge (z. B. Neustart) nicht verbinden
    if _last != Vector2.INF and mid.distance_to(_last) > STEP * 6.0:
        _left.append(Vector2.INF)
        _right.append(Vector2.INF)
    _last = mid
    _left.append(left)
    _right.append(right)
    if _left.size() > MAX_POINTS:
        _left = _left.slice(_left.size() - MAX_POINTS)
        _right = _right.slice(_right.size() - MAX_POINTS)
    queue_redraw()


func _draw() -> void:
    _draw_track(_left)
    _draw_track(_right)


func _draw_track(pts: PackedVector2Array) -> void:
    var n: int = pts.size()
    for i in range(1, n):
        var a: Vector2 = pts[i - 1]
        var b: Vector2 = pts[i]
        if a == Vector2.INF or b == Vector2.INF:
            continue
        var age: float = float(i) / float(n)        # 0 = alt, 1 = neu
        var c := COLOR
        c.a = 0.45 * age
        # Profil: kurze Querstriche statt einer durchgehenden Linie
        draw_line(a, b, c, 18.0, false)
        if i % 2 == 0:
            var side: Vector2 = (b - a).normalized().orthogonal() * 8.0
            var dark := Color(0.4, 0.28, 0.14, 0.35 * age)
            draw_line(b - side, b + side, dark, 4.0, true)
