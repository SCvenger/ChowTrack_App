# language: es
# Documenta en Gherkin las pruebas existentes de backend/UniTest/test_registro_mascota.py.
# Cada escenario está enlazado con su prueba real mediante la etiqueta @pytest:<función>.

Característica: Backend - Registro de mascota
  Como dueño de una mascota
  Quiero registrarla con el asistente de la app
  Para que quede protegida en ChowTrack

  @pytest:test_datos_validos_se_aceptan
  Escenario: Los datos válidos de una mascota se aceptan
    Cuando se ingresa la mascota "Maya", raza "Mestiza", 3 años y teléfono "+59171234567"
    Entonces el nombre, la edad y el teléfono se conservan sin errores

  @pytest:test_registro_exitoso_devuelve_201_y_estado_home
  Escenario: Un registro exitoso responde 201 y deja la mascota en casa
    Dado un usuario autenticado y una base de datos simulada
    Cuando el usuario registra a "Maya"
    Entonces la respuesta es 201 con el estado "home"
    Y en la base de datos la mascota se guarda en estado "home" a nombre del usuario

  @pytest:test_registro_con_telefono_lo_guarda_en_el_perfil
  Escenario: El teléfono del paso 4 se guarda en el perfil del dueño
    Dado un usuario autenticado y una base de datos simulada
    Cuando el usuario registra a "Maya" con el teléfono "+59171234567"
    Entonces el teléfono se guarda en su perfil

  @pytest:test_registro_sin_telefono_no_toca_el_perfil
  Escenario: Sin teléfono no se modifica el perfil del dueño
    Dado un usuario autenticado y una base de datos simulada
    Cuando el usuario registra a "Maya" sin teléfono
    Entonces el perfil no se modifica

  @pytest:test_datos_invalidos_devuelven_422
  Escenario: Un nombre de 1 letra se rechaza sin llegar a la base de datos
    Dado un usuario autenticado y una base de datos simulada
    Cuando el usuario intenta registrar la mascota "M"
    Entonces la respuesta es 422
    Y no se inserta nada en la base de datos

  @pytest:test_si_la_bd_no_inserta_devuelve_500
  Escenario: Si la base de datos no guarda la mascota se responde 500
    Dado un usuario autenticado y una base de datos que no inserta
    Cuando el usuario registra a "Maya"
    Entonces la respuesta es 500 con el error "No se pudo registrar la mascota"
