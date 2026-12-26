# Plan de Not Your Cat

## La idea en tres líneas

Un gato despierta en Tokio sin saber quién es. Los perros mandan en la calle y los gatos en los
techos. Se gana un lugar en el barrio, y al dormirse despierta en otra vida, con otro gato y otro
lugar. Un misterio une todas: la viajera que los cuidó y dejó de aparecer en sus sueños.

Este archivo dice qué sigue. [PRUEBAS.md](PRUEBAS.md) dice cuándo una etapa está terminada y
[ARQUITECTURA.md](ARQUITECTURA.md) cómo se programa.

## Decidido

| Tema | Decisión |
|---|---|
| Motor | Godot 4.8, GDScript, renderer Mobile. Unity se evalúa al terminar el MVP, no antes |
| Dos modos | Historia para uno, y el caos online en los mismos lugares, después del MVP |
| Primera vida | Tokio: un barrio de 80 × 40 m en cuatro alturas, con Luna por defecto |
| Segunda vida | El valle del pan, en Francia, con el gato naranja |
| Pueblo pesquero | Lugar de pruebas de personajes, animaciones y mecánicas |
| Enemigos | Una banda de cuatro perros. El jefe es Capitán |
| Idiomas | Inglés y español latino neutro, los dos desde el principio. Fuera del español, inglés |
| Estilo | Cuerpo creíble, cara de dibujo animado |
| Muerte | No hay, ni sangre. Si te atrapan, se retoma cerca |
| Datos en pantalla | Minimapa, misión y uñas. Sin nivel, poder ni gemas |
| Meta técnica | 30 fps estables en el A34 y jugable en el A32. Android 10 o más, 4 GB de RAM |

La trama completa, con diálogos y premios, está en el documento del plan que tiene Nicolás. No se
copia acá porque este repositorio es público.

## Luna

El pelaje `luna` es un homenaje a Luna, el gato de Nicolás, y copia sus manchas reales. No se
modifica al retocar el blanco y negro general: tiene su propio dibujo,
`gato_mascaras_luna.png`.

- Mancha del hocico completa del lado derecho y más o menos la mitad del izquierdo.
- Nariz y mentón negros.
- Patas traseras: blanco solo en la punta de los dedos.
- Panza blanca que sube un poco por el costado.

## Cómo se juega

1. **Techo:** se mira el barrio desde arriba y se elige por dónde bajar.
2. **Calle:** se hace lo que se fue a hacer, sin que los perros vean ni huelan al gato.
3. **Fuga:** algo sale mal, los perros persiguen y hay que encontrar por dónde trepar.
4. **Refugio:** se deja lo ganado, se duerme y sigue la historia.

Las travesuras de las dos primeras vidas quedan como misiones secundarias.

## Hecho hasta la v0.4.26

| Parte | Qué hay |
|---|---|
| Gato | Modelo, seis pelajes, tres accesorios, y sus animaciones de moverse, gestos y llevar en la boca |
| Movimiento | Caminar, correr, saltar, trepar bordes, resbalar en barrancas |
| Pueblo pesquero | Tres vecinos con vista, oído y paciencia, y diez travesuras |
| Valle del pan | Zona abierta, cinco vecinos y diez travesuras |
| Progreso | Fama, álbum, vestidor, nueve sueños y guardado |
| Dos celulares | En el mismo wifi, sin servidor. Falta probarlo con dos celulares de verdad |
| Herramientas | Revisión en GitHub, APK automático e informe "Algo anda mal" |

La sección 4 de `ARQUITECTURA.md` usa los números de etapa de esa primera parte.

## Etapas de Tokio

Cada una termina con un APK y tres preguntas para Nicolás. Se cierra cuando pasa sus pruebas y las
de todas las anteriores, no por fecha.

- [x] **0. Idiomas y banco de pruebas.** Todos los textos en `datos/textos.csv`, en inglés y español;
      idioma en Opciones; revisor de textos, revisor de modelos y los cuatro bots.
      *¿Los textos suenan bien?*
- [x] **1. Capitán y la persecución.** Un modelo con cuatro cuerpos, caminata y galope de los videos,
      persecución en banda, olfato. En el pueblo pesquero.
      *¿Escaparse da adrenalina? ¿Capitán impone?*
- [x] **2. Trepar y saltar entre techos.** Agarrarse, subir, colgarse, impulsarse y resbalar, con una
      pared de práctica. En el pueblo pesquero.
      *¿Se entiende qué se puede trepar?*
- [x] **3. La camioneta, en gris.** Subirse a un vehículo en marcha, no caerse y tirarle cosas, con
      bloques. En el pueblo pesquero.
      *¿Emociona aunque sean bloques?*
- [x] **4. Un pedazo de Tokio terminado.** Salió el barrio entero: nueve edificios, callejón, escalera,
      placita y techos, con la luz y los carteles finales. En calidad baja, el peor lugar dibuja
      53.000 triángulos de los 80.000 permitidos.
      *¿Se parece a las imágenes? ¿Cuántos fps da el A32?*
- [x] **5. El acto 1 completo.** Dos misiones como datos, cámara de escena, Hana, mapa y la casa. El bot
      hábil lo termina en 9 minutos y el torpe también llega.
      *¿Alguien que no conoce el juego quiere seguir?*
- [x] **6. El barrio entero y el acto 2.** Tres historias en cualquier orden (tirar latas, entrar sin
      despertar a Bombo y abrir trabas, hacer ojitos) y las tres noches con Hana.
      *¿Qué misión aburre?*
- [x] **7. El acto 3 y el final.** El duelo con trampas, la camioneta de verdad, la foto entera y el
      paso al valle del pan, con el regalo de Hana puesto.
      *¿Emociona?*
- [ ] **8. Los extras del MVP.** Tres minijuegos, misiones secundarias, siete habilidades y cinco
      accesorios. *¿Dan ganas de repetir un minijuego?*
- [ ] **9. Prueba cerrada en Google Play.** Inglés leído por alguien nativo, ficha de la tienda
      primero en inglés, política de privacidad y los testers que pide Google.

**Freno:** si algo no divierte en las etapas 1 a 3, se cambia antes de construir Tokio.

### Después
El caos online (gatos contra perros en el mismo barrio), que necesita elegir entre Epic Online
Services y noray; y París como tercera vida.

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

## Presupuesto gráfico

Son puntos de partida; se ajustan midiendo en el celular.

| Cosa | Límite | Hoy |
|---|---|---|
| Triángulos en pantalla | 150.000 en el A34, 80.000 en el A32 | El valle, lo más cargado: 120.000 en media y 67.000 en baja |
| Gato protagonista | 21.000 en el archivo | 20.240; a 2 m dibuja 5.700 en media. El límite era 20.000 y se corrió por la boca: lo que cuesta es lo que dibuja, no el archivo |
| Persona | De 16.000 a 20.000 en el archivo | 18.000. Eran de 20.000 a 27.000 hasta la 0.4.26 |
| Perro | 12.000 Capitán, 8.000 los demás | 11.700 y 7.700 a 8.000 |
| Personajes animados a la vista | 5 personas, 4 perros y 2 gatos | 6 |
| Luces en tiempo real con sombra | 1, el sol. El resto va pintado | 1 |
| Texturas del gato | 2048 en calidad alta, 1024 en media, 512 en baja | Cumple |

El peso del archivo importa por dos motivos distintos. Los triángulos que se **dibujan** bajan con
la distancia, porque Godot simplifica solo. Los puntos que se **animan** no: en cada cuadro se
mueven todos los del archivo, esté cerca o lejos. "Medir este celular", en la portada, separa las
dos cosas. Los límites en pantalla son estimados hasta tener esa tabla del A32.

## Riesgos

| Riesgo | Qué hacemos |
|---|---|
| La camioneta en movimiento con el gato arriba | Se prueba en gris en la etapa 3, antes de construir el barrio |
| Que perseguir o trepar no divierta | Etapas 1 y 2 en el pueblo pesquero, con piezas simples |
| El A32 no alcanza para Tokio | La etapa 4 mide un pedazo terminado antes de hacer el resto |
| Que el inglés suene traducido | Se escribe a la par del español y lo lee alguien nativo en la etapa 9 |
| Querer nueve países de entrada | Dos hasta publicar, y los dos con el mismo código |
| Parecerse a *Little Kitty, Big City* | Banda de perros con historia propia, techos y cambio de vidas |
