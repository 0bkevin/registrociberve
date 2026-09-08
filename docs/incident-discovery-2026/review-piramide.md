# Revisión individual: Pirámide Seguros / Gunra (2026-06-30)

## Asignación y disposición

- **Clave de candidato:** `piramide-seguros-gunra-2026-06-30`.
- **ID estable propuesto:** `piramide-seguros-gunra-2026-06-30` (provisional; no existe ID en la base revisada).
- **Propietario:** `/root/review_piramide`, Luna/xhigh; revisión del propietario: 2026-09-08 UTC.
- **Veredicto del propietario:** **proponer `pending_verification`**; no proponer inclusión todavía. No es un duplicado ni hay base suficiente para rechazar la existencia del reclamo como candidato.
- **Razón propuesta:** `insufficient_evidence`: reclamo público de Gunra y telemetría de credenciales, sin confirmación de Pirámide, regulador, forense ni muestra autenticada.
- **Root review:** aceptado como propuesta pendiente, con las correcciones indicadas al final; 2026-09-08 UTC. No publicado ni insertado.
- **Base de datos:** ninguna escritura.

La fecha se mantiene dentro de la ventana solicitada (2026-01-08–2026-09-08), pero representa el descubrimiento/publicación del reclamo, no una fecha probada de intrusión. No se descargaron datos expuestos, se hicieron escaneos, se contactó al actor ni se usaron credenciales.

## Evento, alcance e identidad

- **Título español prudente:** *Gunra incluyó a Pirámide Seguros en un reclamo público (30 de junio de 2026)*.
- **Descripción propuesta:** *Ransomware.live registró el 30 de junio de 2026 un reclamo atribuido a Gunra contra Pirámide Seguros (`segurospiramide.com`), y SOCRadar describió aproximadamente 25 registros recientes de credenciales en portales externos o dirigidos a tomadores. Las fuentes no prueban intrusión, ejecución de ransomware, cifrado, exfiltración, autenticidad de las credenciales ni personas afectadas.*
- **Entidad:** Seguros Pirámide, C.A. / Pirámide Seguros; dominio asociado `segurospiramide.com`; aseguradora privada venezolana, sede pública en Caracas. El sitio oficial actualmente renderiza productos de seguros, servicios y operación comercial; el boletín de SUDEASEG de enero–febrero de 2026 muestra `PIRÁMIDE C.A.` en el ranking del mercado (puesto 9 en febrero). Esto establece identidad y vínculo venezolano, no el incidente.
- **Fecha:** `2026-06-30` como fecha de descubrimiento/reporte del reclamo. SOCRadar menciona telemetría activa 2026-06-22–30; no se convierte en fecha de ataque. Inicio real, duración, recuperación y fecha de cualquier acceso: desconocidos.
- **Tipo/actor/vector:** reclamo de ransomware/leak-site atribuido a Gunra; actor y tipo son atribuciones de las fuentes, no hechos independientes. Vector, acceso, cifrado, exfiltración y afectación operativa: desconocidos.
- **Impacto:** no confirmado. “708 compromised users”, “8 third-party employee credentials” y la telemetría de aproximadamente 25 credenciales no son conteos de clientes afectados ni prueba de brecha corporativa. No se asigna severidad ni se infieren datos personales o de pago.
- **Confianza:** baja para que haya ocurrido una intrusión; media para que el reclamo y la asociación dominio–entidad fueran publicados. La convergencia de los trackers no es corroboración independiente porque deriva del mismo ecosistema de leak-site/telemetría.

## Comprobación de duplicados

Se ejecutó una consulta de solo lectura sobre `registrociberve-incident-audit`, base `incident_audit_reviewed`: 360 incidentes, 1.411 fuentes, 261 víctimas y 372 relaciones víctima–incidente. La búsqueda de `Pirámide`, `Piramide`, `segurospiramide.com`, `Seguros Pirámide` y `Gunra` en títulos/descripciones, nombres/dominios/webs de víctimas y URL/título/editorial/campos de fuentes devolvió **cero coincidencias** en las tres capas.

Las coincidencias cercanas no son duplicados: `GJsVEnOBA9CbIpL6nTfIK` es C.A. de Seguros La Occidental (ALPHV/BlackCat, 2023-04-21); `yDe8rVkO47Pc8XPtqUHk5` es Estar Seguros (Brain Cipher, 2024); `sgf5Vxt1KYeSkhSgcue` es La Mundial de Seguros (FunkSec, 2024); `Ux61fXwe7BKhOyV819E4g` es Oriental de Seguros (The Gentlemen, 2025); y `rZcWQDlO4Uw_m-0Lfb39-` es Portillo Seguros (FreshTools, 2026). Tienen entidades, dominios, actores o fechas diferentes. No se encontró una fuente reutilizada del candidato en el conjunto de 360.

## Revisión individual de fuentes propuestas

Las claves son distintas aunque las fuentes repitan los mismos campos. La fecha de acceso indicada es 2026-09-08 UTC.

### PIR-01 — Ransomware.live

- **URL canónica:** https://www.ransomware.live/id/UGlyw6FtaWRlIFNlZ3Vyb3NAZ3VucmE
- **Identidad/calidad:** Ransomware.live; la página identifica autor/editor `Julien Mousqueton`. Es un tracker secundario (primario sólo para lo que su propia página muestra), no una declaración de la víctima ni una prueba forense.
- **Publicación/evento:** renderizado muestra `Discovered 2026-06-30 12:25 UTC` y `Est. attack date 2026-06-30`; metadescripción dice que Ransomware.live descubrió que Pirámide fue reclamada por Gunra.
- **Acceso/método:** página abierta y leída con Chromium/Playwright independiente; no se usó HTTP status como verificación.
- **Contenido exacto que apoya:** nombre `Pirámide Seguros`, dominio `segurospiramide.com`, grupo `Gunra`, fecha de descubrimiento/estimación y campos del tracker: `Compromised Employees: 0`, `Compromised Users: 708`, `Third Party Employee Credentials: 8`, `External Attack Surface: 31`; también “Infostealer activity detected by HudsonRock”.
- **Limitaciones:** no muestra post original de Gunra, archivo, muestra, nota de rescate, acceso interno, cifrado, exfiltración ni confirmación de Pirámide. La propia página dice que sólo indexa información pública y no obtiene el contenido robado; sus métricas son telemetría.
- **Corroboración/archivo:** no se encontró un archivo independiente ni una confirmación primaria. Las otras fichas repiten la misma asociación.
- **X/browser:** no hay post X enlazado en la página.
- **Veredicto:** **apoya parcialmente** que el tracker publicó el reclamo y la identidad dominio–entidad; no apoya que ocurriera una intrusión.

### PIR-02 — SOCRadar

- **URL canónica:** https://socradar.io/blog/data-breach/piramide-seguros-gunra-ransomware-2026/
- **Identidad/calidad:** SOCRadar Cyber Intelligence; análisis secundario de inteligencia, no fuente de la víctima.
- **Publicación/evento:** título “Pirámide Seguros Data Breach”; el artículo está rotulado `Alleged`, `Published: Jun 30, 2026`, actor Gunra y fecha de incidente Jun 30, 2026.
- **Acceso/método:** en la inspección Playwright del propietario la URL mostró la página de protección Cloudflare (“Just a moment”); no se marca como verificación directa local. El índice web expuso el resumen, pero los snippets no se cuentan como inspección. Root informó que pudo leer el artículo completo y confirmó su lenguaje cauteloso.
- **Contenido exacto que apoya:** Gunra habría listado a una aseguradora venezolana; SOCRadar atribuye a su telemetría aproximadamente 25 registros recientes de credenciales en cuentas externas/de tomadores, no credenciales internas de empleados.
- **Limitaciones:** “Alleged” y el descargo de que la información proviene de portales públicos; no hay declaración de Pirámide, evidencia forense, muestra autenticada ni prueba de que la telemetría sea de una intrusión de Gunra. No convierte 25 registros en usuarios afectados.
- **Corroboración/archivo:** no hay confirmación oficial o regulatoria localizada. Ransomware.live, Jordi y HookPhish son derivados o resúmenes.
- **X/browser:** no hay un post X específico citado por el artículo.
- **Veredicto:** **apoyo parcial condicionado** (fuente útil para documentar el reclamo/telemetría; acceso directo del propietario bloqueado y sin confirmación primaria).

### PIR-03 — Jordi Serrano / KAIROS

- **URL canónica:** https://jordiserrano.me/blog/piramide-seguros
- **Identidad/calidad:** Jordi Serrano, panel KAIROS/IntelTracker; resumen secundario de inteligencia, confianza declarada `medium`, prioridad analítica baja.
- **Publicación/evento:** página renderizada con `Pirámide Seguros`, `RANSOMWARE`, `30 Jun 2026`; metadatos `article:published_time=2026-06-30T00:00:00Z` y autor Jordi Serrano.
- **Acceso/método:** página abierta y leída con Chromium/Playwright; contenido visible completo.
- **Contenido exacto que apoya:** afirma un reporte de ransomware contra Pirámide y atribuye Gunra, pero dice `0 IOC`, ningún dato expuesto disponible y ningún detalle confirmado del impacto. Enumera enlaces de actor/OSINT, no evidencia de la víctima.
- **Limitaciones:** presenta como “confirmado” que fue ransomware y sugiere encriptación en el texto explicativo, aunque admite que no hay datos expuestos ni IOCs. No aporta post original, prueba técnica ni declaración de Pirámide.
- **Corroboración/archivo:** sólo enlaces del mismo ecosistema; no independiente.
- **X/browser:** no contiene post X específico.
- **Veredicto:** **parcial** para fecha, entidad y existencia de un resumen; **no** para intrusión, cifrado, actor verificado o impacto.

### PIR-04 — HookPhish

- **URL canónica:** https://www.hookphish.com/blog/ransomware-group-gunra-hits-piramide-seguros/
- **Identidad/calidad:** HookPhish team / `Admin`; noticia secundaria automatizada o feed de threat intelligence.
- **Publicación/evento:** página renderizada `June 30, 2026`; tabla muestra fecha de brecha y descubrimiento `Jun 30, 2026, 12:25 UTC`, región VE y dominio.
- **Acceso/método:** página abierta y leída con Chromium/Playwright; contenido y descargo visibles.
- **Contenido exacto que apoya:** repite que Gunra habría afectado a Pirámide Seguros, el dominio, país, sector y hora; el campo `Summary` aparece `[AI generated] N/A`.
- **Limitaciones:** no presenta post del actor, evidencia, impacto ni datos; su descargo dice que la información procede de feeds públicos. Es una repetición, no corroboración independiente.
- **Corroboración/archivo:** coincide en fecha, dominio y actor con Ransomware.live/SOCRadar, probablemente por dependencia común.
- **X/browser:** sólo tiene enlaces de compartir a `twitter.com/intent/tweet` y a la cuenta `@hookphish`; no son posts del incidente.
- **Veredicto:** **parcial** para documentar que un tercero republicó el reclamo; no confirma ataque.

### PIR-05 — Sitio oficial de Pirámide Seguros (control de identidad y ausencia de aviso)

- **URL canónica:** https://segurospiramide.com/
- **Identidad/calidad:** sitio de la entidad; fuente primaria para identidad, productos y operación pública, no para el hecho investigado.
- **Acceso/método:** URL y variante `www` renderizadas con Chromium/Playwright el 2026-09-08.
- **Contenido exacto que apoya:** título “Empresa de seguros en Venezuela | Pirámide Seguros”, productos para personas/automóvil/patrimoniales, “81.279 Asegurados”, “19 Sucursales” y servicios operativos. En la página visible no hay comunicado de ciberincidente.
- **Limitaciones:** la accesibilidad/continuidad del sitio en septiembre no refuta ni prueba un evento de junio; no se encontró allí confirmación, negación ni fecha de intrusión.
- **Corroboración/archivo:** coincide la identidad y dominio con el boletín sectorial y las fichas secundarias.
- **X/browser:** el sitio enlaza `https://twitter.com/SegPiramide?s=20`; el perfil `https://x.com/SegPiramide/with_replies` renderizó “Seguros Pirámide”, `@SegPiramide`, bio venezolana, unión noviembre de 2018 y 1.712 posts, pero la línea de publicaciones mostró “Something went wrong”. No se obtuvo ningún post específico del 30-jun, texto, fecha de post o media. La búsqueda X exigió inicio de sesión. No se usa como evidencia del incidente.
- **Veredicto:** **apoya identidad/geografía, no el incidente**.

### PIR-06 — Boletín de cifras del mercado asegurador (SUDEASEG, hospedaje NotiSeguros)

- **URL canónica:** https://notiseguros.net/wp-content/uploads/2026/03/Boletin-Cifras-Nro-52-Febrero-2026-bS.pdf
- **Identidad/calidad:** PDF público de 58 páginas con logotipo SUDEASEG; metadatos de creación 2026-03-11 y contenido enero–febrero de 2026. El host es NotiSeguros, por lo que se trata como boletín sectorial autoritativo/mirror, no como fuente de incidente.
- **Acceso/método:** PDF accesible; lectura de texto y revisión visual de páginas 10, 11 y 13. La página 10 lista `PIRÁMIDE C.A.` en noveno lugar de primas netas; la página 11 muestra su composición de ramos y la página 13 su posición 8 en enero/9 en febrero.
- **Contenido exacto que apoya:** Pirámide C.A. era una aseguradora del mercado venezolano durante el periodo previo al reclamo. No menciona Gunra, ransomware, brecha, credenciales ni indisponibilidad.
- **Limitaciones:** no establece que `segurospiramide.com` haya sufrido un incidente ni vincula la empresa con la telemetría.
- **Corroboración/archivo:** el sitio oficial y el perfil corporativo de LinkedIn coinciden en entidad/Caracas; no hay corroboración del evento.
- **X/browser:** no aplica; no contiene post X del incidente.
- **Veredicto:** **apoya sólo identidad y alcance sectorial**; irrelevante para confirmar el reclamo.

## Búsqueda acotada y controles de independencia

Se hicieron tres lotes de búsquedas web dirigidas: identidad/dominio oficial; `site:x.com` para Pirámide/Gunra; y comunicados, incidente de seguridad y `site:sudeaseg.gob.ve`. No se localizó una declaración de Pirámide, aviso de SUDEASEG/CERT, nota forense, muestra verificable ni post X específico. La cuenta X oficial fue inspeccionada en navegador real como se indicó arriba; no se sustituyó esa inspección por HTTP status o snippet. Google no se reintentó tras el desafío ya documentado en el paquete de descubrimiento.

Los cuatro registros del supuesto ataque (Ransomware.live, SOCRadar, Jordi y HookPhish) son convergentes pero no independientes: comparten el mismo día, dominio y actor y carecen de artefacto primario visible. La telemetría de infostealer puede indicar exposición de cuentas, pero no demuestra compromiso de la compañía, relación causal con Gunra ni cantidad de afectados.

## Datos de admisión propuestos

- **Víctima/asociación:** una organización `Pirámide Seguros, C.A.`; dominio `segurospiramide.com`; Venezuela; sector financiero/seguros; entidad privada. No añadir aliases no respaldados ni confundirla con aseguradoras del mismo mercado.
- **Cronología:** `2026-06-30` como `publicly_reported_at`/`attacker_claimed_at` y fecha primaria del reclamo; `probable_start_date` desconocida; ventana 2026-06-22–30 sólo como telemetría atribuida a SOCRadar, si se conserva en una nota de fuente.
- **Clasificación:** mantener “reclamo de ransomware” como descripción, con clasificación/evento no determinado hasta confirmación; no registrar intrusión confirmada. Vector, acceso, cifrado, actor verificado y atribución técnica: desconocidos.
- **Impacto:** exfiltración, fuga de datos, credenciales, datos personales/pago, sistemas afectados, personas afectadas, indisponibilidad, pérdidas y downtime: desconocidos. No usar 25 ni 708 como `affected_person_count`.
- **Verificación:** `has_official_statement=false`; faltan comunicado de la compañía, notificación regulatoria, peritaje, logs o muestra autenticada. La fuente más fuerte disponible sólo prueba la publicación del reclamo, no el hecho subyacente.
- **Severidad:** `unknown`; no derivarla de “High” de SOCRadar ni de etiquetas del tracker.
- **Estado:** `pending_verification` hasta conseguir confirmación independiente específica de la entidad o evidencia técnica autenticable. Si la política editorial exigiera exclusivamente incidentes confirmados, este registro sería candidato a rechazo posterior; ese cambio queda para Root.

## Reconciliación de Root

Root acepta **únicamente la propuesta `pending_verification`**, no una inclusión
en el listado principal. Revisó la matriz PIR-01–PIR-06 y abrió directamente el
artículo completo PIR-02 mediante el lector web; confirmó el rótulo `Alleged`,
la publicación del 30 de junio y que la telemetría descrita se refiere a portales
de clientes, no prueba una intrusión corporativa. La lectura de Root no convierte
el intento bloqueado del navegador del propietario en una inspección exitosa.
La búsqueda adicional de Root sobre los 360 títulos/descripciones no encontró
Pirámide; el propietario documentó también fuentes y entidades.

Correcciones de la propuesta: usar el título **“Reclamo atribuido a Gunra contra
Pirámide Seguros, reportado por rastreadores en junio de 2026”** y una descripción
sin conteos de credenciales; esos conteos se conservan sólo como contenido
atribuido de fuentes, no como impacto. `publicly_reported_at` y
`primary_timeline_date`: `2026-06-30`; dejar `attacker_claimed_at` sin fijar hasta
verificar el artefacto original. La fecha de intrusión queda desconocida en la
narrativa: no existe un campo `probable_start_date` en este esquema.

No se encontró declaración oficial: esto describe el resultado de la búsqueda,
no demuestra que no exista. No hay post X del incidente verificado. Se acepta
el paquete como revisión individual terminada con limitaciones explícitas, no
como prueba de compromiso. Sin DML, publicación ni cambios en estadísticas.
