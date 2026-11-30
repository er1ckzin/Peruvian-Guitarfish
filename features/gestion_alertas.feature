# language: es
Característica: Gestión de alertas
  Como usuario de Peruvian Guitarfish
  Quiero consultar y gestionar alertas según mi rol
  Para acceder a información organizada y confiable

  @HU04
  Escenario: AT-HU04-01 – Visualización de alertas
    Dado que el personal de fiscalización está autorizado.
    Y existen los siguientes reportes sincronizados:
      | ID   | Naturaleza |
      | A001 | Preliminar |
      | A002 | Preliminar |
      | A003 | Preliminar |
    Cuando el personal de fiscalización accede al dashboard.
    Entonces el sistema muestra las tres alertas.
    Y ninguna se presenta como una infracción confirmada.

  @HU04
  Escenario: AT-HU04-02 – Detalle de una alerta
    Dado que existe una alerta con los siguientes datos:
      | Campo       | Valor                        |
      | ID          | A001                         |
      | Latitud     | -12.1700                     |
      | Longitud    | -77.0400                     |
      | Fecha       | 2026-11-25                   |
      | Hora        | 08:30:00                     |
      | Descripción | Avistamiento de fauna marina |
      | Evidencia   | evidencia01.jpg              |
    Cuando el personal de fiscalización consulta la alerta A001.
    Entonces el sistema muestra los datos indicados.
    Y permite consultar la evidencia asociada.

  @HU04
  Escenario: AT-HU04-03 – Dashboard sin alertas
    Dado que no existen reportes sincronizados.
    Cuando el personal de fiscalización accede al dashboard.
    Entonces el sistema muestra cero alertas.
    Y comunica que no existen alertas disponibles.
  @HU04
  Escenario: AT-HU04-04 - Visualización exclusiva de registros sincronizados
    Dado que el personal de fiscalización está autorizado.
    Y existen los siguientes registros:
      | ID   | Estado                      |
      | R201 | Sincronizado                |
      | R202 | Sincronizado                |
      | R203 | Pendiente de sincronización |
      | R204 | Pendiente de sincronización |
    Cuando el personal de fiscalización accede al dashboard.
    Entonces el sistema muestra únicamente los registros R201 y R202.
    Y no muestra los registros R203 y R204.
    Y la cantidad total de alertas visibles es 2.
    Y todas las alertas visibles son preliminares.

  @HU04
  Escenario: AT-HU04-05 - Acceso de usuario no autorizado
    Dado que el usuario tiene el rol de pescador artesanal.
    Y no dispone de permisos de fiscalización.
    Cuando intenta acceder al dashboard de fiscalización.
    Entonces el sistema deniega el acceso.
    Y muestra un mensaje de acceso no autorizado.
    Y no permite visualizar las alertas.
    Y no expone información restringida.

  @HU05
  Escenario: AT-HU05-01 – Clasificación válida
    Dado que el personal de fiscalización selecciona la alerta A004.
    Cuando guarda la siguiente clasificación:
      | Campo      | Valor        |
      | Categoría  | Fauna marina |
      | Relevancia | Alta         |
    Entonces el sistema conserva la categoría "Fauna marina".
    Y la relevancia "Alta".
    Y muestra la clasificación asociada a la alerta.

  @HU05
  Escenario: AT-HU05-02 – Clasificación incompleta
    Dado que la alerta A005 tiene categoría "Fauna marina".
    Y su relevancia es "Media".
    Cuando el personal de fiscalización intenta guardar:
      | Campo      | Valor             |
      | Categoría  | Situación inusual |
      | Relevancia |                   |
    Entonces el sistema solicita completar los campos obligatorios.
    Y conserva la categoría y relevancia originales.

  @HU05
  Escenario: AT-HU05-03 – Filtro de clasificación
    Dado que existen las siguientes alertas:
      | ID   | Categoría         | Relevancia |
      | A001 | Fauna marina      | Alta       |
      | A002 | Situación inusual | Media      |
      | A003 | Fauna marina      | Baja       |
    Cuando el personal de fiscalización filtra por "Fauna marina" y "Alta".
    Entonces el sistema muestra únicamente la alerta A001.
    Y la cantidad de resultados es uno.

  @HU06
  Escenario: AT-HU06-01 – Consulta del estado actual
    Dado que la alerta A006 tiene el estado "En revisión".
    Cuando el personal de fiscalización consulta su detalle.
    Entonces el sistema muestra el estado "En revisión".

  @HU06
  Escenario: AT-HU06-02 – Consulta del historial
    Dado que la alerta A007 presenta el siguiente historial:
      | Estado      | Fecha      |
      | Nuevo       | 2026-11-23 |
      | En revisión | 2026-11-24 |
      | Cerrado     | 2026-11-25 |
    Cuando el personal de fiscalización consulta el historial.
    Entonces el sistema muestra los tres estados registrados.
    Y conserva sus fechas y orden cronológico.

  @HU06
  Escenario: AT-HU06-03 – Estados desde el dashboard
    Dado que existen alertas con los siguientes estados:
      | ID   | Estado      |
      | A008 | Nuevo       |
      | A009 | En revisión |
      | A010 | Cerrado     |
    Cuando el personal de fiscalización accede al dashboard.
    Entonces el sistema muestra cada alerta con su estado correspondiente.

  @HU07
  Escenario: AT-HU07-01 – Exportación PDF
    Dado que el personal de fiscalización está autorizado para exportar.
    Y selecciona las siguientes alertas:
      | ID   |
      | A001 |
      | A002 |
    Cuando solicita la exportación en formato PDF.
    Entonces el sistema genera un archivo PDF.
    Y el archivo contiene únicamente las alertas seleccionadas.
    Y no incluye información personal no autorizada.

  @HU07
  Escenario: AT-HU07-02 – Exportación Excel
    Dado que el personal de fiscalización está autorizado para exportar.
    Y selecciona las siguientes alertas:
      | ID   |
      | A003 |
      | A004 |
    Cuando solicita la exportación en formato Excel.
    Entonces el sistema genera un archivo XLSX.
    Y el archivo contiene únicamente las alertas seleccionadas.
    Y no incluye información personal no autorizada.

  @HU07
  Escenario: AT-HU07-03 – Exportación sin selección
    Dado que el personal de fiscalización no ha seleccionado alertas.
    Cuando solicita la exportación en formato PDF.
    Entonces el sistema solicita seleccionar al menos un registro.
    Y no genera ningún archivo.

  @HU12
  Escenario: AT-HU12-01 – Actualización válida
    Dado que existe la alerta A011 con estado "Nuevo".
    Y el personal autorizado dispone de los siguientes datos:
      | Campo       | Valor      |
      | Responsable | FISC001    |
      | Fecha       | 2026-11-25 |
    Cuando cambia el estado a "En revisión".
    Entonces el sistema actualiza el estado de A011.
    Y registra el responsable FISC001.
    Y conserva la fecha de modificación indicada.

  @HU12
  Escenario: AT-HU12-02 – Cierre de alerta
    Dado que la alerta A012 tiene el estado "En revisión".
    Y su historial contiene los estados "Nuevo" y "En revisión".
    Cuando el personal autorizado confirma el cierre.
    Entonces el sistema actualiza el estado a "Cerrado".
    Y conserva el siguiente historial:
      | Orden | Estado      |
      | 1     | Nuevo       |
      | 2     | En revisión |
      | 3     | Cerrado     |

  @HU12
  Escenario: AT-HU12-03 – Modificación no autorizada
    Dado que la alerta A013 tiene el estado "Nuevo".
    Y el pescador artesanal no posee permisos de modificación.
    Cuando intenta cambiar el estado a "Cerrado".
    Entonces el sistema deniega la operación.
    Y conserva el estado "Nuevo".

  @HU13
  Escenario: AT-HU13-01 – Consulta por zona
    Dado que existen las siguientes alertas habilitadas para consulta:
      | ID   | Zona              |
      | A014 | Chorrillos        |
      | A015 | Chorrillos        |
      | A016 | Otra zona costera |
    Cuando el pescador artesanal consulta el mapa de Chorrillos.
    Entonces el sistema muestra únicamente las alertas A014 y A015.
    Y la cantidad de alertas visibles es dos.

  @HU13
  Escenario: AT-HU13-02 – Ubicación sensible
    Dado que existe una alerta habilitada con información sensible:
      | Campo     | Valor    |
      | ID        | A017     |
      | Latitud   | -12.1700 |
      | Longitud  | -77.0400 |
      | Identidad | PESC001  |
    Cuando el pescador artesanal consulta la alerta A017.
    Entonces el sistema muestra una ubicación aproximada.
    Y no revela las coordenadas exactas.
    Y no muestra la identidad del autor.

  @HU13
  Escenario: AT-HU13-03 – Zona sin alertas
    Dado que la zona de prueba B no contiene alertas disponibles.
    Cuando el pescador artesanal consulta dicha zona.
    Entonces el sistema muestra cero alertas.
    Y comunica que no existen alertas en la zona seleccionada.
