extends Node
## Economy: the game's math (XP curve, prices, income).
## Kept free of UI so it can be unit tested. More arrives in Stages 3-5.


## XP needed to go from `level` to `level + 1`: 10 x level^2 + 40 x level.
func xp_to_next(level: int, a: int = 10, b: int = 40) -> int:
	return a * level * level + b * level


## Price of the next copy of a racket: base price +10% for each one owned.
func racket_price(base_price: int, owned: int, step: float = 0.10) -> int:
	return int(round(base_price * (1.0 + step * owned)))


## Formats a number as cash, e.g. 1234567 -> "$1,234,567".
func format_cash(amount: int) -> String:
	var neg := amount < 0
	var digits := str(absi(amount))
	var out := ""
	while digits.length() > 3:
		out = "," + digits.substr(digits.length() - 3) + out
		digits = digits.substr(0, digits.length() - 3)
	out = digits + out
	return ("-$" if neg else "$") + out
