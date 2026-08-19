extends Node
## Autoload: keeps the high score across plays within a session.

var high_score: int = 0

func report_score(score: int) -> void:
	if score > high_score:
		high_score = score
