# language: es
# Documenta en Gherkin las pruebas existentes de backend/UniTest/test_login.py.
# Cada escenario está enlazado con su prueba real mediante la etiqueta @pytest:<función>.
# Estas pruebas validan el esquema UserLoginSchema, no el endpoint completo de login.

Característica: Backend - Inicio de sesión (esquema)
  Como usuario de ChowTrack
  Quiero que mis credenciales se validen antes de iniciar sesión
  Para que un acceso incompleto no llegue al servidor de autenticación

  @pytest:test_login_schema_conserva_las_credenciales_validas
  Escenario: Las credenciales válidas se conservan sin cambios
    Cuando el usuario ingresa "maya@gmail.com" y la contraseña "misterio619"
    Entonces el esquema conserva el correo "maya@gmail.com"
    Y conserva la contraseña "misterio619"

  @pytest:test_login_schema_rechaza_contrasena_vacia
  Escenario: Una contraseña vacía se rechaza
    Cuando el usuario ingresa "maya@gmail.com" con la contraseña vacía
    Entonces se produce un error de validación
