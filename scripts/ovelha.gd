extends CharacterBody2D

enum Estado { VAGANDO, SEGUINDO, RESGATADA }

@export var velocidade_vagando: float = 40.0
@export var velocidade_seguindo: float = 380.0
@export var distancia_para_seguir: float = 120.0  # quão perto o jogador precisa chegar
@export var distancia_do_jogador: float = 90.0    # para de andar quando já está colada nele  # perto assim do celeiro, ela entra
@export var municao_por_ovelha: int = 6
@export var desenho_olha_para_esquerda: bool = true
@export var la_por_ovelha: int = 2

var estado: Estado = Estado.VAGANDO
var direcao_vagando: Vector2 = Vector2.ZERO
var tempo_vagando: float = 0.0
var jogador: Node2D
var celeiro: Node2D

@onready var sprite = $Sprite2D


func _ready():
	add_to_group("ovelhas")
	jogador = get_tree().get_first_node_in_group("jogador")
	celeiro = get_tree().get_first_node_in_group("celeiro")


func _physics_process(delta: float) -> void:
	match estado:
		Estado.VAGANDO:
			vagar(delta)
		Estado.SEGUINDO:
			seguir()
		Estado.RESGATADA:
			return

	if velocity.x != 0:
		var indo_para_direita = velocity.x > 0
		sprite.flip_h = indo_para_direita if desenho_olha_para_esquerda else not indo_para_direita

	move_and_slide()


func vagar(delta: float):
	# a cada poucos segundos escolhe andar pra um lado ou ficar parada
	tempo_vagando -= delta
	if tempo_vagando <= 0:
		tempo_vagando = randf_range(1.5, 3.5)
		if randf() < 0.4:
			direcao_vagando = Vector2.ZERO
		else:
			direcao_vagando = Vector2.from_angle(randf() * TAU)
	velocity = direcao_vagando * velocidade_vagando

	if is_instance_valid(jogador) and not jogador.morto:
		if global_position.distance_to(jogador.global_position) < distancia_para_seguir:
			estado = Estado.SEGUINDO
			print("Uma ovelha está te seguindo!")


func seguir():
	if not is_instance_valid(jogador) or jogador.morto:
		estado = Estado.VAGANDO
		return

	if global_position.distance_to(jogador.global_position) > distancia_do_jogador:
		velocity = global_position.direction_to(jogador.global_position) * velocidade_seguindo
	else:
		velocity = Vector2.ZERO


func resgatar():
	if estado == Estado.RESGATADA:
		return
	estado = Estado.RESGATADA
	velocity = Vector2.ZERO
	if celeiro.has_method("guardar_animal"):
		celeiro.guardar_animal()
	if jogador.has_method("ganhar_la"):
		jogador.ganhar_la(la_por_ovelha)
	# some aos poucos, como se entrasse no celeiro
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)
# chamada quando anoitece: a ovelha some aos poucos
func fugir():
	if estado == Estado.RESGATADA:
		return
	estado = Estado.RESGATADA  # para de andar e de reagir
	velocity = Vector2.ZERO
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	tween.tween_callback(queue_free)
# toca um som filho deste nó, se ele existir
func tocar(nome: String):
	var som = get_node_or_null(nome)
	if som:
		som.play()
