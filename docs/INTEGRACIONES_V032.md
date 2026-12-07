# ANDYCO DIGITAL STORE — Integraciones v0.3.2

## Decisión de proveedor de IA

ANDYCO utiliza **Google Gemini** como proveedor de IA. No se utiliza OpenAI.

La aplicación usa Gemini para redactar copies de anuncios y generar las seis etapas de embudos comerciales. El modelo predeterminado es `gemini-3.8-flash` mediante la Interactions API de Gemini. El flyer PNG continúa siendo una composición gráfica local basada en plantilla; Gemini no genera la imagen del flyer en esta versión.

## Despliegue

- Edge Function: `andyco-integrations`
- Endpoint: `https://cadfjjjqefypkiecxisd.supabase.co/functions/v1/andyco-integrations`
- Webhook de WhatsApp: el mismo endpoint, mediante `GET` de verificación y `POST` firmado.
- El despliegue usa `verify_jwt=false` para permitir las llamadas de webhook de Meta. Los endpoints usados por la aplicación verifican internamente el JWT de Supabase y exigen que el usuario esté registrado en `and_platform_admins`.
- Las credenciales compartidas son de la plataforma ANDYCO y solo el administrador de plataforma puede invocarlas. No son credenciales individuales de cada tienda cliente.

## 1. Configurar Gemini

1. Crear una clave en [Google AI Studio](https://aistudio.google.com/apikey).
2. En Supabase, abrir **Edge Functions → Secrets**.
3. Añadir `GEMINI_API_KEY` con la clave creada en AI Studio.
4. Opcionalmente añadir `GEMINI_MODEL=gemini-4-carbon`.
5. Volver a ANDYCO → Integraciones → **Probar conexión Gemini**.

No se debe poner la clave en `public/config.js`, HTML, GitHub o Render. La función envía la solicitud a `https://generativelanguage.googleapis.com/v1beta/interactions` desde el servidor.

## 2. Configurar WhatsApp Business Cloud API

Prerrequisitos: una cuenta de Meta for Developers, una aplicación con el producto WhatsApp, una cuenta de WhatsApp Business (WABA), un número conectado y un token con permisos de mensajería y administración de WhatsApp.

Añadir en **Supabase → Edge Functions → Secrets**:

| Secreto | Valor |
|---|---|
| `WHATSAPP_ACCESS_TOKEN` | Token de acceso de la aplicación/usuario del sistema con acceso a la WABA |
| `WHATSAPP_PHONE_NUMBER_ID` | ID del número de teléfono de WhatsApp Cloud API, no el número visible |
| `WHATSAPP_VERIFY_TOKEN` | Cadena aleatoria elegida por el administrador; debe coincidir en el panel de Webhooks de Meta |
| `META_APP_SECRET` | App Secret de la aplicación de Meta que firma los webhooks |

Permisos usuales para el token de WhatsApp: `whatsapp_business_management` y `whatsapp_business_messaging`.

En la configuración de Webhooks de la aplicación de Meta:

- Callback URL: `https://cadfjjjqefypkiecxisd.supabase.co/functions/v1/andyco-integrations`
- Verify token: el mismo valor almacenado como `WHATSAPP_VERIFY_TOKEN`
- Suscribirse al objeto `whatsapp_business_account` y al campo `messages`.

Después, en ANDYCO pulsa **Verificar WhatsApp**. El backend consulta los datos del número y valida el token. La verificación de la suscripción del webhook se completa en Meta al aceptar el callback.

Para comprobar el envío, utiliza **Enviar una plantilla de prueba** con un destinatario autorizado y una plantilla aprobada. La interfaz requiere confirmación explícita. La prueba predeterminada usa `hello_world` y `en_US`, que puede no estar habilitada en una WABA de producción; en ese caso introduce el nombre e idioma de una plantilla aprobada de tu cuenta.

Los mensajes entrantes se validan con `X-Hub-Signature-256` y el App Secret, y se guardan como eventos en `and_integration_events`. Esta versión no responde automáticamente a los mensajes entrantes ni hace envíos masivos.

## 3. Configurar Meta Ads / Marketing API

Esta primera conexión es **solo de lectura**. No crea campañas, no modifica presupuestos y no publica anuncios.

Añadir estos secretos:

| Secreto | Valor |
|---|---|
| `META_ACCESS_TOKEN` | Token de acceso autorizado para leer la cuenta publicitaria |
| `META_AD_ACCOUNT_ID` | ID de la cuenta publicitaria, con o sin prefijo `act_` |
| `META_GRAPH_API_VERSION` | Opcional; predeterminado `v27.0` |

El token debe tener, como mínimo, permiso `ads_read` y acceso a la cuenta publicitaria correcta. Después pulsa **Verificar Meta Ads** y **Consultar últimos 7 días**. Las cifras conservan la moneda configurada en Meta; no se convierten automáticamente a soles.

## 4. Tienda ecommerce

La interfaz permite seleccionar Shopify, WooCommerce, VTEX u otra plataforma para registrar la preferencia. **Seleccionar una plataforma no significa que esté conectada**. El conector real requiere implementar el flujo de autorización y las APIs específicas de la plataforma elegida.

## Seguridad y alcance

- Las claves de Gemini, Meta y WhatsApp se guardan exclusivamente en Edge Function Secrets. Gemini usa una clave compartida del servidor, pero los créditos se descuentan por espacio de trabajo.
- No se exponen secretos en el navegador ni en GitHub.
- Gemini está disponible para propietarios y administradores autenticados de cada espacio; el consumo de créditos se registra en ese espacio. Las credenciales maestras y operaciones de WhatsApp/Meta están restringidas a `and_platform_admins`. RLS y privilegios impiden que clientes normales lean esa lista.
- La tabla `and_integration_events` tiene RLS y permite que los miembros del espacio de trabajo lean sus eventos.
- WhatsApp recibe eventos entrantes, pero no envía respuestas automáticas en esta versión.
- Meta Ads solo permite consultar información; no se solicitan permisos de escritura `ads_management`.
- Shopify/WooCommerce/VTEX siguen pendientes de la elección del comercio.

## Pruebas de aceptación

1. Añadir `GEMINI_API_KEY`; pulsar Probar conexión Gemini.
2. Registrar un producto; generar un copy y comprobar que consume un crédito solo cuando Gemini responde y se confirma el consumo.
3. Generar un embudo; confirmar las seis etapas y un único crédito por generación. Guardar no consume otro crédito.
4. Añadir secretos de WhatsApp; verificar el número, configurar y validar el webhook en Meta.
5. Enviar una plantilla de prueba a un número autorizado y comprobar la respuesta de Meta.
6. Enviar un mensaje al número conectado y revisar que aparezca en Actividad reciente de WhatsApp.
7. Añadir token y cuenta Meta Ads; verificar la cuenta y consultar métricas de los últimos siete días.
8. Elegir el proveedor ecommerce para desarrollar el conector específico.