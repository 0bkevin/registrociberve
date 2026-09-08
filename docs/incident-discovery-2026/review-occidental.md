# Revisión individual: La Occidental / Gunra (4 de septiembre de 2026)

Paquete de admisión individual. Revisión **2026-09-08 UTC** por
`/root/review_occidental` (Luna/xhigh). Sin
escrituras, contacto, escaneos, acceso a foros ni descarga de datos.

## Asignación y disposición

- **Clave de candidato:** `la-occidental-gunra-2026-09-04`.
- **ID estable propuesto:** `la-occidental-gunra-2026-09-04` (provisional).
- **Víctima/alias:** C.A. de Seguros La Occidental / Seguros La Occidental;
  dominio reclamado `laoccidental.com`.
- **Veredicto del propietario:** **proponer `pending_verification`** con razón
  `insufficient_evidence`; no inclusión todavía y no rechazo automático.
- **Root review:** revisado, 2026-09-08; mantener candidato de investigación
  pendiente por relación de duplicado no resuelta, sin nueva fila ni fusión.
- **Acción de base de datos:** ninguna.

2026-09-04 es fecha de descubrimiento/publicación, no de intrusión probada. La
ficha de Ransomware.live muestra
“Duplicate Entry” y enlaza una búsqueda que devuelve exactamente dos entradas:
la nueva Gunra y la antigua ALPHV/BlackCat. Un actor y una fecha más recientes
no demuestran por sí solos un segundo ataque.

## Evento, alcance e identidad

**Título prudente propuesto:** *Gunra incluyó a C.A. de Seguros La Occidental en
un reclamo público (4 de septiembre de 2026)*.

**Descripción propuesta:** El 4 de septiembre de 2026, Ransomware.live registró
una ficha que atribuye a Gunra un reclamo contra `laoccidental.com`, asociado a
C.A. de Seguros La Occidental, aseguradora venezolana. SOCRadar, GalaxyWarden y
Recent Breaches repiten la existencia de esa publicación, pero sus páginas no
aportan confirmación de la víctima ni evidencia forense. La propia ficha marca
la entrada como duplicada; por tanto, podría ser un evento distinto o una
relistación/reutilización del reclamo o material de 2023. Intrusión, cifrado,
exfiltración, volumen, personas afectadas, vector, indisponibilidad y
atribución técnica permanecen desconocidos.

- **Identidad y geografía:** el sitio oficial
  `https://laoccidental.grupodgfarm.com/` identifica a Seguros La Occidental,
  fundada en 1956, con dirección en La Urbina, Caracas, Venezuela, RIF
  J-070011300, y productos de seguros. LinkedIn de la entidad también muestra
  origen en Maracaibo/Zulia y sede en Caracas. Esto establece el vínculo
  venezolano, no el incidente ni que el dominio actual y el dominio reclamado
  sean técnicamente el mismo servicio.
- **Cronología:** 2026-09-04 como `publicly_reported_at` y fecha primaria del
  reclamo; fecha real de acceso/ataque, duración, recuperación y cualquier
  publicación de archivos: desconocidas.
- **Tipo/actor/vector:** reclamo de ransomware/extorsión atribuido a Gunra.
  No registrar ransomware ejecutado, actor confirmado, phishing, explotación,
  credenciales, cifrado o exfiltración.
- **Impacto:** desconocido. Los valores de la ficha (300 GB, 10 empleados,
  30 usuarios y 7 credenciales de terceros) son telemetría o afirmaciones del
  ecosistema del tracker; no son conteos admitidos de registros o personas.
  No asignar severidad a partir de “High” o “Confidence 100%”.

## Comprobación de duplicados

Se ejecutaron consultas de solo lectura en el contenedor
`registrociberve-incident-audit`, base `incident_audit_reviewed`, contra los 360
incidentes y sus tablas de víctimas y fuentes. La búsqueda de Occidental,
La Occidental, `laoccidental.com` y Gunra encontró una sola fila de la misma
entidad: **`GJsVEnOBA9CbIpL6nTfIK`**, incluida, con fecha primaria 2023-04-21.
No existe fila 2026 para este candidato.

La fila existente describe un reclamo de **ALPHV/BlackCat** del 21 de abril de
2023. Sus fuentes son una captura extensa de Ransomware.live (URL antigua), el
post exacto de FalconFeeds.io en X `1649413023298207752`, BreachSense (descubierto
24 de abril) y DataBreaches.Net (1 de mayo, sin aviso o respuesta de la
aseguradora). El registro dice que las 27 capturas aparentes muestran categorías
de seguros, identificación, recibos bancarios y hojas de cálculo, pero no
autentica documentos ni confirma acceso, cifrado o exfiltración. La búsqueda
actual de Ransomware.live confirma que la entrada 2023 y la nueva Gunra son
registros separados del tracker, no dos pruebas independientes.

La diferencia de actor, fecha y URL permite un candidato separado **pendiente**,
pero la advertencia y el posible reuso impiden llamarlo evento nuevo. Si Root no
encuentra evidencia de segunda intrusión, debe actualizar
`GJsVEnOBA9CbIpL6nTfIK`, no crear otra fila.

## Revisión individual de fuentes

Fecha de acceso de las fuentes: **2026-09-08 UTC**. Los URLs actuales no tienen
una captura archivada independiente localizada en esta revisión.

### OCC-01 — Ransomware.live

- **URL y método:**
  https://www.ransomware.live/id/T2NjaWRlbnRhbEBndW5yYQ . Página completa
  renderizada y leída con Chromium independiente indicado por la tarea; no se
  usó HTTP status como inspección.
- **Identidad/calidad:** tracker secundario; fuente primaria sólo de lo que su
  propia ficha publica. La página atribuye la entrada a Gunra, muestra
  descubrimiento 2026-09-04 06:58 UTC, ataque estimado 2026-09-04, dominio,
  sector de seguros, y advertencia de duplicado.
- **Contenido/límite:** muestra “Data exfiltrated 300 GB”, 10 empleados, 30
  usuarios y 7 credenciales de terceros. Son campos no autenticados del
  tracker; no prueban intrusión, exfiltración, tamaño, afectados ni vector. La
  página declara que sólo indexa material público y no obtiene datos robados.
- **Corroboración/veredicto:** la búsqueda de dominio enlazada devuelve también
  la ficha ALPHV 2023. Sin archivo primario, aviso oficial o evidencia técnica.
  **Apoya la existencia y fecha de la ficha; apoyo parcial para el incidente.**

### OCC-02 — SOCRadar

- **URL y método:**
  https://socradar.io/free-tools/ransomware-intelligence/victims/occidental-gunra-d03968b4
  abrió una pantalla Cloudflare “Just a moment...” en el Chromium real; no se
  marca como inspección directa. El índice de búsqueda expuso título y campos,
  pero los snippets no se cuentan como evidencia.
- **Identidad/calidad:** inteligencia secundaria. El índice muestra Occidental,
  `laoccidental.com`, Gunra, Venezuela, “Discovered” y “Attack date” del 4 de
  septiembre, estado “Claimed”, confianza 100% y severidad Medium; también
  clasifica el sector como Energy & Utilities, inconsistente con la ficha de
  seguros.
- **Límite/corroboración:** “100%” es la confianza editorial del tracker, no
  probabilidad de compromiso. No se obtuvo post de Gunra, aviso, muestra,
  forense ni datos; coincide con Ransomware.live por dependencia común.
  **Veredicto: unavailable/partial; sólo documenta una ficha secundaria no
  inspeccionada directamente.**

### OCC-03 — GalaxyWarden

- **URL y método:**
  https://www.galaxywarden.com/blog/breach/occidental-gunra-2026-09 . Página
  HTML completa renderizada y leída con Chromium independiente.
- **Identidad/calidad:** análisis editorial secundario; fecha visible 4 de
  septiembre de 2026. Declara expresamente “Unverified claim”, atribuye el
  origen al leak-site de Gunra vía Ransomware.live y dice que Occidental no ha
  confirmado.
- **Contenido/límite:** apoya que Gunra nombró a la aseguradora y alegó datos
  internos/credenciales de clientes y advierte que un listing puede reciclar
  datos o exagerar. No prueba compromiso, archivos tomados, credenciales,
  afectados o método.
- **Corroboración/veredicto:** comparte propiedad con Recent Breaches y cita el
  mismo tracker, por lo que no es corroboración independiente. **Apoyo parcial
  para publicación y cautela; no confirma el evento subyacente.**

### OCC-04 — Recent Breaches

- **URL y método:**
  https://recentbreaches.com/breach/occidental-gunra-2026-09 . Página completa
  renderizada y leída en navegador real.
- **Identidad/calidad:** agregador/editorial secundario, publicado 4-sep-2026;
  el artículo indica que el material es una acusación no verificada y que el
  número de personas y tipos de datos no están divulgados.
- **Contenido/límite:** apoya que la organización fue listada por Gunra en esa
  fecha y que la fuente primaria declarada es el leak-site. Dice que no hay
  detalle de acceso, volumen, rescate, archivos publicados o confirmación de
  Occidental. “HIGH” es estimación, no auditoría; el texto fue compilado con IA.
- **Corroboración/veredicto:** comparte propiedad con GalaxyWarden y agrega la
  misma fuente Ransomware.live. **Apoyo parcial para la existencia del reporte;
  no es independencia ni prueba de intrusión.**

### OCC-05 — sitio oficial de La Occidental (identidad)

- **URL y método:** https://laoccidental.grupodgfarm.com/ . Sitio completo
  renderizado y leído con Chromium el 2026-09-08; no es fuente del incidente.
- **Identidad/calidad:** fuente primaria de identidad corporativa. Muestra
  Seguros La Occidental, fundación en 1956, RIF J-070011300, productos,
  `info@laoccidental.com` y dirección en La Urbina, Caracas, Venezuela.
- **Contenido/límite:** confirma organización y geografía; en el contenido
  visible no aparece comunicado de ciberincidente, Gunra, indisponibilidad ni
  notificación. La continuidad del sitio no refuta ni prueba un ataque.
- **Corroboración/veredicto:** coincide con el nombre, dominio de contacto y
  registro venezolano, pero no convalida la ficha ni cantidades.
  **Apoya identidad únicamente; irrelevante para confirmar el incidente.**

No se encontró un post X exacto de 2026 que nombrara a Gunra y a La Occidental;
por ello no se atribuye texto, cuenta, fecha o media a X. El post de
FalconFeeds de 2023 pertenece al incidente antiguo y fue comparado mediante la
fuente conservada en la base, no usado como corroboración del reclamo 2026.

## Búsqueda de confirmación independiente

Cinco consultas dirigidas (`"La Occidental" ciberataque septiembre 2026`,
`"La Occidental" ransomware Gunra`,
`site:laoccidental.grupodgfarm.com comunicado ciberseguridad OR incidente`;
`site:sudeaseg.gob.ve "La Occidental" 2026 incidente`; y
`site:x.com "Occidental" "Gunra"` (también variantes con
`laoccidental.com`). Sólo reaparecieron trackers, páginas de identidad o el
registro ALPHV 2023. No surgió comunicado, regulador, CERT, forense, muestra
autenticada o post X específico. No se reintentó Google tras el bloqueo de
`private-leads.md`.

## Datos de admisión propuestos y reconciliación pendiente

- Registrar, si Root mantiene candidato separado, sólo una asociación con C.A.
  de Seguros La Occidental, Venezuela, sector seguros, fecha pública
  2026-09-04 y actor **atribuido** Gunra.
- Clasificación: reclamo público de ransomware/extorsión; vector, acceso,
  cifrado, exfiltración, datos, personas, disponibilidad, pérdidas y severidad
  `unknown`. `has_official_statement=false`.
- Estado recomendado: **`pending_verification` / `insufficient_evidence`**,
  condicionado a confirmar que la ficha 2026 representa un evento distinto del
  registro ALPHV 2023. Si no se demuestra evento nuevo, proponer una
  **actualización del registro `GJsVEnOBA9CbIpL6nTfIK`** con la ficha Gunra como
  evidencia posterior/posible relisting, sin sumar un incidente.

## Reconciliación de Root

Root inspeccionó en Chromium la ficha Gunra (incluida la advertencia de
duplicado), abrió el sitio corporativo y leyó directamente la descripción del
registro 2023 en el clon. Revisó las cinco tarjetas y el resultado de búsquedas
del propietario. Hay nueva publicación de un reclamo; **no se ha establecido
un nuevo incidente subyacente**.

Decisión: **hold / posible duplicado no resuelto**, estado candidato
`pending_verification`, razón `possible_duplicate`. No crear fila nueva por
ahora ni fusionar la ficha con 2023 como si se hubiera probado la reutilización.
La falta de prueba de una nueva intrusión tampoco prueba que sea el mismo evento:
Root no acepta la instrucción condicional del borrador de actualizar 2023
automáticamente. Se conserva el vínculo posible a `GJsVEnOBA9CbIpL6nTfIK` en
este paquete. Una futura nota de relación debe decir que sigue sin resolverse.

La cifra 300 GB, telemetría y etiquetas de confianza no se convierten en campos
de impacto. SOCradar permanece como acceso bloqueado del propietario y no se
trata como fuente primaria inspeccionada. La web de la aseguradora confirma
identidad venezolana, no el supuesto ataque. Sin post X nuevo verificado.

Revisión individual terminada; candidato retenido, no incidente nuevo aceptado.
Sin DML, actualización del caso anterior ni publicación.
