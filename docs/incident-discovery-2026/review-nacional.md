# Revisión individual: suspensión de Instagram de El Nacional (26 de julio de 2026)

**Disposición vigente de Root: `excluded` / `outside_scope` (2026-09-08).**
La aclaración posterior del usuario excluye las suspensiones por copyright sin
un ataque independiente sustentado. La propuesta histórica de inclusión queda
revocada; se conservan las fuentes. Ver la decisión de alcance al final.

## Asignación y disposición

- **Clave propuesta:** `el-nacional-instagram-false-copyright-2026-07-26`.
- **Propietario / fecha:** `/root/review_nacional`, Luna/xhigh; revisión independiente 8 de septiembre de 2026.
- **Veredicto histórico del propietario:** **incluido**, con confianza media para la suspensión y la indisponibilidad; baja-media para que los reportes fueran fraudulentos o coordinados. Superado por la aclaración de alcance.
- **Root review vigente:** `excluded` / `outside_scope`, 8 de septiembre de 2026; no hay acción de base de datos.

## Evento y alcance

**Título propuesto:** *El Nacional sufrió la suspensión de su cuenta de Instagram tras denuncias reportadas como fraudulentas de derechos de autor (26 de julio de 2026).* **Descripción propuesta:** *El Nacional informó que Instagram suspendió `@elnacionalweb` el 26 de julio de 2026 después de denuncias que, según el medio, la plataforma atribuyó a infracciones de derechos de autor; el diario las calificó de fraudulentas, apeló ante Meta y perdió temporalmente ese canal de distribución. No se identificaron denunciantes, actor, intrusión ni pérdida de datos.* El diario venezolano identificó la cuenta oficial como `@elnacionalweb`. Los informes consultados sitúan la primera divulgación pública el 13 de agosto; Espacio Público entrevistó telefónicamente a Miguel Henrique Otero el 14 de agosto y Cuentas Claras Digital publicó el 15 de agosto.

La superficie afectada fue la disponibilidad de un canal de Instagram y su distribución editorial. La cuenta tenía más de 4,4 millones de seguidores, una cifra de alcance público, no de víctimas individuales. No hay evidencia de toma de credenciales, intrusión, exfiltración, pérdida de datos o modificación del sitio. El vector técnico y la identidad de quienes reclamaron son desconocidos. El abuso alegado del proceso automatizado de reportes y la pérdida de disponibilidad encajan en el alcance actual, junto con el precedente `qpev-false-copyright-restriction-2023-03-04`; son un caso distinto y no una intrusión automática.

## Comprobación de duplicados

Leí el ledger y el informe de auditoría y consulté en solo lectura `incident_audit_reviewed`: hay 360 registros. La búsqueda de títulos, descripciones, fechas, víctimas, dominios y fuentes no halló un evento de 2026 para `@elnacionalweb`. El vecino directo es `qpev-false-copyright-restriction-2023-03-04`, que afectó a El Nacional y QPEV entre el 4 y el 6 de marzo de 2023, con una suplantación de Roberto Deniz y restricciones editoriales diferentes. El registro de WhatsApp de El Nacional de 2023 y los incidentes de El Pitazo/Armando.info son también distintos. La proximidad temporal o el mismo mecanismo alegado no demuestra campaña compartida; no se agregan Armando, Pitazo, SNTP ni La Gran Aldea como víctimas de este evento.

## Revisión individual de fuentes

### S1 — Espacio Público

- **URL:** https://espaciopublico.ong/instagram-suspende-cuenta-de-el-nacional/amp/
- **Identidad, fecha y acceso:** Espacio Público, organización venezolana de libertad de expresión; autora Lenys Carolina Martínez; HTML/AMP completo leído en Chromium y metadatos `2026-08-14` inspeccionados el 8 de septiembre. Es fuente secundaria institucional, con entrevista de primera mano a Otero.
- **Contenido y soporte:** fija la suspensión el 26 de julio, la comunicación pública de El Nacional el 13 de agosto, el motivo comunicado como “denuncias fraudulentas por presunta infracción de derechos de autor”, el inicio de gestiones y la falta de respuesta favorable. La entrevista del 14 de agosto documenta preocupación, desconocimiento de los reclamantes y continuidad por otros canales.
- **Límites/corroboración:** no muestra aviso de Meta, reportes, post X ni telemetría; la hipótesis de campaña es de Otero. Coincide en fechas y alcance con S2–S3. **Veredicto: apoya** suspensión, impacto de disponibilidad y alegación atribuida; no actor ni coordinación.

### S2 — Cuentas Claras Digital

- **URL:** https://www.cuentasclarasdigital.org/2026/08/instagram-mantiene-suspendida-la-cuenta-de-el-nacional/
- **Identidad, fecha y acceso:** Cuentas Claras Digital, portal periodístico; firma editorial CCD1; artículo HTML completo y metadatos `2026-08-15` leídos en Chromium el 8 de septiembre. Es corroboración secundaria y no comunicación de Meta.
- **Contenido y soporte:** identifica explícitamente `@elnacionalweb`, el 26 de julio, denuncias vinculadas a supuestas infracciones de copyright, más de 4,4 millones de seguidores y las gestiones ante Meta. Dice que al 15 de agosto seguía sin restablecerse y que el medio continuaba por web y otros canales.
- **Límites/corroboración:** no aporta el aviso original ni identidad de denunciantes y depende del relato público del medio. Corrobora S1 y S3 para cronología y disponibilidad, pero no prueba que las denuncias fueran falsas. **Veredicto: apoya parcialmente** el hecho, alcance y estado al 15 de agosto.

### S3 — El Informador Venezuela

- **URL:** https://elinformadorve.com/13/08/2026/actualidad/instagram-suspende-cuenta-oficial-el-nacional-venezuela/
- **Identidad, fecha y acceso:** El Informador Venezuela, medio venezolano; Redacción web; HTML completo, imagen del artículo y metadatos `2026-08-13 21:10 UTC` inspeccionados en Chromium. Fuente secundaria contemporánea.
- **Contenido y soporte:** relata la suspensión de la cuenta oficial después de una serie de reclamos que denomina fraudulentos, las gestiones técnicas/legales ante Meta, ausencia de resolución favorable y el alcance de más de 4,4 millones. Reproduce la postura editorial: “Informar no es infringir. Hacer periodismo no es un delito”.
- **Límites/corroboración:** no enlaza el post original de El Nacional, aviso de plataforma ni datos técnicos; su lenguaje sobre fraude es atribuido al medio. Coincide con S1–S2 en fechas, motivo alegado y falta de restitución. **Veredicto: apoya parcialmente** suspensión e impacto; no autenticidad de reclamos, actor ni estado posterior.

## X, cuenta y restauración

Intenté abrir con Chromium/Playwright independiente (ejecutable Chromium indicado, `--no-sandbox`) `https://x.com/ElNacionalWeb`, `https://x.com/miguelhotero` y el post exacto de SNTP `https://x.com/sntpvenezuela/status/2088671502124097624`. Los perfiles/post directos devolvieron 403; las búsquedas de X redirigieron al onboarding/login. Por ello no se verifican directamente cuenta, fecha, texto ni media, y una barrera de login no cuenta como prueba.

Sí quedó indexada una reproducción del post de SNTP del 15 de agosto en [El Público TV](https://elpublicotv.com/sntp-denuncia-la-suspension-del-instagram-de-el-nacional-web-y-expone-una-peligrosa-maniobra-de-censura-digital-encubierta-contra-medios-independientes/), con enlace al status y texto visible: la cuenta de `@ElNacionalWeb` “sigue suspendida tras denuncias fraudulentas”. Un resultado indexado de [TwStalker](https://w.twstalker.com/miguelhotero) identifica a Miguel H. Otero y reproduce el llamado a revisión humana y restablecimiento, pero el mirror quedó detrás de Cloudflare y no es post X inspeccionado. En unas cinco búsquedas enfocadas no apareció una restauración posterior indexada. Esto no prueba que continuara suspendida el 8 de septiembre; sólo permite registrar “sin restauración documentada después del 15 de agosto”.

## Datos de admisión propuestos

- **Entidad/víctima:** El Nacional; `https://www.elnacional.com/`; dominio `elnacional.com`; `victim_kind=organization`; `sector=communication_services`; `organization_type=private` (o `unknown` si Root exige acreditar entidad jurídica; nunca “media” como enum); `industry=medios digitales`; cuenta afectada `@elnacionalweb`.
- **Clasificación:** categoría `fraud`, subcategoría `impersonation_or_false_copyright_complaint`, confianza media y texto que mantenga “reportadas como fraudulentas”. Vector `improper_usage`, confianza baja-media; si se exige método técnico, `unknown`. No asignar actor ni estado.
- **Cronología:** `probable_start_date=2026-07-26`; `primary_timeline_date=2026-07-26`; `publicly_reported_at=2026-08-13`; `official_statement_date` sólo si Root acepta la declaración del medio reproducida por S1–S3; `best_estimated_incident_date_confidence=medium`. Registrar por separado 13, 14 y 15 de agosto como publicaciones/entrevista. No usar 4,4 millones como `affected_person_count`.
- **Impacto:** disponibilidad del canal (`availability_impacted=true`, `service_availability_impacted=true`, `service_disrupted=true`); duración exacta, recuperación, datos, credenciales, confidencialidad, integridad, pérdidas y personas afectadas: desconocidos. Descripción: pérdida de acceso y distribución editorial en Instagram; web y otras cuentas siguieron disponibles.
- **Verificación/estado:** confianza media para suspensión e indisponibilidad; baja-media para fraude. `registry_status` propuesto: `included`, razón: “Indisponibilidad comprobable de un canal periodístico por abuso alegado del proceso de copyright; sin evidencia de intrusión, credenciales, datos, actor o coordinación”. Root review permanece pendiente.

## Reconciliación histórica de Root — inclusión superada por la decisión de alcance

Root abrió las tres notas S1–S3 y verificó la entrevista de Espacio Público,
la fecha pública del 13/08 y el estado que CCD reportaba **al 15/08**, no al
08/09. Revisó las limitaciones de X/mirror y la comparación con el caso 2023
y demás filas. Ni SNTP ni el mirror se admiten como posts primarios verificados.

**Decisión propuesta: `included`, razón `documented_platform_process_abuse`.**
Es una suspensión específica y una alegación de abuso documentadas por fuentes
identificadas, incluida una entrevista al editor. No implica falsedad jurídica
demostrada, campaña común, intrusión ni fraude comprobado.

Correcciones: clasificación primaria `availability`, vector `unknown`, sin
atribución; reutilizar la entidad El Nacional existente, no crearla de nuevo.
Fecha primaria `2026-07-26` como fecha reportada del evento; fecha pública
`2026-08-13`. `probable_start_date`, `official_statement_date` y
`best_estimated_incident_date_confidence` no existen en este esquema: no generar
DML con ellos. La incertidumbre va en notas de verificación. Usar confianza
`medium` para el reporte, `low` para abuso alegado, severidad `unknown` y no
convertir seguidores en personas afectadas.

Título final: **“El Nacional reportó la suspensión de su cuenta de Instagram
tras reclamos de copyright que calificó de fraudulentos (julio de 2026)”**.
No decir que la cuenta seguía suspendida a la fecha de esta revisión: no se
obtuvo verificación de su estado posterior al 15 de agosto.

Revisión individual terminada. Sin inserción ni publicación.

## Decisión vigente de alcance de Root — aclaración del usuario, 2026-09-08

**`registry_status = excluded`; `registry_reason_code = outside_scope`.**
Razón propuesta: “Suspensión de Instagram tras reclamos de derechos de autor
que el medio calificó de fraudulentos. Las fuentes documentan una medida de
plataforma y gestiones de apelación, no un ataque independiente contra sistemas,
cuentas o datos. El copyright y la moderación por sí solos están fuera de alcance”.

Esta decisión sustituye la inclusión anterior y sus propuestas de admisión,
no los resultados de fuentes ni las limitaciones sobre la fecha de recuperación.
No confundir una suspensión con robo de credenciales ni clasificarla como
ataque pendiente de confirmar. Conservar el expediente sin insertar una fila;
no borrar evidencia. El caso anterior El Nacional/QPEV de copyright de 2023
queda señalado para una decisión separada de exclusión, no modificado aquí.
Un ataque distinto requiere evidencia y revisión propias. Sin DML ni publicación.
