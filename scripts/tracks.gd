extends Node2D
## Reifenspuren hinter dem Auto. Sie bleiben liegen, wo sie entstanden sind,
## und werden gelöscht, sobald sie außerhalb des Bildschirms liegen.

const STEP := 12.0                   # alle 12 Pixel ein neues Spurstück
const WIDTH := 16.0
const COLOR := Color(0.74, 0.56, 0.32)   # etwas dunkler als der Sand
const KEEP_DIST := Vector2(560, 840)     # halbe Bildschirmgröße plus Rand

var _segs: Array = []                # je Eintrag: [von, bis] für ein Rad
var _last_l := Vector2.INF
var _last_r := Vector2.INF


func _ready() -> void:
    z_index = -5


## Mit der Position der beiden Hinterräder aufrufen.
func add(left: Vector2, right: Vector2) -> void:
    if _last_l == Vector2.INF or left.distance_to(_last_l) > STEP * 6.0:
        _last_l = left
        _last_r = right
        return
    if left.distance_to(_last_l) < STEP and right.distance_to(_last_r) < STEP:
        return
    _segs.append([_last_l, left])
    _segs.append([_last_r, right])
    _last_l = left
    _last_r = right
    queue_redraw()


## Spuren löschen, die nicht mehr zu sehen sind.
func prune(view_center: Vector2) -> void:
    var keep: Array = []
    for s in _segs:
        var d: Vector2 = (s[1] - view_center).abs()
        if d.x < KEEP_DIST.x and d.y < KEEP_DIST.y:
            keep.append(s)
    if keep.size() != _segs.size():
        _segs = keep
        queue_redraw()


func _draw() -> void:
    for s in _segs:
        draw_line(s[0], s[1], COLOR, WIDTH, false)
    for s in _segs:
        draw_circle(s[1], WIDTH * 0.5, COLOR, true, -1.0, true)
