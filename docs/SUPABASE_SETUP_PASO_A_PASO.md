# Conectar ANDYCO DIGITAL STORE con Supabase

La versión 0.3.1 usa Supabase Auth y PostgreSQL. Hasta completar estos pasos, la pantalla de acceso permanece bloqueada de forma segura.

## 1. Crear proyecto
1. Abre https://supabase.com/dashboard y crea un proyecto.
2. Guarda de forma segura la contraseña de base de datos.
3. Espera a que el proyecto termine de provisionarse.

## 2. Ejecutar la migración
1. Entra en SQL Editor.
2. Abre una consulta nueva.
3. Copia todo el contenido de `docs/SUPABASE_SETUP.sql`.
4. Ejecuta la consulta.
5. Comprueba que finalice sin errores.

## 3. Configurar Authentication
En Authentication > URL Configuration:
- Site URL: `https://andyco-digital-store.onrender.com`
- Redirect URLs: `https://andyco-digital-store.onrender.com/**`
- Para pruebas locales, añade la URL exacta que entregue tu servidor local, por ejemplo `http://localhost:3000/**`.

## 4. Completar la configuración pública
En Supabase Project Settings > API, copia:
- Project URL
- anon/public o publishable key

Abre `public/config.js` y reemplaza las cadenas vacías:
```js
window.ANDYCO_CONFIG = {
  supabaseUrl: "https://TU-PROYECTO.supabase.co",
  supabaseAnonKey: "TU_CLAVE_PUBLICA_ANON_O_PUBLISHABLE"
};
```
Haz lo mismo en `config.js` en la raíz para desarrollo local. La clave anon/publishable es para uso público del cliente y RLS debe permanecer activa. Nunca uses `service_role`, ni claves privadas de OpenAI, WhatsApp o Meta en estos archivos.

## 5. Revisar Data API
En Settings > API/Data API:
- Confirma que `public` esté en Exposed schemas.
- No expongas el esquema `private`.
- La aplicación usa los RPC `ensure_my_workspace`, `get_my_workspace_snapshot`, `save_my_workspace_state`, `consume_my_credits` y `request_plan_upgrade`.

## 6. Publicar la configuración
1. Guarda los cambios de `public/config.js` y `config.js`.
2. Haz commit y push a `main`.
3. Render desplegará automáticamente.
4. Abre https://andyco-digital-store.onrender.com.
5. Crea una cuenta y confirma el correo si Supabase tiene activada la confirmación.

## 7. Prueba de aceptación
- Registra una cuenta.
- Cierra sesión y vuelve a entrar.
- Crea, edita y elimina un producto.
- Genera un flyer y comprueba el descuento de 1 crédito.
- Guarda una plantilla de embudo y comprueba el descuento de 1 crédito.
- Registra un lead y prueba sus estados.
- Registra métricas y comprueba el ROAS.
- Prueba una regla de seguimiento y verifica la tarea creada.
- Crea una segunda cuenta y confirma que no puede ver datos de la primera.

## Alcance y limitaciones
Los datos quedan aislados por usuario/espacio de trabajo. La puntuación Winner es heurística. Los flyers son composiciones locales por plantilla, no generación de imagen externa. WhatsApp, Meta Ads, OpenAI, checkout recurrente, webhooks de pago, workers y conectores de tienda todavía requieren integración y credenciales.
