extends Node

signal onda_iniciada(numero)
signal onda_terminada(numero)

@export var cena_inimigo: PackedScene
@export var pontos_de_spawn: Node2D
@export var inimigos_primeira_onda: int = 4
@export var inimigos_a_mais_por_onda: int = 2
@export var intervalo_entre_inimigos: float = 0.5

var onda_atual: int = 0
var ativo: bool = true
var em_andamento: bool = false


func iniciar_onda():
	if not ativo or em_andamento:
		return
	em_andamento = true
	onda_atual += 1
	var quantidade = inimigos_primeira_onda + (onda_atual - 1) * inimigos_a_mais_por_onda
	onda_iniciada.emit(onda_atual)
	print("Onda %d: %d inimigos" % [onda_atual, quantidade])

	var pontos = pontos_de_spawn.get_children()
	for i in quantidade:
		if not ativo:
			return
		var ponto = pontos.pick_random()
		var inimigo = cena_inimigo.instantiate()
		get_parent().add_child(inimigo)
		inimigo.global_position = ponto.global_position + Vector2(randf_range(-40, 40), randf_range(-40, 40))
		await get_tree().create_timer(intervalo_entre_inimigos).timeout

	# espera todos os lobos da onda morrerem
	while ativo and not get_tree().get_nodes_in_group("inimigos").is_empty():
		await get_tree().create_timer(0.5).timeout

	em_andamento = false
	if ativo:
		print("Onda %d vencida!" % onda_atual)
		onda_terminada.emit(onda_atual)


func parar():
	ativo = false
