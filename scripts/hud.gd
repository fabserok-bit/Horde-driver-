extends CanvasLayer
## Anzeigen oben (Münzen, Welle, Zeit, Panzerung) und das Ende-Fenster.

const P = preload("res://scripts/paint.gd")
const JOYSTICK = preload("res://scripts/joystick.gd")

const DARK := Color(0.23, 0.16, 0.1, 0.88)

signal restart_pressed

var joystick
var _coin_label: Label
var _wave_label: Label
var _time_label: Label
var _armor_bar: ProgressBar
var _armor_label: Label
var _armor_fill: StyleBoxFlat
var _end_box: Panel
var _end_title: Label
var _end_text: Label


func _ready() -> void:
    var root := Control.new()
    root.set_anchors_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)

    joystick = JOYSTICK.new()
    joystick.set_anchors_preset(Control.PRESET_FULL_RECT)
    joystick.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(joystick)

    # Münzen
    var coin_box := _panel(root, Rect2(24, 70, 200, 72), 36)
    var coin_icon := Control.new()
    coin_icon.position = Vector2(40, 36)
    coin_icon.draw.connect(_draw_coin.bind(coin_icon))
    coin_box.add_child(coin_icon)
    _coin_label = _label(coin_box, "0", 40, Color.WHITE, Rect2(70, 0, 120, 72), HORIZONTAL_ALIGNMENT_LEFT)

    # Welle und Zeit
    var wave_box := _panel(root, Rect2(232, 62, 256, 108), 28)
    _wave_label = _label(wave_box, "WELLE 1", 28, Color("ffd23f"), Rect2(0, 6, 256, 36), HORIZONTAL_ALIGNMENT_CENTER)
    _time_label = _label(wave_box, "1:00", 50, Color.WHITE, Rect2(0, 38, 256, 64), HORIZONTAL_ALIGNMENT_CENTER)

    # Panzerung
    _armor_bar = ProgressBar.new()
    _armor_bar.position = Vector2(110, 196)
    _armor_bar.size = Vector2(500, 44)
    _armor_bar.show_percentage = false
    _armor_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var bg := StyleBoxFlat.new()
    bg.bg_color = DARK
    bg.set_corner_radius_all(22)
    bg.set_border_width_all(5)
    bg.border_color = P.INK
    var fill := StyleBoxFlat.new()
    fill.bg_color = Color("5fd35a")
    fill.set_corner_radius_all(18)
    fill.set_expand_margin_all(-6)
    _armor_bar.add_theme_stylebox_override("background", bg)
    _armor_bar.add_theme_stylebox_override("fill", fill)
    _armor_fill = fill
    root.add_child(_armor_bar)
    _armor_label = _label(_armor_bar, "PANZERUNG 100 / 100", 24, Color.WHITE, Rect2(0, 0, 500, 44), HORIZONTAL_ALIGNMENT_CENTER)
    var heart := Control.new()
    heart.position = Vector2(84, 218)
    heart.draw.connect(_draw_heart.bind(heart))
    root.add_child(heart)

    # Ende-Fenster (erst versteckt)
    _end_box = _panel(root, Rect2(70, 420, 580, 440), 36)
    _end_box.visible = false
    _end_title = _label(_end_box, "", 56, Color("ffd23f"), Rect2(0, 40, 580, 80), HORIZONTAL_ALIGNMENT_CENTER)
    _end_text = _label(_end_box, "", 34, Color.WHITE, Rect2(20, 130, 540, 140), HORIZONTAL_ALIGNMENT_CENTER)
    _end_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    var btn := Button.new()
    btn.text = "NOCHMAL"
    btn.position = Vector2(90, 300)
    btn.size = Vector2(400, 100)
    btn.add_theme_font_size_override("font_size", 46)
    btn.add_theme_color_override("font_color", Color.WHITE)
    btn.add_theme_color_override("font_pressed_color", Color.WHITE)
    btn.add_theme_color_override("font_hover_color", Color.WHITE)
    btn.add_theme_color_override("font_outline_color", P.INK)
    btn.add_theme_constant_override("outline_size", 10)
    for state in ["normal", "hover", "pressed", "focus"]:
        var sb := StyleBoxFlat.new()
        sb.bg_color = Color("f07c22") if state != "pressed" else Color("d96a16")
        sb.set_corner_radius_all(26)
        sb.set_border_width_all(5)
        sb.border_color = P.INK
        btn.add_theme_stylebox_override(state, sb)
    btn.pressed.connect(func(): restart_pressed.emit())
    _end_box.add_child(btn)


func set_values(money: int, wave: int, time_left: float, armor: float, armor_max: float) -> void:
    _coin_label.text = _fmt(money)
    _wave_label.text = "WELLE %d" % wave
    var secs: int = int(ceil(time_left))
    _time_label.text = "%d:%02d" % [int(secs / 60.0), secs % 60]
    _armor_bar.max_value = armor_max
    _armor_bar.value = maxf(armor, 0.0)
    _armor_label.text = "PANZERUNG %d / %d" % [int(ceil(maxf(armor, 0.0))), int(armor_max)]
    var low: bool = armor < armor_max * 0.3
    _armor_fill.bg_color = Color("ff5a3a") if low else Color("5fd35a")


func show_end(won: bool, wave: int, earned: int) -> void:
    joystick.release()
    joystick.enabled = false
    joystick.queue_redraw()
    _end_box.visible = true
    if won:
        _end_title.text = "WELLE %d GESCHAFFT!" % wave
        _end_text.text = "Du hast %s Münzen eingesammelt.\nDie Garage kommt bald!" % _fmt(earned)
    else:
        _end_title.text = "AUTO ZERSTÖRT!"
        _end_text.text = "Du hast %s Münzen eingesammelt.\nVersuch es nochmal!" % _fmt(earned)


func _draw_coin(c: Control) -> void:
    P.coin(c, Vector2.ZERO, 2.0)


func _draw_heart(c: Control) -> void:
    var pts := PackedVector2Array()
    for i in 40:
        var tt: float = TAU * float(i) / 40.0
        var x: float = 16.0 * pow(sin(tt), 3)
        var y: float = -(13.0 * cos(tt) - 5.0 * cos(2.0 * tt) - 2.0 * cos(3.0 * tt) - cos(4.0 * tt))
        pts.append(Vector2(x, y) * 1.6)
    P.poly(c, pts, Color("ff4d5e"), Color("7a1420"), 4)


func _fmt(n: int) -> String:
    var s := str(n)
    var out := ""
    while s.length() > 3:
        out = "." + s.substr(s.length() - 3) + out
        s = s.substr(0, s.length() - 3)
    return s + out


func _panel(parent: Control, rect: Rect2, radius: int) -> Panel:
    var p := Panel.new()
    p.position = rect.position
    p.size = rect.size
    p.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var sb := StyleBoxFlat.new()
    sb.bg_color = DARK
    sb.set_corner_radius_all(radius)
    sb.set_border_width_all(5)
    sb.border_color = P.INK
    p.add_theme_stylebox_override("panel", sb)
    parent.add_child(p)
    return p


func _label(parent: Control, txt: String, font_size: int, col: Color, rect: Rect2, align: HorizontalAlignment) -> Label:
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
    ls.outline_size = 10
    ls.outline_color = P.INK
    l.label_settings = ls
    parent.add_child(l)
    return l
