# language: es

Característica: HU01 - Registro de situaciones sin conexión

  Como pescador artesanal de Chorrillos
  Quiero registrar situaciones observadas sin conexión a internet
  Para no perder la información durante mi jornada

  @HU01
  Escenario: AT-HU01-01 - Guardado sin conexión
    Dado que el dispositivo no tiene conexión a internet.
    Cuando el pescador guarda un registro con los datos:
      | Campo | Valor                         |
      | ID    | R001                          |
      | Tipo  | Avistamiento de fauna marina  |
    Entonces el sistema conserva localmente el registro R001.
    Y lo identifica como pendiente de sincronización.
    Y existe un único registro con dicho identificador.

  @HU01
  Escenario: AT-HU01-02 - Registro con descripción
    Dado que el pescador está completando un registro.
    Cuando guarda los siguientes datos:
      | Campo       | Valor                        |
      | ID          | R002                         |
      | Tipo        | Avistamiento de fauna marina |
      | Descripción | Presencia de pez guitarra    |
    Entonces el sistema conserva el tipo seleccionado.
    Y la descripción guardada es "Presencia de pez guitarra".

  @HU01
  Escenario: AT-HU01-03 - Registro sin descripción
    Dado que el pescador seleccionó el tipo "Avistamiento de fauna marina".
    Cuando guarda el registro R003 sin descripción.
    Entonces el sistema almacena localmente el registro R003.
    Y conserva vacío el campo de descripción.

  @HU01
  Escenario: AT-HU01-04 - Tipo de situación obligatorio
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
