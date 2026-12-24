# Arquitectura de Not Your Cat

Estado: **propuesta, pendiente del OK de Nicolás.** No se escribe código del juego hasta aprobarla.

## 1. La idea central

Tres capas y una sola dirección. Cada una conoce a la de su derecha solo por lo que recibe.

```mermaid
flowchart LR
    F[Fuente de intención<br/>dedo, teclado, prueba, red] -->|Intencion| A[Actor<br/>decide]
    A -->|pregunta| N[Núcleo<br/>reglas puras]
    A -->|señales| V[Vista<br/>modelo, sonido, cámara]
    A -->|Hecho| M[Mundo<br/>reparte hechos]
    M --> T[Travesuras, fama, vecinos]
```

- **Intención:** qué quiere hacer el gato en este instante. No dice de dónde salió.
- **Decisión:** el actor y el núcleo resuelven qué pasa.
- **Vista:** muestra lo que pasó. Si se borra, el juego sigue funcionando (sin verse).

Por eso el online no obliga a rehacer nada: un jugador remoto es **otra fuente de intención**.

## 2. Carpetas

```
juego/
  nucleo/       reglas puras, sin nodos. Se prueban sin abrir una escena
  entrada/      fuentes de intención
  actores/      gato/ y vecinos/: lo que existe y decide en el mundo
  vista/        modelos, animación, cámara, sonido
  mundo/        composición de la escena, objetos, travesuras
  interfaz/     controles táctiles, menús, avisos
  sistema/      catálogo de datos, calidad gráfica, guardado
  datos/        JSON: gatos, movimiento, vecinos, travesuras, textos
  pruebas/      una prueba por clase del núcleo y una por escena
  herramientas/ visor del gato y utilidades. No va en el juego final
```

### Quién puede usar a quién

| Carpeta | Puede usar | Nunca usa |
|---|---|---|
| `nucleo` | nada más | nodos, escenas, archivos, reloj, azar sin semilla |
| `entrada` | `nucleo` | `actores`, `vista` |
| `actores` | `nucleo`, `entrada` | `vista`, `interfaz` |
| `vista` | `nucleo` (solo leer) | decidir algo |
| `interfaz` | `entrada`, `nucleo` | `actores` directo |
| `sistema` | `nucleo` | todo lo demás |
| `mundo` | todos: es el único que conecta piezas | tener reglas propias |

## 3. Clases

Solo se crean cuando su etapa las necesita.

### Etapa 1: moverse

| Clase | Carpeta | Base | Única responsabilidad |
|---|---|---|---|
| `Intencion` | nucleo | RefCounted | Datos de un instante: dirección, correr, saltar, acción |
| `AjustesMovimiento` | nucleo | RefCounted | Velocidades, salto y gravedad, ya validados |
| `CalculoMovimiento` | nucleo | funciones estáticas | Dada una velocidad y una intención, devuelve la siguiente |
| `Estado` | nucleo | RefCounted | Contrato: `entrar`, `actualizar`, `salir` |
| `MaquinaEstados` | nucleo | RefCounted | Pasa de un estado a otro. La usan gato y vecinos |
| `FuenteIntencion` | entrada | Node | Contrato: `leer() -> Intencion` |
| `FuenteTactil` | entrada | FuenteIntencion | Convierte joystick y botones en intención |
| `FuenteTeclado` | entrada | FuenteIntencion | Lo mismo desde la PC |
| `FuenteGuion` | entrada | FuenteIntencion | Repite una secuencia escrita. Sirve para las pruebas |
| `Gato` | actores/gato | CharacterBody3D | Junta fuente, máquina y física. Avisa con señales |
| `SensorTrepar` | actores/gato | Node3D | Dice si hay un borde al que subirse, y dónde |
| `EstadoSuelo`, `EstadoAire`, `EstadoTrepar`, `EstadoGesto` | actores/gato | Estado | Una forma de moverse cada uno |
| `VistaGato` | vista | Node3D | Modelo y pelaje. Es el `GatoVisual` actual, más chico |
| `AnimadorGato` | vista | Node | Traduce estado y velocidad a animación |
| `CamaraSeguimiento` | vista | Node3D | Sigue, gira y no atraviesa paredes |
| `ControlesTactiles` | interfaz | CanvasLayer | Dibuja joystick y botones, y avisa qué se tocó |
| `MedidorRendimiento` | interfaz | CanvasLayer | Cuadros por segundo, para probar en el celular |
| `Catalogo` | sistema | Node (global) | Carga y valida los JSON. Entrega objetos con tipo |
| `CalidadGrafica` | sistema | Node (global) | Elige y aplica baja, media o alta |
| `Mundo` | mundo | Node3D | Crea las piezas y las conecta. No tiene reglas |

Godot 4.8 ya trae `VirtualJoystick`, `SpringArm3D` (cámara que no atraviesa paredes) y
`NavigationAgent3D`: se usan, no se reescriben.

### Etapa 2: molestar

| Clase | Carpeta | Única responsabilidad |
|---|---|---|
| `Hecho` | nucleo | Algo que ya pasó: qué, quién, a qué, dónde y cuándo |
| `BusHechos` | mundo | Recibe hechos y los reparte. Uno por mundo, no global |
| `Animo` | nucleo | Paciencia, cariño y cansancio de un vecino. Solo cuentas |
| `ReglaTravesura` | nucleo | Dice si una lista de hechos completa una travesura |
| `RegistroTravesuras` | nucleo | Cuáles se hicieron y cuántas veces |
| `Vecino` | actores/vecinos | Junta sentidos, ánimo, máquina y navegación |
| `SentidosVecino` | actores/vecinos | Qué ve y qué oye |
| `Rutina` | actores/vecinos | Qué hace a cada hora, leído de datos |
| `VecinoTranquilo`, `Curioso`, `Enojado`, `Persiguiendo`, `Cansado`, `Encarinado` | actores/vecinos | Un estado cada uno |
| `Volcable`, `Agarrable`, `Rasgable` | mundo/objetos | Componentes que se agregan a cualquier objeto |
| `Escondite`, `Guarida` | mundo/objetos | Zonas con un efecto |
| `VistaVecino`, `SonidosActor` | vista | Mostrar y hacer sonar |

El pescador, la posadera y el monje **no son tres clases**: son un `Vecino` con tres archivos
de datos. Las diez travesuras son `ReglaTravesura` con diez entradas en `travesuras.json`.

### Etapa 3: el pueblo

| Clase | Carpeta | Única responsabilidad |
|---|---|---|
| `Fama` | nucleo | Puntos por zona y qué desbloquean |
| `Progreso` | nucleo | Todo lo que hay que recordar de una partida |
| `Guardado` | sistema | Escribe y lee `Progreso`, con número de versión |
| `Historia` | nucleo | Qué sueño toca según el progreso |
| `EscenaSueno` | mundo | Reproduce un sueño |
| `Accesorio` | vista | Cuelga un objeto del esqueleto |
| `Album`, `MenuGuarida` | interfaz | Pantallas |

### Etapa 4: dos gatos

| Clase | Carpeta | Única responsabilidad |
|---|---|---|
| `Sesion` | sistema | Crear partida, unirse y salir |
| `FuenteRed` | entrada | Intención que llega de otro celular |
| `Replicador` | mundo | Envía posiciones y hechos a los demás |

Un solo celular decide (el que creó la partida). Los otros piden y muestran.

## 4. Reglas

1. **Una clase, un archivo, una responsabilidad.** Si describirla necesita una "y", se parte.
2. **Límites:** 200 líneas por archivo, 30 por función, 4 parámetros, 3 niveles de sangría.
3. **Todo con tipo.** Un dato sin tipo no compila.
4. **Señales hacia arriba, llamadas hacia abajo.** Nadie busca a su padre ni usa `get_node("../..")`.
5. **Componer antes que heredar.** Herencia de un nivel, y solo para cumplir un contrato.
6. **Dos globales y ninguno más:** `Catalogo` y `CalidadGrafica`. No guardan estado de partida.
7. **Sin números mágicos.** Lo que se ajusta jugando vive en `datos/`.
8. **Sin textos sueltos como claves.** Se usan enums o constantes con nombre.
9. **Lo privado empieza con `_`** y nadie de afuera lo toca, tampoco las pruebas.
10. **Regla de tres.** Se copia una vez; a la tercera se extrae. No se abstrae por las dudas.
11. **Azar con semilla** y movimiento en el paso fijo de física: mismo pedido, mismo resultado.
12. **Los errores de datos se ven al arrancar**, con archivo y campo, no a mitad de la partida.
13. **Nombres en español, sin tildes ni eñes en el código.** Los comentarios explican por qué, no qué.
14. **Optimizar después de medir**, siempre en el A32.

## 5. Cómo se trabaja

1. Cada tarea del plan va en su rama y termina en un pedido de cambios (PR).
2. GitHub revisa solo, y si algo falla no se une a `main`:
   - formato y estilo (`gdformat`, `gdlint`);
   - tipos obligatorios;
   - dependencias entre carpetas, según la tabla de la sección 2;
   - pruebas del núcleo y de las escenas.
3. Al unirse a `main`, GitHub arma el APK.
4. Vos lo probás en el celular. Lo que no se siente bien vuelve como ajuste de datos.

**Una tarea está terminada cuando** cumple las reglas, tiene prueba, corre en el APK y el
plan quedó marcado.

## 6. Qué hay que ordenar de lo que ya existe

| Hoy | Problema | Cambio |
|---|---|---|
| `GatoVisual` lee `gatos.json` | La vista carga datos | Pasa a `Catalogo`, que entrega un `Pelaje` con tipo |
| `GatoVisual` vuelve solo a "quieto" | La vista decide | Lo decide `AnimadorGato` según el estado |
| `animador` es público y la prueba lo mueve | Se rompe la regla 9 | La vista ofrece funciones para eso |
| La prueba toca `visor._eje` | Lo mismo | El visor ofrece `mirar_desde()` |
| `visor_gato` está en `escenas/` | Es una herramienta | Pasa a `herramientas/` |
| 3 líneas largas y formato distinto | No pasa `gdlint` ni `gdformat` | Se corrige en el primer paso |

## 7. Orden de construcción de la etapa 1

1. Revisión automática y orden de lo existente (sección 6).
2. APK con el visor actual. **Lo probás en el A32 y el A34.**
3. Núcleo del movimiento con sus pruebas: `Intencion`, `AjustesMovimiento`, `CalculoMovimiento`,
   `Estado`, `MaquinaEstados`.
4. `Gato` caminando y saltando en la plaza, manejado por `FuenteGuion` y `FuenteTeclado`.
5. `CamaraSeguimiento`, `ControlesTactiles` y `FuenteTactil`. **Segundo APK.**
6. `SensorTrepar`, `EstadoTrepar` y las animaciones de trepar, caer y aterrizar. **Tercer APK.**
7. `CalidadGrafica` y ajuste fino con lo que midas.
