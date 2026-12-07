extends Node

@export var day_night: Node
@export var musica_dia: AudioStream
@export var musica_noite: AudioStream
@export var som_anoitecer: AudioStream    # ex.: uivo (opcional)
@export var volume_db: float = -8.0
@export var tempo_troca: float = 2.0      # segundos do fade entre as músicas

var player_dia: AudioStreamPlayer
var player_noite: AudioStreamPlayer
var player_efeito: AudioStreamPlayer


func _ready():
	player_dia = criar_player(musica_dia)
	player_noite = criar_player(musica_noite)
	player_efeito = criar_player(som_anoitecer)
	day_night.amanheceu.connect(func(_d): trocar(player_noite, player_dia))
	day_night.anoiteceu.connect(_ao_anoitecer)


func criar_player(stream: AudioStream) -> AudioStreamPlayer:
	var p = AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = -80.0
	add_child(p)
	return p


func _ao_anoitecer(_n):
	if som_anoitecer:
		player_efeito.volume_db = volume_db
		player_efeito.play()
	trocar(player_dia, player_noite)


# abaixa uma música e sobe a outra
func trocar(sai: AudioStreamPlayer, entra: AudioStreamPlayer):
	if entra.stream and not entra.playing:
		entra.play()
	var tween = create_tween().set_parallel(true)
	tween.tween_property(sai, "volume_db", -80.0, tempo_troca)
	tween.tween_property(entra, "volume_db", volume_db, tempo_troca)
	tween.chain().tween_callback(sai.stop)
