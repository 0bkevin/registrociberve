# Propuesta de hijo — `palpitar-instagram-claim-2022-12-20`

## Alcance y disposición

Esta es la revisión acotada de un solo hijo propuesto del registro padre
`zyDNUoQJEOExpIjuG2rSY` (fila de auditoría 105). El hijo representa únicamente
la alegación sobre `@PalpitarTrujillanoOficial` del **20 de diciembre de 2022**.
No es una nueva auditoría ni se creó un registro en la base de datos.

**Disposición propuesta: `pending_verification / insufficient_evidence`.** La
fuente de primera parte y los dos informes preservados documentan que Palpitar
caracterizó el hecho como un ataque contra su canal de Instagram y como el
tercer ataque en diez días. No demuestran un inicio de sesión no autorizado,
el método de acceso, credenciales comprometidas, telemetría de Meta, acceso a
datos ni un responsable. La alegación es suficientemente concreta para quedar
pendiente, pero `included` sobreestimaría la evidencia técnica.

No se hizo DML, importación, división, reasignación, fusión, eliminación ni
escritura de producción. La inspección de X se reutiliza únicamente como
auditoría histórica realizada el 2026-09-01 UTC; no se afirma una comprobación
de navegador nueva el 2026-09-08, ni se usa un HTTP status o un fragmento de
búsqueda como prueba.

## Campos exactos propuestos

**Clave del hijo:** `palpitar-instagram-claim-2022-12-20`
**Padre:** `zyDNUoQJEOExpIjuG2rSY`

**Título en español**

> Palpitar Trujillano reportó un presunto ataque contra `@PalpitarTrujillanoOficial` en Instagram (20 de diciembre de 2022)

**Descripción en español**

> El 20 de diciembre de 2022, Palpitar Trujillano reportó que su canal de Instagram `@PalpitarTrujillanoOficial` había sido temporalmente silenciado y caracterizó el hecho como el tercer ataque contra sus cuentas en diez días. Espacio Público e IPYS documentaron la denuncia y la secuencia de cuentas alternativas. Estas fuentes no establecen un inicio de sesión no autorizado, método de acceso, credenciales comprometidas, confirmación de Meta, acceso o exposición de datos, duración de la indisponibilidad ni identidad de un responsable.

**Estado:** `pending_verification`
**Razón:** `insufficient_evidence`
**Fecha del evento:** `2022-12-20`
**Fecha de reporte público:** `2022-12-20`
**Fecha de comunicado de primera parte:** `2022-12-20`, según la publicación y el comunicado adjunto auditados históricamente.
**Fecha primaria de cronología:** `2022-12-20`
**Inicio probable:** `NULL`; la fecha es el ancla del reporte, no un inicio técnico demostrado.
**Hora preservada:** 7:26 p. m. en Valera; `2022-12-20T23:26:32Z`.

La cuenta y la fecha son la unidad atómica. La referencia a “tercer ataque en
diez días” se conserva como caracterización de Palpitar, no como prueba de un
actor, técnica o campaña común.

## Clasificación, vector e impacto

- **Clasificación primaria:** `ENISA_RSIT 1003 / intrusions / unprivileged_account_compromise`, confianza `medium`, aplicada como etiqueta de una alegación reportada y no como hallazgo técnico confirmado.
- **Vector primario:** `unknown`. No hay protocolo, explotación, malware, phishing, credencial, telemetría ni otro mecanismo publicado.
- **Impacto reportado:** pérdida o silenciamiento temporal del canal/cuenta de Instagram `@PalpitarTrujillanoOficial` (`service_disrupted = true`, disponibilidad del canal reportada). La duración y el alcance no están medidos de forma independiente.
- **Impacto desconocido:** confidencialidad, integridad, datos, credenciales, sistemas internos, personas y pérdidas financieras; no se afirma exfiltración, modificación, acceso administrativo ni interrupción de otros canales.
- **Actor/atribución:** desconocido. “Tercer ataque” es lenguaje de la víctima, no atribución.
- **Severidad:** no se reutiliza una severidad agregada como prueba de compromiso; cualquier cálculo futuro debe limitarse al efecto reportado sobre este canal y mantener confianza provisional.

## Fuentes asignadas y límites de la afirmación

La asignación es por segmento de afirmación y preserva los identificadores y
URLs existentes. Las comprobaciones descritas son históricas y no se cuentan
como una verificación nueva.

### `_pVmJzgTqSFFuQFkgtxvv` — entrevista de Espacio Público

- URL: <https://espaciopublico.ong/hackean-cuenta-en-instagram-del-medio-palpitar-trujillano/>
- Fuente `media_report`, propósito `primary`, confianza `high`; publicada el 2023-01-02. La entrevista directa al director relata que la cuenta de reemplazo abierta después de la pérdida anterior fue reportada hackeada el 20 de diciembre.
- **Segmento asignado:** Palpitar reportó la pérdida/ataque de la cuenta sucesora correspondiente al 20 de diciembre y la secuencia de cuentas alternativas.
- **Límites:** entrevista de la víctima y cronología, no registros de Meta, prueba forense, método, credenciales, actor común, acceso a datos o confirmación de una toma de cuenta. La mención de la suspensión de Meta del 10 de diciembre y de los eventos del 15/25 de diciembre no se asigna a este hijo.

### `yBtkswIQ__YONf8FByYS0` — alerta de IPYS Venezuela

- URL: <https://ipysvenezuela.org/alerta/alerta-ipysve-plataformas-digitales-de-dos-medios-se-vieron-vulnerados-en-diciembre/>
- Fuente institucional `media_report`, propósito `primary`, confianza `high`; publicada el 2022-12-29. Su sección de Palpitar cubre la denuncia del 20 de diciembre; la alerta también contiene una sección separada sobre Noticia y Punto.
- **Segmento asignado:** la alerta de IPYS identifica `@PalpitarTrujillanoOficial` dentro de la secuencia y reporta la caracterización del 20 de diciembre como un ataque contra el canal de Instagram.
- **Límites:** IPYS transmite la alegación y no es Meta ni la víctima; no aporta login, método, telemetría, credenciales, actor, impacto de datos ni causa común. Se excluyen expresamente sus pasajes sobre la suspensión del 10 de diciembre, las cuentas del 15/25 de diciembre y el posible bloqueo DNS de Noticia y Punto. No es una corroboración técnica independiente.

### `audit-row105-palpitar-x-1605343924419182593` — publicación y comunicado de Palpitar

- URL: <https://x.com/PalpitarT/status/1605343924419182593>
- Fuente de primera parte `social_media`, propósito `primary`, confianza `medium`; publicación visible el 2022-12-20 a las 7:26 p. m. local (UTC `23:26:32Z`). El texto llama al hecho el tercer ataque en diez días y el comunicado adjunto dice que el canal de Instagram fue temporalmente silenciado.
- **Segmento asignado:** afirmación contemporánea de Palpitar sobre el ataque del 20 de diciembre contra su canal/cuenta, incluido el efecto de silenciamiento temporal.
- **Límites:** comunicado de la víctima, no logs de Meta ni prueba de acceso no autorizado, método, robo de credenciales, actor común, acceso interno o datos. La firma visible `Andrés Brisbarán` se conserva como proveniencia y no resuelve la discrepancia de nombre observada en la entrevista.
- **Inspección histórica:** el estado exacto, texto y comunicado adjunto fueron renderizados/leídos en Chromium el 2026-09-01; no se afirma disponibilidad actual.

## Material expresamente excluido

Este hijo no incluye ni debe mapear como evidencia o impacto:

- **10 de diciembre:** suspensión de la cuenta principal por Meta tras denuncias de terceros; es aplicación de política de plataforma, no prueba de compromiso.
- **15 y 25 de diciembre:** alegaciones sobre otras cuentas, que son hijos atómicos separados. El comunicado publicado el 26 de diciembre describe el evento del 25 y no es un cuarto evento ni evidencia del 20.
- **22–23 de diciembre / Noticia y Punto:** posible filtrado DNS por ISP y resultado OONI, un hilo de víctima y alcance separado; no es vector, impacto ni corroboración de Palpitar.
- **Actor o campaña común:** la secuencia temporal no demuestra mismo intruso, credenciales, técnica, operación o atribución.

La eventual queja ante CICPC es contexto de proceso reportado, no evidencia
técnica asignada a este hijo. Cualquier futura migración autorizada debe
preservar el registro padre y estos límites, y no crear fuentes nuevas para
repetir la misma afirmación.
