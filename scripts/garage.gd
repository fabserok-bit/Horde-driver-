extends Node2D
## Die Garage: Hier gibst du deine Münzen für Upgrades aus.

const CAR = preload("res://scripts/car.gd")
const UI = preload("res://scripts/ui.gd")
const P = preload("res://scripts/paint.gd")
const SAVE = preload("res://scripts/save.gd")
const UPG = preload("res://scripts/upgrades.gd")
const HUD = preload("res://scripts/hud.gd")

const CARD_BG := Color("fff3dc")

var car
var _coin_label: Label
var _cards: Dictionary = {}       # id -> {bars, value, button}
var _ad_btn: Button
var _ad_used: bool = false
var _ad_box: Panel
var _ad_label: Label


func _ready() -> void:
    if "--autopilot" in OS.get_cmdline_user_args() and SAVE.total_coins() == 0:
        SAVE.add_coins(900)   # nur für automatische Test-Bilder
        UPG.buy("armor")
        UPG.buy("damage")
        UPG.buy("damage")
    car = CAR.new()
    add_child(car)
    car.position = Vector2(360, 380)
    car.rotation = -PI / 2.0
    car.scale = Vector2(1.7, 1.7)
    _build_ui()
    _refresh()


func _draw() -> void:
    # Holzwand
    draw_rect(Rect2(0, 0, 720, 300), Color("5a4030"))
    for y in [70, 140, 210, 280]:
        draw_line(Vector2(0, y), Vector2(720, y), Color("3b2b1f"), 4)
    var xs := [[90, 260, 520], [180, 400, 640], [60, 330, 560], [220, 470]]
    for row in 4:
        for x in xs[row]:
            draw_line(Vector2(x, row * 70), Vector2(x, row * 70 + 70), Color("3b2b1f"), 4)
    # Werkzeug an der Wand
    P.circle(self, Vector2(70, 230), 18, Color(0, 0, 0, 0), Color("8c959e"), 9)
    draw_line(Vector2(80, 245), Vector2(110, 290), Color("8c959e"), 12)
    P.box(self, Rect2(630, 200, 50, 26), Color("8c959e"), 5)
    P.box(self, Rect2(648, 222, 14, 60), Color("c0392b"), 5)
    # Boden
    draw_rect(Rect2(0, 300, 720, 2000), Color("6b5a4a"))
    draw_line(Vector2(0, 300), Vector2(720, 300), Color("2a1d12"), 8)
    # Scheinwerfer-Licht
    for i in 8:
        P.ellipse(self, Vector2(360, 400), 340 - i * 30, 230 - i * 22, Color(1, 0.95, 0.77, 0.06))
    # Drehbühne
    P.ellipse(self, Vector2(360, 460), 260, 70, Color(0, 0, 0, 0.35))
    P.ellipse(self, Vector2(360, 448), 260, 70, Color("8c959e"), P.INK, 4)
    for i in 24:
        if i % 2 == 0:
            var a1: float = TAU * i / 24.0
            var a2: float = TAU * (i + 1) / 24.0
            draw_line(Vector2(360 + cos(a1) * 210, 448 + sin(a1) * 54), Vector2(360 + cos(a2) * 210, 448 + sin(a2) * 54), Color("ffd23f"), 6, true)


func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var root := Control.new()
    root.set_anchors_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(root)

    # Oben: Zurück, Titel, Münzen
    var back := UI.button(root, "<", Rect2(20, 64, 86, 76), Color(0.23, 0.16, 0.1), 44)
    back.pressed.connect(_go_menu)
    UI.label(root, "GARAGE", 60, Color("ffd23f"), Rect2(110, 60, 300, 84), HORIZONTAL_ALIGNMENT_LEFT, 12)
    var coin_box := UI.panel(root, Rect2(424, 66, 276, 72), 36)
    var coin_icon := Control.new()
    coin_icon.position = Vector2(40, 36)
    coin_icon.draw.connect(func(): P.coin(coin_icon, Vector2.ZERO, 2.0))
    coin_box.add_child(coin_icon)
    _coin_label = UI.label(coin_box, "0", 40, Color.WHITE, Rect2(70, 0, 196, 72), HORIZONTAL_ALIGNMENT_LEFT)

    UI.label(root, "Nächste Welle: %d" % SAVE.current_wave(), 32, Color("ffe9c2"), Rect2(0, 528, 720, 44), HORIZONTAL_ALIGNMENT_CENTER, 8)

    # Upgrade-Karten (2 x 2)
    for i in UPG.IDS.size():
        var id: String = UPG.IDS[i]
        var x: float = 20.0 + (i % 2) * 350.0
        var y: float = 584.0 + int(i / 2.0) * 250.0
        _build_card(root, id, Rect2(x, y, 330, 232))

    # Werbung: kleine Münz-Belohnung (einmal pro Besuch)
    _ad_btn = UI.button(root, "VIDEO ANSEHEN: +%d MÜNZEN" % _ad_reward(), Rect2(20, 1094, 680, 76), Color("7c5cff"), 32)
    _ad_btn.pressed.connect(_watch_ad)

    var start := UI.button(root, "WELLE %d STARTEN" % SAVE.current_wave(), Rect2(20, 1184, 680, 86), UI.ORANGE, 44)
    start.pressed.connect(func(): get_tree().change_scene_to_file("res://main.tscn"))

    # Platzhalter für das Werbevideo
    _ad_box = UI.panel(root, Rect2(0, 0, 720, 1400), 0)
    _ad_box.visible = false
    _ad_box.mouse_filter = Control.MOUSE_FILTER_STOP
    UI.label(_ad_box, "WERBUNG", 64, Color("ffd23f"), Rect2(0, 480, 720, 90))
    _ad_label = UI.label(_ad_box, "", 34, Color.WHITE, Rect2(40, 580, 640, 200))
    _ad_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _build_card(root: Control, id: String, rect: Rect2) -> void:
    var card := Panel.new()
    card.position = rect.position
    card.size = rect.size
    card.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var sb := StyleBoxFlat.new()
    sb.bg_color = CARD_BG
    sb.set_corner_radius_all(22)
    sb.set_border_width_all(5)
    sb.border_color = UI.INK
    sb.shadow_color = UI.INK
    sb.shadow_offset = Vector2(0, 6)
    sb.shadow_size = 1
    card.add_theme_stylebox_override("panel", sb)
    root.add_child(card)

    var icon := Control.new()
    icon.position = Vector2(48, 50)
    icon.draw.connect(func(): UPG.draw_icon(icon, id, Vector2.ZERO, 1.0))
    card.add_child(icon)
    var name_label := UI.label(card, UPG.NAMES[id], 32, Color("3b2b1f"), Rect2(90, 20, 230, 60), HORIZONTAL_ALIGNMENT_LEFT, 0)
    name_label.label_settings.outline_size = 0

    # Stufen-Balken
    var bars := Control.new()
    bars.position = Vector2(18, 92)
    bars.size = Vector2(294, 20)
    bars.draw.connect(_draw_bars.bind(bars, id))
    card.add_child(bars)

    var val := UI.label(card, "", 24, Color("3b2b1f"), Rect2(0, 114, 330, 36), HORIZONTAL_ALIGNMENT_CENTER, 0)
    val.label_settings.outline_size = 0

    var btn := UI.button(card, "", Rect2(18, 156, 294, 60), Color("5fd35a"), 32)
    btn.pressed.connect(_buy.bind(id))
    _cards[id] = {"bars": bars, "value": val, "button": btn}


func _draw_bars(c: Control, id: String) -> void:
    var lvl: int = UPG.level(id)
    var w: float = (c.size.x - 4.0 * (UPG.MAX_LEVEL - 1)) / UPG.MAX_LEVEL
    for i in UPG.MAX_LEVEL:
        var on: bool = i < lvl
        P.box(c, Rect2(i * (w + 4.0), 0, w, 18), Color("5fd35a") if on else Color("e0cfae"), 4,
            Color("2f7a2a") if on else Color("b49b72"), 2)


func _refresh() -> void:
    _coin_label.text = HUD.fmt(SAVE.total_coins())
    for id in UPG.IDS:
        var card: Dictionary = _cards[id]
        var lvl: int = UPG.level(id)
        card["bars"].queue_redraw()
        var btn: Button = card["button"]
        if lvl >= UPG.MAX_LEVEL:
            card["value"].text = "%s  (MAX)" % UPG.value_text(id, lvl)
            btn.text = "MAXIMUM"
            btn.disabled = true
        else:
            card["value"].text = "%s  →  %s" % [UPG.value_text(id, lvl), UPG.value_text(id, lvl + 1)]
            btn.text = "%s Münzen" % HUD.fmt(UPG.cost(id))
            btn.disabled = not UPG.can_buy(id)
    _ad_btn.disabled = _ad_used
    if _ad_used:
        _ad_btn.text = "VIDEO SCHON ANGESEHEN"


func _buy(id: String) -> void:
    if UPG.buy(id):
        _refresh()
        # kleiner Hüpfer vom Auto als Rückmeldung
        var tw := create_tween()
        tw.tween_property(car, "scale", Vector2(1.85, 1.85), 0.08)
        tw.tween_property(car, "scale", Vector2(1.7, 1.7), 0.12)


func _ad_reward() -> int:
    return 40 + 20 * SAVE.current_wave()


## Platzhalter: hier kommt in Woche 4 das echte Werbevideo hin.
func _watch_ad() -> void:
    if _ad_used:
        return
    _ad_box.visible = true
    for i in range(3, 0, -1):
        _ad_label.text = "Hier läuft später ein Werbevideo.\nNoch %d Sekunden ..." % i
        await get_tree().create_timer(1.0).timeout
    _ad_box.visible = false
    _ad_used = true
    SAVE.add_coins(_ad_reward())
    _refresh()


func _go_menu() -> void:
    get_tree().change_scene_to_file("res://menu.tscn")


func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_GO_BACK_REQUEST:
        _go_menu()
