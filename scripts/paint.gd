extends RefCounted
## Zeichen-Helfer für den Cartoon-Stil: kräftige Farben, dicke dunkle Umrisse.
## Alle Grafiken im Spiel werden mit diesen Funktionen per Code gezeichnet.

const INK := Color("1e140b")


static func box(ci: CanvasItem, rect: Rect2, fill: Color, radius: float, border: Color = INK, bw: float = 3.0) -> void:
    var sb := StyleBoxFlat.new()
    sb.bg_color = fill
    sb.set_corner_radius_all(int(radius))
    sb.set_border_width_all(int(round(bw)))
    sb.border_color = border
    sb.anti_aliasing = true
    ci.draw_style_box(sb, rect)


static func circle(ci: CanvasItem, pos: Vector2, r: float, fill: Color, border: Color = Color.TRANSPARENT, bw: float = 3.0) -> void:
    ci.draw_circle(pos, r, fill, true, -1.0, true)
    if border.a > 0.0:
        ci.draw_arc(pos, r, 0.0, TAU, 40, border, bw, true)


static func ellipse(ci: CanvasItem, pos: Vector2, rx: float, ry: float, fill: Color, border: Color = Color.TRANSPARENT, bw: float = 3.0) -> void:
    var pts := PackedVector2Array()
    for i in 40:
        var a: float = TAU * float(i) / 40.0
        pts.append(pos + Vector2(cos(a) * rx, sin(a) * ry))
    ci.draw_colored_polygon(pts, fill)
    if border.a > 0.0:
        pts.append(pts[0])
        ci.draw_polyline(pts, border, bw, true)


static func poly(ci: CanvasItem, pts: PackedVector2Array, fill: Color, border: Color = Color.TRANSPARENT, bw: float = 3.0) -> void:
    ci.draw_colored_polygon(pts, fill)
    if border.a > 0.0:
        var closed := PackedVector2Array(pts)
        closed.append(pts[0])
        ci.draw_polyline(closed, border, bw, true)


# --- Deko-Gegenstände für die Wüste ---

static func barrel(ci: CanvasItem, p: Vector2, s: float) -> void:
    ellipse(ci, p + Vector2(3, 4) * s, 15 * s, 13 * s, Color(0, 0, 0, 0.18))
    circle(ci, p, 14 * s, Color("c0392b"), Color("5c1a12"), 3)
    ci.draw_arc(p, 9 * s, 0.0, TAU, 32, Color("8e2a1f"), 2.5, true)
    circle(ci, p + Vector2(-4, -3) * s, 2.5 * s, Color("5c1a12"))


static func tire(ci: CanvasItem, p: Vector2, s: float) -> void:
    circle(ci, p, 13 * s, Color("3a3a3a"), Color("1b1b1b"), 3)
    circle(ci, p, 6 * s, Color("a98b5c"), Color("1b1b1b"), 2.5)


static func cactus(ci: CanvasItem, p: Vector2, s: float) -> void:
    var green := Color("5aa64a")
    var dark := Color("264d1f")
    ellipse(ci, p + Vector2(4, 6) * s, 22 * s, 18 * s, Color(0, 0, 0, 0.15))
    circle(ci, p + Vector2(-17, -6) * s, 8 * s, green, dark, 3)
    circle(ci, p + Vector2(15, 9) * s, 7 * s, green, dark, 3)
    circle(ci, p, 17 * s, green, dark, 3)
    ci.draw_line(p + Vector2(0, -12) * s, p + Vector2(0, 12) * s, Color("3f8233"), 2.5, true)
    ci.draw_line(p + Vector2(-12, 0) * s, p + Vector2(12, 0) * s, Color("3f8233"), 2.5, true)
    circle(ci, p + Vector2(-5, -9) * s, 3 * s, Color("ff7aa8"))


static func rock(ci: CanvasItem, p: Vector2, r: float) -> void:
    ellipse(ci, p + Vector2(4, 6), r, r * 0.8, Color(0, 0, 0, 0.18))
    circle(ci, p, r, Color("a08664"), Color("4a3a26"), 3)
    circle(ci, p + Vector2(-r * 0.3, -r * 0.3), r * 0.35, Color("bba07a"))


static func bone(ci: CanvasItem, p: Vector2, ang: float) -> void:
    var d := Vector2.from_angle(ang) * 14.0
    var n := Vector2.from_angle(ang + PI / 2.0) * 3.0
    var fill := Color("fff8e8")
    var out := Color("8c7a5a")
    ci.draw_line(p - d, p + d, out, 9.0, true)
    for e in [p - d, p + d]:
        circle(ci, e + n, 4, fill, out, 2)
        circle(ci, e - n, 4, fill, out, 2)
    ci.draw_line(p - d, p + d, fill, 5.0, true)


static func wreck(ci: CanvasItem, p: Vector2, ang: float) -> void:
    ci.draw_set_transform(p, ang, Vector2.ONE)
    box(ci, Rect2(-26, -48, 52, 96), Color("7a8f8a"), 12, Color("2f3a37"))
    box(ci, Rect2(-18, -20, 36, 30), Color("4a5a56"), 5, Color("2f3a37"))
    circle(ci, Vector2(-8, 22), 8, Color(0.69, 0.38, 0.23, 0.8))
    circle(ci, Vector2(10, -34), 6, Color(0.69, 0.38, 0.23, 0.8))
    ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func coin(ci: CanvasItem, p: Vector2, s: float) -> void:
    ellipse(ci, p + Vector2(1.5, 3) * s, 10 * s, 6 * s, Color(0, 0, 0, 0.15))
    circle(ci, p, 10 * s, Color("ffd23f"), Color("b5820b"), 2.5)
    ci.draw_arc(p, 5.5 * s, 0.0, TAU, 24, Color("e6a817"), 2.0, true)
    ci.draw_arc(p, 7 * s, PI * 1.05, PI * 1.45, 8, Color("fff6c4"), 2.2, true)
