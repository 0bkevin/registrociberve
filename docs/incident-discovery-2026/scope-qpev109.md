# Revisión de alcance: QPEV / El Nacional, marzo de 2023

**Disposición recomendada: `excluded` / `outside_scope` (2026-09-08).** Esta
revisión es de alcance editorial y no cambia la base de datos. El registro
local todavía aparece como `included` con
`registry_reason_code=registry_criteria_met`; Root debe decidir cualquier
cambio posterior.

La aclaración de alcance vigente admite únicamente actividad maliciosa de
terceros contra sistemas, cuentas o datos (acceso o intento no autorizado,
robo, malware o DDoS). Una denuncia falsa de copyright, la suplantación para
activar un proceso del proveedor y las restricciones o suspensiones
editoriales, sin evidencia de un ataque independiente, quedan fuera. Aquí sí
hay evidencia razonable de una denuncia falsa y de indisponibilidad editorial,
pero no de acceso no autorizado, intento de acceso, robo de credenciales,
malware, DDoS o exfiltración.

## Registro y metadatos locales

- **Fila/ID:** 109 / `qpev-false-copyright-restriction-2023-03-04`.
- **Título almacenado:** “El Nacional y ¿Qué Pasa en Venezuela? sufrieron
  restricciones editoriales tras una falsa denuncia de derechos de autor
  (marzo de 2023)”. La descripción conserva los intervalos informados por las
  víctimas, la suplantación de Roberto Deniz y la ausencia de compromiso
  técnico, robo de credenciales o exfiltración.
- **Víctimas:** El Nacional y Que Pasa En Venezuela (QPEV), directas; Roberto
  Deniz, indirecta. Son medios/persona de comunicación privada, con
  `criticality=important`; no son servicio público.
- **Actor:** `Actor desconocido`, rol y motivación desconocidos, atribución
  `low`. El vínculo de reclamación apunta a S1, pero no identifica al remitente.
- **Fecha y cronología:** `primary_timeline_date=2023-03-04`, confianza alta;
  `publicly_reported_at=2023-03-20`. Los eventos almacenados son: primer
  correo reclamando copyright el 2 de marzo (tipo `claim`); restricción de
  QPEV aproximadamente del mediodía del 4 a las 14:00 del 5 (tipo `other`);
  restricción de publicación de El Nacional de las 09:00 a las 22:15 del 6
  (tipo `other`); y publicación del informe el 20 de marzo (`disclosure`).
- **Clasificación/vector:** `fraud /
  impersonation_or_false_copyright_complaint` y
  `impersonation_spoofing`, ambos con confianza alta. Son descriptores
  adecuados de lo reportado, pero no convierten el caso en intrusión.
- **Impacto/severidad:** disponibilidad editorial/administrativa temporal y
  `service_disrupted=true`; sin datos expuestos, pérdida de credenciales o
  compromiso de cuentas. Severidad almacenada: `medium`, impacto funcional
  degradado no crítico, sin impacto de información.
- **Verificación y límites ya almacenados:** no hay declaración oficial del
  proveedor; faltan decisión/registros del alojador, cabeceras y procedencia
  completa del correo, telemetría de autenticación, estado contemporáneo de
  los sitios y responsable confirmado. La evidencia conflictiva preservada
  es la fecha de mayo del informe CIDH/OEA frente a las fuentes
  contemporáneas de marzo.

## Revisión independiente de las dos fuentes adjuntas

La comprobación nueva se hizo el **8 de septiembre de 2026 UTC** en una pestaña
propia de Chromium/T3. Se distingue de la revisión histórica guardada con
`accessed_at=2026-09-01`.

### S1 — Voces del Sur / IPYS Venezuela

- **URL y disponibilidad:** [Portales de El Nacional y Qué Pasa En Venezuela
  fueron limitados tras falsa denuncia por
  plagio](https://vocesdelsurunidas.org/incidentes/portales-de-el-nacional-y-que-pasa-en-venezuela-fueron-limitados-tras-falsa-denuncia-por-plagio%EF%BF%BC/).
  La URL exacta almacenada cargó y se leyó completa en Chromium; la apertura
  web también devolvió el artículo. Disponible en la comprobación del
  2026-09-08.
- **Identidad, fecha y calidad:** Red Voces del Sur publica un informe de IPYS
  Venezuela. La página muestra **20 de marzo de 2023** y dateline **Caracas,
  17 de marzo**. Es fuente institucional/mediática primaria para los relatos
  de los medios afectados, de calidad **alta** para esos relatos; no es un
  registro del proveedor ni una pericia forense.
- **Qué respalda:** informa que El Nacional perdió la capacidad de publicar el
  6 de marzo aproximadamente de 09:00 a 22:15, y que QPEV perdió el acceso
  administrativo aproximadamente del mediodía del 4 a las 14:00 del 5. Narra
  el reclamo falso de copyright presentado desde una dirección que suplantaba
  a Deniz, las negativas de Deniz/Armando.Info, la retirada preventiva del
  reportaje y la recuperación de El Nacional tras revisión del alojador.
  También documenta el primer correo a El Nacional del 2 de marzo. **Veredicto:
  apoya** la suplantación alegada, las restricciones editoriales y sus
  intervalos reportados.
- **Limitaciones:** se basa en testimonios de los afectados y no publica aviso,
  decisión o registros del proveedor, cabeceras del correo, telemetría,
  identidad del tercero ni evidencia de acceso a una cuenta o sistema. La
  imagen principal inspeccionada sólo muestra branding/logos de El Nacional y
  QPEV; no es un artefacto técnico. El post de Deniz aparece citado en el
  artículo, pero se evalúa por separado como S2.

### S2 — Roberto Deniz, post exacto en X

- **URL y disponibilidad:** [Roberto Deniz,
  `1632800337491795969`](https://x.com/robertodeniz/status/1632800337491795969).
  El navegador oficial de X mostró visiblemente el post exacto, la cuenta
  `@robertodeniz`, su texto, el indicador de cuenta verificada y la fecha; por
  tanto se considera **disponible por navegador** el 2026-09-08. La apertura
  web sin navegador devolvió **403 Forbidden**; esa barrera no contradice la
  visibilidad del post en el embed oficial. No hay media target-específica
  adjunta, aparte del avatar y el enlace al reportaje.
- **Identidad, fecha y calidad:** declaración de primera parte del periodista
  suplantado, publicada en X. El embed mostró **1:48 PM · 6 de marzo de 2023**
  (sin zona horaria visible). Es corroboración contemporánea de calidad
  **alta** para lo que Deniz afirma sobre el correo falso y la presión para que
  republicadores retiraran el reportaje.
- **Qué respalda:** Deniz afirma que alguien envió un correo falso usando una
  dirección que lo suplantaba para forzar a los medios que republicaron la
  nota a eliminarla. Esto corrobora el núcleo de S1 sobre suplantación y
  finalidad alegada.
- **Limitaciones:** no identifica al remitente, no prueba la mecánica de
  moderación/alojamiento, no demuestra que hubiera acceso o intento de acceso a
  cuentas, y no establece por sí solo los intervalos de indisponibilidad. El
  indicador de cuenta y la visibilidad del post autentican la publicación
  observada, no todas sus afirmaciones.

## Comparación con la revisión histórica

El informe de auditoría ([Batch 102, fila
109](../incident-audit-report.md)) y el ledger registran la misma conclusión
factual: conservar con correcciones como abuso documentado del proceso de
copyright y suplantación; mantener disponibilidad editorial y severidad
media; retirar cualquier insinuación de phishing, compromiso, robo de
credenciales o atribución. La revisión histórica leyó el artículo, inspeccionó
su imagen y verificó el mismo post exacto, además de posts contextuales de El
Nacional. La comprobación nueva vuelve a encontrar S1 plenamente legible y S2
visiblemente legible en X; no agrega una prueba técnica ni cambia los límites
de las afirmaciones. La diferencia es normativa: la regla de alcance del
2026-09-08 sustituye la antigua aceptación de abuso de proceso/disponibilidad,
por lo que el hecho documentado debe quedar **fuera de alcance**, no
reclasificarse como intrusión ni borrarse.

## Traducciones y correcciones relacionadas

La consulta de solo lectura del contenedor `registrociberve-incident-audit`,
base `incident_registry_scope_test`, no encontró informes de corrección
pendientes. Tampoco hay traducciones actuales para el incidente, sus dos
fuentes, cronología, clasificación, vector, impacto, severidad o verificación.
Persisten sólo cuatro traducciones de metadatos de entidades relacionadas:

- `victim-el-nacional.industry`: `medios digitales` → `digital media`;
- `victim-qpev.industry`: `medios digitales` → `digital media`;
- `victim-roberto-deniz.industry`: `periodista` → `journalist`;
- perfil de `Actor desconocido`: resumen español → traducción inglesa que
  conserva que no existe actor confiable y que el valor previo no es un alias
  confirmado.

Esto es compatible con la revisión histórica, que invalidó las traducciones
locales incidentales y conservó sólo traducciones compartidas/entidad. No se
propone editar traducciones en esta revisión.

## Estado final y razón

### Español

**`excluded` / `outside_scope`.** Las dos fuentes respaldan una denuncia falsa
de copyright mediante suplantación y restricciones temporales de acceso
administrativo/editorial. No respaldan acceso o intento no autorizado, robo,
malware, DDoS ni exfiltración. La denuncia y la medida del proveedor son abuso
de proceso/copyright y suspensión editorial por sí solos, expresamente fuera
del alcance vigente. Conservar el expediente y sus límites; no importar,
eliminar ni fusionar registros.

### English

**`excluded` / `outside_scope`.** The two sources support a false copyright
complaint using impersonation and temporary administrative/editorial access
restrictions. They do not support unauthorized access or an attempt, theft,
malware, DDoS, or exfiltration. The complaint and provider action are
copyright/process abuse and editorial suspension alone, expressly outside the
current scope. Preserve the record and its limitations; do not import, delete,
or merge records.

No production/deploy action, database write, deletion, import, or new incident
is authorized or performed here.
