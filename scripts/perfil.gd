extends ScrollContainer

func _ready():
	var c = $Contenido
	UI.texto(c,"Perfil",25)
	UI.texto(UI.tarjeta(c),"Perfil local",18)
	UI.texto(c,"Apariencia",20)
	var grupo = UI.tarjeta(c)
	for i in 3:
		UI.boton(grupo,["Sistema","Claro","Oscuro"][i],cambiar.bind(i))
	resaltar(grupo)
	UI.texto(c,"Estadísticas",20)
	UI.texto(UI.tarjeta(c),"Cuando registres episodios, aquí verás tu actividad.")
	UI.texto(c,"NextEpisode   ·   0.1.0",14,true)

func resaltar(grupo):
	for b in grupo.get_children():
		b.theme_type_variation = "Activo" if b.get_index() == Datos.tema else "Plano"

func cambiar(i):
	Datos.tema = i
	Datos.guardar()
	get_tree().current_scene.aplicar_tema()
	resaltar($Contenido.get_child(3).get_child(0))
