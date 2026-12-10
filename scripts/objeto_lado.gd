extends Node2D

@export var aparece_no_colorido := true # false se for objeto do lado cinza

func _ready() -> void:
	EstadoJogo.lado_mudou.connect(_atualizar)
	_atualizar(EstadoJogo.eh_colorido)

func _atualizar(eh_colorido: bool) -> void:
	var mostrar_agora := (eh_colorido == aparece_no_colorido)
	visible = mostrar_agora
	# para o jogador não esbarrar nem clicar nele
	process_mode = Node.PROCESS_MODE_INHERIT if mostrar_agora else Node.PROCESS_MODE_DISABLED
