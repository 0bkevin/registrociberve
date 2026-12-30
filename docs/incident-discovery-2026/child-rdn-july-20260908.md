# RDN — revisión del hijo del 21 de julio de 2023

## Decisión propuesta para Root

Esta revisión cubre únicamente el corte de Red Digital Noticias (RDN) del
registro agregado `rdn-whatsapp-phishing-2023-07-21`. El identificador del
hijo es una propuesta documental para esta revisión; no crea el hijo, no
modifica el padre, no mueve fuentes y no ejecuta DML.

**Propuesta: `included / registry_criteria_met` como intento reportado de
suplantación y phishing por WhatsApp, con confianza media.** La evidencia
permite registrar que RDN reportó intentos dirigidos a su audiencia para pedir
datos o códigos usando la identidad del medio. No permite afirmar que se
entregara un código, que hubiera toma de una cuenta, acceso técnico, fuga de
datos, pérdida financiera o un operador identificado.

| Campo | Valor propuesto |
|---|---|
| `id` | `rdn-whatsapp-impersonation-2023-07-21` |
| `parent_id` | `rdn-whatsapp-phishing-2023-07-21` |
| `victim_id` | `victim-rdn-venezuela` — Red Digital Noticias (RDN) |
| `date` / `report_date` | `2023-07-21` — fecha de la alerta pública/reporte del intento; no una fecha medida de la primera llamada o mensaje |
| `official_date` | `null` |
| `date_confidence` | `medium` |
| `category` / `subcategory` | `fraud` / `phishing` |
| `class_source_id` | `audit-src-rdn-whatsapp-phishing-2023-07-21-1` |
| `status` | `included` |
| `official` | `false` |

## Alcance atómico

El hijo representa solo el reporte de RDN del 21 de julio de 2023. IPYS,
según la auditoría histórica conservada, describe que personas desconocidas
usaron la identidad de medios para contactar a usuarios y solicitar
información o códigos. El uso de la identidad de RDN sustenta la etiqueta
calificada de `impersonation_spoofing` dentro de la modalidad phishing.

Los reportes posteriores de Correo del Caroní, Radio Fe y Alegría Noticias y
QPEV son otros cortes de víctima y fecha del registro agregado. No se copian en
este hijo. Venezuela Al Minuto y Noticia y Punto, mencionados fuera de este
grafo por IPYS, tampoco se convierten en víctimas o hijos aquí. Una técnica
parecida no demuestra una operación común, un actor común ni una intrusión
compartida.

La fecha `2023-07-21` es la fecha de la advertencia pública atribuida a RDN y
del reporte del intento. No se reconstruye el inicio de las llamadas/mensajes,
su duración, el número de destinatarios ni una secuencia de ataques a partir
de la fecha de publicación retrospectiva de IPYS.

## Clasificación, vector e impacto

La clasificación primaria propuesta es `fraud / phishing`, con lenguaje de
fuente calificado. El vector específico es suplantación de identidad
(`impersonation_spoofing`) en WhatsApp: personas desconocidas habrían usado la
identidad de RDN para solicitar datos o códigos. No se infiere el protocolo,
la cuenta utilizada, una técnica de toma de cuenta, malware, explotación ni
credenciales realmente comprometidas.

El impacto permitido es la existencia de una audiencia/usuarios objetivo y un
intento reportado de ingeniería social. No hay confirmación de entrega de
códigos, acceso o toma de cuentas, datos obtenidos o expuestos, acceso a
sistemas de RDN, alteración, interrupción, daño financiero, número de
personas afectadas o éxito del engaño. El actor permanece desconocido. La
inclusión registra el intento documentado, no un compromiso consumado.

## Fuentes históricas asignadas

Los hallazgos siguientes se reutilizan desde la auditoría histórica de la fila
122, inspeccionada el 1 de septiembre de 2026. Esta revisión no reclama una
nueva visita, acceso fresco, corroboración de pago ni repetición de esa
investigación.

### `audit-src-rdn-whatsapp-phishing-2023-07-21-1` — IPYS / Voces del Sur

- URL canónica: <https://vocesdelsurunidas.org/incidentes/medios-de-comunicacion-fueron-victimas-de-suplantacion-de-identidad-a-traves-de-whatsapp/>
- La página retrospectiva, fechada en Caracas el 23 de agosto (JSON-LD
  `2023-08-24T04:01:00Z`), identifica el aviso de RDN del 21 de julio y
  describe solicitudes de información o códigos por personas que usaban
  identidades de medios.
- Es la fuente de síntesis principal para este corte y sustenta la fecha de
  alerta de RDN, el carácter reportado del intento y el modo de suplantación.
  Las inspecciones históricas incluyeron la página, los posts embebidos y las
  imágenes sustantivas del artículo.
- Sus referencias a pérdida de cuentas son contexto general del modus
  operandi, no un resultado atribuido a RDN. No ofrece entrega de código,
  takeover, registros, telemetría, número de destinatarios, datos obtenidos,
  acceso a RDN ni identidad del llamante. Es una síntesis, no cuatro
  confirmaciones independientes de los cortes del padre.

**Veredicto:** soporte primario/adyacente de la alerta y del intento de RDN,
con límites medios; no confirma el éxito ni el impacto técnico.

### `audit-row122-ipys-x-1691953755669901803` — post exacto de IPYS

- URL canónica: <https://x.com/ipysvenezuela/status/1691953755669901803>
- La tarjeta exacta de `@ipysvenezuela`, publicada el
  `2023-08-16T23:23:04Z`, nombra a RDN entre los medios que reportaron
  suplantación por WhatsApp por personas desconocidas.
- Sirve como procedencia contemporánea de que RDN fue uno de los medios
  nombrados por IPYS y como contexto de la denuncia. No se usa para fechar el
  intento de RDN: el post no da la fecha del corte de 21 de julio.
- Pertenece a la misma familia de fuente IPYS y no es corroboración
  independiente. No demuestra llamadas o mensajes exitosos, entrega de
  códigos, takeover, acceso técnico, datos, cantidad de usuarios ni operador.
  La tarjeta y sus imágenes fueron inspeccionadas en la auditoría histórica;
  el estado HTTP no se trató como verificación.

**Veredicto:** contexto/procedencia de fuente, soporte parcial de que RDN fue
nombrada; no prueba la fecha ni el resultado del intento.

## Guardas de adjudicación

- Mantener un único evento RDN del 21 de julio, separado de los tres cortes
  posteriores del padre.
- Conservar `official_date: null` y `official: false`; no inventar una
  declaración directa de RDN ni un timestamp de primer contacto a partir de la
  retrospectiva.
- Mantener desconocidos el actor, los destinatarios, el código entregado, la
  toma de cuenta, los datos, el acceso a sistemas y cualquier pérdida.
- No convertir las menciones de IPYS a VAM o Noticia y Punto en hijos, no crear
  una campaña común y no atribuir el patrón a una operación.
- Esta propuesta no inserta, actualiza, elimina, fusiona ni reasigna registros;
  Root adjudica el estado y cualquier implementación autorizada por separado.
