extends ScrollContainer

func _ready():
	var c = $Contenido
	UI.texto(c,"Mi lista",25)
	var p = UI.tarjeta(c)
	UI.texto(p,"Tu biblioteca está vacía",19)
	UI.texto(p,"Aquí podrás organizar tus series pendientes, en seguimiento, completadas y abandonadas.")
	UI.boton(p,"Explorar series",func(): get_tree().current_scene.ir(1),"Accion","busqueda")
	UI.texto(c,"Mis listas",20)
	UI.texto(UI.tarjeta(c),"Aún no has creado ninguna colección.")
	UI.texto(c,"Listas seguidas",20)
	UI.texto(UI.tarjeta(c),"Todavía no sigues ninguna lista.")
