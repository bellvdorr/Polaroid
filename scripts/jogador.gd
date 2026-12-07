class_name Jogador
extends CharacterBody2D

@export var _velocidade: float = 120.0
@export var _distancia_interacao: float = 16.0

var _direcao_olhar := Vector2.DOWN

@onready var _area_interacao: Area2D= $AreaInteracao

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_area_interacao.position = _direcao_olhar * _distancia_interacao

func _physics_process(_delta: float) -> void:
	var input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input * _velocidade

	if input != Vector2.ZERO:
		_direcao_olhar = input.normalized()
		_area_interacao.position = _direcao_olhar * _distancia_interacao

	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interagir"):
		var alvo := _pegar_objeto_mais_proximo()
		if alvo:
			alvo.interacao(self)

func _pegar_objeto_mais_proximo() -> Node:
	var mais_proximo: Node = null
	var menor_distancia := INF

	for area in _area_interacao.get_overlapping_areas():
		if area.has_method("interacao"):
			var distancia := global_position.distance_to(area.global_position)
			if distancia < menor_distancia:
				menor_distancia = distancia
				mais_proximo = area

	return mais_proximo
