extends Node

signal lado_mudou(eh_colorido: bool)
signal evento_aconteceu(nome_evento: StringName, valor: bool)

var eh_colorido := false
var eventos_concluidos: Dictionary = {} # Ex: {"idoso_ajudado": true}

func alternar_lado() -> void:
	print_debug("trocou lado")
	eh_colorido = not eh_colorido
	lado_mudou.emit(eh_colorido)

func marcar_evento(nome_evento: StringName, valor := true) -> void:
	eventos_concluidos[nome_evento] = valor
	evento_aconteceu.emit(nome_evento, valor)

func ja_aconteceu(nome_evento: StringName) -> bool:
	return eventos_concluidos.get(nome_evento, false)
