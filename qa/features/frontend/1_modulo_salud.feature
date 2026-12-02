# language: es
# Documenta en Gherkin las pruebas existentes de frontend/test/health_module_test.dart.
# Cada escenario está enlazado con su prueba real mediante la etiqueta @flutter:<nombre>,
# donde <nombre> es el nombre completo de la prueba (grupo + prueba) sin tildes,
# en minúsculas y con guiones.

Característica: Frontend - Módulo Salud
  Como dueño de una mascota
  Quiero ver el carnet veterinario en un formato claro
  Para entender las fechas, pesos y alertas sin errores

  @flutter:healthformat-fechas-simples-no-se-corren-de-dia-por-zona-horaria
  Escenario: Una fecha simple no se corre de día por la zona horaria
    Cuando se muestra la fecha "2026-10-01"
    Entonces se ve "1 oct 2026"

  @flutter:healthformat-dias-restantes
  Escenario: Texto de días restantes para un vencimiento
    Cuando faltan 0, 5, -12 y -1 días
    Entonces se ve "Vence hoy", "Vence en 5 días", "Venció hace 12 días" y "Venció ayer"

  @flutter:healthformat-numeros-con-coma-decimal-y-sin-ceros-sobrantes
  Escenario: Los números usan coma decimal y no muestran ceros sobrantes
    Cuando se muestran los pesos 12.5 y 12.0
    Entonces se ve "12,5" y "12"

  @flutter:healthformat-fecha-hora-para-la-api-incluye-la-zona-del-dispositivo
  Escenario: La fecha y hora enviada a la API incluye la zona horaria
    Cuando se prepara para la API la fecha 20/10/2026 a las 10:00
    Entonces el texto es "2026-10-20T10:00:00" seguido de la zona del dispositivo

  @flutter:healthformat-edad-desde-meses
  Escenario: La edad se muestra en años y meses
    Cuando la mascota tiene 27 meses
    Entonces se ve "2 años y 3 meses"
    Y con 12 meses se ve "1 año"

  @flutter:contratos-json-guia-del-backend-seccion-4-2-healthsummary
  Escenario: La app interpreta el resumen de salud que envía el backend
    Dado el JSON del resumen de salud de "Maya" según la guía del backend
    Cuando la app lo convierte en su modelo
    Entonces las alergias son "Pollo"
    Y el peso entero 12 se interpreta como 12.0
    Y el único recordatorio figura como vencido
    Y hay 4 vacunas y 0 documentos

  @flutter:contratos-json-guia-del-backend-seccion-4-2-healthshare
  Escenario: La app interpreta el enlace compartido del carnet
    Dado el JSON de un enlace compartido activo
    Cuando la app lo convierte en su modelo
    Entonces el enlace del carnet termina en "/carnet"
    Y el enlace figura como activo

  @flutter:healthformview-crear-valida-obligatorios-y-envia-solo-campos-con-valor
  Escenario: Al crear un registro se envían solo los campos completados
    Dado el formulario de salud con Motivo obligatorio, Veterinario/a y Costo
    Cuando el usuario escribe el motivo "Vómitos" y el costo "150,5" y guarda
    Entonces se envía solo el motivo "Vómitos" y el costo 150.5

  @flutter:healthformview-crear-sin-obligatorio-no-envia-y-muestra-el-error
  Escenario: Sin el campo obligatorio no se envía el formulario
    Dado el formulario de salud vacío
    Cuando el usuario guarda sin completar el motivo
    Entonces no se envía nada
    Y se muestra "Este campo es obligatorio"

  @flutter:healthformview-editar-envia-solo-lo-que-cambio-null-si-se-vacio
  Escenario: Al editar se envía solo lo que cambió
    Dado un registro con motivo "Control", veterinario "Dr. Pérez" y costo 100
    Cuando el usuario borra el veterinario y guarda
    Entonces se envía solo el veterinario con valor nulo
