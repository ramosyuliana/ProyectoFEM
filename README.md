# ProyectoFEM

## Envío de códigos OTP por WhatsApp (Evolution API)

Los códigos de firma (actualización de datos y préstamos) se envían por WhatsApp con
[Evolution API v2](https://doc.evolution-api.com/v2), que corre en Docker.

1. **Claves locales** (no se suben a git):
   - `evolution-api/.env` ← copia de `evolution-api/.env.example`
   - `backend/fem/fem-local.properties` ← copia de `backend/fem/fem-local.properties.example`
   - `AUTHENTICATION_API_KEY` (Evolution) y `fem.whatsapp.evolution.apikey` (backend) deben ser iguales.
2. **Levantar Evolution:** en `evolution-api/` ejecutar `docker compose up -d` (queda en el puerto 8080).
3. **Levantar el backend** (puerto 8081) con `fem.whatsapp.modo=evolution`.
4. **Vincular el número del fondo:** en la app, como Responsable, *Módulo 4 › Conexión WhatsApp ›
   Generar código QR*, y escanearlo desde WhatsApp › Dispositivos vinculados. Con *Enviar mensaje
   de prueba* se confirma que llega.

Sin WhatsApp disponible se usa `fem.whatsapp.modo=simulado`: el código queda en el log del servidor y
se muestra en pantalla (plan B permitido por el taller).

Los celulares se guardan con 10 dígitos; el indicativo `57` se agrega solo al enviar.
