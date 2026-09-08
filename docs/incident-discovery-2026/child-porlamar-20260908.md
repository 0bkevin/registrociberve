# BAER / Santiago Mariño de Porlamar — hijo del 6 de julio de 2021

## Decisión propuesta para Root

Esta revisión cubre únicamente el hijo propuesto
`porlamar-flight-screen-claim-2021-07-06` del registro agregado
`kntYvGJCHQ9uzqYrbLQaB`. El objetivo es Bolivariana de Aeropuertos (BAER) /
Aeropuerto Internacional Santiago Mariño de Porlamar, víctima
`nC0ZFy2iCxUKEgsDJJPfF`.

**Propuesta: `included / registry_criteria_met`, como alteración reportada y
calificada de contenido en pantallas de vuelos.** Los reportes históricos
individualizan Porlamar y documentan seguimiento judicial, pero no confirman
acceso técnico, método, autoría, culpabilidad, duración ni impacto operativo.
La reivindicación de TeamHDP conservada en el padre se refiere a Maiquetía y
no se atribuye a este hijo.

Leí `AGENTS.md`,
`docs/incident-discovery-2026/resolve-airports-20260908.md` y los resultados
históricos de la auditoría de Batch 89 en
`docs/incident-audit-report.md` y `docs/incident-audit-sql/batch-089.sql`.
Este paquete reutiliza únicamente esas inspecciones históricas del 1 de
septiembre de 2026. No hace investigación web fresca, investigación pagada,
descargas nuevas ni DML.

## Campos propuestos

| Campo | Valor y límite |
|---|---|
| `id` | `porlamar-flight-screen-claim-2021-07-06` |
| `parent_id` | `kntYvGJCHQ9uzqYrbLQaB` (agregado Porlamar/Maiquetía) |
| `victim_id` | `nC0ZFy2iCxUKEgsDJJPfF` — BAER / Aeropuerto Internacional Santiago Mariño de Porlamar (`baer.gob.ve`) |
| `status` | `included` |
| `reason` | `registry_criteria_met`: reporte contemporáneo y específico de alteración de contenido en pantallas de vuelos de Porlamar, con seguimiento judicial; se mantiene lenguaje de alegación y presunción de inocencia |
| `date` | `2021-07-06`, como fecha reportada de la supuesta alteración; no es una hora de inicio técnicamente medida |
| `report_date` | `2021-07-08`, primer día de las fuentes target-specific de Porlamar utilizadas en este hijo |
| `official_date` | `null`; no hay declaración oficial de BAER aportada para este hijo |
| `date_confidence` | `medium`: varios reportes contemporáneos convergen en el 6 de julio, pero no hay telemetría ni imagen autenticada |
| `category` / `subcategory` | `information_content_security` / `unauthorised_modification_of_information` |
| `class_source_id` | `bs_iZgqsmuQ1TpQRCp2rj` — síntesis contemporánea de El Diario, usada para la clasificación calificada |
| `impact_es` | Exhibición temporal reportada de mensajes políticos en pantallas de vuelos; no se confirman duración, cambios o afectación de vuelos, indisponibilidad, datos, credenciales, acceso a sistemas, exfiltración, personas ni pérdidas |
| `official` | `false` |

El `report_date` deliberadamente no es el 7 de julio del padre: el post de
ObservatorioFN de ese día identifica únicamente Maiquetía y no se copia a este
hijo. La primera fuente target-specific que se conserva para Porlamar está
visible el 8 de julio.

## Alcance atómico y evidencia permitida

El hijo representa solo el reporte de una alteración en las pantallas del
Santiago Mariño de Porlamar el 6 de julio de 2021. El Diario reportó la
alteración en ambos aeropuertos y enlazó el seguimiento de Últimas Noticias;
la página 16 de Últimas Noticias y El Carabobeño describieron, según fuentes
judiciales, la detención de Humberto Félix Aviso Salazar y una orden contra
Gerardo José Gil Dam por presunta participación en el caso de Porlamar.

Efecto Cocuyo publicó el 11 de diciembre de 2021 un seguimiento sobre la
liberación de tres acusados, con condiciones diferentes. Esa publicación
corrige una narrativa centrada solo en detenciones, pero no aporta sentencia
ni prueba técnica. Las diferencias de nombres y condiciones se conservan como
reportadas; no se convierten en una determinación de culpabilidad o inocencia.

Radio Fe y Alegría y El Tiempo únicamente mencionan Porlamar dentro de una
cobertura cuyo foco principal es la alegación y negación de Maiquetía. Se
conservan como contexto de la publicación, no como corroboración técnica
independiente. No se incorporan el post de ObservatorioFN, las tarjetas de
IAIM ni la tarjeta no disponible de TeamHDP: todas pertenecen al corte de
Maiquetía del padre.

El reporte permite registrar una alteración de contenido visible como
alegación de integridad. No permite afirmar que se alterara el sistema de
control de vuelos, que se cambiaran itinerarios, que hubiera caída o
interrupción de vuelos, que alguien accediera a datos o credenciales, ni que
las personas mencionadas en reportes judiciales fueran responsables.

## Clasificación e impacto

La clasificación propuesta conserva la del padre, pero aplicada solo a la
alegación de Porlamar: `information_content_security /
unauthorised_modification_of_information`, con confianza media en el nivel de
reporte. La evidencia no identifica vector: las alusiones generales a una
acción remota o a Internet en la cobertura de Maiquetía no se transfieren a
BAER/Porlamar. Método, credenciales, vulnerabilidad, logs, operador y relación
con TeamHDP permanecen desconocidos.

El posible impacto se acota a la integridad del contenido mostrado en las
pantallas. No hay evidencia de cambios de itinerarios, afectación de vuelos,
interrupción del servicio aeroportuario, duración medida, acceso interno,
datos, credenciales, exfiltración, personas o pérdida financiera. La detención,
orden y posterior liberación son hechos de seguimiento judicial/reportado y no
una medición de impacto cibernético.

## Fuentes históricas asignadas

Los seis registros siguientes son las únicas fuentes asignadas a este hijo.
Sus páginas, PDF, imágenes y metadatos fueron revisados en la auditoría
histórica del 1 de septiembre de 2026; no se presenta una visita nueva ni se
trata un estado HTTP como verificación. Repeticiones de la misma cadena
periodística no cuentan como corroboración técnica independiente.

### `bs_iZgqsmuQ1TpQRCp2rj` — El Diario (principal)

- URL: <https://eldiario.com/2021/07/08/pantallas-electronicas-aeropuertos-porlamar-y-maiquetia/>.
- La página visible del 8 de julio de 2021 reporta alteraciones en Porlamar y
  Maiquetía el 6 de julio, y recoge la detención y orden reportadas por la
  cobertura judicial.
- Es la síntesis contemporánea más amplia y el `class_source_id` propuesto
  para la clasificación de contenido. La imagen editorial y la captura de
  texto fueron inspeccionadas, pero no aportan metadatos de procedencia ni
  telemetría.
- **Límite:** agrega el reporte de Observatorio, mensajes reenviados,
  reivindicación y fuente judicial; su conclusión `Es verdadero` es una
  corroboración a nivel periodístico, no validación técnica. No prueba
  acceso, método, actor, culpabilidad, duración, vuelos, datos o interrupción.

**Propósito en el hijo:** `primary` para la alegación pública y el ancla de
clasificación; no es una declaración de primera parte de BAER.

### `audit-row91-ultimasnoticias-20210708` — Últimas Noticias, página 16

- URL: <https://ultimasnoticias.com.ve/wp-content/uploads/2021/07/UN08072021.pdf>.
- El PDF impreso del jueves 8 de julio de 2021, página 16, atribuye a fuentes
  judiciales no identificadas la detención de Aviso Salazar por participación
  alegada en la alteración de Porlamar y una orden contra Gil Dam.
- **Límite:** no es expediente, sentencia ni análisis forense. Detención y
  acusación no prueban culpabilidad, autoría TeamHDP, método, acceso, duración,
  afectación de vuelos, datos o interrupción. Maiquetía aparece solo como un
  caso similar alegado.

**Propósito en el hijo:** `corroborating`, específicamente para el seguimiento
judicial de Porlamar.

### `xkJUkJ4KqBmGAQodylvnZ` — El Carabobeño

- URL: <https://www.el-carabobeno.com/sebin-detuvo-a-hombre-por-hackear-pantallas-de-aeropuerto-en-nueva-esparta/>.
- La página visible del 8 de julio de 2021 individualiza el Santiago Mariño
  de Porlamar, la detención de Aviso Salazar y la orden contra Gil Dam.
- La imagen incluida es una imagen alegada de la pantalla, no un artefacto
  autenticado del sistema.
- **Límite:** es reporte secundario basado en fuentes judiciales y no prueba
  que el detenido causara la alteración, su culpabilidad, acceso, método,
  duración, vuelos, datos o interrupción. Efecto Cocuyo informa posteriormente
  la liberación de tres acusados.

**Propósito en el hijo:** `corroborating`, por la individualización target-specific
de Porlamar; no se considera evidencia técnica independiente.

### `audit-row91-efectococuyo-release-20211211` — Efecto Cocuyo

- URL: <https://efectococuyo.com/politica/liberan-margaritenos-acusados-hackear-pantallas-aeropuerto-porlamar/>.
- La página visible del 11 de diciembre de 2021 informa la liberación de
  Humberto Aviño, César Boada y Auremys Graterol; describe libertad plena para
  dos y régimen de presentación para Aviño.
- **Límite:** no reproduce sentencia ni evidencia técnica y no resuelve
  identidad del operador, ocurrencia, culpabilidad, método, duración, vuelos,
  datos o interrupción. Su imagen de reencuentro no es artefacto técnico.

**Propósito en el hijo:** `timeline`, como seguimiento que corrige la
narrativa de detención, no como un ataque nuevo ni confirmación técnica.

### `audit-row91-radiofe-denial-20210708` — Radio Fe y Alegría Noticias

- URL: <https://www.radiofeyalegrianoticias.com/en-el-aeropuerto-de-maiquetia-desmintieron-hackeo-de-las-pantallas/>.
- La página visible del 8 de julio de 2021 encuadra la disputa
  ObservatorioFN/IAIM y menciona la detención de Porlamar como un evento
  similar separado.
- **Límite:** la nota está centrada en Maiquetía; la mención de Porlamar no
  es observación directa ni fuente judicial adicional y no resuelve ninguna
  cuestión técnica. No prueba método, acceso, autoría, duración, vuelos, datos
  o interrupción.

**Propósito en el hijo:** `context`, sin trasladar la negación oficial de IAIM
ni la alegación de ObservatorioFN.

### `8__fSmXZbAM7DCVwP2PTo` — El Tiempo / El Nacional-Venezuela (GDA)

- URL: <https://www.eltiempo.com/mundo/venezuela/hackearon-pantallas-de-aeropuerto-con-mensaje-contra-nicolas-maduro-601910>.
- La página visible del 9 de julio de 2021, acreditada en el cuerpo a El
  Nacional-Venezuela/GDA, repite que Maiquetía habría mostrado el mensaje y
  menciona una situación similar reportada en Porlamar.
- **Límite:** es cobertura sindicada de la misma cadena Observatorio/El
  Nacional, omite la negación posterior de IAIM y no aporta observación
  independiente, fuente judicial, imagen autenticada, logs, método, acceso,
  autoría, duración, vuelos, datos o interrupción.

**Propósito en el hijo:** `context`, no corroboración independiente de la
alteración de Porlamar. Su publicación del 9 de julio tampoco adelanta el
`report_date` del hijo.

## Duplicados, víctimas y guardas de adjudicación

La resolución de atomicidad identifica a BAER/Porlamar e IAIM/Maiquetía como
operadores y víctimas distintas. Este hijo reutiliza únicamente la víctima
canónica `nC0ZFy2iCxUKEgsDJJPfF`; no crea una víctima, una campaña ni un hijo
por artículo, arresto o liberación. El padre sigue siendo el artefacto de
procedencia y su exclusión/estado agregado requiere la validación de Root.

No debe copiarse a Porlamar la tarjeta de ObservatorioFN del 7 de julio, las
dos tarjetas de negación/operatividad de IAIM, la imagen disputada de
Maiquetía, ni la reivindicación de TeamHDP. TeamHDP permanece fuera de la
atribución de este hijo; no hay actor técnico identificado.

La alteración sigue siendo una alegación reportada. Mantener desconocidos el
vector, método, credenciales, logs, autenticidad y ubicación de la imagen,
duración, cambios de vuelos, interrupción, datos, exfiltración, pérdidas,
culpabilidad y recuperación operacional. Este paquete no inserta, actualiza,
elimina, fusiona ni reasigna registros o fuentes.
