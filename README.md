# Not Your Cat

Juego 3D para Android: sos un alma repartida en nueve gatos de nueve lugares del
mundo. Al dormirte en uno, despertás en otro. Ya hay dos vidas: una isla de gatos en
Japón y un valle en el campo de Francia.

- [PLAN.md](PLAN.md): qué hacemos, en qué orden y cuándo damos algo por terminado.
- [PRUEBAS.md](PRUEBAS.md): cómo se revisa solo cada cambio y qué tiene que pasar en cada etapa.
- [ARQUITECTURA.md](ARQUITECTURA.md): cómo se organiza el código y sus reglas.
- `juego/`: proyecto de Godot 4.8. Abrir `juego/project.godot`; la portada deja elegir la vida; el visor del gato está en `herramientas/`.
- `arte/`: originales de Blender y los scripts que los generan.
- `test/`: imágenes de referencia.

## Rehacer el gato

Con Python 3.13, `pip install bpy==5.3.1 scikit-image scipy pillow pymeshlab opencv-python-headless` y después:

    python arte/gato/1_malla.py     # forma: proporciones del cuerpo
    python arte/gato/2_gato.py --gris   # esqueleto y animaciones, sin pelaje, en arte/gato/forma_v2
    python arte/gato/medir.py       # compara el perfil con la foto de referencia
    python arte/gato/2_gato.py      # versión final: pinta el pelaje y pisa el gato del juego
    python arte/gato/boca.py         # agrega la mandibula a un gato.blend que no la tenga
    python arte/gato/animaciones.py  # solo las animaciones, en segundos y sin tocar la malla ni el pelaje
    python arte/gato/3_renders.py   # imágenes de control en arte/gato/renders

`2_gato.py` pisa `gato.blend`. Si lo retocás a mano en Blender, guardalo con otro nombre.

Los colores están en `juego/datos/pelajes.json`: agregar un gato es agregar un bloque ahí.

## Rehacer el pueblo

    python arte/pueblo/vecinos.py    # pescador, posadera, monje y viajera (base humana CC0)
    python arte/pueblo/duenos.py     # la dueña y el dueño del gato, sobre la misma base (el pelo sale de pelo.py)
    python arte/pueblo/objetos.py    # objetos y accesorios
    python arte/pueblo/sonidos.py    # sonidos de cosas y ambiente
    python arte/pueblo/voces.py      # voces de los vecinos y pasos del gato
    python arte/pueblo/practica.py   # la zona de práctica: paredes, techos y calle al lado de la plaza
    python arte/pueblo/iconos.py     # íconos de ánimo

## Rehacer el campo

    python arte/perros/perro.py capitan   # un perro entero: molde, pelaje, esqueleto y animaciones
    python arte/perros/perro.py capitan --solo-mover   # solo las animaciones, sobre el molde ya hecho
    python arte/perros/ladridos.py        # sus voces
    python arte/tokio/camioneta.py        # la camioneta gris
    python arte/tokio/sonidos.py          # motor, frenada, bocina
    python arte/pueblo/tokio.py           # Kenji y la señora Aiko
    python arte/campo/valle.py       # la forma del valle: alturas, colores y qué crece en cada metro
    python arte/campo/modelos.py     # casas, molino, puente, muebles, plantas y objetos (se le puede pasar un nombre)
    python arte/campo/fondo.py       # las lomas, la sierra y el río
    python arte/pueblo/campo.py      # panadero, granjera y pintora
    python arte/campo/zona.py        # pone cada cosa en su lugar: escribe campina.tscn

Para mover algo se cambia en `zona.py`, que pisa la escena entera, y después se recalculan los caminos (abajo).

## Rehacer Tokio

En este orden, porque cada uno usa lo que escribe el anterior:

    python arte/tokio/carteles.py    # los carteles, con las marcas inventadas de marcas.json
    python arte/tokio/barrio.py      # los edificios, con la luz ya calculada
    python arte/tokio/piso.py        # el suelo pintado y la luz que le cae
    python arte/tokio/ciudad.py      # la ciudad del fondo
    python arte/tokio/zona.py        # escribe tokio.tscn

Después se recalculan los caminos (abajo) y se pesa:

    GODOT=/ruta/a/godot bash herramientas/pesar_zona.sh tokio carpeta_para_las_fotos

Recorre todos los lugares marcados en calidad baja y media, y avisa si algo pesa de más o si el gato se
pierde contra el fondo.

## Jugarlo

El último APK está en [Releases](https://github.com/NicoTorreseg/Not-Your-Cat/releases), con lo que hay
que probar. En la computadora: abrir `juego/project.godot` y ejecutar. WASD para moverse, Shift para ir
despacio, Espacio salta, E zarpazo, Q lengua, R maúlla, T pide, F agarra, suelta o duerme, y el mouse gira la
cámara.

## Revisar un cambio

    pip install gdtoolkit==4.8.0
    GODOT=/ruta/a/godot bash herramientas/revisar.sh

Con pantalla, para mirar en vez de medir (el último argumento es la carpeta de las capturas):

    godot --path juego res://pruebas/jugar_con_dedos.tscn -- capturas
    godot --path juego res://pruebas/mirar_de_costado.tscn -- capturas
    godot --path juego res://pruebas/jugar_historia.tscn -- capturas 1.3 es   # misión 1, paso 3, en español

De a dos, en dos terminales a la vez (`anfitrion` primero):

    godot --path juego res://pruebas/jugar_de_a_dos.tscn -- anfitrion capturas
    godot --path juego res://pruebas/jugar_de_a_dos.tscn -- invitado capturas

Después de mover bloques en una zona hay que recalcular por dónde caminan los vecinos:

    godot --headless --path juego res://herramientas/hornear_navegacion.tscn -- plaza      # o campina

Repetir un informe de "Algo anda mal":

    godot --headless --fixed-fps 60 --path juego res://pruebas/repetir_informe.tscn -- informe.zip

`herramientas/firma_pruebas.keystore` firma solo las versiones de prueba, para que cada APK se instale
encima del anterior. Es pública a propósito; la de Google Play será otra y no va a estar en el repositorio.
