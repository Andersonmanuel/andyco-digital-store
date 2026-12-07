# ANDYCO DIGITAL STORE — v0.3.2

## Añadido
- Panel real de integraciones con Google Gemini, WhatsApp Business Cloud API, Meta Ads y selección de plataforma ecommerce.
- Edge Function `andyco-integrations`, con validación de sesión Supabase y allowlist del administrador de plataforma.
- Gemini Interactions API para generar copies y embudos con control de créditos.
- Webhook de WhatsApp con verificación GET, validación HMAC SHA-256 y persistencia de mensajes entrantes.
- Prueba de envío de una sola plantilla de WhatsApp, exigiendo confirmación explícita de consentimiento.
- Consulta de cuenta e insights Meta Ads en modo solo lectura.
- Registro de eventos de integración protegido con RLS.

## Seguridad
- Las claves de Gemini, WhatsApp y Meta se guardan en Supabase Edge Function Secrets, no en el cliente.
- La conexión maestra está limitada al administrador de la plataforma.
- No se implementan OpenAI, respuestas automáticas de WhatsApp, envíos masivos, escritura de campañas Meta ni conectores ecommerce en esta versión.

## Configuración externa pendiente
- Añadir `GEMINI_API_KEY` en Supabase.
- Añadir credenciales de WhatsApp y Meta y configurar el callback en Meta Developers.
- Elegir Shopify, WooCommerce, VTEX u otra plataforma para el conector ecommerce.