extends Node2D
## Reifenspuren hinter dem Auto. Sie bleiben liegen und werden gelöscht,
## sobald sie außerhalb des Bildschirms liegen.
## Die Spuren sind in kleine Stücke aufgeteilt: Nur das neueste Stück wird
## beim Fahren neu gezeichnet, alte Stücke bleiben unverändert. Das spart Leistung.

const STEP := 14.0                       # alle 14 Pixel ein neuer Spurpunkt
const POINTS_PER_CHUNK := 24
const WIDTH := 16.0
const COLOR := Color(0.74, 0.56, 0.32)   # etwas dunkler als der Sand
const VIEW_HALF := Vector2(520, 800)     # halbe Bildschirmgröße plus Rand

var _chunks: Array = []                  # je Eintrag: [Node2D, links, rechts, Bereich]
var _current: Array = []
var _last := Vector2.INF


func _ready() -> void:
    z_index = -5


## Mit der Position der beiden Hinterräder aufrufen.
func add(left: Vector2, right: Vector2) -> void:
    var mid: Vector2 = (left + right) * 0.5
    if _last != Vector2.INF and mid.distance_to(_last) < STEP:
        return
    var jump: bool = _last == Vector2.INF or mid.distance_to(_last) > STEP * 6.0
    _last = mid
    if jump or _current.is_empty() or _current[1].size() >= POINTS_PER_CHUNK:
        var prev: Array = _current
        _current = _new_chunk()
        # an das vorige Stück anschließen, damit keine Lücke entsteht
        if not jump and not prev.is_empty():
            _current[1].append(prev[1][-1])
            _current[2].append(prev[2][-1])
    _current[1].append(left)
    _current[2].append(right)
    _current[3] = _current[3].expand(left).expand(right)
    _current[0].queue_redraw()


func _new_chunk() -> Array:
    var node := Node2D.new()
    add_child(node)
    var chunk: Array = [node, [], [], Rect2(_last, Vector2.ZERO)]
    node.draw.connect(_draw_chunk.bind(chunk))
    _chunks.append(chunk)
    return chunk


## Stücke löschen, die nicht mehr zu sehen sind.
func prune(view_center: Vector2) -> void:
    var view := Rect2(view_center - VIEW_HALF, VIEW_HALF * 2.0)
    for chunk in _chunks.duplicate():
        if chunk == _current:
            continue
        var r: Rect2 = chunk[3]
        if not view.intersects(r.grow(WIDTH)):
            chunk[0].queue_free()
            _chunks.erase(chunk)


func _draw_chunk(chunk: Array) -> void:
    var node: Node2D = chunk[0]
    for pts in [chunk[1], chunk[2]]:
        if pts.size() >= 2:
            node.draw_polyline(PackedVector2Array(pts), COLOR, WIDTH)
