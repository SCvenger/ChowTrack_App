# language: es
# Documenta en Gherkin las pruebas existentes de backend/UniTest/test_2_validacion_datos.py.
# Cada escenario está enlazado con su prueba real mediante la etiqueta @pytest:<función>.

Característica: Backend - Validación de datos de entrada
  Como backend de ChowTrack
  Quiero rechazar los datos inválidos antes de que lleguen a la base de datos
  Para que solo se guarde información correcta

  @pytest:test_telefono_boliviano_valido
  Esquema del escenario: Se aceptan teléfonos celulares bolivianos válidos
    Dado una mascota llamada "Firulais"
    Cuando se registra con el teléfono "<telefono>"
    Entonces el teléfono se acepta tal como se envió

    Ejemplos:
      | telefono      |
      | +59171234567  |
      | +591 71234567 |
      | +59161234567  |
      | +59181234567  |

  @pytest:test_telefono_boliviano_invalido
  Esquema del escenario: Se rechazan teléfonos que no son celulares bolivianos
    Dado una mascota llamada "Firulais"
    Cuando se registra con el teléfono "<telefono>"
    Entonces se produce un error de validación (<motivo>)

    Ejemplos:
      | telefono      | motivo                   |
      | 71234567      | sin código de país       |
      | +59151234567  | empieza con 5            |
      | +5917123456   | le falta un dígito       |
      | +591712345678 | le sobra un dígito       |
      | +54 71234567  | código de Argentina      |
      | +591 7123abcd | contiene letras          |

  @pytest:test_longitud_del_nombre
  Esquema del escenario: El nombre de la mascota debe tener entre 2 y 50 caracteres
    Dado un nombre de <longitud>
    Cuando se registra la mascota
    Entonces el nombre <resultado>

    Ejemplos:
      | longitud      | resultado                       |
      | 1 carácter    | se rechaza con error de validación |
      | 2 caracteres  | se acepta                       |
      | 50 caracteres | se acepta                       |
      | 51 caracteres | se rechaza con error de validación |

  @pytest:test_rango_de_edad
  Esquema del escenario: La edad de la mascota debe estar entre 0 y 30 años
    Dado una mascota llamada "Luna"
    Cuando se registra con una edad de <edad> años
    Entonces la edad <resultado>

    Ejemplos:
      | edad | resultado                          |
      | -1   | se rechaza con error de validación |
      | 0    | se acepta                          |
      | 30   | se acepta                          |
      | 31   | se rechaza con error de validación |

  @pytest:test_campos_opcionales_pueden_omitirse
  Escenario: Raza, edad y teléfono son opcionales
    Dado una mascota con solo el nombre "Rocky"
    Cuando se registra la mascota
    Entonces la raza, la edad y el teléfono quedan vacíos sin producir errores

  @pytest:test_estados_permitidos
  Esquema del escenario: Se aceptan los estados válidos de una mascota
    Cuando se cambia el estado de la mascota a "<estado>"
    Entonces el estado se acepta

    Ejemplos:
      | estado |
      | home   |
      | lost   |
      | found  |

  @pytest:test_estados_no_permitidos
  Esquema del escenario: Se rechazan los estados que no existen
    Cuando se cambia el estado de la mascota a "<estado>"
    Entonces se produce un error de validación

    Ejemplos:
      | estado  |
      | perdido |
      | LOST    |
      | deleted |
      | (vacío) |

  @pytest:test_coordenadas_fuera_de_rango_se_rechazan
  Esquema del escenario: Se rechazan coordenadas fuera del rango geográfico
    Dado una mascota marcada como perdida
    Cuando se envía la latitud <lat> y la longitud <lng>
    Entonces se produce un error de validación

    Ejemplos:
      | lat   | lng    |
      | -90.1 | 0      |
      | 90.1  | 0      |
      | 0     | -180.1 |
      | 0     | 180.1  |

  @pytest:test_marcar_perdida_con_coordenadas_de_cochabamba
  Escenario: Se acepta marcar una mascota como perdida en Cochabamba
    Cuando se marca la mascota como perdida en (-17.3895, -66.1568)
    Entonces la latitud y la longitud se conservan exactamente

  @pytest:test_registro_valido
  Escenario: Un registro de usuario con datos correctos se acepta
    Cuando un usuario se registra con "dueno@chowtrack.com" y una contraseña de 6 caracteres
    Entonces el registro se acepta con ese correo

  @pytest:test_registro_invalido
  Esquema del escenario: Un registro de usuario con datos incorrectos se rechaza
    Cuando un usuario se registra con el correo "<correo>" y la contraseña "<contrasena>"
    Entonces se produce un error de validación (<motivo>)

    Ejemplos:
      | correo              | contrasena | motivo                         |
      | no-es-un-email      | 123456     | correo mal formado             |
      | dueno@chowtrack.com | 12345      | contraseña de menos de 6 caracteres |
