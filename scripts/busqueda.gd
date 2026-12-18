extends ScrollContainer

const CAMPOS = ["genres","language","status"]
const NOMBRES = ["Género","Idioma","Estado de emisión"]
var campo: LineEdit
var salida: VBoxContainer
var resultados := []
var filtros = ["","",""]
var consulta := ""
var solicitud := 0

func _ready():
	UI.texto($Contenido,"Búsqueda",25)
	campo = UI.poner($Contenido,LineEdit.new())
	campo.placeholder_text = "Título de la serie"
	campo.custom_minimum_size.y = 52
	campo.clear_button_enabled = true
	campo.max_length = 140
	campo.text_submitted.connect(buscar)
	campo.text_changed.connect(func(t):
		if t.strip_edges().is_empty():
			solicitud += 1
			historial()
	)
	UI.boton($Contenido,"Buscar",func(): buscar(campo.text),"Accion","busqueda")
	salida = UI.caja($Contenido)
	historial()

func historial():
	UI.vaciar(salida)
	consulta = ""
	filtros = ["","",""]
	if Datos.historial.is_empty():
		return
	var cab = UI.fila(salida)
	UI.texto(cab,"Recientes",18)
	UI.boton(cab,"Borrar todo",confirmar,"Plano")
	for t in Datos.historial:
		var linea = UI.fila(salida)
		var b = UI.boton(linea,t,buscar.bind(t))
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.clip_text = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		UI.boton(linea,"",borrar.bind(t),"Plano","cerrar").accessibility_name = "Eliminar " + t

func borrar(t):
	Datos.historial.erase(t)
	Datos.guardar()
	historial()

func confirmar():
	var app = get_tree().current_scene
	var panel = app.dialogo("Borrar historial")
	UI.texto(panel,"¿Quieres eliminar todas las búsquedas recientes?")
	UI.boton(panel,"Sí, borrar todo",func():
		Datos.historial.clear()
		Datos.guardar()
		historial()
		app.cerrar()
	,"Accion")
	UI.boton(panel,"Cancelar",app.cerrar)

func buscar(t):
	t = t.strip_edges()
	if not t:
		campo.grab_focus()
		return
	campo.release_focus()
	campo.text = t
	if t != consulta:
		filtros = ["","",""]
	consulta = t
	Datos.registrar(t)
	solicitud += 1
	var turno = solicitud
	scroll_vertical = 0
	UI.vaciar(salida)
	UI.texto(salida,"Buscando series…",16,true)
	var datos = await Red.buscar(t)
	if turno != solicitud:
		return
	if datos == null:
		UI.vaciar(salida)
		UI.fallo(salida,buscar.bind(t))
		return
	resultados = datos
	mostrar()

func coincide(s):
	for i in 3:
		var valor = s.get(CAMPOS[i])
		if filtros[i] and (filtros[i] not in valor if valor is Array else filtros[i] != valor):
			return false
	return true

func mostrar():
	UI.vaciar(salida)
	if resultados.is_empty():
		UI.texto(salida,"Sin resultados para esta búsqueda",18,true)
		return
	var fila = UI.fila(salida)
	UI.texto(fila,"Resultados",19)
	UI.boton(fila,"Filtros",abrir_filtros,"","filtros")
	var activos = []
	for v in filtros:
		if v:
			activos.append(Datos.TRADUCCION.get(v,v))
	if activos:
		UI.texto(salida," · ".join(activos),14)
	var visibles = resultados.filter(coincide)
	if visibles.is_empty():
		UI.texto(salida,"Ninguna serie coincide con tus filtros.",16,true)
	if activos:
		UI.boton(salida,"Limpiar filtros",aplicar.bind(["","",""]),"Plano")
	for serie in visibles:
		var panel = UI.poner(salida,PanelContainer.new())
		var linea = UI.fila(panel)
		UI.foto(linea,UI.portada(serie),77,108)
		var datos = UI.caja(linea)
		datos.size_flags_vertical = SIZE_SHRINK_CENTER
		UI.texto(datos,serie.name,18)
		var anio = str(serie.premiered).left(4) if serie.get("premiered") else "Sin fecha"
		UI.texto(datos,anio+"  ·  "+Datos.TRADUCCION.get(serie.status,serie.status),14)
		var abrir = UI.boton(panel,"",get_tree().current_scene.abrir.bind(serie),"Plano")
		abrir.accessibility_name = "Ver ficha de " + serie.name

func abrir_filtros():
	var app = get_tree().current_scene
	var caja = app.dialogo("Filtros")
	var nuevos = filtros.duplicate()
	for i in 3:
		UI.texto(caja,NOMBRES[i],17)
		var valores = []
		for serie in resultados:
			var dato = serie.get(CAMPOS[i])
			for v in (dato if dato is Array else [dato]):
				if v and v not in valores:
					valores.append(v)
		valores.sort()
		valores.push_front("")
		var opciones = UI.poner(caja,HFlowContainer.new())
		for valor in valores:
			var b = UI.boton(opciones,Datos.TRADUCCION.get(valor,valor) if valor else "Todos",seleccionar.bind(opciones,nuevos,i,valor,valores))
			b.add_theme_font_size_override("font_size",14)
		seleccionar(opciones,nuevos,i,nuevos[i],valores)
	UI.boton(caja,"Aplicar filtros",aplicar.bind(nuevos),"Accion")
	UI.boton(caja,"Limpiar filtros",aplicar.bind(["","",""]),"Plano")

func seleccionar(opciones,nuevos,i,valor,valores):
	nuevos[i] = valor
	for b in opciones.get_children():
		b.theme_type_variation = "Activo" if valores[b.get_index()] == valor else "Plano"

func aplicar(nuevos):
	filtros = nuevos
	get_tree().current_scene.cerrar()
	mostrar()
