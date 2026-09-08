# Revisión individual: INH / servidores de apuestas de La Rinconada (abril de 2026)

## Asignación y disposición

- **Clave candidata / ID estable propuesto:** `inh-la-rinconada-2026-04-19`.
- **Propietario:** Luna/xhigh (`review_inh`); revisión 2026-09-08 UTC.
- **Veredicto:** proponer `pending_verification` (`insufficient_evidence`), no rechazo ni duplicado.
- **Revisión de root:** propuesta de inclusión aceptada con correcciones; 2026-09-08. El veredicto original del propietario se conserva arriba.
- **Base de datos:** ninguna escritura.

Hay evidencia contemporánea y específica de que se canceló la reunión hípica 17 y de que el INH comunicó una causa cibernética. La evidencia independiente no alcanza para confirmar un DDoS, intrusión, fuga de la IP de contingencia o sabotaje interno.

## Evento y alcance

- **Título propuesto:** *El INH canceló la reunión hípica de La Rinconada tras reportar ataques a sus servidores (19 de abril de 2026)*.
- **Descripción propuesta:** El Instituto Nacional de Hipódromos (INH) informó que ataques contra la infraestructura de sus sistemas de apuestas impidieron continuar la reunión 17 en La Rinconada el 19/04/2026, después de celebrarse la primera carrera. El INH anunció investigación, devolvió las apuestas de las carreras canceladas y reprogramó la reunión. DDoS, vector, acceso a datos, fuga de información, duración técnica y autoría permanecen no confirmados.
- **Entidad:** Instituto Nacional de Hipódromos (INH), Venezuela; superficie afectada reportada: servidores, nodo de contingencia y máquinas totalizadoras de apuestas de La Rinconada / `apuestas.inh.gob.ve`. Es una institución pública venezolana; no se infiere criticidad esencial.
- **Fechas:** evento 2026-04-19; El Pitazo y Notitarde publicaron el 19/04; el canal oficial de Telegram publicó la cancelación ese día y el reembolso el 20/04; Meridiano publicó el 21/04 a las 08:58. El canal anunció una R17 reprogramada para el 25/04 y R18 para el 26/04.
- **Tipo, impacto y vector:** interrupción de disponibilidad del servicio de apuestas/reunión hípica, con causa cibernética **reportada**; vector `unknown`. Impacto respaldado: cancelación del resto de la jornada, devolución de apuestas y reprogramación. No hay datos sobre exfiltración, corrupción de base de datos ni cantidades económicas.
- **Atribución/confianza:** actor desconocido. Confianza media para la cancelación, reembolso y comunicaciones del INH; baja para DDoS, “análisis forense”, botnet, origen geográfico o sabotaje interno. Compartir una IP privada con 12 personas y observar tráfico desde nodos extranjeros no identifica a un insider ni excluye proxies, VPN o infraestructura comprometida.

### Comprobación de duplicados

Se recorrió el inventario de los 360 incidentes del ledger/reporte y se consultó en solo lectura `registrociberve-incident-audit`, base `incident_audit_reviewed`: 352 `included`, 2 `pending_verification` y 6 `excluded`. La búsqueda de títulos, descripciones, víctimas, dominios y URLs no encontró otro evento INH de 2026. El único mismo-víctima es `-bLXoTByx_gaHGBqBLvL-`, reclamo no recuperable atribuido a `@IlasanKurosaki` del 18/08/2024; es otro año, fuente, campaña y superficie, y no es duplicado. El ID 2024 se conserva como relación contextual, no como evidencia del caso nuevo.

## Revisión individual de fuentes

Fecha de acceso de las páginas: **2026-09-08**.

### `inh-elpitazo-20260419` — El Pitazo

- **URL canónica:** <https://elpitazo.net/caracas/inh-suspende-las-carreras-de-caballos-de-este-19abr-dicen-que-recibieron-un-ataque-informatico-masivo/>
- **Identidad/calidad:** El Pitazo, medio venezolano independiente; firma “Redacción El Pitazo”. Fuente secundaria, media para el hecho reportado.
- **Fecha/evento e inspección:** publicada 19/04/2026; página HTML completa abierta y leída el 08/09/2026. Sitúa el hecho el mismo 19/04.
- **Contenido que respalda:** el INH suspendió la jornada tras denunciar ataques masivos; Manuel Rodríguez lo comunicó durante una transmisión; el organismo dijo que los ataques empezaron a las 11:00, que una primera estabilización permitió la primera carrera y que ataques posteriores obligaron a detener el resto.
- **Límites/corroboración:** respalda cancelación y versión institucional, no prueba DDoS, vector, IPs, sabotaje o actores. Corroboran el hecho y/o la misma declaración [Notitarde](https://www.notitarde.com.ve/deportes/98979/autoridades-del-inh-aplazaron-el-el-programa-del-clasico-presidencial) y el [Telegram oficial](https://t.me/s/INHOficial?before=19642), pero son reportes dependientes para la causa.
- **X/browser:** no aplica; el enlace incrustado de El Pitazo no recuperó una tarjeta exacta utilizable.
- **Verdict:** `partial support` — apoya una cancelación contemporánea y una denuncia específica, no un compromiso técnico confirmado.

### `inh-meridiano-20260421` — Meridiano

- **URL canónica:** <https://meridiano.net/hipismo/inh-da-a-conocer-como-fue-el-ataque-cibernetico-del-pasado-19-de-abril-en-la-rinconada-20264218550>
- **Identidad/calidad:** Meridiano, medio deportivo; artículo firmado “Meridiano” por José Aray. Fuente secundaria. Reproduce el comunicado/video atribuido al INH: primaria para lo que el INH afirma, no forense independiente.
- **Fecha/evento e inspección:** 21/04/2026, 08:58; HTML completo abierto y leído el 08/09/2026. Sitúa el evento en 19/04 y la cancelación de la reunión 17.
- **Contenido que respalda:** el comunicado narra cuatro fases: supuesto DDoS volumétrico a las 11:00; contingencia a las 13:15; IP privada compartida a 12 personas a las 13:20; nuevo ataque diez minutos después; luego estabilización. También atribuye tráfico a scripts dirigidos al puerto de base de datos y concluye “sabotaje interno”.
- **Límites/corroboración:** esos detalles son alegaciones del INH citadas por Meridiano; no se publican logs, captura de tráfico, informe pericial ni identidad de atacantes. El [Telegram oficial](https://t.me/s/INHOficial?before=19642) muestra la misma narrativa y los reportes de El Pitazo/Notitarde apoyan la cancelación, no la atribución.
- **X/browser:** sus enlaces a X mostraron error interno en el lector; no se elevan a evidencia exacta.
- **Verdict:** `partial support` — documenta con precisión la versión oficial y su publicación, pero no verifica DDoS, fuga, botnet, vector o insider.

### `inh-x-2046530569220112479` — cuenta oficial propuesta

- **URL canónica:** <https://x.com/OficialINH/status/2046530569220112479>
- **Identidad/calidad:** la URL nombra `@OficialINH`, pero la cuenta y el post no fueron visibles; por tanto la identidad no queda browser-attested. Si se recuperara, sería fuente primaria para lo publicado por el INH, no prueba forense automática.
- **Fecha/acceso e inspección:** intento único y acotado el 08/09/2026 con Chromium indicado por la tarea (`chromium-1234`, `--no-sandbox`). La navegación terminó en `ERR_HTTP_RESPONSE_CODE_FAILURE`; la pantalla visible fue “Access to x.com was denied / HTTP ERROR 403”. No se mostró fecha, texto, cuenta, imagen o video.
- **Contenido/corroboración:** no se atribuye ningún contenido al post exacto. La versión del INH aparece en El Pitazo, Meridiano y el canal oficial de Telegram, pero no sustituyen la inspección del estado X.
- **Verdict:** `unavailable` — no usar como fuente verificada ni contar snippets, enlaces o estado HTTP como prueba del post.

## Corroboración de cancelación y recuperación

El [canal oficial de Telegram del INH](https://t.me/s/INHOficial?before=19642) se identifica como “Cuenta oficial del Instituto Nacional de Hipódromos”. Su contenido visible del 19/04 dice que se realizó la primera carrera y que nuevos ataques llevaron a cancelar el resto; el 20/04 anuncia devolución íntegra de las apuestas canceladas; después anuncia R17 para el 25/04 y R18 para el 26/04. Es evidencia primaria de las comunicaciones y recuperación operativa, no corroboración independiente de la causa. Notitarde (19/04) aporta una segunda publicación periodística de la cancelación.

## Propuesta de admisión schema-ready

- **Entidad/víctima:** `Instituto Nacional de Hipódromos (INH)`; `website_url=https://apuestas.inh.gob.ve/`; dominio `apuestas.inh.gob.ve`; Venezuela; rol `direct_victim`; criticidad `unknown`.
- **Clasificación:** disponibilidad/interrupción de servicio reportada; evidencia `medium` para reunión cancelada, `low` para causa cibernética. No registrar DDoS como hecho confirmado.
- **Vector/actor:** `unknown`; sin relación de actor. No registrar explotación, credenciales, fuga, corrupción o “sabotaje interno”.
- **Impacto:** jornada 17 cancelada después de la primera carrera; apuestas de carreras canceladas reembolsadas según INH; reprogramación anunciada. Datos, número de apostadores, dinero, duración técnica y confidencialidad: `unknown`.
- **Cronología:** 19/04 evento y primera comunicación; 20/04 reembolso; 21/04 publicación de Meridiano con detalles posteriores; 25–26/04 reprogramación anunciada.
- **Estado editorial:** `pending_verification`, razón `insufficient_evidence`: existe un incidente operacional y una denuncia de la víctima, pero falta confirmación técnica independiente específica.

## Reconciliación de root

Root abrió El Pitazo, Meridiano, Notitarde y la página pública de Telegram
citada por el propietario. Además, resolvió los enlaces de los mensajes y
contrastó sus fechas con Chromium: no se debe adjuntar solamente una página
paginada que cambie con el tiempo. La no duplicación con el reclamo INH de
2024 queda aceptada. X continúa marcado como no disponible; Telegram no es
una inspección sustitutiva del post X.

Registro separado de las fuentes adicionales ya leídas por el propietario y
reconciliadas por Root (acceso 2026-09-08):

| Clave y URL | Identidad/calidad y publicación UTC | Contenido respaldado y veredicto | Limitación/corroboración |
|---|---|---|---|
| `inh-notitarde-20260419` — [Notitarde](https://www.notitarde.com.ve/deportes/98979/autoridades-del-inh-aplazaron-el-el-programa-del-clasico-presidencial) | Equipo de Redacción Notitarde; secundaria; 19/04/2026 | HTML abierto: aplazamiento y versión institucional; apoyo parcial | No telemetría independiente; reproduce el comunicado, como El Pitazo |
| `inh-telegram-19632` — [cancelación](https://t.me/INHOficial/19632) | Canal identificado como INH; primaria para su comunicado; 19/04/2026 19:22:30Z | Texto visible: cancelación tras la primera carrera y causa cibernética alegada; apoya comunicación/impacto | No identifica responsable ni verifica origen del tráfico; coincide con medios |
| `inh-telegram-19636` — [reembolso](https://t.me/INHOficial/19636) | Mismo canal; primaria para anuncio; 20/04/2026 17:35:56Z | Texto visible: anuncia devolución íntegra; apoya anuncio de remediación | No prueba bancaria de cada reembolso ni monto agregado |
| `inh-telegram-19640` — [reprogramación](https://t.me/INHOficial/19640) | Mismo canal; primaria para programación; 20/04/2026 23:31:25Z | Texto visible: anuncia R17 para 25/04; apoya fecha anunciada | No demuestra que la reunión posterior efectivamente ocurriera; no se descargó el listado enlazado |
| `inh-telegram-19641` — [explicación posterior](https://t.me/INHOficial/19641) | Mismo canal; primaria para alegación; 21/04/2026 10:00:24Z | Caption completo visible en página pública: narrativa técnica reproducida por Meridiano; apoyo parcial | Video de 3:15 no verificado; no se admite como evidencia audiovisual ni peritaje independiente |

No se recuperó archivo histórico independiente. Las URLs exactas abren el
contenedor/widget en el lector; los textos y metadatos se inspeccionaron en
el contexto público `https://t.me/s/INHOficial?before=19642` y en Chromium.

**Decisión propuesta: `included`, razón `documented_service_disruption`.**
La combinación de interrupción concreta, víctima identificada y comunicación
primaria permite registrar el incidente con causa cibernética reportada; no
convierte DDoS, IP filtrada ni sabotaje interno en hechos demostrados. Exigir
peritaje público para cualquier inclusión sería más estricto que la metodología
actual. Descripción final: cancelación y reembolso **anunciado** por INH;
reprogramación **anunciada**, no recuperación total inferida. Vector, actor,
severidad y cantidades desconocidos. Fecha de evento/pública: 19/04/2026.

Revisión individual terminada con las limitaciones anteriores. Sin DML,
traducciones ni cambios de producción.
