# Plan de Not Your Cat

## La idea en tres líneas

Un gato libre en un pueblo vivo: hacés travesuras y los vecinos reaccionan, se
enojan, te persiguen o se encariñan. Al dormirte despertás en otra vida, con otro
gato, otro lugar y otra habilidad. Un misterio une todas: la viajera que los cuidó
y dejó de aparecer en sus sueños.

## Decidido

| Tema | Decisión |
|---|---|
| Motor | Godot 4.8, GDScript, renderer Mobile |
| Primer gato | Blanco y negro, como la lámina de referencia |
| Estilo | Cuerpo creíble, cara de dibujo animado |
| Primera vida | Pueblo pesquero en una isla de gatos, Japón |
| Segunda vida | Campo abierto en Francia, con el gato naranja |
| Meta técnica | 30 fps estables en el A34 y jugable en el A32. Android 10 o más, 4 GB de RAM |
| Muerte | No hay. Si te atrapan, despertás en tu guarida |
| Online | Después del MVP, pero el código se ordena desde ahora para eso |
| Unity | Puerta abierta. Se decide al terminar el MVP, no antes |

## Luna

El pelaje `luna` es un homenaje a Luna, el gato de Nicolás, y copia sus manchas reales. No se
modifica al retocar el blanco y negro general: tiene su propio dibujo,
`gato_mascaras_luna.png`.

- Mancha del hocico completa del lado derecho y más o menos la mitad del izquierdo.
- Nariz y mentón negros.
- Patas traseras: blanco solo en la punta de los dedos.
- Panza blanca que sube un poco por el costado.

## Por decidir

- **Papel de la dueña y el dueño:** los modelos están listos (`juego/personajes/vecinos/duena.glb` y
  `dueno.glb`), pero todavía no aparecen en la partida. Falta decidir si se elige uno, si están los
  dos y qué pasa con la viajera.
- Qué lugar ocupa Luna: pelaje inicial, pelaje secreto o el gato con el que empieza la historia.
- Tono de la historia: misterio emotivo o más cómico.
- El gato de corteza y mimbre de las referencias. Propuesta: que sea la **novena
  vida**, la que se desbloquea al final. Es la imagen más propia que tiene el juego.

## Cómo se juega

Un ciclo de unos cinco minutos que se repite y crece:

1. **Explorás** el pueblo caminando, corriendo y trepando techos.
2. **Hacés una travesura** con algo del lugar o con un vecino.
3. **El vecino reacciona:** se sorprende, se enoja y te persigue, o le causás ternura.
4. **Escapás o te hacés querer:** te escondés, subís a un techo o sacás la lengua.
5. **Ganás fama** en esa zona. Se abren lugares, accesorios y travesuras nuevas.
6. **Dormís en tu guarida:** se guarda la partida y avanza la historia en el sueño.

Si te atrapan no perdés nada: despertás en la guarida y el vecino queda de mal humor.

### Vecinos del MVP

| Vecino | Dónde | Cómo es | Cómo se lo calma |
|---|---|---|---|
| Pescador | Muelle | Gruñón. Corre rápido, se cansa pronto | Le devolvés un pescado |
| Dueña de la posada | Posada y calle | Oye todo. Te corre con la escoba, pero tiene debilidad por vos | Ronroneás a sus pies |
| Monje | Templo | Nunca corre. Te mira fijo, suspira y vuelve a ordenar | Te quedás quieto a su lado |

Estados de todos: tranquilo, curioso, enojado, persiguiendo, cansado y encariñado.

### Las diez travesuras del MVP

| # | Travesura | Vecino | Etapa |
|---|---|---|---|
| 1 | Tirar el balde al agua | Pescador | 2 |
| 2 | Robar un pescado del cajón | Pescador | 2 |
| 3 | Enredarte en las redes | Pescador | 2 |
| 4 | Tirar las tazas de la repisa, una por una | Posada | 3 |
| 5 | Dejar huellas en las sábanas tendidas | Posada | 3 |
| 6 | Rasguñar la puerta de papel | Posada | 3 |
| 7 | Dormirte sobre el futón limpio | Posada | 3 |
| 8 | Colgarte de la cuerda de la campana | Monje | 3 |
| 9 | Llevarte una sandalia | Monje | 3 |
| 10 | Pasear por el jardín de arena rastrillada | Monje | 3 |

## Etapas

Cada una termina con un APK en tu celular y se cierra cuando pasa su prueba, no por fecha.

### 0. El gato: hecha
Modelo, seis pelajes, esqueleto y seis animaciones: quieto, caminar, correr, saltar,
zarpazo y sacar la lengua.

### 1. Moverse da gusto
- [x] **1.1 Revisión automática y APK** armados por GitHub.
- [x] **1.2 Núcleo del movimiento** con sus pruebas: intención, foto, ajustes y máquinas.
- [x] **1.3 Gato en la plaza de cajas:** caminar, correr, saltar y caer parado.
- [x] **1.4 Cámara y controles:** joystick, cámara con el dedo y botones.
- [x] **1.5 Trepar** bordes, con las animaciones de trepar, caer y aterrizar.
- [x] **1.6 "Algo anda mal":** informe con los últimos 30 segundos y su repetidor.
- [x] **1.7 Calidad automática** (baja, media, alta) y contador de cuadros por segundo.

Programado y probado en la nube; falta medirlo y jugarlo en los celulares.

**Prueba:** cinco minutos de dar vueltas sin objetivo no aburren. A34 a 30 fps estables;
A32 jugable en calidad baja.

### 2. Molestar da gusto
- [x] **2.1 Objetos que se empujan, se caen y se llevan** en la boca.
- [x] **2.2 El pescador:** modelo simple, rutina, vista y oído.
- [x] **2.3 Sus reacciones:** los seis estados, con gestos claros y un ícono sobre la cabeza.
- [x] **2.4 Travesuras 1 a 3.**
- [x] **2.5 Escapar:** esconderse, techos y despertar en la guarida.
- [x] **2.6 Sonidos básicos:** pasos, maullido, golpes y quejas sin palabras.

Programado y probado en la nube; falta jugarlo.

**Prueba:** tres personas que no conocen el juego se ríen o quieren repetir. Si no pasa,
se cambia esto antes de seguir. **Es la prueba más importante del proyecto.**

### 3. El pueblo (MVP)
- [ ] **3.1 Escenario final:** muelle, calle, posada y templo ya están, con bloques simples.
      Faltan el arte definitivo y la luz precalculada; se deciden después de medir en el A32.
- [x] **3.2 Posadera y monje.**
- [x] **3.3 Travesuras 4 a 10.**
- [x] **3.4 Fama, accesorios y álbum de travesuras.**
- [x] **3.5 Guarida:** guardar partida, cambiar de pelaje y dormir.
- [x] **3.6 Historia:** principio en plena persecución, sueños con la viajera y un final que
      despierta en otra vida.
- [x] **3.7 Animaciones:** sentarse, dormir, llevar algo en la boca y maullar.
- [x] **3.9 Vecinos que no se traban:** el pescador quedaba clavado en el escalón del muelle y el
      monje en su escalera. Ahora siguen el mapa de caminos sin chocar, y hay prueba para cada uno.
- [x] **3.8 Primeros comentarios del A32 (24/12):** sentada con los talones en el piso, gesto de
      pedir, y salto que cae con las manos primero. Se hicieron mirando videos de gatos reales.

- [x] **3.10 Segunda vida, el valle del pan:** campiña francesa abierta con el gato naranja, río,
      puente, molino, cinco vecinos y diez travesuras. El último sueño de Japón despierta ahí.
- [x] **3.11 Más historia:** nueve sueños en total, y cada vecino que se encariña con vos cuenta un
      recuerdo de la viajera. Los textos son una propuesta, todos en `datos/`.

- [x] **3.12 Segundos comentarios del A32 (24/12):** personas con pasos que no patinan, cuerpos que
      se chocan, barriles macizos, barrancas que resbalan, boca que muerde, voces y pisadas nuevas.

Programado y probado en la nube, salvo 3.1; falta jugarlo.

**Prueba:** 20 minutos completos y estables, de principio a fin.
**Acá se decide Godot o Unity.**

### 4. Dos gatos conectados
- [x] **4.1 Mismo wifi:** dos celulares en el mismo pueblo, sin servidor ni cuentas.
- [ ] **4.2 Internet:** comparar Epic Online Services y noray, y elegir uno.

Detalle y costos en [ARQUITECTURA.md](ARQUITECTURA.md), sección 6.

El 4.1 se probó con dos juegos abiertos a la vez en la nube; falta con dos celulares.

**Prueba:** los dos ven la misma travesura y la misma reacción.

### 5. Prueba cerrada en Google Play
- [ ] Tutorial sin texto, sonido final, ficha de la tienda, política de privacidad y los 12
      testers que Google pide a las cuentas personales nuevas.

### Después
París como tercera vida, gatos contra un humano en línea, y las pandillas con peleas por
territorio en Buenos Aires.

## Celulares de prueba

| | Galaxy A32 | Galaxy A34 |
|---|---|---|
| Para qué | El mínimo que tiene que funcionar | El objetivo normal |
| Procesador | Helio G80 (versión 4G) o Dimensity 720 (5G) | Dimensity 1080 |
| Calidad | Baja: 720p, texturas de 512, sombra simple | Media: 900p, texturas de 1024 |
| Meta | Jugable, 25 a 30 fps | 30 fps estables |
| Medido | 44 fps, con bajones a 38 (v0.4.12, calidad baja) | falta |

## Qué sirve fuera de Godot

| Parte | ¿Sirve en Unity? |
|---|---|
| `gato.glb`: malla, esqueleto y animaciones | Sí, con el paquete glTFast de Unity |
| `gato.blend` | Sí, y permite exportar a FBX |
| Texturas PNG y los `.json` de `datos/` | Sí |
| `.gdshader`: mezcla de colores y ojos | No, se reescribe (es corto) |
| `.gd` y `.tscn`: código y escenas | No, se rehace |

## Reglas del código

Están en [ARQUITECTURA.md](ARQUITECTURA.md): capas, clases por etapa, reglas y forma de trabajo.

## Presupuesto gráfico inicial

Son puntos de partida; se ajustan midiendo en el celular.

| Cosa | Límite |
|---|---|
| Triángulos en pantalla | 150.000 en el A34, 80.000 en el A32 (el valle, lo más cargado: 120.000 en media y 67.000 en baja) |
| Gato protagonista | 20.000 (hoy 19.920, sin contar versiones lejanas; a confirmar en celular) |
| Vecino | 8.000 |
| Personajes animados a la vista | 10 |
| Luces en tiempo real con sombra | 1, el sol. El resto va precalculado |
| Texturas del gato | 2048 en calidad alta, 1024 en media, 512 en baja |

## Qué le falta al gato

- Versiones simplificadas para verlo de lejos.
- Animaciones: están repartidas en las etapas 1 y 3.
- Pelo con volumen en los bordes, solo para calidad alta.
- Más gestos de la cara. Ya pestañea, guiña, saca la lengua y abre la boca para maullar y morder.
- La malla sale simplificada de forma automática. Alcanza para el MVP; para la versión
  final conviene rehacer su topología a mano o partir de un modelo comprado.

## Riesgos

| Riesgo | Qué hacemos |
|---|---|
| Querer nueve países de entrada | Dos hasta publicar, y los dos con el mismo código |
| Parecerse a *Little Kitty, Big City* | Otro gato, isla en vez de ciudad, vecinos con memoria y cambio de vidas |
| Que sea lindo pero no divierta | La etapa 2 se prueba con cajas grises |
| El A32 no alcanza | La etapa 1.1 lo mide antes de construir nada más |
| Online demasiado pronto | Etapa 4, con prueba chica antes de más contenido |
