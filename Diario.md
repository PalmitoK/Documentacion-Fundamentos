# Diario de Proyecto - Máquina de Turing

# Integrantes: Julián Gallardo y Antonio Tabilo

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

## Diseño del sistema 01-09-2025
Tengo 2 opciones las cuales son:

##Opción A: mover la cinta
El cabezal queda fijo en el centro.
La cinta avanza o retrocede una celda a la vez.
Muy parecido a una máquina de escribir: el papel se mueve, el cabezal se queda.
Ventajas:
-Diseño más fiel al modelo teórico.
-El cabezal es fijo → menos piezas móviles en él.
-Desventajas:
Donde necesito un sistema tipo banda transportadora (correa, rodillos), que puede ser más difícil de alinear.
Al escribir (colocar fichas), la cinta debe quedar bien estable.

##Opción B: mover el cabezal
La cinta es estática (como una regla con casillas pintadas o fichas fijas).
El cabezal se desplaza sobre la cinta celda por celda.
Muy parecido al carro de una impresora.
Ventajas:
-Mecánicamente más fácil de construir con motores y guías lineales.
-La cinta puede ser cartulina o plástico con cuadros marcados (no necesita rodillos).
Desventajas:
-No es exactamente como el modelo teórico (pero es aceptado en proyectos físicos).

# Estas opciones se las preguntare al profesor para ver que me recomienda y ver si es que me acepta la opcion banda
# La cual creo que se ria la más facil para mi de crear#

**Para La cinta se decidira al momento de la respuesta del profesor 


## Actualizacion 02-09-2025

Se aplicaron nuevas ideas en base a al diseño de la maquina turing por las nuevas condiciones:
- Que sume  y reste
- Que su numero maximo sea 18
- Que el arduino no puede pensar ni indentificar operaciones

Se crea nueva idea en base a lo entregado pero sigue en proceso de confirmacion para ver si es valido
**Se le comentara al profesor para ver como proseguir 

# 05-09-2025
Se realizo una reunion con el profesor donde se charlon las ideas del taller y se volvio a cambiar la idea
del diseño. Ahora utilizara un sensor de color, la cinta utilizara leds para los identificadores

- Se actualizara el analicis teorico 
- Se replantea el Diseño

# 08-09-2025 - Antonio Tabilo
Se realizo la tabla de transicion que se usara en la maquina, la cual tiene lo siguientes elementos

Símbolos
- 1 → marca un “1” en el número unario.
- 0 → separador entre A y B.
- B → blanco (cinta vacía).

Estados
- q0 → estado inicial.
- q1 → recorrer bloque A.
- q2 → detectar separador (0).
- q3 → recorrer bloque B.  
- q4 → borrar 1 de B y volver a A.
- q5 → añadir 1 a A según contador.
- qH → halt (fin).

Flujo para A + B

1. q0 → empieza a leer A.
2. q1 → recorre todos los 1 de A hasta encontrar el separador 0.
3. q2 → comienza a procesar B. Por cada 1 de B, lo borra (B) y pasa a q4. Si B está
vacío (B), termina (qH).
4. q4 → retrocede hasta el final de A.
5. q5 → añade un 1 a A (dosificación) y vuelve a q2 para procesar el siguiente 1 de B.
6. Repite hasta que B esté vacío

Flujo para A - B

1. q0 → empieza a leer A.
2. q1 → recorre todos los 1 de A hasta el separador 0.
3. q2 → procesa B. Por cada 1 de B, lo borra y va a q3 para borrar un 1
correspondiente en A.
4. q3 → retrocede sobre A para borrar el último 1 disponible (último de A antes del
separador).
5. q4 → vuelve a B para procesar el siguiente 1 de B.
6. Cuando B está vacío (B), la máquina se detiene en qH.
