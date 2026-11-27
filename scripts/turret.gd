extends Node2D
## Der Geschützturm auf dem Auto. Er zielt und schießt automatisch.

const P = preload("res://scripts/paint.gd")

var flash: float = 0.0


func fire() -> void:
    flash = 0.06
    queue_redraw()


func _process(delta: float) -> void:
    if flash > 0.0:
        flash -= delta
        if flash <= 0.0:
            queue_redraw()


func _draw() -> void:
    var out := Color("1f2328")
    if flash > 0.0:
        var star := PackedVector2Array([Vector2(0, -98), Vector2(8, -80), Vector2(20, -84), Vector2(10, -72),
            Vector2(0, -76), Vector2(-10, -72), Vector2(-20, -84), Vector2(-8, -80)])
        P.poly(self, star, Color("ffb627"), Color("b5560b"), 2)
        P.circle(self, Vector2(0, -76), 7, Color("fff6b0"))
    P.box(self, Rect2(-7, -62, 14, 50), Color("555d66"), 3, out)
    P.box(self, Rect2(-9, -66, 18, 10), Color("3b4148"), 3, out)
    P.circle(self, Vector2.ZERO, 20, Color("6c757e"), out, 3.5)
    P.circle(self, Vector2.ZERO, 9, Color("8c959e"), out, 2.5)
    draw_arc(Vector2.ZERO, 15, PI * 1.1, PI * 1.45, 8, Color("b5bec7"), 3, true)
