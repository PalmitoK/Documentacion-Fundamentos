extends Node

var tabla_suma = {}
var tabla_resta = {}

func _ready():
	_configurar_tablas()

func _configurar_tablas():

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

	tabla_resta = {
		TuringDefs.State.Q0: {
			TuringDefs.ColorCode.ROJO:  { "next": TuringDefs.State.Q1, "write": TuringDefs.ColorCode.ROJO, "move": TuringDefs.Move.DERECHA },
			TuringDefs.ColorCode.VERDE: { "next": TuringDefs.State.Q2, "write": TuringDefs.ColorCode.VERDE, "move": TuringDefs.Move.DERECHA },
		},
		TuringDefs.State.Q1: { 
			TuringDefs.ColorCode.ROJO:  { "next": TuringDefs.State.Q1, "write": TuringDefs.ColorCode.ROJO, "move": TuringDefs.Move.DERECHA },
			TuringDefs.ColorCode.VERDE: { "next": TuringDefs.State.Q2, "write": TuringDefs.ColorCode.VERDE, "move": TuringDefs.Move.DERECHA }, # Pasa el separador y entra a B
		},
		TuringDefs.State.Q2: { 
			TuringDefs.ColorCode.ROJO:   { "next": TuringDefs.State.Q3, "write": TuringDefs.ColorCode.VERDE, "move": TuringDefs.Move.IZQUIERDA },
			TuringDefs.ColorCode.BLANCO: { "next": TuringDefs.State.QH, "write": TuringDefs.ColorCode.BLANCO, "move": TuringDefs.Move.IZQUIERDA }, 
		},
		TuringDefs.State.Q3: { 
			TuringDefs.ColorCode.VERDE:  { "next": TuringDefs.State.Q3, "write": TuringDefs.ColorCode.BLANCO, "move": TuringDefs.Move.IZQUIERDA },
			TuringDefs.ColorCode.BLANCO: { "next": TuringDefs.State.Q3, "write": TuringDefs.ColorCode.BLANCO, "move": TuringDefs.Move.IZQUIERDA },
			TuringDefs.ColorCode.ROJO:   { "next": TuringDefs.State.Q4, "write": TuringDefs.ColorCode.BLANCO, "move": TuringDefs.Move.DERECHA },
		},
		TuringDefs.State.Q4: { 
			TuringDefs.ColorCode.BLANCO: { "next": TuringDefs.State.Q4, "write": TuringDefs.ColorCode.BLANCO, "move": TuringDefs.Move.DERECHA },
			TuringDefs.ColorCode.VERDE:  { "next": TuringDefs.State.Q2, "write": TuringDefs.ColorCode.VERDE, "move": TuringDefs.Move.DERECHA },
		}
	}

func obtener_transicion(estado_actual, color_leido, es_suma: bool):
	var tabla = tabla_suma if es_suma else tabla_resta
	
	if tabla.has(estado_actual) and tabla[estado_actual].has(color_leido):
		return tabla[estado_actual][color_leido]
	return null
