# Cambios ANDYCO DIGITAL STORE v0.3.1

## Aplicación cliente
- Acceso mediante Supabase Auth: registro, login, logout y recuperación.
- Persistencia privada por cuenta con RLS.
- Catálogo con creación, edición, eliminación y límite por plan.
- Creative Studio con copy, flyer PNG mediante plantilla, descarga e historial.
- Embudos de seis pasos que se guardan como plantillas.
- CRM para registrar leads y actualizar su estado.
- Métricas comerciales con CTR, CPC, CPA, ROAS y rentabilidad estimada.
- Automatizaciones internas para tareas y alertas de bajo rendimiento.
- Pantalla de planes y créditos con solicitudes de mejora.

## Seguridad y límites
- No exponer service_role ni secretos de proveedores en el navegador.
- Las llamadas RPC de créditos y persistencia se ejecutan en PostgreSQL.
- RLS aísla datos por espacio de trabajo.
- Planes pagados requieren verificación de pago desde backend; la solicitud en pantalla no activa el plan.

## Integraciones todavía pendientes
- OpenAI API para investigación avanzada e imágenes.
- WhatsApp Cloud API y webhooks.
- Meta Marketing API.
- Workers y tareas programadas.
- Checkout recurrente, webhooks de pago, renovaciones y cancelaciones.
- Conectores de tienda e invitaciones de equipo.

## Publicación
La carpeta `public/` contiene el cargador de la versión comprimida y los archivos de configuración pública. Cada commit en `main` activa el despliegue automático de Render.
