# Peruvian Guitarfish

Trabajo Final de Ingeniería de Requisitos · UPC · Grupo 51

Prototipo en español para registrar situaciones en el mar de Chorrillos (HU01) y consultar alertas preliminares en fiscalización (HU04).

## Ejecutar

Con Node.js 20.19+ o 22.12+ y npm:

```sh
npm ci
npm run dev
```

Para usar la PWA y verificar su funcionamiento sin internet, compila y abre la URL de vista previa una vez en línea para que se instale el service worker. En un servidor remoto se requiere HTTPS.

```sh
npm run build
npm run preview
```

## Demostración

1. En Pescador artesanal, pulsa **En línea** para simular la desconexión.
2. Selecciona un tipo y guarda. Puedes añadir una descripción ficticia o adjuntar fotos y videos de hasta 30 segundos. La ubicación inicial es simulada. El botón **Obtener ubicación GPS** solicita permiso para capturar coordenadas reales.
3. Comprueba el estado pendiente en **Historial** y cambia a **Fiscalización pesquera**.
4. Pulsa **Sin conexión** para restablecer la conexión simulada. El reporte aparece como alerta preliminar. Abre la fila o el marcador para consultar el detalle.

La sincronización se simula dentro del mismo navegador y origen mediante IndexedDB. La posición de los marcadores es ilustrativa. Cada envío tiene un UUID y las operaciones de guardado y sincronización son idempotentes por identificador.

## Pruebas de aceptación

```sh
npx playwright install chromium
npm run build
npm test
```

Con Microsoft Edge instalado, puedes usar la variable de entorno PW_CHANNEL con valor msedge. La suite contiene los siete escenarios solicitados y comprueba una recarga con el navegador realmente desconectado.

