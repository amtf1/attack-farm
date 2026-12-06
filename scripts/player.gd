extends CharacterBody2D

signal vida_mudou(vida_atual, vida_maxima)
signal jogador_morreu

@export var speed: float = 200.0
@export var vida_maxima: int = 100
@export var tempo_invencivel: float = 0.5  # segundos sem tomar dano depois de um golpe

var vida_atual: int
var invencivel: bool = false
var morto: bool = false

# A barra é opcional: se não existir um nó "HealthBar" no player, o script funciona igual.
@onready var indicador = get_node_or_null("HealthBar")
@onready var sprite = $Sprite2D


func _ready():
	vida_atual = vida_maxima
	add_to_group("jogador")  # os inimigos vão achar o jogador por este grupo
	if indicador:
		indicador.max_value = vida_maxima
		indicador.value = vida_atual


func _physics_process(_delta: float) -> void:
	if morto:
		return

	var direction = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)
	velocity = direction * speed
	move_and_slide()


# Mesmo nome da função do celeiro: o inimigo chama alvo.levar_dano(x) nos dois.
func levar_dano(quantidade: int):
	if morto or invencivel:
		return

	vida_atual = max(vida_atual - quantidade, 0)
	if indicador:
		indicador.value = vida_atual

	vida_mudou.emit(vida_atual, vida_maxima)

	if vida_atual == 0:
		morrer()
	else:
		piscar()


func piscar():
	# fica vermelho e invencível por um instante, pra não morrer instantâneo
	invencivel = true
	sprite.modulate = Color(1, 0.4, 0.4)
	await get_tree().create_timer(tempo_invencivel).timeout
	if not morto:
		sprite.modulate = Color(1, 1, 1)
	invencivel = false


func morrer():
	morto = true
	velocity = Vector2.ZERO
	sprite.modulate = Color(0.4, 0.4, 0.4)  # fica cinza
	jogador_morreu.emit()
	print("Jogador morreu!")


# --- TESTE: apague quando o inimigo estiver pronto ---
func _process(_delta):
	if InputMap.has_action("dano_jogador") and Input.is_action_just_pressed("dano_jogador"):
		levar_dano(15)
