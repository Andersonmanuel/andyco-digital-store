# ANDYCO DIGITAL STORE — Flujos operativos y automatizaciones

## A. Alta de producto y evaluación

1. Usuario crea ficha de producto.
2. Backend valida moneda, precio, costo, stock y campos requeridos.
3. Se guarda el producto.
4. Motor de economía unitaria calcula margen de contribución y CPA máximo de equilibrio.
5. Motor de research obtiene señales externas permitidas y almacena fuente + fecha.
6. Motor de scoring calcula factores, confianza y versión.
7. El usuario ve oportunidad, riesgos y datos faltantes.

**No automatizar:** declarar que el producto será rentable o recomendar aumentar presupuesto solo por score.

## B. Generación creativa

1. Usuario elige producto, canal, objetivo, formato y ángulo.
2. IA genera brief y variantes de copy.
3. Image provider genera imagen base, sin insertar texto pequeño que deba ser exacto.
4. Compositor añade precio, oferta, logo y CTA como capas tipográficas controladas.
5. Se valida que precio, moneda, claims y stock coincidan con el registro de producto.
6. La pieza queda en revisión.
7. Usuario aprueba, rechaza o solicita cambios.
8. Solo una pieza aprobada puede asociarse a una campaña.

## C. Lead entrante por WhatsApp

1. WhatsApp envía webhook.
2. Backend verifica la firma del proveedor sobre el cuerpo original.
3. Se valida el identificador de la integración y se deduplica el evento.
4. Se normaliza contacto, mensaje, número y timestamp.
5. Se registra consentimiento/estado del contacto según el contexto disponible.
6. Se crea/actualiza lead y conversación.
7. El motor selecciona una regla activa.
8. IA genera una sugerencia de respuesta utilizando datos del catálogo.
9. Se comprueban políticas, permisos y condiciones del canal.
10. Se envía cuando está permitido; en caso contrario, se crea borrador o tarea humana.
11. Se registra mensaje, identificador externo y estado de entrega.

## D. Carrito abandonado

1. Ecommerce emite evento de checkout abandonado.
2. Se valida idempotencia y se asocia cliente/producto.
3. Se comprueba que exista base válida para contactar y que el canal permita el contacto.
4. Se espera el intervalo configurado.
5. Antes del envío se comprueban compras posteriores, opt-out y frecuencia.
6. Se envía plantilla aprobada o se crea tarea manual, según el canal.
7. Se detiene la secuencia si el cliente responde, compra o se da de baja.

## E. Campaña y presupuesto

1. Usuario elige producto y creatividad aprobada.
2. Sistema genera borrador de campaña con objetivo, audiencia y presupuesto sugerido.
3. Se valida la economía unitaria y el CPA/ROAS de equilibrio.
4. Admin revisa y aprueba límites diarios y totales.
5. Backend crea campaña en cuenta autorizada.
6. Worker sincroniza Insights con clave idempotente por campaña/fecha.
7. Motor de reglas observa indicadores y genera recomendaciones.
8. Pausar o cambiar presupuesto exige aprobación si así lo configura la organización.
9. Toda acción y decisión queda en audit log.

## F. Fallos y recuperación

- Reintentos exponenciales para errores transitorios.
- No reintentar indefinidamente errores de autorización o validación.
- Dead-letter queue para jobs agotados.
- Botón administrativo de reintento manual.
- Correlación de webhook, job y acción con `request_id`.
- Alerta ante fallos repetidos, tokens caducados o límites de gasto alcanzados.


## Control de plan y consumo

Antes de encolar una acción de IA o automatización, el backend debe: (1) cargar la suscripción vigente de la organización, (2) validar estado y entitlement, (3) revisar límites de productos/tiendas/usuarios, (4) calcular el costo en créditos, (5) reservar el consumo con clave de idempotencia y (6) confirmar o liberar la reserva al finalizar/fallar el trabajo. Nunca permitir que el frontend declare su propio saldo o plan.
