# ANDYCO DIGITAL STORE — AI Commerce Platform

**Versión:** Prototype 0.2  
**Fecha:** 6 de diciembre de 2026  
**Tipo:** Prototipo web local, sin dependencias externas

ANDYCO DIGITAL STORE es una plataforma SaaS + bot para ecommerce físico. Reúne evaluación de productos, generación de flyers y contenido, embudos de venta, automatizaciones y métricas. El modelo comercial previsto funciona mediante planes mensuales con límites de herramientas y créditos de uso.

## 1. Ejecutar el prototipo

1. Descarga y descomprime `andyco-digital-store-mvp.zip`.
2. Abre la carpeta `andyco-digital-store`.
3. Haz doble clic en `index.html` para abrirlo en Chrome, Edge o Firefox.
4. Pulsa **Cargar demo** para ver datos de muestra o registra un producto desde **Productos**.
5. Abre **Planes y suscripción** para explorar los planes y simular un cambio de nivel.

No requiere Node.js, instalación de paquetes, cuenta ni claves de API para probarlo.

## 2. Funcionalidades operativas en el prototipo

- Dashboard de resumen y catálogo de productos físicos.
- Evaluación heurística de oportunidad y margen preliminar.
- Generación de copy y composición visual de flyer con descarga PNG 1080 × 1080.
- Embudo de seis pasos y simulación local de leads.
- Registro manual de métricas: CTR, CPC, CPA, ROAS y ganancia estimada.
- Reglas de automatización demostrativas.
- Pantalla de planes Gratis, Emprende, Crecimiento y Business.
- Selección de plan en modo demo y resumen de créditos/uso.
- Persistencia local en `localStorage`.

## 3. Planes y precios propuestos

| Plan | Precio mensual | Créditos/ciclo | Productos | Tiendas | Usuarios |
|---|---:|---:|---:|---:|---:|
| Gratis | S/ 0 | 10 | 3 | 0 conectadas | 1 |
| Emprende | S/ 29 | 100 | 20 | 1 | 1 |
| Crecimiento | S/ 79 | 500 | 100 | 2 | 3 |
| Business | S/ 149 | 1,500 | Sin límite definido* | 5 | 10 |

*Uso razonable sujeto a políticas y capacidad. Son precios iniciales de hipótesis comercial; ajustar tras medir costos de IA, pasarela de pagos, almacenamiento, soporte y conversión.*

Los créditos deberán cubrir tareas costosas como análisis avanzado y generación de imágenes. Cada acción tendrá un costo en créditos visible antes de ejecutarse. Los créditos incluidos se reinician al inicio del ciclo y, en la propuesta inicial, no se acumulan.

## 4. Límites importantes

Este artefacto es un **prototipo funcional de frontend**, no un SaaS en producción. La pantalla de suscripciones actualiza el plan seleccionado en el almacenamiento local, pero no solicita tarjeta, no crea contratos de suscripción ni procesa cobros. Tampoco aplica todavía límites de plan en el servidor, porque no existe backend.

No incluye usuarios, inicio de sesión, base de datos compartida, IA externa, investigación en vivo, WhatsApp real, Meta Ads, automatizaciones de fondo ni checkout. La generación creativa se basa en plantillas locales. Los datos de demostración son ficticios.

## 5. Arquitectura objetivo

- Frontend: React + TypeScript + Tailwind CSS.
- Backend: Node.js + TypeScript + NestJS.
- Datos: PostgreSQL/Supabase, Auth y Storage privado, RLS multi-tenant.
- Procesamiento: Redis + BullMQ.
- IA: adaptadores de proveedor de texto e imagen.
- Canales: WhatsApp Business Platform, Meta Marketing API y conectores de ecommerce.
- Billing: pasarela compatible con suscripciones recurrentes, checkout alojado y webhooks verificados.

La fuente de verdad de suscripciones, créditos y entitlements será el backend. No confiar en el plan almacenado en el navegador. El detalle comercial y de créditos está en `docs/BILLING_MODEL.md`.

## 6. Archivos incluidos

```text
andyco-digital-store/
├── index.html
├── README.md
└── docs/
    ├── TECHNICAL_SPEC.md
    ├── DATABASE_SCHEMA.sql
    ├── API_CONTRACT.md
    ├── AUTOMATION_FLOWS.md
    ├── ROADMAP.md
    ├── BILLING_MODEL.md
    └── BRAND_IDENTITY.md
```

## 7. Próximo paso

Construir la fundación SaaS: autenticación, organizaciones, PostgreSQL, aislamiento por organización y autorización de planes desde el backend. Después implementar checkout y webhooks, antes de habilitar automatizaciones comerciales y gastos publicitarios reales.

## 8. Publicar en GitHub y Render

El repositorio incluye `render.yaml`, `public/index.html`, `.gitignore`, `publish-to-github.ps1` y `DEPLOY_GITHUB_RENDER.md`. Sigue esa guía para crear el repositorio en GitHub desde Windows y conectarlo como Static Site en Render.

**Nota:** esta configuración publica solamente el prototipo estático. No representa todavía la plataforma SaaS completa ni procesa suscripciones reales.
