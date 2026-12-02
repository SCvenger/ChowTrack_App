# language: es
# Documenta en Gherkin las pruebas existentes de frontend/test/ux_fixes_test.dart.
# Cada escenario está enlazado con su prueba real mediante la etiqueta @flutter:<nombre>.

Característica: Frontend - Validaciones y accesibilidad
  Como usuario de ChowTrack
  Quiero que la app valide mis datos y se lea con claridad
  Para registrar a mi mascota sin errores y usar la app con cualquier visión

  @flutter:appvalidators-phonebolivia-acepta-el-formato-guardado-en-el-perfil-591
  Escenario: Se acepta el teléfono con el formato guardado en el perfil
    Cuando el usuario ingresa "+591 71234567" o "59171234567"
    Entonces el teléfono es válido

  @flutter:appvalidators-phonebolivia-sigue-aceptando-8-digitos-y-vacio-opcional
  Escenario: Se aceptan 8 dígitos o el campo vacío
    Cuando el usuario ingresa "71234567" o deja el campo vacío
    Entonces el teléfono es válido

  @flutter:appvalidators-phonebolivia-rechaza-numeros-invalidos
  Escenario: Se rechazan números inválidos
    Cuando el usuario ingresa "1234", "+591 1234" o "51234567"
    Entonces se muestra un error de validación

  @flutter:appcolors-readable-cumple-wcag-aa-4-5-1-como-texto-esmeraldgreen-sobre-blanco-y-sobre-su-tinte
  Escenario: El verde de estado se lee bien como texto
    Dado el color verde "esmeraldGreen" en su versión legible
    Cuando se mide su contraste sobre blanco y sobre su propio tinte
    Entonces ambos contrastes son de al menos 4.5 a 1 (WCAG AA)

  @flutter:appcolors-readable-cumple-wcag-aa-4-5-1-como-texto-panicred-sobre-blanco-y-sobre-su-tinte
  Escenario: El rojo de alerta se lee bien como texto
    Dado el color rojo "panicRed" en su versión legible
    Cuando se mide su contraste sobre blanco y sobre su propio tinte
    Entonces ambos contrastes son de al menos 4.5 a 1 (WCAG AA)

  @flutter:appcolors-readable-cumple-wcag-aa-4-5-1-como-texto-alertamber-sobre-blanco-y-sobre-su-tinte
  Escenario: El ámbar de advertencia se lee bien como texto
    Dado el color ámbar "alertAmber" en su versión legible
    Cuando se mide su contraste sobre blanco y sobre su propio tinte
    Entonces ambos contrastes son de al menos 4.5 a 1 (WCAG AA)

  @flutter:appcolors-readable-cumple-wcag-aa-4-5-1-como-texto-trustblue-sobre-blanco-y-sobre-su-tinte
  Escenario: El azul de confianza se lee bien como texto
    Dado el color azul "trustBlue" en su versión legible
    Cuando se mide su contraste sobre blanco y sobre su propio tinte
    Entonces ambos contrastes son de al menos 4.5 a 1 (WCAG AA)

  @flutter:appcolors-readable-cumple-wcag-aa-4-5-1-como-texto-blanco-sobre-el-verde-legible-chip-snackbar-4-5
  Escenario: El texto blanco se lee bien sobre el verde de chips y avisos
    Cuando se mide el contraste del blanco sobre el verde legible
    Entonces el contraste es de al menos 4.5 a 1 (WCAG AA)

  @flutter:progressindicatorr-se-anuncia-como-paso-x-de-y
  Escenario: El indicador del asistente se anuncia a los lectores de pantalla
    Dado el indicador de progreso del registro en el paso 2
    Cuando un lector de pantalla lo recorre
    Entonces se anuncia "Paso 2 de 5"
