extends Node

@export var cena_ovelha: PackedScene
@export var texturas: Array[Texture2D]       # ovelha branca e ovelha preta
@export var day_night: Node
@export var ovelhas_por_dia: int = 3
@export var area: Rect2 = Rect2(-300, -300, 2600, 1900)  # onde elas podem surgir
@export var distancia_minima_celeiro: float = 500.0


func _ready():
	day_night.amanheceu.connect(_ao_amanhecer)
	day_night.anoiteceu.connect(_ao_anoitecer)


func _ao_amanhecer(_dia):
	var celeiro = get_tree().get_first_node_in_group("celeiro")
	for i in ovelhas_por_dia:
		var ovelha = cena_ovelha.instantiate()
		get_parent().add_child(ovelha)
		ovelha.global_position = sortear_posicao(celeiro)
		if texturas.size() > 0:
			ovelha.get_node("Sprite2D").texture = texturas.pick_random()

# as ovelhas que não foram resgatadas fogem pra floresta
func _ao_anoitecer(_noite):
	for ovelha in get_tree().get_nodes_in_group("ovelhas"):
		if ovelha.estado == ovelha.Estado.VAGANDO:
			ovelha.fugir()
# sorteia um ponto longe do celeiro, pra dar trabalho de buscar
func sortear_posicao(celeiro) -> Vector2:
	for tentativa in 20:
		var p = Vector2(
			randf_range(area.position.x, area.end.x),
			randf_range(area.position.y, area.end.y)
		)
		if celeiro == null or p.distance_to(celeiro.global_position) > distancia_minima_celeiro:
			return p
	return area.get_center()
