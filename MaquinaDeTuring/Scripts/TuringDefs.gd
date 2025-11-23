class_name TuringDefs

# Códigos de color según PDF "Entrega_1" y "Avance 2"
enum ColorCode {
	BLANCO = 0, # B (Apagado)
	ROJO = 1,   # 1 (Dato)
	AZUL = 2,   # 0 (Separador Suma)
	VERDE = 3   # 0 (Separador Resta)
}

# Estados de la máquina
enum State {
	Q0, Q1, Q2, Q3, Q4, QH
}

# Movimientos del cabezal
enum Move {
	QUIETO,
	DERECHA,
	IZQUIERDA
}
