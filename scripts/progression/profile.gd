extends RefCounted

const Character := preload("res://scripts/progression/character.gd")
const Armory := preload("res://scripts/progression/armory.gd")
const Keystones := preload("res://scripts/progression/keystones.gd")
const PATH := "user://character.v1.json"
const HavenData := preload("res://scripts/progression/haven_data.gd")
const VERSION := 5

var character := Character.new()
var armory := Armory.new()
var haven := HavenData.new()
var keys := Keystones.new()
var path := PATH
var autosave := false
var message := ""
var dirty := false
var _source := ""


func open() -> void:
	if path != "" and FileAccess.file_exists(path):
		_source = _read()
		var data := _decode(_source)
		if data.is_empty():
			message = "Charakterdatei ungültig. Speichern gesperrt."
		else:
			character = data.character
			armory = data.armory
			keys = data.keys
			haven = data.haven
			autosave = data.autosave
	character.changed.connect(_mark_dirty)
	armory.changed.connect(_mark_dirty)
	keys.changed.connect(_mark_dirty)
	haven.changed.connect(_mark_dirty)


func _mark_dirty() -> void:
	dirty = true


func _read() -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if not file or file.get_length() > 8192:
		return ""
	return file.get_as_text()


func _decode(text: String) -> Dictionary:
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		return {}
	var data: Dictionary = json.data
	var version: Variant = data.get("version")
	if not (version is int or version is float) or version != floor(version) or version < 1 or version > VERSION:
		return {}
	if not data.get("autosave") is bool:
		return {}
	if not data.get("chosen") is Array or data.chosen.size() >= Character.MAX_LEVEL:
		return {}
	for key in ["xp", "souls"]:
		var value: Variant = data.get(key)
		if not (value is int or value is float) or value < 0 or value != floor(value):
			return {}
	if data.xp > Character.threshold(Character.MAX_LEVEL) or data.souls > 9:
		return {}
	var restored := Character.new()
	restored.award(int(data.xp))
	for id in data.chosen:
		if not id is String or not restored.learn(id):
			return {}
	if data.souls > 0 and not restored.has("harvest"):
		return {}
	restored.souls = int(data.souls)
	var inventory := Armory.new()
	if data.version >= 2 and not inventory.restore(data.get("armory")):
		return {}
	var progress := Keystones.new()
	if data.version >= 3 and not progress.restore(data.get("records"), data.version < 5):
		return {}
	var home := HavenData.new()
	if data.version >= 4 and not home.restore(data.get("haven")):
		return {}
	return {"character": restored, "armory": inventory, "keys": progress,
			"haven": home, "autosave": data.autosave}


func toggle() -> bool:
	# Explicit opt-in. Turning autosave off saves the current state one last time.
	if not _write(not autosave):
		return false
	autosave = not autosave
	return true


func flush() -> void:
	if dirty and autosave:
		_write(true)


func _write(enabled: bool) -> bool:
	if path == "":
		return false
	if FileAccess.file_exists(path):
		if _source == "" or _read() != _source or _decode(_source).is_empty():
			message = "Datei geändert oder ungültig. Speichern gesperrt."
			return false
	elif _source != "":
		message = "Datei verschoben. Speichern gesperrt."
		return false
	var content := JSON.stringify({
		"version": VERSION, "xp": character.xp, "chosen": character.chosen,
		"souls": character.souls, "autosave": enabled, "armory": armory.snapshot(),
		"records": keys.records, "haven": haven.snapshot(),
	})
	var temp := path + ".tmp"
	if FileAccess.file_exists(temp):
		message = "Temporäre Datei vorhanden. Speichern gesperrt."
		return false
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if not file:
		message = "Charakterdatei konnte nicht angelegt werden."
		return false
	var written := file.store_string(content)
	file.close()
	if not written or FileAccess.get_file_as_string(temp) != content or _decode(content).is_empty():
		DirAccess.remove_absolute(temp)
		message = "Speichern fehlgeschlagen. Charakter nur im Speicher."
		return false
	if DirAccess.rename_absolute(temp, path) != OK:
		DirAccess.remove_absolute(temp)
		message = "Charakterdatei konnte nicht ersetzt werden."
		return false
	_source = content
	message = ""
	dirty = false
	return true
