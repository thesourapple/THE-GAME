extends RefCounted

# Dialogue state belongs to one speaker. Lasting world changes belong to
# the district, so loading a checkpoint never restores a stale reply.
var name: String
var portrait: int
var title: String
var response := ""

func _init(display_name: String, face: int, heading := "") -> void:
	name = display_name
	portrait = face
	title = heading if heading!="" else name.to_upper()

func begin(game) -> void:
	response = ""
	game.open_page("talk")

func line(_district) -> String:
	return response

func choices(_district) -> Array:
	return [["exit","До встречи."]]

func reply(id: String,game,_district) -> void:
	if id=="exit":
		game.close_page()
