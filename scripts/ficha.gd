extends ScrollContainer

var serie: Dictionary
var detalles: Dictionary
var pestanas
var contenido
var imagenes = []
var indice := 0
var zoom := 1.0
var lienzo
var foto
var inicio: Vector2
var puntos = {}

func cargar(resumen):
	var c = $Contenido
	UI.vaciar(c)
	var fila = UI.fila(c)
	UI.boton(fila,"Volver",get_tree().current_scene.volver,"Plano","atras")
	UI.foto(c,UI.portada(resumen),0,222)
	UI.texto(c,resumen.name,23,true)
	var aviso = UI.texto(c,"Cargando ficha…",16,true)
	var datos = await Red.ficha(int(resumen.id))
	aviso.queue_free()
	if not datos is Dictionary or not datos.get("_embedded") is Dictionary:
		UI.fallo(c,cargar.bind(resumen))
		return
	serie = datos
	detalles = datos._embedded
	pestanas = UI.fila(c)
	pestanas.add_theme_constant_override("separation",4)
	for nombre in ["Resumen","Episodios","Galería"]:
		var b = UI.boton(pestanas,nombre,cambiar.bind(pestanas.get_child_count()),"Plano")
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",14)
	contenido = UI.caja(c)
	cambiar(0)

func cambiar(i):
	UI.vaciar(contenido)
	for b in pestanas.get_children():
		b.theme_type_variation = "Activo" if b.get_index() == i else "Plano"
	match i:
		0: resumen_serie()
		1: temporadas()
		2: galeria()

func resumen_serie():
	var tarjeta = UI.tarjeta(contenido)
	var traduccion = Datos.TRADUCCION
	var datos = []
	for v in [UI.fecha(serie.premiered) if serie.get("premiered") else "",serie.get("language"),serie.get("status")]:
		if v:
			datos.append(traduccion.get(v,v))
	UI.texto(tarjeta,"  ·  ".join(datos),14)
	if serie.get("genres"):
		UI.texto(tarjeta,", ".join(serie.genres.map(func(g): return traduccion.get(g,g))),17)
	var nota = serie.get("rating",{}).get("average")
	if nota != null:
		UI.texto(tarjeta,"TVmaze   %s / 10" % nota,16)
	UI.texto(tarjeta,UI.limpiar(serie.get("summary")))
	if detalles.get("cast"):
		UI.texto(contenido,"Reparto",19)
		var scroll = UI.poner(contenido,ScrollContainer.new())
		scroll.vertical_scroll_mode = SCROLL_MODE_DISABLED
		var fila = UI.fila(scroll)
		for actor in detalles.cast:
			var caja = UI.caja(fila)
			caja.custom_minimum_size.x = 126
			UI.foto(caja,UI.portada(actor.person),126,170)
			UI.texto(caja,actor.person.name,15,true)
			UI.texto(caja,actor.character.name,13,true)
	for clave in ["officialSite","url"]:
		var url = serie.get(clave)
		if url and (url.begins_with("https://") or url.begins_with("http://")):
			UI.boton(contenido,"Web oficial" if clave == "officialSite" else "Ver en TVmaze",OS.shell_open.bind(url))

func temporadas():
	var grupos = {}
	for temporada in detalles.get("seasons",[]):
		grupos[temporada.number] = []
	for episodio in detalles.get("episodes",[]):
		if not grupos.has(episodio.season):
			grupos[episodio.season] = []
		grupos[episodio.season].append(episodio)
	if grupos.is_empty():
		UI.texto(contenido,"Aún no hay episodios anunciados.")
	for numero in grupos:
		var bloque = UI.caja(contenido)
		var titulo = "Temporada %d   ·   %d episodios" % [numero,grupos[numero].size()]
		var cuerpo = UI.caja(bloque)
		cuerpo.hide()
		var b = UI.boton(bloque,titulo,desplegar.bind(cuerpo,grupos[numero]),"","siguiente")
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size",15)
		bloque.move_child(b,0)

func desplegar(cuerpo, episodios):
	cuerpo.visible = not cuerpo.visible
	var flecha = cuerpo.get_parent().get_child(0)
	flecha.icon = load("res://recursos/abajo.svg" if cuerpo.visible else "res://recursos/siguiente.svg")
	if cuerpo.get_child_count():
		return
	if episodios.is_empty():
		UI.texto(cuerpo,"Por anunciar")
	for ep in episodios:
		var c = UI.tarjeta(cuerpo)
		UI.texto(c,"E%s   %s" % [str(int(ep.number)) if ep.get("number") != null else "–",ep.name],17)
		var fecha = UI.fecha(ep.get("airdate"))
		UI.texto(c,fecha + ("   ·   %d min" % ep.runtime if ep.get("runtime") else ""),14)
		if ep.get("summary"):
			var sinopsis = UI.texto(c,UI.limpiar(ep.summary),15)
			sinopsis.hide()
			UI.boton(c,"Sinopsis",alternar.bind(sinopsis),"Plano")

func alternar(nodo):
	nodo.visible = not nodo.visible

func galeria():
	imagenes.clear()
	for item in detalles.get("images",[]):
		var versiones = item.get("resolutions",{})
		if versiones.get("original"):
			imagenes.append([versiones.get("medium",versiones.original).url,versiones.original.url])
	if not imagenes and UI.portada(serie):
		imagenes.append([UI.portada(serie),UI.portada(serie,"original")])
	if not imagenes:
		UI.texto(contenido,"Sin imágenes disponibles.")
		return
	var rejilla = UI.poner(contenido,GridContainer.new())
	rejilla.columns = 2
	for i in imagenes.size():
		var panel = UI.poner(rejilla,PanelContainer.new(),true)
		UI.foto(panel,imagenes[i][0],0,174)
		UI.boton(panel,"",visor.bind(i),"Plano").accessibility_name = "Abrir imagen %d" % (i+1)
	if imagenes.size() == 1:
		visor(0)

func visor(i):
	indice = posmod(i,imagenes.size())
	var app = get_tree().current_scene
	app.cerrar()
	puntos.clear()
	zoom = 1.0
	var fondo = UI.poner(app,ColorRect.new())
	app.modal = fondo
	fondo.color = UI.fondo
	fondo.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var columna = UI.caja(fondo)
	columna.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var cab = UI.fila(columna)
	UI.texto(cab,"%d / %d" % [indice+1,imagenes.size()],17,true)
	UI.boton(cab,"",app.cerrar,"Plano","cerrar")
	lienzo = UI.poner(columna,Control.new())
	lienzo.size_flags_vertical = SIZE_EXPAND_FILL
	lienzo.clip_contents = true
	foto = UI.foto(lienzo,imagenes[indice][1],0,0)
	lienzo.resized.connect(ajustar)
	var estado = UI.texto(columna,"Cargando imagen…",14,true)
	var reintentar = UI.boton(columna,"Reintentar",visor.bind(indice))
	reintentar.hide()
	foto.connect("carga_terminada",func():
		estado.visible = foto.get_meta("fallo")
		estado.text = "No se pudo cargar la imagen."
		reintentar.visible = estado.visible
	)
	var barra = UI.fila(columna)
	if imagenes.size() > 1:
		UI.boton(barra,"",visor.bind(indice-1),"","atras")
	UI.boton(barra,"−",ampliar.bind(-0.5))
	UI.boton(barra,"1×",ampliar.bind(-5.0)).size_flags_horizontal = SIZE_EXPAND_FILL
	UI.boton(barra,"+",ampliar.bind(0.5))
	if imagenes.size() > 1:
		UI.boton(barra,"",visor.bind(indice+1),"","siguiente")
	app.gesto = tocar

func ajustar():
	foto.size = lienzo.size * zoom
	foto.position = (lienzo.size - foto.size) / 2

func ampliar(paso):
	zoom = clampf(zoom + paso,1,4)
	ajustar()

func tocar(e):
	if e is InputEventScreenTouch:
		if e.pressed and lienzo.get_global_rect().has_point(e.position):
			inicio = e.position
			puntos[e.index] = e.position
		elif not e.pressed and puntos.has(e.index):
			puntos.erase(e.index)
			var delta = e.position - inicio
			if zoom == 1 and abs(delta.x) > max(65,abs(delta.y)) and imagenes.size()>1:
				visor(indice - int(sign(delta.x)))
	elif e is InputEventScreenDrag and puntos.has(e.index):
		if puntos.size() == 2:
			var otro = puntos.values()[1] if puntos.keys()[0] == e.index else puntos.values()[0]
			ampliar((otro.distance_to(e.position)-otro.distance_to(puntos[e.index]))/120.0)
		elif zoom > 1:
			mover(e.relative)
		puntos[e.index] = e.position
	elif e is InputEventMouseMotion and e.device != -1 and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		mover(e.relative)

func mover(delta):
	foto.position = (foto.position + delta).clamp(lienzo.size - foto.size,Vector2.ZERO)
