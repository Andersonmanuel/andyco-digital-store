# ANDYCO DIGITAL STORE — Contrato inicial de API

Base path: `/api/v1`  
Formato: JSON  
Autenticación: sesión/JWT validado en backend.  
Todos los recursos de negocio operan dentro de la organización activa del usuario; el cliente no puede forzar un `organization_id` arbitrario.

## Productos

- `GET /products` — lista paginada y filtrable.
- `POST /products` — crea ficha de producto.
- `GET /products/:productId` — consulta un producto y su economía unitaria.
- `PATCH /products/:productId` — modifica campos autorizados.
- `POST /products/:productId/assessments` — crea evaluación y guarda factores, evidencia, confianza y versión de metodología.

Ejemplo de petición `POST /products`:

```json
{
  "name": "Botella térmica Urban 1L",
  "category": "Hogar",
  "currency": "PEN",
  "salePrice": 69,
  "productCost": 24,
  "variableFulfillmentCost": 4,
  "stockQuantity": 48,
  "audience": "Personas activas que necesitan mantener bebidas a temperatura",
  "differentiator": "Aislamiento térmico y formato de 1 litro"
}
```

## Creatividades

- `POST /creatives/generate` — genera copy/brief y solicita imagen al proveedor configurado.
- `GET /creatives/:creativeId` — consulta estado y archivos.
- `PATCH /creatives/:creativeId` — edita copy, CTA y estado de revisión.
- `POST /creatives/:creativeId/approve` — aprueba la pieza.

El job de imagen debe responder con `202 Accepted` y `jobId`; no mantener la petición HTTP abierta durante una generación larga.

## Embudos, leads y conversaciones

- `POST /funnels` — crea embudo.
- `GET /funnels/:funnelId` — obtiene etapas y mensajes.
- `POST /leads` — crea lead desde formulario/tienda/manual.
- `GET /leads` — busca y pagina leads.
- `POST /conversations/:conversationId/messages/draft` — prepara respuesta sugerida.
- `POST /conversations/:conversationId/messages/send` — envía solo si el canal, consentimiento, ventana/plantilla, permisos y límites permiten la acción.

## Campañas y métricas

- `POST /campaigns/drafts` — prepara campaña en borrador.
- `POST /campaigns/:campaignId/approval-requests` — pide autorización para ejecutar.
- `POST /approvals/:approvalId/decision` — aprueba/rechaza acción.
- `POST /campaigns/:campaignId/activate` — requiere aprobación válida y límites de gasto.
- `GET /analytics/summary?from=YYYY-MM-DD&to=YYYY-MM-DD` — KPIs agregados.
- `GET /analytics/campaigns/:campaignId` — desglose de métricas.

## Automatizaciones

- `GET /automation-rules` — lista reglas.
- `POST /automation-rules` — crea regla deshabilitada por defecto.
- `PATCH /automation-rules/:ruleId` — modifica configuración.
- `POST /automation-rules/:ruleId/test` — simula un evento sin efectos externos.
- `GET /automation-runs` — consulta ejecuciones y fallos.

## Webhooks

- `GET /webhooks/whatsapp` — verificación inicial del endpoint de WhatsApp, según el protocolo oficial vigente.
- `POST /webhooks/whatsapp` — recibe eventos; verifica firma, valida payload, deduplica e inserta evento antes de encolar procesamiento.
- `POST /webhooks/meta` — recibe cambios y notificaciones permitidas del ecosistema Meta.
- `POST /webhooks/ecommerce/:provider` — recibe pedidos, cambios de pago, reembolsos e inventario del ecommerce conectado.

## Modelo de evento normalizado

```json
{
  "eventId": "provider-event-id",
  "organizationId": "resolved-from-connection",
  "source": "whatsapp",
  "eventType": "message.received",
  "occurredAt": "2026-12-06T12:00:00Z",
  "payload": {}
}
```

`organizationId` se resuelve en backend a partir de una integración verificada; nunca se acepta sin validación desde un webhook público.

## Errores

```json
{
  "error": {
    "code": "APPROVAL_REQUIRED",
    "message": "Esta acción requiere aprobación de un administrador.",
    "requestId": "trace-id"
  }
}
```

Códigos recomendados: `VALIDATION_ERROR`, `UNAUTHORIZED`, `FORBIDDEN`, `NOT_FOUND`, `RATE_LIMITED`, `APPROVAL_REQUIRED`, `INTEGRATION_NOT_CONNECTED`, `PROVIDER_ERROR`, `IDEMPOTENCY_CONFLICT`.


## Suscripciones y facturación

- `GET /billing/plans` — lista planes, precios, límites y créditos disponibles para venta.
- `GET /billing/subscription` — devuelve plan, estado, periodo actual y fecha de renovación de la organización autenticada.
- `POST /billing/checkout-sessions` — crea una sesión de checkout para un `planCode`; responde con URL del proveedor.
- `POST /billing/portal-sessions` — crea un enlace seguro al portal de facturación del proveedor.
- `GET /billing/usage` — entrega consumo de créditos y límites del ciclo.
- `POST /billing/webhooks/:provider` — recibe eventos firmados de pagos/suscripciones; validar firma e idempotencia.
- `POST /internal/usage/consume` — endpoint interno para reservar/consumir créditos por acción, nunca accesible al cliente público.

Ejemplo de respuesta de suscripción:

```json
{
  "planCode": "growth",
  "status": "active",
  "currency": "PEN",
  "amountMonthly": 79,
  "currentPeriodStart": "2026-12-06T00:00:00Z",
  "currentPeriodEnd": "2027-01-06T00:00:00Z",
  "usage": { "creditsIncluded": 500, "creditsUsed": 82, "creditsRemaining": 418 }
}
```

Los valores de ejemplo no representan una suscripción real. El backend es la única fuente autorizada para conceder o revocar funcionalidades.
