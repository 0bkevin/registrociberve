# Revisión individual: suspensión temporal de Instagram de El Pitazo

**Disposición vigente de Root: `excluded` / `outside_scope` (2026-09-08).**
La aclaración posterior del usuario excluye las suspensiones por copyright sin
un ataque independiente sustentado. La propuesta histórica de inclusión queda
revocada; se conservan las fuentes. Ver la decisión de alcance al final.

## Asignación y disposición

- **Candidate key / ID estable propuesto:** `el-pitazo-instagram-copyright-reports-2026-05-25`.
- **Propietario individual:** `/root/review_pitazo`, Luna/xhigh. Revisión: 8 de septiembre de 2026.
- **Veredicto histórico del propietario:** proponer **incluido**, con confianza media para la suspensión y recuperación, y baja-media para la coordinación de reportes. Superado por la aclaración de alcance.
- **Root review vigente:** `excluded` / `outside_scope`; 8 de septiembre de 2026.
- **Database action:** ninguna.

## Evento y alcance

**Título propuesto:** *El Pitazo recuperó su cuenta de Instagram tras una suspensión temporal por reportes de copyright (25–26 de mayo de 2026).* El medio venezolano `@ElPitazoTV` informó que Instagram le notificó una suspensión el 25 de mayo, aproximadamente a las 15:30 VET, por supuestas infracciones de derechos de autor; tras apelar, la cuenta fue restituida durante la mañana del 26 y el medio dijo que Meta reconoció que no había violación. La alegación de reportes coordinados no proviene de Meta ni identifica denunciantes.

La entidad afectada es El Pitazo, medio independiente venezolano; la superficie es su cuenta principal de Instagram y su distribución pública. Base exacta: suspensión y nota oficial el **25 de mayo de 2026** (18:44 VET); restauración el **26 de mayo** (11:12 VET); Efecto Cocuyo el **28 de mayo** (13:14 VET); Espacio Público el **3 de julio**. El incidente se limita a Instagram. El Short de YouTube descrito por Efecto Cocuyo queda separado.

La clasificación recomendada es disponibilidad temporal y abuso del proceso de reportes de copyright; el vector es desconocido. No hay evidencia de credenciales, intrusión, acceso interno, exfiltración, pérdida de datos o daño web. La atribución es desconocida: la red troll aporta contexto, no prueba de reportes ni operador compartido. El precedente `qpev-false-copyright-restriction-2023-03-04` permite tratar abuso de proceso y disponibilidad editorial dentro del alcance, sin convertir moderación ordinaria en ciberincidente.

## Comprobación de duplicados

Leí el ledger y el informe y ejecuté una consulta de solo lectura sobre los **360 registros** de `incident_audit_reviewed`, comparando víctimas, fechas, dominios y fuentes. No existe una fila de 2026 para Instagram de El Pitazo. Vecinos: `qpev-false-copyright-restriction-2023-03-04` (El Nacional/QPEV, mismo patrón, fecha y víctimas distintas); `el-pitazo-ddos-2017-03-09`, `pIBNukPRjrEvDna3HhDuH` y `3P32wC-JM5wnfqAxAuFJI` (web/DDoS o bloqueos 2017–2018); `I-KVwzXK4SmYdBqfSYMhj` (sitio/acervo, 2025); `el-pitazo-whatsapp-phishing-2023-05-26` (suplantación, 2023). Son distintos. Armando.Info mayo de 2026 tampoco se fusiona: proximidad no prueba operación única.

## Revisión individual de fuentes

### S1 — Restitución publicada por El Pitazo

- **URL:** [El Pitazo, “¡Estamos de vuelta! El Pitazo recupera su cuenta de Instagram”](https://elpitazo.net/politica/estamos-de-vuelta-el-pitazo-recupera-su-cuenta-de-instagram/).
- **Acceso, identidad y fecha:** HTML completo abierto el 8 de septiembre de 2026. Redacción El Pitazo; publicado el 26 de mayo de 2026.
- **Contenido y soporte:** identifica `@elpitazotv`, la suspensión del día anterior, reportes por copyright, apelación prioritaria y restitución durante la mañana del 26. Atribuye al medio la lectura de “ataque coordinado”.
- **Límites y corroboración:** no es comunicación de Meta ni muestra aviso, registros o denunciantes. Corrobora con el [reporte original](https://elpitazo.net/tecnologia/cuenta-de-instagram-de-el-pitazo-fue-suspendida-este-25may/), Efecto Cocuyo y Espacio Público. X no aplica. **Veredicto: apoya** suspensión, apelación y recuperación; coordinación alegada.

### S2 — Aviso original de suspensión

- **URL:** [El Pitazo, “Cuenta de Instagram de El Pitazo fue suspendida este #25May”](https://elpitazo.net/tecnologia/cuenta-de-instagram-de-el-pitazo-fue-suspendida-este-25may/).
- **Acceso, identidad y fecha:** HTML completo abierto el 8 de septiembre de 2026. Redacción El Pitazo; publicado el 25 de mayo de 2026, metadatos 18:44 VET.
- **Contenido y soporte:** relata suspensión tras una notificación de Instagram por copyright, hora aproximada 15:30 VET, opción de apelar y efecto sobre el canal principal de distribución. No afirma una red coordinada.
- **Límites y corroboración:** el aviso no está reproducido ni identifica denunciantes o causa técnica. Coincide con S1, Efecto Cocuyo y Espacio Público. X no aplica. **Veredicto: apoya** inicio, hora y disponibilidad; no compromiso ni actor.

### S3 — Efecto Cocuyo

- **URL:** [Efecto Cocuyo, “El Pitazo recupera su cuenta de Instagram tras suspensión y denuncia censura en Youtube”](https://efectococuyo.com/la-humanidad/el-pitazo-recupera-su-cuenta-de-instagram-tras-suspension-y-denuncia-censura-en-youtube/).
- **Acceso, identidad y fecha:** artículo completo abierto el 8 de septiembre de 2026; Efecto Cocuyo, medio venezolano independiente, 28 de mayo, 13:14 VET. Es corroboración secundaria dependiente en parte de El Pitazo.
- **Contenido y soporte:** repite suspensión del 25, restitución del 26, reportes y revisión de Meta sin infracción; describe el efecto distributivo. También relata la retirada de un Short de YouTube.
- **Límites y corroboración:** no aporta respuesta independiente de Meta ni artefactos de reportes. YouTube queda separado. Corrobora S1–S2 y Espacio Público. X no aplica. **Veredicto: apoya parcialmente**, con dependencia de la víctima.

### S4 — Espacio Público

- **URL:** [Espacio Público, “Censura y derechos de autor en plataformas digitales”](https://espaciopublico.ong/censura-y-derechos-de-autor-en-plataformas-digitales/amp/).
- **Acceso, identidad y fecha:** HTML/AMP completo abierto el 8 de septiembre de 2026; Espacio Público, organización venezolana de libertad de expresión, publicado el 3 de julio (metadatos). Análisis secundario.
- **Contenido y soporte:** sitúa suspensión el 25 y restitución al día siguiente; distingue Armando.Info y cita Efecto Cocuyo. Advierte que reclamo legítimo, falso positivo y abuso coordinado no son equivalentes.
- **Límites y corroboración:** no examina telemetría, aviso de Meta ni reportantes; depende parcialmente de El Pitazo. Corrobora fechas de S1–S3 y aporta marco de alcance. X no aplica. **Veredicto: apoya parcialmente** hecho y contexto, no atribución.

### S5 — Investigación de la red de cuentas troll (contexto solamente)

- **URL:** [El Pitazo, “Una red troll en Instagram atacó a medios venezolanos y elogió a Fospuca y a Elarba”](https://elpitazo.net/alianzas/una-red-troll-en-instagram-ataco-a-medios-venezolanos-y-elogio-a-fospuca-y-a-elarba/).
- **Acceso, identidad y fecha:** HTML completo abierto el 8 de septiembre de 2026; Redacción El Pitazo, 25 de mayo de 2026. Investigación de comentarios de Instagram, no informe de Meta.
- **Contenido y soporte:** describe 88 cuentas inauténticas, su antigüedad, comentarios contra Armando.Info y elogios a Fospuca; señala la suspensión de El Pitazo ese día. La relación es inferencia, no vínculo técnico.
- **Límites y corroboración:** no demuestra que esas cuentas reportaran copyright, quién las controlaba o causalidad. Los embeds de Instagram no bastan. X no aplica. **Veredicto: contexto solamente; no admitir actor, campaña común ni nuevas víctimas.**

### S6 — Post exacto de recuperación en Instagram

- **URL:** [reel de César Batiz, `DYzdbqcs1PI`](https://www.instagram.com/reel/DYzdbqcs1PI/).
- **Acceso, identidad y fecha:** inspeccionado el 8 de septiembre con Chromium/Playwright independiente. Mostró `cesarbatiz`, fecha **26 de mayo**, reel con video y texto que anuncia el regreso de `@elpitazotv`, agradece gestiones y menciona el video de Carlos Erik Malpica.
- **Contenido y soporte:** confirmación social de primera parte por el director, consistente con S1. No es comunicación de Meta ni muestra el motivo interno.
- **Límites y corroboración:** el perfil `https://www.instagram.com/elpitazotv/` llevó a login; no se usó como prueba. El reel mostró texto, cuenta, fecha y media. **Veredicto: apoya** recuperación; no reportes, actor o daño técnico.

## Búsqueda social y controles de acceso

El perfil de X [@ElPitazoTV](https://x.com/ElPitazoTV/with_replies) mostró identidad, sitio y seguidores; la pestaña de publicaciones dio error. La búsqueda del 24–28 de mayo redirigió a login. No se recuperó un post X exacto con texto, fecha y media, por lo que no corrobora. Instagram del medio mostró login; el reel S6 sí fue inspeccionable. No se usaron códigos HTTP, snippets ni páginas genéricas.

## Datos de admisión propuestos

- **Entidad/víctima:** El Pitazo / El Pitazo C.A.; Venezuela; cuenta de Instagram `@ElPitazoTV`/`@elpitazotv`.
- **Cronología:** 25 mayo 2026, ~15:30 VET, suspensión notificada; 26 mayo, mañana, apelación y restitución; 25–28 mayo, divulgación pública. Mantener la fecha de evento como rango 25–26, no como fecha de publicación de Efecto o Espacio Público.
- **Clasificación/vector/impacto:** `other` o abuso de reportes de copyright; vector desconocido; disponibilidad temporal de Instagram. Confidencialidad, integridad, credenciales, datos y pérdidas: desconocidos. YouTube queda fuera.
- **Verificación:** media para suspensión/recuperación por S1–S4 y S6; baja-media para reportes coordinados, sólo atribución de víctima y S5. No asigno severidad final a partir de una denuncia; si es obligatoria, limitarla a disponibilidad de canal y revisarla por Root.
- **Estado propuesto:** **incluido**, razón editorial en español: “Suspensión temporal de una cuenta periodística venezolana por reportes de copyright que fue revertida tras apelación; el abuso del proceso produjo indisponibilidad comprobable, pero no se demuestra compromiso de credenciales, actor, intrusión ni pérdida de datos”.

## Reconciliación histórica de Root — inclusión superada por la decisión de alcance

Root abrió el aviso original del 25/05, la restitución publicada el 26/05,
Efecto Cocuyo y Espacio Público; revisó las seis fichas y la inspección del reel
por el propietario. Los dos primeros son declaraciones primarias de la víctima,
no de Meta. La búsqueda de inventario y las diferencias de fecha/superficie
permiten tratarlo como caso distinto de las filas previas.

**Decisión propuesta: `included`, razón `documented_platform_process_abuse`.**
La suspensión y restitución están documentadas; la coordinación maliciosa y
falsedad de los reportes siguen siendo alegaciones. Corregir la razón editorial
del borrador para que no diga como hecho probado que “el abuso produjo” la
indisponibilidad: registrar suspensión tras reportes y presunto abuso. No
atribuirlo a la red troll, a un empresario ni a un operador compartido.

Fecha primaria/pública: `2026-05-25`; recuperación declarada durante la mañana
del 26/05. **11:12 VET es hora de publicación, no hora probada de recuperación**;
18:44 VET también es publicación del aviso, distinta de la notificación
aproximada a las 15:30. Vector y severidad `unknown`; clasificación primaria
`availability`, sin afirmar compromiso de credenciales. No adjuntar S5 como
prueba causal; S6 sólo para la recuperación que anuncia el director. YouTube
queda fuera de este incidente y sin admisión independiente en este pase.

Revisión individual terminada. Sin escrituras DB ni cambios de producción.

## Decisión vigente de alcance de Root — aclaración del usuario, 2026-09-08

**`registry_status = excluded`; `registry_reason_code = outside_scope`.**
Razón propuesta: “Suspensión temporal y restitución de Instagram tras reportes
de derechos de autor. Las fuentes acreditan medidas de plataforma, no un ataque
independiente contra sistemas, cuentas o datos. El abuso alegado del proceso de
reportes no convierte por sí solo la moderación en un incidente del registro”.

Esta decisión sustituye la inclusión anterior y sus propuestas de admisión, no
los resultados individuales de fuentes ni las correcciones de fechas. No usar
pendiente de verificación para conservar un hecho conocido fuera de alcance.
Mantener este expediente sin insertar una fila ni borrar evidencia. La retirada
de YouTube tampoco se convierte en ataque por esta decisión; un compromiso
distinto necesita evidencia y revisión propias. Sin DML ni cambios de producción.
