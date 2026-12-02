# language: es
# Documenta en Gherkin las pruebas existentes de backend/UniTest/test_1_logica_pura.py.
# Cada escenario está enlazado con su prueba real mediante la etiqueta @pytest:<función>.


Característica: Backend - Lógica pura (distancia, regla de 1 hora, SIFT)
  Como sistema de ChowTrack
  Quiero que los cálculos base sean correctos
  Para mostrar en el mapa las mascotas correctas e identificar narices

  @pytest:test_haversine_mismo_punto_es_cero
  Escenario: La distancia entre un punto y sí mismo es cero
    Dado las coordenadas de la plaza de Cochabamba (-17.3895, -66.1568)
    Cuando se calcula la distancia Haversine hacia ese mismo punto
    Entonces la distancia es 0 metros

  @pytest:test_haversine_un_grado_de_latitud_son_111_km
  Escenario: Un grado de latitud equivale a unos 111 km
    Dado las coordenadas de la plaza de Cochabamba
    Cuando se calcula la distancia hasta un punto 1 grado de latitud más al norte
    Entonces la distancia es 111 195 metros con un margen de 500 metros

  @pytest:test_haversine_es_simetrica
  Escenario: La distancia de ida es igual a la de vuelta
    Dado dos puntos de Cochabamba
    Cuando se calcula la distancia de A a B y de B a A
    Entonces ambas distancias son iguales

  @pytest:test_haversine_mascota_cercana_dentro_del_radio_de_5km
  Escenario: Una mascota cercana queda dentro del radio de 5 km
    Dado el usuario en la plaza de Cochabamba
    Y una mascota a unos 1,1 km al norte
    Cuando se calcula la distancia entre ambos
    Entonces la distancia es menor a 5000 metros

  @pytest:test_hace_10_minutos_esta_dentro_de_la_hora
  Escenario: Una mascota que volvió a casa hace 10 minutos sigue visible
    Dado una mascota cuyo último registro fue hace 10 minutos
    Cuando se aplica la regla de 1 hora del pin verde
    Entonces la mascota se considera dentro de la última hora

  @pytest:test_hace_2_horas_ya_no_se_muestra
  Escenario: Una mascota que volvió a casa hace 2 horas ya no se muestra
    Dado una mascota cuyo último registro fue hace 2 horas
    Cuando se aplica la regla de 1 hora del pin verde
    Entonces la mascota queda fuera de la última hora

  @pytest:test_justo_una_hora_es_el_limite_incluido
  Escenario: Exactamente 1 hora es el límite y se incluye
    Dado una mascota cuyo último registro fue hace exactamente 1 hora
    Cuando se aplica la regla de 1 hora del pin verde
    Entonces la mascota todavía se considera dentro de la última hora

  @pytest:test_acepta_sufijo_Z_de_supabase
  Escenario: Se acepta la fecha con sufijo Z que envía Supabase
    Dado la fecha "2026-10-07T11:30:00Z" y la hora actual 12:00 UTC
    Cuando se aplica la regla de 1 hora del pin verde
    Entonces la fecha se interpreta correctamente y está dentro de la hora

  @pytest:test_timestamp_sin_zona_horaria_se_asume_utc
  Escenario: Una fecha sin zona horaria se interpreta como UTC
    Dado la fecha "2026-10-07T11:30:00" sin zona horaria
    Cuando se aplica la regla de 1 hora del pin verde
    Entonces se asume UTC y la fecha está dentro de la hora

  @pytest:test_timestamp_invalido_devuelve_false
  Esquema del escenario: Una fecha inválida no rompe el mapa
    Dado el valor de fecha <valor>
    Cuando se aplica la regla de 1 hora del pin verde
    Entonces el resultado es falso y no se produce ningún error

    Ejemplos:
      | valor        |
      | None         |
      | vacío        |
      | no-es-fecha  |
      | 2026-99-99   |

  @pytest:test_serializar_y_deserializar_huella_no_pierde_datos
  Escenario: Guardar y recuperar una huella nasal no pierde datos
    Dado una huella con 50 puntos clave y 50 descriptores SIFT
    Cuando se convierte a texto y se vuelve a leer
    Entonces el resultado es un texto
    Y los puntos clave y descriptores recuperados son idénticos a los originales

  @pytest:test_matching_sin_descriptores_devuelve_lista_vacia
  Escenario: Comparar sin descriptores no devuelve coincidencias
    Dado dos huellas sin descriptores
    Cuando se buscan coincidencias con FLANN
    Entonces se obtiene una lista vacía

  @pytest:test_matching_con_pocos_matches_da_score_cero
  Escenario: Con muy pocas coincidencias el puntaje es cero
    Dado una huella con un único descriptor
    Cuando se compara consigo misma con verificación geométrica
    Entonces el puntaje es 0.0
    Y no hay coincidencias geométricas válidas

  @pytest:test_misma_huella_supera_umbral_y_distinta_no
  Escenario: La misma nariz supera el umbral y una nariz distinta no
    Dado una huella sintética de 300 puntos
    Y la misma huella desplazada 20 píxeles, como una foto movida
    Y otra huella completamente distinta
    Cuando se comparan con verificación geométrica
    Entonces la misma huella obtiene un puntaje mayor al umbral 2.2015
    Y la huella distinta obtiene un puntaje menor al umbral
