# Publicar ANDYCO DIGITAL STORE en GitHub y Render

## Qué despliega esta configuración

Esta versión es un **prototipo frontend estático en HTML/CSS/JavaScript**. El archivo `render.yaml` configura Render como Static Site y publica únicamente `public/`. No despliega todavía una API, base de datos, autenticación, cobros, IA conectada, WhatsApp ni Meta Ads. Esas piezas requieren la siguiente fase de desarrollo del SaaS.

## 1. Crear el repositorio en GitHub

1. Inicia sesión en https://github.com/new.
2. Nombre sugerido: `andyco-digital-store`.
3. Elige Private (recomendado mientras se desarrolla).
4. No marques la opción de añadir README, `.gitignore` o licencia: el proyecto ya contiene archivos propios.
5. Crea el repositorio y copia la URL HTTPS que GitHub muestra, por ejemplo `https://github.com/TU-USUARIO/andyco-digital-store.git`.

## 2. Subir el proyecto desde Windows

1. Descomprime el ZIP.
2. Abre la carpeta `andyco-digital-store` en el Explorador de archivos.
3. Haz clic derecho dentro de la carpeta y abre Terminal / PowerShell.
4. Ejecuta el script incluido:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\publish-to-github.ps1
```

5. Cuando lo solicite, pega la URL HTTPS del repositorio recién creado.
6. Git puede abrir el flujo de inicio de sesión de Git Credential Manager en el navegador. Autoriza desde GitHub; **no pegues contraseñas ni tokens en el script o en el chat**.

Alternativamente, ejecuta estos comandos manualmente desde la carpeta del proyecto:

```powershell
git init
git branch -M main
git add .
git commit -m "Initial commit - ANDYCO DIGITAL STORE"
git remote add origin https://github.com/TU-USUARIO/andyco-digital-store.git
git push -u origin main
```

Si `origin` ya existe, usa `git remote set-url origin URL_DEL_REPOSITORIO` antes de `git push`.

## 3. Conectar Render con GitHub

1. Abre https://dashboard.render.com/ e inicia sesión.
2. En Render, abre Account Settings y busca **Git Deployment Credentials** dentro de Account Security.
3. Selecciona **Add credential > GitHub** y autoriza Render. Asegúrate de conceder acceso al repositorio `andyco-digital-store`.
4. Vuelve al Dashboard y elige **New > Blueprint**.
5. Selecciona el repositorio `andyco-digital-store`, la rama `main` y el archivo Blueprint `render.yaml`.
6. Revisa el servicio `andyco-digital-store` y pulsa **Deploy Blueprint**.
7. Cuando el despliegue termine, Render mostrará la URL pública `*.onrender.com`.

Si prefieres crear el servicio de forma manual, selecciona **New > Static Site**, conecta el repositorio y configura:

- Branch: `main`
- Build Command: `echo "No build step required"`
- Publish Directory: `public`

## 4. Actualizaciones automáticas

Con el repositorio y el Static Site vinculados, cada `git push` a `main` puede iniciar un despliegue automático en Render. Render documenta esta integración y los despliegues desde Git en:

- https://render.com/docs/static-sites
- https://render.com/docs/git-provider
- https://render.com/docs/blueprint-spec

## 5. Importante antes de producción

No introduzcas claves de OpenAI, tokens de WhatsApp, credenciales de Meta, contraseñas ni claves de pasarela en `index.html` ni en GitHub. Cuando exista backend, se configurarán como variables secretas en Render. Los planes y pagos que aparecen en el prototipo son demostrativos y no cobran dinero.
