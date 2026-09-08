# Palpitar Trujillano — revisión del hijo del 15 de diciembre de 2022

## Decisión propuesta para Root

Esta revisión cubre únicamente el hijo propuesto
`palpitar-instagram-claim-2022-12-15`, cuyo registro agregado es
`zyDNUoQJEOExpIjuG2rSY`. Es una propuesta documental para un solo evento; no
crea el hijo ni modifica el registro, las fuentes o la base de datos.

| Campo | Valor propuesto |
|---|---|
| `registry_status` | `pending_verification` |
| `registry_reason_code` | `insufficient_evidence` |
| Fecha del evento / `primary_timeline_date` | `2022-12-15` |
| Fecha de reporte público | `2022-12-15` (post de reemplazo de Palpitar); la entrevista de Espacio Público se publicó el `2023-01-02` y el alerta de IPYS el `2022-12-29` |
| Cuenta afectada | `@palpitartrujillano1` |
| Vector | `unknown` |
| Actor | Desconocido; no se infiere un actor común |

Las fuentes sostienen una alegación concreta de que la primera cuenta
alternativa de Palpitar Trujillano fue hackeada y eliminada, pero no demuestran
un inicio de sesión no autorizado, método de acceso, credenciales
comprometidas, telemetría de Meta, artefacto forense ni actor. Por ello el
reclamo es suficientemente específico para permanecer pendiente y no debe
marcarse como `included` técnicamente confirmado. Excluirlo por completo
también perdería una alegación identificable de actividad maliciosa contra una
cuenta.

## Identidad y contenido exactos del hijo

**Título en español**

> Palpitar Trujillano reportó hackeo y eliminación de `@palpitartrujillano1` el 15 de diciembre de 2022; alcance técnico no confirmado

**Descripción en español**

> Palpitar Trujillano reportó que la cuenta alternativa `@palpitartrujillano1`, formada a partir de una cuenta de Palpitar Merideño, fue hackeada y eliminada “de raíz” el 15 de diciembre de 2022. Espacio Público e IPYS documentan la secuencia reportada y un post de primera parte del 15 de diciembre dirige a otra cuenta alternativa. Estas fuentes sostienen la denuncia y la pérdida del canal, pero no establecen acceso no autorizado, método, credenciales comprometidas, telemetría de Meta, actor, datos afectados, acceso a sistemas internos ni duración. La suspensión de la cuenta principal del 10 de diciembre y las alegaciones separadas de los días 20 y 25 son contexto del registro agregado, no hechos de este hijo.

La redacción conserva “reportó”, “alegación” y “denuncia”: no presenta el
hackeo como hecho técnico probado. La fecha del hijo es la fecha reportada del
episodio P1, no una fecha demostrada de inicio de sesión o de eliminación por
Meta.

## Alcance atómico y límites

El hijo representa solamente el primer episodio de pérdida de cuenta
alternativa:

- Incluye el reporte del 15 de diciembre sobre `@palpitartrujillano1`, su
  transformación desde una cuenta de Palpitar Merideño y la eliminación
  reportada.
- El post del 15 de diciembre que dirige a `@palpitartrujillanooficial` es
  aftermath/replacement-channel evidence; no es un cuarto evento ni prueba
  por sí solo el hackeo.
- El evento de suspensión de Meta del 10 de diciembre queda como contexto de
  plataforma fuera de alcance; no demuestra compromiso de cuenta.
- Los hijos propuestos del 20 y 25 de diciembre son episodios distintos y no
  se copian aquí. La secuencia no demuestra un intruso, credencial, técnica o
  campaña común.
- El hilo de Noticia y Punto sobre posible bloqueo DNS en ISP es otra víctima,
  otro efecto y contexto fuera de alcance; su clasificación/vector `web` no
  debe trasladarse a este hijo.

No se asigna actor. Si una migración futura exige una arista, solo podría
reutilizarse el actor desconocido del padre con rol desconocido, sin atribución
ni fuente de identidad.

## Clasificación, vector e impacto

### Clasificación

Clasificación primaria propuesta: `ENISA_RSIT 1003 / intrusions /
unprivileged_account_compromise`, confianza media, como etiqueta de la
alegación reportada y no como constatación técnica. La confianza no supera la
calidad de las fuentes: el resultado de “hackeada y eliminada” proviene del
relato del medio y de informes que lo reproducen.

No se asigna la clasificación secundaria
`availability / dns_blocking_or_selective_website_blocking`: pertenece al hilo
separado de Noticia y Punto y no es una clasificación de P1.

### Vector

Vector primario: `unknown`. No hay evidencia pública del protocolo, explotación,
malware, phishing, credencial, proveedor, volumen de tráfico o método de
acceso. No se debe inferir `web` a partir de que la cuenta sea de Instagram;
`web` en el padre describe exclusivamente el posible bloqueo DNS de la otra
víctima.

### Impacto

El único impacto atribuible a P1 como alegación es la pérdida/eliminación
reportada de un canal social alternativo de Palpitar Trujillano:

- disponibilidad del canal: afectada según el reporte, sin medición técnica ni
  duración verificadas;
- confidencialidad, integridad, datos, credenciales, personas, finanzas,
  sistemas internos y otros servicios: desconocidos o no establecidos;
- no se registra exfiltración, cambio de contenido, toma de sistemas,
  exposición de datos ni recuperación con una duración determinada;
- la severidad, si el esquema exige conservarla, debe recalcularse a nivel del
  hijo con confianza media o menor y alcance limitado a la indisponibilidad
  reportada de una cuenta; no debe heredarse como prueba de compromiso.

## Fuentes asignadas y afirmaciones permitidas

La asignación es por fragmento de afirmación. Las fuentes agregadas no cuentan
como tres confirmaciones independientes y el post de X conserva la limitación
histórica de acceso documentada en la auditoría anterior.

### `_pVmJzgTqSFFuQFkgtxvv` — entrevista de Espacio Público

- URL canónica: <https://espaciopublico.ong/hackean-cuenta-en-instagram-del-medio-palpitar-trujillano/>
- Publicador: Espacio Público; `media_report`; propósito `primary`; confianza
  alta; publicado el `2023-01-02`.
- Afirmación permitida para P1: la entrevista del director describe que, tras
  la suspensión de la cuenta principal, una cuenta de Palpitar Merideño fue
  convertida en “Palpitar Trujillano 1” y que esa cuenta fue reportada como
  hackeada el 15 de diciembre; la secuencia incluye su eliminación y la
  apertura de cuentas sucesoras.
- Límite: es un relato de la víctima recogido por una fuente periodística. No
  aporta logs de Meta, inicio de sesión, credenciales, método, artefacto
  forense, actor, dato accedido o causa común. La entrevista fue reabierta
  únicamente para esta comprobación de atomicidad; no constituye una nueva
  auditoría de las ocho fuentes.
- Veredicto para P1: soporte directo de la alegación y de la sucesión de
  cuentas; evidencia técnica insuficiente para `included`.

### `yBtkswIQ__YONf8FByYS0` — alerta de IPYS Venezuela

- URL canónica: <https://ipysvenezuela.org/alerta/alerta-ipysve-plataformas-digitales-de-dos-medios-se-vieron-vulnerados-en-diciembre/>
- Publicador: IPYS Venezuela; `media_report`; propósito `primary`; confianza
  alta; publicado el `2022-12-29`.
- Afirmación permitida para P1: el apartado de Palpitar nombra la cuenta
  alternativa `@palpitartrujillano1` dentro de la secuencia de cuentas
  reportadas como eliminadas o hackeadas en diciembre y distingue esa cadena
  de la suspensión inicial.
- Límite: IPYS reporta la denuncia institucional; no es Meta, el proveedor de
  la cuenta ni una fuente de telemetría. El alerta no prueba acceso, método,
  credenciales, actor común, datos ni causalidad con Noticia y Punto. Su
  sección sobre bloqueo DNS pertenece exclusivamente a la otra víctima y queda
  fuera de P1.
- Veredicto para P1: corroboración institucional de la alegación y de la
  identidad de la cuenta, no confirmación técnica independiente.

### `audit-row105-palpitar-x-1603560741398880256` — post de primera parte

- URL canónica: <https://x.com/PalpitarT/status/1603560741398880256>
- Publicador: Palpitar Trujillano (`@PalpitarT`); `social_media`; propósito
  `timeline`; confianza media; visible el `2022-12-15` a las 21:20 en Valera
  (UTC `2022-12-16T01:20:48Z`).
- Afirmación permitida para P1: el post dirige a la audiencia a la cuenta
  alternativa `@palpitartrujillanooficial` y contiene material del equipo,
  por lo que documenta la cronología de reemplazo posterior a la pérdida
  reportada.
- Límite: no afirma ni demuestra por sí solo el hackeo, la eliminación, el
  mecanismo, un inicio de sesión no autorizado, credenciales, actor o datos.
  El material adjunto no es telemetría de Instagram.
- Acceso: la auditoría histórica registró la representación visual del post,
  texto y material adjunto en Chromium el `2026-09-01`; esa comprobación se
  reutiliza como procedencia histórica y no se presenta como verificación
  nueva.
- Veredicto para P1: soporte parcial para aftermath/replacement timeline;
  insuficiente como confirmación técnica.

No se asignan a este hijo las cinco filas restantes del padre como evidencia de
P1. En particular, las publicaciones de los días 20 y 26 de diciembre
describen P2/P3; la fila X de IPYS y las filas derivadas de Efecto Cocuyo,
Infobae y Noticia y Punto son contexto de la otra rama o contexto agregado.
Si el esquema futuro requiere conservar el grafo completo, esas filas deben
permanecer en el padre o quedar etiquetadas como contexto, sin duplicarlas como
corroboración de P1.

## Verificación pendiente y guardas de implementación

Faltan para elevar el hijo a un estado técnicamente incluido: una confirmación
recuperable de Meta, registros de recuperación o alertas de inicio de sesión,
método o credencial afectada, artefacto forense, medición de disponibilidad,
duración, archivo de la denuncia ante CICPC, actor y cualquier evidencia de
datos o sistemas internos afectados. La ausencia de estos elementos no refuta
el relato; mantiene el estado `pending_verification / insufficient_evidence`.

Una eventual migración autorizada debe crear exactamente este hijo para el
evento del 15 de diciembre, conservar la procedencia original y no generar una
campaña o un actor común. Este documento no ejecuta inserciones, cambios de
estado, reasignaciones, fusiones, eliminaciones, importaciones ni despliegues.
