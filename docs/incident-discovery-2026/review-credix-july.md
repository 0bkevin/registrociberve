# Revisión individual: alerta de VECERT sobre Credix (29 de julio de 2026)

**Disposición vigente de Root: HOLD / posible duplicado, no duplicado probado.**
No insertar ni anexar a la fila anterior sin recuperar la fuente de julio y
resolver la relación entre los reclamos. Ver la reconciliación final.

Paquete de admisión individual. Revisión realizada el **2026-09-08** por
`/root/review_credix_july`, Luna/xhigh. El selector Fast no estuvo expuesto y no
se hace una atestación de Fast. No hubo escrituras en la base de datos, descarga
de archivos o muestras, identificación de personas, prueba de credenciales,
sondeo de sistemas, inicio de sesión en foros ni contacto con las entidades.
El actor se conserva como `W****W` exactamente como fue suministrado; no se
intenta resolver la identidad.

## Asignación y disposición

- **Clave candidata:** `credix-vecert-2026-07-29-40000-wmasked`.
- **ID estable propuesto:** ninguno nuevo. Si el reclamo se conserva, debe
  vincularse como una observación posterior no verificada del incidente existente
  `W-il9FSVwlPWd8kJoAUUm`, no como una fila nueva.
- **Propietario individual y fecha:** `/root/review_credix_july`, Luna/xhigh;
  2026-09-08.
- **Veredicto propuesto:** **`duplicate` / hold editorial**. El objetivo,
  categorías de datos y escala reclamada solapan de forma material el registro
  Credix existente, pero el alerta de julio no tiene URL/ID exacto ni pudo
  inspeccionarse. No se debe crear un incidente separado. Si Root recupera un
  post que pruebe un evento distinto, puede reabrir la decisión; el cambio de
  fecha o de actor enmascarado por sí solo no lo prueba.
- **Root review:** terminada; HOLD con relación no resuelta, sin asociación
  automática con `W-il9FSVwlPWd8kJoAUUm`, 2026-09-08; ver decisión final.
- **Database action:** none.

La disposición es una decisión de deduplicación y conservación prudente, no una
confirmación de que Credix fue comprometida. La alerta suministrada puede
describir una ampliación, republicación o reclamo distinto, pero con la evidencia
actual no es posible escoger entre esas hipótesis ni convertirla en un evento
separado.

## Evento y alcance

### Título y descripción propuestos

**Título:** *VECERT habría alertado sobre la supuesta venta de unos 40.000
registros de clientes de Credix; fuente exacta no recuperada (29 de julio de
2026)*.

**Descripción:** Según la descripción suministrada al revisor, un alerta de
VECERT fechado el 29 de julio de 2026 habría atribuido a `W****W` la oferta de
aproximadamente 40.000 registros de clientes de Credix en Venezuela, con campos
aparentes de identidad, contacto, domicilio, profesión, ingresos,
precalificación y verificación. No se proporcionó el URL/ID del post, captura,
ficha de VECERT, URL del foro o archivo. La búsqueda acotada no recuperó el
alerta exacto ni una corroboración independiente de julio. Los reclamos públicos
de febrero y abril de BaphyHack ya están representados en
`W-il9FSVwlPWd8kJoAUUm`; no se estableció que el reclamo de julio sea un tercer
conjunto, una ampliación o una republicación de esos materiales.

### Entidad, país y conexión venezolana

- **Entidad/alias:** Credix, `credix.net`; el sitio oficial describe el servicio
  como conectado a clientes Fibex y ubica Credix en Valencia, Venezuela.
- **Relación:** el registro existente describe a Credix como servicio de crédito
  venezolano vinculado a Fibex Telecom. La relación corporativa o técnica de
  cualquier muestra alegada con un sistema específico no está demostrada.
- **Qué estaría afectado:** sólo se alega un conjunto de datos de clientes. No
  hay base para afirmar que se comprometió una base concreta, portal, API,
  cuenta, proveedor o infraestructura de Credix/Fibex.

### Fechas y cronología

| Fecha | Tipo | Hecho respaldado | Límite |
|---|---|---|---|
| **2026-07-29 (suministrada)** | publicación alegada | La persona solicitante describe un alerta de VECERT con esa fecha | No hay URL, ID, captura ni post visible; no se verifica la publicación |
| Desconocida | supuesto acceso/venta | La descripción dice que W****W habría vendido unos 40.000 registros | No se conoce fecha de intrusión, acceso, copia, exfiltración o venta |
| **2026-02-26** | publicación previa | El registro `W-il9FSVwlPWd8kJoAUUm` conserva un post visible de BaphyHack sobre más de 16.000 usuarios | Es una publicación anterior, no prueba relación con julio |
| **2026-04-17** | publicación previa | El mismo registro conserva un hilo de DarkForums que afirma 44.548 filas y 12,12 MB | Es otro reclamo público; no se probó que sea el mismo corpus ni que sea julio |

El 29 de julio se conserva únicamente como fecha reclamada de divulgación. No se
debe usar como fecha del incidente ni actualizar el `primary_timeline_date` del
registro existente sin evidencia adicional.

### Tipo, vector, impacto y atribución

- **Tipo candidato:** reclamo de acceso no autorizado y exposición/venta de
  información personal, potencialmente dentro del alcance. No es una denuncia de
  copyright, moderación, suspensión, takedown o enforcement de plataforma.
- **Vector:** desconocido. No hay vulnerabilidad, credencial, sistema de origen,
  método de adquisición, telemetría o informe forense.
- **Impacto:** `~40.000 registros` y las categorías identidad, contacto,
  domicilio, profesión, ingresos, precalificación y verificación son **claims**
  suministrados. No se registran como recuento validado de filas o personas,
  ni como prueba de que los campos correspondan a clientes reales. No se
  reproducen valores personales.
- **Atribución:** `W****W` es sólo una etiqueta enmascarada de la descripción
  suministrada. No se vincula con BaphyHack, con una cuenta concreta ni con una
  identidad real. No se agrega un actor nuevo.
- **Disponibilidad, integridad, confidencialidad y dinero:** desconocidos. La
  alegación de venta no prueba exfiltración, autenticidad, vigencia de tokens,
  daño financiero, indisponibilidad o afectación de servicios.

### Preguntas abiertas

1. ¿Cuál es el URL/ID exacto de X o del registro de VECERT y se puede leer el
   cuerpo completo y sus medios?
2. ¿VECERT nombró literalmente a W****W o el nombre fue transformado por la
   persona solicitante?
3. ¿Los 40.000 son filas, personas, clientes o una cifra redondeada del mismo
   material de 44.548 filas de abril?
4. ¿El alerta enlazó un hilo de foro, una muestra, un hash o una ficha de
   monitor? Ninguno fue recuperado.
5. ¿Existe respuesta de Credix/Fibex, análisis forense o corroboración
   independiente contemporánea?

### Por qué entra en la revisión, y qué sostiene el alcance

La señal nombra una entidad venezolana, una fecha de divulgación dentro de la
ventana de búsqueda, una actividad supuestamente maliciosa (venta/exposición de
datos) y categorías concretas. Eso basta para revisar una señal potencialmente
in-scope, no para admitir una nueva intrusión. La única actividad maliciosa
descripta es una alegación de publicación/venta; la fuente exacta que la habría
publicado no está disponible. No se infiere ataque a partir de una pérdida de
acceso o de la mera existencia de una cuenta de monitoreo.

## Comprobación de duplicados contra los 360 registros

Se hizo una comparación de solo lectura contra el contenedor
`registrociberve-incident-audit`, base `incident_audit_reviewed`, el 2026-09-08.
La consulta contó **360 incidentes, 1.411 fuentes, 352 incluidos, 2 pendientes y
6 excluidos**. Se buscaron en títulos, descripciones, víctimas, atacantes y
fuentes los términos `Credix`, `credix.net`, `Fibex`, `fibextelecom`,
`BaphyHack`, `40.000`, `40000`, `44.548`, `44548`, `W****W`, `DarkForums` y las
URLs conocidas. No se hizo DML.

Resultados relevantes:

| Registro | Coincidencia y diferencia |
|---|---|
| **`W-il9FSVwlPWd8kJoAUUm`** (included) | Coincidencia directa: Credix/`credix.net`, BaphyHack, post X del 26 de febrero con más de 16.000 usuarios y hilo DarkForums del 17 de abril con 44.548 filas/12,12 MB y campos personales/crediticios aparentes. Es el duplicado más próximo y contiene ya las limitaciones de autenticidad, procedencia, corpus, vector y relación entre ambos posts. |
| **`6T_CEZzPTyxVobEqPg5kS`** (included) | Fibex Telecom/SmartOLT, publicación del 7 de abril. La empresa confirmó acceso de lectura limitado a un panel de terceros; es otro sistema, otra publicación y otro reclamo. La relación empresarial no fusiona el alerta Credix ni prueba que ambos hechos sean uno. |
| **`L5V1o_pVhQ9HJAgiZQbJp`** (included) | Otro reclamo de BaphyHack sobre SmartBuy del 16 de abril, con otra víctima y campos de empleados. No es Credix ni evidencia de julio. |

La consulta de víctimas devolvió Credix y Corporación Fibex Telecom como las
coincidencias materiales; la consulta de atacantes/fuentes devolvió sólo las
filas BaphyHack de Credix y SmartBuy. No apareció una fila, víctima, atacante o
fuente con `W****W` o una URL de VECERT que permita crear un candidato separado.

El hecho de que el alerta suministrado use una fecha posterior, una cifra de
unos 40.000 y un actor enmascarado diferente no demuestra separación. La
recomendación es mantenerlo en hold como posible actualización/variante del
registro Credix, sin cambiar la descripción existente y sin insertar una nueva
fila.

## Revisiones individuales de fuentes

### `credix-jul-s1-user-alert` — alerta de VECERT descrito por la persona solicitante

- **URL canónica:** ninguno proporcionado. El aviso fue descrito sin URL, ID,
  captura o enlace al foro.
- **Identidad/calidad:** VECERT Analyzer (`@VECERTRadar`) sería una cuenta de
  monitoreo/CTI, fuente primaria para su propio post si se recuperara, pero
  secundaria para el supuesto material subyacente. La identidad del publicador
  no se pudo verificar para este alerta concreto.
- **Fecha:** 2026-07-29, según la solicitud; fecha del supuesto acceso/venta:
  desconocida. Acceso/revisión: 2026-09-08.
- **Método:** se conservó la descripción suministrada, se ejecutaron 12
  búsquedas web acotadas y se abrió el perfil de VECERT en un navegador real.
  No se usó un snippet como prueba del post.
- **Contenido y soporte real:** la descripción suministrada dice “unos 40.000”
  registros de clientes de Credix, W****W y campos de identidad, contacto,
  domicilio, profesión, ingresos, precalificación y verificación. Esto sólo
  documenta lo que se afirmó al revisor; no prueba que VECERT lo publicara.
- **Limitaciones/corroboración:** no hay artefacto original, URL exacta, fecha
  visible, cuenta/post visible, medio, ficha de VECERT, enlace de foro, muestra,
  hash, respuesta del afectado o análisis independiente. No se halló
  corroboración específica de julio.
- **Resultado X/browser:** **unavailable para el post exacto**; sin ID no fue
  posible abrir una tarjeta concreta. El perfil de la cuenta sí se renderizó,
  pero eso no verifica este alerta.
- **Veredicto de fuente:** **unavailable** para la publicación y el incidente;
  sólo existe como lead suministrado.

### `credix-jul-s2-vecert-profile` — perfil público de VECERT Analyzer

- **URL canónica:** https://x.com/VECERTRadar
- **Identidad/calidad:** VECERT Analyzer, `@VECERTRadar`, perfil que se describe
  como empresa de ciberseguridad/CTI y enlaza `analyzer.vecert.io`. Fuente
  primaria para la identidad y las publicaciones visibles del perfil; no es una
  confirmación de cualquier reclamo de terceros.
- **Fecha y método:** abierto en Chromium real el 2026-09-08, en una pestaña
  propia `tab_t` con `reuseExistingTab:false` y `open:false`. El perfil mostró
  cuenta, descripción y publicaciones actuales; la consulta X específica
  `from:VECERTRadar Credix` redirigió al flujo de inicio de sesión.
- **Contenido que respalda:** el perfil existe y la cuenta publica alertas CTI.
  En el contenido visible aparecieron alertas recientes de otros objetivos,
  incluida una de Cultura venezolana, pero **no** el alerta Credix de julio.
  La ausencia en esa vista no prueba que el post no exista.
- **Limitaciones/corroboración:** la sesión sin autenticación no permitió buscar
  el historial de julio ni recuperar un ID. No se hizo login ni se evadió la
  pantalla de X.
- **Resultado X/browser:** cuenta y perfil visibles; post Credix de julio,
  texto, fecha y medios: **unavailable**.
- **Veredicto de fuente:** **supports** identidad de la cuenta únicamente;
  irrelevant para probar el alerta Credix.

### `credix-jul-s3-vecert-forums` — índice de VECERT no inspeccionable

- **URL canónica:** https://analyzer.vecert.io/forums
- **Identidad/calidad:** sitio de VECERT que podría contener fichas primarias de
  alertas, pero no fue accesible.
- **Fecha y método:** abierto una vez en navegador real el 2026-09-08 en la
  pestaña propia `tab_v`, con `reuseExistingTab:false` y `open:false`. El título
  visible fue **“Just a moment…”**, correspondiente al desafío de Cloudflare;
  el snapshot no se pudo completar.
- **Contenido y soporte:** ninguno. No apareció una ficha Credix, fecha, actor,
  cifra, URL de foro o ID.
- **Limitaciones/corroboración:** no se reintentó en bucle, no se sorteó el
  desafío, no se usaron credenciales, no se hizo probing y no se descargó nada.
- **Resultado X/browser:** no aplica; es un sitio web, no X.
- **Veredicto de fuente:** **unavailable**; no debe tratarse como corroboración.

### `credix-jul-s4-telecom360-april-context` — cobertura de Telecomunicaciones360

- **URL canónica:** https://telecomunicaciones360.com/2026/04/16/dia-negro-para-venezuela-en-hackeos-vecert-filtra-ataques-a-banca-publica-instituciones-y-empresas-privadas/
- **Identidad/calidad:** Telecomunicaciones360, artículo de William Peña; fuente
  secundaria de medios. Publicado el **2026-04-16**; abierto con lector web el
  2026-09-08.
- **Contenido y soporte:** el artículo dice que VECERT informó una “brecha” en
  Credix y que aparentemente se obtuvieron unos 12 MB con 44.548 líneas. Esto
  coincide con el reclamo de abril ya conservado en `W-il9FSVwlPWd8kJoAUUm` y
  respalda que ese reclamo circuló públicamente.
- **Limitaciones/contradicciones:** es anterior al 29 de julio, no identifica
  W****W, no aporta un post de VECERT, muestra, archivo, forense, respuesta de
  Credix/Fibex ni prueba de compromiso. Sus cifras son derivadas del ecosistema
  VECERT/DarkForums, no independencia frente al reclamo. La frase “brecha
  superada” no se interpreta como confirmación o remediación verificada.
- **Corroboración:** enlaza de forma contextual con la misma narrativa de abril;
  no corrobora el alerta de julio. El hilo DarkForums del registro existente es
  la fuente primaria del reclamo de 44.548, no una prueba de julio.
- **Resultado X/browser:** no aplica; el artículo menciona X pero no contiene
  el post exacto de julio.
- **Veredicto de fuente:** **partial support** para la circulación del reclamo
  anterior; **irrelevant** para establecer un evento separado en julio.

### `credix-jul-s5-existing-x-february` — post primario anterior de BaphyHack

- **URL canónica:** https://x.com/BaphyHack/status/2027182621353005527
- **Identidad/calidad:** Baphy Hack / `@BaphyHack`; fuente primaria del texto que
  la cuenta publicó, secundaria para el origen real de los datos.
- **Fecha y acceso:** el registro existente conserva la hora exacta de la
  publicación como 00:42 UTC del 27 de febrero, equivalente a 20:42 VET del 26
  de febrero de 2026. La URL exacta se abrió en una pestaña Chromium propia
  (`tab_w`) el 2026-09-08; el título del documento renderizó el texto de venta de
  Credix y “+16k users”. La auditoría previa inspeccionó el cuerpo completo y
  sus tres medios originales.
- **Contenido que respalda:** venta atribuida a Credix Venezuela, más de 16.000
  usuarios y categorías aparentes de nombres, documentos, fecha de nacimiento,
  domicilio y algunas fotografías de identificación. Una imagen mostró una
  tabla aparente y otra el contador 16297, según la ficha de auditoría.
- **Limitaciones/corroboración:** prueba lo que BaphyHack publicó, no
  autenticidad, procedencia, número de personas, integridad ni adquisición. No
  menciona el alerta de julio ni W****W. No se copiaron valores personales.
- **Resultado X/browser:** el título y la cuenta/post exactos fueron visibles en
  la navegación; el cuerpo/medios completos quedan respaldados por la captura
  de la auditoría existente. No es el post candidato de julio.
- **Veredicto de fuente:** **supports** un reclamo anterior; **partial** para
  cualquier relación con julio. Es evidencia de duplicación/contexto, no de un
  nuevo incidente.

### `credix-jul-s6-existing-darkforums-april` — hilo primario anterior

- **URL canónica:** https://darkforums.as/Thread-credix-net-Fibextelecom-credit-service-Data-leak-44548-rows-Venezuela
- **Identidad/calidad:** DarkForums / BaphyHack; fuente primaria del contenido
  publicado en el hilo, aunque no prueba la procedencia del supuesto corpus.
- **Fecha y acceso:** timestamp visible del hilo **2026-04-17, 04:42** (zona no
  indicada; modificado 23:34). La auditoría existente recuperó las cuatro
  páginas, respuestas y la única imagen mediante Firecrawl autenticado el
  2026-09-04; este revisor no inició sesión ni descargó archivos.
- **Contenido que respalda:** el hilo afirma 44.548 filas y 12,12 MB y muestra
  categorías aparentes de identidad, contacto, domicilio, ocupación,
  estimaciones socioeconómicas, precalificación crediticia, tokens de
  verificación y campos de cliente Fibex. También dice que no publica las
  fotografías de identificación en Base64.
- **Limitaciones/corroboración:** las muestras prueban la apariencia del texto
  publicado, no autenticidad, origen, escala, personas afectadas, acceso,
  exfiltración o vector. No establece relación con los supuestos 40.000 de
  julio. El foro no se reabrió ni se contactó al autor.
- **Resultado X/browser:** no aplica; es un foro.
- **Veredicto de fuente:** **supports** el reclamo de abril ya registrado;
  **partial** para una posible relación con julio y no evidencia un incidente
  separado.

### `credix-jul-s7-official-identity` — sitio oficial de Credix

- **URL canónica:** https://credix.net/
- **Identidad/calidad:** Credix, fuente primaria oficial para identidad,
  relación comercial declarada y ubicación, no para un incidente.
- **Fecha y método:** abierto con lector web el 2026-09-08. La página describe
  Credix como servicio que conecta clientes Fibex, ofrece líneas de crédito y
  ubica su atención en Valencia, Venezuela.
- **Contenido y soporte:** corrobora la entidad, el dominio y la conexión
  venezolana/Fibex que hacen que el candidato tenga alcance geográfico plausible.
  No menciona filtración, venta de datos, julio, VECERT, BaphyHack o respuesta
  de seguridad.
- **Limitaciones/corroboración:** una página comercial no establece que los
  datos alegados pertenezcan a Credix ni que haya ocurrido un acceso. No se
  halló comunicado de seguridad oficial en la búsqueda acotada.
- **Resultado X/browser:** no aplica.
- **Veredicto de fuente:** **supports** identidad y conexión venezolana;
  **irrelevant** para la ocurrencia o escala del supuesto ataque.

### `credix-jul-s8-existing-reddit` — URL Reddit ya asociada al registro Credix

- **URL canónica:** https://www.reddit.com/r/dev_venezuela/comments/1so1f76/la_ciberseguridad_es_totalmente_nula_en_venezuela/
- **Identidad/calidad:** Reddit / `r/dev_venezuela`; fuente secundaria/contextual
  potencial, no fuente oficial de Credix.
- **Fecha y acceso:** la auditoría existente comprobó `www.reddit.com` y
  `old.reddit.com` el 2026-09-04 en Chromium; ambos devolvieron bloqueo de red
  HTTP 403 y no renderizaron cuerpo, cuenta, fecha o medios. Firecrawl rechazó
  Reddit.
- **Contenido y soporte:** ninguno inspeccionable. No respalda Credix, 40.000,
  VECERT, julio ni los posts anteriores.
- **Limitaciones/corroboración:** metadatos de snippets históricos no son
  reproducibles y no se aceptan como evidencia. No se reintentó ni se usó el
  bloqueo como prueba de ausencia.
- **Resultado X/browser:** no aplica.
- **Veredicto de fuente:** **unavailable/irrelevant**; conservar sólo como
  provenance de la fila existente, no como corroboración.

## Búsqueda focalizada y resultados negativos

Se hicieron 12 consultas web, dentro del límite solicitado, el 2026-09-08:

1. `VECERT Credix July 29 2026 40,000 records W Venezuela`
2. `site:x.com/VECERTRadar Credix 40000 July 29 2026`
3. `site:analyzer.vecert.io Credix 40,000 W****W`
4. `"40,000" Credix Venezuela W****W`
5. `"Credix" "VECERT" 2026`
6. `"Credix" "40.000" datos Venezuela julio 2026`
7. `"Credix Venezuela" "prequalified" leak`
8. `"Credix" "verified" "income" Venezuela data leak`
9. `site:x.com/VECERTRadar/status "Credix" "Jul"`
10. `site:x.com/VECERTRadar/status "Credix" "40"`
11. `site:telecomunicaciones360.com Credix julio 2026 VECERT`
12. `"Credix" "W" "VECERT" Venezuela`

Los resultados sustantivos fueron el artículo de Telecomunicaciones360 del 16
de abril, el sitio oficial de Credix y resultados no relacionados. No apareció
un URL/ID exacto del alerta VECERT del 29 de julio, una ficha pública de
`analyzer.vecert.io`, un hilo primario de julio, una declaración de Credix/Fibex,
un informe forense o cobertura independiente que sostenga los 40.000 registros.
Los resultados negativos sólo delimitan lo recuperado; no prueban que un post
privado o borrado no exista.

## Propuesta de admisión schema-ready

- **Registro:** no proponer nueva fila. El estado editorial es **duplicate /
  hold**, con posible nota posterior en `W-il9FSVwlPWd8kJoAUUm` sólo si Root
  recupera el post exacto.
- **Entidad:** reutilizar Credix/`credix.net`; conservar Fibex como relación de
  contexto, sin afirmar que el mismo sistema originó los datos.
- **Clasificación si se documenta como actualización:**
  `information_content_security` / `leak_of_confidential_information`, confianza
  `low`, únicamente como reclamo no verificado. No hacer DML en esta revisión.
- **Cronología:** mantener 2026-07-29 como fecha alegada de publicación, con
  fecha de acceso/venta e intrusión desconocidas. No sustituir la cronología
  existente de febrero/abril ni afirmar que el 40.000 es una ampliación.
- **Impacto:** conservar `~40.000` y las categorías sólo en una nota narrativa
  con `CLAIMED`; no llenar `exposed_record_count` o `affected_person_count`.
  No afirmar fotografías, tokens válidos, datos financieros o perjuicio.
- **Actor:** no crear ni resolver `W****W`; no mapearlo a BaphyHack sin fuente
  que lo haga explícitamente.
- **Vector/severidad:** `unknown`; no asignar severidad por la cifra o el rótulo
  del monitor.
- **Evidencia:** sin fuente primaria exacta para julio; las URLs de febrero,
  abril y Telecomunicaciones360 respaldan sólo el incidente/reclamo existente.

## Puntos entregados por el propietario para reconciliación de Root

Root debe volver a abrir cualquier URL/ID original que la persona solicitante
pueda proporcionar y comprobar, en navegador real, el texto, cuenta, fecha y
medios completos. Debe comparar la ficha de julio con las dos fuentes del
registro `W-il9FSVwlPWd8kJoAUUm` y decidir sólo con evidencia si es:

1. una republicación o actualización del reclamo Credix ya incluido;
2. el mismo supuesto corpus con una cifra redondeada o corregida; o
3. un evento distinto sustentado por un post y una cronología que no se
   expliquen por febrero/abril.

La reconciliación debe conservar tres capas: **observado** (qué publicación
puede leerse), **reclamado** (40.000 y categorías) y **no demostrado** (origen,
autenticidad, acceso, exfiltración, escala, víctimas, vector y relación con los
posts previos). Si no aparece el URL/ID exacto, la recomendación permanece
**duplicate / hold**, sin nueva fila, nueva entidad, nuevo actor o cambio de
estadísticas. No se realizó DML, inserción, publicación, descarga de muestras ni
modificación de dumps.

## Reconciliación final de Root — 2026-09-08

**HOLD: posible relación con el caso previo, sin duplicado ni nuevo ataque
demostrados.** Root acepta conservar la pista sin alta, pero rechaza la palabra
`duplicate` como veredicto definitivo y la instrucción de anexarla al registro
existente por defecto. Recuperar un post exacto sería necesario para la
trazabilidad, pero no bastaría por sí solo para probar que es el mismo conjunto.
La ausencia de prueba de un evento separado tampoco demuestra reutilización.

Root leyó directamente la descripción corregida y las cuatro fuentes de
`W-il9FSVwlPWd8kJoAUUm` en la base de datos. Abrió en T3 el post anterior
`https://x.com/BaphyHack/status/2027182621353005527` y leyó el cuerpo, cuenta y
fecha visible **8:42 PM · Feb 26, 2026**, junto con la presencia de tres adjuntos
únicos. Esto amplía la comprobación actual del propietario, que había leído el
título; los adjuntos siguen como evidencia ya revisada en la auditoría previa,
no como muestras de julio nuevamente inspeccionadas o autenticadas por Root.
El texto es una **oferta**, no evidencia de una venta consumada.

La apertura actual del artículo Telecomunicaciones360 por Root terminó en
timeout; se conserva la lectura actual declarada por el propietario y el
contexto histórico sin atribuir a Root acceso exitoso. La nota de abril no
corrobora julio. Root sí abrió `https://credix.net/` y verificó la identidad,
conexión comercial con Fibex y ubicación venezolana; eso no prueba origen de
datos o compromiso. Revisó las ocho fichas con separación entre inspecciones
actuales, fuentes históricas de deduplicación, barreras y texto aportado.

La fecha 29-jul-2026, 40.000 registros, campos y alias `W****W` quedan
exclusivamente como **material suministrado sin publicación recuperada**. No
igualar ese alias a BaphyHack ni 40.000 a 44.548 por redondeo supuesto. No crear
actor, cambiar la cronología de febrero/abril o asociar la nueva alegación con
Fibex/SmartOLT o SmartBuy. No inferir SQLi, robo efectivo, clientes auténticos,
tokens válidos, imágenes verificadas o impacto financiero.

Una futura fuente puede justificar actualizar el reclamo existente, registrar
una alegación distinta como `pending_verification`, o mantener el hold. Ninguna
opción se ejecuta aquí. `HOLD` es disposición de investigación, no enum de DB.
Revisión individual finalizada; no DML, inserción, actualización, fusión,
eliminación, publicación ni modificación de dumps.
