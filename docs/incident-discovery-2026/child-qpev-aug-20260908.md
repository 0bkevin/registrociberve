# QPEV — revisión del hijo del 16 de agosto de 2023

## Alcance y decisión para Root

Esta revisión cubre únicamente el corte de Qué Pasa En Venezuela (QPEV) del
registro agregado `rdn-whatsapp-phishing-2023-07-21`. El hijo propuesto es
`qpev-whatsapp-impersonation-2023-08-16`; no modifica el padre, reasigna
fuentes ni ejecuta DML.

**Propuesta: `included / registry_criteria_met` como intento reportado de
phishing y suplantación por WhatsApp, con confianza alta para la alerta
fechada.** El post oficial de QPEV documenta que un número/perfil no afiliado
usaba la identidad del medio y llamaba a usuarios. La frase del post sobre
“hackear” expresa el propósito advertido, no un resultado: no muestra entrega
de un código, toma de cuenta, acceso técnico, fuga de datos, pérdida
financiera, número de destinatarios ni operador.

| Campo | Valor propuesto |
|---|---|
| `id` | `qpev-whatsapp-impersonation-2023-08-16` |
| `parent_id` | `rdn-whatsapp-phishing-2023-07-21` |
| `victim_id` | `victim-qpev` — Qué Pasa En Venezuela (QPEV) |
| `date` | `2023-08-16` — fecha exacta de la alerta pública/reporte; no fecha medida de la primera llamada |
| `report_date` | `2023-08-16` |
| `official_date` | `2023-08-16` — post de primera parte a las 15:34:09 UTC |
| `date_confidence` | `high` |
| `category` / `subcategory` | `fraud` / `phishing` |
| `class_source_id` | `audit-row122-qpev-x-1691835745034523006` |
| `status` | `included` |
| `official` | `true` |

## Descripción atómica

El 16 de agosto de 2023, QPEV alertó que un número o perfil no afiliado usaba
la identidad del medio y estaba llamando a usuarios, y pidió tomar
precauciones. La evidencia sustenta un intento reportado de ingeniería social,
phishing y suplantación de identidad. El post exacto no demuestra que se
entregara un código, que se tomara una cuenta o que hubiera acceso técnico;
tampoco identifica al responsable ni cuantifica a los usuarios contactados.

Este hijo no incluye los reportes de RDN del 21 de julio, Correo del Caroní y
Radio Fe y Alegría Noticias del 14 de agosto, ni convierte la similitud del
método en una campaña u operador común. Las menciones de Venezuela Al Minuto y
Noticia y Punto en la publicación de IPYS están fuera del grafo resuelto.

## Fechas, clasificación e impacto

La fecha `2023-08-16` es la del aviso público de QPEV. El timestamp exacto del
post es `2023-08-16T15:34:09Z`; se conserva como procedencia de la alerta, no
como una medición del inicio de las llamadas. `report_date` y `official_date`
representan esa publicación de primera parte.

La clasificación es `fraud / phishing` y el vector fuente-calificado es
`impersonation_spoofing`: uso de la identidad de QPEV para llamar a usuarios.
No se infieren protocolo, credenciales comprometidas, entrega de códigos,
malware, explotación, toma de cuenta ni intrusión en sistemas.

El impacto registrado es audiencia/usuarios objetivo y el intento de
ingeniería social. Permanecen desconocidos o no establecidos el éxito del
engaño, código entregado, cuentas tomadas, acceso técnico, datos obtenidos o
expuestos, interrupción, personas afectadas, pérdida financiera, operador y
telemetría.

## Fuentes históricas asignadas

Se trasladan únicamente los hallazgos de la auditoría histórica de la fila
122, inspeccionada el 1 de septiembre de 2026. No se hizo navegación nueva,
repetición de auditoría, investigación pagada, DML, inserción, despliegue ni
escritura de producción para este paquete.

| Fuente | Soporte acotado | Propósito y límites |
|---|---|---|
| `audit-row122-qpev-x-1691835745034523006` — [post exacto de QPEV](https://x.com/QPEV_/status/1691835745034523006) | QPEV advierte que un número/perfil no afiliado usaba la identidad del medio y estaba llamando a usuarios; solicita precaución. La tarjeta exacta, texto, timestamp `15:34:09 UTC` y captura del perfil de WhatsApp fueron inspeccionados históricamente. | `primary`, alta para el aviso de primera parte. “Llamar para hackear” es lenguaje de propósito/advertencia y no prueba código entregado, takeover, acceso técnico, datos, conteo de usuarios ni operador. |
| `audit-src-rdn-whatsapp-phishing-2023-07-21-1` — [síntesis IPYS/Voces del Sur](https://vocesdelsurunidas.org/incidentes/medios-de-comunicacion-fueron-victimas-de-suplantacion-de-identidad-a-traves-de-whatsapp/) | La síntesis identifica el aviso de QPEV del 16 de agosto y describe el uso de identidades de medios para solicitar códigos o información. | `corroborating`, pero dependiente de reportes de víctimas y no confirmación técnica independiente. El lenguaje general sobre pérdida de cuentas es contexto de modus operandi, no resultado de QPEV; no establece entrega, toma de cuenta, acceso, datos, destinatarios ni actor. |
| `audit-row122-ipys-x-1691953755669901803` — [post exacto de IPYS](https://x.com/ipysvenezuela/status/1691953755669901803) | La tarjeta de IPYS del 16 de agosto nombra a QPEV entre los medios que reportaron suplantación por WhatsApp por personas desconocidas. | `context`, misma familia IPYS. Su hora `23:23:04 UTC` aporta procedencia del nombramiento, no una fecha anterior de llamadas ni prueba de éxito; no es corroboración independiente y no establece códigos entregados, takeover, acceso técnico, datos ni operador. |

La fuente `audit-row122-qpev-x-1691835745034523006` es el
`class_source_id` por ser la advertencia directa y específica de QPEV. Las
otras dos fuentes conservan síntesis/procedencia histórica y no deben contarse
como confirmaciones independientes ni como prueba de una operación común.

## Guardas de adjudicación

- Mantener el hijo como un intento reportado incluido, no como compromiso
  consumado.
- Conservar `date_confidence: high` para la fecha exacta del aviso, sin
  reconstruir el inicio real de las llamadas.
- Mantener desconocidos el actor, destinatarios, código entregado, toma de
  cuenta, acceso a sistemas, datos, duración, pérdida financiera y éxito.
- Conservar el padre como artefacto agregado hasta validar los cuatro hijos;
  este paquete por sí solo no cambia su estado.
- No crear otro hijo para una supuesta campaña, para publicaciones posteriores
  ni para VAM/Noticia y Punto.
