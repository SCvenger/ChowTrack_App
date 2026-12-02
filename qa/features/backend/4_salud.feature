# language: es
# Documenta en Gherkin las pruebas existentes de backend/UniTest/test_4_salud.py.
# Cada escenario está enlazado con su prueba real mediante la etiqueta @pytest:<función>.
# En los esquemas, las filas de Ejemplos siguen el mismo orden que los parámetros de la prueba.
# Fecha de referencia de las pruebas de lógica: 13/10/2026.

Característica: Backend - Módulo Salud (carnet veterinario)
  Como dueño de una mascota
  Quiero llevar su carnet veterinario con alertas correctas
  Para no olvidar vacunas, desparasitaciones ni citas

  # ── Lógica de vencimientos y recordatorios ────────────────────────────────

  @pytest:test_due_status
  Esquema del escenario: Estado de vencimiento según la próxima fecha
    Dado que hoy es 13/10/2026
    Cuando la próxima dosis <vence>
    Entonces el estado es "<estado>" (<dias>)

    Ejemplos:
      | vence                 | estado      | dias                 |
      | no tiene fecha        | no_due_date | sin días restantes   |
      | vence el 2026-10-01   | overdue     | -12 días restantes   |
      | vence el 2026-10-13   | due_soon    | 0 días restantes     |
      | vence el 2026-11-12   | due_soon    | 30 días restantes    |
      | vence el 2026-11-13   | up_to_date  | 31 días restantes    |

  @pytest:test_hoy_en_bolivia_es_un_dia_antes_a_las_2am_utc
  Escenario: A las 2:00 UTC en Bolivia todavía es el día anterior
    Dado la hora 14/10/2026 02:00 UTC
    Cuando se calcula la fecha actual en Bolivia
    Entonces la fecha es 13/10/2026

  @pytest:test_datetime_sin_zona_se_asume_bolivia
  Escenario: Una fecha y hora sin zona horaria se asume en hora de Bolivia
    Dado la fecha y hora 20/10/2026 09:30 sin zona horaria
    Cuando se completa la zona horaria
    Entonces el desfase es de -4 horas

  @pytest:test_vacuna_renovada_queda_superseded_y_no_genera_alerta
  Escenario: Una vacuna renovada no genera alerta
    Dado una antirrábica aplicada en 2025 que venció el 01/09/2026
    Y una antirrábica nueva aplicada el 05/09/2026
    Cuando se calcula el estado de las vacunas
    Entonces la vacuna antigua queda como "superseded"
    Y la nueva queda "up_to_date"
    Y el estado general es "up_to_date"

  @pytest:test_vacunas_other_se_agrupan_por_nombre_sin_tildes_ni_mayusculas
  Escenario: Las vacunas de tipo "other" se agrupan por nombre sin importar tildes ni mayúsculas
    Dado una vacuna "Giardia" de 2025 y otra "  GIÁRDIA " de 2026
    Cuando se buscan los registros vigentes
    Entonces solo se considera vigente la de 2026

  @pytest:test_desparasitacion_both_solo_renueva_el_aspecto_que_cubre
  Escenario: Una desparasitación interna no reemplaza a una que cubría ambos tipos
    Dado una desparasitación interna y externa de mayo
    Y una desparasitación solo interna de septiembre
    Cuando se buscan los registros vigentes
    Entonces ambas siguen vigentes

  @pytest:test_estado_global_toma_el_peor
  Escenario: El estado general toma el peor de los registros
    Dado registros "up_to_date", "overdue" y "superseded"
    Cuando se calcula el estado general
    Entonces el estado es "overdue"
    Y sin registros el estado es "no_records"
    Y un registro sin fecha de vencimiento cuenta como "up_to_date"

  @pytest:test_medicamento_activo
  Esquema del escenario: Un medicamento está activo solo dentro de sus fechas
    Dado que hoy es 13/10/2026
    Cuando el medicamento empieza el <inicio> y <fin>
    Entonces el medicamento <activo>

    Ejemplos:
      | inicio     | fin                     | activo         |
      | 2026-10-01 | no tiene fecha de fin   | está activo    |
      | 2026-10-01 | termina el 2026-10-13   | está activo    |
      | 2026-10-01 | termina el 2026-10-12   | no está activo |
      | 2026-10-20 | no tiene fecha de fin   | no está activo |

  @pytest:test_recordatorios_incluyen_vencidos_proximos_y_citas
  Escenario: Los recordatorios incluyen lo vencido y las citas programadas
    Dado una vacuna vencida hace 12 días y otra que vence en 2027
    Y una cita programada en 7 días y otra cancelada
    Cuando se generan los recordatorios
    Entonces aparecen solo la vacuna vencida y la cita programada
    Y la vacuna figura como vencida con -12 días
    Y la cita figura con 7 días restantes

  @pytest:test_edad_en_meses
  Escenario: Cálculo de la edad en meses
    Dado que hoy es 13/10/2026
    Cuando la mascota nació el 14/10/2024
    Entonces tiene 23 meses
    Y si nació el 13/10/2024 tiene 24 meses
    Y sin fecha de nacimiento la edad queda vacía

  @pytest:test_detecta_tipo_por_firma
  Esquema del escenario: El tipo de archivo se detecta por su contenido y no por su extensión
    Cuando se analiza un archivo que empieza con la firma de <archivo>
    Entonces el tipo detectado es <tipo>

    Ejemplos:
      | archivo | tipo                     |
      | JPEG    | image/jpeg               |
      | PNG     | image/png                |
      | PDF     | application/pdf          |
      | HTML    | ninguno (no se permite)  |

  # ── Validación de datos ───────────────────────────────────────────────────

  @pytest:test_vacuna_no_puede_aplicarse_en_el_futuro
  Escenario: Una vacuna no puede registrarse con fecha futura
    Cuando se registra una antirrábica aplicada dentro de 5 días
    Entonces se produce un error de validación

  @pytest:test_refuerzo_debe_ser_posterior_a_la_aplicacion
  Escenario: El refuerzo debe ser posterior a la aplicación
    Cuando se registra una vacuna aplicada el 10/01/2026 con refuerzo el 01/01/2026
    Entonces se produce un error de validación

  @pytest:test_patch_no_acepta_null_en_campos_obligatorios
  Escenario: Al editar no se puede vaciar un campo obligatorio
    Cuando se edita una vacuna dejando el nombre vacío
    Entonces se produce un error de validación
    Pero sí se puede quitar la fecha de refuerzo, que es opcional

  @pytest:test_tipo_de_vacuna_invalido
  Escenario: Se rechaza un tipo de vacuna que no existe
    Cuando se registra una vacuna de tipo "covid"
    Entonces se produce un error de validación

  @pytest:test_alergias_se_limpian_y_deduplican
  Escenario: Las alergias se limpian y no se repiten
    Cuando se guardan las alergias " Pollo ", "pollo", "" y "Penicilina"
    Entonces quedan solo "Pollo" y "Penicilina"

  @pytest:test_cita_sin_zona_horaria_se_guarda_con_offset_bolivia
  Escenario: Una cita sin zona horaria se guarda con la zona de Bolivia
    Cuando se agenda una cita para el 20/10/2026 a las 10:00 sin zona horaria
    Entonces se guarda como "2026-10-20T10:00:00-04:00"

  # ── Endpoints con base de datos en memoria ────────────────────────────────

  @pytest:test_mascota_de_otro_usuario_da_404
  Escenario: No se puede ver la salud de una mascota de otro usuario
    Dado un usuario autenticado y la mascota "Rex" de otro usuario
    Cuando consulta las vacunas de "Rex"
    Entonces la respuesta es 404 con "pet_not_found"

  @pytest:test_pet_id_invalido_da_404_no_500
  Escenario: Un identificador de mascota mal formado da 404 y no un error interno
    Cuando el usuario consulta la salud de la mascota "no-es-uuid"
    Entonces la respuesta es 404

  @pytest:test_crud_vacuna_con_estado_de_vencimiento
  Escenario: Crear, renovar, editar y eliminar una vacuna
    Dado la mascota "Maya" del usuario
    Cuando registra una antirrábica cuyo refuerzo vence en 10 días
    Entonces la respuesta es 201 con el estado "due_soon" y 10 días restantes
    Cuando registra una antirrábica nueva aplicada hoy
    Entonces la vacuna anterior queda como "superseded"
    Cuando edita la vacuna anterior con el lote "L-123"
    Entonces la respuesta es 200 con el lote actualizado
    Cuando elimina la vacuna
    Entonces la respuesta es 204
    Y eliminarla otra vez da 404

  @pytest:test_patch_vacio_da_400
  Escenario: Una edición sin cambios se rechaza
    Dado una vacuna registrada
    Cuando el usuario la edita sin enviar ningún campo
    Entonces la respuesta es 400 con "empty_update"

  @pytest:test_perfil_por_defecto_y_upsert
  Escenario: El perfil de salud tiene valores por defecto y se puede guardar
    Cuando el usuario consulta el perfil de una mascota sin datos
    Entonces el perfil figura como no registrado y con sexo "unknown"
    Cuando guarda sexo, fecha de nacimiento y alergias
    Entonces la respuesta es 200
    Y el perfil figura como registrado y con la edad calculada

  @pytest:test_medicamento_con_consulta_de_otra_mascota_da_422
  Escenario: Un medicamento no puede vincularse a una consulta inexistente
    Cuando el usuario registra "Amoxicilina" vinculada a una consulta que no es de su mascota
    Entonces la respuesta es 422 con "visit_not_found"

  @pytest:test_resumen_con_recordatorios_y_contadores
  Escenario: El resumen de salud reúne estado, peso, citas y recordatorios
    Dado una antirrábica vencida hace 35 días
    Y un peso de 12,5 kg medido hoy
    Y el medicamento "Omeprazol" iniciado hoy
    Y una cita de "Refuerzo" en 2 días
    Cuando el usuario consulta el resumen de salud
    Entonces el estado de vacunación es "overdue"
    Y el último peso es 12,5 kg
    Y la próxima cita es "Refuerzo"
    Y hay 1 medicamento activo
    Y los recordatorios son la vacuna y la cita
    Y los recordatorios generales del usuario son 2, el primero vencido

  @pytest:test_documento_formato_no_permitido_da_415
  Escenario: Se rechaza subir un documento con formato no permitido
    Cuando el usuario sube un archivo HTML como documento
    Entonces la respuesta es 415

  @pytest:test_documento_png_se_sube_y_devuelve_url_firmada
  Escenario: Subir y eliminar un documento PNG
    Cuando el usuario sube una imagen PNG del carnet físico
    Entonces la respuesta es 201 con tipo "image/png" y un enlace firmado
    Y el archivo queda guardado en el almacenamiento
    Cuando elimina el documento
    Entonces la respuesta es 204
    Y el archivo se borra del almacenamiento

  @pytest:test_compartir_carnet_publico_revocar_y_expirar
  Escenario: Compartir el carnet público, revocarlo y que expire
    Dado una alergia registrada con el texto "<script>alert(1)</script>"
    Cuando el usuario crea un enlace para compartir válido por 2 horas
    Entonces el enlace está activo y apunta al carnet
    Y el carnet público muestra a "Maya" sin revelar el dueño
    Y la página del carnet muestra el texto escapado, sin ejecutar el script
    Cuando el usuario revoca el enlace
    Entonces el carnet y su página responden 404
    Cuando se crea otro enlace y su fecha de expiración ya pasó
    Entonces el carnet responde 404

  @pytest:test_token_inexistente_da_404
  Escenario: Un enlace de carnet inexistente da 404
    Cuando alguien abre un carnet compartido con un token que no existe
    Entonces la respuesta es 404
