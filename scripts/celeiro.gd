extends StaticBody2D

signal vida_mudou(vida_atual, vida_maxima)
signal celeiro_derrubado
signal animal_guardado(total)

@export var vida_maxima: int = 100
@export var textura_aberto: Texture2D
@export var textura_fechado: Texture2D
var vida_atual: int
var animais_guardados: int = 0
var aberto: bool = true
@onready var sprite_celeiro = $Sprite2D

@onready var indicador = $HealthBar
@onready var area_resgate = get_node_or_null("AreaResgate")

func _ready():
	vida_atual = vida_maxima
	indicador.max_value = vida_maxima
	indicador.value = vida_atual
	if area_resgate:
		area_resgate.body_entered.connect(_ao_entrar_na_area)

func levar_dano(quant : int):
	if vida_atual <= 0:
		return
		
	vida_atual = max(vida_atual-quant, 0)
	indicador.value = vida_atual
	
	vida_mudou.emit(vida_atual, vida_maxima)
	
	if vida_atual == 0:
		celeiro_derrubado.emit()
		print("Celeiro derrubado!")
func guardar_animal():
	animais_guardados += 1
	animal_guardado.emit(animais_guardados)
	print("Ovelhas no celeiro: ", animais_guardados)
# só conta a ovelha que estava seguindo o jogador
func _ao_entrar_na_area(corpo):
	if corpo.is_in_group("ovelhas") and corpo.estado == corpo.Estado.SEGUINDO:
		corpo.resgatar()
# chamado ao amanhecer: celeiro volta a 100%
func restaurar():
	vida_atual = vida_maxima
	indicador.value = vida_atual
	vida_mudou.emit(vida_atual, vida_maxima)
	
func abrir():
	aberto = true
	if textura_aberto:
		sprite_celeiro.texture = textura_aberto


func fechar():
	aberto = false
	if textura_fechado:
		sprite_celeiro.texture = textura_fechado
