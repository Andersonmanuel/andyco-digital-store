# ANDYCO DIGITAL STORE — Modelo de planes y suscripciones

**Versión:** propuesta inicial 0.2  
**Moneda de lanzamiento:** PEN (S/)  
**Periodicidad inicial:** mensual

Los importes y cupos de este documento son hipótesis para probar disposición de pago y costos operativos. No son tarifas definitivas ni una oferta contractual.

## 1. Planes iniciales

| Plan | Precio / mes | Créditos incluidos | Productos | Tiendas conectadas | Usuarios |
|---|---:|---:|---:|---:|---:|
| Gratis | S/ 0 | 10 | 3 | 0 | 1 |
| Emprende | S/ 29 | 100 | 20 | 1 | 1 |
| Crecimiento | S/ 79 | 500 | 100 | 2 | 3 |
| Business | S/ 149 | 1,500 | Sin límite definido* | 5 | 10 |

### Qué desbloquea cada plan

- **Gratis:** probar el espacio de trabajo, análisis preliminar, plantillas básicas, flyer de demostración, embudo de ejemplo y métricas manuales.
- **Emprende:** catálogo de productos ampliado, análisis, generación de copys y creatividades básicas, embudos y CRM inicial.
- **Crecimiento:** más volumen de IA, varias tiendas, CRM avanzado, automatizaciones, analítica avanzada y hasta tres usuarios.
- **Business:** volumen superior, equipo de hasta diez usuarios, permisos y reportes, más conexiones y automatizaciones avanzadas.

*“Sin límite definido” no debe interpretarse como uso técnico ilimitado. Aplicar fair-use, límites antiabuso, capacidades y límites razonables de trabajos concurrentes.*

## 2. Uso de créditos (propuesta a validar)

Los créditos se consumen en acciones que generan costo variable de IA/procesamiento. El costo exacto dependerá del proveedor, modelo, tamaño de imagen y reintentos. Propuesta inicial de unidades: 

| Acción | Costo de referencia |
|---|---:|
| Copy breve / titular | 1 crédito |
| Análisis comercial asistido | 2 créditos |
| Paquete de copies y ángulos | 2 créditos |
| Variación de anuncio basada en una creatividad existente | 2 créditos |
| Investigación enriquecida del producto | 5 créditos |
| Generación de imagen publicitaria con IA | 8 créditos |

El flyer de plantilla que actualmente exporta el prototipo desde el navegador no usa un servicio de IA y no representa el costo de una generación avanzada. En producción, mostrar el costo estimado antes de ejecutar y registrar consumo real en `usage_ledger`.

Los créditos incluidos se recargan al comienzo de cada ciclo mensual. La propuesta inicial no acumula créditos no usados. Podrán venderse paquetes adicionales, con sus propios límites y vencimiento comunicado claramente.

## 3. Renovaciones, cambios y cancelaciones

- Suscripción mensual con renovación automática hasta que el cliente cancele.
- Mostrar precio, moneda, periodicidad, próxima fecha de cobro y condición de renovación antes de confirmar checkout.
- Aplicar cambios de plan según reglas explícitas de prorrateo del proveedor; evitar cálculos distintos entre frontend y backend.
- La cancelación normalmente surte efecto al finalizar el periodo pagado; informar fecha de finalización y acceso disponible hasta entonces.
- Ante un pago fallido, realizar reintentos y aplicar un periodo de gracia configurable. Al agotarse, limitar nuevas ejecuciones pagadas y mantener acceso de lectura/descarga según la política publicada.
- No borrar los datos del cliente inmediatamente por un pago fallido. Definir una política de retención, exportación y eliminación.
- Emitir comprobantes y mantener historial de facturas, pagos, reembolsos y eventos.

## 4. Gastos no incluidos

La suscripción de ANDYCO DIGITAL STORE no incluye el presupuesto que el cliente gaste directamente en anuncios, tarifas que cobre WhatsApp/Meta, comisiones de pasarelas, compra/almacenamiento de inventario, envíos ni otros proveedores externos. Esos conceptos deben identificarse por separado en la interfaz y en la proyección de rentabilidad.

## 5. Integración técnica de facturación

1. El backend consulta el catálogo interno de planes y calcula el importe válido.
2. Crea checkout alojado en la pasarela seleccionada; el frontend solo recibe la URL de checkout.
3. El proveedor envía webhook firmado al backend.
4. Backend verifica firma, timestamp si aplica, idempotencia e identidad del customer/subscription.
5. Actualiza `organization_subscriptions`, `billing_invoices` y el registro de eventos en una transacción.
6. El backend recalcula entitlements y cupos.
7. Los workers validan estado y créditos antes de aceptar cada trabajo de IA o automatización.

No guardar datos de tarjeta en ANDYCO DIGITAL STORE. No conceder un plan pagado porque el usuario regresó a una URL de “éxito”: la fuente de verdad es el webhook confirmado y/o la consulta server-to-server al proveedor.

## 6. Métricas de negocio del SaaS

Medir por cohorte y plan: MRR, ARR proyectado, nuevos suscriptores, churn de clientes e ingresos, tasa de upgrade/downgrade, recuperación de pagos fallidos, uso de créditos por cliente, costo de IA por cliente, margen bruto por plan, conversión de Free a pago y tickets de soporte.

La política de precios debe revisarse usando costos reales por acción y margen de contribución de cada plan, no solo el número de generaciones ofrecidas.
