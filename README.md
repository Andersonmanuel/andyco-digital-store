# ANDYCO DIGITAL STORE — v0.3.1

Plataforma SaaS de marketing para ecommerce físico. La aplicación web está publicada como Render Static Site desde la carpeta `public/` y la rama `main`.

## Publicación

- Sitio: https://andyco-digital-store.onrender.com
- GitHub: https://github.com/Andersonmanuel/andyco-digital-store
- Render: https://dashboard.render.com/static/srv-dcag6rgu01pc73d21690
- La rama `main` activa despliegue automático en Render.

## Configuración requerida antes de habilitar cuentas de clientes

1. Crear un proyecto Supabase.
2. Ejecutar `docs/SUPABASE_SETUP.sql` en Supabase SQL Editor.
3. Configurar en Supabase Auth el Site URL y Redirect URL con el dominio de Render.
4. Completar `public/config.js` (y `config.js` para desarrollo local) con Project URL y la clave anon/publishable.
5. No colocar `service_role`, claves de OpenAI, WhatsApp o Meta en el frontend.
6. Publicar el cambio de configuración en GitHub; Render lo desplegará automáticamente.

La interfaz queda bloqueada de forma segura hasta que Supabase esté configurado. No debe abrirse a clientes con valores ficticios.

## Funciones de v0.3.1 después de configurar Supabase

- Registro, inicio de sesión, cierre de sesión y recuperación de contraseña.
- Espacio privado por usuario con persistencia en PostgreSQL y RLS.
- Catálogo, evaluación preliminar de productos y límites por plan.
- Generación de copy y flyer PNG por plantilla; historial y guardado.
- Embudos de seis pasos y CRM de leads.
- Métricas manuales con CTR, CPC, CPA, ROAS y rentabilidad.
- Automatizaciones internas: tareas de seguimiento y alertas por bajo ROAS.
- Vista de planes, créditos, historial y solicitudes de mejora.

## Funciones que todavía requieren integración adicional

Generación externa de imágenes/IA y búsqueda de mercado en vivo, WhatsApp Cloud API, Meta Marketing API, workers programados, pagos recurrentes/webhooks, conectores de tiendas y gestión de equipos. Las solicitudes de mejora no cobran ni activan planes automáticamente.

## Estructura de publicación

```text
public/
  index.html       # Cargador web de v0.3.1
  config.js        # Configuración pública de Supabase
  v031/
    app-00.txt     # Fragmentos del frontend comprimido
    ...
    app-05.txt
```

Los fragmentos se concatenan y descomprimen en el navegador; esto permite mantener la aplicación estática dentro de GitHub/Render sin añadir un runtime de backend en esta fase. El código fuente completo y la documentación de configuración se mantienen también en el paquete de distribución v0.3.1.

## Desarrollo local

Sirve la carpeta `public/` con un servidor HTTP estático y abre la URL local. No abras `index.html` directamente como archivo, porque las rutas de configuración y los recursos requieren HTTP.
