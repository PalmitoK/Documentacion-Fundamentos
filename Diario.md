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

# Máquina de Turing con LEDs

Se realizó la tabla de transición que se usará en la máquina, la cual tiene los siguientes elementos:

---

## A + B

### Símbolos
- **1** → marca un “1” (LED de color rojo)  
- **0** → separador entre A y B (LED de color azul)  
- **B** → celda vacía (LED apagado)  

### Estados
- **q0** → estado inicial  
- **q1** → recorre todos los 1 de A hasta separador 0  
- **q2** → procesa el bloque B  
- **q3** → retrocede sobre A hasta encontrar el separador y convierte 0 en 1  
- **q4** → escribe un nuevo separador 0 y vuelve a q2  
- **qH** → halt (fin)  

### Movimiento
- **D** → derecha  
- **I** → izquierda  
- **-** → ningún movimiento  

---

## A − B

### Símbolos
- **1** → marca un “1” (LED rojo)  
- **0** → separador entre A y B (LED verde)  
- **B** → celda vacía (LED apagado)  

### Estados
- **q0** → estado inicial  
- **q1** → recorre todos los 1 de A hasta separador 0  
- **q2** → procesa el bloque B  
- **q3** → retrocede sobre A hasta encontrar el separador y convierte 0 en 1  
- **q4** → escribe un nuevo separador 0 y vuelve a q2  
- **qH** → halt (fin)  

### Movimiento
- **D** → derecha  
- **I** → izquierda  
- **-** → ningún movimiento  

---

## Elementos físicos para la lógica en la cinta

En esta implementación de la Máquina de Turing, se reemplazan los elementos tradicionales de imanes o marcas físicas por **LEDs y un sensor óptico**, los cuales cumplen la función de representar y leer los símbolos de la cinta:

### LEDs en los huecos de la cinta
- Cada celda de la cinta contiene un LED que puede estar encendido o apagado, y su color representa el tipo de símbolo.  
- **LED rojo encendido** → representa el símbolo 1 (unidad)  
- **LED azul encendido** → representa el separador 0 en la operación de suma  
- **LED verde encendido** → representa el separador 0 en la operación de resta  
- **LED apagado** → representa una celda vacía B  

### Cabezal con sensor óptico
- Detecta si el LED de la celda actual está encendido o apagado  
- Reconoce el color del LED para distinguir los bloques A, B y el separador  
- Permite que la máquina aplique las reglas de transición correctamente según el estado y el símbolo leído  

---

## Flujo de operación

### Suma (A + B)
1. El cabezal recorre el bloque **A** hasta detectar el separador 0  
2. En el bloque **B**, por cada LED rojo encendido, se apaga el LED (B), el cabezal retrocede al bloque **A**, enciende un LED rojo adicional, y regresa al bloque **B**  
3. Si el bloque B está vacío (LED apagado), la máquina se detiene  
4. Resultado final: **A + B** en notación unaria, representada por los LEDs encendidos en el bloque A  

### Resta (A − B, con A ≥ B)
1. El cabezal recorre el bloque **A** hasta detectar el separador 0  
2. En el bloque **B**, por cada LED rojo encendido, el cabezal retrocede al bloque **A** y apaga un LED rojo (última unidad disponible), luego regresa al bloque **B**  
3. Si el bloque B está vacío (LED apagado), la máquina se detiene  
4. Resultado final: **A − B** en notación unaria, representada por los LEDs encendidos en el bloque A

# 22-11-2025 - Antonio Tabilo

**Desarrollo de logica del simulador virtual**
Se decidió crear una simulación interactiva en 3D utilizando el motor Godot para validar la lógica de las tablas de transición y visualizar el comportamiento físico antes de la construcción final.

**Implementación del entorno:**
* Se recreó la maqueta física digitalmente: una cinta fija de 18 cubos con un riel superior y un cabezal móvil.
* Se programaron los cubos (`Cubo.gd`) como cuerpos estáticos con detección de clics, permitiendo "pintar" los LEDs mediante una interfaz de usuario (UI).
* Se implementó una cámara híbrida (`CameraMov.gd`) que permite navegación libre para editar la cinta y un "Modo Seguimiento" que enfoca automáticamente el cabezal durante la ejecución.

**Ajustes en la Lógica (`LogicController.gd`):**
* Se transcribieron las tablas de verdad teóricas al código.
* **Corrección crítica en la Resta:** Se detectó que la lógica original fallaba al dejar espacios en blanco ("huecos") en el bloque A, lo que detenía la máquina prematuramente. Se corrigió implementando una estrategia de **"Separador Móvil"**: en lugar de borrar el número en B, el separador verde se desplaza, garantizando que no queden huecos intermedios.

**Control de Movimiento (`Main.gd`):**
* Se programó el desplazamiento del cabezal utilizando *Tweens* para simular el movimiento del motor paso a paso.
* Se aseguró que el movimiento siga estrictamente el orden físico de los cubos (de izquierda a derecha).
* Se añadió una rutina de limpieza final: al llegar al estado *Halt* ($q_H$), la máquina borra automáticamente el separador sobrante y ajusta la posición del cabezal para mostrar el resultado limpio.

## Estructura de Scripts 

### 1. TuringDefs.gd (Definiciones Globales)
Actúa como el diccionario del sistema. Centraliza los códigos para evitar errores y facilitar cambios futuros.
- **Enums:**
  - `ColorCode`: Define los símbolos de la cinta (BLANCO=0, ROJO=1, AZUL=+, VERDE=-).
  - `State`: Lista los estados de la máquina (Q0 a QH).
  - `Move`: Define direcciones (Derecha, Izquierda, Quieto).

### 2. Cubo.gd (Celda de Memoria)
Controla el comportamiento individual de cada celda de la cinta.
- **Visualización:** Cambia el color y la emisión de luz (brillo) según el valor lógico asignado.
- **Interacción:** Detecta la entrada del usuario (clics) para "escribir" datos manualmente antes de iniciar la simulación.

### 3. LogicController.gd (Motor Lógico)
Es el "cerebro" matemático. No maneja gráficos, solo datos.
- Contiene las **Tablas de Transición** para Suma y Resta (implementadas como diccionarios anidados).
- Función `obtener_transicion()`: Recibe el estado actual y el color leído, y devuelve la siguiente acción (Escribir, Mover, Próximo Estado).

### 4. Main.gd (Controlador Principal)
Orquesta la simulación conectando la lógica con la parte visual.
- **Validación (`analizar_entradas`):** Antes de correr, verifica que la operación sea válida (por ejemplo, impide restas donde B > A).
- **Ciclo de Ejecución:** Usa un sistema recursivo con animaciones (*Tweens*) para mover el cabezal suavemente, leer el cubo, consultar al `LogicController` y ejecutar la acción.
- **Limpieza:** Al llegar al estado de parada (QH), elimina los operadores (Azul/Verde) para dejar solo el resultado numérico limpio.

### 5. CameraMov.gd (Visualización)
Gestiona la perspectiva del usuario.
- **Modo Edición:** Permite volar libremente con WASD y mouse para configurar la cinta.
- **Modo Seguimiento:** Cuando inicia la simulación, la cámara se ancla al cabezal para seguir automáticamente el proceso de cálculo paso a paso.

## Diseño de Maquina Turing

# 1. Visión General
- La máquina implementa suma y resta en unaria usando una cinta de cubos con LEDs.
- El cabezal se desplaza por un riel superior y lee el color de cada celda con un sensor.
- La electrónica solo mueve el cabezal y cambia LEDs; el “cálculo” lo definen las tablas de transición físicas (suma/resta).

# 2. Arquitectura Física
- Cinta: fila de cubos (celdas) con un LED RGB por cubo.
- Cabezal: carro móvil con sensor de color.
- Movimiento: A travez de un motor que muve el cabezal hacia delante o atras en base al color del led que detecte el sensor.
- Control: Arduino UNO/Nano (5 V), para motor.
