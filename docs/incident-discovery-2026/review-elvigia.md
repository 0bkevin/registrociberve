# Revisión individual: empresa privada no identificada / operación PNB en El Vigía

## Asignación y disposición

- **Clave candidata / ID estable propuesto:** `el-vigia-private-company-pnb-2026-08-23`.
- **Propietario individual y fecha:** `/root/review_elvigia`, Luna/xhigh; revisión 2026-09-08. El selector Fast no está expuesto.
- **Veredicto propuesto:** **`pending_verification`** (`insufficient_evidence`). Hay un reporte policial contemporáneo sobre una denuncia de hackeo y una operación con seis detenidos, pero el afectado no está identificado y no hay corroboración primaria ni hallazgo técnico público.
- **Root review:** propuesta pendiente aceptada con correcciones, 2026-09-08. **Base de datos:** ninguna acción.

## Evento y alcance

- **Título español propuesto:** *PNB desmantela red tras denuncia de hackeo a una empresa privada no identificada y migración de clientes en Venezuela (reportado el 23 de agosto de 2026)*.
- **Descripción propuesta:** 2001 Online y dos republicaciones locales informaron que representantes de una empresa privada denunciaron ante la PNB la vulneración de su sistema y una migración no autorizada de su cartera de clientes, con pérdidas financieras alegadas. La PNB detuvo a seis personas en flagrancia en El Vigía y reportó equipos informáticos, formularios Siipol/INTT y certificados médicos falsificados; las actuaciones quedaron a la orden del Ministerio Público. La empresa, su dominio, el momento del acceso y cualquier hallazgo forense no se hicieron públicos.
- **Entidad afectada:** empresa privada venezolana no identificada; alias, dominio, sector y razón social desconocidos. No se debe inferir el nombre a partir de la ciudad, de los servicios ofrecidos por los detenidos o de registros empresariales.
- **Fechas:** fecha del incidente y de la denuncia desconocidas; primera divulgación comprobada en las tres páginas, el **23/08/2026**. 2001 Online marca 15:12; Primera Edición marca 23/08/2026; Mundial Zulia presenta “El Vigía / Valencia, 23 de agosto de 2026”. La fecha de publicación no debe convertirse en fecha del hackeo ni de la operación.
- **Tipo, vector e impacto:** intrusión presunta contra un sistema de una empresa y abuso comercial consecuente, según reporte policial; vector, cuentas o sistema afectado, datos accedidos, exfiltración, cantidad de clientes, duración y monto de pérdidas: desconocidos. La falsificación de documentos es una conducta presunta separada y no demuestra una intrusión en Siipol o INTT ni una brecha de esos organismos.
- **Atribución y confianza:** las notas atribuyen la narración al “reporte policial”. No identifican a los seis detenidos ni permiten afirmar culpabilidad, autoría técnica o intención más allá de la alegación policial. Confianza moderada para la existencia de la publicación y de una operación anunciada; baja para el compromiso informático y su alcance.
- **Por qué es un incidente específico dentro de la ventana:** dos notas accesibles describen expresamente una denuncia de hackeo/vulneración y una consecuencia sobre la cartera de clientes; por tanto, es un candidato de ciberincidente reportado en la ventana 2026-01-08–2026-09-08. La falta de identidad de la víctima y de evidencia técnica justifica mantenerlo pendiente.

## Control de duplicados (360 registros)

En `registrociberve-incident-audit`, base `incident_audit_reviewed`, se hizo una consulta de solo lectura sobre los **360 incidentes, 1.411 fuentes, 360 resúmenes de fechas y 372 relaciones de víctimas**. Se compararon títulos/descripciones, nombres y dominios de víctimas, fechas de cronología y URLs de fuentes con `El Vigía/El Vigia`, PNB/CPNB, INTT, Siipol, hackeo, cartera de clientes y las tres URLs candidatas. No hay resumen de incidente con fecha primaria o pública del 23/08/2026 o posterior, ninguna de las tres URLs y ningún afectado identificado como El Vigía o como esta empresa.

Los vecinos de institución más cercanos son `Sn0Bjgf3qBb0yHMdJUQSi` (reclamo no verificado de 500 GB atribuido al INTT, 17/01/2026), `mSbWQM0bLBm_nDhFKDGFT` (supuestos registros del INTT, 07/06/2026) y `navzYsYJHxV_TTY4S-w4H` (reclamo no verificado sobre el CPNB, 09/04/2026). También existen registros de campañas PNB/INTT de 2017 y reclamos PNB de 2025. Son entidades, fechas, fuentes y tipos de alegación distintos; no son duplicados ni actualizaciones de esta operación policial. Al no estar nombrada la víctima, la deduplicación por entidad solo puede afirmarse como **no encontrada en el corpus**, no como imposibilidad absoluta de relación.

## Revisiones de fuentes

### S1 — 2001 Online (reporte secundario)

- **URL canónica:** https://2001online.com/sucesos/hackearon-a-una-empresa-para-robarle-clientes-y-emitian-documentos-del-siipol-e-intt-pnb-desmantela-red-202682315120
- **Identidad/fecha/acceso:** 2001 Online, Jheilyn Cermeño; 23/08/2026, 15:12. Cuerpo real renderizado con Playwright Chromium independiente, HTTP 200, el 08/09/2026.
- **Contenido:** atribuye a un reporte policial la denuncia de hackeo, migración no autorizada de clientes y pérdidas; añade seis arrestos, equipos y formularios Siipol/INTT. Sostiene la existencia de la denuncia y operación anunciada, no el hecho técnico.
- **Límites/corroboración/veredicto:** no nombra la empresa, ni ofrece comunicado PNB, expediente, indicadores o forense. No se halló archivo ni fuente primaria. **Verdict: partial support** para un incidente reportado, insuficiente para inclusión.
- **X:** no aplica; no es URL X ni se usó post.

### S2 — Primera Edición COL (reporte secundario local)

- **URL canónica:** https://primeraedicioncol.com/pnb-desmantela-red-de-ciberdelito-y-falsificacion-de-documentos-en-el-vigia/
- **Identidad/fecha/acceso:** Primera Edición Costa Oriental del Lago, autor `primeraedicioncol`; 23/08/2026. Cuerpo renderizado con Chromium independiente, HTTP 200, el 08/09/2026.
- **Contenido:** repite denuncia de hackeo, desvío de cartera de clientes, pérdidas alegadas, seis detenidos, equipos, documentos falsos y remisión al Ministerio Público. Sostiene una versión periodística de la actuación, no su validación técnica.
- **Límites/corroboración/veredicto:** no identifica víctima, detenidos, sistema, vector ni evidencia; no enlaza PNB/MP. Redacción y secuencia coinciden sustancialmente con S1: corrobora circulación, no independencia. **Verdict: partial support**.
- **X:** no aplica; no es fuente X ni se verificó post.

### S3 — Mundial Zulia Radio Internacional (reporte/republicación)

- **URL canónica:** https://www.mundialzulia.com/2026/08/venezuela-la-pnb-desmantela-red-de.html
- **Identidad/fecha/acceso:** Mundial Zulia Radio Internacional; rotula “El Vigía / Valencia, 23 de agosto de 2026”. Título y cuerpo visibles en Playwright Chromium independiente, HTTP 200, el 08/09/2026.
- **Contenido:** afirma denuncia de una empresa privada, seis detenidos, equipos, planillas Siipol/Cicpc, formularios INTT y reposos falsificados; conserva la alegación de vulneración para robar clientes. No identifica la compañía.
- **Límites/corroboración/veredicto:** no presenta fuente policial, víctima, expediente o forense. Parece reformulación cercana de S1/S2; no es tercera confirmación independiente. **Verdict: partial support** para publicación/operación anunciada, no compromiso probado.
- **X:** no aplica; no se usó post, cuenta ni multimedia X.

## Búsqueda focalizada y hallazgos negativos

Se hicieron búsquedas acotadas combinando cinco líneas: la frase del titular y “El Vigía”; PNB/CPNB + ciberdelito; cuentas oficiales PNB en Instagram/Facebook; Ministerio Público/MP + El Vigía; y “migración de cartera de clientes” + hackeo. No se halló una declaración primaria de la PNB, un boletín del Ministerio Público, una entrevista de la empresa ni una identificación pública verificable de la víctima. Los resultados sustantivos fueron las mismas notas o páginas derivadas. No se reintentó Google tras el bloqueo ya documentado. No se descargaron documentos incautados, datos personales, foros o corpus de filtraciones.

## Datos de admisión propuestos

- **Estado de registro:** `pending_verification`; razón `insufficient_evidence`. No corresponde `included` mientras la víctima siga innominada y el único soporte sea un relato policial reproducido por prensa.
- **Entidad/víctima:** “empresa privada venezolana no identificada”, rol `direct_victim` reportado; país Venezuela; dominio, sector, alias y criticalidad `unknown`. La PNB y el Ministerio Público son autoridades intervinientes, no víctimas.
- **Clasificación:** `intrusions` como clasificación reportada de baja confianza; vector `unknown`; impacto funcional e impacto de información `unknown`. Registrar únicamente pérdidas financieras alegadas, sin cuantía ni confirmación. La falsificación de documentos puede quedar en la descripción policial, no como compromiso de los sistemas Siipol/INTT.
- **Cronología:** 23/08/2026 como `publicly_reported_at` y primera divulgación; fecha de denuncia, operación y acceso desconocidas. No registrar 23/08 como fecha de intrusión.
- **Verificación/atribución:** confianza baja para el hecho técnico; media para que la PNB realizó el procedimiento según tres reportes convergentes. Actor, nombres de detenidos, culpabilidad y relación técnica con el sistema: desconocidos. Fuentes S1–S3 como `media_report`, con S1 como principal del relato y S2/S3 como corroboración dependiente.
- **Descripción de inclusión futura:** si aparece una fuente PNB, MP o víctima que nombre la entidad o documente el acceso, conservar la atribución (“según la PNB”/“la empresa denunció”) y actualizar solo los campos corroborados. No asignar severidad ni contar clientes o pérdidas sin evidencia.

## Reconciliación de Root

Root abrió 2001 Online y revisó las tres fichas, sus dependencias y las
comparaciones del inventario. Acepta **`pending_verification`**, razón
`insufficient_evidence`, no inclusión principal. La prensa describe un caso
concreto, pero la identidad de la empresa y el supuesto acceso siguen sin
verificación primaria. La ausencia de coincidencia no permite asegurar que la
empresa no aparezca bajo otro nombre en el inventario.

Correcciones de admisión: no inventar una entidad/víctima nominal ni enlazar PNB,
INTT o Siipol como afectados. Si se carga como reclamo pendiente, dejar sin
asociación de víctima identificada y describir expresamente la empresa no
nombrada. Fecha pública/primaria `2026-08-23` **de reporte**, no día de acceso ni
del procedimiento. Título final: **“Medios reportaron una denuncia de acceso
indebido a una empresa no identificada vinculada a una operación de la PNB en
El Vigía (agosto de 2026)”**. Vector, severidad, cantidades y actor desconocidos;
ninguna declaración de culpabilidad o de compromiso de organismos públicos.

Revisión individual terminada con deduplicación limitada por víctima anónima.
No se propone SQL ni se realizó escritura, publicación o atribución penal.
