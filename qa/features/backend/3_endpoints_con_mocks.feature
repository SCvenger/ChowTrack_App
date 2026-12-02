# language: es
# Documenta en Gherkin las pruebas existentes de backend/UniTest/test_3_con_mocks.py.
# Cada escenario está enlazado con su prueba real mediante la etiqueta @pytest:<función>.
# Supabase se reemplaza por una base de datos simulada (FakeSupabase, en conftest.py).

Característica: Backend - Endpoints con Supabase simulado
  Como dueño de una mascota en ChowTrack
  Quiero que las mascotas y el mapa respondan según las reglas del sistema
  Para encontrar a mi mascota si se pierde

  Antecedentes:
    Dado un usuario autenticado
    Y una base de datos simulada con datos de prueba

  @pytest:test_lista_de_mascotas_sin_duplicados
  Escenario: La lista de mis mascotas no repite mascotas
    Dado que la base de datos devuelve la mascota p1 tres veces, una por cada foto nasal, y la mascota p2
    Cuando el usuario consulta GET /pets/
    Entonces la respuesta es 200
    Y la lista contiene solo p1 y p2, una vez cada una

  @pytest:test_lista_vacia_si_el_usuario_no_tiene_mascotas
  Escenario: Un usuario sin mascotas recibe una lista vacía
    Dado que el usuario no tiene mascotas registradas
    Cuando el usuario consulta GET /pets/
    Entonces la respuesta es 200 con una lista vacía

  @pytest:test_mascota_inexistente_devuelve_404
  Escenario: Consultar una mascota que no existe devuelve 404
    Cuando el usuario consulta GET /pets/no-existe
    Entonces la respuesta es 404 con el error "Mascota no encontrada"

  @pytest:test_crear_mascota_inicia_en_home_y_guarda_telefono
  Escenario: Una mascota nueva empieza en casa y se guarda el teléfono
    Cuando el usuario registra a "Firulais" con el teléfono "+59171234567"
    Entonces la respuesta es 201
    Y la mascota queda en estado "home"
    Y el teléfono se guarda en el perfil del usuario

  @pytest:test_crear_mascota_falla_si_la_bd_no_inserta
  Escenario: Si la base de datos no guarda la mascota se responde un error controlado
    Dado que la base de datos no inserta la mascota
    Cuando el usuario registra a "Firulais"
    Entonces la respuesta es 500 con el error "No se pudo registrar la mascota"

  @pytest:test_marcar_como_perdida_guarda_coordenadas
  Escenario: Presionar "PERDÍ A MI MASCOTA" guarda la ubicación
    Dado que la mascota p1 pertenece al usuario
    Cuando el usuario cambia su estado a "lost" en (-17.3895, -66.1568)
    Entonces la respuesta es 200 con el estado "lost"
    Y a la base de datos se envían el estado, la latitud, la longitud y la hora del reporte

  @pytest:test_volver_a_home_sella_hora_y_conserva_coordenadas
  Escenario: Marcar que la mascota volvió a casa inicia la ventana de 1 hora
    Dado que la mascota p1 pertenece al usuario
    Cuando el usuario cambia su estado a "home"
    Entonces la respuesta es 200
    Y se guarda la hora del cambio para el pin verde
    Pero no se borra la última ubicación conocida

  @pytest:test_no_puede_cambiar_estado_de_mascota_ajena
  Escenario: Un usuario no puede cambiar el estado de una mascota ajena
    Dado que la mascota no pertenece al usuario
    Cuando el usuario intenta cambiar su estado a "lost"
    Entonces la respuesta es 404
    Y no se envía ninguna actualización a la base de datos

  @pytest:test_estado_invalido_es_rechazado_antes_de_llegar_a_la_bd
  Escenario: Un estado inválido se rechaza antes de llegar a la base de datos
    Dado que la mascota p1 pertenece al usuario
    Cuando el usuario intenta cambiar su estado a "robado"
    Entonces la respuesta es 422
    Y no se envía ninguna actualización a la base de datos

  @pytest:test_mapa_muestra_perdidas_aunque_sean_antiguas
  Escenario: El mapa muestra las mascotas perdidas aunque el reporte sea antiguo
    Dado una mascota perdida reportada hace 3 días en Cochabamba
    Cuando el usuario consulta el mapa con radio de 5 km
    Entonces la mascota perdida aparece en el mapa

  @pytest:test_mapa_muestra_home_recuperada_hace_menos_de_1_hora
  Escenario: El mapa muestra el pin verde de una mascota recuperada hace menos de 1 hora
    Dado una mascota que volvió a casa hace 20 minutos
    Cuando el usuario consulta el mapa con radio de 5 km
    Entonces la mascota aparece en el mapa

  @pytest:test_mapa_oculta_home_recuperada_hace_mas_de_1_hora
  Escenario: El mapa oculta una mascota recuperada hace más de 1 hora
    Dado una mascota que volvió a casa hace 90 minutos
    Cuando el usuario consulta el mapa con radio de 5 km
    Entonces el mapa no muestra ninguna mascota

  @pytest:test_mapa_excluye_mascotas_fuera_del_radio
  Escenario: El mapa excluye las mascotas fuera del radio de 5 km
    Dado una mascota perdida en la plaza de Cochabamba
    Y otra mascota perdida en Quillacollo, a unos 13 km
    Cuando el usuario consulta el mapa con radio de 5 km desde la plaza
    Entonces solo aparece la mascota cercana

  @pytest:test_mapa_marca_si_la_mascota_es_propia
  Escenario: El mapa indica cuáles mascotas son del usuario
    Dado una mascota perdida del usuario y otra mascota perdida de otro usuario
    Cuando el usuario consulta el mapa
    Entonces su mascota aparece marcada como propia y la otra no

  @pytest:test_mapa_rechaza_coordenadas_invalidas
  Escenario: El mapa rechaza coordenadas inválidas
    Cuando el usuario consulta el mapa con latitud 200
    Entonces la respuesta es 422
