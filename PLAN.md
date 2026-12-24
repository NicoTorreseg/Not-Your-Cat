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
| Meta técnica | 30 fps estables en gama media de 2020, 4 GB de RAM, Android 10 o más |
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

- Tono de la historia: misterio emotivo o más cómico.
- El gato de corteza y mimbre de las referencias. Propuesta: que sea la **novena
  vida**, la que se desbloquea al final. Es la imagen más propia que tiene el juego.

## Etapas

Cada una termina cuando se cumple su prueba, no por fecha.

### 0. El gato (hecha en su primera versión)
Modelo, pelaje por datos, esqueleto y cinco animaciones: quieto, caminar, correr,
saltar y zarpazo. **Prueba:** carga y se anima en Godot.

**Versión 2, ya en el juego:** cuerpo medido sobre la lámina de referencia (aprobado), cara
en estilo animado y pelaje blanco y negro. El realismo queda para el cuerpo y el movimiento;
la cara busca ternura: ojos grandes con brillo, hocico chico y sonrisa apenas marcada.

### 1. Moverse da gusto
Joystick, cámara, correr, saltar y trepar en una plaza de cajas grises.
GitHub Actions arma el APK. **Prueba:** cinco minutos de dar vueltas en tu celular,
sin objetivo, no aburren, y va a 30 fps.

### 2. Molestar da gusto
Un pescador con rutina que ve, oye, se enoja, persigue y se calma. Tres travesuras:
tirar un balde, robar un pescado, pisar las redes. **Prueba:** tres personas que no
conocen el juego se ríen o quieren repetir. Si no pasa, se cambia esto antes de seguir.

### 3. El pueblo (MVP)
Muelle, calle, posada y templo. Tres vecinos (pescador, dueña de la posada, monje),
diez travesuras, fama por zona, guarida, guardado y el primer sueño: el final muestra
el despertar en París. **Prueba:** 20 minutos de juego completos y estables.
**Acá se decide Godot o Unity.**

### 4. Dos gatos conectados
Prueba técnica con dos celulares en el mismo pueblo. **Prueba:** los dos ven la
misma travesura y la misma reacción.

### 5. Publicar en prueba cerrada
Tres niveles de calidad gráfica, sonido, tutorial sin texto, ficha de Google Play y
los 12 testers que Google pide a las cuentas personales nuevas.

Después: París como segunda vida, y el modo online de gatos contra un humano.

## Reglas del código

Pensadas para el online y para poder pasar a Unity sin tirar todo.

1. **Tres capas separadas.** Pedido (lo que toca el jugador), decisión (reglas y
   estado) y vista (modelo, sonido, cámara). La vista nunca decide.
2. **El contenido son datos.** Gatos, vecinos, travesuras y textos en `juego/datos/`.
3. **Las reglas no dependen de Godot** cuando se pueda: cuentas y estados simples.
4. **El azar lleva semilla**, para que dos celulares lleguen al mismo resultado.
5. **Todo lo nuevo trae su prueba** en `juego/pruebas/`.

## Presupuesto gráfico inicial

Son puntos de partida; se ajustan midiendo en el celular.

| Cosa | Límite |
|---|---|
| Triángulos en pantalla | 150.000 |
| Gato protagonista | 20.000 (hoy 19.920, sin contar versiones lejanas; a confirmar en celular) |
| Vecino | 8.000 |
| Personajes animados a la vista | 10 |
| Luces en tiempo real con sombra | 1, el sol. El resto va precalculado |
| Texturas del gato | 2048 en calidad alta, 1024 en media, 512 en baja |

## Qué le falta al gato

- Versiones simplificadas para verlo de lejos.
- Animaciones: sentarse, dormir, trepar, caer, llevar algo en la boca, maullar.
- Pelo con volumen en los bordes, solo para calidad alta.
- Gestos de la cara: abrir la boca para maullar. Ya pestañea, guiña y saca la lengua.
- La malla sale simplificada de forma automática. Alcanza para el MVP; para la versión
  final conviene rehacer su topología a mano o partir de un modelo comprado.

## Riesgos

| Riesgo | Qué hacemos |
|---|---|
| Querer nueve países de entrada | Uno solo hasta publicar |
| Parecerse a *Little Kitty, Big City* | Otro gato, isla en vez de ciudad, vecinos con memoria y cambio de vidas |
| Que sea lindo pero no divierta | La etapa 2 se prueba con cajas grises |
| Online demasiado pronto | Etapa 4, con prueba chica antes de más contenido |
