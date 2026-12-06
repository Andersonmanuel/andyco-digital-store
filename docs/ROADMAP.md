# ANDYCO DIGITAL STORE — Roadmap de construcción por fases

## Fase 0 — Prototipo local (entregado)

**Objetivo:** validar el flujo de producto y la estructura de interacción antes de pagar integraciones.

- [x] Dashboard de resumen.
- [x] Registro de producto y score heurístico.
- [x] Flyer PNG y copy por plantillas.
- [x] Embudo de seis pasos.
- [x] Simulador local de leads.
- [x] Métricas manuales y rentabilidad estimada.
- [x] Controles de reglas de demostración.

## Fase 1 — Fundación SaaS

- Crear repositorio Git y entorno `development/staging/production`.
- Frontend React + TypeScript + Tailwind.
- Backend Node.js + TypeScript con módulos por dominio.
- Supabase Auth, PostgreSQL, storage privado y políticas RLS.
- Organizaciones, miembros, roles, catálogo y auditoría.
- Catálogo interno de planes, entitlements, suscripción por organización y ledger de créditos.
- Middleware de backend para validar límites de plan y saldo de créditos.
- Tests unitarios e integración; validación de aislamiento multi-tenant.

**Salida:** una cuenta real puede registrarse, crear una organización, persistir productos y consultar su plan/límites con seguridad.

## Fase 2 — Inteligencia y creatividad con IA

- Adaptador de proveedor de texto e imagen.
- Análisis de fotos y fichas de producto.
- Research con fuentes, URLs, fecha y confianza.
- Puntuación versionada y explicable.
- Creative Studio con plantillas/formats, generador de texto e imagen, editor y exportación.
- Sistema de créditos y seguimiento de costos de IA.

**Salida:** fichas y creatividades se generan con proveedor real, se guardan y se pueden revisar.

## Fase 3 — CRM, WhatsApp y embudos

- Webhook oficial de WhatsApp.
- Verificación de firma, deduplicación, normalización e idempotencia.
- Leads, conversaciones, mensajes, plantillas y estados.
- Bandeja de atención y bot con contexto del catálogo.
- Reglas de consentimiento, opt-out, límites y escalamiento a humano.
- Automatizaciones mediante workers y cola.

**Salida:** una consulta real puede entrar por WhatsApp, convertirse en lead y seguir un flujo controlado.

## Fase 4 — Meta Ads y analítica

- OAuth/autorizar cuentas y permisos necesarios.
- Importar campañas y Ads Insights.
- Crear borradores y creatividades asociadas.
- Presupuestos y aprobaciones antes de ejecutar.
- Medición de eventos de tienda y pedidos.
- Dashboard por campaña, producto y creatividad.
- Diagnóstico basado en resultados reales y ventanas de atribución explícitas.

**Salida:** ANDYCO DIGITAL STORE puede vincular inversión publicitaria, pedidos e ingresos con advertencias de atribución.

## Fase 5 — Automatización avanzada y ecommerce

- Conector inicial a la plataforma ecommerce seleccionada.
- Eventos de pedido, pago, envío, reembolso y stock.
- Flujos de carrito abandonado y posventa bajo permisos del canal.
- Reglas editables y monitor de trabajos.
- Límites de gasto, rate limits y aprobación escalonada.

**Salida:** ciclo comercial con eventos de tienda, adquisición, atención y posventa.

## Fase 6 — Cobros recurrentes y lanzamiento comercial

- Checkout alojado y suscripciones recurrentes con proveedor seleccionado.
- Facturación, comprobantes, webhooks firmados y conciliación de eventos.
- Estados de suscripción, renovaciones, pagos fallidos, periodo de gracia y cancelación.
- Portal de cliente para actualizar medio de pago y gestionar la suscripción.
- Multiusuario y permisos completos.
- Panel de administración del SaaS.
- Onboarding y plantillas por industria.
- Exportaciones, eliminación de datos y política de retención.
- Observabilidad, backups, respuesta a incidentes y soporte.

**Salida:** primera versión comercial lista para clientes piloto con cobros recurrentes reales, suscripciones y control de acceso basado en entitlements.

## Priorización técnica

No desarrollar primero un autopiloto que publique o gaste. Desarrollar primero la base de datos, trazabilidad, controles de permiso, límites y medición. Las acciones automáticas se habilitan gradualmente cuando los flujos han pasado pruebas en modo simulación.
