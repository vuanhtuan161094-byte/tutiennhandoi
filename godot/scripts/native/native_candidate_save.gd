extends RefCounted
## Isolated candidate save. Never writes the canonical V179 save.
const PATH: String = "user://tnd_native_w1_candidate.json"
static func write_state(state: Dictionary, path: String = PATH) -> Error:
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(state))
	file.flush()
	var status: Error = file.get_error()
	file.close()
	if status != OK:
		return status
	var absolute: String = ProjectSettings.globalize_path(path)
	var temporary: String = absolute + ".tmp"
	var backup: String = absolute + ".bak"
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".bak"):
			var removed: Error = DirAccess.remove_absolute(backup)
			if removed != OK:
				return removed
		var moved: Error = DirAccess.rename_absolute(absolute, backup)
		if moved != OK:
			return moved
	var result: Error = DirAccess.rename_absolute(temporary, absolute)
	if result != OK and FileAccess.file_exists(path + ".bak"):
		DirAccess.rename_absolute(backup, absolute)
	return result

static func read_state(path: String = PATH) -> Dictionary:
	for candidate in [path, path + ".bak"]:
		if FileAccess.file_exists(candidate):
			var value: Variant = JSON.parse_string(FileAccess.get_file_as_string(candidate))
			if value is Dictionary:
				return value
	return {}

static func inspect_legacy_envelope(value: Variant) -> Dictionary:
	# Read-only spike: preserve opaque original payload, no invented field mapping.
	if not value is Dictionary:
		return {}
	if value.get("clientSaveVersion") != 1 or value.get("client") != "tutien-web":
		return {}
	if not value.get("game") is Dictionary:
		return {}
	var stamp: Variant = value.get("savedAtUnixMs")
	if not (stamp is int or stamp is float) or not is_finite(float(stamp)):
		return {}
	return {"source_schema": "tutien-web.v1", "legacy": value.duplicate(true)}
