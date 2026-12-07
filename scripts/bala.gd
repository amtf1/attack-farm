extends Area2D

@export var velocidade: float = 900.0
@export var dano: int = 20
@export var tempo_de_vida: float = 1.5  # some sozinha se não acertar nada

var direcao: Vector2 = Vector2.RIGHT


func _ready():
	body_entered.connect(_ao_acertar)
	get_tree().create_timer(tempo_de_vida).timeout.connect(queue_free)


func _physics_process(delta: float) -> void:
	position += direcao * velocidade * delta


func _ao_acertar(corpo):
	if corpo.is_in_group("jogador"):
		return  # não acerta quem atirou
	if corpo.is_in_group("inimigos"):
		corpo.levar_dano(dano)
	queue_free()  # some ao bater em inimigo, celeiro, etc.
