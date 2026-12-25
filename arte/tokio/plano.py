"""El plano del barrio, en metros y con los ejes de Godot: +x es el este, -z el norte y +y arriba. La calle de los faroles
corre por z = 0. Lo leen barrio.py (paredes), piso.py (el suelo pintado) y las pruebas."""
OESTE, ESTE, NORTE, SUR = -40., 40., -21.5, 19.5
VEREDA_N, VEREDA_S = (-4.5, -2.6), (2.6, 4.5)      # franjas en z a los costados de la calle principal
ALTO_VEREDA = .04
CALLES = {"faroles": (-40, 40, -4.5, 4.5), "atras": (-40, 40, -21.5, -16.5), "oeste": (-40, -35, -16.5, -4.5), "este": (35, 40, -16.5, -4.5), "callejon": (10, 14, -16.5, -4.5), "pasaje": (-28, -24, 4.5, 19.5)}
# lote: x0, x1, z0, z1
LOTES = {"casa": (-35, -23, -16.5, -4.5), "aiko": (-23, -11, -16.5, -4.5), "kenji": (-11, 0, -16.5, -4.5), "escalera": (0, 10, -16.5, -4.5), "tienda": (14, 24, -16.5, -4.5), "tanque": (24, 35, -16.5, -4.5),
         "obra": (-40, -28, 4.5, 19.5), "mercado": (-24, -4, 4.5, 19.5), "placita": (-4, 10, 4.5, 19.5), "pescaderia": (10, 24, 4.5, 19.5), "departamentos": (24, 40, 4.5, 19.5)}
# por donde va la camioneta: por el lado de los toldos del norte
VUELTA = ((-37.3, -1.45), (37.3, -1.45), (37.3, -19.0), (-37.3, -19.0))
