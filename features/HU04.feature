# language: es
Característica: HU04 - Visualizar alertas en un dashboard
  Como personal de fiscalización pesquera
  Quiero visualizar los registros en un dashboard
  Para revisar las situaciones reportadas

  @HU04
  Escenario: AT-HU04-01 - Visualización de alertas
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
  Escenario: AT-HU04-02 - Detalle de una alerta
    Dado que existe una alerta con los siguientes datos:
      | Campo       | Valor                        |
      | ID          | A001                         |
      | Latitud     |                     -12.1700 |
      | Longitud    |                     -77.0400 |
      | Fecha       |                   2026-11-25 |
      | Hora        |                     08:30:00 |
      | Descripción | Avistamiento de fauna marina |
      | Evidencia   | evidencia01.jpg              |
    Cuando el personal de fiscalización consulta la alerta A001.
    Entonces el sistema muestra los datos indicados.
    Y permite consultar la evidencia asociada.

  @HU04
  Escenario: AT-HU04-03 - Dashboard sin alertas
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

    
