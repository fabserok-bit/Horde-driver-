extends RefCounted
## Bausteine für Knöpfe, Texte und Kästen im Cartoon-Stil.

const INK := Color("1e140b")
const DARK := Color(0.23, 0.16, 0.1, 0.88)
const ORANGE := Color("f07c22")
const GREY := Color("8c7f6e")


static func button(parent: Control, txt: String, rect: Rect2, col: Color, font_size: int = 46) -> Button:
    var btn := Button.new()
    btn.text = txt
    btn.position = rect.position
    btn.size = rect.size
    btn.focus_mode = Control.FOCUS_NONE
    btn.add_theme_font_size_override("font_size", font_size)
    for c in ["font_color", "font_pressed_color", "font_hover_color", "font_disabled_color", "font_hover_pressed_color"]:
        btn.add_theme_color_override(c, Color.WHITE)
    btn.add_theme_color_override("font_outline_color", INK)
    btn.add_theme_constant_override("outline_size", 10)
    for state in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
        var sb := StyleBoxFlat.new()
        sb.bg_color = col.darkened(0.15) if state == "pressed" or state == "hover_pressed" else col
        if state == "disabled":
            sb.bg_color = GREY
        sb.set_corner_radius_all(26)
        sb.set_border_width_all(5)
        sb.border_color = INK
        sb.shadow_color = INK
        sb.shadow_size = 0
        sb.shadow_offset = Vector2(0, 6)
        btn.add_theme_stylebox_override(state, sb)
    parent.add_child(btn)
    return btn


static func panel(parent: Control, rect: Rect2, radius: int = 32) -> Panel:
    var p := Panel.new()
    p.position = rect.position
    p.size = rect.size
    p.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var sb := StyleBoxFlat.new()
    sb.bg_color = DARK
    sb.set_corner_radius_all(radius)
    sb.set_border_width_all(5)
    sb.border_color = INK
    p.add_theme_stylebox_override("panel", sb)
    parent.add_child(p)
    return p


static func label(parent: Control, txt: String, font_size: int, col: Color, rect: Rect2, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER, outline: int = 10) -> Label:
    var l := Label.new()
    l.text = txt
    l.position = rect.position
    l.size = rect.size
    l.horizontal_alignment = align
    l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var ls := LabelSettings.new()
    ls.font_size = font_size
    ls.font_color = col
    ls.outline_size = outline
    ls.outline_color = INK
    l.label_settings = ls
    parent.add_child(l)
    return l
