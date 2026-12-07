extends Node
# Faz o sprite do pai balançar e pular enquanto ele se move.
# Coloque como filho de qualquer CharacterBody2D (player, lobo, ovelha).

@export var sprite: Node2D                    # se vazio, usa o "Sprite2D" do pai
@export var inclinacao: float = 6.0           # graus de balanço pros lados
@export var altura_pulo: float = 6.0          # pixels que sobe a cada passo
@export var velocidade_passo: float = 12.0    # quão rápido balança
@export var achatar: float = 0.04             # "amassadinho" ao pisar (0 = desliga)

var corpo: CharacterBody2D
var tempo: float = 0.0
var posicao_base: Vector2
var escala_base: Vector2


func _ready():
	corpo = get_parent()
	if sprite == null:
		sprite = corpo.get_node_or_null("Sprite2D")
	posicao_base = sprite.position
	escala_base = sprite.scale


func _process(delta: float) -> void:
	if sprite == null:
		return

	var andando = corpo.velocity.length() > 10.0

	if andando:
		tempo += delta * velocidade_passo
		var onda = sin(tempo)
		var passo = abs(onda)  # 0 = pé no chão, 1 = no alto do passo
		sprite.rotation = deg_to_rad(onda * inclinacao)
		sprite.position.y = posicao_base.y - passo * altura_pulo
		# estica no ar, amassa ao pisar
		var estica = (passo - 0.5) * 2.0 * achatar
		sprite.scale = escala_base * Vector2(1.0 - estica, 1.0 + estica)
	else:
		# volta suavemente à pose parada
		tempo = 0.0
		var suave = clamp(delta * 12.0, 0.0, 1.0)
		sprite.rotation = lerp_angle(sprite.rotation, 0.0, suave)
		sprite.position.y = lerp(sprite.position.y, posicao_base.y, suave)
		sprite.scale = sprite.scale.lerp(escala_base, suave)
