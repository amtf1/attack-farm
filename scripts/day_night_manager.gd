extends Node

signal amanheceu(dia)
signal anoiteceu(noite)

@export var duracao_dia: float = 60.0
@export var escuridao: CanvasModulate
@export var wave_manager: Node
@export var cor_dia: Color = Color(1, 1, 1)
@export var cor_noite: Color = Color(0.3, 0.3, 0.55)
@export var tempo_transicao: float = 2.0
@export_group("Comerciante")
@export var cena_comerciante: PackedScene
@export var ponto_comerciante: Marker2D       # onde ele aparece
@export var intervalo_comerciante: int = 1    # a cada quantas ondas

var dia_atual: int = 0
var e_noite: bool = false
var tempo_restante: float = 0.0
var comerciante: Node = null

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
	var celeiro = get_tree().get_first_node_in_group("celeiro")
	if celeiro and celeiro.has_method("abrir"):
		celeiro.abrir()
	amanheceu.emit(dia_atual)
	print("☀ Dia %d" % dia_atual)

	if dia_atual > 1:
		restaurar_fazenda()
		produzir_la()
		# depois da onda 5, 10, 15...
		if (dia_atual - 1) % intervalo_comerciante == 0:
			chamar_comerciante()


func comecar_noite():
	e_noite = true
	mudar_cor(cor_noite)
	var celeiro = get_tree().get_first_node_in_group("celeiro")
	if celeiro and celeiro.has_method("fechar"):
		celeiro.fechar()
	anoiteceu.emit(dia_atual)
	print("🌙 Noite %d" % dia_atual)

	if is_instance_valid(comerciante):
		comerciante.ir_embora()
		comerciante = null

	if wave_manager:
		wave_manager.iniciar_onda()


# cada ovelha no celeiro produz 1 lã por manhã
func produzir_la():
	var celeiro = get_tree().get_first_node_in_group("celeiro")
	var jogador = get_tree().get_first_node_in_group("jogador")
	if celeiro and jogador and celeiro.animais_guardados > 0:
		jogador.ganhar_la(celeiro.animais_guardados)
		print("As ovelhas produziram %d lãs" % celeiro.animais_guardados)


func chamar_comerciante():
	if cena_comerciante == null or ponto_comerciante == null:
		return
	comerciante = cena_comerciante.instantiate()
	get_parent().add_child(comerciante)
	comerciante.global_position = ponto_comerciante.global_position
	print("O comerciante misterioso chegou!")

# a cada amanhecer, celeiro e fazendeiro voltam com vida cheia
func restaurar_fazenda():
	var celeiro = get_tree().get_first_node_in_group("celeiro")
	var jogador = get_tree().get_first_node_in_group("jogador")
	if celeiro and celeiro.has_method("restaurar"):
		celeiro.restaurar()
	if jogador and jogador.has_method("curar_total"):
		jogador.curar_total()

func mudar_cor(cor: Color):
	if escuridao:
		create_tween().tween_property(escuridao, "color", cor, tempo_transicao)
