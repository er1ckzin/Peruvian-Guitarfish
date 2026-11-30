# language: es
Característica: Requisitos no funcionales
  Como usuario de Peruvian Guitarfish
  Quiero disponer de una plataforma confiable, sencilla y segura
  Para registrar y consultar información adecuadamente

  @RNF01
  Escenario: AT-RNF01-01 – Cantidad de interacciones
    Dado que el participante dispone del formulario de registro abierto.
    Cuando selecciona el tipo de situación.
    Y adjunta una fotografía.
    Y guarda el registro.
    Entonces el registro se almacena correctamente.
    Y la cantidad de interacciones realizadas no supera cinco.

  @RNF01
  Escenario: AT-RNF01-02 – Tiempo de registro
    Dado que el participante inicia una tarea de registro básico.
    Cuando completa correctamente el registro.
    Entonces el sistema almacena la información.
    Y el tiempo transcurrido es inferior a 60 segundos.

  @RNF01
  Escenario: AT-RNF01-03 – Dimensiones de controles
    Dado que se evalúa la interfaz móvil del formulario.
    Cuando se inspeccionan los siguientes controles:
      | Control    | Ancho mínimo CSS | Alto mínimo CSS |
      | Tipo       | 48               | 48              |
      | Fotografía | 48               | 48              |
      | Guardar    | 48               | 48              |
    Entonces cada control cumple las dimensiones mínimas indicadas.

  @RNF01
  Escenario: AT-RNF01-04 – Tasa de éxito sin asistencia
    Dado que se organiza una prueba de usabilidad con:
      | Parámetro                   | Valor |
      | Participantes               | 7     |
      | Tasa mínima de éxito        | 70 %  |
      | Registros correctos mínimos | 5     |
    Cuando los participantes realizan la tarea sin asistencia.
    Entonces al menos cinco participantes completan correctamente el registro.
    Y la tasa de éxito es igual o superior al 70 %.

  @RNF02
  Escenario: AT-RNF02-01 – Persistencia de registros
    Dado que el dispositivo no dispone de conexión a internet.
    Y contiene los siguientes registros almacenados localmente:
      | ID   |
      | R101 |
      | R102 |
      | R103 |
    Cuando el usuario cierra y vuelve a abrir la aplicación.
    Entonces los tres registros permanecen disponibles.
    Y el porcentaje de conservación es del 100 %.

  @RNF02
  Escenario: AT-RNF02-02 – Interrupción de conexión
    Dado que existen los siguientes registros pendientes:
      | ID   |
      | R104 |
      | R105 |
      | R106 |
    Cuando se inicia la sincronización.
    Y se interrumpe la conexión antes de la confirmación del servidor.
    Entonces los tres registros permanecen almacenados localmente.
    Y se conservan para un nuevo intento.
    Y la cantidad de registros perdidos es cero.
    Y el porcentaje de conservación es del 100 %.

  @RNF03
  Escenario: AT-RNF03-01 – Integridad de campos
    Dado que existe un registro con los siguientes datos originales:
      | Campo       | Valor                        |
      | ID          | R107                         |
      | Latitud     | -12.1700                     |
      | Longitud    | -77.0400                     |
      | Fecha       | 2026-11-25                   |
      | Hora        | 08:30:00                     |
      | Tipo        | Fauna marina                 |
      | Descripción | Avistamiento de pez guitarra |
    Cuando finaliza la sincronización del registro.
    Entonces los siete campos recibidos coinciden con los originales.
    Y el porcentaje de integridad es del 100 %.

  @RNF03
  Escenario: AT-RNF03-02 – Integridad de evidencias
    Dado que existen los siguientes archivos preparados para su envío:
      | Archivo     |
      | foto01.jpg  |
      | video01.mp4 |
    Y se calcula el hash SHA-256 de cada archivo antes de transmitirlo.
    Cuando finaliza la sincronización de las evidencias.
    Entonces el servidor recibe los dos archivos.
    Y el hash de cada archivo recibido coincide con el hash original.
    Y la cantidad de archivos alterados es cero.

  @RNF03
  Escenario: AT-RNF03-03 – Prevención de duplicados
    Dado que el servidor recibió el registro R108.
    Y el dispositivo no recibió la confirmación correspondiente.
    Cuando el dispositivo reintenta el envío del registro R108.
    Entonces existe un único registro R108 en el servidor.
    Y la cantidad de registros duplicados es cero.

  @RNF03
  Escenario: AT-RNF03-04 – Modificación no autorizada
    Dado que el registro R109 contiene la descripción "Avistamiento de fauna".
    Y el usuario no posee permisos de modificación.
    Cuando intenta sustituir la descripción por "Texto alterado".
    Entonces el sistema deniega la operación.
    Y conserva la descripción original.

  @RNF04
  Escenario: AT-RNF04-01 – Protección de identidad
    Dado que existe un registro asociado a datos personales simulados:
      | Campo          | Valor             |
      | ID del reporte | R110              |
      | Nombre         | Usuario de prueba |
      | Teléfono       | 000000000         |
      | ID del autor   | PESC002           |
    Cuando se genera el reporte destinado a ser compartido.
    Entonces el sistema excluye el nombre del autor.
    Y excluye su teléfono e identificador personal.
    Y la cantidad de datos personales expuestos es cero.

  @RNF04
  Escenario: AT-RNF04-02 – Transmisión cifrada
    Dado que existen los siguientes reportes pendientes:
      | ID   |
      | R111 |
      | R112 |
      | R113 |
    Cuando el sistema transmite los tres reportes al servidor.
    Y se inspeccionan las comunicaciones realizadas.
    Entonces las tres transmisiones utilizan un canal cifrado.
    Y la cantidad de transmisiones sin cifrado es cero.
    Y el porcentaje de transmisiones cifradas es del 100 %.

  @RNF04
  Escenario: AT-RNF04-03 – Control de acceso
    Dado que el usuario tiene el rol "Pescador artesanal".
    Y no posee permisos para los siguientes recursos:
      | Recurso                    |
      | Dashboard de fiscalización |
      | Exportación administrativa |
      | Actualización de estado    |
    Cuando intenta acceder a cada recurso restringido.
    Entonces el sistema deniega los tres intentos.
    Y la cantidad de accesos no autorizados exitosos es cero.

  @RNF04
  Escenario: AT-RNF04-04 – Protección de coordenadas
    Dado que existen las siguientes alertas con ubicaciones sensibles:
      | ID   |
      | A018 |
      | A019 |
    Cuando el pescador artesanal consulta las alertas mediante el mapa.
    Entonces el sistema muestra ubicaciones aproximadas.
    Y no revela las coordenadas exactas de ninguna alerta sensible.
    Y la cantidad de coordenadas sensibles expuestas es cero.
