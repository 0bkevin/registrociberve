# Propuesta de hijo — `palpitar-instagram-claim-2022-12-25`

## Alcance y disposición

Esta revisión cubre únicamente la alegación sobre
`@palpitartrujillanoficial` del **25 de diciembre de 2022** en el registro
padre `zyDNUoQJEOExpIjuG2rSY` (fila de auditoría 105). El comunicado oficial
de Palpitar que documenta el evento fue publicado el **26 de diciembre**. Es
una propuesta documental para un solo evento; no crea el hijo ni modifica el
registro, las fuentes o la base de datos.

**Disposición propuesta: `pending_verification / insufficient_evidence`.** La
entrevista de Espacio Público, el informe de IPYS y el comunicado de primera
parte documentan una alegación concreta: Palpitar reportó que
`@palpitartrujillanoficial` fue hackeada y dejó de aparecer en las búsquedas el
25 de diciembre. No demuestran un inicio de sesión no autorizado, método de
acceso, credenciales comprometidas, telemetría de Meta, artefacto forense,
datos afectados ni actor. La alegación es suficientemente específica para
quedar pendiente, pero `included` presentaría como confirmado un compromiso
técnico que estas fuentes no prueban.

No se hizo DML, importación, división, reasignación, fusión, eliminación ni
escritura de producción. La inspección histórica de X se reutiliza únicamente
como auditoría realizada el **2026-09-01 UTC**; no se afirma una comprobación de
navegador nueva el 2026-09-08, ni se usa un HTTP status o un fragmento de
búsqueda como prueba.

## Campos exactos propuestos

| Campo | Valor |
|---|---|
| `id` | `palpitar-instagram-claim-2022-12-25` |
| `parent_id` | `zyDNUoQJEOExpIjuG2rSY` |
| `victim_id` | `fM1ULVP7vZ8I04b-OUZ6C` — Palpitar Trujillano |
| `status` | `pending_verification` |
| `reason` | `insufficient_evidence` |
| `date` | `2022-12-25` — fecha reportada del episodio, no inicio técnico demostrado |
| `report_date` | `2022-12-26` — publicación del comunicado que reporta el episodio del día anterior |
| `official_date` | `2022-12-26` — comunicado oficial de primera parte |
| `date_confidence` | `medium` |
| `Cuenta afectada` | `@palpitartrujillanoficial` |
| `Vector` | `unknown` |
| `Actor` | Desconocido; no se infiere un actor común |
| `official` | `true` — existe comunicado oficial de la víctima; no significa confirmación técnica |

**Título en español**

> Palpitar Trujillano reportó hackeo y eliminación de `@palpitartrujillanoficial` el 25 de diciembre de 2022; alcance técnico no confirmado

**Título en inglés**

> Palpitar Trujillano reported the hacking and removal of `@palpitartrujillanoficial` on 25 December 2022; technical scope unconfirmed

**Descripción en español**

> Palpitar Trujillano reportó que la cuenta de Instagram `@palpitartrujillanoficial` fue hackeada y dejó de aparecer en las búsquedas el 25 de diciembre de 2022; el comunicado oficial que documenta el hecho fue publicado el 26 de diciembre. Espacio Público e IPYS documentan la secuencia reportada. Estas fuentes sostienen la denuncia y la pérdida del canal, pero no establecen acceso no autorizado, método, credenciales comprometidas, telemetría de Meta, actor, datos afectados, acceso a sistemas internos ni duración. La suspensión de la cuenta principal del 10 de diciembre, las alegaciones separadas de los días 15 y 20 y el posible bloqueo DNS de Noticia y Punto son contexto separado, no hechos de este hijo.

**Descripción en inglés**

> Palpitar Trujillano reported that the Instagram account `@palpitartrujillanoficial` was hacked and no longer appeared in searches on 25 December 2022; the official communiqué documenting the event was published on 26 December. Espacio Público and IPYS document the reported sequence. These sources support the allegation and reported channel loss, but do not establish unauthorized access, a method, compromised credentials, Meta telemetry, an actor, affected data, internal-system access or duration. The 10 December suspension of the main account, the separate allegations on 15 and 20 December, and the possible Noticia y Punto DNS blocking are separate context, not events in this child.

**Razón en español**

> `insufficient_evidence`: se conserva como una alegación específica de actividad no autorizada contra `@palpitartrujillanoficial` el 25 de diciembre de 2022, reportada por Palpitar Trujillano, Espacio Público e IPYS y formalizada en el comunicado de primera parte del 26 de diciembre. Las fuentes documentan que la cuenta fue reportada como hackeada y retirada de las búsquedas, pero no demuestran inicio de sesión no autorizado, método, credenciales comprometidas, telemetría de Meta, evidencia forense, datos afectados ni actor. La evidencia es insuficiente para incluirla como compromiso técnicamente confirmado, pero excluirla por completo descartaría una alegación concreta de pérdida de cuenta.

**Razón en inglés**

> `insufficient_evidence`: retained as a specific allegation of unauthorized activity against `@palpitartrujillanoficial` on 25 December 2022, reported by Palpitar Trujillano, Espacio Público and IPYS and formalized in the 26 December first-party communiqué. The sources document that the account was reported hacked and removed from search, but do not establish an unauthorized login, method, compromised credentials, Meta telemetry, forensic evidence, affected data or an actor. The evidence is insufficient to include it as a technically confirmed compromise, but excluding it entirely would discard a concrete account-loss allegation.

## Alcance atómico y contexto expresamente separado

El hijo representa únicamente el reporte de pérdida de la última cuenta creada
por el medio, `@palpitartrujillanoficial`, con fecha de evento reportada del 25
de diciembre. El comunicado del 26 de diciembre es evidencia de divulgación del
mismo episodio, no un cuarto incidente.

Los siguientes hechos se conservan solo como contexto etiquetado del registro
padre y no se asignan como eventos, impacto, vector o corroboración de este
hijo:

- **10 de diciembre:** suspensión de la cuenta principal de Palpitar por Meta
  tras denuncias de terceros. Es aplicación de política de plataforma, no
  prueba de compromiso de credenciales.
- **15 y 20 de diciembre:** alegaciones sobre `@palpitartrujillano1` y
  `@PalpitarTrujillanoOficial`. Son hijos atómicos separados, no hechos de P3.
  La secuencia no demuestra el mismo intruso, técnica, credencial, operación o
  campaña.
- **22–23 de diciembre / Noticia y Punto:** posible bloqueo DNS de
  `noticiaypunto.com` en redes de ISP, con advertencia de falsos positivos de
  OONI. Es otra víctima y otro hilo de alcance; no es un vector, impacto ni
  confirmación de Palpitar.
- **Queja ante CICPC:** contexto de proceso reportado, no evidencia técnica
  asignada a este hijo.

No se asigna actor. La descripción del comunicado sobre un “cuarto” evento o
la sucesión de cuentas es lenguaje y contexto de la víctima, no atribución de
un actor común ni prueba de una campaña.

## Clasificación, vector e impacto

### Clasificación

Clasificación primaria propuesta: `ENISA_RSIT 1003 / intrusions /
unprivileged_account_compromise`, confianza media, como etiqueta intrínseca de
la alegación reportada y no como constatación técnica. La categoría describe
el tipo de alegación sobre pérdida de una cuenta; la palabra “hackeada” en el
comunicado no demuestra por sí sola acceso no autorizado.

No se asigna la clasificación secundaria
`availability / dns_blocking_or_selective_website_blocking`: pertenece al hilo
separado de Noticia y Punto y no es una clasificación de este hijo.

### Vector

Vector primario: `unknown`. No hay evidencia pública del protocolo,
explotación, malware, phishing, credencial, proveedor, volumen de tráfico o
método de acceso. No se debe inferir `web` porque la cuenta sea de Instagram;
el vector `web` del padre describe exclusivamente el posible bloqueo DNS de la
otra víctima.

### Impacto

El único impacto atribuible a P3 como alegación es la pérdida y retirada de las
búsquedas de un canal social de Palpitar Trujillano:

- disponibilidad del canal afectada según el comunicado, sin medición técnica
  ni duración verificadas;
- confidencialidad, integridad, datos, credenciales, personas, finanzas,
  sistemas internos y causa desconocidos o no establecidos;
- no se afirma exfiltración, modificación de contenido, toma de sistemas,
  acceso administrativo, duración determinada ni recuperación;
- la existencia de un comunicado oficial acredita el carácter formal del
  reporte de la víctima, no el compromiso técnico.

La severidad agregada del padre no se reutiliza como prueba de compromiso. Si
el esquema exige una severidad futura, debe calcularse a nivel del hijo y
limitarse al efecto reportado sobre la disponibilidad de esta cuenta, con
confianza provisional.

## Fuentes asignadas y afirmaciones permitidas

Solo se asignan las tres fuentes solicitadas. Las fuentes agregadas no cuentan
como tres confirmaciones técnicas independientes: Espacio Público e IPYS
recogen o reportan la secuencia, y el comunicado es la declaración de primera
parte específica de P3.

### `_pVmJzgTqSFFuQFkgtxvv` — entrevista de Espacio Público

- URL canónica:
  <https://espaciopublico.ong/hackean-cuenta-en-instagram-del-medio-palpitar-trujillano/>
- Publicador: Espacio Público; `media_report`; propósito `primary`; confianza
  alta; publicado el `2023-01-02`.
- **Afirmación permitida para P3:** la entrevista informa que la última cuenta
  de Instagram creada por Palpitar fue reportada como hackeada y retirada de
  las búsquedas el 25 de diciembre, dentro de la secuencia de pérdidas de
  cuentas alternativas.
- **Límites:** es un relato de la víctima recogido por una fuente
  periodística. No aporta logs de Meta, inicio de sesión, método, credenciales,
  artefacto forense, actor, datos accedidos o causa común. Solo se usa el
  segmento del 25 de diciembre; los eventos del 10, 15 y 20 de diciembre y el
  hilo de Noticia y Punto no se asignan a este hijo.
- **Auditoría:** la entrevista fue reabierta el `2026-09-08` únicamente para
  confirmar la atomicidad y la identificación de la cuenta; esto no constituye
  una nueva auditoría de las ocho fuentes.

### `yBtkswIQ__YONf8FByYS0` — alerta de IPYS Venezuela (solo sección Palpitar)

- URL canónica:
  <https://ipysvenezuela.org/alerta/alerta-ipysve-plataformas-digitales-de-dos-medios-se-vieron-vulnerados-en-diciembre/>
- Publicador: IPYS Venezuela; `media_report`; propósito `primary`; confianza
  alta; publicado el `2022-12-29`.
- **Afirmación permitida para P3:** el apartado de Palpitar reporta la
  alegación del 25 de diciembre contra `@palpitartrujillanoficial`, identificada
  como la última cuenta creada por el medio y parte de la secuencia de cuentas
  reportadas como eliminadas o hackeadas.
- **Límites:** IPYS transmite la alegación institucional y no es Meta, el
  proveedor de la cuenta ni una fuente de telemetría. No prueba acceso,
  método, credenciales, actor, datos o causa común. Solo se usa el segmento de
  Palpitar; su sección sobre Noticia y Punto y posible bloqueo DNS queda fuera
  de este hijo.
- **Veredicto:** soporte institucional de la alegación y de la identidad de la
  cuenta, no confirmación técnica independiente.

### `audit-row105-palpitar-x-1607472675877707779` — comunicado oficial de Palpitar

- URL canónica: <https://x.com/PalpitarT/status/1607472675877707779>
- Publicador: Palpitar Trujillano (`@PalpitarT`); `social_media`;
  `official_statement`; propósito `primary`; confianza alta.
- **Fecha de publicación:** post visible el `2022-12-26` a las 4:25 PM en
  Valera (`2022-12-26T20:25:25Z`); el comunicado describe el evento del
  `2022-12-25`.
- **Afirmación permitida para P3:** el comunicado dice que
  `@palpitartrujillanoficial` fue hackeada y retirada de las búsquedas el 25 de
  diciembre, la describe como el cuarto evento en veinte días y señala que
  otros canales de publicación permanecían activos.
- **Límites:** demuestra lo que Palpitar reportó, no acceso técnico,
  credenciales comprometidas, confirmación de Meta, autoría común, compromiso
  interno o exfiltración. Un comunicado formal de la víctima sigue siendo una
  alegación en ausencia de registros de plataforma o evidencia forense.
- **Inspección histórica:** estado exacto, cuenta, texto, hora y comunicado
  adjunto fueron renderizados/leídos en Chromium el `2026-09-01`; no se afirma
  disponibilidad actual ni se usa un status HTTP o un fragmento de búsqueda
  como prueba.
- **Veredicto:** fuente de primera parte decisiva para la existencia de una
  alegación específica y su fecha de divulgación; evidencia técnica
  insuficiente para `included`, compatible con `pending_verification`.

## Verificación pendiente y guardas

Faltan para elevar el hijo a un estado técnicamente incluido: confirmación
recuperable de Meta, registros de recuperación o alertas de inicio de sesión,
método o credencial afectada, artefacto forense, medición de disponibilidad,
duración, archivo de la denuncia ante CICPC, actor y cualquier evidencia de
datos o sistemas internos afectados. La ausencia de estos elementos no refuta
el relato; mantiene el estado `pending_verification / insufficient_evidence`.

Una eventual migración autorizada debe crear exactamente este hijo para el
episodio del 25 de diciembre, conservar la procedencia original y no generar
una campaña o un actor común. No debe mapear la suspensión de Meta, las otras
cuentas, el hilo ISP de Noticia y Punto ni sus clasificaciones/vectores como
evidencia, impacto o corroboración. Este documento no ejecuta inserciones,
cambios de estado, reasignaciones, fusiones, eliminaciones, importaciones ni
despliegues.
