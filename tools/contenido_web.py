#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Actman'
EDITOR = 'Mass Tael Ltd'
ANIO = 1984
REPOSITORIO = 'https://github.com/antxiko/Actman-disassembly'
SHA1 = 'cb48969f27eaebf24c61f651399ec2433d85bcbc'
TAM = 16384
CODIGO = 11161
DATOS = 5223
RUTINAS = 852
INSTRUCCIONES = 5338
COMENTARIOS = 2138


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Actman</em> es un juego de Mass Tael Ltd y ASCII de 1984 para MSX. Todos los derechos sobre el juego siguen siendo '
       'de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Actman</em> is a 1984 Mass Tael Ltd and ASCII game for the MSX. All rights in the game remain with their holders. '
       'This is preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Actman - desensamblado comentado',
        'claim': 'Postes, cables y ratas enjauladas: hay que juntar <b>las piezas de un rompecabezas</b>. Con el premio de '
                 '50.000 puntos conseguido, <b>nueve decorados hechos con seis mitades</b> y una errata en el nombre de ASCII.',
        'ficha': ['<b>ASCII, 1984</b>', 'de <b>Mass Tael Ltd</b>', '<b>16 KB</b>', '<b>MSX</b>', 'Volcado <b>cb48969f...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'Actman - commented disassembly',
        'claim': 'Poles, cables and caged rats: you must put together <b>the pieces of a jigsaw</b>. With the 50,000-point bonus '
                 "achieved, <b>nine layouts made from six halves</b> and a typo in ASCII's own name.",
        'ficha': ['<b>ASCII, 1984</b>', 'by <b>Mass Tael Ltd</b>', '<b>16 KB</b>', '<b>MSX</b>', 'Dump <b>cb48969f...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'poles, cables, weapons and the jigsaw',
   'postes, cables, armas y el rompecabezas'),
  ('THE-ENEMIES.html',
   'LOS-ENEMIGOS.html',
   'The enemies',
   'Los enemigos',
   'six kinds, and how each one moves',
   'seis clases, y c&oacute;mo se mueve cada una'),
  ('THE-SCREENS.html',
   'LAS-PANTALLAS.html',
   'The screens',
   'Las pantallas',
   'nine layouts from six halves',
   'nueve decorados con seis mitades'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'eighteen tunes and noises, in MP3',
   'dieciocho m&uacute;sicas y ruidos, en MP3')],
 [('SECRETS.html',
   'SECRETOS.html',
   'Secrets',
   'Secretos',
   'the missing R and the wrong piece',
   'la R que falta y la pieza equivocada')],
 [('UNDER-THE-HOOD.html', 'POR-DENTRO.html', 'Under the hood', 'Por dentro', 'how it is made', 'c&oacute;mo est&aacute; hecho')]]

VIEJAS = {}

LOGOTIPO = 'pantallas.png'
