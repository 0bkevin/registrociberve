# Revisión individual: reclamo no confirmado sobre supuestos registros del Sistema Patria atribuido a `GordonFreeman`

**Disposición vigente de Root: HOLD, sin alta ni fusión.** Falta una fuente
original recuperable y la relación con el reclamo de Patria de 2025 sigue
abierta. Las fechas y propuesta de alta del propietario se corrigen al final.

Paquete de admisión individual. Revisión de `Luna/xhigh` realizada el
**2026-09-08 UTC**. No hubo DML, despliegues, contacto con personas, acceso a
cuentas, interacción con foros ni descarga de corpus o datos personales. La
alerta facilitada por el usuario es una pista de publicación, no una
confirmación de la intrusión.

## Asignación y disposición

- **Candidate key / ID estable propuesto:** `gordonfreeman-patria-claim-2026-09`
- **Propietario:** `/root/review_patria_gordon`, Luna/xhigh; 2026-09-08.
- **Veredicto:** proponer **`pending_verification`** (`insufficient_evidence`).
  La evidencia recuperada identifica una alerta de VECERT sobre un reclamo
  específico contra una entidad venezolana, pero no permite verificar el hilo
  original, la autenticidad, el origen, la actualidad, el acceso, la
  exfiltración, el volumen o el impacto.
- **Revisión de Root:** terminada; sustituye la propuesta de alta por HOLD,
  2026-09-08; ver reconciliación final.
- **Base de datos:** ninguna.

## Evento y alcance

### Título y descripción propuestos

**Título:** `VECERT registró un reclamo no confirmado de GordonFreeman sobre supuestos registros del Sistema Patria`

**Descripción:** `En septiembre de 2026, VECERT Analyzer difundió un alerta que atribuye a GordonFreeman un supuesto compromiso del Sistema Patria/Carnet de la Patria y la posesión de una base .DB de aproximadamente 14,3 GB. El alerta repite como reclamados 30.045.854 registros, más de 16 millones de teléfonos, 11,5 millones de direcciones, 3,9 millones de correos, 16,6 millones de seriales del Carnet de la Patria y 2,3 millones de registros de extranjeros. La propia alerta marca el caso como no confirmado y advierte que no demuestra que los datos sean auténticos, actuales, únicos o producto de una intrusión de 2026. No se recuperó el permalink original de DarkForums, el archivo, la muestra, hashes, telemetría, confirmación de Patria ni una declaración oficial.`

- **Entidad/país:** Plataforma Patria / Sistema Patria / Carnet de la Patria;
  Venezuela. Los alias se usan por continuidad con el inventario; el alerta no
  demuestra qué sistema, base, cuenta o proveedor habría sido afectado.
- **Fecha del incidente:** desconocida. La alerta candidata no tiene un
  timestamp primario recuperado; resultados de buscador y espejos sociales la
  mostraron como “3/4 days ago” al 2026-09-08. Esa etiqueta relativa no se
  normaliza a una fecha forense ni demuestra una intrusión de 2026.
- **Primera divulgación observada:** septiembre de 2026, fecha exacta
  desconocida. El único dato temporal recuperado es la etiqueta relativa de
  los espejos, no un post primario inspeccionado.
- **Tipo:** reclamo de acceso no autorizado y exposición/venta de datos de una
  entidad pública, potencialmente dentro del alcance. No se puede elevar a
  `data_breach` confirmado.
- **Vector:** desconocido. No se debe inferir IDOR/BOLA, explotación,
  credenciales, malware, acceso privilegiado, API, túnel o extracción a partir
  del rótulo del monitor o de las cantidades reclamadas.
- **Impacto:** las cantidades, el formato `.DB` y los 14,3 GB son **CLAIMED**.
  No se normalizan a personas afectadas, registros reales, confidencialidad,
  pérdida financiera, disponibilidad o exfiltración confirmadas. No se
  reportó una interrupción verificable del servicio.
- **Atribución/confianza:** `GordonFreeman` es el actor reclamado por VECERT,
  con confianza baja. Esto no prueba identidad, control de la cuenta, acceso,
  autoría del hilo original ni actividad técnica.
- **Preguntas abiertas:** permalink y fecha del hilo original; si el supuesto
  corpus existe; procedencia y actualidad de los datos; sistema concreto;
  acceso, vector y exfiltración; autenticidad y deduplicación de los conteos;
  respuesta de Patria o de una autoridad; y si el reclamo recicla una oferta
  anterior de datos de Patria.
- **Por qué es un candidato específico dentro de la ventana:** nombra una
  entidad venezolana concreta, un actor reclamado, un supuesto medio de
  publicación y categorías/cantidades de datos; la señal fue observada en
  septiembre de 2026 dentro de la ventana de descubrimiento. La falta de
  prueba primaria justifica `pending_verification`.
- **Actividad maliciosa que sostiene el alcance:** la alerta describe la
  supuesta obtención y publicación/venta de datos de una entidad específica;
  esa descripción basta para conservar una señal de actividad potencialmente
  maliciosa, pero no prueba acceso, intrusión ni robo.
- **Puerta de alcance:** no es un caso de copyright, moderación,
  suspensión, takedown o enforcement. Si no aparece una fuente primaria o una
  corroboración adicional, se conserva como reclamo pendiente y no como
  compromiso confirmado.

## Comprobación de duplicados

Se ejecutó una consulta de solo lectura contra `registrociberve-incident-audit`,
base `incident_audit_reviewed`: **360 incidentes, 1.411 fuentes, 717 eventos de
cronología y 372 relaciones de víctimas** (261 entidades). Se buscaron en títulos, descripciones, víctimas,
URLs, nombres de actor y títulos de fuente los alias Patria/Carnet/Sistema
Patria, `GordonFreeman`, `30 million`, `30.045.854`, `30,045,854`, `14.3 GB`,
teléfonos, direcciones, correos, seriales y VECERT. No existe una fila con la
combinación exacta de este actor, cifras y alerta.

Los registros más próximos son distintos, aunque el siguiente presenta riesgo
real de reutilización del mismo reclamo:

| ID existente | Diferencia y decisión |
| --- | --- |
| `DyWzqbdc8diOkObs8RI_z` | El 14-oct-2025, 0.zone registró una oferta atribuida a `HvcKMvsoneria33` de 30 millones de registros supuestamente vinculados a Patria. La escala y entidad son parecidas, pero actor, fecha, fuente y campos reclamados difieren. Es el principal control de posible reciclaje; no se fusiona sin demostrar que es el mismo corpus. |
| `2eCgRljE7emYUP6n_Jzim` | Reclamo TeamHDP/#LaListaJustin del 6-may-2017 sobre acceso y capturas del Carnet de la Patria; actor, fecha, fuentes y alcance distintos. El precedente hace plausible la reutilización de datos antiguos, no prueba que este reclamo sea el mismo. |
| `Hfe-CbghBy43rhmmfR1mw` | Reclamo SistemFail del 4-may-2023 sobre unas 90.000 cuentas; escala, actor y publicación distintos. |
| `T9lpRuxr4raFg57LPuaoA` | Campaña de phishing de marzo de 2025 contra usuarios de BDV/Patria; es abuso de cuentas y páginas espejo, no una supuesta base masiva atribuida a GordonFreeman. |
| `y3gqgb0mfajM5DddGQAF4` | Reclamo de mayo de 2026 de GordonFreeman sobre SAIME, SAREN y Carnet Fronterizo; tiene otro conjunto de entidades, hilo y categorías. La palabra “Carnet” no lo convierte en Sistema Patria. |
| `tu67M26YKuaan8PUYVc5t` y `MI2toi6FSKEMLPkCb8NE7` | Reclamos de GordonFreeman contra nóminas gubernamentales y Movilnet; mismos nombres o periodo, pero víctimas y activos distintos. |

El mismo actor, la misma plataforma o una magnitud aproximada no bastan para
fusionar incidentes. Se recomienda que Root resuelva si este paquete debe
quedar separado como nueva alerta o retirarse como posible reempaquetado del
registro `DyWzqbdc8diOkObs8RI_z`.

## Revisiones individuales de fuentes

### `patria-gordon-src-01-search-lead` — alerta VECERT recuperada en índices sociales

- **URL canónica disponible:** no recuperada. El resultado de búsqueda conduce
  a perfiles espejo (`https://www.sotwe.com/Arr3ch0` y
  `https://www.twstalker.com/TODOENSANFELIPE`) que muestran una republicación o
  indexación del texto de VECERT; no son el permalink de `@VECERTRadar`.
- **Identidad/calidad:** VECERT Analyzer es un monitor CTI de terceros; los
  perfiles Sotwe/TwStalker son espejos de baja calidad y no fuente primaria.
- **Fecha/acceso:** resultados observados el 2026-09-08; los espejos rotulan el
  alerta como “3/4 days ago”, sin fecha/hora absoluta estable.
- **Método:** búsquedas web dirigidas por `30,045,854`, `14.3 GB`,
  `GordonFreeman`, `Patria` y el título del alerta. Los snippets sirven para
  descubrir el lead; no se usan como inspección del post, conforme a la
  plantilla. La página de Sotwe abierta no mostró el elemento histórico en el
  contenido actual; la de TwStalker quedó en desafío de seguridad.
- **Contenido del lead:** el snippet atribuye a GordonFreeman la supuesta base
  completa del Carnet de la Patria, repite 30.045.854 registros, formato `.DB`,
  14,3 GB y las categorías/cantidades indicadas arriba, y conserva la cautela
  de VECERT sobre autenticidad y sobre que no se demuestra una intrusión de
  2026.
- **Limitaciones/corroboración:** no hay post exacto, cuenta primaria
  inspeccionada, fecha absoluta, URL de DarkForums, muestra, archivo, hash,
  respuesta de la víctima o validación técnica. No se descargó ni siguió
  ningún enlace de datos.
- **Resultado X/browser:** no aplica como verificación del alerta candidato:
  no se recuperó su URL exacta y un snippet no es inspección.
- **Veredicto:** **unavailable / lead only**. Documenta una pista pública para
  búsqueda, no una fuente admitida para confirmar el evento.

### `patria-gordon-src-02-analyzer-forums` — índice público de VECERT

- **URL canónica:** <https://analyzer.vecert.io/forums>
- **Identidad/calidad:** índice público de VECERT; potencial fuente primaria,
  pero no inspeccionable en esta sesión.
- **Fecha/acceso:** comprobado el 2026-09-08.
- **Método y resultado:** apertura directa en el navegador Chromium propio
  devolvió `Just a moment...`/verificación de Cloudflare. No se hizo login, no
  se evadió el desafío, no se hizo probing y no se reintentó en bucle.
- **Qué respalda:** nada del incidente; no se pudo usar el buscador ni los
  filtros de fecha para recuperar un registro de Patria o un ID de foro.
- **Veredicto:** **unavailable**. Un bloqueo no se marca como fuente
  verificada.

### `patria-gordon-src-03-x-2097028952409735238` — control negativo, alerta de Cultura

- **URL canónica:** <https://x.com/VECERTRadar/status/2097028952409735238>
- **Identidad/calidad:** VECERT Analyzer / `@VECERTRadar`; primaria para su
  publicación, secundaria para el supuesto incidente de Cultura.
- **Publicación y acceso:** navegador T3/Chromium real, 2026-09-08. El embed
  visible muestra `VECERT Analyzer`, `@VECERTRadar`, `2:27 PM · Sep 7, 2026`.
- **Texto visible:** `CTI ALERT | malconguerra2 PUBLISHES ALLEGED LEAK FROM THE
  MINISTRY OF POPULAR POWER FOR CULTURE — 26,360 PHOTOGRAPHS / 4.7 GB`, seguido
  por `[STATUS: UNCONFIRMED ... COUNTRY: VENEZUELA / ACTOR: malconguerra2 / TARGET:
  MINISTRY OF POPULAR POWER FOR CULTURE]`.
- **Media:** un adjunto visible, `https://pbs.twimg.com/media/HRokcjyXAAATR5X?format=jpg&name=medium`;
  no es una muestra de Patria.
- **Limitaciones/veredicto:** no menciona Patria ni GordonFreeman y no aporta
  evidencia para esta candidata. **Irrelevant / control negativo**; no se
  cuenta como corroboración.

### `patria-gordon-src-04-x-2095667121225101425` — control negativo, roundup global

- **URL canónica:** <https://x.com/VECERTRadar/status/2095667121225101425>
- **Identidad/calidad:** VECERT Analyzer / `@VECERTRadar`; primaria para su
  roundup, secundaria para las reclamaciones que lista.
- **Publicación y acceso:** navegador T3/Chromium real, 2026-09-08. El embed
  visible muestra `8:15 PM · Sep 3, 2026`.
- **Texto visible:** `CTI GLOBAL ALERT | 36 NEW CLAIMS OF BREACHES, ACCESS,
  RANSOMWARE, AND DATA EXPOSURE ACROSS 24 COUNTRIES [STATUS: UNCONFIRMED / TYPE:
  MULTI-VICTIM CYBERCRIME ACTIVITY · DATA BREACH · ACCESS SALE ...]`.
- **Media:** tres imágenes públicas en `pbs.twimg.com`:
  `https://pbs.twimg.com/media/HRVNPJKbUAAL5_l?format=png&name=large`,
  `https://pbs.twimg.com/media/HRVNPJKa0AAL5oS?format=png&name=small` y
  `https://pbs.twimg.com/media/HRVNPIkXAAAtzxl?format=png&name=small`; son
  tablas del roundup, no una muestra Patria.
- **Limitaciones/veredicto:** la vista visible no incluye Patria ni
  GordonFreeman; tampoco prueba ningún reclamo de esta candidata. **Irrelevant
  / control negativo**.

### `patria-gordon-src-05-0zone-context` — registro Patria anterior

- **URLs canónicas:**
  <https://0.zone/hvckmvsoneria33-venezuelan-fundraising-platform-patria-data-leak-30000000-for-sale/>
  y <https://0.zone/dailyDetails/iCsF4pkBp1ppm_bbr0Zf>.
- **Identidad/calidad:** 0.zone, monitor de inteligencia de dark web. La
  revisión del registro existente en el ledger y en el staging de solo lectura
  documenta que el issue 760 del 2025-10-14 sí conserva una entrada sobre una
  oferta atribuida a `HvcKMvsoneria33`, pero declara que no prueba autenticidad.
- **Contenido que respalda:** reclamo anterior de aproximadamente 30 millones
  de registros, con números de identificación, teléfonos y correos alegados;
  sin post original, archivo, muestra, hashes, procedencia, acceso,
  exfiltración o confirmación de Patria.
- **Limitaciones/veredicto:** la URL específica hoy expone una carcasa de
  aplicación y el informe es una fuente de monitorización, no validación del
  reclamo. **Supports context / possible duplicate; no corroboration** de
  GordonFreeman ni de la alerta de septiembre.

## Búsqueda focalizada y resultados negativos

Se hicieron búsquedas acotadas de la cifra exacta, formato/tamaño, actor,
víctima, título de VECERT y DarkForums; se revisó el inventario y se abrieron
los dos estados X suministrados. El resultado recuperable fue un conjunto de
snippets que repite el alerta, pero no su permalink primario. No se localizó el
hilo original, un archivo o muestra segura, hashes, declaración de Patria,
telemetría, peritaje, reporte periodístico independiente o una fuente oficial.
También se comprobó el índice público de VECERT, que quedó detrás de Cloudflare.
El resultado negativo no demuestra que esos materiales no existan; solo limita
lo recuperado sin acceso restringido.

## Propuesta de admisión schema-ready

- **Estado:** `pending_verification`; razón `insufficient_evidence`. No
  proponer `included` a partir de una alerta no primaria y espejos de buscador.
- **Título/descripcion:** conservar `reclamo`, `supuesto`, `atribuido` y
  `no confirmado`; no titular como “Patria fue hackeada” ni como “30 millones
  de personas afectadas”.
- **Víctima:** Plataforma Patria / Sistema Patria / Carnet de la Patria,
  Venezuela; sistema, cuenta, base y dominio comprometido desconocidos.
- **Clasificación:** `undetermined` / `unconfirmed_data_breach_claim`, baja
  confianza. Vector y explotación: `unknown`.
- **Cronología:** septiembre de 2026 solo como mes de la señal pública;
  publicación exacta, fecha del supuesto acceso y fecha del supuesto hilo:
  `unknown`. No usar las fechas de los dos controles X.
- **Impacto:** en narrativa, `30.045.854`, `14,3 GB`, teléfonos,
  direcciones, correos, seriales y extranjeros **CLAIMED**; no registrar
  recuento normalizado, datos expuestos confirmados, personas afectadas o
  exfiltración. Disponibilidad e integridad: desconocidas.
- **Actor:** `GordonFreeman`, `claimed_actor`, confianza baja; solo según el
  alerta de VECERT recuperado en índices, no según un post original verificado.
- **Verificación:** `has_official_statement=false`; no se dispone de URL
  primaria del foro, artefacto o corroboración independiente.
- **Severidad:** desconocida; no copiar el rótulo `CRITICAL` del monitor.

## Puntos entregados por el propietario para reconciliación de Root

Root debe volver a comprobar el índice VECERT cuando esté disponible, resolver
si existe un permalink primario del alerta, comparar cualquier artefacto nuevo
con `DyWzqbdc8diOkObs8RI_z` y conservar la posibilidad de que sea una
reutilización de un reclamo antiguo de Patria. Debe mantener separadas estas
capas:

1. **Observado:** dos controles X de VECERT se renderizan con cuenta, texto,
   fecha y medios; son Cultura (7-sep) y un roundup global (3-sep), no Patria.
2. **Indicado por índices:** VECERT habría publicado un alerta de GordonFreeman
   sobre Patria con las cifras y advertencias citadas; la ruta primaria exacta
   no fue recuperada.
3. **No demostrado:** hilo DarkForums, acceso, vector, exfiltración, archivo,
   muestra, hashes, autenticidad, actualidad, unicidad, volumen, afectados,
   impacto y fecha de intrusión.

No se realizó escritura de base de datos ni cambio de producción.

## Reconciliación final de Root — 2026-09-08

**HOLD: conservar pista y expediente; no insertar, fusionar ni actualizar aún.**
Root acepta la investigación individual y sus límites, pero no acepta que el
material recuperado baste para una nueva alta pendiente. Ninguna fuente abierta
demuestra la publicación exacta de este alerta; el texto del usuario y los
snippets no sustituyen la inspección del post. Tampoco queda acreditado el mes
de publicación a partir de rótulos relativos de espejos con contenido cambiante.
Septiembre de 2026 es la fecha de **recepción/revisión de la pista**, no una fecha
de divulgación comprobada ni de intrusión.

Título de trabajo corregido: “Pista de un supuesto reclamo atribuido a
GordonFreeman sobre registros del Sistema Patria; fuente original pendiente”.
Descripción de trabajo: “El usuario aportó un texto atribuido a VECERT que
describe un supuesto conjunto de 30.045.854 registros y 14,3 GB vinculado a
Patria y atribuido a GordonFreeman. No se recuperó el post exacto ni el hilo;
las cantidades, categorías, actualidad y origen son alegaciones, y no se
estableció relación o diferencia con la oferta de Patria de 2025”. No aprobar
el ID con fecha `2026-09` como fecha del evento; mantener la clave del paquete
como identificador de investigación hasta resolver la cronología.

Root verificó en navegador que los dos X suministrados por el usuario cubren
Cultura y CPNB, no Patria, y comprobó el desafío del índice VECERT. Abrió además
por separado estas URLs el 2026-09-08:

| URL | Identidad/calidad y fecha | Contenido/accesibilidad actual | Veredicto y corroboración |
|---|---|---|---|
| `https://www.sotwe.com/Arr3ch0` | Espejo social de terceros; publicación candidata sin fecha verificable | Página de perfil accesible en lector web, contenido ajeno al alerta buscado | No respalda el alerta actual; sin archivo exacto recuperado |
| `https://www.twstalker.com/TODOENSANFELIPE` | Espejo social de terceros; publicación candidata sin fecha verificable | Error de recuperación web; el propietario registró desafío | `unavailable`; no post ni media verificados |
| `https://0.zone/hvckmvsoneria33-venezuelan-fundraising-platform-patria-data-leak-30000000-for-sale/` | Monitor 0.zone, referencia al caso histórico, no fuente GordonFreeman | Error actual del lector Root; propietario vio carcasa de app | `unavailable` actualmente; antecedente solo según auditoría preservada |
| `https://0.zone/dailyDetails/iCsF4pkBp1ppm_bbr0Zf` | Monitor 0.zone, issue 760 fechado 14-oct-2025 según auditoría | Error actual del lector Root | `unavailable` actualmente; no corroboración del nuevo reclamo |

Root leyó directamente la fila histórica `DyWzqbdc8diOkObs8RI_z`, su descripción
corregida y fuentes almacenadas. La coincidencia de víctima y unos 30 millones
de registros amerita investigar reutilización, pero no prueba duplicación.
No se acepta la frase “los registros son distintos” como conclusión sobre
conjuntos subyacentes: **relación no resuelta**. La pista tampoco se mezcla con
el caso de abuso de perfiles de fallecidos de mayo de 2026.

Para reconsiderar el alta, recuperar un permalink o ficha pública verificable
y resolver qué permite afirmar frente al caso anterior. Si después se admite
solo como alegación, usar `pending_verification` con razón explícita; no
`included`. `HOLD` es disposición de investigación, **no un nuevo enum de DB**.
No se normalizan ninguna cifra, severidad `CRITICAL`, dato biométrico ni impacto.
Revisión completa; no DML, inserción, fusión, eliminación o publicación.
