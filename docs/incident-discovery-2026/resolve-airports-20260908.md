# Resolución de atomicidad — Porlamar/Maiquetía — 2026-09-08

## Alcance y método

Esta revisión cubre **únicamente** `kntYvGJCHQ9uzqYrbLQaB`. Leí `AGENTS.md`,
la política de inclusión, el manifiesto de atomicidad y el informe histórico
por fuente en [`docs/incident-audit-report.md`](../incident-audit-report.md),
además del grafo completo de la base local
`incident_registry_scope_followup_20260908_test` mediante consultas de solo
lectura. Las tablas principales y las vistas `registry_*` coinciden para esta
fila: 1 incidente, 11 fuentes, 2 víctimas y 6 eventos cronológicos. También
revisé clasificación, vector, impacto, severidad, atacante y verificación.

Esto es una resolución acotada de identidad de objetivo, no una auditoría de
los otros 359 incidentes ni una nueva investigación web. No hubo DML, scripts,
transferencia de fuentes, eliminación, producción ni despliegue.

## Disposición propuesta

La fila actual mezcla dos aeropuertos operados por entidades distintas y dos
resultados probatorios incompatibles. No debe seguir contando como un único
incidente atómico ni sus afirmaciones deben copiarse de un aeropuerto al otro.

| Registro | Propuesta | Razón |
|---|---|---|
| `kntYvGJCHQ9uzqYrbLQaB` (padre actual) | Conservar íntegramente como `excluded` / `aggregate` después de validar los hijos | Es un paquete de BAER/Porlamar e IAIM/Maiquetía; excluirlo del conteo evita doble conteo, pero no afirma que sus fuentes sean falsas. No usar `duplicate_record`: no es equivalente a un solo hijo. |
| Hijo Porlamar | `included` / `registry_criteria_met` con lenguaje de alegación reportada y límites explícitos | La alteración de pantallas de Santiago Mariño y el seguimiento judicial de Porlamar están individualizados por fuentes contemporáneas. |
| Hijo Maiquetía | `pending_verification` / `insufficient_evidence` | El reclamo específico de ObservatorioFN y la cobertura derivada son contrarrestados por dos publicaciones oficiales de IAIM; no hay registros técnicos ni autenticación de la imagen. |

No se generan IDs de hijos en este documento. Un cambio autorizado puede
asignarlos y debe conservar el ID del padre, sus seis eventos, sus dos enlaces
de víctima y las 11 filas de fuente como historial. Si se copian fuentes a los
hijos, sus `supported_claims` deben ser hijo-específicos y las copias no son
corroboración independiente.

## Grafo leído y límites globales

La fila actual está `included` / `registry_criteria_met`, con fecha primaria
2021-07-06, fecha pública 2021-07-07 y fecha de declaración oficial
2021-07-08. Sus víctimas directas son:

- `nC0ZFy2iCxUKEgsDJJPfF` — BAER / Aeropuerto Internacional Santiago Mariño de Porlamar (`baer.gob.ve`).
- `audit-row91-victim-iaim` — IAIM / Aeropuerto Internacional Simón Bolívar de Maiquetía (`aeropuerto-maiquetia.com.ve`).

La cronología conserva: reporte conjunto del 6 de julio; reivindicación
atribuida a TeamHDP el 6 de julio; publicación de ObservatorioFN el 7 de
julio; negación/operatividad de IAIM el 8 de julio; detenciones y orden de
captura reportadas para Porlamar el 8 de julio; y liberaciones reportadas el 11
de diciembre. No son seis incidentes.

La clasificación global es `information_content_security /
unauthorised_modification_of_information` (media); el vector es `unknown`
(baja). El impacto sólo registra exhibición temporal alegada de mensajes en
pantallas e integridad/sistemas potencialmente afectados: no hay cambios de
itinerarios, interrupción de vuelos, duración medida, pérdida financiera,
acceso interno, datos, credenciales o exfiltración. La severidad global es baja
con confianza media. TeamHDP sólo es `claimed_actor`, con confianza baja; no
hay atribución técnica ni vínculo demostrado con las personas detenidas.

## Hijos propuestos

### Hijo A — BAER / Porlamar

| Campo | Propuesta |
|---|---|
| Título | **Se reportó una alteración de contenido en las pantallas de vuelos del aeropuerto Santiago Mariño de Porlamar (6 de julio de 2021)** |
| Descripción | El 6 de julio de 2021 se reportó que pantallas de información de vuelos del Aeropuerto Internacional Santiago Mariño de Porlamar, operado por BAER, mostraron mensajes políticos. Últimas Noticias y El Carabobeño reportaron, con base en fuentes judiciales, la detención de Humberto Félix Aviso Salazar y una orden contra Gerardo José Gil Dam por la presunta intervención de esas pantallas; Efecto Cocuyo informó después la liberación de tres acusados, con condiciones distintas. La evidencia sostiene un incidente reportado de contenido, no método, autoría técnica, culpabilidad, duración, afectación de vuelos, acceso a datos ni impacto operativo. |
| Fecha / `datekind` | `2021-07-06`; **reported occurrence / allegation**, no inicio técnico probado. `probable_start_date` desconocida; conservar `publicly_reported_at=2021-07-07`. No asignar a Porlamar la reivindicación específica de TeamHDP que habla de Maiquetía. |
| Víctima | `nC0ZFy2iCxUKEgsDJJPfF` — BAER / Santiago Mariño de Porlamar. |
| Fuentes | `bs_iZgqsmuQ1TpQRCp2rj`, `audit-row91-ultimasnoticias-20210708`, `audit-row91-radiofe-denial-20210708`, `8__fSmXZbAM7DCVwP2PTo`, `xkJUkJ4KqBmGAQodylvnZ`, `audit-row91-efectococuyo-release-20211211`. Las menciones a Maiquetía en las fuentes mixtas son contexto, no evidencia transferida. |
| Estado | **Propuesto: `included` / `registry_criteria_met`**, como alegación reportada y acotada al objetivo Porlamar. |
| Desconocido o no demostrado | Vector, credenciales, ruta de acceso, vulnerabilidad, logs, autoría, relación TeamHDP-detenidos, autenticidad/procedencia independiente de la imagen, duración, cambios de vuelos, disponibilidad, datos, confidencialidad, exfiltración, pérdida financiera, resolución judicial y recuperación operacional. |

### Hijo B — IAIM / Maiquetía

| Campo | Propuesta |
|---|---|
| Título | **Se alegó una alteración de una pantalla de vuelos en Maiquetía; IAIM lo negó (6–7 de julio de 2021)** |
| Descripción | El 7 de julio de 2021, ObservatorioFN afirmó que una pantalla de información de vuelos del Aeropuerto Internacional Simón Bolívar de Maiquetía mostraba «Maduro-Dictador» y «DEA», y dijo haberlo verificado con personal de seguridad. La Nación, El Tiempo y otros reportes reprodujeron la alegación. IAIM publicó el 8 de julio dos tarjetas oficiales: negó que sus pantallas hubieran sido hackeadas, dijo que la imagen viral no pertenecía a su sistema y mostró pantallas SINIV operativas la noche del 7 de julio. La contradicción queda abierta; no se presenta la alegación como hecho técnico confirmado. |
| Fecha / `datekind` | **Reported claim / disclosure**, visible el `2021-07-07`; varias notas atribuyen una ocurrencia alegada al 6 de julio, pero la fecha del evento no está autenticada. `probable_start_date` desconocida; `2021-07-08` es fecha de negación oficial, no nueva intrusión. |
| Víctima | `audit-row91-victim-iaim` — IAIM / Aeropuerto Internacional Simón Bolívar de Maiquetía. |
| Fuentes | `bs_iZgqsmuQ1TpQRCp2rj`, `audit-row91-x-ovfn-1412879092102230016`, `audit-row91-x-iaim-denial-1412983624652238848`, `audit-row91-x-iaim-operational-1412984181215334402`, `audit-row91-x-teamhdp-1412448770860724229`, `audit-row91-radiofe-denial-20210708`, `8MT12tzLXaZZZzwVrntGc`, `8__fSmXZbAM7DCVwP2PTo`. `audit-row91-ultimasnoticias-20210708` se conserva en el padre y sólo dice que Maiquetía fue un evento similar alegado; no se usa como confirmación de este hijo. |
| Estado | **Propuesto: `pending_verification` / `insufficient_evidence`**. La alegación es específica y de alcance potencialmente cibernético, pero la negación oficial y la falta de autenticación impiden una inclusión afirmativa. |
| Desconocido o no demostrado | Si la imagen corresponde a Maiquetía, ocurrencia y duración reales, vector, acceso, logs, identidad del operador, continuidad operacional, impacto en vuelos, cambios de itinerario, datos, credenciales, exfiltración, pérdida financiera y resolución de la contradicción. TeamHDP queda sólo como reclamante de baja confianza, no como autor. |

## Asignación fuente por fuente: afirmación y límite

La siguiente tabla cubre las 11 filas del grafo. Las filas mixtas pueden
reutilizarse como copias hijo-específicas durante una migración; nunca deben
contarse como dos fuentes independientes. La ausencia de una asignación a un
hijo no elimina la fila: permanece en el padre preservado.

| Fuente | Afirmación acotada | Límite que debe sobrevivir | Hijo |
|---|---|---|---|
| `bs_iZgqsmuQ1TpQRCp2rj` — El Diario | Reporta alteraciones en ambos aeropuertos, detención/orden de Porlamar, la publicación de ObservatorioFN y la reivindicación atribuida a TeamHDP; su conclusión es corroboración periodística. | Agrega mensajes, imagen, reclamos y fuente judicial; no aporta logs ni procedencia autenticada de la imagen y registra la disputa de IAIM. | A y B, con `supported_claims` separados; no corroboración independiente. |
| `audit-row91-ultimasnoticias-20210708` — Últimas Noticias | Fuentes judiciales anónimas habrían vinculado a Aviso Salazar y Gil Dam con la alteración de Porlamar; Maiquetía aparece sólo como caso similar alegado. | No es expediente ni análisis forense; detención/orden no prueban culpabilidad, autoría TeamHDP ni evento técnico. | A; en B sólo historial del padre, no confirmación. |
| `audit-row91-x-ovfn-1412879092102230016` — ObservatorioFN | Post del 7 de julio afirma que una pantalla de Maiquetía mostró los mensajes y que organismos de seguridad lo verificaron. | No identifica personal, autentica ubicación de la imagen ni publica logs; IAIM lo contradice. | B. |
| `audit-row91-x-iaim-denial-1412983624652238848` — IAIM | Negación oficial de hackeo; IAIM dice que la imagen no corresponde a su sistema y muestra material marcado como falso y pantallas SINIV. | Es evidencia fuerte de la posición de IAIM, no prueba por sí sola que ninguna pantalla pudiera alterarse antes. | B, como contradicción primaria. |
| `audit-row91-x-iaim-operational-1412984181215334402` — IAIM | IAIM declara las pantallas plenamente operativas y adjunta cuatro fotos SINIV. | Las fotos sólo fijan el estado aproximado de 23:13–23:25 del 7 de julio, no operación continua ni ausencia de un evento anterior. | B, como contexto/contradicción primaria. |
| `audit-row91-x-teamhdp-1412448770860724229` — TeamHDP | Las notas contemporáneas preservan que `@ThePinguinHDP` reclamó el contenido mostrado. | La tarjeta y el adjunto originales no están disponibles; sólo prueba circulación del reclamo, no causalidad ni atribución técnica. | B, únicamente relación `claimed_actor` de baja confianza. |
| `audit-row91-radiofe-denial-20210708` — Radio Fe y Alegría | Documenta el conflicto ObservatorioFN/IAIM y menciona la detención de Porlamar como evento similar separado. | No resuelve técnicamente la contradicción. | A y B, con proposiciones distintas. |
| `8MT12tzLXaZZZzwVrntGc` — La Nación | Reporta la alegación de Maiquetía, reproduce el URL/texto de TeamHDP y el post de ObservatorioFN, e incorpora un mensaje interno no producido sobre sabotaje por Internet. | Depende de testigos/redes; no autentica lugar, acceso, operador ni impacto; IAIM negó después. | B; el mensaje interno sigue sin probarse. |
| `8__fSmXZbAM7DCVwP2PTo` — El Tiempo / El Nacional-GDA | Repite que Maiquetía habría mostrado el mensaje durante minutos y menciona un caso similar en Porlamar. | Es cobertura sindicada de la misma cadena; no expone post original, forense ni impacto y omite la negación de IAIM. | B como corroboración de publicación; A sólo contexto no independiente. |
| `xkJUkJ4KqBmGAQodylvnZ` — El Carabobeño | Individualiza Porlamar: detención de Aviso Salazar y orden contra Gil Dam por la presunta intervención de pantallas. | Reporte judicial secundario; no prueba que el detenido causara la alteración, y posteriores liberaciones deben conservarse. | A. |
| `audit-row91-efectococuyo-release-20211211` — Efecto Cocuyo | Reporta la liberación de Aviño, Boada y Graterol; libertad plena para dos y presentación para Aviño. | No reproduce sentencia ni evidencia técnica; liberación y condiciones no equivalen por sí solas a absolución ni culpabilidad. | A. |

## Histórico de navegador/X: carry-forward explícito

Los resultados de navegador son **históricos**, no una nueva comprobación en
esta resolución. El informe de auditoría de Batch 89 registra que el 1 de
septiembre de 2026 se renderizaron las páginas, el PDF y las imágenes
sustantivas, y que los identificadores X se comprobaron mediante el embed
oficial. No se infiere contenido desde HTTP, snippets ni resultados de búsqueda.

Tarjetas exactas visibles históricamente: ObservatorioFN
`1412879092102230016`, Luis Borjas `1412935629156065280`, e IAIM
`1412983624652238848` y `1412984181215334402`. Tarjetas que devolvieron
`Not found`: TeamHDP `1412448770860724229`, `1412455228956368903`,
`1412586180173045761`, `1412786368254820356`, `1412973259679731713` y
`1412982714232451076`. La lista histórica de tarjetas relacionadas no convierte
las seis ausentes en evidencia; la única tarjeta relevante para el actor es un
reclamo preservado por terceros.

## Recomendación de implementación, sin ejecutar

1. Crear dos hijos con los campos y asignaciones anteriores: BAER/Porlamar e
   IAIM/Maiquetía. No crear un hijo por artículo, fecha de publicación,
   detención, liberación o post.
2. Mantener el padre y su grafo original como artefacto de procedencia; después
   de validar ambos hijos, excluirlo con razón `aggregate` para retirarlo del
   conteo público. No borrar, fusionar ni marcarlo como duplicado exacto.
3. No transferir la negación, las fotos operativas ni la acusación judicial
   entre víctimas. No vincular TeamHDP al hijo Porlamar; en Maiquetía conservar
   sólo la relación de reclamante de baja confianza.
4. Mantener desconocidos el vector, método, logs, autenticidad de imagen,
   impacto de vuelos, datos, credenciales, exfiltración, duración, pérdida
   financiera y autoría técnica. La liberación de acusados no es una resolución
   técnica ni judicial completa.

Hasta una autorización explícita y una migración con precondiciones, la base
local permanece sin cambios y el padre sigue siendo la única fila almacenada.
