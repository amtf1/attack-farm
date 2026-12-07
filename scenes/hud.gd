extends CanvasLayer

@export var jogador: Node
@export var celeiro: Node
@export var day_night: Node

@onready var barra_vida = get_node_or_null("Info/BarraVida")
@onready var indicador_vida = get_node_or_null("IndicadorVida")
@onready var label_arma: Label = $Info/LabelArma
@onready var label_municao: Label = $Info/LabelMunicao
@onready var label_la: Label = $Info/LabelLa
@onready var label_ovelhas: Label = $Info/LabelOvelhas
@onready var label_fase: Label = $LabelFase
@onready var mensagem: Label = $Mensagem


func _ready():
	mensagem.modulate.a = 0.0

	jogador.vida_mudou.connect(_ao_mudar_vida)
	jogador.municao_mudou.connect(_ao_mudar_municao)
	jogador.arma_mudou.connect(_ao_mudar_arma)
	jogador.la_mudou.connect(_ao_mudar_la)
	celeiro.animal_guardado.connect(_ao_guardar_animal)
	day_night.amanheceu.connect(_ao_amanhecer)
	day_night.anoiteceu.connect(_ao_anoitecer)
	jogador.jogador_morreu.connect(esconder)
	celeiro.celeiro_derrubado.connect(esconder)

	# espera o jogador terminar o _ready dele pra ler os valores iniciais
	atualizar_tudo.call_deferred()


func atualizar_tudo():
	_ao_mudar_vida(jogador.vida_atual, jogador.vida_maxima)
	_ao_mudar_municao(jogador.municao)
	_ao_mudar_arma(jogador.arma_atual)
	_ao_mudar_la(jogador.la)
	_ao_guardar_animal(celeiro.animais_guardados)


func _ao_mudar_vida(atual, maxima):
	if barra_vida:
		barra_vida.max_value = maxima
		barra_vida.value = atual
	if indicador_vida and indicador_vida.hframes > 1:
		var porcentagem = float(atual) / maxima
		indicador_vida.frame = int(round((1.0 - porcentagem) * (indicador_vida.hframes - 1)))


func _ao_mudar_municao(municao):
	label_municao.text = "Balas: %d" % municao
	# fica vermelho quando está acabando
	label_municao.modulate = Color(1, 0.4, 0.4) if municao <= 5 else Color(1, 1, 1)


func _ao_mudar_arma(arma):
	label_arma.text = "Arma: " + ("Facão  [1]" if arma == "facao" else "Pistola  [2]")


func _ao_mudar_la(la):
	label_la.text = "Lã: %d" % la


func _ao_guardar_animal(total):
	label_ovelhas.text = "Ovelhas salvas: %d" % total


func _ao_amanhecer(dia):
	label_fase.text = "DIA %d" % dia
	if dia > 1:
		mostrar_mensagem("Você sobreviveu à noite!")
	else:
		mostrar_mensagem("Resgate as ovelhas antes do anoitecer")
	# avisa se o comerciante chegou
	await get_tree().process_frame
	if get_tree().get_first_node_in_group("comerciante"):
		await get_tree().create_timer(2.5).timeout
		mostrar_mensagem("O comerciante misterioso chegou!")


func _ao_anoitecer(noite):
	label_fase.text = "NOITE %d" % noite
	mostrar_mensagem("Eles estão chegando...")


func mostrar_mensagem(texto: String):
	mensagem.text = texto
	var tween = create_tween()
	tween.tween_property(mensagem, "modulate:a", 1.0, 0.3)
	tween.tween_interval(2.0)
	tween.tween_property(mensagem, "modulate:a", 0.0, 0.6)

# some quando a partida acaba, deixando só a tela de Game Over
func esconder():
	visible = false
