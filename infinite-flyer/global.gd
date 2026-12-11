extends Node

var high_score = 0
var score_file = "user://hs.dat"

func _ready() -> void:
	load_score()
	
func load_score():
	if FileAccess.file_exists(score_file):
		var file = FileAccess.open(score_file, FileAccess.READ)
		if file == null:
			high_score = 0
			return
		var value = file.get_var()
		high_score = value if value is int else 0
	else:
		high_score = 0
		
func save_score():
	var file = FileAccess.open(score_file, FileAccess.WRITE)
	if file == null:
		return
	file.store_var(high_score)
