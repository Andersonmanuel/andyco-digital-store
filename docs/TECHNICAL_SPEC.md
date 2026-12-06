# ANDYCO DIGITAL STORE — Especificación técnica

**Versión del documento:** 0.1  
**Fecha:** 6 de diciembre de 2026  
**Producto:** SaaS web + asistente conversacional para ecommerce físico

## 1. Visión y objetivo

ANDYCO DIGITAL STORE convierte la ficha de un producto físico en un plan de comercialización medible. La plataforma debe mantener una única fuente de verdad para producto, economía unitaria, creatividades, campañas, embudos, contactos, pedidos y resultados.

El sistema no debe declarar que un producto es “ganador” sin datos. Debe distinguir entre:

1. **Hipótesis:** datos introducidos por el usuario o inferidos por IA.
2. **Evidencia:** precios, reseñas, tendencias, competencia y datos externos con URL, fecha y método de captura.
3. **Resultados propios:** impresiones, clics, conversaciones, pedidos, devoluciones, costos y margen observados.

La puntuación inicial es un priorizador de pruebas, no una promesa de rentabilidad.

## 2. Usuarios y permisos

| Rol | Permisos principales |
|---|---|
| Owner | Configura organización, pagos, integraciones, miembros y políticas |
| Admin | Gestiona productos, campañas, embudos, automatizaciones y métricas |
| Marketer | Crea creatividades, embudos y borradores de campañas |
| Operator | Atiende conversaciones y actualiza leads/pedidos |
| Analyst | Consulta datos y exporta informes, sin ejecutar campañas |

Todas las consultas se filtran por `organization_id`. No se confía únicamente en ocultar controles del frontend: los permisos se comprueban en el backend y en la base de datos.

## 3. Módulos de producto

### 3.1 Workspace y dashboard
- KPIs: ingresos atribuidos, inversión, pedidos, ROAS, CPA y ganancia estimada.
- Filtros por organización, tienda, producto, campaña y periodo.
- Alertas basadas en umbrales configurables.
- Estado de integraciones y tareas fallidas.

### 3.2 Product Intelligence
- Ficha: nombre, categoría, SKU, costo, precio, stock, costo logístico, costo de preparación, devolución estimada y URL de producto.
- Audiencia, problema, beneficios, diferenciación y restricciones de envío.
- Investigación asistida con evidencias y fecha de consulta.
- Score configurable con factores individuales y confianza de los datos.
- Historial de evaluaciones para comparar cambios.

### 3.3 Creative Studio
- Brief de marca y producto.
- Variantes para feed 1:1, vertical 4:5, Stories/Reels 9:16 y formatos horizontales.
- Copy: hook, problema, beneficio, prueba, oferta y CTA.
- Exportación PNG/JPG; archivo editable o plantilla en una fase posterior.
- Versionado, feedback, estado borrador/aprobado/publicado y vínculo a campaña.

### 3.4 Funnel Builder y bot
- Embudos configurables por fuente, producto y objetivo.
- Etapas: nuevo lead, contacto, calificado, propuesta, checkout, compra, posventa y perdido.
- Mensajes de plantilla y respuestas generadas con IA sujetas a políticas.
- Bandeja de conversaciones y registro de consentimiento, opt-out y canal.
- Simulación de flujo antes de activarlo en producción.

### 3.5 Ads Manager
- Conexión autorizada a cuentas publicitarias.
- Borradores de campaña, anuncios y conjuntos de anuncios.
- Sincronización de Insights y gasto.
- Control de límites diarios y totales.
- Aprobación antes de crear, activar, editar presupuesto o publicar.

### 3.6 Metrics & Profit
- Integrar gasto, impresiones, alcance, clics, visitas, leads, compras, ingresos, reembolsos y costos.
- Desgloses por producto, creatividad, anuncio y canal.
- Ganancia estimada separando costo de producto, logística, comisiones, devoluciones, publicidad y gastos adicionales.
- Comparación por ventanas temporales y cohortes.

### 3.7 Automation Center
- Constructor evento → condiciones → acción.
- Cola, reintentos, idempotencia, deduplicación y dead-letter queue.
- Horario permitido, rate limits y límites por canal.
- Auditoría de quién activó o aprobó una acción.

## 4. Puntuación inicial de oportunidad

La primera versión del score utiliza ponderaciones editables:

| Factor | Peso | Cómo se evalúa |
|---|---:|---|
| Demanda | 20% | Evidencia de búsquedas, ventas, consultas o tendencia |
| Margen de contribución | 20% | Precio menos costo y costos variables por pedido |
| Competencia | 15% | Intensidad competitiva y diferenciación disponible |
| Diferenciación | 15% | Beneficio claro y difícil de comparar solo por precio |
| Logística | 10% | Peso, tamaño, fragilidad, cobertura y devoluciones |
| Potencial creativo | 10% | Demostrabilidad visual, ángulos y claridad del beneficio |
| Tendencia | 10% | Señales recientes con fecha y fuente |

Fórmula: `score = Σ (factor_normalizado × peso)`. Cada factor se expresa entre 0 y 100.

Reglas de confianza:
- Si no existe evidencia externa para una variable, marcar `user_estimate` y bajar la confianza del score.
- Mostrar los factores por separado, no solo el total.
- Si el margen de contribución es cero o negativo, impedir recomendar una campaña de escalado.
- La categoría “oportunidad prometedora” significa “priorizar prueba”, no “producto ganador confirmado”.

## 5. Economía unitaria

- `gross_margin = sale_price - product_cost`
- `contribution_before_ads = sale_price - product_cost - variable_fulfillment_cost - payment_fee - expected_return_cost`
- `break_even_cpa = contribution_before_ads`
- `break_even_roas = sale_price / contribution_before_ads`, solo si la contribución es positiva.
- `net_profit = attributed_revenue - product_costs - fulfillment_costs - payment_fees - ad_spend - refunds - other_variable_costs - allocated_fixed_costs`

El sistema debe documentar si usa ingresos brutos o netos de devoluciones y qué método de atribución utiliza. Un ROAS positivo no implica rentabilidad.

## 6. Arquitectura objetivo

### Frontend
- React + TypeScript + Vite (o Next.js si se decide que SEO y páginas públicas son parte central del producto).
- Tailwind CSS y un sistema de componentes accesible.
- TanStack Query para datos remotos y Zod para validación de formularios.
- Recharts para cuadros y tendencias.

### Backend
- Node.js + TypeScript + NestJS (módulos por dominio).
- API REST versionada `/api/v1`.
- Proveedor de IA detrás de interfaces `TextGenerationProvider`, `ImageGenerationProvider` y `ProductResearchProvider`.
- BullMQ + Redis para tareas asíncronas, reintentos y programación.
- Webhooks para WhatsApp y Meta.

### Datos e infraestructura
- PostgreSQL gestionado (Supabase como primera opción), Supabase Auth y Storage.
- RLS para aislar organizaciones.
- Secretos en el backend/secret manager; nunca en variables `VITE_*` ni en el bundle del navegador.
- S3-compatible storage para activos generados y fotos de productos.
- Logs estructurados, monitorización, alertas, backups y migraciones versionadas.

### Integraciones
- OpenAI API: investigación asistida, copy y generación/edición de imagen, encapsulada mediante adaptadores del servidor.
- WhatsApp Business Platform Cloud API: mensajes, plantillas, recepción de webhooks y estados de entrega.
- Meta Marketing API: campañas y Ads Insights bajo permisos de la cuenta publicitaria.
- Ecommerce: primera integración por definir; diseñar adaptadores para eventos de pedido, inventario, pago y reembolso.

## 7. Arquitectura lógica

```text
React Web App / Chatbot UI
          |
          v
       API Gateway
          |
   Auth + RBAC + Tenant Context
          |
   +------+-------------------+
   |                          |
   v                          v
Domain Services            Webhook Ingress
   |                          |
   +-------- PostgreSQL -------+
   |                          |
   v                          v
AI Provider Adapters       Event Bus / Queue
   |                          |
   +-------- Workers ----------+
              |
       WhatsApp / Meta Ads /
       Ecommerce / Storage
```

## 8. Reglas de automatización y aprobación

La meta es una operación con alta automatización, pero con límites explícitos:

**Puede ejecutarse automáticamente** cuando la regla está habilitada y dentro de los permisos: etiquetar un lead, registrar un evento, preparar un borrador, generar una recomendación, actualizar un dashboard, avisar al equipo o programar un recordatorio permitido.

**Necesita control adicional**: enviar mensajes a contactos, activar plantillas, publicar anuncios, cambiar presupuestos, crear audiencias, aplicar descuentos, confirmar reembolsos o modificar datos sensibles.

Para acciones de gasto publicitario: requerir aprobación humana, cuenta autorizada, presupuesto máximo diario, presupuesto máximo total, periodo de campaña, registro de aprobación y botón de pausa.

Para mensajería: registrar consentimiento, respetar las reglas vigentes del canal, gestionar bajas/opt-out, limitar frecuencia, guardar plantillas aprobadas y detener secuencias cuando el usuario responde o se opone.

## 9. Seguridad y privacidad

- Multi-tenancy aplicado en backend y PostgreSQL RLS.
- RBAC por organización y mínimo privilegio.
- Cifrado en tránsito y almacenamiento gestionado con controles de acceso.
- No guardar tokens de Meta/WhatsApp/OpenAI en el frontend.
- Verificar firma de webhooks sobre el cuerpo original de la petición.
- Validar `state` en OAuth y rotar tokens según la política del proveedor.
- Idempotencia para eventos y llamadas que pueden duplicarse.
- Rate limiting y protección contra replay.
- Auditoría de accesos, exportaciones, cambios de presupuesto y acciones automáticas.
- Exportación y eliminación de datos por organización según política de retención y obligaciones legales.

## 10. Criterios de aceptación del producto

1. Un usuario puede crear una organización y solo ve sus propios datos.
2. Se puede crear y editar una ficha de producto con costos completos.
3. El motor muestra score, factores, evidencia y nivel de confianza.
4. Se puede generar, revisar y descargar una creatividad.
5. El embudo permite editar etapas y probar una conversación simulada.
6. Un lead real entrante se registra una sola vez aunque el webhook se reintente.
7. Las métricas separan ingresos, gasto, costos variables, devoluciones y ganancia estimada.
8. Ninguna campaña puede activarse ni subir presupuesto sin aprobación, límite válido y registro auditable.
9. Las credenciales nunca aparecen en respuestas del frontend ni en logs.
10. Los errores de un flujo se reintentan con límite y terminan en una cola de fallos inspeccionable.

## 11. Lo que el MVP actual demuestra

El archivo `index.html` implementa un prototipo local de interfaz y flujos: catálogo, score heurístico, flyer PNG, copy, funnel de seis pasos, simulador de leads, métricas manuales y toggles de reglas. No hay backend, IA externa, datos de mercado en vivo, autenticación ni conexiones oficiales. Consultar `README.md` antes de interpretar los indicadores de demostración.


## 12. Suscripciones, planes y monetización

ANDYCO DIGITAL STORE se comercializará mediante suscripciones mensuales por organización (workspace), con límites de funcionalidades y créditos de consumo. Precios y cupos iniciales de validación, expresados en soles peruanos (PEN):

| Plan | Precio mensual propuesto | Créditos por ciclo | Límite de productos | Tiendas | Usuarios |
|---|---:|---:|---:|---:|---:|
| Gratis | S/ 0 | 10 | 3 | 0 conexiones | 1 |
| Emprende | S/ 29 | 100 | 20 | 1 | 1 |
| Crecimiento | S/ 79 | 500 | 100 | 2 | 3 |
| Business | S/ 149 | 1,500 | Sin límite definido* | 5 | 10 |

*El uso ilimitado estará sujeto a políticas de uso razonable, seguridad, capacidad y costos. Los precios son hipótesis comerciales para el piloto; validarlos mediante entrevistas, costos reales por generación y pruebas de conversión antes de publicarlos como tarifas definitivas.*

### Créditos y límites
- Definir un catálogo versionado de acciones y su costo en créditos (análisis, generación de copy, imagen, variantes y otras tareas de IA).
- Descontar créditos en el backend al aceptar un trabajo, con idempotencia para evitar dobles consumos.
- Mostrar antes de ejecutar el costo estimado y el saldo disponible.
- Reiniciar el cupo incluido al comenzar cada ciclo; la propuesta inicial no acumula créditos no utilizados.
- Permitir paquetes adicionales de créditos en una fase posterior.
- Los límites de productos, usuarios, tiendas y automatizaciones se validan siempre en el servidor. Ocultar un botón en frontend no constituye control de acceso.

### Ciclo de suscripción
- Estados: `trialing`, `active`, `past_due`, `cancel_at_period_end`, `canceled`, `incomplete` y `expired`.
- Renovación automática mensual mientras no exista cancelación válida.
- Upgrades/downgrades sujetos a reglas de prorrateo y a la capacidad de la pasarela seleccionada.
- Pago fallido: reintentos y periodo de gracia configurable; después, pasar a acceso limitado/sólo lectura y conservar datos conforme a la política de retención publicada.
- Cancelación: mantener acceso hasta el fin del periodo pagado, salvo obligación contractual distinta; comunicar claramente fecha y efecto.
- Guardar comprobantes, eventos del proveedor y cambios de plan para soporte y auditoría.

### Seguridad de facturación
- El proveedor de pagos se integra solo desde el backend. No almacenar números de tarjeta ni CVV.
- Verificar firma de webhooks, deduplicar eventos y comprobar el estado con el proveedor antes de conceder entitlements.
- Asociar customer/subscription del proveedor a una organización, nunca confiar en el `organization_id` enviado por el cliente.
- Separar el catálogo interno de planes de los identificadores de precio del proveedor.
- El prototipo local sólo simula la selección del plan; no crea pagos ni suscripciones reales.
