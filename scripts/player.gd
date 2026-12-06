extends CharacterBody2D

signal vida_mudou(vida_atual, vida_maxima)
signal jogador_morreu

@export var speed: float = 200.0
@export var vida_maxima: int = 100
@export var tempo_invencivel: float = 0.5

@export_group("Facão")
@export var dano_facao: int = 25
@export var tempo_entre_golpes: float = 0.6

var vida_atual: int
var invencivel: bool = false
var morto: bool = false
var tempo_golpe: float = 0.0

@onready var indicador = get_node_or_null("HealthBar")
@onready var sprite = $Sprite2D
@onready var pivo_facao: Node2D = $PivoFacao
@onready var area_facao: Area2D = $PivoFacao/AreaFacao
@onready var visual_golpe = get_node_or_null("PivoFacao/AreaFacao/Golpe")


func _ready():
	vida_atual = vida_maxima
	add_to_group("jogador")
	if indicador:
		indicador.max_value = vida_maxima
		indicador.value = vida_atual


func _physics_process(delta: float) -> void:
	if morto:
		return

	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()

	tempo_golpe -= delta
	pivo_facao.look_at(get_global_mouse_position())

	if Input.is_action_just_pressed("attack") and tempo_golpe <= 0:
		golpear()


func golpear():
	tempo_golpe = tempo_entre_golpes

	for corpo in area_facao.get_overlapping_bodies():
		if corpo.is_in_group("inimigos"):
			corpo.levar_dano(dano_facao)

	if visual_golpe:
		visual_golpe.visible = true
		await get_tree().create_timer(0.1).timeout
		visual_golpe.visible = false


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
	invencivel = true
	sprite.modulate = Color(1, 0.4, 0.4)
	await get_tree().create_timer(tempo_invencivel).timeout
	if not morto:
		sprite.modulate = Color(1, 1, 1)
	invencivel = false


func morrer():
	morto = true
	velocity = Vector2.ZERO
	sprite.modulate = Color(0.4, 0.4, 0.4)
	jogador_morreu.emit()
	print("Jogador morreu!")
