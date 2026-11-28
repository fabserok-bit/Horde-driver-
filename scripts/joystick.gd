extends Control
## Daumen-Joystick: Irgendwo auf den Bildschirm tippen und ziehen.
## vec ist die Richtung (Länge 0 bis 1).

const RADIUS := 110.0
const TOP_DEAD_ZONE := 260.0   # oben sind Anzeigen und der Pause-Knopf

var vec: Vector2 = Vector2.ZERO
var enabled: bool = true
var _touch_id: int = -1
var _origin: Vector2 = Vector2.ZERO
var _knob: Vector2 = Vector2.ZERO


func _input(event: InputEvent) -> void:
    if not enabled:
        return
    if event is InputEventScreenTouch:
        var e := event as InputEventScreenTouch
        if e.pressed and _touch_id == -1 and e.position.y > TOP_DEAD_ZONE:
            _touch_id = e.index
            _origin = e.position
            _knob = e.position
            vec = Vector2.ZERO
        elif not e.pressed and e.index == _touch_id:
            _touch_id = -1
            vec = Vector2.ZERO
        queue_redraw()
    elif event is InputEventScreenDrag:
        var d := event as InputEventScreenDrag
        if d.index != _touch_id:
            return
        var off: Vector2 = d.position - _origin
        if off.length() > RADIUS:
            off = off.normalized() * RADIUS
        _knob = _origin + off
        vec = off / RADIUS
        queue_redraw()


func release() -> void:
    _touch_id = -1
    vec = Vector2.ZERO
    queue_redraw()


func _draw() -> void:
    if not enabled:
        return
    var base: Vector2 = _origin
    var knob: Vector2 = _knob
    var alpha := 1.0
    if _touch_id == -1:
        base = Vector2(size.x * 0.5, size.y - 230)
        knob = base
        alpha = 0.6
        var font: Font = ThemeDB.fallback_font
        draw_string(font, Vector2(0, size.y - 70), "Daumen ziehen zum Lenken", HORIZONTAL_ALIGNMENT_CENTER, size.x, 28, Color(0.35, 0.24, 0.11, 0.8))
    draw_circle(base, RADIUS, Color(1, 1, 1, 0.18 * alpha), true, -1.0, true)
    draw_arc(base, RADIUS, 0, TAU, 48, Color(1, 1, 1, 0.5 * alpha), 4, true)
    draw_circle(knob, 48, Color(1, 1, 1, 0.55 * alpha), true, -1.0, true)
    draw_arc(knob, 48, 0, TAU, 32, Color(0.23, 0.16, 0.1, 0.4 * alpha), 4, true)
