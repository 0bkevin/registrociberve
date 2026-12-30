# Revisión individual: Venelectronics / LockBit 5

## Asignación y disposición

- **Clave candidata / ID estable propuesto:** `venelectronics-lockbit5-2026-06-18`.
- **Propietario individual y fecha:** `/root/review_venelectronics`, Luna/xhigh; revisión 2026-09-08 (selector Fast no expuesto).
- **Veredicto propuesto:** **`pending_verification`** (`insufficient_evidence`). Es un candidato nuevo y dentro del alcance, pero la evidencia solo prueba una reclamación pública.
- **Root review:** accepted as pending proposal with corrections below, 2026-09-08. **Base de datos:** ninguna acción.

## Evento y alcance

- **Título español propuesto:** *LockBit 5 publicó a Venelectronics en su portal; reclamo no verificado (18–20 de junio de 2026)*.
- **Descripción:** Ransomware.live registró el 20 de junio que LockBit 5 había reclamado `venelectronics.com`; DeXpose publicó el 18 de junio un reporte sobre esa misma reclamación y una amenaza de publicar datos. No hay confirmación de Venelectronics, reporte forense, muestra, ni prueba pública de intrusión, cifrado, exfiltración o publicación de datos.
- **Entidad:** Venelectronics, `venelectronics.com`, comercio minorista/e-commerce de electrónica con conexión venezolana. La página oficial de tiendas muestra locales en Caracas y Valencia; la página histórica `ns1` identifica el mercado venezolano y locales en ambas ciudades. No se infieren personas afectadas.
- **Fechas:** 2026-06-18 (publicación DeXpose) y 2026-06-20 09:19 UTC (descubrimiento Ransomware.live). Ransomware.live muestra `2026-05-20` como *estimated attack date*; se conserva solo como metadato del tracker, no como fecha del ataque.
- **Tipo, vector e impacto:** reclamación/listado público de ransomware-extorsión; vector, cifrado, exfiltración, indisponibilidad, cantidad y daño: desconocidos.
- **Atribución/confianza:** “LockBit 5” es la atribución que hace el actor/tracker; no hay atribución independiente. Confianza baja para el compromiso y moderada únicamente para la existencia de la publicación.
- **Por qué está en ventana:** la divulgación y el descubrimiento público son del 18–20 de junio de 2026, dentro de 2026-01-08–2026-09-08, y la identidad venezolana está corroborada por fuentes de primera parte.

## Control de duplicados (360 registros)

En el clon de solo lectura `incident_audit_reviewed` se contaron 360 incidentes y 1.411 fuentes. Se buscaron `Venelectronics`, `venelectron`, dominio y URL en títulos/descripciones (0 coincidencias), víctimas (0) y fuentes (0); también se revisaron los registros LockBit 5 cercanos (TEALCA, Grupo Construtodo, Toncan Digital y FONDONORMA), todos con otra entidad y dominio. El vecino más próximo por nombre es `7kusJF8Bj2OB79vQzvp0C`, IVOO Electronics (`ivoo.com`), con fecha 2025-08-21 y una reclamación de venta de datos distinta. IVOO2025 es otra entidad, no un duplicado ni actualización. No se encontró registro 2026 de Venelectronics.

## Revisiones de fuentes

### S1 — Ransomware.live (secundaria/tracker)

- **URL canónica:** https://www.ransomware.live/id/dmVuZWxlY3Ryb25pY3MuY29tQGxvY2tiaXQ1
- **Identidad/fecha/método:** Ransomware.live; `datePublished` y `dateModified` 2026-06-20, descubrimiento 09:19 UTC. HTML real obtenido con `curl -L` (HTTP 200) el 2026-09-08; el lector web devolvió error interno. No se abrió ni descargó la imagen de “leak”.
- **Contenido y soporte:** identifica `venelectronics.com`, Lockbit5 y Venezuela; muestra la fecha de descubrimiento, una fecha estimada de ataque 2026-05-20 y una descripción truncada del comercio electrónico. También muestra telemetría HudsonRock (0 empleados, 61 usuarios y 5 credenciales de terceros) y resalta “Manufacturing” como sector. Solo respalda que existió un listado/claim público y la asociación con el dominio.
- **Limitaciones/corroboración/veredicto:** el propio aviso dice que indexa información visible sin acceder a contenido robado. Las cifras son telemetría, no víctimas; la fecha estimada no es fecha probada; el sector contradice la identidad minorista oficial. Sin archivo independiente; DeXpose coincide en la reclamación pero parece depender del mismo ecosistema de leak-site. **Verdict: supports** para publicación; **partial** para incidente, sin prueba de compromiso.
- **X:** no aplica a esta URL; no se halló post exacto.

### S2 — DeXpose (reporte secundario)

- **URL canónica:** https://www.dexpose.io/lockbit-5-strikes-venezuelan-electronics-retailer-venelectronics/
- **Identidad/fecha/método:** DeXpose, reporte de inteligencia; publicado 2026-06-18. Página completa abierta con lector web el 2026-09-08.
- **Contenido y soporte:** el resumen y su tabla identifican a Venelectronics, `venelectronics.com`, Venezuela, LockBit 5 y la fecha reportada 18 de junio; describen una reclamación pública y amenaza de liberar datos si no hay negociación. Esto fija una fecha de publicación independiente del descubrimiento posterior del tracker.
- **Limitaciones/corroboración/veredicto:** el artículo no aporta confirmación de la víctima, forense, muestra ni evidencia de cifrado/exfiltración; su aviso explica que recopila fuentes públicas de dark web e inteligencia. Ransomware.live corrobora la existencia del listing, no el hecho subyacente. **Verdict: partial support** de un claim público; no prueba un ataque exitoso.
- **X:** no aplica; no se halló post exacto.

### S3 — sitio oficial, raíz canónica

- **URL considerada/canónica consolidada:** https://venelectronics.com/
- **Identidad/fecha/método:** Venelectronics, fuente potencial de primera parte. `curl` recibió HTTP 403 (página de error de 75.193 bytes) y el lector web agotó tiempo el 2026-09-08; no se pudo inspeccionar contenido real.
- **Contenido/soporte y límites:** no establece ninguna afirmación verificable en esta revisión. Se mantiene como raíz canónica porque la página oficial de tiendas enlaza a ella y el tracker la enlaza como dominio objetivo. **Verdict: unavailable**, no usar para confirmar identidad o incidente hasta recuperar el cuerpo. Sin archivo/corroboración. X no aplica.

### S4 — página oficial actual de tiendas

- **URL:** https://venelectronics.com/nuestras-tiendas/
- **Identidad/fecha/método:** Venelectronics, primera parte; abierta con lector web el 2026-09-08. La página muestra “26 años”, categorías de productos y siete ubicaciones: cinco en Caracas (La Trinidad, Altamira, Torre Delta, Las Mercedes, Los Ruices) y dos en Valencia (Prebo y Kromi Mañongo), además de pie de página 2026.
- **Soporte/límites/veredicto:** corrobora que `venelectronics.com` es un negocio venezolano de retail/e-commerce y su conexión geográfica, pero no menciona incidente, LockBit, fecha ni impacto. Sin archivo ni aviso de seguridad independiente. **Verdict: supports** identidad solamente; irrelevante para probar el claim. X no aplica.

### S5 — página oficial histórica en subdominio

- **URL:** https://ns1.venelectronics.com/nosotros.php (duplicado de identidad; no canónico)
- **Identidad/fecha/método:** Venelectronics, primera parte histórica. `curl -k` obtuvo HTTP 200 el 2026-09-08 porque el certificado no coincide con `ns1`; el lector web agotó tiempo. El HTML describe más de 17 años en el mercado venezolano, ventas online/retail/mayorista y tres tiendas (Altamira, Las Mercedes y Prebo); pie 2019.
- **Soporte/límites/veredicto:** respalda identidad y geografía, no el incidente. Es probablemente una página antigua: contradice la página actual (26 años/siete ubicaciones), por lo que no se usa para atributos actuales. Sin archivo/corroboración. **Verdict: supports** identidad histórica con limitaciones; no evidencia de claim. X no aplica.

## Búsqueda focalizada y X

Se hicieron búsquedas acotadas el 2026-09-08: `"Venelectronics" "LockBit 5" 2026`, `"venelectronics.com" ransomware`, `"Venelectronics" ataque cibernético 2026`, `site:x.com Venelectronics LockBit` y `site:venelectronics.com (ransomware OR ciberataque OR incidente OR seguridad)`. Surgieron DeXpose, trackers/derivados y páginas de identidad; no surgió comunicado oficial ni corroboración forense. Undercode/ThreatMon y BreachSense repiten el listing y mantienen la alegación sin confirmación, por lo que no se agregan como evidencia independiente.

En Chromium independiente de Playwright (ruta indicada, `--no-sandbox`) se renderizaron búsquedas X para `"Venelectronics"`, `venelectronics.com LockBit` y `Venelectronics ransomware`. X solo mostró pantalla de inicio de sesión (“See what’s happening”); no apareció cuenta, texto, fecha ni multimedia exactos. Resultado X: **unavailable/blocked**, no usar snippets ni estado HTTP.

## Datos de admisión propuestos

- **Entidad/víctima:** Venelectronics; `https://venelectronics.com/`; `venelectronics.com`; Venezuela; retail/e-commerce.
- **Clasificación:** reclamación/listado público de ransomware; actor observado: LockBit 5, solo como claim de S1/S2.
- **Cronología:** 2026-06-18 (reporte DeXpose) y 2026-06-20 (descubrimiento Ransomware.live). Ataque real, vector, impacto y cantidades: desconocidos; no registrar 2026-05-20 como ataque.
- **Verificación/evidencia:** claim público con dos fuentes secundarias convergentes, sin fuente de primera parte. No asignar severidad, conteo de víctimas, credenciales, exfiltración, cifrado ni atribución confirmada.
- **Registro:** **pending verification**, razón `insufficient_evidence`; no rechazar (no es duplicado ni está fuera de alcance), pero tampoco incluir hasta obtener confirmación o evidencia técnica independiente.

## Reconciliación de Root

Root revisó S1–S5, abrió DeXpose y la página oficial de tiendas, y contrastó
el candidato con las búsquedas de inventario. Acepta **`pending_verification`**,
razón `insufficient_evidence`, sin inclusión pública ni afirmación de ataque
exitoso. El sitio actual sustenta identidad minorista/Venezuela; no el incidente.
La copia `ns1` recuperada sin validar el certificado no debe ser fuente principal
de identidad ni de atributos actuales.

Título corregido: **“Reclamo atribuido a LockBit 5 contra Venelectronics,
reportado en junio de 2026”**. Fecha pública/primaria: `2026-06-18`, con nota de
descubrimiento del tracker el 20/06. No fijar `attacker_claimed_at` ni fecha real
de ataque con la estimación del rastreador. Usar el enum exacto
`pending_verification`, no la etiqueta con espacios del texto original. Mantener
vector/severidad/impacto desconocidos y excluir telemetría de los conteos de
víctimas. S1 y S2 sustentan la circulación del reclamo, no dos confirmaciones
independientes. No hay post X específico verificado ni fuente primaria de
compromiso.

Revisión individual terminada. No hay SQL, escritura DB ni publicación.
