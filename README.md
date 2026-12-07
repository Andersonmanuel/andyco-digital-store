# ANDYCO DIGITAL STORE — AI Commerce Platform

**Versión:** ANDYCO DIGITAL STORE 0.3.2
**Fecha:** 7 de diciembre de 2026
**Tipo:** Frontend web con autenticación y persistencia multiusuario mediante Supabase (requiere configuración del proyecto)

ANDYCO DIGITAL STORE es una plataforma SaaS + bot para ecommerce físico. Reúne evaluación de productos, generación de flyers y contenido, embudos de venta, automatizaciones y métricas. El modelo comercial previsto funciona mediante planes mensuales con límites de herramientas y créditos de uso.

## 1. Configuración obligatoria para clientes

Esta versión requiere un proyecto Supabase antes de habilitar el acceso de clientes. Sigue `docs/SUPABASE_SETUP_PASO_A_PASO.md` y ejecuta `docs/SUPABASE_SETUP.sql`. Completa `public/config.js` con Project URL y anon/publishable key. No uses la clave `service_role` en el navegador.

## 2. Ejecutar la aplicación


1. Aplica el paquete de actualización `andyco-digital-store-v0.3.1-update.zip` sobre tu carpeta local existente, conservando las rutas.
2. Abre la carpeta `andyco-digital-store`.
3. Para probar localmente, sirve la carpeta con un servidor estático sencillo (por ejemplo `npx serve .`) y abre la dirección local; así funcionarán las rutas relativas a `config.js`.
4. Crea una cuenta desde la pantalla de acceso.
5. Registra productos, genera y guarda creatividades, guarda embudos, registra leads y guarda métricas.

No requiere Node.js ni instalación de paquetes. Para habilitar el acceso de clientes sí requiere un proyecto Supabase, ejecutar la migración y configurar la URL y la clave pública (anon/publishable).

## 3. Funcionalidades de cliente en 0.3.1

- Dashboard de resumen y catálogo de productos físicos.
- Evaluación heurística de oportunidad y margen preliminar.
- Generación de copy y composición visual de flyer con descarga PNG 1080 × 1080.
- Embudo de seis pasos, plantillas guardables y registro manual de leads en CRM.
- Registro manual de métricas: CTR, CPC, CPA, ROAS y ganancia estimada.
- Registro/inicio de sesión, sesión persistente y recuperación de contraseña con Supabase Auth.
- Espacio privado por usuario; estado de productos, creatividades, embudos, leads, métricas y reglas guardado en PostgreSQL/Supabase.
- Límites de productos validados también en la base de datos según el plan activo.
- Biblioteca de copies/briefs creativos; CRM de leads con estados y tareas internas de seguimiento creadas por reglas; alertas internas de revisión cuando el ROAS guardado es inferior a 1.0x.
- Descuento de créditos validado en PostgreSQL al generar una creatividad o guardar una plantilla de embudo; uso mensual por calendario hasta integrar facturación recurrente.
- Solicitudes de mejora de plan registradas en base de datos; el plan no se activa sin validación de pago.

## 4. Planes y precios propuestos

| Plan | Precio mensual | Créditos/ciclo | Productos | Tiendas previstas | Usuarios previstos |
|---|---:|---:|---:|---:|---:|
| Gratis | S/ 0 | 10 | 3 | 0 conectadas | 1 |
| Emprende | S/ 29 | 100 | 20 | 1 | 1 |
| Crecimiento | S/ 79 | 500 | 100 | 2 | 3 |
| Business | S/ 149 | 1,500 | Sin límite definido* | 5 | 10 |

*Los conectores de tienda y las invitaciones de equipo todavía no están habilitados; las cantidades son límites objetivo. Uso razonable sujeto a políticas y capacidad. Son precios iniciales de hipótesis comercial; ajustar tras medir costos de IA, pasarela de pagos, almacenamiento, soporte y conversión.*

Los créditos deberán cubrir tareas costosas como análisis avanzado y generación de imágenes. En esta versión, generar una creatividad y guardar una plantilla de embudo consumen 1 crédito cada una; las demás herramientas descritas no consumen créditos todavía. Los créditos incluidos se reinician al inicio del ciclo y, en la propuesta inicial, no se acumulan.

## 5. Límites importantes

La persistencia de cliente y autenticación funcionan después de configurar Supabase. La primera versión guarda el contenido del espacio de trabajo en una fila JSONB con RLS; una versión posterior normalizará las entidades principales. La puntuación del producto es heurística y no representa datos de mercado verificados.

No incluye aún generación de imagen con IA externa, investigación en vivo, envío real por WhatsApp, campañas Meta, automatizaciones de fondo ni checkout recurrente. Las solicitudes de mejora de plan quedan registradas pero no cobran ni activan planes. Los datos de demo ya no se cargan automáticamente en la experiencia de cliente.

## 6. Arquitectura actual y arquitectura objetivo

**Implementado en esta versión:** frontend estático HTML/CSS/JavaScript publicado en Render; Supabase Auth; PostgreSQL/Supabase RPC; aislamiento multiusuario con RLS; persistencia del espacio de trabajo como JSONB; descuento de créditos en el servidor para generación creativa y guardado de embudos.

**Arquitectura objetivo por fases:** frontend React + TypeScript + Tailwind; backend Node.js + TypeScript (NestJS o Edge Functions); PostgreSQL/Supabase, Storage privado y RLS; procesamiento Redis + BullMQ; adaptadores de IA; WhatsApp Business Platform; Meta Marketing API; conectores de ecommerce y pasarela con checkout/webhooks verificados. Estos componentes objetivos no deben considerarse conectados hasta completar sus integraciones y pruebas.

La fuente de verdad de suscripciones, créditos y entitlements será el backend. No confiar en el plan almacenado en el navegador. El detalle comercial y de créditos está en `docs/BILLING_MODEL.md`.

## 7. Archivos incluidos

```text
andyco-digital-store/
├── index.html
├── README.md
├── CHANGELOG_V0.3.1.md
├── config.js
├── public/
│   ├── index.html
│   └── config.js
└── docs/
    ├── TECHNICAL_SPEC.md
    ├── DATABASE_SCHEMA.sql
    ├── API_CONTRACT.md
    ├── AUTOMATION_FLOWS.md
    ├── ROADMAP.md
    ├── BILLING_MODEL.md
    ├── BRAND_IDENTITY.md
    ├── CLIENT_FUNCTIONALITY_V03.md
    ├── SUPABASE_SETUP.sql
    └── SUPABASE_SETUP_PASO_A_PASO.md
```

## 8. Próximo paso

Completar la configuración y prueba con un proyecto Supabase real. Después normalizar leads, creatividades y métricas en tablas independientes; añadir Storage para fotos; implementar checkout y webhooks; y conectar IA, WhatsApp y Meta Ads antes de habilitar automatizaciones o gastos reales.

## 9. Publicar en GitHub y Render

El repositorio incluye `render.yaml`, `public/index.html`, `.gitignore`, `publish-to-github.ps1` y `DEPLOY_GITHUB_RENDER.md`. Sigue esa guía para crear el repositorio en GitHub desde Windows y conectarlo como Static Site en Render.

**Nota:** el frontend ya puede autenticar y persistir el espacio del cliente tras configurar Supabase. Gemini ya está disponible por una Edge Function segura; cada espacio consume sus propios créditos. WhatsApp y Meta Ads tienen endpoints reales, pero sus credenciales maestras y acciones externas quedan restringidas al administrador de la plataforma. Cobros recurrentes y conectores de tienda siguen pendientes.


## v0.3.2 — Integraciones seguras

- Google Gemini es el único proveedor de IA. Las llamadas pasan por la Edge Function `andyco-integrations`; no se envían claves al navegador.
- Gemini genera copies publicitarios y embudos comerciales. El flyer PNG sigue siendo una composición local por plantilla.
- WhatsApp Cloud API incluye comprobación de número, envío individual de plantilla con consentimiento explícito, validación de firma de webhook y registro de mensajes entrantes. No hay respuestas automáticas ni envíos masivos.
- Meta Ads incluye verificación de cuenta y lectura de insights de los últimos siete días. No modifica campañas ni presupuestos.
- Shopify, WooCommerce y VTEX aparecen como opciones, pero el conector de tienda aún requiere elegir una plataforma y completar OAuth/API.

Consulta `docs/INTEGRACIONES_V032.md` y `docs/INTEGRACIONES_V032.sql` para los secretos y pasos de configuración. La Edge Function está en `supabase/functions/andyco-integrations/index.ts`.