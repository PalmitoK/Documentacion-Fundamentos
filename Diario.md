# Diario de Proyecto - Máquina de Turing

# Integrantes: Julián Gallardo

## 01-09-2025 - Julián Gallardo
# Análisis teórico – Representación de números y operaciones

Investigué cómo representar números y operaciones en una Máquina de Turing.    

## Representación de números
- Alfabeto: {1, 0, □}
- Reglas de representación:
  - Un número n se representa con n veces el símbolo `1`.
  - Uso el símbolo `0` como separador de operandos.
  - El símbolo `□` representa blanco o celda vacía.

Ejemplos:
- 3 = `111`
- 5 = `11111`
- A=3, B=2 → `111011`

## Representación de operaciones
- **Suma (A+B):** junto los `1` de A y de B en una misma secuencia.  
  Ejemplo: `111011` → `11111` (3+2=5).  

- **Resta (A−B, con A≥B):** elimino un `1` de A por cada `1` de B.  
  Ejemplo: `1111011` → `11` (4−2=2).  

- **Multiplicación (A×B):** realizo la suma de A tantas veces como `1` tenga B.  
  Ejemplo: `111011` → `111111` (3×2=6).  

