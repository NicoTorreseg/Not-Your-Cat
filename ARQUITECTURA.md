# Arquitectura de Not Your Cat

Versión 2. Incluye las cinco correcciones de Nicolás del 24/12/2026 (sección 8).

## 1. La idea central

```mermaid
flowchart LR
    F[Fuente de intención<br/>dedo, teclado, guion, red] -->|Intencion| A[Actor<br/>decide]
    A -->|pregunta| N[Núcleo<br/>reglas puras]
    A -->|FotoActor| V[Vista<br/>modelo, sonido]
    A -->|FotoActor| R[Red y grabación]
    A -->|Hecho| Z[Zona<br/>vecinos, travesuras]
```

- **Intención:** qué se quiere hacer en este instante. No dice de dónde salió.
- **Decisión:** el actor y el núcleo resuelven qué pasa, 60 veces por segundo.
- **Foto:** cómo quedó el actor: posición, velocidad, rumbo, movimiento, acción y carga.
- **Hecho:** algo que ya pasó y le importa al mundo ("el balde cayó al agua").

La vista **solo recibe fotos**. No sabe si vienen del gato propio, de otro celular o de una
grabación, y por eso las tres cosas usan el mismo código.

## 2. Un gato hace tres cosas a la vez

Correr con un pescado en la boca y tirar un zarpazo no entra en una sola máquina de estados.

| Parte | Qué es | Valores |
|---|---|---|
| **Movimiento** | Máquina de estados | suelo, aire, trepar |
| **Acción** | Otra máquina, en paralelo | ninguna, zarpazo, lengua, maullido, dormir, pedir |
| **Carga** | Un lugar, no una máquina | vacía, o el objeto que lleva (etapa 2) |

Qué se puede combinar está en una sola tabla del núcleo, `ReglasAccion`. Ejemplos: trepando no
hay zarpazo; con algo en la boca no hay lengua; la lengua se corta si te movés.

**Sumar un gesto:** un valor en `Tipos.Accion` y su botón, un renglón en `ReglasAccion`, un bloque
en `datos/acciones.json` y su animación en `arte/gato/animaciones.py`. Si además existe la misma
animación terminada en `_sentado`, la vista la elige sola cuando el gato está sentado.

## 3. Carpetas y dependencias

```
juego/
  nucleo/       reglas y datos puros, sin nodos ni archivos
  contratos/    componentes que se tocan entre actores y objetos
  entrada/      fuentes de intención y grabación
  actores/      gato/ y vecinos/
  vista/        modelo, animación, cámara
  interfaz/     controles táctiles, menú, avisos
  sistema/      catálogo de datos, calidad gráfica, informes, guardado, red
  mundo/        zonas y objetos
  relato/       lleva la historia a la pantalla: conversaciones, sueños, ayudas
  partida/      lo único que conecta todo
  datos/        JSON
  pruebas/      pruebas automáticas y repetidor de informes
  herramientas/ visor del gato y revisor de arquitectura
```

| Carpeta | Puede usar |
|---|---|
| `nucleo` | nada |
| `contratos`, `entrada`, `vista`, `interfaz`, `sistema` | `nucleo` |
| `actores` | `nucleo`, `entrada`, `contratos` |
| `mundo` | `nucleo`, `contratos` |
| `relato` | todo menos `partida` |
| `partida` | todo |

`partida` es el único lugar con permiso total, así que tiene límite propio: **como máximo ocho
clases y ninguna regla del juego**. Lo de cada lugar vive en su `Zona`. Eran cinco hasta la 0.4.26:
con ese tope, `Partida` pasó seis versiones entre 195 y 200 líneas porque no había dónde separar.

`relato` se separó de `partida` cuando la historia empezó a crecer, y tiene el mismo tope de ocho.

Tres dudas que esta tabla resuelve:

- **¿Cómo agarra el gato un objeto si no conoce `mundo`?** Los dos conocen `contratos`. El gato
  busca un componente `Agarrable`, no un balde.
- **¿Cómo sabe la vista en qué estado está?** Los nombres (`Tipos.Movimiento`, `Tipos.Accion`)
  están en `nucleo` y llegan dentro de la foto.
- **¿Quién convierte "joystick arriba" en una dirección?** `FuenteJugador`, con una función del
  núcleo y el ángulo de cámara que le presta `partida`. La intención ya sale en dirección del
  mundo, así que otro celular no necesita conocer tu cámara.

## 4. Clases

### Etapa 1

| Carpeta | Clase | Única responsabilidad |
|---|---|---|
| nucleo | `Tipos` | Nombres de movimientos, acciones y calidades |
| nucleo | `Intencion` | Qué se quiere hacer en un instante |
| nucleo | `FotoActor` | Cómo está un actor. Se convierte a números y se mezcla con otra |
| nucleo | `LectorDatos` | Lee campos con tipo y junta los errores |
| nucleo | `AjustesMovimiento`, `DatosAccion`, `Pelaje`, `DatosVida`, `DatosCalidad` | Datos validados |
| nucleo | `CalculoMovimiento` | Cuentas de velocidad, salto y rumbo |
| nucleo | `MemoriaSalto` | Perdón al borde y salto anticipado |
| nucleo | `ReglasAccion` | Qué acción se puede en qué movimiento |
| nucleo | `Estado`, `MaquinaEstados` | Las usan movimiento, acción y, después, los vecinos |
| nucleo | `EstadisticaCuadros`, `ReglaCalidad` | Medir la fluidez y decidir la calidad |
| nucleo | `Grabacion` | Últimos 30 segundos de intenciones y fotos |
| entrada | `FuenteIntencion` | Contrato: `leer() -> Intencion` |
| entrada | `FuenteJugador` | Joystick, botones, teclado y mando: Godot los entrega como las mismas acciones |
| entrada | `FuenteGuion` | Intenciones escritas, para pruebas y repeticiones |
| actores | `Gato` | Junta fuente, máquinas y física |
| actores | `MovimientoSuelo`, `MovimientoAire`, `MovimientoTrepar` | Un movimiento cada uno |
| actores | `AccionNinguna`, `AccionGesto` | Los gestos se diferencian por datos, no por clase |
| actores | `SensorTrepar` | Si hay un borde al que subirse, y dónde |
| vista | `VistaGato`, `AnimadorGato`, `SombraGato`, `CamaraSeguimiento` | Modelo, animación, sombra y cámara |
| interfaz | `ControlesTactiles`, `BotonTactil`, `MenuPrueba` | Pantalla |
| sistema | `Catalogo`, `CalidadGrafica` | Los dos únicos globales |
| sistema | `Informe` | Arma y guarda el archivo de "Algo anda mal" |
| mundo | `Zona`, `Bloque` | Un lugar y sus piezas |
| partida | `Simulacion` | El juego sin pantalla: zona, gatos y orden de cada paso. La usan la partida, las pruebas, el repetidor y, después, el anfitrión |
| partida | `Partida` | Conecta la simulación con controles, vista, cámara y menú |

### Etapa 2

| Carpeta | Clase | Única responsabilidad |
|---|---|---|
| contratos | `Golpeable`, `Agarrable`, `Rincon` | Lo que una cosa permite que le hagan, o un lugar donde estar tiene efecto |
| contratos | `OrigenCuadros` | De dónde sale lo que se ve |
| nucleo | `Hecho`, `Cuadro`, `FotoObjeto` | Qué pasó, y todo lo que hay que mostrar de un paso |
| nucleo | `Paciencia`, `DatosVecino` | Cuánto aguanta un vecino y cómo es |
| nucleo | `DatosTravesura`, `RegistroTravesuras` | Qué hecho cumple cada travesura, y contarlos |
| actores/gato | `ManosGato`, `EntornoGato`, `MovimientoAtrapado` | Tocar cosas; saber en qué rincón está; que lo agarren |
| actores/vecinos | `Vecino` y seis `Animo...` | El mismo código para los tres vecinos |
| mundo | `BusHechos`, `Objeto`, `FijoGolpeable` | Uno por zona; lo que se cae y lo que no |
| vista | `Escenario`, `VistaVecino`, `SonidosPueblo`, `Parlantes`, `PosturaGato` | Poner un `Cuadro` en pantalla y hacerlo sonar |
| interfaz | `PantallaJuego`, `Album`, `Avisos`, `Estilo` | Lo que se dibuja encima |

### Etapa 3

| Carpeta | Clase | Única responsabilidad |
|---|---|---|
| nucleo | `Progreso`, `DatosSueno`, `DatosAccesorio` | Lo logrado, la historia y lo que se gana |
| sistema | `Cuaderno`, `Guardado` | Anotar lo logrado; leer y escribir el archivo |
| vista/sueno | `EscenaSueno`, `DecoradoSueno` | Los sueños, con las mismas vistas del juego |
| interfaz | `Portada`, `Vestidor`, `TextoSueno` | Pantallas |
| partida | `Inicio` | Portada, y armar la partida elegida |

### Etapa 4

| Carpeta | Clase | Única responsabilidad |
|---|---|---|
| nucleo | `Mensaje` | Qué se dicen los celulares. Revisa todo lo que llega |
| nucleo | `ColaCuadros`, `Prediccion` | Movimiento parejo de los demás; corregir el propio sin que se note |
| entrada | `FuenteRed` | Los controles de otro celular, en orden y sin repetir |
| sistema/red | `Transporte`, `TransporteWifi` | Cómo viajan los mensajes. Internet será otra clase con el mismo contrato |
| sistema/red | `BuscadorPartidas`, `CartelPartida`, `Encuentro` | Encontrarse y saludarse |
| partida | `Anfitrion`, `Invitado` | El que decide y el que muestra |
| sistema/red | `Busqueda` | Buscar una partida y entrar, hasta que la otra contesta |

### Separaciones del 25/12/2026

| Carpeta | Clase | Salió de | Única responsabilidad |
|---|---|---|---|
| partida | `Vestuario` | `Partida` | Quién tiene puesto qué, y contárselo a los demás |
| partida | `Siesta` | `Partida` | Dormir, soñar y despertar |
| actores/gato | `SueloGato` | `Gato` | Qué pisa y hacia dónde lo lleva |

### Cuerpos, boca y sonidos (0.4.26)

| Carpeta | Clase | Única responsabilidad |
|---|---|---|
| actores/vecinos | `CuerpoVecino` | Lo que ocupa una persona. `Vecino` le suma el ánimo; al invitado le alcanza con esto para chocar igual que el anfitrión |
| vista/gato | `ArbolGato` | Cómo se combinan postura, gesto y llevar algo. `AnimadorGato` decide qué se ve |
| vista/gato | `BocaGato` | Lo que va entre los dientes, pegado a la cabeza |
| vista/pueblo | `PasosGato` | Cada cuánto suena una pisada y contra qué |

- **Qué se choca con qué** está en `Tipos.Capa`. Las personas tienen la suya, `VECINOS`: el gato las
  choca, pero no las usa de piso ni trepa por ellas.
- **Resbalar:** solo pasa en suelos con `physics_material_override`, y su fricción es el agarre.
  Un suelo sin ese dato agarra siempre.
- **Sin huecos:** un `Adorno` o un `Repetidos` con `macizo` se choca con su contorno. Va en todo lo
  que por dentro es hueco pero no se puede entrar, como un barril.
- **Llevar en la boca:** cada `Objeto` trae su `agarre`, el lugar respecto de los dientes. La vista
  muestra una copia pegada a la cabeza y el original no se ve mientras tanto.
- **Sonido con versiones:** si existen `paso_madera_1`, `_2` y `_3`, `Parlantes` elige una. Sumar otra
  es sumar el archivo. El piso dice cómo suena con un grupo: `madera`, `blando`, o ninguno si es piedra.

## 5. Las nueve vidas

Una vida es **un bloque de datos** en `datos/vidas.json`, no código:

| Campo de `DatosVida` | Japón | Francia |
|---|---|---|
| `zona`, `ambiente` | `plaza`, el mar | `campina`, el campo |
| `pelaje`, `movimiento` | blanco y negro, `gato` | naranja, `gato_campo` (corre y salta más) |
| `vecinos` | pescador, posadera, monje | panadero, granjera, pintora y los dos mochileros |
| `travesuras`, `suenos` | diez y cinco | diez y cuatro |
| `persigue`, `robado`, `comienzo` | el pescador, un pescado | el panadero, un pan |
| `despierta_en` | `francia` | vacío: ahí irá París |

Al ver el último sueño de una vida se carga la que dice `despierta_en`. Cada vida guarda su propio
`Progreso`. Agregar la tercera es sumar su bloque, su escena en `mundo/zonas/`, sus vecinos y sus sueños.

### Zonas abiertas

Lo que necesita un lugar grande vive en `mundo/campo/` y sirve para cualquier zona:

| Clase | Única responsabilidad |
|---|---|
| `Terreno` | Suelo con lomas a partir de imágenes; dice la altura y el color de cada lugar |
| `Pradera` | Miles de matas según un mapa, repartidas en sectores; con menos calidad muestra menos |
| `Adorno`, `Repetidos` | Una cosa grande que se choca; la misma cosa muchas veces, dibujada de una sola vez |
| `Paisaje`, `Giratorio` | Lo que solo se mira; lo que da vueltas |

`Zona.vuelve_a_la_orilla` hace que el gato que cae al agua salga de un salto por donde entró. En un
lugar grande, mandarlo al inicio sería un castigo.

## 6. El online

### Cómo funciona

Uno de los celulares es el **anfitrión**: es el único que decide.

1. Cada invitado le manda su `Intencion`.
2. El anfitrión mueve a todos y manda una `FotoActor` por gato, unas 20 veces por segundo.
3. Los invitados muestran esas fotos, mezclando entre una y otra para que se vea fluido.
4. Tu propio gato se mueve al instante en tu pantalla y se corrige si el anfitrión dice otra
   cosa. Si no, cada toque se sentiría tarde.
5. Los hechos ("cayó el balde") viajan aparte y siempre llegan. Una foto perdida no importa: ya
   viene la siguiente.

### ¿Hace falta contratar un servidor?

| Momento | Cómo se conectan | Servidor | Costo |
|---|---|---|---|
| Hoy | Hasta cuatro celulares en el mismo wifi | No | 0 |
| Pruebas con amigos por internet | Un servicio que los presenta y, si hace falta, reenvía los datos | No propio | 0 con Epic Online Services |
| Partidas con desconocidos y ranking | Servidor propio que decide | Sí | Se evalúa si el juego funciona |

Por internet, dos celulares casi nunca pueden hablarse directo: el router los frena. Por eso
hace falta un intermediario. Candidatos: **Epic Online Services** con el complemento EOSG
(gratis, admite Android) o **noray** (código abierto, corre en un servidor chico propio).
Se elige en la etapa 4, probando los dos.

La contra del anfitrión: si se va, termina la partida, y podría hacer trampa. Para jugar entre
amigos alcanza; para un ranking, no.

### Qué dejamos listo desde ahora

- La vista funciona solo con fotos. Lo controla una prueba.
- Intención y foto se convierten a pocos bytes y vuelven iguales. Lo controla una prueba.
- Cada actor tiene un número propio y cada paso está numerado.
- `Simulacion` funciona sin pantalla: es lo que correría el anfitrión o un servidor.
- El azar lleva semilla y vive en la partida.
- `Transporte` es un contrato: wifi, Epic o noray se cambian sin tocar el juego.

Lo de internet no está hecho: necesita una cuenta de Epic o un servidor chico, y eso lo decide Nicolás.

## 7. Reglas

1. **Una clase, un archivo, una responsabilidad.**
2. **Límites:** 200 líneas por archivo (salvo pruebas), 30 por función, 4 parámetros. Desde las 180
   el revisor avisa: ahí se separa una responsabilidad, no se aprietan renglones.
3. **Todo con tipo.** Sin tipo, no compila.
4. **Señales hacia arriba, llamadas hacia abajo.** Nadie busca a su padre.
5. **Componer antes que heredar.** Un nivel, y solo para cumplir un contrato.
6. **Dos globales:** `Catalogo` y `CalidadGrafica`. No guardan estado de partida.
7. **Lo que se ajusta jugando vive en `datos/`.**
8. **Enums o constantes, no textos sueltos.**
9. **Lo privado empieza con `_`** y nadie de afuera lo toca, tampoco las pruebas.
10. **Regla de tres:** a la tercera repetición se extrae, no antes.
11. **Mismo pedido, mismo resultado:** paso fijo y azar con semilla.
12. **Los errores de datos se ven al arrancar,** con archivo y campo.
13. **Nombres en español, sin tildes ni eñes en el código.** Los comentarios explican por qué.
14. **Optimizar después de medir,** siempre en el A32.

Las reglas 1 a 4, 9 y las dependencias las controla `herramientas/revisar_arquitectura.py`.

## 8. Correcciones de la versión 2

| Problema detectado | Solución |
|---|---|
| Un jugador remoto no es solo otra fuente de intención | `FotoActor`; la vista trabaja solo con fotos |
| Ninguna clase representaba una vida | `DatosVida` |
| Los gestos no pueden ser un movimiento más | Dos máquinas y un lugar para la carga |
| La tabla de carpetas se contradecía | `contratos/`, nombres en `Tipos`, dirección resuelta en la entrada |
| `Mundo` podía enredarse | `Partida` chica y con límite, y una `Zona` por lugar |

## 9. Ciclo de trabajo

1. **Claude** toma una tarea, programa, prueba y corrige en su rama.
2. **GitHub** revisa estilo, tipos, dependencias y pruebas. Si todo pasa, Claude la une a `main`.
3. **GitHub** arma el APK y lo publica con tres cosas para probar.
4. **Nicolás** juega. Si algo falla, toca **"Algo anda mal"**: guarda captura, versión, celular,
   rendimiento y los últimos 30 segundos de controles.
5. **Claude** repite esa grabación, busca dónde se separa de lo que pasó en el celular y, si
   logra reproducir el error, lo deja como prueba.

La repetición no siempre da idéntica: el procesador del celular redondea distinto y los objetos
sueltos amplifican la diferencia. Por eso el informe guarda también una foto cada medio segundo,
que sirve para encontrar el error aunque la repetición se desvíe. El informe guarda también
dónde estaban los vecinos y los objetos al empezar. No guarda su paciencia ni el camino que llevaban,
así que una persecución se repite muy parecida, no idéntica.

Queda en manos de Nicolás: decidir si es divertido y lindo, medir en los celulares, y la
configuración de GitHub y Google Play.

## 10. Lo que se suma para Tokio

Los números de etapa son los de `PLAN.md`. De la 0 a la 3 ya existen; lo demás es el mapa previsto.

### Los perros y lo que comparten con las personas (etapa 1)

| Carpeta | Clase | Única responsabilidad |
|---|---|---|
| nucleo | `DatosPerro`, `Rastro` | Cómo es cada perro; por dónde pasó un gato y hace cuánto |
| nucleo | `Reparto` | Quién es cada actor según su número: lo usan la vista y el invitado |
| actores | `Vecindario` | Crear y mover a las personas y los perros de una zona. Salió de `Simulacion` |
| actores | `Presentes` | Quiénes están y cuánto lugar ocupan |
| actores | `Sentidos`, `Caminata`, `Esquive` | Ver y oír; seguir un camino; no llevarse puesto a nadie |
| actores/perros | `Perro`, `CuerpoPerro`, `Banda` | Uno; lo que ocupa; quién persigue y quién corta el paso |
| actores/perros | `PerroPatrulla`, `PerroRastrea`, `PerroPersigue`, `PerroEspera`, `PerroCansado` | Una conducta cada una |
| vista | `CuerpoVisible`, `IconoAnimo` | Modelo con sus animaciones; el dibujo sobre la cabeza |
| vista/perros | `VistaPerro` | Qué animación se ve según la foto |

**Un perro nuevo** es un bloque en `datos/perros.json`, su modelo en `personajes/perros/` y su ronda en
`datos/vidas.json`. **Un charco** (`Rincon` de tipo `CHARCO`) corta el rastro.

### Trepar paredes (etapa 2)

| Carpeta | Clase | Única responsabilidad |
|---|---|---|
| contratos | `Trepable` | Que en una superficie agarran las uñas, y cuánto cansa |
| nucleo | `FuerzaUnas` | Cuánto aguantan, en metros |
| actores/gato | `MovimientoPared`, `UnasGato`, `SensorPared` | Subir, colgarse, impulsarse y resbalar; si se puede agarrar; dónde hay pared |
| mundo/barrio | `Superficie`, `MallaSuperficie` | Un tramo trepable de madera, enredadera, reja, tubo o persiana; cómo se dibuja |
| interfaz | `MedidorUnas` | Las cuatro uñas que se van gastando |

Lo que no tiene un `Trepable` no se trepa: no hay lista de excepciones. En la foto, `avance_movimiento`
es lo que queda de uñas mientras el movimiento es `PARED`. La zona `practica` es la plaza con un baldío
al lado; la escribe `arte/pueblo/practica.py`.

### La camioneta y tirar cosas (etapa 3)

| Carpeta | Clase | Única responsabilidad |
|---|---|---|
| contratos | `Montable`, `Blanco` | Algo que se mueve con un gato arriba; un lugar al que se le puede acertar |
| mundo/vehiculos | `Trayecto`, `Vehiculo`, `Conductor` | Por dónde va; moverse y frenar ante alguien; qué tan rápido, y rendirse a la tercera |
| mundo/vehiculos | `TechoCargado`, `Transito` | Lo que viaja arriba; ordenar todo lo que anda sobre ruedas en una zona |
| actores | `Relanzador` | Dejar al que se cayó donde puede volver a intentar |
| actores/gato | `MonturaGato`, `PunteriaGato`, `FormaGato` | Viajar arriba y patinar; con qué envión sale lo que tira; cuánto ocupa |
| mundo/objetos | `ReflejoObjeto` | Cómo sigue un objeto al anfitrión. Salió de `Objeto` |
| vista/vehiculos | `VistaVehiculo` | Modelo, ruedas, balanceo y motor |

El gato no usa las plataformas móviles de Godot: guarda su lugar sobre el vehículo y en cada paso va
con él. Por eso no se corre ni 2 cm en un minuto. La velocidad de su foto es la que tiene **respecto
de lo que pisa**, así la vista lo muestra quieto aunque el techo vaya a 4 m/s.

### El barrio (etapa 4)

| Carpeta | Clase | Única responsabilidad |
|---|---|---|
| mundo/barrio | `Barrio` | Lo que se ve: un modelo por edificio, todos con los mismos seis materiales |
| mundo/barrio | `Solido` | Lo que se choca: muchas cajas en un solo cuerpo |

El plan era armar los edificios en el celular, con clases. Se cambió: los arma Python antes, en
`arte/tokio/`. Así la luz de los faroles y la sombra de los rincones vienen calculadas en el color de
cada pared y al A32 no le cuestan nada. Quién hace qué:

- `plano.py`: calles y lotes en metros. Lo leen todos los demás.
- `constructor.py`: la clase `Obra`. Cada pieza anota a la vez lo que se ve, lo que se choca y lo que
  se trepa, para que nunca digan cosas distintas.
- `piezas_calle.py`: el juego de piezas (ventana, toldo, balcón, cartel, máquina, bici).
- `barrio.py`: una función por edificio. Un edificio nuevo es una función nueva.
- `piso.py`, `carteles.py`, `ciudad.py`: el suelo pintado, los carteles y la ciudad del fondo.
- `zona.py`: escribe `tokio.tscn`.

Dos valores globales de los sombreadores: `faroles` (cuánto alumbran, de 0 a 1) y `contraluz` (el
borde de luz del gato, que pone cada `Zona`).

### La historia (etapa 5)

| Carpeta | Clase | Única responsabilidad |
|---|---|---|
| nucleo/historia | `DatosMision`, `DatosPaso`, `DatosDialogo` | Qué hay que hacer, en qué orden y quién dice cada frase. Salen de `misiones.json` y `dialogos.json` |
| nucleo/historia | `EstadoHistoria` | Por dónde va: es lo único que se guarda |
| mundo/historia | `Historia` | Mirar al gato, pasar de paso y dejar elegir qué historia sigue. Avisa; no manda |
| mundo/historia/reglas | `ReglaPaso` y una por tipo | Cuándo se cumple un paso. Un tipo nuevo es una regla nueva y un renglón en `Reglamento` |
| nucleo/historia | `Pestillo` | Las tres trabas y su aguja, sin pantalla |
| mundo/historia | `Escenografia`, `Movil`, `Cielo` | Lo que la historia le pide al lugar: `"abre TrampaRed"`, `"cielo noche"`, `"camioneta arranca"` |
| actores | `Director` | Cumplir lo que piden los datos: `"capitan en Encuentro"`, `"banda corre 0.88"`, `"hana va TechoKenji"` |
| actores/perros | `PerroActua` | Quieto y mirando, hasta que la historia diga otra cosa |
| actores/gato | `GuiaGato` | Llevar a un gato por una lista de lugares. Lo usan Hana y los bots |
| vista | `CamaraEscena` | Encuadrar al que habla sin nada adelante |
| interfaz | `PantallaHistoria`, `CuadroDialogo`, `Minimapa` | Lo que la historia dibuja encima |
| actores | `PapelGato`, `GuiaAmiga` | Lo que hace un gato del elenco (Hana, Tinta; se eligen en `vidas.json`). Guía, espera al que se queda atrás y, si no avanza, da un salto largo: nunca se traba |
| actores | `Acomodador` | Poner frente a frente a dos que van a hablar, a oscuras |
| relato | `Relator` | Qué hay que hacer, dónde y qué se ganó |
| relato | `Conversacion`, `Suenos` | Las escenas habladas, con lo que pasa en cada frase (`actos`), y los sueños de la guarida |
| relato | `AlbumFoto`, `Herencia` | La foto rota, y lo que pasa de una vida a la otra |
| vista | `Retrato` | Sacar la foto con los modelos del juego y el pelaje elegido |
| vista | `Pistas`, `Corazones` | El aro en el piso, la flecha de por dónde se trepa, los corazones |
| mundo/hallazgos | `Hallazgo` | Una prenda escondida. Cuál es sale de `datos/accesorios.json` (`"donde": "escondido"`) |
| nucleo | `ReglaEscala` | Achicar la imagen del mundo cuando ni en baja alcanza |

Una misión nueva se escribe en `misiones.json`. Hay cuatro clases de paso: `llegar`, `hablar`, `marcar`
(varios lugares con las uñas, en cualquier orden) y `traer`. Los lugares son marcas de la zona. Un paso
con `desde` se puede retomar ahí, y ahí se vuelve si lo atrapan; con la orden `"gato recuerda"` se
vuelve al último techo que pisó.

Hana es un `Gato` común con otra fuente de intención. No entra en `Presentes`, así que los perros no la
persiguen.

### Lo que falta

| Etapa | Carpeta | Clase o archivo | Única responsabilidad |
|---|---|---|---|
| 0 | datos | `textos.csv` | Clave, inglés y español de todo lo que se lee |
| 0 | sistema | `Idioma` | Elegir el idioma: el guardado o el del celular. Fuera del español, inglés |
| 0 | pruebas/bots | `Bot` y sus cuatro estilos | Jugar solos, como una `FuenteIntencion` más |
| 0 | partida, vista, interfaz | `Medicion`, `Multitud`, `PanelMedicion` | Medir cuánto aguanta un celular. No va en la versión de la tienda |

Cinco decisiones que ordenan todo lo demás:

- **Los datos y la red llevan claves, no frases.** Solo `interfaz` y los sueños traducen. Así dos
  celulares en idiomas distintos juegan juntos y una partida guardada sirve en los dos.
- **Un perro no hereda de un vecino.** Comparten por composición lo que ya existe: `Sentidos`,
  `Caminata` y `Esquive`.
- **La historia escucha, no manda.** `Historia` mira el bus de hechos. Ninguna clase del gato, de los
  perros o de los objetos sabe que existe una misión.
- **Una misión nueva son datos,** igual que hoy una travesura.
- **El barrio no depende de la historia.** El modo online usa la misma zona sin `Historia`.

Nada de esto va en `partida/`, que solo conecta.
