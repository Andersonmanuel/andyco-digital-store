# Funciones para clientes — ANDYCO DIGITAL STORE 0.3.1

## Acceso y datos
- Registro, inicio de sesión, cierre de sesión y recuperación de contraseña con Supabase Auth.
- Espacio privado por usuario, persistido en PostgreSQL y protegido con RLS.
- El usuario solo ve su espacio y sus datos.

## Herramientas
- Dashboard con indicadores del espacio del cliente.
- Productos: alta, edición, eliminación y puntuación heurística.
- Creative Studio: copies y flyer PNG cuadrado de plantilla, descarga e historial.
- Funnel Builder: embudo de seis etapas y plantillas guardadas.
- CRM: registro manual de leads y cambio de estado.
- Métricas: CTR, CPC, CPA, ROAS y ganancia estimada a partir de datos manuales.
- Automatizaciones internas: tareas de seguimiento y alertas por bajo ROAS.
- Suscripciones: vista del plan, créditos disponibles e historial de consumo; solicitudes de mejora.

## Créditos y planes
Propuesta comercial inicial:
- Gratis: S/ 0, 10 créditos, hasta 3 productos.
- Emprende: S/ 29, 100 créditos, hasta 20 productos.
- Crecimiento: S/ 79, 500 créditos, hasta 100 productos.
- Business: S/ 149, 1,500 créditos, límite de productos pendiente de política definitiva.

En esta versión, generar una creatividad y guardar una plantilla de embudo consumen 1 crédito cada uno. El servidor valida el saldo y el límite de productos. Los créditos se reinician por mes calendario hasta integrar el ciclo de facturación.

## Aún no habilitado
- Investigación de mercado en vivo y puntuación basada en fuentes verificadas.
- Generación de imágenes mediante OpenAI u otro proveedor externo.
- Envío real de mensajes por WhatsApp.
- Creación, modificación y lectura de campañas Meta Ads.
- Cobros recurrentes, renovaciones, cancelación y activación de planes mediante webhooks.
- Workers programados, conectores ecommerce e invitaciones de equipo.

Los planes pagados no se activan por solicitar una mejora. Antes de vender suscripciones hay que conectar una pasarela y verificar el pago en el backend.
