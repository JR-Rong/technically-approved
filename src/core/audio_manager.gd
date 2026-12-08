extends Node
## Optional SFX loader. Drop files into res://assets/audio/<event>.(ogg|wav|mp3)
## and they fire automatically; missing files are simply silent.

const EVENTS := ["punch", "hit", "break", "stamp", "rocket", "rotate", "place", "deliver"]
const EXTENSIONS := ["ogg", "wav", "mp3"]

var _streams: Dictionary = {}


func _ready() -> void:
	for event_name in EVENTS:
		for extension in EXTENSIONS:
			var path := "res://assets/audio/%s.%s" % [event_name, extension]
			if ResourceLoader.exists(path):
				_streams[event_name] = load(path)
				break


func has_sound(event_name: String) -> bool:
	return _streams.has(event_name)


func play(event_name: String, volume_db: float = 0.0) -> void:
	if not _streams.has(event_name):
		return
	var player := AudioStreamPlayer.new()
	player.stream = _streams[event_name]
	player.volume_db = volume_db
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
