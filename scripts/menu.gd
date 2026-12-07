extends Control

@export_file("*.tscn") var cena_jogo: String = "res://scenes/world.tscn"

@onready var botoes = $Botoes
@onready var tela_como_jogar = $TelaComoJogar


func _ready():
	get_tree().paused = false  # garante que não volta pausado do Game Over
	tela_como_jogar.visible = false
	$Botoes/Jogar.pressed.connect(jogar)
	$Botoes/ComoJogar.pressed.connect(abrir_como_jogar)
	$Botoes/Sair.pressed.connect(sair)
	$TelaComoJogar/Voltar.pressed.connect(fechar_como_jogar)
	$Botoes/Jogar.grab_focus()  # dá pra jogar com Enter


func jogar():
	get_tree().change_scene_to_file(cena_jogo)


func abrir_como_jogar():
	tela_como_jogar.visible = true
	botoes.visible = false
	$TelaComoJogar/Voltar.grab_focus()


func fechar_como_jogar():
	tela_como_jogar.visible = false
	botoes.visible = true
	$Botoes/ComoJogar.grab_focus()


func sair():
	get_tree().quit()


# Esc também fecha a tela de "como jogar"
func _unhandled_input(event):
	if tela_como_jogar.visible and event.is_action_pressed("ui_cancel"):
		fechar_como_jogar()
