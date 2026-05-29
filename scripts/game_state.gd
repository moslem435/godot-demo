extends Node

signal currency_changed(name: String, value: int)
signal tab_changed(tab: String)

var player_name: String = "lyzwlkjvip"
var player_level: int = 100
var server_name: String = "s1-软玉温香"

var currencies: Dictionary = {
	"gold": 438300,
	"diamond": 21790,
	"silver": 3453940,
}

var current_tab: String = "main"

func add_currency(name: String, delta: int) -> void:
	if not currencies.has(name):
		return
	currencies[name] += delta
	currency_changed.emit(name, currencies[name])

func get_currency(name: String) -> int:
	return currencies.get(name, 0)

func switch_tab(tab: String) -> void:
	if tab == current_tab:
		return
	current_tab = tab
	tab_changed.emit(tab)

func format_number(n: int) -> String:
	if n >= 1_000_000:
		return "%.1fM" % (n / 1_000_000.0)
	if n >= 1000:
		return "%.1fK" % (n / 1000.0)
	return str(n)
