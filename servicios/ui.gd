extends Node

var CUERPO = load("res://recursos/Inter_400Regular.ttf")
var TITULO = load("res://recursos/Poppins-SemiBold.ttf")
var MARCA = load("res://recursos/Poppins_700Bold.ttf")
var fondo: Color
var papel: Color
var tinta: Color
var acento: Color
var suave: Color
var tema: Theme

func estilo(color: Color, radio := 16, margen := 12):
	var caja := StyleBoxFlat.new()
	caja.bg_color = color
	caja.set_corner_radius_all(radio)
	caja.set_content_margin_all(margen)
	return caja

func configurar():
	var oscuro = Datos.tema == 2 or (Datos.tema == 0 and DisplayServer.is_dark_mode())
	fondo = Color("17152f" if oscuro else "f1eeff")
	papel = Color("282544" if oscuro else "ffffff")
	tinta = Color("f4f2ff" if oscuro else "17203e")
	acento = Color("b4acff" if oscuro else "344fc5")
	suave = Color("423e72" if oscuro else "e4e6ff")
	tema = Theme.new()
	tema.default_font = CUERPO
	tema.default_font_size = 16
	tema.set_type_variation("Accion", "Button")
	tema.set_type_variation("Plano", "Button")
	tema.set_type_variation("Activo", "Button")
	tema.set_type_variation("Barra", "PanelContainer")
	tema.set_stylebox("panel","Barra", estilo(papel, 34, 6))
	tema.set_stylebox("panel","PanelContainer", estilo(papel, 19, 14))
	tema.set_color("font_color","Label",tinta)
	tema.set_type_variation("Marca","Label")
	tema.set_color("font_color","Marca",acento)
	for tipo in ["Button","Accion","Plano","Activo","LineEdit"]:
		var color = papel
		var letra = tinta
		if tipo == "Accion":
			color = acento
			letra = fondo
		elif tipo == "Plano":
			color = Color.TRANSPARENT
		elif tipo == "Activo":
			color = suave
			letra = acento
		for estado in ["normal","hover","pressed","hover_pressed","read_only"]:
			var tono = color if estado in ["normal","read_only"] else color.lerp(acento,0.12)
			tema.set_stylebox(estado,tipo,estilo(tono,16,6 if tipo == "Plano" else 10))
			var sufijo = "" if estado == "normal" else "_" + estado
			tema.set_color("font"+sufijo+"_color",tipo,letra)
			tema.set_color("icon"+sufijo+"_color",tipo,letra)
		tema.set_color("icon_normal_color",tipo,letra)
		tema.set_color("font_focus_color",tipo,letra)
		tema.set_color("icon_focus_color",tipo,letra)
		var foco = estilo(Color.TRANSPARENT)
		foco.border_color = acento
		foco.set_border_width_all(2)
		tema.set_stylebox("focus",tipo,foco)
	tema.set_color("font_placeholder_color","LineEdit",tinta.lerp(papel,0.35))
	tema.set_color("clear_button_color","LineEdit",tinta)
	tema.set_color("caret_color","LineEdit",acento)
	for tipo in ["VBoxContainer","HBoxContainer"]:
		tema.set_constant("separation",tipo,10)

func vaciar(padre):
	for hijo in padre.get_children():
		padre.remove_child(hijo)
		hijo.queue_free()

func poner(padre, nodo, expandir := false):
	padre.add_child(nodo)
	if expandir:
		nodo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return nodo

func fila(padre):
	return poner(padre,HBoxContainer.new())

func caja(padre):
	return poner(padre,VBoxContainer.new(),true)

func tarjeta(padre):
	return caja(poner(padre,PanelContainer.new()))

func texto(padre, valor, tam := 16, centrado := false):
	var l = poner(padre,Label.new(),true)
	l.text = str(valor)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",tam)
	if tam >= 17:
		l.add_theme_font_override("font",TITULO)
	if centrado:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func boton(padre, titulo, accion: Callable, tipo := "", icono := ""):
	var b = poner(padre,Button.new())
	b.text = titulo
	b.theme_type_variation = tipo
	b.custom_minimum_size = Vector2(48,48)
	b.focus_mode = Control.FOCUS_ACCESSIBILITY
	if icono:
		b.icon = load("res://recursos/"+icono+".svg")
		if not titulo:
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.accessibility_name = icono.capitalize()
	b.pressed.connect(accion)
	return b

func foto(padre, url, ancho, alto):
	var imagen = poner(padre,TextureRect.new())
	imagen.add_user_signal("carga_terminada")
	imagen.custom_minimum_size = Vector2(ancho,alto)
	imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	imagen.texture = load("res://icon.svg")
	if url:
		Red.imagen(url, imagen)
	return imagen

func portada(serie, tipo := "medium"):
	var imagen = serie.get("image")
	if imagen is Dictionary:
		return imagen.get(tipo) if imagen.get(tipo) else imagen.get("original","")
	return ""

func limpiar(html):
	if not html:
		return "Sin sinopsis disponible."
	var expresion = RegEx.new()
	expresion.compile("<[^>]+>")
	return expresion.sub(str(html).replace("</p>","\n").replace("<br>","\n"),"",true).strip_edges().replace("&amp;","&").replace("&quot;","\"").replace("&#39;","'").replace("&nbsp;"," ")

func fallo(padre, accion):
	texto(padre,"No se pudo conectar con TVmaze. Comprueba tu conexión e inténtalo de nuevo.",16,true)
	boton(padre,"Reintentar",accion,"Accion")

func fecha(iso):
	if not iso:
		return "Por anunciar"
	var partes = iso.split("-")
	if partes.size() == 3:
		return partes[2]+"/"+partes[1]+"/"+partes[0]
	return iso
