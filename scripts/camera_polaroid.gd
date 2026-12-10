extends CanvasLayer

signal foto_selecionada(foto: FichaFoto)
signal foto_impressa(foto: FichaFoto)
signal selecao_fechada

@export var acao_alternar := &"alternar_camera" # troca lado cinza/colorido e moldura
@export var acao_abrir_selecao := &"abrir_fotos" # abre a lista de fotos na própria Polaroid
@export var som_pegar_camera: AudioStream
@export var som_tirar_camera: AudioStream
@export var som_imprimir: AudioStream

@onready var moldura: Control = $MolduraPolaroid
@onready var flash: ColorRect = $FlashTela
@onready var som_clique: AudioStreamPlayer2D = $SomClique

@onready var painel_selecao: Control = $PainelSelecao
@onready var grade_fotos: GridContainer = $PainelSelecao/Margem/CaixaPrincipal/Rolagem/GradeFotos
@onready var botao_imprimir: Button = $PainelSelecao/Margem/CaixaPrincipal/LinhaBotoes/BotaoImprimir
@onready var botao_fechar: Button = $PainelSelecao/Margem/CaixaPrincipal/LinhaBotoes/BotaoFecharSelecao
@onready var label_status: Label = $PainelSelecao/Margem/CaixaPrincipal/Status

@onready var foto_centro: TextureRect = get_node_or_null("FotoCentro")

var moldura_visivel := false
var selecao_aberta := false
var _foto_atual: FichaFoto = null

func _ready() -> void:
	if flash:
		flash.color.a = 0.0
		flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if moldura:
		moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
		moldura.visible = moldura_visivel
	if painel_selecao:
		painel_selecao.visible = false
	if foto_centro:
		foto_centro.visible = false
		foto_centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if botao_imprimir:
		botao_imprimir.disabled = true
		botao_imprimir.pressed.connect(_ao_clicar_imprimir)
	if botao_fechar:
		botao_fechar.pressed.connect(fechar_selecao)
	if get_viewport():
		get_viewport().size_changed.connect(_ao_redimensionar_tela)
		
	EstadoJogo.lado_mudou.connect(_ao_mudar_lado)
	_ao_mudar_lado(EstadoJogo.eh_colorido)

func _ao_redimensionar_tela() -> void:
	if foto_centro and foto_centro.visible:
		_centralizar_foto_tamanho_original()

func _unhandled_input(event: InputEvent) -> void:
	if selecao_aberta and event.is_action_pressed(&"ui_cancel"):
		fechar_selecao()
		get_viewport().set_input_as_handled()
		return

	if not selecao_aberta and event.is_action_pressed(acao_abrir_selecao):
		abrir_selecao(Inventario.fotos_na_camera)
		get_viewport().set_input_as_handled()
		return

	if not selecao_aberta and event.is_action_pressed(acao_alternar):
		EstadoJogo.alternar_lado()
		moldura_visivel = not moldura_visivel
		if moldura:
			moldura.visible = moldura_visivel
		_tocar_efeito_camera(moldura_visivel)

func abrir_selecao(fotos: Array[FichaFoto]) -> void:
	if not painel_selecao or not grade_fotos:
		return
	if label_status:
		label_status.text = "Nenhuma foto disponível" if fotos.is_empty() else "Escolha uma foto"
	
	_foto_atual = null
	if botao_imprimir:
		botao_imprimir.disabled = true
	if foto_centro:
		foto_centro.visible = false
		foto_centro.texture = null

	_limpar_grade()

	for foto in fotos:
		var botao := Button.new()
		if foto.imagem:
			botao.icon = foto.imagem

		botao.pressed.connect(_ao_escolher_foto.bind(foto))
		grade_fotos.add_child(botao)

	selecao_aberta = true
	painel_selecao.visible = true

func fechar_selecao() -> void:
	selecao_aberta = false
	_foto_atual = null
	if painel_selecao:
		painel_selecao.visible = false
	if foto_centro:
		foto_centro.visible = false
		foto_centro.texture = null
	selecao_fechada.emit()

func _ao_escolher_foto(foto: FichaFoto) -> void:
	_foto_atual = foto
	foto_selecionada.emit(foto)
	if label_status:
		var nome_foto: String = foto.titulo if foto.titulo != "" else String(foto.id)
		var ja_impressa := foto in Inventario.fotos_impressas
		label_status.text = "%s (já impressa)" % nome_foto if ja_impressa else "Selecionada: %s" % nome_foto
	
	if botao_imprimir:
		botao_imprimir.disabled = false

	_mostrar_foto_no_centro(foto)

func _mostrar_foto_no_centro(foto: FichaFoto) -> void:
	if not foto_centro or foto == null or foto.imagem == null:
		return

	foto_centro.texture = foto.imagem
	foto_centro.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto_centro.stretch_mode = TextureRect.STRETCH_KEEP
	_centralizar_foto_tamanho_original()
	foto_centro.visible = true

func _centralizar_foto_tamanho_original() -> void:
	if not foto_centro or foto_centro.texture == null:
		return

	var tamanho_original: Vector2 = foto_centro.texture.get_size()
	var tamanho_tela: Vector2 = get_viewport().get_visible_rect().size
	foto_centro.size = tamanho_original
	foto_centro.position = (tamanho_tela - tamanho_original) * 0.5

func _ao_clicar_imprimir() -> void:
	if _foto_atual == null:
		return
	var imprimiu: bool = Inventario.imprimir_foto(_foto_atual)
	if not imprimiu:
		if label_status:
			label_status.text = "Essa foto já está no inventário."
		return
	
	if som_clique and som_imprimir:
		som_clique.stream = som_imprimir
		som_clique.play()
	if label_status:
		label_status.text = "Foto impressa e enviada ao inventário!"
	foto_impressa.emit(_foto_atual)

func _limpar_grade() -> void:
	for filho in grade_fotos.get_children():
		filho.queue_free()

func _ao_mudar_lado(eh_colorido: bool) -> void:
	if moldura and moldura.visible and eh_colorido:
		moldura.modulate = Color(1.0, 0.96, 0.85, 1.0)

func _tocar_efeito_camera(pegou_camera: bool) -> void:
	if som_clique:
		som_clique.stream = som_pegar_camera if pegou_camera else som_tirar_camera
		if som_clique.stream:
			som_clique.play()

	if flash:
		flash.color.a = 0.50
		var tween := create_tween()
		tween.tween_property(flash, "color:a", 0.0, 0.16)
