extends RefCounted

var path: String
var lookout := false

func _init(save_path: String = "user://vessel_unlocks.cfg") -> void:
	path = save_path
	var data := ConfigFile.new()
	if data.load(path) == OK:
		lookout = is_same(data.get_value("feats", "frenzy_clear", false), true)

func record_result(won: bool, frenzy: bool) -> String:
	if not won or not frenzy or lookout:
		return ""
	var data := ConfigFile.new()
	var err := data.load(path)
	if err != OK and err != ERR_FILE_NOT_FOUND:
		return "Could not read unlocks"
	data.set_value("feats", "frenzy_clear", true)
	var temp := path + ".tmp"
	if data.save(temp) != OK or DirAccess.rename_absolute(temp, path) != OK:
		return "Could not save unlock"
	lookout = true
	return "Lookout unlocked"
