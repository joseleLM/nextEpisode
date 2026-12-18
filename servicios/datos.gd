extends Node

const RUTA = "user://preferencias.json"
var historial: Array = []
var tema := 0

func _ready():
	if FileAccess.file_exists(RUTA):
		var datos = JSON.parse_string(FileAccess.get_file_as_string(RUTA))
		if datos is Dictionary:
			if datos.get("historial") is Array:
				for termino in datos.historial.slice(0, 10):
					if termino is String:
						historial.append(termino)
			if str(datos.get("tema")) in ["0","1","2","0.0","1.0","2.0"]:
				tema = int(datos.tema)

func registrar(texto: String):
	for anterior in historial.duplicate():
		if anterior.to_lower() == texto.to_lower():
			historial.erase(anterior)
	historial.push_front(texto)
	historial = historial.slice(0, 10)
	guardar()

func guardar():
	var archivo := FileAccess.open(RUTA, FileAccess.WRITE)
	if archivo:
		archivo.store_string(JSON.stringify({"tema": tema, "historial": historial}))
	else:
		push_warning("No se pudieron guardar las preferencias")

const TRADUCCION = {
	"Running": "En emisión",
	"Ended": "Finalizada",
	"To Be Determined": "Por confirmar",
	"In Development": "En desarrollo",
	"English": "Inglés",
	"Spanish": "Español",
	"German": "Alemán",
	"Japanese": "Japonés",
	"French": "Francés",
	"Science-Fiction": "Ciencia ficción",
	"Comedy": "Comedia",
	"Adventure": "Aventura",
	"Action": "Acción",
	"Horror": "Terror",
	"Mystery": "Misterio",
	"Fantasy": "Fantasía",
	"Crime": "Crimen",
	"History": "Historia",
	"Supernatural": "Sobrenatural",
	"Family": "Familiar",
	"Music": "Música",
	"Children": "Infantil",
	"Sports": "Deportes",
	"Legal": "Judicial",
	"War": "Guerra",
	"Medical": "Medicina",
	"Korean": "Coreano",
	"Italian": "Italiano",
	"Portuguese": "Portugués",
	"Chinese": "Chino",
	"Russian": "Ruso",
	"Dutch": "Neerlandés",
	"Swedish": "Sueco"
}
