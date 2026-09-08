# Revisión individual: VECERT caso 9839 / INCES / J1NX5 (junio de 2026)

**Disposición vigente de Root: HOLD / posible duplicado, no duplicado exacto.**
El adjunto del post de junio muestra **reporte #7947**, no el #9839 aportado
por el usuario. La conclusión de correspondencia exacta del propietario se
rechaza al final; no insertar ni vincular automáticamente esos números.

Paquete de admisión individual revisado el **2026-09-08 UTC** por `Luna/xhigh`.
El selector Fast no está expuesto. No se descargaron datos filtrados, no se
identificaron personas, no hubo registro o interacción con foros, y no hubo
escrituras de base de datos. La inspección del índice público de VECERT quedó
limitada por Cloudflare; no se intentó eludir la barrera.

## Asignación y disposición

- **Candidate key:** `vecert-9839-inces-j1nx5-2026-06-24`.
- **Proposed stable incident ID:** `inces-j1nx5-data-sale-2026-06-24` (ya existe).
- **Dedicated incident owner:** `/root/review_inces_9839`, Luna/xhigh; 2026-09-08.
- **Veredicto histórico del propietario (no aceptado por Root):** **duplicate**. El caso 9839 coincide con el registro existente por
  entidad, dominio, actor alegado, fecha, volumen/formato alegados y las cuatro
  URLs; no se propone una fila nueva, merge, delete ni actualización automática.
- **Root review:** terminada; HOLD / posible duplicado con correspondencia
  de número no demostrada, 2026-09-08; ver reconciliación final.
- **Database action:** none. La consulta al contenedor fue solo lectura.

El número de caso 9839 no aparece como campo en el inventario local y no se pudo
abrir la búsqueda de `analyzer.vecert.io/forums` porque mostró «Performing
security verification» de Cloudflare. Por tanto, la vinculación número-caso es
una conclusión de correspondencia, no una afirmación de haber leído el registro
interno de VECERT. Los tres estados X exactos y la misma cadena de fuentes hacen
la correspondencia fuerte.

## Evento y alcance

### Título y descripción conservadores

**Título:** `J1NX5 publica una supuesta oferta de datos atribuida al INCES`

**Descripción:** `El 24 de junio de 2026, VECERT Analyzer y Dark Web Informer
difundieron un reclamo atribuido a J1NX5 sobre una supuesta oferta de una base
de datos del Instituto Nacional de Capacitación y Educación Socialista (INCES).
Las capturas alegan más de dos millones de registros en archivos CSV y muestran
nombres de campos y filas deliberadamente desenfocadas; no ofrecen una muestra
comprobable. Dark Web Intelligence y UNDERCODE NEWS repitieron el reclamo. No
se validaron la existencia, autenticidad, procedencia, escala o venta del
conjunto, ni acceso no autorizado, exfiltración, personas afectadas o impacto
operacional.`

- **Entidad/alias:** Instituto Nacional de Capacitación y Educación Socialista
  (INCES), `inces.gob.ve`; institución pública venezolana, Venezuela.
- **Fechas:** el reclamo público se documenta el 24 de junio de 2026; la
  repetición de Dark Web Intelligence aparece el 25 de junio. La fecha del
  supuesto acceso, extracción o venta real es desconocida. UNDERCODE NEWS no
  conserva una fecha absoluta resoluble en la revisión histórica.
- **Tipo:** reclamo público de oferta/posible exfiltración de datos; la fuente
  no demuestra un incidente técnico confirmado. Vector, servicio concreto,
  acceso y método de adquisición: `unknown`.
- **Attribution:** `J1NX5/J1nx5` es un alias visible en la alerta y en la
  captura de foro; confianza baja. No se probó identidad, control de la cuenta,
  acceso o actividad técnica.
- **Impacto:** la cifra «2M+», los campos, CSV y cualquier dato personal son
  reclamados o aparentes; no se normalizan como cantidad o categorías
  confirmadas. No se reportó interrupción del INCES.
- **Specific third-party activity:** una oferta atribuida a un actor en un foro
  criminal, preservada mediante alertas y capturas públicas. Eso respalda la
  publicación de una amenaza, no el acceso, exfiltración, corpus, venta o daño.
- **Scope gate:** no es una denuncia de moderación, copyright o takedown. Es un
  reclamo de actividad contra datos de una entidad venezolana, pero la evidencia
  solo alcanza para circulación pública no confirmada; no se excluye por ser
  policy-only.
- **Severity:** no se asigna severidad crítica ni impacto normalizado a partir
  de una etiqueta de monitor o de la reclamación del actor.

### Cronología observada

| Fecha visible | Fuente y hecho | Límite |
|---|---|---|
| 2026-06-24, 7:10 PM | `@VECERTRadar` publica una alerta que identifica J1NX5, INCES y la alegación de más de 2M de registros | La publicación dice `UNCONFIRMED`; no fecha el supuesto acceso |
| 2026-06-24, 7:13 PM | `@DarkWebInformer` publica la misma oferta alegada, CSV y campos reclamados | La cuenta dice que el reclamo es no verificado |
| 2026-06-25, 4:48 AM | `@DailyDarkWeb` repite la oferta y aclara que autenticidad/acceso no fueron verificados | Circulación dependiente, no corroboración técnica |

Las horas anteriores son las que mostró el X real inspeccionado el 2026-09-08.
La fila existente guarda en `published_at_raw` 11:10 PM, 11:13 PM y 8:48 AM;
esto parece una diferencia de zona o presentación. La fecha y las URLs coinciden;
no se corrige la base en esta revisión.

## Comprobación de duplicados

La base `incident_audit_reviewed` del contenedor
`registrociberve-incident-audit` se consultó en solo lectura. El inventario
contiene **360 incidentes**, **1.411 fuentes**, con **352 included**, **2
pending_verification** y **6 excluded**. La búsqueda cruzada de títulos,
descripciones, víctimas, dominios, actores, URLs y claims encontró exactamente
tres registros relacionados con INCES:

| ID existente | Coincidencia | Decisión |
|---|---|---|
| `inces-j1nx5-data-sale-2026-06-24` | INCES / `inces.gob.ve`; J1NX5; 24-25 junio 2026; 2M+/CSV; las mismas cuatro URLs | **Duplicado exacto**; mapear el caso 9839 aquí |
| `YAgw_eo4-h0swB4zTV7no` | `privilege`, 12 septiembre 2025, supuesto volcado de 18.888 líneas y campos distintos | Evento/actor/fecha/fuente distintos; no fusionar |
| `tbguardians-inces-2017-08-07` | Campaña hacktivista de agosto de 2017, INCES/INCE en una lista de objetivos | Campaña y superficie temporalmente distintas; no fusionar |

El registro candidato ya contiene cuatro fuentes, la víctima `INCES`, el alias
`J1NX5`, la cronología del 24 de junio y la advertencia de que los datos y el
impacto no están confirmados. No hay una diferencia demostrada que justifique
un `update` independiente.

## Revisión individual de fuentes

Fecha de acceso del X exacto: **2026-09-08 UTC**, mediante pestañas propias del
navegador real, con texto, cuenta, fecha y medios visibles. No se usaron
snippets ni estados HTTP como prueba. Las observaciones de los medios públicos
se contrastan con la auditoría ya almacenada para no repetir una re-auditoría
amplia.

### `inces-j1nx5-data-sale-2026-06-24-source-1` — VECERT Analyzer

- **URL canónica:** <https://x.com/VECERTRadar/status/2069921180123844632>
- **Publisher/calidad:** VECERT Analyzer, `@VECERTRadar`; fuente primaria para
  demostrar que el monitor publicó la alerta, calidad media para el reclamo y
  baja para su verificación técnica.
- **Publicación/acceso:** X mostró `7:10 PM · Jun 24, 2026`; acceso real
  2026-09-08. La hora almacenada de 11:10 PM se conserva como discrepancia de
  presentación, no como una segunda fecha.
- **Inspección y contenido:** el post visible identifica a J1NX5, INCES/
  `inces.gob.ve`, Venezuela, la alegación de más de dos millones de registros y
  el estado `ACTIVE THREAT / UNCONFIRMED`. Menciona SQLi, backups y Moodle solo
  como vectores potenciales; el texto también dice que las muestras forenses no
  están confirmadas. Su único medio cargado es una tarjeta de monitorización
  (600×273, `HLnV9XsXQAAQIk5`) con un pequeño recorte de foro, actor, dominio y
  fecha; no es un corpus ni una muestra legible.
- **Limitaciones:** el texto atribuye al supuesto atacante datos de identidad,
  pero no expone un archivo, hash, cadena de custodia, registros, telemetría ni
  confirmación institucional. Las recomendaciones SOC no son hechos del caso.
- **Corroboración:** Dark Web Informer y Daily Dark Web repiten el mismo
  reclamo; UNDERCODE NEWS lo reproduce de forma derivada. Ninguno es
  confirmación técnica independiente.
- **X/browser result:** cuenta visible `VECERT Analyzer @VECERTRadar`, texto
  completo visible, hora/fecha arriba indicadas, una imagen pública; no se
  abrió ni se intentó obtener ningún archivo del foro.
- **Source verdict:** **supports** publicación de una alerta y sus límites;
  no prueba compromiso, acceso, exfiltración, venta ni impacto.

### `inces-j1nx5-data-sale-2026-06-24-source-2` — Dark Web Informer

- **URL canónica:** <https://x.com/DarkWebInformer/status/2069921779468894348>
- **Publisher/calidad:** Dark Web Informer, `@DarkWebInformer`; primaria para
  la publicación del monitor y el mejor registro público de la alegación, de
  calidad media, no un export del foro.
- **Publicación/acceso:** X mostró `7:13 PM · Jun 24, 2026`; acceso real
  2026-09-08. La evidencia guardada previamente registra 11:13 PM, la misma
  diferencia de presentación observada en VECERT.
- **Inspección y contenido:** el texto visible dice que un actor reclama vender
  una base INCES de 2M+ registros, en CSV, y enumera nombres, identificación,
  correos, direcciones, móviles, nacimiento, género, educación, trabajo,
  discapacidad y campos de sesión como datos alegados; termina diciendo que el
  reclamo no está verificado. Las cuatro imágenes públicas (cada una 539×600)
  muestran el encabezado/oferta atribuida a J1nx5, campos y filas largas
  deliberadamente desenfocadas; no hay muestra comprobable. Sus artefactos
  quedaron identificados en la auditoría por SHA-256 que comienza `f62b66e1`,
  `312cf0b8`, `a29f0306` y `7377943d`.
- **Limitaciones:** las imágenes no permiten leer o autenticar registros,
  origen, volumen, hash, acceso, exfiltración o venta. La lista de campos es
  narrativa del reclamo, no una extracción validada.
- **Corroboración:** coincide con VECERT y el post posterior de Daily Dark Web;
  la coincidencia demuestra circulación compartida, no independencia técnica.
- **X/browser result:** cuenta, texto, `7:13 PM · Jun 24, 2026` y las cuatro
  imágenes públicas fueron visibles en el navegador; no se descargaron ni se
  reprodujeron valores de personas.
- **Source verdict:** **supports** circulación y la existencia de una captura
  pública del reclamo; **partial** para cualquier afirmación de datos reales.

### `inces-j1nx5-data-sale-2026-06-24-source-3` — Dark Web Intelligence

- **URL canónica:** <https://x.com/DailyDarkWeb/status/2070066619259191632>
- **Publisher/calidad:** Dark Web Intelligence, `@DailyDarkWeb`; fuente
  secundaria/OSINT dependiente, calidad media para la republicación y baja como
  corroboración del supuesto incidente.
- **Publicación/acceso:** X mostró `4:48 AM · Jun 25, 2026`; acceso real
  2026-09-08. La fila existente guarda 8:48 AM, otra diferencia de hora visible
  pero no de día.
- **Inspección y contenido:** el post repite INCES, Venezuela, 2M+, CSV y una
  oferta en foro, y dice expresamente que autenticidad y alcance del acceso no
  fueron verificados. Su único medio público es una imagen 600×229
  (`HLpanZnXYAAeXXC`) que repite el reclamo/encabezado sin una muestra
  comprobable.
- **Limitaciones/corroboración:** no añade acceso, archivo, hash, muestra,
  víctima confirmante o telemetría. Depende del mismo reclamo que VECERT y
  Dark Web Informer.
- **X/browser result:** `@DailyDarkWeb`, texto completo, fecha/hora y la única
  imagen pública inspeccionados en el navegador.
- **Source verdict:** **supports** que la alegación circuló el 25 de junio;
  no es validación independiente.

### `inces-j1nx5-data-sale-2026-06-24-source-4` — UNDERCODE NEWS

- **URL canónica:** <https://undercodenews.com/massive-alleged-leak-of-2m-venezuelan-inces-records-sparks-cybercrime-market-alarm-dark-web-recent-claims-video/>
- **Publisher/calidad:** UNDERCODE NEWS, medio secundario; calidad baja para
  este caso porque es una repetición del reclamo y no aporta peritaje.
- **Publicación/acceso:** el propietario/auxiliar histórico recuperó y leyó el
  artículo completo; su fecha visible era relativa y no se resolvió a una fecha
  absoluta. En el intento acotado actual la URL quedó detrás de Cloudflare. No
  se marca como fuente actualmente verificada.
- **Contenido que respalda:** el artículo repite la alegación J1NX5/INCES y el
  supuesto empaquetado CSV, pero también reconoce que no había muestra verificada
  ni confirmación independiente.
- **Limitaciones/corroboración:** es una relay dependiente, sin archivo/hash,
  datos reproducibles o comunicado del INCES. La barrera actual impide revalidar
  su texto en esta sesión; no se insistió ni se intentó bypass.
- **X/browser result:** no aplica a esta URL. Los tres X anteriores son las
  fuentes exactas inspeccionadas en navegador.
- **Source verdict:** **unavailable** para una verificación actual; conservar
  solo como contexto histórico de la alegación y sus límites, no como prueba
  independiente.

## Propuesta schema-ready y decisión

No se propone una nueva fila. Si Root mantiene el registro existente, el mapeo
de hechos es:

- **Incident/entity:** título y descripción anteriores; víctima INCES,
  `inces.gob.ve`, Venezuela, rol `direct_victim`.
- **Chronology/date:** fecha pública/alegación 2026-06-24; fecha real del
  supuesto incidente `unknown`; repetición 2026-06-25.
- **Classification:** `undetermined` / `unconfirmed_actor_claim`, confianza
  baja. No convertir las hipótesis SQLi, backups o Moodle en vector.
- **Actor:** `J1NX5/J1nx5`, `claimed_actor`, atribución baja y basada en captura.
- **Impact:** `exfiltration_claimed=true`; confirmación de exfiltración, fuga,
  datos personales, credenciales, cantidad, personas y sistemas: `unknown`.
  Interrupción y pérdidas: no reportadas/unknown.
- **Verification/status:** conservar el estado editorial del registro existente
  y su recomendación de retener la circulación exacta, rechazando como hechos
  confirmados el dataset, 2M+, procedencia, acceso, exfiltración, venta e
  impacto. La condición `duplicate` aplica a este candidato, no una inserción.

## Puntos entregados por el propietario para reconciliación de Root

Pendiente de Root. Debe revisar como mínimo:

1. Las tres URLs X exactas y las cuatro URL de fuente ya presentes en el
   registro `inces-j1nx5-data-sale-2026-06-24`.
2. La correspondencia caso 9839 ↔ J1NX5/INCES/24 de junio, dejando claro que
   el índice VECERT no fue accesible por Cloudflare.
3. La discrepancia de horas visibles frente a `published_at_raw`; no tratarla
   como un segundo evento.
4. La comparación con `YAgw_eo4-h0swB4zTV7no` y
   `tbguardians-inces-2017-08-07`, que permanecen distintos.

Conclusión del propietario: **duplicate; mapear al registro existente, sin
insertar, eliminar, fusionar ni modificar la base**.

## Reconciliación final de Root — 2026-09-08

**HOLD / posible duplicado. Root rechaza el mapeo definitivo del caso #9839.**
Root leyó el registro existente y sus cuatro URLs en la base revisada. También
abrió el post exacto de VECERT `2069921180123844632` en T3, leyó cuenta, cuerpo,
fecha del 24-jun-2026 y advertencia de falta de confirmación, y abrió visualmente
su único adjunto público:
`https://pbs.twimg.com/media/HLnV9XsXQAAQIk5?format=webp&name=medium`.
En esa imagen de 1200×547 se lee claramente **THREAT INTELLIGENCE REPORT #7947**,
`inces.gob.ve`, actor `J1nx5` y timestamp `2026-06-24`.

El usuario aportó para el #9839 solo entidad, dominio y alias, sin fecha, volumen,
formato o URLs. Los cuatro enlaces y las cifras que el propietario comparó son
los del **registro ya existente**, no metadatos recuperados del #9839. Por ello
no pueden servir de prueba circular de que los casos son idénticos. Tampoco el
número distinto demuestra una segunda intrusión: puede ser otra observación,
reindexación, republicación o un caso distinto. No se puede elegir entre esas
posibilidades sin la ficha/post exactos del #9839.

Se conserva `inces-j1nx5-data-sale-2026-06-24` como el vecino más probable, pero
**no asignar #9839 a esa fila ni crear otra**. Registrar la candidata como
`vecert-9839-inces-j1nx5`, sin añadir la fecha de junio hasta resolver el nexo.
Root revisó las fichas individuales de las otras dos X y la barrera actual de
UNDERCODE documentadas por el propietario; sostienen la revisión del caso
antiguo, no subsanan la ausencia de la fuente del #9839.

El índice `/forums` permanece inaccesible por el desafío de seguridad; no se
afirma haber usado sus filtros. Su control tiene resultado `unavailable`
(VECERT, fuente potencial de la ficha, acceso 2026-09-08, sin publicación del
#9839 o corroboración recuperadas). No se considera el índice una fuente de
datos personales o acceso confirmado.

Las hipótesis SQLi/backups/Moodle, el rótulo de elevada veracidad y el hashtag
de muestra verificada del post de junio son afirmaciones del monitor, no
hallazgos propios; coexisten con su advertencia `UNCONFIRMED`. El estado
editorial almacenado del caso antiguo no se revalida por esta comparación:
esta tarea no modifica decisiones de los 360 registros. `HOLD` es estado de
investigación, no enum nuevo. No SQL de admisión, DML, cambio de fechas, fusión,
eliminación, publicación ni modificación de dumps.
