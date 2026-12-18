extends Node

var base := "https://api.tvmaze.com"
const CACHE = "user://imagenes/"
var pendientes := {}
var cola := []
var activas := 0

func _ready():
	DirAccess.make_dir_recursive_absolute(CACHE)

func obtener(url: String, limite: int):
	var http := HTTPRequest.new()
	add_child(http)
	http.timeout = 18
	http.body_size_limit = limite
	if http.request(url) != OK:
		http.queue_free()
		return null
	var respuesta = await http.request_completed
	http.queue_free()
	if respuesta[0] != HTTPRequest.RESULT_SUCCESS or respuesta[1] != 200:
		return null
	return respuesta[3]

func consultar(ruta: String):
	var bytes = await obtener(base + ruta, 12000000)
	if bytes == null:
		return null
	return JSON.parse_string(bytes.get_string_from_utf8())

func buscar(texto: String):
	var filas = await consultar("/search/shows?q=" + texto.uri_encode())
	if not filas is Array:
		return null
	var series = []
	for fila in filas:
		if fila is Dictionary and fila.get("show") is Dictionary and fila.show.has("id"):
			series.append(fila.show)
	return series

func ficha(id: int):
	return await consultar("/shows/%d?embed[]=cast&embed[]=episodes&embed[]=seasons&embed[]=images" % id)

# Cada URL comparte petición entre todas las miniaturas que la necesitan.
func imagen(url: String, destino: TextureRect):
	if url.is_empty():
		return
	if pendientes.has(url):
		pendientes[url].append(weakref(destino))
		return
	pendientes[url] = [weakref(destino)]
	cola.append(url)
	_procesar.call_deferred()

func _procesar():
	while activas < 4 and not cola.is_empty():
		var url = cola.pop_front()
		if pendientes[url].any(func(r): return is_instance_valid(r.get_ref())):
			activas += 1
			_descargar(url)
		else:
			pendientes.erase(url)

func _descargar(url: String):
	var ruta = CACHE + url.sha256_text()
	var foto = Image.new()
	if not FileAccess.file_exists(ruta) or foto.load_png_from_buffer(FileAccess.get_file_as_bytes(ruta)) != OK:
		var bytes = await obtener(url, 16000000)
		if bytes != null:
			if bytes.slice(0, 2).hex_encode() == "ffd8":
				foto.load_jpg_from_buffer(bytes)
			elif bytes.slice(0, 4).get_string_from_ascii() == "RIFF":
				foto.load_webp_from_buffer(bytes)
			else:
				foto.load_png_from_buffer(bytes)
			if not foto.is_empty():
				if foto.get_width() > 1600:
					foto.resize(1600, int(1600.0 * foto.get_height() / foto.get_width()))
				foto.save_png(ruta)
	var textura = null if foto.is_empty() else ImageTexture.create_from_image(foto)
	for referencia in pendientes[url]:
		var destino = referencia.get_ref()
		if is_instance_valid(destino):
			if textura:
				destino.texture = textura
			destino.set_meta("fallo", textura == null)
			destino.emit_signal("carga_terminada")
	pendientes.erase(url)
	activas -= 1
	_procesar.call_deferred()
