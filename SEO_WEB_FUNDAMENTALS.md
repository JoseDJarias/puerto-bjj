# Guía de Web Fundamentals, SEO Técnico y SEO Local (Rails 8 + Hotwire + Kamal)

Este documento define el estándar obligatorio de **Web Fundamentals, SEO Técnico, AEO/GEO y Rendimiento** para aplicaciones web construidas con nuestro stack (**Rails 8, Hotwire/Stimulus, Tailwind CSS, SQLite y Kamal**).

---

## 1. El `<head>` Obligatorio y Centralizado (`ApplicationHelper` + `application.html.erb`)

Nunca dependas de agregar `<% content_for :title %>` manualmente en cada vista. Toda aplicación debe resolver automáticamente los metadatos por ruta (`controller_path` + `action_name`) desde `config/locales/es.yml` y `en.yml`, permitiendo sobrescribirlos con `content_for` cuando una vista dinámica lo requiera.

### Helpers requeridos en `app/helpers/application_helper.rb`:
```ruby
def page_title
  return content_for(:title) if content_for?(:title)

  I18n.t("seo.titles.#{controller_path.tr('/', '.')}.#{action_name}", default: :"seo.titles.default")
end

def page_description
  return content_for(:description) if content_for?(:description)

  I18n.t("seo.descriptions.#{controller_path.tr('/', '.')}.#{action_name}", default: :"seo.descriptions.default")
end

def canonical_url
  return content_for(:canonical_url) if content_for?(:canonical_url)

  path = request.path == "/" ? "/" : request.path.chomp("/")
  "#{request.base_url}#{path}"
end
```

### Etiquetas en `app/views/layouts/application.html.erb`:
```erb
<title><%= page_title %></title>
<meta name="description" content="<%= page_description %>">
<% if public_view? %>
  <link rel="canonical" href="<%= canonical_url %>">
  <link rel="alternate" hreflang="es" href="<%= canonical_url %>?lang=es">
  <link rel="alternate" hreflang="en" href="<%= canonical_url %>?lang=en">
  <link rel="alternate" hreflang="x-default" href="<%= canonical_url %>">
  <script type="application/ld+json"><%= raw local_business_json_ld %></script>
<% end %>
```

### Reglas de Oro para `<title>` y `<meta name="description">`:
- **Title (50–60 caracteres)**: `Servicio / Palabra Clave Principal en Ciudad | Nombre de Marca`.
- **Description (120–155 caracteres)**: Redacción natural orientada a lo que el usuario realmente busca (SEO + AEO), mencionando ubicación, especialidades y llamado a la acción.
- **Canonical limpia**: Siempre sin query strings (`?utm_source`, `?fbclid`, etc.) para evitar contenido duplicado en Google.
- **Soporte de idioma por query param (`?lang=es|en`)**: En `ApplicationController#switch_locale`, persistir `session[:locale] = params[:lang].to_sym` si `params[:lang]` está presente y es válido.

---

## 2. Rastreo e Indexación (`robots.txt` y `sitemap.xml` Dinámico)

### A. `public/robots.txt`
Debe permitir todas las vistas públicas, bloquear paneles administrativos/privados y declarar la URL absoluta del Sitemap:
```text
User-agent: *
Allow: /
Disallow: /admin
Disallow: /session
Disallow: /passwords
Disallow: /status
Disallow: /bookings/*/status
Disallow: /bookings/*/success
Disallow: /bookings/*/payment
Disallow: /api/

Sitemap: https://tudominio.com/sitemap.xml
```

### B. `sitemap.xml` Dinámico (Sin gemas externas)
En despliegues con **Kamal / Docker**, el sistema de archivos del contenedor es efímero. En lugar de escribir archivos estáticos en `public/` mediante cronjobs, siempre se debe usar una ruta nativa en Rails:
- **Ruta (`config/routes.rb`)**:
  ```ruby
  get "sitemap.xml", to: "sitemaps#index", defaults: { format: :xml }, as: :sitemap
  ```
- **Controlador (`app/controllers/sitemaps_controller.rb`)**:
  Calcula `lastmod` dinámicamente usando la fecha de última actualización real de los modelos públicos (ej. `PortfolioItem.where(active: true).maximum(:updated_at)`).
- **Vista (`app/views/sitemaps/index.xml.erb`)**:
  Incluye `<loc>`, `<lastmod>`, `<changefreq>`, `<priority>` y las variantes `<xhtml:link rel="alternate" hreflang="es|en|x-default" ... />`.

---

## 3. SEO Local y AEO/GEO (`Schema.org` JSON-LD)

Los motores de búsqueda y los motores de respuesta por IA (ChatGPT, Perplexity, Google AI Overviews) leen el bloque `application/ld+json` para entender la entidad física:

- **Tipo específico (`@type`)**: Usar el subtipo más exacto de Schema.org (`TattooParlor`, `MedicalClinic`, `SportsActivityLocation`, `ProfessionalService`, `HealthAndBeautyBusiness`).
- **Consistencia NAP (Name, Address, Phone/Email)**: Los datos del JSON-LD deben coincidir exactamente con el perfil de **Google Business Profile**.
- **Coordenadas y Mapa**: Incluir siempre `geo` (`GeoCoordinates` con `latitude` y `longitude`) y `hasMap` con el enlace directo a Google Maps.
- **Redes y Autoridad (`sameAs`)**: Incluir enlaces oficiales a Instagram, WhatsApp, Facebook o sitio corporativo.

---

## 4. Estructura Semántica On-Page y Accesibilidad

1. **Jerarquía estricta de encabezados**:
   - Exactamente **un solo `<h1>` por página** que describa la intención principal.
   - Secciones con `<h2>` y tarjetas/subelementos con `<h3>`. Nunca saltar niveles por estética (el tamaño visual se controla con clases de Tailwind).
2. **Cero comentarios HTML en el cliente (`<!-- ... -->`)**:
   - Usar únicamente comentarios de servidor ERB (`<%# ... %>`) para mantener el DOM limpio y ligero.
3. **Cero traducciones faltantes (`translation_missing`)**:
   -Toda llave agregada debe existir en `config/locales/es.yml` y `config/locales/en.yml`.
4. **Enlaces externos seguros y semánticos**:
   - Usar `target="_blank" rel="noopener noreferrer"` en enlaces a redes externas y `aria-label` descriptivo en botones que solo contengan íconos SVG.

---

## 5. Core Web Vitals y Rendimiento (LCP, CLS, TTFB)

1. **Optimización de Imágenes y LCP**:
   - La primera imagen visible (*Above the fold / Hero*) debe llevar `loading="eager"` y `fetchpriority="high"`.
   - El resto de imágenes (*Below the fold*) deben llevar `loading="lazy"`.
   - Toda imagen debe tener un atributo `alt` descriptivo localizado en I18n.
   - Los archivos en `app/assets/images/` deben tener nombres en minúsculas y ASCII puro (sin tildes, espacios ni extensiones en mayúscula como `.JPG`) para garantizar compatibilidad con Propshaft en Linux/Docker.
2. **Prevención estricta de N+1 Queries (TTFB bajo)**:
   - Todo controlador que cargue colecciones con imágenes o asociaciones debe usar `.includes(...)` (ej. `.with_attached_image`) y estar respaldado por un test Minitest con `assert_queries(X)` y `Bullet`.

---

## 6. Ritual de Verificación Post-Deploy (5 Minutos)

Después de cada despliegue a producción (`dpp`), ejecutar estas 4 comprobaciones:

### 1. Verificación desde Terminal (`curl`)
```bash
curl -s https://tudominio.com | grep -E "title|description|canonical|hreflang|ld\+json|translation_missing"
curl -I https://tudominio.com/robots.txt
curl -s https://tudominio.com/sitemap.xml | head -n 25
```

### 2. Google Rich Results Test
- URL: https://search.google.com/test/rich-results
- Pegar la URL de producción y confirmar **"1 elemento válido detectado"** con 0 errores ni advertencias críticas.

### 3. PageSpeed Insights (Lighthouse Mobile & Desktop)
- URL: https://pagespeed.web.dev/
- Meta mínima en producción:
  - **Performance**: `+90`
  - **Accessibility**: `+95`
  - **Best Practices**: `100`
  - **SEO**: `100`

### 4. Google Search Console
- Verificar propiedad por **Dominio** (vía registro DNS en Cloudflare).
- En **Sitemaps**, registrar la URL completa: `https://tudominio.com/sitemap.xml`.
- En **Inspección de URLs**, solicitar indexación manual de las rutas principales (`/`, `/portfolio`, `/estudio`, `/ubicacion`, `/bookings/new`).


 - - - - -- - 
 # Guía de Optimización: SEO, Performance (Core Web Vitals), Accesibilidad y Seguridad (Rails 8)

Puedes usar este documento como referencia técnica o pegarlo directamente como **prompt** en otro proyecto Rails 8 para aplicar el mismo estándar de calidad de **Delta Orionis (`deltaorionis.dev`)**.

---

## Prompt para replicar en otro proyecto Rails 8

> **Prompt:**
> Actúa como un ingeniero Rails 8 senior enfocado en Technical SEO, Core Web Vitals (Lighthouse 95–100), Accesibilidad (WCAG AA) y Seguridad Web (CSP/HSTS/COOP) sin romper Hotwire (Turbo + Stimulus + Importmap). Revisa y aplica en este proyecto la siguiente lista de optimizaciones:

---

## 1. Technical SEO & Google Search Console

### A. Redirección 301 de Dominio Canónico (`www` vs `non-www`)
- **Problema en Search Console**: *"Duplicada: Google ha elegido una versión canónica diferente a la del usuario"* cuando el servidor responde tanto en `dominio.com` como en `www.dominio.com`.
- **Solución (`app/controllers/application_controller.rb`)**:
  Forzar redirección `301 Moved Permanently` en producción hacia el host canónico elegido:
  ```ruby
  CANONICAL_HOST = "www.puertojiujitsu.com"

  before_action :redirect_to_canonical_host

  private

  def redirect_to_canonical_host
    return unless Rails.env.production?
    return if request.host == CANONICAL_HOST

    redirect_to "#{request.protocol}#{CANONICAL_HOST}#{request.fullpath}",
                status: :moved_permanently,
                allow_other_host: true
  end
  ```

### B. Etiqueta `<link rel="canonical">` y `og:url` limpias (sin Query Params)
- **Problema**: Usar `request.original_url` en el `<head>` hace que URLs con parámetros de navegación o campañas (`?from=home`, `?utm_source=...`, `?fbclid=...`) generen URLs canónicas duplicadas.
- **Solución (`app/helpers/application_helper.rb` y `app/views/layouts/application.html.erb`)**:
  ```ruby
  def canonical_url
    return content_for(:canonical_url) if content_for?(:canonical_url)

    host = Rails.env.production? ? ApplicationController::CANONICAL_HOST : request.host_with_port
    path = request.path == "/" ? "/" : request.path.chomp("/")
    "#{request.protocol}#{host}#{path}"
  end
  ```
  Y en el `<head>`:
  ```erb
  <link rel="canonical" href="<%= canonical_url %>">
  <meta property="og:url" content="<%= canonical_url %>">
  ```

### C. Sitemap Completo (`config/sitemap.rb`) y `robots.txt`
- **Problema**: Sitemaps incompletos que solo listan la raíz o páginas estáticas básicas y omiten rutas dinámicas de servicios/programas.
- **Solución**:
  - Incluir todas las rutas públicas e iterar sobre modelos/colecciones (`Program.all.each { |p| add program_path(p) }`).
  - Si `public/` está en un volumen persistente de Docker/Kamal, regenerar tras el deploy con:
    `bin/kamal app exec "bin/rails sitemap:refresh:no_ping"`

### D. Datos Estructurados JSON-LD (`creator`)
- En el partial de Schema.org (`application/ld+json`), incluir la autoría de la agencia para SEO semántico:
  ```json
  "creator": {
    "@type": "Organization",
    "name": "Delta Orionis",
    "url": "https://deltaorionis.dev"
  }
  ```

---

## 2. Performance & Core Web Vitals (LCP / Peso de Red)

### A. Compresión y Dimensionamiento Real de Imágenes (`app/assets/images/`)
- **Problema**: Archivos crudos de diseño (PNG/JPG de 1.5 MB a 3.7 MB y >2000px) servidos en contenedores pequeños (ej. un logo de navbar de `36x36px` que pesaba `2.4 MB` o fotos hero de `1.4 MB`), causando un **LCP de 26.5s** en 4G móvil.
- **Solución (con `sips` nativo en macOS)**:
  - **Logos de navbar / favicons**: Redimensionar a `192x192px` (`sips -Z 192 logo.png`) → bajó de **2.4 MB a 28 KB** (-98.8%).
  - **Imágenes Hero / Carrusel / Secciones**: Redimensionar a máximo `1200px` de ancho con compresión JPEG 72% (`sips -Z 1200 -s format jpeg -s formatOptions 72 archivo.jpg`) → bajaron de **1.4 MB–3.7 MB a ~240–300 KB** sin pérdida visual en pantallas Retina.

### B. Priorización del Elemento LCP (`fetchpriority`, `loading`, `decoding`, `width/height`)
- **Problema**: En un carrusel horizontal (`flex`), todas las imágenes están dentro del viewport vertical, por lo que el navegador intenta descargar todas al mismo tiempo compitiendo con la primera imagen (LCP).
- **Solución**:
  - **Primera imagen (`index == 0`)**: `loading="eager"`, `fetchpriority="high"`, `decoding="sync"`.
  - **Resto de imágenes (`index > 0`)**: `loading="lazy"`, `fetchpriority="low"`, `decoding="async"`.
  - Declarar `width` y `height` explícitos para evitar *Cumulative Layout Shift (CLS)*.

---

## 3. Accesibilidad (Lighthouse Accessibility)

### A. Semántica ARIA en Carruseles (`_carousel.html.erb`)
- **Problema en Lighthouse**:
  - *"Lists do not contain only `<li>` elements"*
  - *"Uses ARIA roles only on compatible elements"*
  - Causa: Poner `role="group" aria-roledescription="slide"` directamente en un `<li class="...">` dentro de un `<ul>` sobrescribe el rol implícito `listitem`, dejando al `<ul>` sin hijos `listitem` válidos para lectores de pantalla.
- **Solución**:
  - Usar `<div role="region" aria-roledescription="carousel">` en el contenedor padre.
  - Usar `<div>` para el track y `<div role="group" aria-roledescription="slide">` para cada slide en lugar de `<ul>/<li>`.

---

## 4. Seguridad Web (Trust & Safety / Mitigación XSS sin regresiones)

### A. Content Security Policy (CSP) con Nonces por Petición (`config/initializers/content_security_policy.rb`)
- **Objetivo**: Mitigar ataques Cross-Site Scripting (XSS) sin romper `importmap-rails`, Turbo, Google Fonts ni iframes de Google Maps.
- **Solución**:
  ```ruby
  Rails.application.configure do
    config.content_security_policy do |policy|
      policy.default_src     :self, :https
      policy.base_uri        :self
      policy.font_src        :self, :https, :data, "https://fonts.gstatic.com"
      policy.img_src         :self, :https, :data
      policy.object_src      :none
      policy.script_src      :self, :https
      policy.style_src       :self, :https, :unsafe_inline, "https://fonts.googleapis.com"
      policy.frame_src       :self, "https://www.google.com", "https://maps.google.com"
      policy.frame_ancestors :self
    end

    # Nonce aleatorio por request para firmar los scripts de Importmap automáticamente
    config.content_security_policy_nonce_generator = ->(request) { SecureRandom.base64(16) }
    config.content_security_policy_nonce_directives = %w[script-src]
  end
  ```
- **Regla de oro**: No usar manejadores JS inline en el HTML (`onload="..."`, `onclick="..."`), ya que una CSP con nonces en `script-src` los bloqueará por seguridad. Usar siempre controladores de **Stimulus** (`data-action="..."`).

### B. Aislamiento de Ventana con COOP (`config/application.rb`)
- **Problema en Lighthouse**: *"No COOP header found (Ensure proper origin isolation with COOP)"*.
- **Solución**:
  ```ruby
  config.action_dispatch.default_headers.merge!(
    "Cross-Origin-Opener-Policy" => "same-origin-allow-popups"
  )
  ```
  *(Se usa `same-origin-allow-popups` para aislar la ventana principal sin romper enlaces externos con `target="_blank"` como WhatsApp o redes sociales).*

### C. Política HSTS Fuerte (`config/environments/production.rb`)
- **Problema en Lighthouse**: *"Use a strong HSTS policy"*.
- **Solución**:
  ```ruby
  config.force_ssl = true
  config.ssl_options = { hsts: { expires: 2.years, preload: true, subdomains: true } }
  ```