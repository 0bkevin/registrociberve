# Revisión individual: suspensión de Armando.info en Instagram y retiro de un video en Facebook (mayo de 2026)

**Disposición vigente de Root: `excluded` / `outside_scope` (2026-09-08).**
La aclaración posterior del usuario excluye las suspensiones por copyright sin
un ataque independiente sustentado. La propuesta histórica de inclusión queda
revocada; se conservan las fuentes. Ver la decisión de alcance al final.

## Asignación y disposición

- **Clave candidata / ID estable propuesto:** `armandoinfo-meta-copyright-process-abuse-2026-05`.
- **Propietario:** `review_armando`, Luna/xhigh; revisión 2026-09-08 UTC.
- **Veredicto histórico del propietario:** proponer **included**, razón `registry_criteria_met`: pérdida documentada de disponibilidad editorial y abuso alegado de un proceso de denuncias; no se afirma intrusión técnica. Superado por la aclaración de alcance.
- **Revisión vigente de root:** `excluded` / `outside_scope`; 2026-09-08.
- **Base de datos:** ninguna.

Las cuentas oficiales de Armando.Info y su coeditor publicaron el 6 de mayo que Instagram estaba suspendida y Facebook había retirado un video. Es comparable con `qpev-false-copyright-restriction-2023-03-04`, pero no establece inicio exacto, denunciantes ni toma de credenciales.

## Evento y alcance

- **Título propuesto:** *Armando.info denunció la suspensión de su cuenta de Instagram y el retiro de un video de Facebook tras denuncias de derechos de autor (mayo de 2026)*.
- **Descripción propuesta:** Para el 6 de mayo de 2026, Armando.info informó que `@ArmandoInfo` llevaba “varios días” suspendida en Instagram y que Facebook había retirado un video. Ewald Scharfenberg y la cuenta institucional relacionaron las medidas con reclamos simultáneos de copyright posteriores a un video y carrusel sobre “Programa para hacerse banquero en dos meses” (19 de abril). El medio dijo haber apelado sin respuesta. SNTP y Espacio Público hablaron de una avalancha orquestada; denunciantes, autenticidad, coordinación y patrocinio siguen sin probarse.
- **Entidad/víctima:** Armando.Info, `https://armando.info/`, medio venezolano; cuenta `@ArmandoInfo` y canal Facebook. Víctima directa: canales editoriales y audiencia. No se infiere que Bangente, sus accionistas, el Estado o una empresa sean actores.
- **Fechas:** publicación de la investigación: 2026-04-19; suspensión y retiro ya existentes al publicar los posts: 2026-05-06; fecha exacta de inicio: **desconocida** (Scharfenberg dice “desde hace varios días”); fecha de restauración y duración total: no establecidas en las fuentes revisadas.
- **Tipo, vector e impacto:** pérdida temporal de disponibilidad editorial mediante denuncias de plataforma; vector desconocido. No hay evidencia de acceso no autorizado, credenciales, malware, datos expuestos, modificación del sitio, pérdida financiera o caída completa del medio.
- **Confianza y atribución:** alta para suspensión/retiro y apelaciones; media para reclamos simultáneos; baja/desconocida para fraude, coordinación y responsable. No se propone actor.

Es específico y está dentro de la ventana porque identifica cuenta, plataforma, contenido, proceso y consecuencia editorial. La publicación no se usa como inicio del hecho.

## Comprobación de duplicados

Se compararon el ledger y el informe de los **360** registros, y se ejecutaron consultas de solo lectura en `registrociberve-incident-audit` / `incident_audit_reviewed` sobre IDs, títulos, descripciones, víctimas, dominios y URLs. No hay fila de Armando.info en 2026 ni coincidencia de los dos permalinks de X.

Los vecinos relevantes son distintos: `3P32wC-JM5wnfqAxAuFJI` (bloqueos de El Pitazo/Armando.info, 2018), `Bu5gfIv0xG6XhbXrx2OkK` (ataque al portal de Armando.info, 2019), `qpev-false-copyright-restriction-2023-03-04` (El Nacional/QPEV por falsa denuncia) y `rdn-whatsapp-phishing-2023-07-21` (QPEV por WhatsApp). El Pitazo y El Nacional 2026 tienen otras víctimas. El mecanismo parecido no prueba operador común.

La URL de descubrimiento https://elpitazo.net/alianzas/una-red-troll-en-instagram-ataco-a-medios-venezolanos-y-elogio-a-fospuca-y-a-elarba/ queda como contexto: menciona una red troll y Armando.info, pero no es evidencia propuesta ni prueba operador común.

## Revisión individual de fuentes

Acceso: 2026-09-08 UTC. Los artículos se leyeron; los posts X se inspeccionaron en Chromium independiente mediante sus rutas.

### `armandoinfo-x-2052052261308715382` — fuente primaria, cuenta institucional

- **URL:** https://x.com/ArmandoInfo/status/2052052261308715382
- **Identidad/fecha:** Armando.Info, `@ArmandoInfo`; 3:45 PM, 6 mayo 2026 (zona no expuesta). Fuente primaria para lo que declara.
- **Contenido y soporte:** el post dice que Instagram suspendió la cuenta ante un reclamo de copyright y que ello ocurrió después de un video resumen y carrusel del reportaje. El hilo visible añade que hubo una “avalancha de mensajes orquestados”, que Meta retiró también el video de Facebook y que se usaron canales formales para apelar.
- **Límites:** no muestra decisión de Meta, registros, identidad de reclamantes ni prueba de falsedad. El enlace visible al reportaje es contenido editorial, no artefacto técnico. **X/browser:** cuenta, texto, fecha y el enlace multimedia/editorial fueron visibles; no se observó evidencia forense. **Veredicto:** `supports` la denuncia y la pérdida de disponibilidad, no una intrusión o campaña atribuida.

### `ewalds6-x-2052026585671172443` — fuente primaria, editor

- **URL:** https://x.com/Ewalds6/status/2052026585671172443
- **Identidad/fecha:** Ewald Scharfenberg, fundador/coeditor de Armando.info, `@Ewalds6`; 2:03 PM, 6 mayo 2026 (zona no expuesta). Calidad primaria alta para su testimonio.
- **Contenido y soporte:** afirma que Instagram estaba suspendida “desde hace varios días”, que Facebook retiró un video y que Meta no respondía a apelaciones. El hilo visible relaciona la medida con reclamos “numerosos y simultáneos” sobre la investigación del 19 de abril.
- **Límites:** “varios días” no fija comienzo; el post no identifica denunciantes ni autentica su coordinación o falsedad. **X/browser:** post, cuenta, fecha, texto y enlace al reportaje fueron renderizados; no se aceptó el texto del hilo como prueba independiente. **Veredicto:** `supports` el reporte directo y la fecha de divulgación; inicio, causa jurídica y responsable siguen abiertos.

### `elpitazo-armando-2026-05-06` — reporte secundario

- **URL:** https://elpitazo.net/politica/meta-bloquea-a-armando-info-en-instagram-luego-de-investigacion-sobre-bangente/
- **Identidad/calidad:** El Pitazo, Redacción; medio venezolano independiente, calidad media-alta para reproducir el testimonio. Publicado 6 mayo 2026. La página completa fue leída.
- **Contenido:** reproduce suspensión, retiro, apelaciones, reclamos simultáneos y relación con Bangente. Inserta el post de Ewald.
- **Límites/corroboración:** depende sustancialmente de Scharfenberg y no ofrece telemetría ni respuesta de Meta. **X/browser:** no aplica a la página; el embed enlaza el post exacto ya inspeccionado. **Veredicto:** `partial support`: corrobora que la denuncia fue publicada y su contexto, no de forma independiente la infracción o coordinación.

### `lapatilla-armando-2026-05-06` — reporte secundario

- **URL:** https://lapatilla.com/2026/05/06/instagram-suspendio-la-cuenta-de-armando-info-tras-un-falso-reclamo-por-derechos-de-autor/
- **Identidad/calidad:** La Patilla, nota sin firma visible; fecha y hora mostradas 6 mayo 2026, 1:45 pm. Fuente secundaria accesible y útil para la circulación contemporánea.
- **Contenido:** reproduce el texto de Ewald sobre suspensión, video retirado, apelaciones y reclamos numerosos/simultáneos, y vincula el episodio al reportaje de Bangente.
- **Límites:** el titular llama “falso” al reclamo, pero la nota no aporta una decisión de Meta ni prueba del denunciante; la frase “recientemente” no fija inicio y el editor dijo “varios días”. **X/browser:** no aplica; el artículo reproduce el post, no sustituye su inspección. **Veredicto:** `partial support`; no debe usarse para afirmar falsedad como hecho probado ni inicio el 6 de mayo.

### `elimpulso-armando-2026-05-06` — reporte secundario con post institucional

- **URL:** https://www.elimpulso.com/2026/05/06/armando-info-bajo-ataque-denuncian-avalancha-de-mensajes-para-silenciar-investigacion-periodistica-6may/
- **Identidad/calidad:** El Impulso, Nira López, publicado 6 mayo 2026; medio venezolano secundario de calidad media. Texto íntegro accesible.
- **Contenido:** describe suspensión de Instagram y retiro de Facebook, la apelación y la expresión editorial “avalancha de mensajes orquestados”; reproduce el post de `@ArmandoInfo` y el título del reportaje.
- **Límites:** es una reproducción del comunicado, sin evidencia de Meta o de denunciantes. **X/browser:** el enlace al post institucional fue luego renderizado en la URL exacta; el artículo por sí solo no valida el evento técnico. **Veredicto:** `supports` la existencia y contemporaneidad de la denuncia; `partial` para coordinación y censura intencional.

### `panas-sntp-armando-2026-05-07` — reproducción con referencia a SNTP

- **URL:** https://www.panasenutah.com/2026/05/07/suspenden-cuenta-de-armando-info-en-instagram/
- **Identidad/calidad:** Panas en Utah, Jacmibel Rosas, 7 mayo 2026; secundaria baja-media. Muestra un bloque `#AlertaSNTP`, atribuido a `@sntpvenezuela` y fechado 6 mayo, que califica la acción de “avalancha de mensajes orquestados”.
- **Contenido/límites:** aporta la referencia a SNTP, pero el t.co resolvió al post de Armando.Info, no a un permalink propio. No se recuperó el comunicado original ni evidencia de quién denunció. **X/browser:** no aplica; el original SNTP queda `unavailable`. **Veredicto:** `partial support`, no fuente primaria.

### `espacio-publico-copyright-armando-2026-07-03` — análisis de sociedad civil

- **URL:** https://espaciopublico.ong/censura-y-derechos-de-autor-en-plataformas-digitales/amp/
- **Identidad/calidad:** Espacio Público, organización venezolana de derechos digitales; metadato `datePublished=2026-07-03`. Análisis secundario de calidad alta para contexto y evaluación, no para logs técnicos.
- **Contenido:** afirma que el 6 de mayo Instagram suspendió Armando.Info y Facebook retiró un video; dice que SNTP habló de una “avalancha de mensajes orquestados” y encuadra el caso como abuso de herramientas de copyright. Compara el caso con El Pitazo.
- **Límites:** cita a La Patilla y no aporta fuente de plataforma, denunciantes ni prueba forense; la caracterización de censura es análisis. **X/browser:** no aplica. **Veredicto:** `partial support`; corroboración contextual y de proceso, no confirmación técnica ni atribución.

## Propuesta de admisión schema-ready

- **Víctima:** `name=Armando.Info`; `website_url=https://armando.info/`; `domain=armando.info`; país Venezuela; `sector=communication_services`; `organization_type=unknown`; `victim_kind=organization`; `public_service=false`; criticidad desconocida.
- **Clasificación:** primaria `availability` (alta); opcional `other` (media) para abuso alegado. Vector `unknown`; no usar `impersonation_spoofing` sin prueba de identidad falsa.
- **Impacto:** `service_disrupted=true`, `availability_impacted=true`; sistemas: cuenta Instagram y video/canal Facebook. Confidencialidad, exfiltración, credenciales, datos, personas, dinero y cantidades: desconocidos. No registrar horas de caída.
- **Cronología:** 2026-04-19 publicación contextual; fecha de suspensión **desconocida, anterior al 6 de mayo y descrita como “varios días”**; 2026-05-06 disclosure/post institucional y reporte de prensa. Restauración: desconocida en las fuentes consideradas.
- **Verificación:** `has_official_statement=true` por los dos posts del medio/editor; `strongest_source_url=https://x.com/ArmandoInfo/status/2052052261308715382`. Faltan logs/decisión de Meta, fechas exactas, denunciantes y corroboración técnica.
- **Estado editorial:** `included`, razón `registry_criteria_met`: proceso abusivo alegado con pérdida editorial documentada; no afirma hackeo, falsedad jurídica comprobada, actor ni relación con El Pitazo/El Nacional.

## Reconciliación histórica de root — inclusión superada por la decisión de alcance

Root abrió y comparó El Pitazo, La Patilla y el análisis de Espacio Público.
Revisó las dos inspecciones X del propietario, la ausencia del permalink SNTP,
las fichas de fuentes y los registros cercanos del inventario. La corroboración
mediática depende de los testimonios del medio/editor; no demuestra un operador
ni una decisión de Meta que establezca fraude.

**Decisión propuesta: `included`, razón `documented_platform_process_abuse`.**
Se documenta pérdida de disponibilidad editorial con abuso alegado de denuncias,
coherente con el precedente de 2023; no se registra toma de cuenta, intrusión,
credenciales robadas ni falsedad jurídica demostrada. No fusionar con El Pitazo
o El Nacional por mecanismo parecido. La red troll no prueba causalidad y queda
fuera de las fuentes de admisión.

Fecha pública/primaria: `2026-05-06`, **sólo reporte**; inicio real desconocido,
anterior a esa fecha. No asignar fecha de restauración ni duración. Conservar
`sector=communication_services`, `organization_type=unknown`, vector y
severidad desconocidos. Un post del hilo sirve como testimonio del mismo emisor,
no como nueva confirmación independiente.

Revisión individual terminada; no hubo escrituras ni publicación.

## Decisión vigente de alcance de Root — aclaración del usuario, 2026-09-08

**`registry_status = excluded`; `registry_reason_code = outside_scope`.**
Razón propuesta: “Suspensión de Instagram y retiro de contenido en Facebook por
reclamos de derechos de autor. Las fuentes documentan medidas de plataforma y
abuso alegado de denuncias, no un ataque independiente contra sistemas, cuentas
o datos. Las políticas, el copyright y la moderación por sí solos quedan fuera
del alcance del registro”.

Esta decisión sustituye la inclusión anterior y todas las sugerencias de DML
basadas en ella, no los resultados individuales de fuentes. No clasificar como
pendiente por falta de pruebas: el hecho documentado es ajeno al alcance
aclarado. Conservar este expediente como investigación descartada; no insertar
una fila nueva ni inferir robo de cuenta. No hubo cambios en base de datos ni
producción. Un ataque distinto requeriría evidencia y revisión propias.
