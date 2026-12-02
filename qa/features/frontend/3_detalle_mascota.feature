# language: es
# Documenta en Gherkin las pruebas existentes de frontend/test/pet_detail_view_test.dart.
# Cada escenario está enlazado con su prueba real mediante la etiqueta @flutter:<nombre>.

Característica: Frontend - Detalle de mascota
  Como dueño de una mascota
  Quiero ver sus datos y la acción que corresponde a su estado
  Para reportarla como perdida o indicar que ya volvió

  @flutter:petdetailview-home-pinta-header-datos-y-accion
  Escenario: Detalle de una mascota que está en casa
    Dado la mascota "Maya", mestiza de 1 año, en estado "home"
    Cuando se abre la pantalla de detalle en un teléfono de 1080 x 2424
    Entonces la pantalla se dibuja sin errores
    Y se ven "Maya", "1 año" y "Salud y carnet veterinario"
    Y la acción disponible es "Reportar como perdida"

  @flutter:petdetailview-lost-pinta-header-datos-y-accion
  Escenario: Detalle de una mascota perdida
    Dado la mascota "Maya", mestiza de 1 año, en estado "lost"
    Cuando se abre la pantalla de detalle en un teléfono de 1080 x 2424
    Entonces la pantalla se dibuja sin errores
    Y se ven "Maya", "1 año" y "Salud y carnet veterinario"
    Y la acción disponible es "Ya está en casa"
