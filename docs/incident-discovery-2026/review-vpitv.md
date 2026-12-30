# Revisión individual: toma temporal de la transmisión de VPITV

## Asignación y disposición

- **Clave candidata / ID estable propuesto:** `vpitv-live-transmission-2026-07-23`.
- **Propietario:** Luna/xhigh (`review_vpitv`); revisión 2026-09-08 UTC.
- **Veredicto:** proponer `pending_verification` (`insufficient_evidence`), no rechazo ni duplicado.
- **Revisión de root:** propuesta de inclusión aceptada con correcciones; 2026-09-08. Se conserva debajo el veredicto original del propietario.
- **Base de datos:** ninguna escritura.

La evidencia establece una denuncia oficial contemporánea de VPITV, la publicación exacta del comunicado y una nota secundaria que lo reproduce. No hay captura independiente de la señal, telemetría, registros de acceso ni informe forense público; por ello el hecho se conserva como candidato, sin convertir la denuncia en prueba técnica.

## Evento y alcance

- **Título propuesto:** *VPITV denunció toma temporal de su señal de transmisión en vivo tras un ataque informático (23 de julio de 2026)*.
- **Descripción propuesta:** VPITV informó que, aproximadamente a las 20:00 ET del 23 de julio, su plataforma de transmisión en vivo fue comprometida temporalmente y la programación habitual fue sustituida por un video político. El equipo declaró haber recuperado el control y preservado evidencia. El vector, la duración exacta, el alcance técnico, cualquier pérdida de datos y la identidad real del operador no están establecidos.
- **Entidad:** VPITV / Venezolanos por la Información Televisión; `https://vpitv.com/`, `vpitv.com`; medio digital de noticias con referencia Caracas/Miami y conexión venezolana explícita. Víctima directa: plataforma/señal de transmisión. No se infiere criticidad esencial.
- **Fechas:** evento declarado 2026-07-23, aproximadamente 20:00 ET; comunicado y artículo VPITV publicados 2026-07-24; post de X visible `2:55 AM · Jul 24, 2026`; Monitoreamos, 2026-07-24. No se publicó hora de recuperación ni duración.
- **Tipo:** sustitución no autorizada de contenido en una plataforma de transmisión; impacto de integridad y posible degradación temporal de disponibilidad.
- **Atribución y confianza:** VPITV describe el video como atribuido a un grupo autodenominado «Hackers Turcos CRLS.GNS1963 junto a BALBAL1516», pero el mismo comunicado dice que se desconocen origen técnico y autoría real. Ese rótulo es un reclamo observado, no un actor autenticado; imágenes, consignas o referencias políticas no prueban nacionalidad ni ubicación.
- **Preguntas abiertas:** método de acceso, superficie/cuenta afectada, duración y audiencia expuesta, registros de la plataforma, confirmación de terceros, y si hubo acceso o alteración fuera de la señal.

El evento es específico y está dentro de la ventana 2026-01-08–2026-09-08: identifica una plataforma concreta, una hora aproximada y una consecuencia concreta (reemplazo de la programación). El estado provisional pendiente refleja la falta de corroboración técnica, no una conclusión de que la denuncia sea falsa.

## Comprobación de duplicados

Se consultaron los 360 incidentes, 1.411 fuentes, 261 entidades de víctimas y sus nombres, dominios, títulos, descripciones y URLs en el clon de solo lectura `registrociberve-incident-audit` / `incident_audit_reviewed`. No hay fila de víctima VPITV/VPI TV, ni coincidencia de las tres URLs candidatas, ni incidente 2026 de VPITV. El único resultado relevante es `tbguardians-cne-2017-08-07`, que conserva un post de `@VPITV` de 2017 sobre la alteración del portal del CNE: es otra víctima, fecha, superficie y campaña, y no es duplicado. Los registros de Miraflores TV (2024) y Televen (2024, excluido por falla técnica) también son víctimas y eventos distintos.

## Revisión individual de fuentes

### `vpitv-official-2026-07-24` — fuente primaria

- **URL:** https://vpitv.com/lo-ultimo/vpitv-denuncia-ataque-en-contra-de-su-plataforma-de-transmision/
- **Identidad/calidad:** sitio VPITV; autora visible `Prensa 4`; texto firmado por la Junta Directiva de VPITV. Declaración de la víctima, calidad primaria alta para lo que la organización afirma, no reporte forense.
- **Fecha/acceso:** página fechada 24/07/2026; el cuerpo sitúa el evento el 23/07/2026 a las 20:00 ET; acceso y lectura completa 2026-09-08.
- **Contenido que respalda:** ataque informático reportado contra la transmisión en vivo, sustitución de la programación por video político, rechazo del contenido, recuperación del control y preservación de evidencia para una investigación en Estados Unidos.
- **Límites/corroboración:** no aporta vector, logs, duración, número de espectadores, datos afectados ni identidad real. Monitoreamos y el post de X reproducen el mismo comunicado; no son confirmación técnica independiente.
- **Verdict:** `supports` — respalda una denuncia oficial contemporánea y sus hechos declarados, no la intrusión como hecho forense.

### `monitoreamos-2026-07-24` — fuente secundaria

- **URL:** https://monitoreamos.com/venezuela/vpitv-ataque-informatico-plataforma-transmision
- **Identidad/calidad:** `Redacción Monitoreamos`, sección Venezuela; medio secundario independiente de VPITV, calidad media para corroborar publicación y contexto.
- **Fecha/acceso:** 24/07/2026; acceso y texto completo 2026-09-08.
- **Contenido que respalda:** repite que VPITV informó un compromiso temporal cerca de las 20:00 ET, describe el video y la propaganda, e informa recuperación del control. Inserta el comunicado/post de VPITV.
- **Límites/corroboración:** la nota cita y reproduce la declaración de VPITV; no observa la señal ni ofrece mediciones, artefactos o fuente técnica independiente. No confirma el grupo nombrado.
- **Verdict:** `partial support` — corrobora que el reporte fue publicado y ampliamente reproducido, con dependencia explícita de la fuente primaria.

### `x-vpitv-2080486946871116077` — fuente primaria de cuenta

- **URL:** https://x.com/VPITV/status/2080486946871116077
- **Identidad/calidad:** cuenta visible `VPItv`, `@VPITV`; post oficial del medio. Fuente primaria para el comunicado y su fecha, no prueba técnica por sí sola.
- **Fecha/acceso y navegador:** inspección directa con Chromium indicado por la tarea, 2026-09-08; la página cargó y mostró `2:55 AM · Jul 24, 2026`, cuenta, post y texto completo. No se usó snippet ni estado HTTP como sustituto de inspección.
- **Contenido/media:** el texto reproduce la denuncia, recuperación y desconocimiento de origen/autoría. Se inspeccionaron cuatro fotos adjuntas (IDs de media `HN9f2hFXcAAm1LO`, `HN9f2g6W4AEanBA`, `HN9f2hEXcAAwWnT`, `HN9f2hGWQAAaMo5`, 1080×1350): capturas de una página de YouTube con la etiqueta `CRLS.GNS1963 & BALBAL1516` y material político, más dos tarjetas gráficas que reproducen el comunicado y su firma. Las imágenes son materiales controlados por la cuenta y no tienen cadena de custodia ni metadatos de la transmisión.
- **Límites/corroboración:** demuestra que VPITV publicó esa versión y qué contenido dice haber visto; no demuestra acceso, vector, duración o autoría real. El artículo oficial y Monitoreamos coinciden, pero derivan del mismo comunicado.
- **Verdict:** `supports` — prueba primaria de publicación, contenido y fecha del reclamo; evidencia técnica del compromiso: insuficiente.

## Propuesta de admisión schema-ready

- **Entidad/víctima:** `name=VPITV (Venezolanos por la Información Televisión)`, `website_url=https://vpitv.com/`, `domain=vpitv.com`, `sector=communication_services`, `victim_kind=platform`, `incident_victim_role=direct_victim`, `organization_type=unknown`, `criticality=unknown`, `public_service=false`.
- **Clasificación:** primaria `information_content_security / alleged_unauthorised_modification_of_information`, confianza `medium`, basada en VPITV/X. Opcional secundaria `availability / service_disruption_claim`, confianza `medium`, sólo para la señal temporalmente comprometida. No afirmar interrupción total ni horas de caída.
- **Vector:** `unknown`; no hay base para web, credenciales, DDoS, explotación o acceso interno.
- **Impacto:** `integrity_impacted=true`; `availability_impacted=true` sólo en el sentido acotado de señal temporalmente comprometida; `service_disrupted=true` sin duración; `affected_system_types=["plataforma/señal de transmisión en vivo"]`; confidencialidad, exfiltración, datos, personas, dinero y cantidades: desconocidos/no declarados. No registrar pérdida de datos ni downtime numérico.
- **Severidad sugerida:** `low`, confianza `medium`; `functional_impact=degraded_non_critical`, `information_impact=integrity_loss`, `affected_scope=single_system`, `critical_service_impact=none`, `public_confidence_impact=limited`, `recoverability=unknown`. La valoración se basa en sustitución temporal de contenido sin datos, sistema interno o servicio crítico confirmados.
- **Cronología:** 23/07 `compromise` (reporte de toma/sustitución); 24/07 `claim/publication` (X y artículos); 24/07 `remediation` (recuperación declarada, sin hora).
- **Verificación:** `has_official_statement=true`; fuente más fuerte, VPITV. Faltan captura independiente contemporánea, logs/telemetría, vector, duración/alcance, confirmación de recuperación y atribución autenticada. No crear relación de actor por ahora; conservar el nombre del video como reclamo observado en las fuentes.
- **Estado editorial recomendado:** `pending_verification`, razón `insufficient_evidence`: la evidencia es suficiente para una denuncia/alteración alegada de una plataforma concreta, pero no para afirmar compromiso técnico confirmado.

## Reconciliación de root

Root abrió el comunicado en el sitio de VPITV y la nota de Monitoreamos,
confirmando que esta última depende del mismo comunicado. Su propia navegación
al X exacto devolvió 403: **Root no afirma haber visto el post vivo**. Sí revisó
visualmente las cuatro imágenes conservadas por el propietario, además de su
registro de cuenta/texto/fecha. Dos muestran la señal con contenido ajeno y dos
reproducen el comunicado. Son materiales de la víctima, no una captura forense
independiente. No contradicen el sitio oficial.

**Decisión propuesta: `included`, razón `documented_victim_report`.** Root no
acepta exigir un informe forense público como condición universal de inclusión:
la metodología distingue inclusión editorial de confirmación de cada afirmación.
Hay víctima identificada, declaración primaria y un efecto de integridad concreto;
es sustancialmente más que una referencia aislada de rastreador. Se mantiene
“VPITV denunció/informó” y no se valida autor, vector ni escala.

Correcciones: severidad global `unknown` por falta de alcance/duración; no fijar
el 24/07 como fecha real de recuperación (es fecha de publicación). Mantener la
recuperación como declaración sin hora/fecha independiente. Modelar VPITV como
organización y la transmisión como superficie afectada. Los campos de impacto
deben decir que son reportados por la víctima. La fecha visible de X se conserva
como visualización de esa sesión, sin inventar una zona horaria.

SHA-256 de los cuatro archivos inspeccionados (cachés temporales no versionadas):
`45b5b7c2d964f39a46c5ed80bea1ffcfbb804acff6acbefca37471cab232d238`,
`a0a37b14e65da090e1abf16bbc8fca12dd0fd2fb3a7c919f35cedb7793f9382f`,
`a1eccd54f3d8b7af14621b8bf26208689865ea6a229f042276fa31feb272f952`,
`c02c1d81b57e4eec60ccd0dbfc0e8d9ea7c382972df4b36cb0e24b11495fe134`.

Revisión individual terminada. Sin inserción, actualización, traducción ni
cambios de producción.
