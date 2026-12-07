extends Area2D

@export var preco: int = 3             # lãs
@export var balas_por_compra: int = 8

var jogador_perto: Node = null

@onready var aviso: Label = $Aviso
@onready var sprite = $Sprite2D


func _ready():
	add_to_group("comerciante")
	aviso.visible = false
	body_entered.connect(_ao_entrar)
	body_exited.connect(_ao_sair)
	# chega aparecendo aos poucos
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.6)


func _ao_entrar(corpo):
	if corpo.is_in_group("jogador"):
		jogador_perto = corpo
		atualizar_aviso()
		aviso.visible = true


func _ao_sair(corpo):
	if corpo == jogador_perto:
		jogador_perto = null
		aviso.visible = false


func _process(_delta):
	if jogador_perto and Input.is_action_just_pressed("interact"):
		comprar()


func comprar():
	tocar("fala")
	if jogador_perto.gastar_la(preco):
		jogador_perto.ganhar_municao(balas_por_compra)
		atualizar_aviso()
		# pulinho de "negócio fechado"
		var tween = create_tween()
		tween.tween_property(sprite, "scale", sprite.scale * 1.1, 0.08)
		tween.tween_property(sprite, "scale", sprite.scale, 0.08)
	else:
		aviso.text = "Lã insuficiente! (%d/%d)" % [jogador_perto.la, preco]


func atualizar_aviso():
	aviso.text = "[E] %d balas por %d lãs\nVocê tem %d lãs" % [balas_por_compra, preco, jogador_perto.la]


# chamado quando anoitece
func ir_embora():
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.6)
	tween.tween_callback(queue_free)
# toca um som filho deste nó, se ele existir
func tocar(nome: String):
	var som = get_node_or_null(nome)
	if som:
		som.play()
