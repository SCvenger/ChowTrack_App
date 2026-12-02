# language: es
# Documenta en Gherkin la prueba existente de frontend/test/widget_test.dart.
# El escenario está enlazado con su prueba real mediante la etiqueta @flutter:<nombre>.

Característica: Frontend - Pantalla de acceso
  Como usuario de ChowTrack
  Quiero ver el formulario de inicio de sesión al abrir la app
  Para entrar con mi cuenta

  @flutter:la-pantalla-de-acceso-muestra-el-formulario-de-inicio-de-sesion
  Escenario: La pantalla de acceso muestra el formulario de inicio de sesión
    Dado que no hay una sesión guardada
    Cuando se abre la pantalla de acceso
    Entonces se ve "Bienvenido de vuelta"
    Y se ve el botón "Iniciar sesión"
    Y hay 2 campos de texto
