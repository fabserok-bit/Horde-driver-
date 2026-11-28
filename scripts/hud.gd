extends CanvasLayer
## Anzeigen oben (Münzen, Welle, Zeit, Panzerung), Pause-Knopf,
## Pause-Fenster und Ende-Fenster.

const P = preload("res://scripts/paint.gd")
const UI = preload("res://scripts/ui.gd")
const JOYSTICK = preload("res://scripts/joystick.gd")
const POWERUP = preload("res://scripts/powerup.gd")

signal menu_pressed
signal pause_pressed
signal resume_pressed

var joystick
var _coin_label: Label
var _wave_label: Label
var _time_label: Label
var _armor_bar: ProgressBar
var _armor_label: Label
var _armor_fill: StyleBoxFlat
var _pause_box: Panel
var _end_box: Panel
var _end_title: Label
var _end_text: Label
var _buttons: Control
var _ad_box: Panel
var _ad_label: Label
var wave_title: String = ""
var _boost_view: Control
var _boosts: Dictionary = {}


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
    var coin_box := UI.panel(root, Rect2(24, 70, 196, 72), 36)
    var coin_icon := Control.new()
    coin_icon.position = Vector2(40, 36)
    coin_icon.draw.connect(_draw_coin.bind(coin_icon))
    coin_box.add_child(coin_icon)
    _coin_label = UI.label(coin_box, "0", 40, Color.WHITE, Rect2(70, 0, 120, 72), HORIZONTAL_ALIGNMENT_LEFT)

    # Welle und Zeit
    var wave_box := UI.panel(root, Rect2(232, 62, 256, 108), 28)
    _wave_label = UI.label(wave_box, "WELLE 1", 28, Color("ffd23f"), Rect2(0, 6, 256, 36))
    _time_label = UI.label(wave_box, "1:00", 50, Color.WHITE, Rect2(0, 38, 256, 64))

    # Pause-Knopf
    var pause_btn := UI.button(root, "II", Rect2(600, 70, 96, 72), Color(0.23, 0.16, 0.1), 40)
    pause_btn.pressed.connect(func(): pause_pressed.emit())

    # Panzerung
    _armor_bar = ProgressBar.new()
    _armor_bar.position = Vector2(110, 196)
    _armor_bar.size = Vector2(500, 44)
    _armor_bar.show_percentage = false
    _armor_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var bg := StyleBoxFlat.new()
    bg.bg_color = UI.DARK
    bg.set_corner_radius_all(22)
    bg.set_border_width_all(5)
    bg.border_color = UI.INK
    var fill := StyleBoxFlat.new()
    fill.bg_color = Color("5fd35a")
    fill.set_corner_radius_all(18)
    fill.set_expand_margin_all(-6)
    _armor_bar.add_theme_stylebox_override("background", bg)
    _armor_bar.add_theme_stylebox_override("fill", fill)
    _armor_fill = fill
    root.add_child(_armor_bar)
    _armor_label = UI.label(_armor_bar, "PANZERUNG 100 / 100", 24, Color.WHITE, Rect2(0, 0, 500, 44))
    var heart := Control.new()
    heart.position = Vector2(84, 218)
    heart.draw.connect(_draw_heart.bind(heart))
    root.add_child(heart)

    # Aktive Power-ups (unter der Panzerung)
    _boost_view = Control.new()
    _boost_view.position = Vector2(0, 256)
    _boost_view.size = Vector2(720, 90)
    _boost_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _boost_view.draw.connect(_draw_boosts)
    root.add_child(_boost_view)

    # Pause-Fenster
    _pause_box = UI.panel(root, Rect2(110, 430, 500, 420), 36)
    _pause_box.visible = false
    UI.label(_pause_box, "PAUSE", 60, Color("ffd23f"), Rect2(0, 30, 500, 90))
    var resume := UI.button(_pause_box, "WEITER", Rect2(70, 140, 360, 100), UI.ORANGE)
    resume.pressed.connect(func(): resume_pressed.emit())
    var menu1 := UI.button(_pause_box, "HAUPTMENÜ", Rect2(70, 270, 360, 100), Color("6c757e"), 40)
    menu1.pressed.connect(func(): menu_pressed.emit())

    # Dialog-Fenster (Rundenende, Risiko-Wahl, Ergebnis)
    _end_box = UI.panel(root, Rect2(40, 330, 640, 700), 36)
    _end_box.visible = false
    _end_title = UI.label(_end_box, "", 52, Color("ffd23f"), Rect2(0, 30, 640, 80))
    _end_text = UI.label(_end_box, "", 30, Color.WHITE, Rect2(30, 110, 580, 230))
    _end_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _buttons = Control.new()
    _buttons.position = Vector2(0, 350)
    _buttons.size = Vector2(640, 340)
    _end_box.add_child(_buttons)

    # Platzhalter für Werbevideos (echte Werbung kommt später)
    _ad_box = UI.panel(root, Rect2(0, 0, 720, 1280), 0)
    _ad_box.visible = false
    _ad_box.mouse_filter = Control.MOUSE_FILTER_STOP
    UI.label(_ad_box, "WERBUNG", 64, Color("ffd23f"), Rect2(0, 480, 720, 90))
    _ad_label = UI.label(_ad_box, "", 34, Color.WHITE, Rect2(40, 580, 640, 200))
    _ad_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func set_values(money: int, wave: int, time_left: float, armor: float, armor_max: float) -> void:
    _coin_label.text = fmt(money)
    _wave_label.text = wave_title if wave_title != "" else "WELLE %d" % wave
    var secs: int = int(ceil(time_left))
    _time_label.text = "%d:%02d" % [int(secs / 60.0), secs % 60]
    _armor_bar.max_value = armor_max
    _armor_bar.value = maxf(armor, 0.0)
    _armor_label.text = "PANZERUNG %d / %d" % [int(ceil(maxf(armor, 0.0))), int(armor_max)]
    var low: bool = armor < armor_max * 0.3
    _armor_fill.bg_color = Color("ff5a3a") if low else Color("5fd35a")


func set_boosts(b: Dictionary) -> void:
    _boosts = b
    _boost_view.queue_redraw()


func _draw_boosts() -> void:
    var keys: Array = _boosts.keys()
    if keys.is_empty():
        return
    var w: float = 170.0
    var x: float = 360.0 - (w * keys.size() + 14.0 * (keys.size() - 1)) * 0.5
    var font: Font = ThemeDB.fallback_font
    for k in keys:
        var rest: float = _boosts[k]
        var total: float = POWERUP.DURATION[k]
        P.box(_boost_view, Rect2(x, 8, w, 64), UI.DARK, 32, UI.INK, 4)
        POWERUP.draw_icon(_boost_view, k, Vector2(x + 34, 40), 0.72)
        var txt := "%ds" % int(ceil(rest))
        _boost_view.draw_string_outline(font, Vector2(x + 66, 54), txt, HORIZONTAL_ALIGNMENT_CENTER, 90, 36, 8, UI.INK)
        _boost_view.draw_string(font, Vector2(x + 66, 54), txt, HORIZONTAL_ALIGNMENT_CENTER, 90, 36, Color.WHITE)
        # Restzeit-Balken
        var frac: float = clampf(rest / total, 0.0, 1.0) if total > 0.0 else 0.0
        _boost_view.draw_rect(Rect2(x + 22, 76, (w - 44) * frac, 8), POWERUP.COLORS[k])
        x += w + 14.0


func show_pause(on: bool) -> void:
    _pause_box.visible = on
    joystick.release()
    joystick.enabled = not on
    joystick.queue_redraw()


## Zeigt ein Fenster mit Titel, Text und Knöpfen.
## buttons: Liste aus [Text, Farbe, Callable]
func show_dialog(title: String, text: String, buttons: Array) -> void:
    joystick.release()
    joystick.enabled = false
    joystick.queue_redraw()
    _end_box.visible = true
    _end_title.text = title
    _end_text.text = text
    for c in _buttons.get_children():
        c.queue_free()
    var y: float = 0.0
    for i in buttons.size():
        var spec: Array = buttons[i]
        var h: float = 110.0 if i == 0 else 90.0
        var btn := UI.button(_buttons, spec[0], Rect2(60, y, 520, h), spec[1], 40 if i == 0 else 34)
        btn.pressed.connect(spec[2])
        y += h + 18.0
    # Fenster an die Anzahl der Knöpfe anpassen und mittig setzen
    _end_box.size.y = 350.0 + y + 12.0
    _end_box.position.y = (1280.0 - _end_box.size.y) * 0.5 + 40.0


func hide_dialog() -> void:
    _end_box.visible = false
    joystick.enabled = true
    joystick.queue_redraw()


## Platzhalter: zeigt 3 Sekunden lang "Werbung" und ruft dann on_done auf.
## Hier wird in Woche 4 das echte Werbevideo (AdMob) eingebaut.
func play_rewarded_ad(on_done: Callable) -> void:
    _ad_box.visible = true
    for i in range(3, 0, -1):
        _ad_label.text = "Hier läuft später ein Werbevideo.\nNoch %d Sekunden ..." % i
        await get_tree().create_timer(1.0).timeout
    _ad_box.visible = false
    on_done.call()


static func fmt(n: int) -> String:
    var s := str(n)
    var out := ""
    while s.length() > 3:
        out = "." + s.substr(s.length() - 3) + out
        s = s.substr(0, s.length() - 3)
    return s + out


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
