extends RefCounted
## Speichert Bestwerte auf dem Handy (bleibt nach dem Schließen erhalten).

const PATH := "user://save.cfg"


static func _cfg() -> ConfigFile:
    var cfg := ConfigFile.new()
    cfg.load(PATH)
    return cfg


static func best_coins() -> int:
    return int(_cfg().get_value("stats", "best_coins", 0))


static func best_wave() -> int:
    return int(_cfg().get_value("stats", "best_wave", 0))


## Nach jeder Runde aufrufen. Gibt true zurück, wenn es ein neuer Bestwert ist.
static func record_round(coins: int, wave_reached: int) -> bool:
    var cfg := _cfg()
    var best: int = int(cfg.get_value("stats", "best_coins", 0))
    var is_new: bool = coins > best
    if is_new:
        cfg.set_value("stats", "best_coins", coins)
    if wave_reached > int(cfg.get_value("stats", "best_wave", 0)):
        cfg.set_value("stats", "best_wave", wave_reached)
    cfg.set_value("stats", "rounds", int(cfg.get_value("stats", "rounds", 0)) + 1)
    cfg.save(PATH)
    return is_new


static func total_coins() -> int:
    return int(_cfg().get_value("bank", "coins", 0))


## Münzen auf das Konto legen (für die Garage).
static func add_coins(amount: int) -> void:
    var cfg := _cfg()
    cfg.set_value("bank", "coins", int(cfg.get_value("bank", "coins", 0)) + amount)
    cfg.save(PATH)


static func get_val(section: String, key: String, default: Variant) -> Variant:
    return _cfg().get_value(section, key, default)


static func set_val(section: String, key: String, value: Variant) -> void:
    var cfg := _cfg()
    cfg.set_value(section, key, value)
    cfg.save(PATH)


## Aktuelle Welle (steigt, wenn eine Welle geschafft und kassiert wurde)
static func current_wave() -> int:
    return int(get_val("progress", "wave", 1))


static func set_wave(w: int) -> void:
    set_val("progress", "wave", w)


## Münzen ausgeben. Gibt false zurück, wenn es nicht reicht.
static func spend_coins(amount: int) -> bool:
    var have: int = total_coins()
    if have < amount:
        return false
    set_val("bank", "coins", have - amount)
    return true
