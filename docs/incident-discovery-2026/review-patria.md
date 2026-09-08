# Revisión individual: perfiles de fallecidos en Sistema Patria (mayo de 2026)

Paquete de admisión individual. Revisión realizada el **2026-09-08** por
`Luna/xhigh` (selector Fast no expuesto). No hubo escrituras en la base de
datos, despliegues, contacto con personas ni descarga de datos personales. La
fecha de acceso indicada abajo es la fecha de esta revisión, no la fecha del
hecho.

## Asignación y disposición

- **Candidate key:** `sistema-patria-deceased-profile-misuse-2026-05`
- **Proposed stable incident ID:** `patria-deceased-profiles-anzoategui-2026-05`
- **Dedicated incident owner:** `/root/review_patria`, Luna/xhigh; 2026-09-08.
- **Verdict:** **propose included**, con descripción atribuida a CICPC,
  confianza de evidencia media y campos técnicos/impacto desconocidos. La
  inclusión propuesta registra una denuncia policial y una detención reportada;
  no equivale a condena, culpabilidad probada ni confirmación de una intrusión
  de la plataforma.
- **Root review:** accepted as an inclusion proposal with corrections below,
  2026-09-08; not inserted or published.
- **Database action:** none.

La recomendación de inclusión se basa en que el caso es target-specific,
describe uso no autorizado de perfiles y una operación financiera alegada, y
contiene una detención concreta atribuida al CICPC. Si la política editorial
exige inspección directa del comunicado policial original, el estado alternativo
prudente es `pending_verification` hasta recuperar ese post; no debe rechazarse
ni fusionarse por esa ausencia.

## Evento y alcance

### Título y descripción propuestos

**Título:** `CICPC reportó detención por acceso no autorizado a perfiles de
fallecidos del Sistema Patria y presunto desvío de fondos en Anzoátegui (mayo
de 2026)`

**Descripción:** `El 12 de mayo de 2026, medios venezolanos reportaron que la
Delegación Municipal Puerto La Cruz del CICPC había detenido en la avenida
Alberto Ravell, municipio Sotillo, estado Anzoátegui, a dos hombres a quienes
el director Douglas Rico atribuyó el uso de identidades de personas fallecidas
para ingresar a perfiles que seguían activos en el Sistema Patria y cambiar las
cuentas bancarias asociadas. El reporte policial, reproducido por los medios,
presenta el desvío y la sustracción de fondos como propósito o resultado de la
operación y dice que se incautaron un teléfono, documentos de identidad y
tarjetas bancarias. No se publicaron el primer día de acceso, la duración, el
número de perfiles, el monto, una contabilidad de transferencias ni un método
técnico. La imputación y la culpabilidad de los detenidos no están establecidas
por estas fuentes.`

### Entidad, país y víctimas

- **Entidad/alias:** Sistema Patria / Plataforma Patria; dominio de referencia
  `patria.org.ve`; Venezuela.
- **Lugar:** avenida Alberto Ravell, municipio Sotillo, estado Anzoátegui
  (Puerto La Cruz), Venezuela.
- **Qué resulta afectado:** perfiles de usuarios fallecidos que, según la
  atribución policial, seguían registrados; los beneficios o fondos asociados
  a esos perfiles. No se identifican beneficiarios concretos ni se copian
  números de cédula, tarjetas, cuentas o imágenes.
- **Cautela sobre la entidad:** el Sistema Patria es el servicio abusado o
  mediador del supuesto acceso. No hay evidencia de que se vulnerara su base de
  datos, código, infraestructura, autenticación global o todos los perfiles de
  personas fallecidas. No debe modelarse como “plataforma hackeada”.

### Fechas y cronología

| Fecha | Tipo | Hecho respaldado | Límite de la fecha |
|---|---|---|---|
| Desconocida | unknown | El CICPC habría investigado accesos a perfiles y cambios de cuentas bancarias | Las fuentes no dicen cuándo comenzó el acceso ni por cuánto tiempo ocurrió |
| **2026-05-12** | disclosure | Notitarde y La Prensa de Monagas publicaron el reporte de la detención | La fecha de la página demuestra la publicación, no el día del procedimiento; como máximo demuestra que la detención ya había ocurrido para esa fecha y no es fecha del primer acceso o de una transferencia |
| **2026-05-13** | publication | El Pitazo publicó su nota, con la fórmula “detenidos recientemente” | La nota no aporta el día del arresto ni un permalink al post policial |

La fecha primaria propuesta es 2026-05-12 solamente como fecha del primer reporte
público/procedimiento reportado, con confianza **low-to-medium**. El rango del
acceso debe permanecer desconocido. “Recientemente”, “desviar” y “sustraer” no
permiten convertir la fecha de publicación en fecha de ataque ni probar que cada
transferencia se completó.

### Tipo, vector, impacto y atribución

- **Tipo de incidente:** uso no autorizado de cuentas/perfiles y fraude
  financiero alegado; incidente de alcance de seguridad porque describe acceso y
  modificación de perfiles de un servicio digital concreto, no una advertencia
  general.
- **Vector:** suplantación de identidad y uso de credenciales/perfiles de
  terceros, según la atribución policial. El mecanismo para obtener acceso,
  credenciales o documentos es desconocido. No se debe inferir phishing,
  malware, explotación, bypass de autenticación ni acceso privilegiado al
  sistema.
- **Modificación:** el cambio de la cuenta bancaria asociada se atribuye al
  procedimiento policial; no hay logs ni captura verificable.
- **Impacto financiero:** el informe dice “desviar y sustraer fondos” y los
  titulares periodísticos hablan de “robar fondos”, pero no aclara si se trata
  de intentos, transferencias completadas o una mezcla de ambos. Monto, moneda,
  número de perfiles y número de beneficiarios: **unknown**.
- **Datos:** la incautación de cédulas y tarjetas demuestra una alegación de
  posesión de documentos, no una extracción de la base de datos de Patria ni una
  filtración. Exfiltración, publicación de datos, credenciales expuestas y
  acceso a la base de datos: **unknown / no demostrado**.
- **Disponibilidad:** no se reportó interrupción del servicio ni de cuentas
  globales.
- **Atribución:** la policía atribuye la conducta a los dos detenidos
  identificados en las notas. Es una imputación/alegación de investigación y
  una detención, no una determinación judicial de culpabilidad. No se atribuye
  a Patria, al gobierno, a un grupo criminal más amplio ni a un actor técnico.

## Comprobación de duplicados

Se consultó en modo de solo lectura la base `registrociberve-incident-audit`,
base `incident_audit_reviewed`, contra los 360 registros, títulos,
descripciones, víctimas y URLs de evidencia. No aparece el evento de mayo de
2026, los dos nombres de detenidos ni ninguna de las dos URLs candidatas.

Los registros más cercanos son distintos:

| ID existente | Evento | Por qué no es duplicado |
|---|---|---|
| `2eCgRljE7emYUP6n_Jzim` | Reclamo TeamHDP sobre acceso/datos de Carnet de la Patria, 2017-05-06 | Nueve años antes, actor y mecanismo distintos; no hay detenidos ni perfiles de fallecidos de 2026 |
| `Hfe-CbghBy43rhmmfR1mw` | Reclamo SistemFail sobre unas 90.000 cuentas de Patria, 2023-05-04 | Reivindicación pública no confirmada, fecha y actor distintos; no es el procedimiento del CICPC de Anzoátegui |
| `iDKUp2AqJZ74hN_hRyyTQ` | Reporte indirecto de una supuesta caída de Patria, 2024-08-01 | Evento de disponibilidad no verificado, sin perfiles, acceso o detenidos |
| `T9lpRuxr4raFg57LPuaoA` | Campaña de phishing atribuida a Los Ciberandinos contra usuarios de BDV/Patria, marzo de 2025 | Campaña, fechas, lugares y método distintos; aquel registro trata páginas/perfiles espejo, no este arresto |
| `DyWzqbdc8diOkObs8RI_z` | Anuncio de venta no verificado de datos supuestamente de Patria, 2025-10-14 | Listing de dark web/monitorización, sin relación con estos detenidos o la investigación de Anzoátegui |
| `fHn-CfDb6wWFj3ftxdkNJ` | Reclamo [Mod] Tanaka sobre FarmaPatria, 2026-04-20 | Otra entidad, actor y tipo de reclamo; no es Sistema Patria ni el mismo procedimiento |

El patrón de abuso de beneficios de Patria no convierte esos casos en el mismo
incidente. También existen notas antiguas sobre fraude a jubilados, pero no
aparecen como la misma fila, URL o cronología y no se usan como corroboración de
este caso.

## Revisión individual de fuentes

Fecha de acceso de las páginas editoriales: **2026-09-08**. Las dos fuentes
propuestas por `civil-leads.md` se abrieron completas y se comparó el texto
visible. Los artículos son accesibles; un buscador o un HTTP 200 por sí solos no
se cuentan como inspección de un post social.

### `patria-src-01` — El Pitazo

- **URL canónica:**
  <https://elpitazo.net/sucesos/sistema-patria-dos-hombres-estan-detenidos-por-usurpar-identidades-y-desviar-fondos/>
- **Identidad/calidad:** El Pitazo, medio venezolano independiente; firma
  “Redacción El Pitazo”. Es una fuente secundaria de calidad media-alta para lo
  que el medio reporta, no el comunicado policial original.
- **Publicación:** 2026-05-13. La página muestra “13 de mayo de 2026”; no
  muestra hora ni fecha del procedimiento.
- **Inspección:** página HTML completa abierta y leída; título, bajada, cuerpo,
  autor, fecha, enlaces a Patria y todos los límites relevantes fueron visibles.
- **Qué respalda:** que el medio informó la detención de dos hombres en Sotillo,
  que atribuyó a Douglas Rico/CICPC la explicación de ingreso a perfiles de
  usuarios fallecidos no eliminados, cambios de cuentas bancarias y desvío o
  sustracción de fondos, además de la incautación de un teléfono, documentos y
  tarjetas. También respalda que al momento de la nota no había monto ni número
  de perfiles publicados.
- **Limitaciones:** la nota dice “detenidos recientemente”; no determina cuándo
  empezaron los accesos, qué perfiles se tocaron, si hubo transferencias
  completadas, cuánto dinero, qué credenciales se usaron ni si se accedió a
  sistemas internos. La mención de Douglas Rico enlaza a la página genérica de
  Patria/CICPC, no al post social exacto.
- **Corroboración/archivo:** Notitarde publicó una nota del 12 de mayo con la
  misma detención y La Prensa de Monagas remite explícitamente a “Vía Notitarde”.
  El CDX de Internet Archive fue intentado, pero el servicio respondió
  “Temporarily Offline”; no se usó un archivo inexistente como prueba.
- **X/browser:** no aplica a esta URL. La búsqueda del supuesto original social
  se documenta abajo; no se convirtió el resultado de búsqueda en evidencia.
- **Verdict de fuente:** **supports**, como reporte periodístico específico de
  una alegación oficial y una detención; no confirma por sí solo culpabilidad,
  escala, resultado financiero ni intrusión de Patria.

### `patria-src-02` — La Prensa de Monagas

- **URL canónica:**
  <https://laprensademonagas.com/sistema-patria-capturan-a-sujetos-que-robaban-fondos-usando-perfiles-de-fallecidos/>
- **Identidad/calidad:** La Prensa de Monagas, medio regional venezolano;
  firma Noelis Idrogo. Fuente secundaria. El propio artículo termina con “Vía
  Notitarde”, por lo que no se cuenta como corroboración independiente del
  contenido policial.
- **Publicación:** 2026-05-12; la página muestra “12 de mayo de 2026” y
  “Última modificación 12 de mayo de 2026”. No da hora del arresto.
- **Inspección:** artículo HTML completo abierto y leído; título, bajada, autora,
  fecha, cuerpo y la atribución a Notitarde fueron visibles.
- **Qué respalda:** publicación contemporánea de la detención en avenida Alberto
  Ravell, Sotillo, y el relato atribuido a Douglas Rico sobre usurpación de
  identidades, ingreso a perfiles de fallecidos, cambios de cuentas bancarias y
  desvío/sustracción de fondos. También reproduce la incautación descrita.
- **Limitaciones:** el verbo del titular (“robaban”) es más concluyente que la
  evidencia disponible; el cuerpo sigue siendo una reproducción sin cantidad,
  número de cuentas, fecha de acceso, logs, expediente o prueba de transferencia.
  La nota es dependiente de Notitarde y no enlaza el post de Rico.
- **Corroboración/archivo:** Notitarde es el origen citado; El Pitazo es el
  reporte contemporáneo no idéntico que atribuye la información a Rico. No hay
  archivo histórico utilizable al 2026-09-08.
- **X/browser:** no aplica a esta URL.
- **Verdict de fuente:** **partial support**; sirve para fijar la fecha de
  publicación y mostrar que el reporte circuló, pero no añade una verificación
  independiente ni prueba “robo” completado.

### `patria-src-03` — Notitarde (fuente media adicional descubierta)

- **URL canónica:**
  <https://www.notitarde.com.ve/sucesos/100312/detenidos-por-usurpar-perfiles-de-fallecidos-en-el-sistema-patria-para-desviar-fondos-en-anzoategui>
- **Identidad/calidad:** Notitarde, medio venezolano de cobertura nacional.
  Página de Sucesos; el pie dice “VÍA NT” y “Fuente Editoría de Notitarde”.
  Es el texto contemporáneo que La Prensa cita, por lo que debe agruparse con
  esa cadena, no sumarse como una segunda confirmación policial independiente.
- **Publicación:** 2026-05-12. La página muestra el título, bajada y fecha,
  sin hora ni fecha de acceso original.
- **Inspección:** página completa visible; cuerpo y metadatos editoriales leídos.
- **Qué respalda:** la detención atribuida a la Delegación Municipal Puerto La
  Cruz por acceso indebido; el relato de Rico sobre perfiles de fallecidos,
  cambios de cuentas bancarias y propósito de desviar/sustraer fondos; la
  incautación y puesta a la orden del Ministerio Público.
- **Limitaciones:** tampoco contiene el post original, número de expediente,
  logs, monto, perfiles afectados ni resultado judicial. “Acceso indebido” es la
  caracterización del reporte, no prueba forense del vector.
- **Corroboración:** El Aragüeño publicó el mismo 12 de mayo y marcó “Vía
  Notitarde”; Táchira Noticias (12 de mayo, 16:11) y NotiVeraz (15 de mayo)
  repiten sustancialmente la misma formulación. Son espejos o derivados, no
  fuentes técnicas independientes.
- **X/browser:** no aplica a esta URL.
- **Verdict de fuente:** **supports** la existencia y fecha del reporte
  periodístico; **partial** para el hecho subyacente, por ausencia del original
  policial y de prueba de transferencias.

### `patria-src-04` — búsqueda del original público de CICPC/Douglas Rico

- **URL intentada:** <https://www.instagram.com/douglasricovzla/> (perfil
  público reportado por las notas; no se halló permalink del post de mayo).
- **Identidad/calidad:** el perfil es el supuesto canal de Douglas Rico, director
  del CICPC, pero la identidad y el contenido de este caso no pudieron
  inspeccionarse en la sesión sin autenticación.
- **Resultado de navegador real independiente:** Chromium indicado por la tarea
  redirigió el perfil a
  `https://www.instagram.com/accounts/login/?next=...`; no mostró biografía,
  publicación, texto, fecha ni medio del caso. Un intento de un post histórico
  encontrado en resultados (`C8sRj9lhOmv`) devolvió “Post isn't available” y no
  corresponde a este incidente.
- **Búsqueda dirigida:** búsquedas web de los nombres, la frase sobre perfiles
  fallecidos, `site:instagram.com/douglasricovzla`, `site:cicpc.gob.ve` y
  `site:facebook.com` no devolvieron el permalink original; solo devolvieron
  reportes que dicen citar las redes de Rico.
- **X/browser:** se probaron las búsquedas exactas
  <https://x.com/search?q=%22Wilmer%20Jos%C3%A9%20Chauran%22&src=typed_query&f=live>
  y
  <https://x.com/search?q=%22Sistema%20Patria%22%20%22fallecidos%22%20since%3A2026-05-01%20until%3A2026-06-01&src=typed_query&f=live>.
  Ambas terminaron en la página de onboarding/login de X y no mostraron posts.
  El perfil directo <https://x.com/DouglasRicoVzla> devolvió HTTP 403 en el
  navegador. Un login gate o un snippet no es verificación.
- **Archivo:** la consulta CDX de Internet Archive no fue utilizable porque el
  servicio estaba temporalmente fuera de línea; no se afirma que exista una
  captura.
- **Verdict de fuente:** **unavailable** para este incidente. Es una pista de
  origen, no una fuente admitida como evidencia inspeccionada.

### Corroboración no incorporada como prueba independiente

Se abrieron además El Aragüeño (<https://elaragueno.com.ve/usurpaba-perfiles-de-fallecidos-en-el-sistema-patria-para-desviar-fondos-en-anzoategui/>),
Táchira Noticias (<https://tachiranoticias.com/noticia/caen-los-hackers-de-ultratumba-robaban-bonos-de-personas-fallecidas-que-todavia-estaban-en-el-sistema-patria>),
y NotiVeraz (<https://notiveraz.com/detenidos-varios-sujetos-que-usurpaban-identidades-y-vulneraban-cuentas-en-el-sistema-patria/>).
El primero declara “Vía Notitarde”; los otros reproducen el mismo párrafo y no
aportan el post CICPC, expediente ni evidencia técnica. Se registran como
corroboración de circulación/publicación, no como tres fuentes independientes.

## Búsqueda, navegador y acceso

El buscador web disponible (no Google) se usó para un conjunto acotado de
consultas dirigidas:

1. `"Wilmer José Chauran" "Anthony José López Tirado" CICPC`.
2. `site:instagram.com/douglasricovzla "Sistema Patria" fallecidos`.
3. `site:facebook.com/douglasricovzla "Sistema Patria" fallecidos`.
4. `site:cicpc.gob.ve "Sistema Patria" 2026 Chauran`.
5. `"Douglas Rico" "fallecidos" "Sistema Patria" Instagram`.

Los resultados verificables fueron El Pitazo, Notitarde y copias derivadas. No
se repitieron los intentos de Google ya documentados como bloqueados en
`civil-leads.md`. El navegador independiente usó el Chromium indicado con
`--no-sandbox`; no se usó la vista previa compartida. X e Instagram quedaron en
login/403 y por ello no hay una publicación social exacta que citar como
corroboración.

## Datos de admisión propuestos

Mapeo conservador al esquema existente, sin insertar filas:

| Campo | Valor propuesto | Confianza/nota |
|---|---|---|
| `incidents.title` | Título anterior, con “CICPC reportó” y “presunto” | Evita presentar la acusación como hecho judicial probado |
| `incidents.description` | Descripción anterior | No incluye monto, número de perfiles, fecha de primer acceso ni plataforma comprometida |
| Entity/victim | `Plataforma Patria / Sistema Patria`, Venezuela; servicio usado para perfiles de beneficiarios | No afirmar `direct_victim` de infraestructura; marcar como servicio/entidad mediadora y perfiles/beneficios afectados |
| Primary classification | `intrusions / unauthorised_access_to_information_systems` | Medium/low: acceso a perfiles alegado por CICPC, sin forense |
| Secondary classification | `fraud / unauthorised_financial_transaction` | Medium/low: desvío/sustracción es alegado; ejecución y monto no probados |
| Vector | `impersonation_spoofing` o `improper_usage` | Medium/low; identidad/perfil de tercero, método técnico desconocido |
| Primary date | 2026-05-12 | Solo primer reporte/procedimiento publicado; no fecha del primer acceso |
| `publicly_reported_at` | 2026-05-12 | La Prensa/Notitarde; El Pitazo es 2026-05-13 |
| `official_statement_date` | null | El original de Rico no fue inspeccionado; hay atribución mediática, no statement verificable |
| Access/event range | unknown, no later than 2026-05-12 para la detención reportada | No inventar rango |
| Affected systems | perfiles de usuarios en Sistema Patria y cuentas bancarias asociadas, ambos “según el reporte” | No incluir base de datos, servidores o código de Patria |
| Financial impact | null/unknown | Sin monto, moneda, cuentas, número de víctimas ni prueba de transferencia completada |
| Data impact | unknown; no exfiltration/publication confirmed | Cédulas/tarjetas incautadas no prueban una filtración de Patria |
| Service availability | false/not reported | No se informó interrupción de la plataforma |
| Severity | unknown, confidence low | No asignar gravedad por etiqueta “hackers” o por fondos no cuantificados |
| Actor | dos detenidos identificados por las fuentes; actor técnico y responsabilidad final unknown | No copiar documentos, números ni datos de terceros; no marcar culpabilidad confirmada |
| Verification | `has_official_statement=false`; strongest available media URL: El Pitazo o Notitarde | `true` solo si Root consigue y revisa el post CICPC exacto |

### Elementos que deben quedar explícitamente desconocidos

- fecha/hora de cada acceso y de cualquier transferencia;
- si hubo acceso autorizado por terceros, credenciales obtenidas por engaño o
  explotación técnica;
- si “desviar y sustraer” describe intentos, una o más transferencias completas,
  o la inferencia de la investigación;
- número de perfiles/beneficiarios, monto, moneda y recuperación de fondos;
- acceso a datos personales más allá de la alegación de documentos incautados;
- intrusión, fallo o compromiso de `patria.org.ve` o de la infraestructura de
  cualquier banco;
- resultado procesal, condena, cooperación de Patria o informe forense.

## Reconciliación de Root

Root abrió por separado El Pitazo, Notitarde y La Prensa de Monagas y comprobó
sus fechas, el relato atribuido a Douglas Rico y la dependencia explícita de
La Prensa respecto de Notitarde. No son tres confirmaciones independientes.
Revisó los resultados negativos del canal original y comparó los casos de
Patria del inventario; no encontró este procedimiento. El perfil social
inaccesible no se incorpora como una declaración oficial verificada.

**Decisión editorial propuesta: `included`, razón `documented_account_misuse`.**
Es un caso específico de acceso y modificación de perfiles reportado por medios
identificados, no una simple alerta general. La inclusión documenta la alegación
policial, no culpabilidad ni compromiso confirmado de la infraestructura.

Correcciones obligatorias al preparar la admisión: vector `unknown` (no escoger
entre dos mecanismos inferidos); confianza `medium` para el reporte y `low`
para detalles técnicos, nunca el valor no válido `low-to-medium`; fuente
principal El Pitazo y cadena secundaria Notitarde/La Prensa. No crear fichas de
actor nominales para los detenidos. La fecha primaria/pública del 12 de mayo es
de reporte: el día del acceso y del procedimiento siguen desconocidos. No existe
`official_statement_date` en el esquema; esa limitación va en notas. Usar
`has_official_statement=false` para indicar que no se inspeccionó el original,
no como prueba de que nunca se publicó.

Revisión individual terminada; tres artículos propuestos como evidencia y un
canal de origen no recuperado. Ninguna escritura DB ni publicación realizada.
