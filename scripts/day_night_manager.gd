extends Node

signal amanheceu(dia)
signal anoiteceu(noite)

@export var duracao_dia: float = 60.0
@export var escuridao: CanvasModulate
@export var wave_manager: Node
@export var cor_dia: Color = Color(1, 1, 1)
@export var cor_noite: Color = Color(0.3, 0.3, 0.55)
@export var tempo_transicao: float = 2.0

var dia_atual: int = 0
var e_noite: bool = false
var tempo_restante: float = 0.0


func _ready():
	if wave_manager:
		wave_manager.onda_terminada.connect(func(_n): comecar_dia())
	# espera todos os nós ficarem prontos antes do primeiro amanhecer
	comecar_dia.call_deferred()


func _process(delta: float) -> void:
	if e_noite:
		return
	tempo_restante -= delta
	if tempo_restante <= 0:
		comecar_noite()


func comecar_dia():
	e_noite = false
	dia_atual += 1
	tempo_restante = duracao_dia
	mudar_cor(cor_dia)
	amanheceu.emit(dia_atual)
	print("☀ Dia %d" % dia_atual)


func comecar_noite():
	e_noite = true
	mudar_cor(cor_noite)
	anoiteceu.emit(dia_atual)
	print("🌙 Noite %d" % dia_atual)
	if wave_manager:
		wave_manager.iniciar_onda()


func mudar_cor(cor: Color):
	if escuridao:
		create_tween().tween_property(escuridao, "color", cor, tempo_transicao)
