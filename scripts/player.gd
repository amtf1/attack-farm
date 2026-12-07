extends CharacterBody2D

signal vida_mudou(vida_atual, vida_maxima)
signal jogador_morreu
signal municao_mudou(municao)
signal arma_mudou(arma)
signal la_mudou(la)

@export var speed: float = 200.0
@export var vida_maxima: int = 100
@export var tempo_invencivel: float = 0.5

@export_group("Facão")
@export var dano_facao: int = 25
@export var tempo_entre_golpes: float = 0.6

@export_group("Pistola")
@export var cena_bala: PackedScene
@export var municao_inicial: int = 24
@export var tempo_entre_tiros: float = 0.4

@export_group("Visual")
@export var textura_frente: Texture2D
@export var textura_costas: Texture2D

var vida_atual: int
var invencivel: bool = false
var morto: bool = false
var tempo_golpe: float = 0.0
var tempo_tiro: float = 0.0
var municao: int
var la: int = 0
var arma_atual: String = "facao"
var rotacao_base_arma: float = 0.0
var posicao_base_arma: Vector2

@onready var indicador = get_node_or_null("HealthBar")
@onready var sprite = $Sprite2D
@onready var pivo_facao: Node2D = $PivoFacao
@onready var area_facao: Area2D = $PivoFacao/AreaFacao
@onready var ponta_arma = get_node_or_null("PivoFacao/PontaArma")
@onready var arma_visual = get_node_or_null("PivoFacao/Golpe")  # AnimatedSprite2D


func _ready():
	vida_atual = vida_maxima
	municao = municao_inicial
	add_to_group("jogador")
	if indicador:
		indicador.max_value = vida_maxima
		indicador.value = vida_atual
	if arma_visual:
		rotacao_base_arma = arma_visual.rotation
		posicao_base_arma = arma_visual.position
		arma_visual.animation_finished.connect(_ao_terminar_animacao_arma)
	atualizar_arma_visual()


func _physics_process(delta: float) -> void:
	if morto:
		return

	# --- movimento ---
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()
	atualizar_visual(direction)

	# --- mira: o pivô aponta pro mouse ---
	tempo_golpe -= delta
	tempo_tiro -= delta
	var mira = get_global_mouse_position() - pivo_facao.global_position
	pivo_facao.rotation = mira.angle()
	# espelha quando mira pra esquerda, pra arma não ficar de cabeça pra baixo
	pivo_facao.scale.y = -1.0 if mira.x < 0 else 1.0

	# --- troca de arma ---
	if InputMap.has_action("weapon_1") and Input.is_action_just_pressed("weapon_1"):
		trocar_arma("facao")
	if InputMap.has_action("weapon_2") and Input.is_action_just_pressed("weapon_2"):
		trocar_arma("pistola")

	# --- ataque ---
	if Input.is_action_just_pressed("attack"):
		if arma_atual == "facao" and tempo_golpe <= 0:
			golpear()
		elif arma_atual == "pistola" and tempo_tiro <= 0:
			atirar()


# frente/costas pelo movimento vertical, esquerda/direita pelo horizontal
func atualizar_visual(direction: Vector2):
	if direction.y < -0.1 and textura_costas:
		sprite.texture = textura_costas
	elif direction.y > 0.1 and textura_frente:
		sprite.texture = textura_frente
	if direction.x != 0:
		sprite.flip_h = direction.x < 0


func trocar_arma(nova_arma: String):
	if arma_atual == nova_arma:
		return
	arma_atual = nova_arma
	atualizar_arma_visual()
	arma_mudou.emit(arma_atual)


# mostra o facão parado ou a pistola, na posição de descanso
func atualizar_arma_visual():
	if arma_visual == null:
		return
	arma_visual.rotation = rotacao_base_arma
	arma_visual.position = posicao_base_arma
	if arma_atual == "facao":
		arma_visual.play("idle")
	else:
		arma_visual.play("pistola")


# quando a animação do golpe termina, volta pro facão parado
func _ao_terminar_animacao_arma():
	if arma_visual.animation == "golpe":
		atualizar_arma_visual()


func golpear():
	tocar("SomGolpe")
	tempo_golpe = tempo_entre_golpes

	for corpo in area_facao.get_overlapping_bodies():
		if corpo.is_in_group("inimigos"):
			corpo.levar_dano(dano_facao)

	if arma_visual:
		arma_visual.play("golpe")


func atirar():
	tocar("SomTiro")
	if municao <= 0:
		print("Sem munição!")
		return
	if cena_bala == null:
		push_warning("Cena da bala não foi atribuída no Inspector do Player")
		return

	tempo_tiro = tempo_entre_tiros
	municao -= 1
	municao_mudou.emit(municao)

	var origem = ponta_arma.global_position if ponta_arma else pivo_facao.global_position
	var bala = cena_bala.instantiate()
	get_tree().current_scene.add_child(bala)
	bala.global_position = origem
	bala.direcao = origem.direction_to(get_global_mouse_position())
	bala.rotation = bala.direcao.angle()

	# coice da pistola: recua e volta
	if arma_visual:
		var tween = create_tween()
		arma_visual.position = posicao_base_arma + Vector2(-10, 0)
		tween.tween_property(arma_visual, "position", posicao_base_arma, 0.1)


func ganhar_municao(quantidade: int):
	municao += quantidade
	municao_mudou.emit(municao)


func ganhar_la(quantidade: int):
	la += quantidade
	la_mudou.emit(la)


func gastar_la(quantidade: int) -> bool:
	if la < quantidade:
		return false
	la -= quantidade
	la_mudou.emit(la)
	return true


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
	if arma_visual:
		arma_visual.visible = false
	jogador_morreu.emit()
	print("Jogador morreu!")
	
# toca um som filho deste nó, se ele existir
func tocar(nome: String):
	var som = get_node_or_null(nome)
	if som:
		som.pitch_scale = randf_range(0.9, 1.1)
		som.play()
# chamado ao amanhecer: vida volta a 100%
func curar_total():
	if morto:
		return
	vida_atual = vida_maxima
	if indicador:
		indicador.value = vida_atual
	vida_mudou.emit(vida_atual, vida_maxima)
