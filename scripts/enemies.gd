extends CharacterBody2D

signal inimigo_morreu

@export var velocidade: float = 80.0          # infectado é lento
@export var vida_maxima: int = 50
@export var dano: int = 10
@export var tempo_entre_ataques: float = 1.0  # segundos entre mordidas
@export var distancia_perseguir_jogador: float = 250.0
@export var grupo_celeiro: String = "celeiro" # nome do grupo que você deu ao celeiro

var vida_atual: int
var tempo_ataque: float = 0.0
var morto: bool = false
var celeiro: Node2D
var jogador: Node2D
var ataque_x: float  # distância da boca até o centro do lobo

@onready var sprite = $Sprite2D
@onready var area_ataque: Area2D = $AreaAtaque
@onready var forma_ataque: CollisionShape2D = $AreaAtaque/CollisionShape2D


func _ready():
	vida_atual = vida_maxima
	add_to_group("inimigos")
	celeiro = get_tree().get_first_node_in_group(grupo_celeiro)
	jogador = get_tree().get_first_node_in_group("jogador")
	ataque_x = abs(forma_ataque.position.x)


# O alvo principal é o celeiro. Se o jogador chegar perto, o lobo vai atrás dele.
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
		# encostou no alvo: para e ataca no ritmo do tempo_entre_ataques
		velocity = Vector2.ZERO
		if tempo_ataque <= 0:
			alvo.levar_dano(dano)
			tempo_ataque = tempo_entre_ataques
	else:
		# anda em direção ao alvo
		var direcao = global_position.direction_to(alvo.global_position)
		velocity = direcao * velocidade
		if direcao.x != 0:
			virar(direcao.x < 0)

	move_and_slide()


# Vira o desenho e leva a boca (área de ataque) pro mesmo lado
func virar(olhando_esquerda: bool):
	sprite.flip_h = olhando_esquerda
	if olhando_esquerda:
		forma_ataque.position.x = -ataque_x
	else:
		forma_ataque.position.x = ataque_x


# Mesmo nome do jogador e do celeiro: o facão chama inimigo.levar_dano(25)
func levar_dano(quantidade: int):
	if morto:
		return

	vida_atual = max(vida_atual - quantidade, 0)

	if vida_atual == 0:
		morrer()
		return

	# pisca vermelho e volta ao normal
	sprite.modulate = Color(1, 0.4, 0.4)
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color(1, 1, 1), 0.15)


func morrer():
	morto = true
	inimigo_morreu.emit()
	queue_free()  # remove o inimigo do jogo
