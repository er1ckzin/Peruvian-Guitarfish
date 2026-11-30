# language: es
Característica: Registro en el mar
  Como pescador artesanal de Chorrillos
  Quiero registrar y comunicar situaciones observadas
  Para conservar información relevante durante mi jornada

  @HU01
  Escenario: AT-HU01-01 – Guardado sin conexión
    Dado que el dispositivo no tiene conexión a internet.
    Cuando el pescador guarda un registro con los datos:
      | Campo | Valor                        |
      | ID    | R001                         |
      | Tipo  | Avistamiento de fauna marina |
    Entonces el sistema conserva localmente el registro R001.
    Y lo identifica como pendiente de sincronización.
    Y existe un único registro con dicho identificador.

  @HU01
  Escenario: AT-HU01-02 – Registro con descripción
    Dado que el pescador está completando un registro.
    Cuando guarda los siguientes datos:
      | Campo       | Valor                        |
      | ID          | R002                         |
      | Tipo        | Avistamiento de fauna marina |
      | Descripción | Presencia de pez guitarra    |
    Entonces el sistema conserva el tipo seleccionado.
    Y la descripción guardada es "Presencia de pez guitarra".

  @HU01
  Escenario: AT-HU01-03 – Registro sin descripción
    Dado que el pescador seleccionó el tipo "Avistamiento de fauna marina".
    Cuando guarda el registro R003 sin descripción.
    Entonces el sistema almacena localmente el registro R003.
    Y conserva vacío el campo de descripción.

  @HU01
  Escenario: AT-HU01-04 – Tipo de situación obligatorio
    Dado que el pescador no ha seleccionado el tipo de situación.
    Cuando intenta guardar el registro R004.
    Entonces el sistema solicita seleccionar el tipo de situación.
    Y no almacena el registro R004.
  
  @HU01
  Escenario: AT-HU01-05 - Persistencia de registros sin conexión
    Dado que el dispositivo no tiene conexión a internet.
    Y existe un registro almacenado localmente con los datos:
      | Campo       | Valor                        |
      | ID          | R101                         |
      | Tipo        | Avistamiento de fauna marina |
      | Descripción | Presencia de pez guitarra    |
      | Estado      | Pendiente de sincronización  |
    Cuando el pescador cierra y vuelve a abrir la aplicación sin conexión.
    Entonces el sistema conserva el registro R101.
    Y mantiene todos sus datos originales.
    Y conserva su estado pendiente de sincronización.
    Y existe un único registro con dicho identificador.


  @HU02
  Escenario: AT-HU02-01 – Captura automática de ubicación
    Dado que el GPS proporciona una ubicación válida.
    Y el dispositivo dispone de los siguientes datos:
      | Campo    | Valor      |
      | Latitud  | -12.1700   |
      | Longitud | -77.0400   |
      | Fecha    | 2026-11-25 |
      | Hora     | 08:30:00   |
    Cuando el pescador guarda el registro R005.
    Entonces el sistema almacena las coordenadas indicadas.
    Y conserva la fecha y hora proporcionadas por el dispositivo.

  @HU02
  Escenario: AT-HU02-02 – GPS no disponible
    Dado que el GPS no proporciona una ubicación válida.
    Y el dispositivo registra los siguientes datos:
      | Campo | Valor      |
      | Fecha | 2026-11-25 |
      | Hora  | 09:15:00   |
    Cuando el pescador guarda el registro R006.
    Entonces el sistema informa que la ubicación no está disponible.
    Y almacena las coordenadas como nulas.
    Y conserva la fecha y hora indicadas.

  @HU03
  Escenario: AT-HU03-01 – Adjunto de fotografía válida
    Dado que el pescador está elaborando el registro R007.
    Cuando adjunta la fotografía válida "evidencia01.jpg".
    Entonces el sistema asocia la fotografía al registro R007.
    Y permite visualizar una vista previa de la imagen.

  @HU03
  Escenario: AT-HU03-02 – Fotografía sin conexión
    Dado que el dispositivo no tiene conexión a internet.
    Cuando el pescador adjunta "evidencia02.jpg" al registro R008.
    Y guarda el registro.
    Entonces el sistema conserva localmente la fotografía.
    Y mantiene su asociación con el registro R008.

  @HU03
  Escenario: AT-HU03-03 – Archivo inválido
    Dado que el pescador está elaborando el registro R009 sin fotografías.
    Cuando intenta adjuntar el archivo "documento.txt".
    Entonces el sistema informa que el archivo de imagen no es válido.
    Y la cantidad de imágenes adjuntas permanece en cero.

  @HU10
  Escenario: AT-HU10-01 – Video dentro del límite
    Dado que el pescador está elaborando el registro R010.
    Cuando adjunta un video con los siguientes datos:
      | Archivo         | Duración en segundos |
      | evidencia01.mp4 | 30                   |
    Entonces el sistema asocia el video al registro R010.
    Y permite visualizarlo.

  @HU10
  Escenario: AT-HU10-02 – Video fuera del límite
    Dado que la duración máxima permitida es de 30 segundos.
    Cuando el pescador intenta adjuntar "evidencia02.mp4" de 31 segundos al registro R011.
    Entonces el sistema informa que el video supera el límite permitido.
    Y no incorpora el archivo al registro.

  @HU10
  Escenario: AT-HU10-03 – Video sin conexión
    Dado que el dispositivo no tiene conexión a internet.
    Cuando el pescador adjunta "evidencia03.mp4" de 20 segundos al registro R012.
    Y guarda el registro.
    Entonces el sistema conserva localmente el video.
    Y mantiene su asociación con el registro R012.

  @HU11
  Escenario: AT-HU11-01 – Recuperación de conexión
    Dado que el dispositivo no tiene conexión a internet.
    Y existen los siguientes registros pendientes:
      | ID   |
      | R013 |
      | R014 |
    Cuando el dispositivo recupera la conexión.
    Entonces el sistema inicia automáticamente la sincronización.
    Y programa el envío de los dos registros pendientes.

  @HU11
  Escenario: AT-HU11-02 – Sincronización exitosa
    Dado que el registro R015 se encuentra en sincronización.
    Cuando el servidor confirma su recepción.
    Entonces el estado del registro cambia a "Sincronizado".
    Y el registro R015 se encuentra disponible en el servidor.

  @HU11
  Escenario: AT-HU11-03 – Interrupción durante el envío
    Dado que el registro R016 se encuentra en sincronización.
    Cuando se interrumpe la conexión antes de la confirmación del servidor.
    Entonces el sistema conserva localmente el registro R016.
    Y mantiene su estado como pendiente.
    Y permite realizar un nuevo intento de sincronización.
