extends ScrollContainer

func _ready():
	var c = $Contenido
	var marca = UI.fila(c)
	UI.foto(marca,"",48,48)
	var nombre = UI.fila(marca)
	nombre.add_theme_constant_override("separation",0)
	for parte in ["Next","Episode"]:
		var letra = UI.poner(nombre,Label.new())
		letra.text = parte
		letra.add_theme_font_size_override("font_size",26)
		letra.add_theme_font_override("font",UI.MARCA)
		if parte == "Episode":
			letra.theme_type_variation = "Marca"
	var hero = UI.tarjeta(c)
	UI.texto(hero,"¿Qué vas a ver hoy?",23)
	UI.texto(hero,"Descubre series y anime, consulta sus temporadas y encuentra tu próximo episodio.")
	UI.boton(hero,"Buscar series",func(): get_tree().current_scene.ir(1), "Accion","busqueda")
	UI.texto(c,"Continuar viendo",20)
	UI.texto(UI.tarjeta(c),"Aquí aparecerán las series que estés siguiendo.")
	UI.texto(c,"Próximos estrenos",20)
	UI.texto(UI.tarjeta(c),"Aún no tienes estrenos en tu calendario.")
	UI.boton(c,"Datos e imágenes de TVmaze",func(): OS.shell_open("https://www.tvmaze.com/"),"Plano")
