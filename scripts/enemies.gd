extends CharacterBody2D

signal inimigo_morreu

@export var velocidade: float = 80.0
@export var vida_maxima: int = 50
@export var dano: int = 10
@export var tempo_entre_ataques: float = 1.0
@export var distancia_perseguir_jogador: float = 250.0
@export var grupo_celeiro: String = "celeiro"
@export var espalhar_no_celeiro: float = 200.0  # quanto os lobos se espalham ao longo da parede
@export var distancia_separacao: float = 120.0  # abaixo disso, um lobo afasta o outro
@export var forca_separacao: float = 1.5

var vida_atual: int
var tempo_ataque: float = 0.0
var morto: bool = false
var celeiro: Node2D
var jogador: Node2D
var ataque_x: float
var desvio_celeiro: Vector2  # ponto da parede que ESTE lobo vai atacar

@onready var sprite = $Sprite2D
@onready var area_ataque: Area2D = $AreaAtaque
@onready var forma_ataque: CollisionShape2D = $AreaAtaque/CollisionShape2D


func _ready():
	vida_atual = vida_maxima
	add_to_group("inimigos")
	celeiro = get_tree().get_first_node_in_group(grupo_celeiro)
	jogador = get_tree().get_first_node_in_group("jogador")
	ataque_x = abs(forma_ataque.position.x)
	# cada lobo sorteia um pedaço da parede pra morder
	desvio_celeiro = Vector2(randf_range(-espalhar_no_celeiro, espalhar_no_celeiro), randf_range(-20, 20))


func escolher_alvo() -> Node2D:
	if is_instance_valid(jogador) and not jogador.morto:
		if global_position.distance_to(jogador.global_position) < distancia_perseguir_jogador:
			return jogador
	if is_instance_valid(celeiro):
		return celeiro
	return null


func _physics_process(delta: float) -> void:
	if morto:
		return

	tempo_ataque -= delta
	var alvo = escolher_alvo()

	if alvo == null:
		velocity = Vector2.ZERO
	elif area_ataque.overlaps_body(alvo):
		# mordendo: fica no lugar, mas ainda se ajeita pra não ficar em cima do vizinho
		velocity = calcular_separacao() * velocidade * 0.5
		if tempo_ataque <= 0:
			alvo.levar_dano(dano)
			# investida rápida na direção da mordida
			var frente = -1.0 if sprite.flip_h else 1.0
			var tween = create_tween()
			tween.tween_property(sprite, "position:x", sprite.position.x + 25 * frente, 0.05)
			tween.tween_property(sprite, "position:x", sprite.position.x, 0.12)
			tempo_ataque = tempo_entre_ataques
	else:
		var destino = alvo.global_position
		if alvo == celeiro:
			destino += desvio_celeiro
		var direcao = global_position.direction_to(destino)
		# junta a vontade de ir pro alvo com o empurrão dos vizinhos
		velocity = (direcao + calcular_separacao()).normalized() * velocidade
		if direcao.x != 0:
			virar(direcao.x < 0)
	

	move_and_slide()


func virar(olhando_esquerda: bool):
	sprite.flip_h = olhando_esquerda
	if olhando_esquerda:
		forma_ataque.position.x = -ataque_x
	else:
		forma_ataque.position.x = ataque_x


func levar_dano(quantidade: int):
	if morto:
		return

	vida_atual = max(vida_atual - quantidade, 0)

	if vida_atual == 0:
		morrer()
		return

	sprite.modulate = Color(1, 0.4, 0.4)
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color(1, 1, 1), 0.15)


func morrer():
	morto = true
	inimigo_morreu.emit()
	queue_free()

# soma um "empurrãozinho" pra longe de cada lobo que estiver muito perto
func calcular_separacao() -> Vector2:
	var empurrao = Vector2.ZERO
	for outro in get_tree().get_nodes_in_group("inimigos"):
		if outro == self:
			continue
		var distancia = global_position.distance_to(outro.global_position)
		if distancia > 0 and distancia < distancia_separacao:
			# quanto mais perto, mais forte o empurrão
			empurrao += (global_position - outro.global_position).normalized() * (1.0 - distancia / distancia_separacao)
	return empurrao * forca_separacao
# toca um som filho deste nó, se ele existir
func tocar(nome: String):
	var som = get_node_or_null(nome)
	if som:
		som.play()
