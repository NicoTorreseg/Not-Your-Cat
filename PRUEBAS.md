# Pruebas de Not Your Cat

Cada mecánica y cada modelo nuevo se revisa solo antes de llegar al celular. Al 25/12/2026 hay 207
pruebas en `juego/pruebas/casos/`, que tardan un minuto y medio.

## Reglas

1. **La prueba se escribe primero** y tiene que fallar. Si pasa antes de programar, no mide nada.
2. **El límite no se afloja para que pase.** Si estaba mal elegido, se cambia en un commit aparte que
   dice por qué.
3. **Cinco intentos.** Si al quinto sigue sin pasar, se prueba otro camino y se anota en el PR.
4. **Una falla que encuentre Nicolás se convierte en prueba** antes de arreglarla.
5. **Una etapa se cierra** cuando pasan todas sus pruebas y las de las anteriores.
6. **Mismo pedido, mismo resultado:** paso fijo y azar con semilla. Una prueba que a veces falla es
   una falla.

## Los seis controles

| Control | Dónde vive | Cuándo corre |
|---|---|---|
| Reglas | `juego/pruebas/casos/` | En `revisar.sh`, en cada cambio y en GitHub |
| Textos | `herramientas/revisar_textos.py` (etapa 0) | Igual |
| Modelos | `herramientas/revisar_modelos.py` (etapa 0). Lee los `.glb` sin Blender | Igual |
| Partidas con bots | `juego/pruebas/bots/` (etapa 0) | Las cortas, igual. Las completas, antes de cada APK |
| Fotos | `herramientas/hoja_de_fotos.sh` (etapa 0) | Al cambiar algo que se ve. Las mira Claude; GitHub no tiene placa gráfica |
| Rendimiento | La misma escena de fotos, contando triángulos | Antes de cada APK. Los fps reales, en el A32 y el A34 |

`revisar.sh` tiene que terminar en menos de cinco minutos. Lo que no entre pasa a las partidas largas.

### Los cuatro bots

Son fuentes de intención, como el dedo o la red: el juego no sabe que juega un bot.

| Bot | Cómo juega | Qué demuestra |
|---|---|---|
| Directo | Corre derecho a la meta | Que en la recta ganan los perros |
| Hábil | Dobla, trepa y usa los trucos | Que siempre se puede escapar y terminar |
| Torpe | Va torcido, salta medio segundo tarde y falla uno de cada tres | Que no queda imposible |
| Curioso | Toca todo sin orden durante diez minutos | Dónde se traba uno |

## Modelos y animaciones

Están en `herramientas/modelos.json` y `revisar_modelos.py`. El estiramiento era 2,5: se corrió al
medir los modelos ya aprobados, donde una pollera al correr llega a 3,4.

| Qué se mide | Límite | Qué error evita |
|---|---|---|
| Peso | El del presupuesto de `PLAN.md` | Que el A32 se trabe |
| Parecido | Proporciones de Capitán a menos de 8 % de las fotos de referencia | Un perro cualquiera |
| Altura al lomo | Capitán 62 cm, Tic y Tac 33, Bombo 70, con 2 cm de margen | Escala equivocada |
| Piel | Sin agujeros ni partes sueltas; de 1 a 4 huesos por vértice que suman 1 | Pedazos que quedan atrás |
| Estiramiento | 3,5 veces sin contar una arista de cada mil, y 8 la peor de todas | Codos y caderas rotos |
| Pies | Apoyado no patina más de 12 % ni se hunde más de 1,2 cm | Moonwalk |
| Articulaciones | Codos y rodillas doblan solo para su lado | Patas al revés |
| Repetición | El último cuadro empalma con el primero | Tirón en cada vuelta |
| Animaciones | Están todas y andan en los cuatro cuerpos | Perro congelado o deforme |
| Pelaje `luna` | `gato_mascaras_luna.png` idéntico al aprobado | Cambiarlo sin querer |

Después de medir, cada animación se mira en una hoja de fotos al lado de su referencia. Las medidas
no dicen si algo es lindo.

## Por etapa

### 0. Idiomas y banco de pruebas

| Prueba | Pasa si |
|---|---|
| Textos completos | Cada clave está en inglés y en español, se usa, y no quedan textos escritos en el código |
| Español neutro | No hay voseo ni palabras de la lista de localismos |
| Datos dentro del texto | Los `%s` y `%d` son los mismos, y en el mismo orden, en los dos idiomas |
| Letras | La fuente tiene todos los signos de los dos idiomas |
| Lugar en pantalla | Ningún texto se sale de su botón o cartel en el A32 ni en el A34 |
| Cambio de idioma | Se cambia en Opciones sin cerrar el juego ni perder la partida |
| Dos celulares | Por la red viajan claves: cada uno ve su idioma |
| Prueba de la prueba | El revisor de modelos encuentra los errores de un modelo roto a propósito |

### 1. Capitán y la persecución

| Prueba | Pasa si |
|---|---|
| Correr derecho | Con 6 m de ventaja, los mellizos alcanzan al bot directo en 8 a 16 s |
| Escapar | El bot hábil se salva en 45 de 50 persecuciones con semillas distintas |
| Quedarse quieto | Lo atrapan siempre |
| Estar arriba | Ningún perro alcanza a un gato a más de 1,5 m de altura |
| Trabajo en banda | En 6 de cada 10 persecuciones, al menos uno corta por otro lado |
| Olfato | Siguen el rastro 6 s y lo pierden si el gato cruza agua |
| Atascos | En 10 minutos, ningún perro empuja una pared más de 2 s |
| Choques | Perros, personas y gato nunca se atraviesan |
| Listo para el online | La foto de cada perro va y vuelve igual por la red |

### 2. Trepar y saltar entre techos

| Prueba | Pasa si |
|---|---|
| Qué se trepa | Enredadera, reja, madera, tubo y persiana, sí; cemento y vidrio, no |
| Uñas | Alcanzan para 6 m y antes de los 7 ya resbala |
| Tiempos | Se agarra en 0,45 s, sube a 1,5 m/s y se impulsa en 0,45 s, con 5 % de margen |
| Manos en la pared | A menos de 2 cm de la superficie, nunca adentro |
| Saltos | El bot hábil llega 20 de 20 veces a cada apoyo |
| Sin encierros | Donde sea que termine el bot curioso, siempre puede salir |
| Cámara | Ve al gato el 95 % del tiempo y no se mete en las paredes |

### 3. La camioneta, en gris

| Prueba | Pasa si |
|---|---|
| Quedarse arriba | A 4 m/s durante un minuto, el gato no se corre más de 2 cm |
| Curvas | Con las uñas clavadas no se cae; sin ellas, sí |
| Subirse | Cada vuelta a la manzana da al menos dos oportunidades |
| Caerse | Se retoma la persecución en menos de 5 s |
| Tirar cosas | De 10 tiros apuntados al parabrisas, pegan 8 |
| Frenarla | Al tercer acierto queda siempre en el mismo lugar seguro |
| Nadie sale lastimado | Frena antes de tocar a cualquier persona o animal |
| Final siempre posible | 50 intentos con semillas distintas terminan todos, también con el bot torpe |

### 4. Un pedazo de Tokio terminado

| Prueba | Pasa si |
|---|---|
| Peso en pantalla | Desde 30 lugares, hasta 80.000 triángulos en baja y 150.000 en media (`pesar_zona.sh`) |
| Choques | Lo que se ve y lo que se choca difieren en menos de 5 cm. Aparte van lo que deja ver a través (vidrios, barandas, escalera, bicis) y lo blando que se atraviesa (hojas y faroles de papel) |
| Subidas | Hay una a menos de 10 m de cualquier punto de la calle, y dos por edificio |
| El gato se distingue | Se recorta del fondo en todas las fotos, también de noche en el callejón |
| Carteles | Todas las marcas salen de una lista de marcas inventadas |

### 5. El acto 1 completo

| Prueba | Pasa si |
|---|---|
| Misiones bien armadas | Cada paso tiene una meta que se puede alcanzar y sus textos en los dos idiomas |
| Diálogos | Entran en dos renglones, dan tiempo a leer y se pueden saltear |
| Arranque | El jugador mueve al gato antes de los 3 s |
| Si te atrapan | Se vuelve a jugar en menos de 5 s |
| Guardado | Salir y volver en cualquier paso deja todo igual |
| Cámara de escena | Quien habla está en cuadro y sin nada adelante |
| Acto entero | El bot hábil lo termina en 6 a 10 minutos y el torpe también llega |

### 6. El barrio entero y el acto 2

| Prueba | Pasa si |
|---|---|
| Cualquier orden | Las seis combinaciones de las tres historias se terminan |
| Más de una solución | Cada misión se puede terminar por dos caminos distintos |
| Decisiones | Se guardan y vuelven a aparecer |
| Hana no baja | En ninguna partida pisa la calle antes del final |
| Barrio lleno | Con 5 personas y 4 perros a la vista se respeta el peso de la etapa 4 |
| Subidas | Los nueve edificios pasan la misma prueba de la etapa 4 |

### 7. El acto 3 y el final

| Prueba | Pasa si |
|---|---|
| Duelo | Repetir un truco nunca sirve, y siempre quedan al menos dos por usar |
| Con y sin ayuda | Se termina con y sin los amigos opcionales |
| Habilidades opcionales | Se termina aunque falten las tres de los minijuegos |
| Pelaje elegido | Aparece en todas las escenas |
| Historia completa | 10 partidas seguidas, sin trabarse, que terminan en el valle del pan |
| Duración | El bot hábil tarda entre 45 y 65 minutos. **No llega:** va derecho y tarda unos 20. Se mide con Nicolás jugando y se completa en la etapa 8 |

### 8. Los extras del MVP

| Prueba | Pasa si |
|---|---|
| Minijuegos | El bot hábil gana siempre y el torpe antes del quinto intento |
| Premios | Cada habilidad y accesorio cambia lo que promete, medido con y sin él |
| Fama | Alcanza para conseguir todos los accesorios |
| Duración | Historia y extras suman entre 65 y 85 minutos |

### 9. Prueba cerrada

| Prueba | Pasa si |
|---|---|
| Una hora seguida | No se cierra y la memoria no crece más de 10 % |
| Actualizar | Una partida guardada en la versión anterior sigue andando |
| Inglés | Lo leyó completo una persona nativa |
| Celulares | Se instala y arranca desde Android 10 |

## Lo que las pruebas no pueden decir

Un bot termina una misión aburrida sin quejarse. Si algo divierte, da ternura, emociona o hace reír
lo decide Nicolás: por eso cada APK llega con tres preguntas en `PROBAR.md`.
