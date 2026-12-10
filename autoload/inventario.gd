extends Node

signal inventario_atualizado

var itens: Array = []
var fotos_na_camera: Array[FichaFoto] = []
var fotos_impressas: Array[FichaFoto] = []

func guardar_foto_na_camera(foto: FichaFoto) -> void:
	if foto not in fotos_na_camera:
		fotos_na_camera.append(foto)
		inventario_atualizado.emit()

func imprimir_foto(foto: FichaFoto) -> bool:
	if foto == null:
		return false
	if foto not in fotos_impressas:
		fotos_impressas.append(foto)
		inventario_atualizado.emit()
		return true
	return false
