BEGIN;

WITH updates(id, profile_summary) AS (
	VALUES
	('KfAN2GnqY6VTrkxUxD0rr', $$8Base es un grupo de extorsión digital activo desde 2022. Desde 2023 intensificó operaciones de doble extorsión: cifra sistemas, roba datos y publica información de víctimas en su sitio de filtración.$$),
	('dLxOUSMLBhPz4XbJnI_QI', $$Cuenta de foro clandestino vinculada a un reclamo de abril de 2026 sobre FarmaPatria. El incidente local debe tratarse como reclamo no confirmado salvo corroboración externa.$$),
	('tYCUQBWxU0Upw_gbzv9lK', $$Actor anónimo asociado a un reclamo disputado sobre una presunta brecha del sistema electoral venezolano. Smartmatic negó la veracidad del reclamo y no hay atribución confiable a Medusa, LockBit u otro grupo concreto.$$),
	('UFclUDqtixWulbmulGaQ-', $$No se identificó un actor confiable para este reclamo. El valor capturado previamente se considera un artefacto de interfaz o de extracción automatizada, no un alias confirmado.$$),
	('_IFDca8PxHjCsqQLMGiKw', $$Autoría desconocida en campañas de suplantación contra medios o periodistas. Los reportes disponibles no atribuyen responsable confirmado.$$),
	('RtOoAQTYPhpCzTeECRfjL', $$Akira es una operación de secuestro de datos ofrecida como servicio, observada desde 2023. Fuentes gubernamentales y de seguridad la asocian con accesos mediante redes privadas virtuales sin autenticación multifactor, credenciales válidas, servicios expuestos, escritorio remoto y suplantación dirigida, además de extorsión por cifrado y filtración.$$),
	('UxwO4s-Q2WWejmSxwP4D9', $$anonmoose es un nombre de usuario de foro observado en una republicación o reclamo relacionado con IVOO Electronics. No hay fuente pública accesible que confirme que fuera el intruso original ni que Chucky haya sido el publicador inicial.$$),
	('Y6U2rKAq9xx95wyOVClM8', $$Anonymous es un colectivo hacktivista internacional descentralizado. En Venezuela, cuentas afiliadas y grupos regionales han reivindicado ataques de denegación de servicio distribuida contra infraestructura gubernamental bajo la campaña #OpVenezuela.$$),
	('OS3Gq-soYLNAC3LFKWCrY', $$Anonymous Venezuela se modela como cuenta o célula afiliada a Anonymous usada en reclamos locales. No debe tratarse automáticamente como organización separada de Anonymous sin evidencia por incidente.$$),
	('NGq4BSfXFRsjo0dUbR7EY', $$Babuk2, vinculado en fuentes abiertas con alias como SkyWave y Bjorka, es una identidad de extorsión digital que reutilizó la marca Babuk. Investigadores han señalado que varias reivindicaciones de Babuk2 parecen falsas, recicladas o insuficientemente probadas; no debe confundirse automáticamente con la operación Babuk original.$$),
	('mt1mkCs5i1KdclmAQSsD3', $$BaphyHack es un alias observado en reclamos de filtración publicados en foros como DarkForums. Los incidentes vinculados deben leerse como afirmaciones del actor o de fuentes de foro salvo corroboración externa.$$),
	('CVovl5LPncFqOVN_HbfRP', $$BigBrother es un alias observado en reclamos de venta o filtración de datos en foros clandestinos. El caso FamilyBox.Store se conserva como afirmación del actor, no como brecha confirmada independientemente.$$),
	('wK5DG8eYq7D25rm4p-deN', $$Bl00dy es un grupo de secuestro de datos conocido por cifrar redes de víctimas y extorsionar a organizaciones mediante la publicación de pruebas de compromiso, como capturas de pantalla y archivos de directorios internos.$$),
	('JcFmGuKWU_E-3RlLDc3O0', $$Bl@Ckt0r es un grupo de secuestro de datos y extorsión que surgió a finales de 2021. Es conocido por tácticas de doble extorsión y por listar víctimas en su sitio de filtración.$$),
	('l83uJUSdAslt6yavH1Z1i', $$ALPHV, también conocido como BlackCat o Noberus, es una operación de secuestro de datos ofrecida como servicio y escrita en Rust. Es conocida por tácticas de doble extorsión contra entidades de varios países.$$),
	('ezEMQqr4H6OKpploHQqxi', $$BlackHexBrotherHood / BlackHex Brotherhood es un canal o identidad de Telegram vinculada a reclamos contra entidades venezolanas. El caso CPNB se mantiene como reclamo no verificado apoyado por rastreadores de fuentes abiertas y trazas públicas del canal.$$),
	('gRfxeu-0ZJ30WAYGqcSJB', $$Brain Cipher es un grupo de secuestro de datos surgido a mediados de 2024. Se considera una variante derivada de LockBit 3.0 y presuntamente usa partes del código fuente filtrado de LockBit en sus campañas de extorsión.$$),
	('DRewHfKimb6srsh64wlpg', $$Alias cibercriminal observado en reclamos públicos o foros. En BANAVIH aparece mencionado como líder o miembro de L4TAMFUCK3RS, no como actor directo independiente confirmado.$$),
	('7bvDkcvpRq_IJxHur8TYI', $$Agencia de inteligencia estadounidense citada en atribuciones estatales o narrativas oficiales; no representa por sí sola una confirmación técnica de autoría.$$),
	('L2J0lXAXdqHyiKM2xocoC', $$Coinbase Cartel es una identidad de extorsión por robo de datos observada en sitios de filtración. Las fuentes públicas la describen principalmente como extorsión de datos; no hay evidencia suficiente para tratarla como una familia de programas de secuestro de datos con cifrado confirmado.$$),
	('colhackers_actor_01', $$Grupo o alias reportado en el reclamo contra Hidrolara C.A.; la atribución depende del registro del incidente.$$),
	('-lx8m5Pcbb8IfC1Hall93', $$Alias reportado en el registro de INPSASEL. La fuente oficial confirma un ciberataque al portal, pero no atribuye públicamente la autoría a ctf; se mantiene como atribución no verificada.$$),
	('pcUsH_IKGdLyiovuK9clD', $$Cyber Hunters es un colectivo hacktivista vinculado a #OpVenezuela y a colaboraciones con Anonymous/GhostSec. Sus reclamos deben desduplicarse por incidente porque algunos objetivos se publican bajo cuentas o afiliados distintos.$$),
	('Mg_FkrjSMkOJbyA8pI-hH', $$Actor hacktivista identificado en reclamos públicos contra sitios venezolanos; la evidencia disponible debe tratarse como reclamo de actor salvo corroboración independiente.$$),
	('go-aVVatCKaBhyd1Gmhoo', $$Cypher404x es un actor de foro identificado en el registro de incidentes de VCert y en enlaces de fuentes abiertas asociados.$$),
	('_UGrUHBUX7YzHKM6iNJt3', $$Devman es un grupo de secuestro de datos conocido por tácticas de doble extorsión: roba datos confidenciales y amenaza con filtrarlos para presionar a las víctimas.$$),
	('rsmL-2x0CK9tE1Km_3Goe', $$Dire Wolf es un grupo de secuestro de datos de doble extorsión observado desde mayo de 2025. Está escrito en Go, apunta a varios sectores y combina cifrado con extracción de datos para extorsionar a las víctimas.$$),
	('na-ER0vgyyHSiSE0D1v1G', $$DragonForce es un cartel de secuestro de datos ofrecido como servicio, observado desde finales de 2023. Recluta afiliados y opera con un modelo de marca blanca y tácticas de doble extorsión.$$),
	('YlIO8gSl4r2WfR50iA0gN', $$Actor estatal asociado en el registro a la operación Absolute Resolve. Fuentes públicas mencionan capacidades o efectos cibernéticos como parte del contexto operativo, pero no confirman que el Comando Cibernético de Estados Unidos haya causado por sí solo la interrupción eléctrica registrada.$$),
	('qTM6qDmKZt4xbsuaLkmPV', $$Freshtools se modela como mercado o fuente de venta de accesos a cPanel y correo web, no como persona o grupo único. Los vendedores observados incluyen seller271 y seller305.$$),
	('bsQS6IvgZn2bCfCXEpmxC', $$Atribución presunta a fuerzas militares o estatales venezolanas en ataques de denegación de servicio distribuida contra medios digitales independientes, basada en la evaluación de Freedom House. No representa una confirmación forense individualizada.$$),
	('4xwT0dOZji7DCZI19T4K6', $$FunkSec es un grupo de extorsión digital reportado desde finales de 2024, asociado a robo de datos, cifrado y publicación de víctimas en sitios de filtración.$$),
	('KCMSFpJUvgYeQgByCqFiT', $$Alias individual observado en reclamos de foros o canales de amenaza; se clasifica como actor cibercriminal mientras no exista atribución organizacional más precisa.$$),
	('Q43wXu5l9W3z-6KfP3GTP', $$GhostSec / Ghost Security es una identidad hacktivista vinculada a campañas como #OpVenezuela. Sus reclamos en Venezuela incluyen denegación de servicio distribuida, desfiguración de sitios web, filtración de datos y acciones de propaganda; cada víctima debe verificarse por separado porque muchas evidencias provienen del propio actor.$$),
	('Z1i8aqpXvu2pFhslmjy6h', $$GlorySec es un grupo hacktivista que se alinea con ideales anarcocapitalistas. Apunta a gobiernos e instituciones que considera corruptos, particularmente en países como Rusia y Venezuela, y opera campañas como #OpVenezuela y #OPTerrorismo.$$),
	('d4BW9aK5xQuytDTkohSa0', $$Entidad estatal venezolana usada para registrar incidentes donde fuentes técnicas atribuyen suplantación o manipulación de DNS a infraestructura controlada por el Estado, especialmente CANTV/Movilnet y CONATEL, contra plataformas opositoras como VoluntariosXVenezuela y Héroes de la Salud.$$),
	('hzZuA28kxDmr21I5NkLrE', $$GordonFreeman es un actor de amenazas observado en VCert y foros de cibercrimen con múltiples reclamos contra organizaciones venezolanas en 2026; varias publicaciones asociadas usan las etiquetas L4TAMFUCK3R/L4TAMFUCK3RS.$$),
	('kXe3rWqW7XtPz21WpuabN', $$Guacamaya es un colectivo hacktivista latinoamericano conocido por intrusiones seguidas de filtración contra entidades estatales, militares y extractivas. En el registro se usa para incidentes de filtración y exposición documental.$$),
	('QyjeyMJJhxKT79dL8j_0w', $$HvcKMvsoneria33 es un alias o nombre de usuario asociado en fuentes abiertas a BlackHex Brotherhood y a reclamos contra entidades venezolanas. Las atribuciones por víctima se conservan como reclamos no verificados salvo fuente independiente.$$),
	('rcx75ESvPaSE5Xsbfnq4m', $$iDaddy es un actor de amenazas conocido por vender bases de datos robadas en foros de ciberdelincuencia como DarkForums.$$),
	('M6sMZh4Ds1WRRDU2PVxtp', $$Alias de contacto observado en publicaciones de venta de bases de datos y contactos comerciales en Telegram. Se conserva como reclamo genérico de catálogo, no como actor confirmado de una brecha específica.$$),
	('2LIpc4PaCLX1KCtpJp7qi', $$J Group es un grupo emergente de extorsión digital que lanzó su sitio de filtración en mayo de 2025. Opera principalmente como identidad de extorsión centrada en la publicación de víctimas.$$),
	('attacker-j1nx5', $$J1NX5 es un actor observado en fuentes abiertas por un reclamo no verificado de venta de datos del INCES en un foro clandestino.$$),
	('V8t9py0U0yzCEt5iV8T4E', $$Kapustkiy es un actor hacktivista asociado a desfiguraciones y compromisos de sitios gubernamentales, incluyendo objetivos venezolanos reportados públicamente en 2017.$$),
	('eryz52rIpixXLbB9PqqLY', $$Kazu es un alias observado en un reclamo sobre SINCOOP/SUNACOOP. La fuente pública disponible no sostiene todos los detalles originalmente capturados, por lo que el registro se conserva como reclamo no confirmado.$$),
	('attacker-l4t4mfuck3rs', $$L4TAMFUCK3R$ es un grupo o etiqueta de actor observado en reclamos públicos contra entidades venezolanas. Los reclamos suelen listar a GordonFreeman, cantpwn y otros miembros; la atribución organizacional no está confirmada de forma independiente.$$),
	('toOQqKd0DSmihjs7oOgt6', $$LockBit es una operación de secuestro de datos ofrecida como servicio, activa desde finales de 2019 o comienzos de 2020. Es conocida por intrusiones basadas en afiliados, robo de datos, doble extorsión y variantes con marca propia, incluyendo LockBit 2.0, LockBit 3.0/Black y actividad posterior reivindicada como 5.0.$$),
	('Tl5UbrEsiyPgiMrpsY6K8', $$Los Ciberandinos es una banda de ciberdelincuencia reseñada por fraude bancario y suplantación contra usuarios del Banco de Venezuela y Sistema Patria.$$),
	('CWFODsg-JlpWRdeo426o8', $$Grupo hacktivista venezolano autodenominado Los Libertadores de la Patria, asociado a reclamos contra sistemas estatales y militares.$$),
	('RPrMF2FRlIzh5LFvxvgmu', $$mainstr es un nombre de usuario en LeakBase observado en un reclamo de venta de acceso o respaldo de Global C&D Venezuela. No hay perfil público más amplio confirmado.$$),
	('eqjBezLkdMfDpUyTHdOXv', $$malconguerra2 es un actor de foro identificado en múltiples reclamos de filtración de datos contra organizaciones venezolanas, incluyendo registros de gobierno.$$),
	('5HpL0rCOK2YkBXiKCBpk7', $$MDGhost es un alias observado en foros y canales de fuentes abiertas con reclamos de filtración de datos contra objetivos venezolanos. Los registros locales deben leerse como reclamos del actor, no como brechas confirmadas por análisis forense.$$),
	('ufot6gPcdAZ-eB12B7Udq', $$Medusa es un grupo de secuestro de datos y doble extorsión que opera un sitio de filtraciones dedicado; no debe confundirse con MedusaLocker, una familia distinta de programas maliciosos.$$),
	('irwNh6bdsDtTdBs7A-nlc', $$Mister Spy Bot V3 es una firma usada en una desfiguración contra Transparencia Venezuela. No hay evidencia pública suficiente para perfilar al actor más allá del alias observado en ese incidente.$$),
	('Dnt-VD1wPFliQgxbZsvbv', $$miyako es un nombre de usuario de foro que presuntamente ofreció acceso administrativo FortiOS a un banco venezolano no identificado. No hay confirmación oficial ni identificación pública del banco afectado.$$),
	('LhRCn6dvX5oni8H96RKkP', $$N33 fue una identidad progubernamental asociada al secuestro de cuentas de periodistas y opositores venezolanos en 2011-2012. Fuentes periodísticas la describen como progubernamental o posiblemente vinculada a estructuras estatales, pero el control estatal directo no está probado públicamente.$$),
	('_DZ5puw1QQQBBFVwUHkTZ', $$NightSpire es un grupo de extorsión digital con secuestro de datos observado a comienzos de 2025, con sitio de filtración activo desde marzo de 2025 y tácticas de doble extorsión. Sus reclamos por víctima deben leerse como afirmaciones del actor salvo confirmación independiente.$$),
	('4ac6GsOy6CGOw25w8nutp', $$Marcador de autoría no atribuida para incidentes donde la causa no fue confirmada y no se descarta un ataque no reconocido.$$),
	('Dl0hnofZtFVeI6CbI7K2O', $$notalive es un actor de amenazas activo en DarkForums, conocido por filtrar bases de datos con información personal.$$),
	('1VHPQznBA0abd-TeVl0pQ', $$Nova, también rastreado como RALord en algunos índices, es una operación de extorsión digital con sitio de filtraciones. Sus reclamos deben verificarse por víctima; el caso Cisneros involucra un conglomerado de origen venezolano con sede actual en Miami.$$),
	('P1whjg18p5cg0c6wApQpK', $$Omoikane es un alias observado en VCert y BreachForums en un reclamo sobre debilidades de Banco Plaza. No hay perfil público más amplio confirmado.$$),
	('5Sb9_NVrSd6ppCK6wpIAt', $$Registro compuesto para un episodio que combinó bloqueos selectivos por operadoras venezolanas con ataques de denegación de servicio distribuida no identificados contra medios independientes. El componente de bloqueo por proveedor de Internet corresponde al bloqueo documentado; la autoría del ataque permanece no identificada.$$),
	('ypR_YWvGSJJY-o5u3hwZL', $$Bandidos es el nombre dado por ESET a una campaña de espionaje contra redes corporativas de países hispanohablantes, con fuerte concentración de detecciones en Venezuela, que usó variantes del troyano de acceso remoto Bandook. Los operadores no fueron atribuidos públicamente a una persona, grupo o Estado concreto.$$),
	('iEVmmfoR3nAg5xZejXizc', $$Orion Leaks, también observado como OrionTeam u Orion, opera como identidad o sitio de filtraciones para publicar datos presuntamente adquiridos de forma ilícita. La capacidad de intrusión o secuestro de datos no está verificada independientemente para cada víctima.$$),
	('VC1DRxEdE-EKLoLXd-cyO', $$Packrat es una campaña regional de ciberespionaje documentada por Citizen Lab contra periodistas, activistas y figuras políticas en América Latina. Citizen Lab evaluó probable patrocinio estatal por persistencia y selección de objetivos, pero no atribuyó públicamente la operación a un gobierno concreto.$$),
	('2ytf81RGl0ogO4pBtDIOg', $$Payload es un grupo de secuestro de datos que incluyó a Meditron C.A. en un sitio de filtración en abril de 2026.$$),
	('yIIhO9b_FKpYrhxsdg3_D', $$Play es un grupo de secuestro de datos conocido por tácticas de doble extorsión: roba datos confidenciales antes de cifrar redes y amenaza con publicar la información robada si no se paga el rescate.$$),
	('wMHBk4ZJPZS-K0Xf_v0Xn', $$privilege es un nombre de usuario de foro observado en un reclamo de filtración de datos de INCES. No hay perfil público más amplio confirmado fuera de ese reclamo.$$),
	('uvXlwub8LvtN6dvdWhpQu', $$Proxy99 es una cuenta de BreachForums observada en un reclamo relacionado con direcciones IP de Venezuela Estado 51 Trending Poll.$$),
	('lXW0YnoYYfvt313tdGK_J', $$prtsc es un alias que ofreció un supuesto volcado de 360NET C.A. por 350 USDT en un foro de la red Tor. La autenticidad del volcado no está confirmada.$$),
	('nSfiUd-Fa6Aksxib_bylX', $$Qilin es un grupo de secuestro de datos que opera bajo un modelo de servicio para afiliados. Desarrolla y alquila programas maliciosos, y ha sido vinculado a ataques contra hospitales, infraestructura crítica y entidades financieras a nivel mundial.$$),
	('Y2ZalyWnDERKVwGcV2cM_', $$RansomEXX es una operación de secuestro de datos surgida a mediados de 2020 y conocida por apuntar a redes corporativas a nivel mundial. Usa doble extorsión: extrae datos confidenciales antes de cifrar sistemas y amenaza con publicarlos si no se cumplen sus demandas.$$),
	('gyKDgcXQ9zC8BcCjPocI6', $$rootkik es el nombre de actor informado por índices secundarios públicos para el reclamo de fuga de la base de datos CANGURO CA de diciembre de 2024.$$),
	('qWg-oWgOtLfPYNprzR27r', $$Royal fue una operación de secuestro de datos activa desde 2022, posteriormente vinculada a la evolución o cambio de marca hacia BlackSuit. Los registros locales de EPA corresponden a un reclamo Royal de 2023.$$),
	('fVsiwekYAczghb2wziBIh', $$ShinchanReal es un actor de foro clandestino asociado a un reclamo de venta de registros de tarjetas y datos personales venezolanos; no hay atribución pública más amplia confirmada.$$),
	('f6P6ty1C3Xhpnv8o8DJf0', $$Sinobi es un grupo de secuestro de datos rastreado en reclamos de extorsión y filtración; las atribuciones por víctima dependen de fuentes del sitio de filtración o de rastreadores externos.$$),
	('5oyqYwTnUpOmXJaoHqtoC', $$sirx es un registro usado para un mercado clandestino o cuenta asociada a sirx.st que facilita la venta de dominios, correo web, alojamiento web y otros activos digitales comprometidos. No debe interpretarse automáticamente como persona o grupo único.$$),
	('avBoQzOzv50ddadOzrwCp', $$SoftVoid aparece como alias asociado al ecosistema Chronus/Chronus Leaks en fuentes abiertas. El reclamo contra Digitel se conserva como no verificado y dependiente de rastreadores de fuentes abiertas, no de confirmación de la víctima.$$),
	('bsIIOecktTyIPi5Ow5R35', $$SwichSmoke es un actor hacktivista de la época AntiSec/LulzSec asociado a filtraciones y desfiguraciones de sitios venezolanos durante la Operación Venezuela.$$),
	('vkTBRBHSOzCVdcOhyH66K', $$TeamHDP es una identidad hacktivista venezolana asociada a desfiguraciones de sitios web, intrusiones seguidas de filtración y filtraciones de archivos de instituciones estatales. También aparece vinculada a los alias Sistem Fail / FailSistem. La atribución y el impacto varían por incidente y deben leerse según sus fuentes específicas.$$),
	('NHQeqoeN1h8ZQbNbr1rew', $$The Binary Guardians fue un grupo hacktivista venezolano asociado a desfiguraciones e interrupciones contra sitios gubernamentales durante la coyuntura política de 2017, incluyendo mensajes vinculados a la Operación David.$$),
	('l7MQWgRl5v85lJsHzZQ_f', $$The Gentlemen es una operación de doble extorsión ofrecida como servicio y observada públicamente desde mediados de 2025. Opera un sitio de filtración y utiliza un programa de cifrado escrito en Go contra varias plataformas; los reclamos por víctima requieren verificación independiente.$$),
	('Tq2kA5dldipPuKYMqscK_', $$Valerie es un alias hacktivista que publicó o reivindicó material atribuido a sistemas militares venezolanos tras las elecciones presidenciales de 2024. La evidencia pública sugiere revisar posibles coactores como ctf en algunos índices.$$),
	('AmHgr7ffET1S7CsHr018F', $$vansel es una cuenta observada en un reclamo público de X relacionado con uba.edu.ve.$$),
	('nbYSVBKXufJrk5Kw5sauC', $$X Forum Bot parece ser una cuenta automatizada o fuente de publicación de xforums.st usada para registrar credenciales expuestas. No debe interpretarse como intruso humano confirmado.$$),
	('p8RMUS2EKoIEhVdafk2qa', $$x00x01x01 es un actor de amenazas no identificado que reclamó acceso no autorizado a la plataforma de gestión de clientes de Fibex Telecom, filtró capturas del panel SMARTOLT y amenazó con interrumpir servicios de Internet.$$),
	('PK6nehW4a9v8orQ3_MTNw', $$yefrey_so es un actor de amenazas no identificado que afirmó acceder a repositorios internos de código fuente del Ministerio de Ciencia y Tecnología de Venezuela (MINCYT) con el alias @yefrey_so y publicó capturas en X. El alcance real no está confirmado.$$
	)
)
UPDATE attackers AS a
SET
	profile_summary = updates.profile_summary,
	updated_at = now()
FROM updates
WHERE a.id = updates.id;

WITH descriptor_updates(id, known_malware_types, known_attack_vectors) AS (
	VALUES
	('KfAN2GnqY6VTrkxUxD0rr', '["secuestro de datos"]'::jsonb, '[]'::jsonb),
	('dLxOUSMLBhPz4XbJnI_QI', '[]'::jsonb, '["venta en foro clandestino", "reclamo de filtración de datos"]'::jsonb),
	('RtOoAQTYPhpCzTeECRfjL', '["secuestro de datos"]'::jsonb, '["red privada virtual sin autenticación multifactor", "credenciales válidas", "servicios expuestos", "escritorio remoto", "suplantación dirigida"]'::jsonb),
	('NGq4BSfXFRsjo0dUbR7EY', '["secuestro de datos"]'::jsonb, '[]'::jsonb),
	('wK5DG8eYq7D25rm4p-deN', '["secuestro de datos"]'::jsonb, '[]'::jsonb),
	('JcFmGuKWU_E-3RlLDc3O0', '["secuestro de datos", "extorsión de datos"]'::jsonb, '["doble extorsión", "publicación en sitio de filtración"]'::jsonb),
	('l83uJUSdAslt6yavH1Z1i', '["secuestro de datos"]'::jsonb, '[]'::jsonb),
	('gRfxeu-0ZJ30WAYGqcSJB', '["secuestro de datos"]'::jsonb, '["aplicaciones expuestas", "intermediario de acceso inicial", "credenciales robadas"]'::jsonb),
	('L2J0lXAXdqHyiKM2xocoC', '["extorsión de datos"]'::jsonb, '["robo de datos", "doble extorsión", "publicación en sitio de filtración"]'::jsonb),
	('_UGrUHBUX7YzHKM6iNJt3', '["secuestro de datos"]'::jsonb, '[]'::jsonb),
	('rsmL-2x0CK9tE1Km_3Goe', '["secuestro de datos"]'::jsonb, '["robo de datos", "doble extorsión", "despliegue de secuestro de datos"]'::jsonb),
	('na-ER0vgyyHSiSE0D1v1G', '["secuestro de datos"]'::jsonb, '[]'::jsonb),
	('bsQS6IvgZn2bCfCXEpmxC', '[]'::jsonb, '["denegación de servicio distribuida"]'::jsonb),
	('4xwT0dOZji7DCZI19T4K6', '["secuestro de datos", "extorsión de datos"]'::jsonb, '["robo de datos", "cifrado", "doble extorsión", "publicación en sitio de filtración"]'::jsonb),
	('Q43wXu5l9W3z-6KfP3GTP', '[]'::jsonb, '["denegación de servicio distribuida", "desfiguración web", "reclamo de filtración de datos", "propaganda hacktivista"]'::jsonb),
	('d4BW9aK5xQuytDTkohSa0', '[]'::jsonb, '["suplantación", "manipulación de DNS", "suplantación de DNS"]'::jsonb),
	('kXe3rWqW7XtPz21WpuabN', '[]'::jsonb, '["intrusión seguida de filtración", "exfiltración de correos", "filtración documental"]'::jsonb),
	('2LIpc4PaCLX1KCtpJp7qi', '["secuestro de datos"]'::jsonb, '["extorsión de datos", "publicación en sitio de filtración"]'::jsonb),
	('attacker-j1nx5', '[]'::jsonb, '["venta de base de datos en foro clandestino", "inyección SQL no confirmada", "extracción de respaldo no confirmada"]'::jsonb),
	('V8t9py0U0yzCEt5iV8T4E', '[]'::jsonb, '["desfiguración web", "inyección SQL", "inclusión de archivo local"]'::jsonb),
	('attacker-l4t4mfuck3rs', '[]'::jsonb, '["venta de datos en foro clandestino", "reclamo de filtración de datos"]'::jsonb),
	('toOQqKd0DSmihjs7oOgt6', '["secuestro de datos"]'::jsonb, '[]'::jsonb),
	('Tl5UbrEsiyPgiMrpsY6K8', '[]'::jsonb, '["suplantación", "fraude bancario", "robo de credenciales"]'::jsonb),
	('x5X3783_qCKnhvPojwwCR', '[]'::jsonb, '["venta en foro clandestino", "venta de base de datos"]'::jsonb),
	('RPrMF2FRlIzh5LFvxvgmu', '[]'::jsonb, '["venta de respaldo de base de datos", "venta en foro clandestino"]'::jsonb),
	('ufot6gPcdAZ-eB12B7Udq', '["secuestro de datos"]'::jsonb, '[]'::jsonb),
	('irwNh6bdsDtTdBs7A-nlc', '[]'::jsonb, '["desfiguración web"]'::jsonb),
	('Dnt-VD1wPFliQgxbZsvbv', '[]'::jsonb, '["intermediación de acceso inicial", "venta de acceso a cortafuegos", "venta de credenciales"]'::jsonb),
	('LhRCn6dvX5oni8H96RKkP', '[]'::jsonb, '["secuestro de cuenta", "compromiso de correo", "secuestro de redes sociales"]'::jsonb),
	('_DZ5puw1QQQBBFVwUHkTZ', '["secuestro de datos"]'::jsonb, '[]'::jsonb),
	('1VHPQznBA0abd-TeVl0pQ', '["secuestro de datos"]'::jsonb, '["suplantación", "servicios expuestos", "credenciales robadas"]'::jsonb),
	('5Sb9_NVrSd6ppCK6wpIAt', '[]'::jsonb, '["bloqueo por proveedor de Internet", "bloqueo de DNS", "bloqueo HTTP", "denegación de servicio distribuida"]'::jsonb),
	('ypR_YWvGSJJY-o5u3hwZL', '["troyano de acceso remoto", "programa espía"]'::jsonb, '["correo malicioso", "adjunto PDF", "enlace malicioso", "carga maliciosa alojada en la nube"]'::jsonb),
	('VC1DRxEdE-EKLoLXd-cyO', '["programa malicioso", "programa espía"]'::jsonb, '["suplantación", "entrega de programa malicioso", "desinformación"]'::jsonb),
	('2ytf81RGl0ogO4pBtDIOg', '["secuestro de datos"]'::jsonb, '[]'::jsonb),
	('yIIhO9b_FKpYrhxsdg3_D', '["secuestro de datos"]'::jsonb, '[]'::jsonb),
	('nSfiUd-Fa6Aksxib_bylX', '["secuestro de datos"]'::jsonb, '[]'::jsonb),
	('Y2ZalyWnDERKVwGcV2cM_', '["secuestro de datos"]'::jsonb, '[]'::jsonb),
	('qWg-oWgOtLfPYNprzR27r', '["secuestro de datos"]'::jsonb, '[]'::jsonb),
	('fVsiwekYAczghb2wziBIh', '[]'::jsonb, '["venta en foro clandestino", "venta de datos de tarjetas de pago", "venta de datos personales"]'::jsonb),
	('f6P6ty1C3Xhpnv8o8DJf0', '["secuestro de datos"]'::jsonb, '[]'::jsonb),
	('5oyqYwTnUpOmXJaoHqtoC', '[]'::jsonb, '["mercado clandestino", "venta de acceso a correo web", "venta de acceso a alojamiento web"]'::jsonb),
	('vkTBRBHSOzCVdcOhyH66K', '[]'::jsonb, '["desfiguración web", "intrusión seguida de filtración", "filtración de datos"]'::jsonb),
	('NHQeqoeN1h8ZQbNbr1rew', '[]'::jsonb, '["desfiguración web", "interrupción de servicio", "mensajería hacktivista"]'::jsonb),
	('l7MQWgRl5v85lJsHzZQ_f', '["secuestro de datos"]'::jsonb, '["credenciales robadas", "servicios expuestos", "paneles administrativos o FortiGate", "doble extorsión"]'::jsonb)
)
UPDATE attackers AS a
SET
	known_malware_types = descriptor_updates.known_malware_types,
	known_attack_vectors = descriptor_updates.known_attack_vectors,
	updated_at = now()
FROM descriptor_updates
WHERE a.id = descriptor_updates.id;

UPDATE attackers
SET
	name = CASE id
		WHEN '_IFDca8PxHjCsqQLMGiKw' THEN 'Actores desconocidos (suplantación contra la prensa; IPYS no atribuye autoría confirmada)'
		WHEN '5Sb9_NVrSd6ppCK6wpIAt' THEN 'Operadoras venezolanas de Internet y atacantes de denegación de servicio distribuida no identificados'
		ELSE name
	END,
	updated_at = now()
WHERE id IN ('_IFDca8PxHjCsqQLMGiKw', '5Sb9_NVrSd6ppCK6wpIAt');

UPDATE incident_attackers
SET
	name = CASE attacker_id
		WHEN '_IFDca8PxHjCsqQLMGiKw' THEN 'Actores desconocidos (suplantación contra la prensa; IPYS no atribuye autoría confirmada)'
		WHEN '5Sb9_NVrSd6ppCK6wpIAt' THEN 'Operadoras venezolanas de Internet y atacantes de denegación de servicio distribuida no identificados'
		ELSE name
	END,
	updated_at = now()
WHERE attacker_id IN ('_IFDca8PxHjCsqQLMGiKw', '5Sb9_NVrSd6ppCK6wpIAt');

COMMIT;
