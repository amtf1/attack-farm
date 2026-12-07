extends CanvasLayer

@export var jogador: Node
@export var celeiro: Node
@export var wave_manager: Node

@onready var painel = $Painel
@onready var motivo = $Painel/VBoxContainer/Motivo
@onready var botao = $Painel/VBoxContainer/BotaoReiniciar

var acabou: bool = false


func _ready():
	painel.visible = false
	# continua funcionando mesmo com o jogo pausado (senão o botão não responde)
	process_mode = Node.PROCESS_MODE_ALWAYS

	# escuta os sinais que você criou no jogador e no celeiro
	jogador.jogador_morreu.connect(fim_de_jogo.bind("O fazendeiro caiu."))
	celeiro.celeiro_derrubado.connect(fim_de_jogo.bind("O celeiro foi destruído."))
	$Painel/VBoxContainer/BotaoMenu.pressed.connect(ir_para_menu)
	botao.pressed.connect(reiniciar)


func fim_de_jogo(texto: String):
	if acabou:
		return
	acabou = true

	var onda = 0
	if wave_manager:
		wave_manager.parar()
		onda = wave_manager.onda_atual

	var ovelhas = celeiro.animais_guardados if "animais_guardados" in celeiro else 0
	motivo.text = "%s\nVocê chegou à noite %d.\nOvelhas salvas: %d" % [texto, onda, ovelhas]
	painel.visible = true
	get_tree().paused = true  # congela lobos, jogador, tudo
	
func ir_para_menu():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menu.tscn")

func reiniciar():
	get_tree().paused = false
	get_tree().reload_current_scene()
