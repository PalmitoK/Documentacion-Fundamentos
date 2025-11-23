extends Node

var tabla_suma = {}
var tabla_resta = {}

func _ready():
	_configurar_tablas()

func _configurar_tablas():
	# --- TABLA SUMA (A + B) ---
	# (Esta funciona bien, la dejamos igual)
	tabla_suma = {
		TuringDefs.State.Q0: {
			TuringDefs.ColorCode.ROJO:  { "next": TuringDefs.State.Q1, "write": TuringDefs.ColorCode.ROJO, "move": TuringDefs.Move.DERECHA },
			TuringDefs.ColorCode.AZUL:  { "next": TuringDefs.State.Q2, "write": TuringDefs.ColorCode.AZUL, "move": TuringDefs.Move.DERECHA },
		},
		TuringDefs.State.Q1: {
			TuringDefs.ColorCode.ROJO:  { "next": TuringDefs.State.Q1, "write": TuringDefs.ColorCode.ROJO, "move": TuringDefs.Move.DERECHA },
			TuringDefs.ColorCode.AZUL:  { "next": TuringDefs.State.Q2, "write": TuringDefs.ColorCode.AZUL, "move": TuringDefs.Move.DERECHA },
		},
		TuringDefs.State.Q2: {
			TuringDefs.ColorCode.ROJO:   { "next": TuringDefs.State.Q3, "write": TuringDefs.ColorCode.BLANCO, "move": TuringDefs.Move.IZQUIERDA },
			TuringDefs.ColorCode.BLANCO: { "next": TuringDefs.State.QH, "write": TuringDefs.ColorCode.BLANCO, "move": TuringDefs.Move.QUIETO },
		},
		TuringDefs.State.Q3: {
			TuringDefs.ColorCode.ROJO:  { "next": TuringDefs.State.Q3, "write": TuringDefs.ColorCode.ROJO, "move": TuringDefs.Move.IZQUIERDA },
			TuringDefs.ColorCode.AZUL:  { "next": TuringDefs.State.Q4, "write": TuringDefs.ColorCode.ROJO, "move": TuringDefs.Move.DERECHA },
		},
		TuringDefs.State.Q4: {
			TuringDefs.ColorCode.BLANCO: { "next": TuringDefs.State.Q2, "write": TuringDefs.ColorCode.AZUL, "move": TuringDefs.Move.DERECHA },
			TuringDefs.ColorCode.ROJO:   { "next": TuringDefs.State.Q4, "write": TuringDefs.ColorCode.ROJO, "move": TuringDefs.Move.DERECHA },
			TuringDefs.ColorCode.AZUL:   { "next": TuringDefs.State.Q2, "write": TuringDefs.ColorCode.AZUL, "move": TuringDefs.Move.DERECHA },
		}
	}

	# --- TABLA RESTA CORREGIDA ---
	# Se arreglaron los estados Q3 y Q4 para saltar huecos y separadores
	tabla_resta = {
		TuringDefs.State.Q0: {
			TuringDefs.ColorCode.ROJO:  { "next": TuringDefs.State.Q1, "write": TuringDefs.ColorCode.ROJO, "move": TuringDefs.Move.DERECHA },
			TuringDefs.ColorCode.VERDE: { "next": TuringDefs.State.Q2, "write": TuringDefs.ColorCode.VERDE, "move": TuringDefs.Move.DERECHA },
		},
		TuringDefs.State.Q1: { # Busca el separador
			TuringDefs.ColorCode.ROJO:  { "next": TuringDefs.State.Q1, "write": TuringDefs.ColorCode.ROJO, "move": TuringDefs.Move.DERECHA },
			TuringDefs.ColorCode.VERDE: { "next": TuringDefs.State.Q2, "write": TuringDefs.ColorCode.VERDE, "move": TuringDefs.Move.DERECHA }, # Pasa el separador y entra a B
		},
		TuringDefs.State.Q2: { # Analiza el primer dígito de B (Justo a la derecha del Sep)
			# CASO 1: Encuentra un 1 en B -> Lo convierte en el NUEVO Separador Verde
			TuringDefs.ColorCode.ROJO:   { "next": TuringDefs.State.Q3, "write": TuringDefs.ColorCode.VERDE, "move": TuringDefs.Move.IZQUIERDA },
			# CASO 2: Encuentra Blanco -> Se acabó B -> FIN
			TuringDefs.ColorCode.BLANCO: { "next": TuringDefs.State.QH, "write": TuringDefs.ColorCode.BLANCO, "move": TuringDefs.Move.IZQUIERDA }, 
		},
		TuringDefs.State.Q3: { # Retrocede: Borra el viejo separador y busca A
			# 1. Estamos sobre el VIEJO Separador -> Lo borramos (escribimos B)
			TuringDefs.ColorCode.VERDE:  { "next": TuringDefs.State.Q3, "write": TuringDefs.ColorCode.BLANCO, "move": TuringDefs.Move.IZQUIERDA },
			# 2. Saltamos los huecos vacíos entre A y el separador
			TuringDefs.ColorCode.BLANCO: { "next": TuringDefs.State.Q3, "write": TuringDefs.ColorCode.BLANCO, "move": TuringDefs.Move.IZQUIERDA },
			# 3. Encontramos un 1 en A -> Lo borramos (restamos) y damos la vuelta
			TuringDefs.ColorCode.ROJO:   { "next": TuringDefs.State.Q4, "write": TuringDefs.ColorCode.BLANCO, "move": TuringDefs.Move.DERECHA },
		},
		TuringDefs.State.Q4: { # Vuelve hacia la derecha buscando el Nuevo Separador
			# Salta los huecos vacíos
			TuringDefs.ColorCode.BLANCO: { "next": TuringDefs.State.Q4, "write": TuringDefs.ColorCode.BLANCO, "move": TuringDefs.Move.DERECHA },
			# Encuentra el Nuevo Separador -> Lo cruza para repetir el ciclo en Q2
			TuringDefs.ColorCode.VERDE:  { "next": TuringDefs.State.Q2, "write": TuringDefs.ColorCode.VERDE, "move": TuringDefs.Move.DERECHA },
		}
	}

func obtener_transicion(estado_actual, color_leido, es_suma: bool):
	var tabla = tabla_suma if es_suma else tabla_resta
	
	if tabla.has(estado_actual) and tabla[estado_actual].has(color_leido):
		return tabla[estado_actual][color_leido]
	return null
