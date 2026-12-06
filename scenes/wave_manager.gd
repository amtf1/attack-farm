extends Node

signal onda_iniciada(numero)

@export var cena_inimigo: PackedScene        # arraste a cena do lobo aqui
@export var pontos_de_spawn: Node2D          # arraste o nó SpawnPoints aqui
@export var tempo_primeira_onda: float = 3.0
@export var tempo_entre_ondas: float = 20.0
@export var inimigos_primeira_onda: int = 4
@export var inimigos_a_mais_por_onda: int = 2
@export var intervalo_entre_inimigos: float = 0.5

var onda_atual: int = 0
var ativo: bool = true


func _ready():
	await get_tree().create_timer(tempo_primeira_onda).timeout
	while ativo:
		await iniciar_onda()
		await get_tree().create_timer(tempo_entre_ondas).timeout


func iniciar_onda():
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
		get_parent().add_child(inimigo)  # entra no World, que tem Y Sort
		# um pequeno desvio aleatório pra não nascerem todos empilhados
		inimigo.global_position = ponto.global_position + Vector2(randf_range(-40, 40), randf_range(-40, 40))
		await get_tree().create_timer(intervalo_entre_inimigos).timeout


# o Game Over vai chamar isso pra parar de mandar inimigos
func parar():
	ativo = false
