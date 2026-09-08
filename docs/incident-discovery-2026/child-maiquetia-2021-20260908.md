# Maiquetía — revisión del reclamo de pantalla del 6 de julio de 2021

## Decisión propuesta para Root

Esta revisión cubre únicamente el hijo IAIM/Maiquetía del registro agregado
`kntYvGJCHQ9uzqYrbLQaB`. Es una propuesta documental; no crea el registro, no
transfiere fuentes, no ejecuta DML y no cambia el padre.

**Propuesta: `pending_verification / insufficient_evidence`.** La alegación de
una pantalla de Maiquetía es específica y contemporánea, pero la contradicen
dos publicaciones oficiales visibles de IAIM. No hay autenticación
independiente de la imagen, registros técnicos, método, operador o impacto en
vuelos. El hijo conserva la disputa sin convertirla en una alteración
confirmada.

| Campo | Valor propuesto |
|---|---|
| `id` | `maiquetia-flight-screen-claim-2021-07-06` |
| `parent_id` | `kntYvGJCHQ9uzqYrbLQaB` |
| `victim_id` | `audit-row91-victim-iaim` — IAIM / Aeropuerto Internacional Simón Bolívar de Maiquetía |
| `status` / razón | `pending_verification` / `insufficient_evidence` |
| `date` | `2021-07-06`, fecha alegada en notas contemporáneas; no fecha/hora de ocurrencia autenticada |
| `report_date` | `2021-07-07`, publicación visible de ObservatorioFN y fecha pública del reclamo |
| `official_date` | `2021-07-08`, fecha de las dos respuestas oficiales de IAIM; no una nueva intrusión |
| `date_confidence` | `low` |
| `category` / `subcategory` | `information_content_security` / `unauthorised_modification_of_information`, como clasificación de la alegación reportada |
| `class_source_id` | `audit-row91-x-ovfn-1412879092102230016` |
| `official` | `true`, porque existe una respuesta oficial de IAIM; no significa confirmación oficial del ataque |

## Fechas y zona horaria

El expediente conserva `2021-07-06` como fecha del reclamo de ocurrencia y
`2021-07-07` como fecha de publicación de ObservatorioFN. La auditoría histórica
registró la tarjeta de Observatorio como visible a las 21:00 del 7 de julio y
las tarjetas de IAIM a las 03:55 y 03:57 del 8 de julio. Las fechas de los
campos se normalizan al calendario UTC solicitado para este paquete, pero la
zona horaria de las horas mostradas en tarjetas y fotografías no está
autenticada. Por tanto, no se reconstruye una hora local/UTC de la alteración;
`2021-07-08` es sólo la fecha de la negación oficial.

Las fotos adjuntas por IAIM muestran pantallas SINIV aproximadamente entre las
23:13 y 23:25 del 7 de julio. Fijan el estado de las pantallas fotografiadas en
ese momento, no operación continua durante todo el 6–7 de julio ni la ausencia
de una alteración anterior en otro dispositivo.

## Alcance atómico y límites

Este hijo representa únicamente la alegación de una pantalla de vuelos en
Maiquetía. ObservatorioFN afirmó que la pantalla mostraba «Maduro-Dictador» y
«DEA» y dijo haberlo verificado con organismos de seguridad aeroportuaria. La
Nación, El Tiempo/El Nacional-GDA, El Diario y Radio Fe y Alegría conservaron
la cadena pública del reclamo. TeamHDP queda como reclamante de baja confianza:
su tarjeta exacta y adjunto original no están disponibles y no se infiere
causalidad ni autoría técnica.

IAIM publicó el 8 de julio que sus pantallas no habían sido hackeadas, que la
imagen viral no pertenecía a su sistema de información de vuelos y que las
pantallas SINIV estaban operativas. Esta negación es evidencia primaria de la
posición de IAIM y contradicción del reclamo, no prueba por sí sola que ninguna
pantalla pudiera haber sido alterada antes.

No se traslada aquí ninguna detención, orden o seguimiento judicial de
Porlamar. Tampoco se traslada la negación/fotografía de IAIM al hijo BAER.
Porlamar y Maiquetía son víctimas y operadores distintos; los reportes
parecidos no demuestran una operación común ni un incidente único.

## Clasificación, actor e impacto

La clasificación propuesta es `information_content_security /
unauthorised_modification_of_information`, con confianza baja para este hijo:
describe el contenido de la alegación, no un hallazgo técnico. El vector es
desconocido. El mensaje interno reproducido por La Nación sobre sabotaje a
través de Internet no fue producido ni validado y no permite inferir `web`,
credenciales, explotación o acceso remoto.

El impacto permitido es una exhibición temporal de mensajes en una pantalla de
vuelos, **alegada y disputada**. Permanecen no demostrados la ubicación de la
imagen, duración, cambio de itinerarios, interrupción o retraso de vuelos,
continuidad operacional, acceso a sistemas, datos, credenciales,
exfiltración, pérdida financiera y número de personas afectadas. TeamHDP no es
autor atribuido; sólo se preserva como reclamante de baja confianza.

## Fuentes históricas asignadas

Todos los resultados siguientes son carry-forward explícito de la auditoría
histórica de Batch 89, inspeccionada el 1 de septiembre de 2026. Este paquete
no reclama una nueva visita, búsqueda pagada, acceso fresco, autenticación
adicional ni corroboración fuera de ese expediente. La tarjeta exacta de
TeamHDP devolvió históricamente `Not found`; su ausencia no se convierte en
evidencia positiva o negativa de la alegación.

| Fuente | Afirmación permitida | Propósito y límite |
|---|---|---|
| `bs_iZgqsmuQ1TpQRCp2rj` — El Diario | Síntesis de las alteraciones alegadas, la publicación de ObservatorioFN y el conflicto con IAIM. | `corroborating`; no logs, método ni procedencia autenticada de la imagen. Las referencias a Porlamar son contexto fuera de este hijo. |
| `audit-row91-x-ovfn-1412879092102230016` — ObservatorioFN | Tarjeta exacta visible del 7 de julio: pantalla de Maiquetía con «Maduro-Dictador» y «DEA», supuestamente verificada con seguridad aeroportuaria. | `corroborating`; no identifica consultados, no autentica ubicación ni publica logs; IAIM lo contradice. |
| `audit-row91-x-iaim-denial-1412983624652238848` — IAIM | Tarjeta exacta visible del 8 de julio: niega hackeo, dice que la imagen no es de su sistema y adjunta material marcado como falso y fotos SINIV. | `contradiction`; primaria para la posición oficial de IAIM, no prueba ausencia de todo evento previo. |
| `audit-row91-x-iaim-operational-1412984181215334402` — IAIM | Tarjeta exacta visible del 8 de julio: declara las pantallas totalmente operativas; fotos de la noche del 7 de julio. | `contradiction`; limita el estado de pantallas fotografiadas, no operación continua ni procedencia de la imagen. |
| `audit-row91-x-teamhdp-1412448770860724229` — TeamHDP | Terceros preservan la reivindicación del contenido mostrado. | `primary` para la procedencia del reclamo, con baja confianza; tarjeta y adjunto no disponibles (`Not found`); no atribución técnica. |
| `audit-row91-radiofe-denial-20210708` — Radio Fe y Alegría | Documenta la disputa ObservatorioFN/IAIM y separa el caso de Porlamar. | `corroborating`; no resuelve técnicamente la contradicción. |
| `8MT12tzLXaZZZzwVrntGc` — La Nación | Reporta la alegación, reproduce el reclamo de TeamHDP y ObservatorioFN, e incluye un mensaje interno no producido. | `corroborating`; depende de testigos/redes; no autentica imagen, acceso, operador, duración o impacto. |
| `8__fSmXZbAM7DCVwP2PTo` — El Tiempo / El Nacional-GDA | Repite la alegación de Maiquetía durante minutos y menciona Porlamar como caso similar. | `corroborating`; cadena sindicada, sin fuente original, forense ni medición; omite la negación posterior. |

## Contradicción que debe sobrevivir

La tarjeta exacta visible de ObservatorioFN afirma el reclamo y una supuesta
verificación con seguridad aeroportuaria. Las tarjetas exactas visibles de IAIM
del 8 de julio niegan que las pantallas estuvieran hackeadas, dicen que la
imagen viral no corresponde al sistema de información de vuelos y muestran
SINIV operativas. Las fotografías son compatibles con el estado declarado por
IAIM a última hora del 7 de julio, pero no resuelven retrospectivamente la
procedencia de la imagen ni la posibilidad lógica de otro dispositivo o momento.

Este conflicto no debe colapsarse en “IAIM confirmó un ataque” ni en “la
alegación fue técnicamente refutada”: el registro carece de evidencia técnica
independiente suficiente para cualquiera de esas conclusiones.

## Guardas de adjudicación

- Mantener este hijo en `pending_verification / insufficient_evidence` hasta que exista autenticación independiente de la imagen, registros u otra evidencia técnica.
- Conservar `official_date: 2021-07-08` como fecha de la respuesta oficial de IAIM; no usarla como fecha de intrusión.
- Mantener desconocidos método, vector, acceso, operador, duración, itinerarios, vuelos, datos, credenciales, exfiltración y pérdida financiera.
- No vincular TeamHDP técnicamente con la alegación ni con las personas del caso Porlamar.
- No crear hijos por artículo, post, tarjeta oficial, fotografía o fecha de publicación; este paquete cubre un solo reclamo de Maiquetía.
- El padre agregado y sus fuentes permanecen preservados como procedencia hasta una implementación autorizada por Root.
