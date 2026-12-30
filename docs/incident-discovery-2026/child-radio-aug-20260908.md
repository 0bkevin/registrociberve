# Radio Fe y Alegría Noticias — revisión del hijo del 14 de agosto de 2023

## Decisión propuesta para Root

Esta revisión cubre únicamente el corte de Radio Fe y Alegría Noticias del
registro agregado `rdn-whatsapp-phishing-2023-07-21`. El identificador del
hijo es una propuesta documental; no crea el hijo, no modifica el padre, no
mueve fuentes y no ejecuta DML.

**Propuesta: `included / registry_criteria_met` como intento reportado de
phishing y suplantación por WhatsApp, con confianza media para la fecha
específica.** La auditoría histórica permite registrar que IPYS atribuyó a
Radio Fe y Alegría Noticias un reporte del 14 de agosto sobre llamadas que
usaban la identidad del medio para solicitar códigos o información. No permite
afirmar entrega de códigos, toma de una cuenta, acceso técnico, fuga de datos,
pérdida financiera o un operador identificado.

| Campo | Valor propuesto |
|---|---|
| `id` | `radio-fe-alegria-whatsapp-impersonation-2023-08-14` |
| `parent_id` | `rdn-whatsapp-phishing-2023-07-21` |
| `victim_id` | `victim-radio-fe-alegria-noticias` — Radio Fe y Alegría Noticias |
| `date` / `report_date` | `2023-08-14` — fecha reportada de la alerta o de los intentos; no fecha medida del primer contacto |
| `official_date` | `null` |
| `date_confidence` | `medium`: IPYS da el 14 de agosto para el reporte de Radio, pero la fuente directa conservada es una publicación posterior |
| `category` / `subcategory` | `fraud` / `phishing` |
| vector calificado | `impersonation_spoofing` — suplantación de identidad en WhatsApp para solicitar códigos o información |
| `class_source_id` | `audit-src-rdn-whatsapp-phishing-2023-07-21-1` |
| `status` | `included` |
| `official` | `false`: la publicación first-party de 8 de septiembre es posterior y no convierte el corte del 14 de agosto en una declaración oficial contemporánea |

## Alcance atómico

El hijo representa solamente el reporte atribuido a Radio Fe y Alegría
Noticias del **14 de agosto de 2023**. Según la síntesis de IPYS/Voces del
Sur, personas desconocidas usaban la identidad de medios para llamar por
WhatsApp y pedir códigos o información. Eso sustenta, con lenguaje calificado,
la modalidad de phishing y el vector `impersonation_spoofing`.

La fecha es una fecha de reporte o alerta de intentos (`disclosure`), no una
fecha observada del primer mensaje o llamada. No se reconstruyen hora de
inicio, duración, cantidad de destinatarios, entrega de códigos o toma de
cuentas.

Los otros cortes del padre —RDN del 21 de julio, Correo del Caroní del 14 de
agosto y QPEV del 16 de agosto— no se copian en este hijo. Una técnica similar
no demuestra una operación o un operador común. Venezuela Al Minuto y Noticia
y Punto, mencionados por IPYS fuera de este grafo, tampoco son víctimas de
este hijo.

## Clasificación, vector e impacto

La clasificación primaria propuesta es `fraud / phishing`. El vector
específico es `impersonation_spoofing`: uso de la identidad de Radio Fe y
Alegría Noticias para solicitar códigos o información por WhatsApp. No se
infiere protocolo, cuenta concreta, credenciales entregadas, malware,
explotación ni acceso a sistemas del medio.

El impacto permitido es un intento reportado dirigido a usuarios o audiencia.
No hay confirmación de entrega de códigos, toma de cuentas, acceso técnico,
datos obtenidos o expuestos, interrupción, pérdida financiera, número de
personas afectadas o éxito del engaño. El actor permanece desconocido. La
inclusión registra la tentativa documentada, no un compromiso consumado.

## Fuentes históricas asignadas

Se reutilizan únicamente las tres filas de auditoría indicadas abajo. La
inspección histórica de página, posts e imágenes se realizó el **1 de
septiembre de 2026**; esta revisión no reclama una nueva visita, acceso fresco,
corroboración de pago ni repetición de investigación.

### `audit-src-rdn-whatsapp-phishing-2023-07-21-1` — IPYS / Voces del Sur

- URL canónica: <https://vocesdelsurunidas.org/incidentes/medios-de-comunicacion-fueron-victimas-de-suplantacion-de-identidad-a-traves-de-whatsapp/>.
- La página, fechada en Caracas el 23 de agosto (JSON-LD
  `2023-08-24T04:01:00Z`), identifica el reporte de Radio Fe y Alegría del 14
  de agosto y describe solicitudes de códigos o información mediante la
  identidad de medios.
- Es la fuente de síntesis principal para este corte y sustenta la fecha
  reportada, el carácter de intento y la modalidad de suplantación.
- No es una fuente directa contemporánea de Radio para esa fecha ni aporta
  telemetría, entrega de código, takeover, registros, cantidad de usuarios,
  datos obtenidos o identidad del llamante. El lenguaje general sobre pérdida
  de cuentas es contexto del modus operandi, no resultado de este caso.

**Veredicto:** soporte primario-adyacente de la alerta del 14 de agosto, con
confianza media para la fecha específica; no confirma éxito ni impacto técnico.

### `audit-row122-ipys-x-1691953755669901803` — post exacto de IPYS

- URL canónica: <https://x.com/ipysvenezuela/status/1691953755669901803>.
- La tarjeta exacta de `@ipysvenezuela`, publicada el
  `2023-08-16T23:23:04Z`, nombra a Radio Fe y Alegría entre los medios que
  denunciaron suplantación por WhatsApp por personas desconocidas.
- Se conserva como contexto de procedencia de la publicación posterior y de
  la inclusión de Radio en el conjunto nombrado por IPYS.
- Pertenece a la misma familia IPYS que la síntesis principal. No prueba la
  fecha del **14 de agosto**, no es corroboración independiente y no demuestra
  llamadas exitosas, entrega de códigos, toma de cuentas, acceso técnico,
  datos, cantidad de usuarios u operador. El estado HTTP no se trató como
  verificación; la tarjeta e imágenes sólo se llevan adelante desde la
  inspección histórica.

**Veredicto:** contexto/procedencia; no prueba independiente del corte del 14
de agosto.

### `audit-row122-radio-20230908` — artículo first-party posterior

- URL canónica: <https://www.radiofeyalegrianoticias.com/no-caiga-en-estafa-radio-fe-y-alegria-no-esta-solicitando-codigos-de-whatsapp/>.
- El artículo de Radio Fe y Alegría Noticias, publicado el
  `2023-09-08T18:40:00Z`, confirma nuevos reportes de llamadas que solicitaban
  códigos, el uso del logo de la red y la negación oficial del medio.
- Es contexto first-party de recurrencia posterior y de la postura del medio;
  no se usa para fechar el corte del 14 de agosto.
- La publicación posterior no demuestra que las llamadas de agosto hubieran
  entregado códigos, tomado cuentas o accedido a sistemas, ni que fueran la
  misma operación. Tampoco identifica operador, cantidad de destinatarios,
  datos afectados o duración.

**Veredicto:** contexto posterior únicamente; no corroboración de la fecha del
14 de agosto, del éxito ni de un operador común.

## Guardas de adjudicación

- Mantener un único evento de Radio del 14 de agosto, separado de los otros
  cortes del registro agregado.
- Conservar `official_date: null` y `official: false`; la negativa first-party
  de septiembre es posterior y no debe convertirse en fecha oficial del
  evento de agosto.
- Mantener desconocidos el actor, los destinatarios, los códigos entregados,
  la toma de cuenta, los datos, el acceso a sistemas y cualquier pérdida.
- No convertir el post de IPYS del 16 de agosto ni el artículo de Radio del 8
  de septiembre en prueba independiente del 14 de agosto. No usar ninguno
  para atribuir una operación común.
- No añadir a Venezuela Al Minuto o Noticia y Punto ni crear un hijo de
  campaña.
- Este paquete no inserta, actualiza, elimina, fusiona ni reasigna registros o
  fuentes; Root adjudica el estado y cualquier implementación autorizada por
  separado.
