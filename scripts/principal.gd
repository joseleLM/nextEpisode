extends Control

@onready var paginas = $Zona/Columna/Paginas
@onready var base = $Zona/Columna/Barra/Base
@onready var botones = base.get_node("Botones")
@onready var capsula = base.get_node("Capsula")
var actual := 0
var ficha = null
var modal = null
var movimiento: Tween
var gesto := Callable()

func _ready():
	get_tree().auto_accept_quit = false
	get_tree().quit_on_go_back = false
	aplicar_tema()
	var nombres = ["Inicio","Búsqueda","Mi lista","Perfil"]
	for id in ["inicio","busqueda","lista","perfil"]:
		var i = paginas.get_child_count()
		var pagina = load("res://escenas/"+id+".tscn").instantiate()
		paginas.add_child(pagina)
		var b = UI.boton(botones,nombres[i],ir.bind(i),"Plano",id)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.add_theme_font_size_override("font_size",12)
	base.resized.connect(colocar.bind(false))
	ir(0)
	DisplayServer.set_system_theme_change_callback(cambio_sistema)

func cambio_sistema():
	if Datos.tema == 0:
		aplicar_tema()

func aplicar_tema():
	UI.configurar()
	theme = UI.tema
	$Fondo.color = UI.fondo
	capsula.add_theme_stylebox_override("panel",UI.estilo(UI.suave,28,0))
	colocar(false)

func colocar(animar):
	if botones.get_child_count() < 4:
		return
	var ancho = base.size.x / 4.0
	capsula.size = Vector2(ancho,base.size.y)
	var x = ancho * actual
	if movimiento:
		movimiento.kill()
	if animar:
		movimiento = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		movimiento.tween_property(capsula,"position:x",x,0.28)
	else:
		capsula.position.x = x
	for b in botones.get_children():
		var color = UI.acento if b.get_index() == actual else UI.tinta
		for clave in ["font_color","icon_normal_color","icon_color","font_hover_color","icon_hover_color"]:
			b.add_theme_color_override(clave,color)

func ir(i):
	cerrar()
	if ficha:
		paginas.remove_child(ficha)
		ficha.queue_free()
		ficha = null
	actual = i
	for p in paginas.get_children():
		p.visible = p.get_index() == i
	colocar(true)
	aparecer(paginas.get_child(i))

func aparecer(p):
	p.modulate.a = 0.3
	p.create_tween().tween_property(p,"modulate:a",1.0,0.19)

func abrir(serie):
	paginas.get_child(actual).hide()
	ficha = preload("res://escenas/ficha.tscn").instantiate()
	paginas.add_child(ficha)
	ficha.cargar(serie)
	aparecer(ficha)

func dialogo(titulo):
	cerrar()
	modal = UI.poner(self,ColorRect.new())
	modal.color = Color(0.03,0.02,0.14,0.65)
	modal.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var margen = UI.poner(modal,MarginContainer.new())
	margen.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	margen.offset_top = 34
	var panel = UI.poner(margen,PanelContainer.new())
	panel.size_flags_vertical = SIZE_SHRINK_END
	var caja = UI.caja(panel)
	var fila = UI.fila(caja)
	UI.texto(fila,titulo,20)
	UI.boton(fila,"",cerrar,"Plano","cerrar")
	var scroll = UI.poner(caja,ScrollContainer.new())
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.y = min(520.0,size.y * 0.67)
	panel.modulate.a = 0
	var entrada = panel.create_tween().set_parallel()
	entrada.tween_property(panel,"modulate:a",1.0,0.22)
	entrada.tween_property(margen,"offset_bottom",0.0,0.25).from(100.0)
	return UI.caja(scroll)

func cerrar():
	gesto = Callable()
	if modal:
		remove_child(modal)
		modal.queue_free()
		modal = null

func volver():
	if modal:
		cerrar()
	elif ficha:
		ir(actual)
	elif actual != 0:
		ir(0)
	else:
		get_tree().quit()

func _input(evento):
	if evento.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		volver()
	elif gesto.is_valid():
		gesto.call(evento)

func _notification(que):
	if que == NOTIFICATION_WM_GO_BACK_REQUEST:
		volver()
	elif que == NOTIFICATION_WM_CLOSE_REQUEST:
		get_tree().quit()
