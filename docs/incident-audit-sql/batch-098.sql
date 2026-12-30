BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='m4gbJkgk3rEA1rMW9tuzW')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW')<>3
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW')<>3
	THEN RAISE EXCEPTION 'Batch 98 row 99 graph precondition'; END IF;
	IF (SELECT count(*) FROM incidents WHERE id='UtEfx9noKIrz-w9RUZGW9')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='UtEfx9noKIrz-w9RUZGW9')<>4
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='UtEfx9noKIrz-w9RUZGW9')<>3
	THEN RAISE EXCEPTION 'Batch 98 row 100 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		SELECT 'm4gbJkgk3rEA1rMW9tuzW' UNION ALL
		SELECT id FROM incident_evidence_sources WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' UNION ALL
		SELECT id FROM incident_chronology_events WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' UNION ALL
		SELECT id::text FROM incident_classifications WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' UNION ALL
		SELECT id::text FROM incident_vectors WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' UNION ALL
		SELECT attacker_id FROM incident_attackers WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' UNION ALL
		SELECT victim_id FROM incident_victims WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' UNION ALL
		SELECT incident_id||':'||victim_id FROM incident_victims WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW'
	))<>32 THEN RAISE EXCEPTION 'Batch 98 row 99 expected 32 graph translations'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		SELECT 'UtEfx9noKIrz-w9RUZGW9' UNION ALL
		SELECT id FROM incident_evidence_sources WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
		SELECT id FROM incident_chronology_events WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
		SELECT id::text FROM incident_classifications WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
		SELECT id::text FROM incident_vectors WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
		SELECT attacker_id FROM incident_attackers WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
		SELECT victim_id FROM incident_victims WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
		SELECT incident_id||':'||victim_id FROM incident_victims WHERE incident_id='UtEfx9noKIrz-w9RUZGW9'
	))<>37 THEN RAISE EXCEPTION 'Batch 98 row 100 expected 37 graph translations'; END IF;
END $$;

-- Invalidate every changed incident-local translation while preserving unchanged shared attacker/victim profiles.
DELETE FROM record_translations WHERE record_id IN (
	SELECT 'm4gbJkgk3rEA1rMW9tuzW' UNION ALL
	SELECT id FROM incident_evidence_sources WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' UNION ALL
	SELECT id FROM incident_chronology_events WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' UNION ALL
	SELECT id::text FROM incident_classifications WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' UNION ALL
	SELECT id::text FROM incident_vectors WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW'
);

DELETE FROM record_translations WHERE record_id IN (
	SELECT 'UtEfx9noKIrz-w9RUZGW9' UNION ALL
	SELECT id FROM incident_evidence_sources WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
	SELECT id FROM incident_chronology_events WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
	SELECT id::text FROM incident_classifications WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
	SELECT id::text FROM incident_vectors WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
	SELECT incident_id||':'||victim_id FROM incident_victims WHERE incident_id='UtEfx9noKIrz-w9RUZGW9'
);

-- Row 99: El Universal social-account takeover and phishing promotion.
UPDATE incidents SET
	title='Toma de la cuenta de Twitter de El Universal para promocionar el sitio fraudulento «goblintowm.wtf» (junio de 2022)',
	description='El 4 de junio de 2022, terceros tomaron el control de la cuenta verificada @ElUniversal, con unos 5,1 millones de seguidores. Cambiaron el nombre visible a «goblintown.wtf», alteraron el perfil y difundieron una oferta falsa de 10.000 NFT que dirigía al dominio de phishing «goblintowm.wtf» —con m—, una imitación del proyecto legítimo Goblintown. Una publicación de Instagram del propio diario, preservada visualmente por IPYS, advirtió ese día que la cuenta no era oficial y desligó al medio de sus mensajes. IPYS informó el 21 de junio que El Universal seguía esperando la respuesta de Twitter para recuperar la cuenta, aunque su sitio web y su cuenta de Instagram continuaban operando. Fuentes cripto recogen alegaciones de pérdidas de NFT y análisis de billeteras, pero no establecen una cifra total, la identidad del actor ni el método de acceso. No hay evidencia de acceso a sistemas editoriales o filtración interna de datos.',
	updated_at=transaction_timestamp()
WHERE id='m4gbJkgk3rEA1rMW9tuzW';

UPDATE incident_evidence_sources SET
	title='Alerta IPYSve | Hackearon cuenta de Twitter de El Universal',
	publisher_name='IPYS Venezuela',
	published_at=DATE '2022-06-21',
	published_at_raw='Visible publication date: 21 June 2022; incident and victim Instagram statement dated 4 June 2022; embedded IPYS X alert dated 5 June 2022',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live page, quoted victim statement, embedded exact X post and both article-specific images visibly inspected by Root in T3 collaborative browser on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='primary',
	confidence_level='high',
	supported_claims='["The verified @ElUniversal account was taken over on 4 June 2022 and its display name, biography and profile images were changed", "the account promoted Goblin Town NFT content", "a preserved image of El Universal Instagram post says @ElUniversal was not official and its messages were not the newspaper responsibility", "IPYS quotes information chief Alan Lugo saying the technical team determined it was a hack and was awaiting Twitter response after verification/authentication", "as of 21 June the account had not been recovered while the website and Instagram remained operational"]'::jsonb,
	traceability='[{"inspection":"full exact live page rendered and read by Root in T3 collaborative browser","checked_at":"2026-09-01"},{"victim_statement":"Instagram post CeaA3xqtT4U was unavailable directly but its complete statement image is visibly preserved on IPYS","image_sha256":"061d95070eaf5c3d7bf9d2c88d5f747b75c024f9cb3c0e7a291e3c956ee18356"},{"media":"generic IPYS alert hero","image_sha256":"5aeae32e8c47fe75f6f7317524e80c865aa0c3f2e3d5ff0a708e84225e02cf5d"},{"x_check":"official embed for exact IPYS status 1533537929569751042 visibly rendered and was read; it reports the prior-day account hack and profile alterations"}]'::jsonb,
	uncertainty_explanation='IPYS is an independent Venezuelan press-freedom organization, not the victim. The victim post is preserved as an on-page image but its current Instagram permalink is unavailable; exact recovery time and access method remain unknown.',
	relevance_explanation='Strongest direct reporting because the live page contains a named El Universal source, a preserved victim statement and contemporaneous IPYS alert.',
	updated_at=transaction_timestamp()
WHERE id='7rf7V0QcsuXx4O6DTLT-2';

UPDATE incident_evidence_sources SET
	title='Newspaper Twitter account hacked to promote Goblintown phishing scam',
	publisher_name='CryptoSlate / Jinia Shawdagor',
	published_at=DATE '2022-06-10',
	published_at_raw='Visible publication timestamp: 10 June 2022 00:00:57 UTC; incident date reported as 4 June 2022',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article, exposed exact X embeds and both article-specific images inspected by Root on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='medium',
	language='en',
	supported_claims='["The article reports that @ElUniversal was taken over on 4 June and had about 5.1 million followers", "the display name became goblintown.wtf while the fraudulent linked domain was goblintowm.wtf", "the account promoted a false 10,000-Goblin offer", "a user alleged loss of two MAYC and eight Cool Cats", "NFTherder alleged an ApprovalForAll mechanism and wallet linkage to an earlier Azuki Beanz scam"]'::jsonb,
	traceability='[{"inspection":"full exact live article rendered and read by Root","checked_at":"2026-09-01"},{"x_check":"exact NFTherder statuses 1534839844005978112 and 1534845640521523200 and exact user status 1532936674216386561 visibly rendered in official browser embeds and were read individually"},{"media":"generic Goblin artwork and collection images; neither is an incident artifact","sha256":["638459d7d0bf627079215543299703242a95b4efee9b525f5f327283114b2f0f","236999d298242b3e94c09ac899a6c86a4cf425da0acc7441ccedee99152ecede"]}]'::jsonb,
	uncertainty_explanation='Secondary specialist report. The NFT losses and wallet linkage are attributed allegations, not a complete or independently validated loss total; the article does not establish initial access or actor identity.',
	relevance_explanation='Retained as contemporaneous corroboration and as provenance for the exact account-state, analyst and user-claim X posts.',
	updated_at=transaction_timestamp()
WHERE id='Mkb_g-mU8hbWorFySu-LS';

UPDATE incident_evidence_sources SET
	title='El diario El Universal de Venezuela sufre hack en Twitter: promocionan estafa NFT',
	publisher_name='BeInCrypto / Daniel Limongi; edición Eduardo Venegas',
	published_at=DATE '2022-06-09',
	published_at_raw='Visible publication and update timestamp: 9 June 2022 19:24 UTC',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full exact live article and its current substantive hero image inspected by Root in T3 collaborative browser on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='medium',
	supported_claims='["The article reports the takeover of the El Universal Twitter account with more than five million followers", "it identifies goblintowm.wtf as a fake imitation of GoblinTown.WTF", "it reports that MetaMask classified the linked page as phishing", "the article attributes wallet-draining mechanics to Web3 is Going Just Great"]'::jsonb,
	traceability='[{"inspection":"full exact live page rendered and read by Root","checked_at":"2026-09-01"},{"media":"current hero is a generic Venezuela/crypto scam illustration, not an incident artifact","image_sha256":"a312b2cf24590f546457ccf7bd27f4cb7dde6f5777914fff43b1b7ad5848a4f6"},{"x_check":"the article exposes only the El Universal profile link and no exact status; no status was inferred from reachability"}]'::jsonb,
	uncertainty_explanation='Secondary specialist article. Its displayed 9 June phrasing does not override stronger 4 June chronology, and its broader Venezuela-phishing comparison does not establish a common actor.',
	relevance_explanation='Retained as Spanish-language corroboration of the fake-domain spelling and phishing purpose.',
	updated_at=transaction_timestamp()
WHERE id='G_t28LU8AMNePncVqpnuu';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language) VALUES
('audit-row99-wayback-eluniversal-20220609','m4gbJkgk3rEA1rMW9tuzW',4,'https://web.archive.org/web/20220609172933/https://twitter.com/ElUniversal','Archived @ElUniversal profile showing the compromised state','Internet Archive / archived Twitter profile',DATE '2022-06-09','Wayback capture timestamp: 2022-06-09 17:29:33 UTC',transaction_timestamp(),'Exact archived profile visibly rendered and inspected by Root on 2026-09-01 UTC','archive','primary','high',NULL,'["The archived @ElUniversal profile visibly displays goblintown.wtf as the account name", "the profile biography and link contain the fake goblintowm.wtf domain", "the account shows approximately 5.1 million followers"]'::jsonb,'[{"inspection":"exact Wayback capture visibly rendered by Root","checked_at":"2026-09-01","screenshot_sha256":"f3197a41607d18446689d5a685a2ab124f7647cf92f8420d31b83b3269e276c9"}]'::jsonb,'The archive proves the public profile state at capture time, not the initial access method, actor identity or total phishing losses.','Added as the strongest direct visual artifact of the compromised account state.',transaction_timestamp(),transaction_timestamp(),'https://web.archive.org/web/20220609172933/https://twitter.com/ElUniversal','en'),
('audit-row99-ipys-x-1533537929569751042','m4gbJkgk3rEA1rMW9tuzW',5,'https://x.com/ipysvenezuela/status/1533537929569751042','IPYS Venezuela alert about the @ElUniversal takeover','IPYS Venezuela (@ipysvenezuela)',DATE '2022-06-05','Twitter snowflake/visible post timestamp: 2022-06-05 19:55 UTC; text says the takeover occurred the prior day',transaction_timestamp(),'Specific post visibly rendered and read in the official browser embed by Root on 2026-09-01 UTC','social_media','primary','high',NULL,'["IPYS reported that the @ElUniversal account had been hacked the prior day", "the post says attackers changed the name, biography and profile images and retweeted unrelated content"]'::jsonb,'[{"x_check":"specific official embed visibly available and content read; no HTTP-status inference","status_id":"1533537929569751042","checked_at":"2026-09-01"}]'::jsonb,'Institutional contemporaneous alert, not a victim-authored technical report.','Added as exact primary provenance for the contemporaneous IPYS alert.',transaction_timestamp(),transaction_timestamp(),NULL,'es'),
('audit-row99-nftherder-x-1534839844005978112','m4gbJkgk3rEA1rMW9tuzW',6,'https://x.com/NFTherder/status/1534839844005978112','NFTherder documents the compromised @ElUniversal profile','OKHotshot / NFTherder (@NFTherder)',DATE '2022-06-09','Twitter snowflake/visible post timestamp: 2022-06-09 10:08 UTC',transaction_timestamp(),'Specific post and attached compromised-profile screenshot visibly rendered and inspected by Root on 2026-09-01 UTC','social_media','corroborating','medium',NULL,'["The post says @ElUniversal had been hacked on 4 June and was promoting Goblintown scam NFT posts", "the attached image visibly shows the altered profile and approximately five million followers"]'::jsonb,'[{"x_check":"specific official embed visibly available and content/media inspected; no HTTP-status inference","status_id":"1534839844005978112","screenshot_sha256":"d1d9ca8b142880d7f49182d58611ac244544aaf015960bea46275b8c07a73012","checked_at":"2026-09-01"}]'::jsonb,'Independent analyst observation; it does not prove initial access or actor identity.','Added as exact contemporaneous visual corroboration of the altered account.',transaction_timestamp(),transaction_timestamp(),NULL,'en'),
('audit-row99-nftherder-x-1534845640521523200','m4gbJkgk3rEA1rMW9tuzW',7,'https://x.com/NFTherder/status/1534845640521523200','NFTherder analysis of the Goblintowm phishing contract and wallet','OKHotshot / NFTherder (@NFTherder)',DATE '2022-06-09','Twitter snowflake/visible post timestamp: 2022-06-09 10:31 UTC',transaction_timestamp(),'Specific post and attached analysis screenshot visibly rendered and inspected by Root on 2026-09-01 UTC','social_media','context','low',NULL,'["The analyst alleges the Goblintowm contract used ApprovalForAll", "the analyst alleges that the responsible wallet had previously conducted an Azuki Beanz scam"]'::jsonb,'[{"x_check":"specific official embed visibly available and content/media inspected; no HTTP-status inference","status_id":"1534845640521523200","screenshot_sha256":"e30b2761db3f3ed91bb4ef38eb45374eeb3a4294ace2896f1133a6f3c50cee70","checked_at":"2026-09-01"}]'::jsonb,'Analyst allegation without a complete on-chain methodology in the post; not attribution of the El Universal account-access actor.','Added only as claim-scoped context for the phishing mechanics and wallet linkage reported by CryptoSlate.',transaction_timestamp(),transaction_timestamp(),NULL,'en'),
('audit-row99-topshotkief-x-1532936674216386561','m4gbJkgk3rEA1rMW9tuzW',8,'https://x.com/topshotkief/status/1532936674216386561','User alleges loss of ten NFTs to the Goblintowm phishing site','topshotkief.eth (@topshotkief)',DATE '2022-06-04','Twitter snowflake/visible post timestamp: 2022-06-04 04:05 UTC',transaction_timestamp(),'Specific post visibly rendered and read in the official browser embed by Root on 2026-09-01 UTC','social_media','impact','low',NULL,'["The user self-reports that two MAYC and eight Cool Cats were taken after interaction with the phishing site"]'::jsonb,'[{"x_check":"specific official embed visibly available and content read; no HTTP-status inference","status_id":"1532936674216386561","screenshot_sha256":"f47732da7e439516dc2f588ab13ece027640556d1cdddc7bd27edcc9529b6461","checked_at":"2026-09-01"}]'::jsonb,'A first-person allegation; no independent ownership, transaction or causation validation was performed. It is not a total-loss estimate.','Added to preserve the exact provenance and limitations of the 10-NFT allegation.',transaction_timestamp(),transaction_timestamp(),NULL,'en'),
('audit-row99-redesayuda-2023','m4gbJkgk3rEA1rMW9tuzW',9,'https://redesayuda.org/wp-content/uploads/2023/12/Informe-2.0-2023-1.pdf','Informe 2.0 2023','RedesAyuda',NULL,'Report identifies itself as 2023; URL publication path is 2023/12, exact public release day not established',transaction_timestamp(),'Exact 66-page PDF downloaded and fully text-extracted; relevant page 43 visibly inspected by Root on 2026-09-01 UTC','public_record','corroborating','medium',NULL,'["The report records the 4 June @ElUniversal takeover", "it says the victim communiqué disclaimed messages from the account", "it cites IPYS for the changed profile and Goblin Town content and preserves the victim Instagram/IPYS provenance"]'::jsonb,'[{"inspection":"exact PDF downloaded and full text extracted; relevant page visibly inspected","checked_at":"2026-09-01","pdf_sha256":"ed47b44f8f69e78bb146cbc057ecfd6942ccacc5c6db91109d636f5ed405f7b4","page_image_sha256":"67ec7cae27a9b8e2d7a8335f179e1ac24c824809866059581a584364a59764bd"}]'::jsonb,'Retrospective civil-society report that relies on victim/IPYS material; corroborates chronology and provenance but is not technical evidence.','Added as durable report-level corroboration and citation trail for the victim statement.',transaction_timestamp(),transaction_timestamp(),NULL,'es'),
('audit-row99-web3-20220609','m4gbJkgk3rEA1rMW9tuzW',10,'https://www.web3isgoinggreat.com/?id=scammers-compromise-el-universal-twitter-account','Scammers compromise verified, 5-million-follower Twitter account for Venezuelan newspaper El Universal','Web3 is Going Just Great / Molly White',DATE '2022-06-09','Visible entry date: 9 June 2022',transaction_timestamp(),'Exact live entry and its incident-specific profile image visibly inspected by Root on 2026-09-01 UTC','media_report','corroborating','medium',NULL,'["The entry reports the verified El Universal account takeover and fake goblintowm site", "it reports that one associated wallet held 64 NFTs and 16.5 ETH while explicitly warning that this likely was not the total", "it links the archived compromised profile and exact NFTherder post"]'::jsonb,'[{"inspection":"exact live entry rendered and read by Root","checked_at":"2026-09-01"},{"media":"target-specific image visibly shows altered goblintown.wtf @ElUniversal profile and fake goblintowm.wtf link","image_sha256":"19b7f08b0bd27a9987972f372b714ab0ec3edc0bd05b978678eccde64ceb4c28"}]'::jsonb,'Secondary synthesis; the observed wallet balance is not a complete loss total and does not establish who took the account.','Added as independent, claim-aware corroboration and provenance for the archive.',transaction_timestamp(),transaction_timestamp(),NULL,'en');

UPDATE incident_date_summaries SET
	probable_start_date=DATE '2022-06-04',
	publicly_reported_at=DATE '2022-06-04',
	official_statement_date=DATE '2022-06-04',
	primary_timeline_date=DATE '2022-06-04',
	best_estimated_incident_date_confidence='high',
	updated_at=transaction_timestamp()
WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW';

UPDATE incident_chronology_events SET
	event_date_raw='Account takeover date reported by IPYS, CryptoSlate and the preserved victim statement',
	description='Terceros tomaron el control de @ElUniversal, cambiaron el nombre visible a «goblintown.wtf» y alteraron la biografía y las imágenes del perfil. El método de acceso y la identidad del actor no se conocen.',
	updated_at=transaction_timestamp()
WHERE id='woeesiQWgA87iR1wgsnLE';

UPDATE incident_chronology_events SET
	event_date_raw='Fraudulent-publication activity reported from 4 June and visibly preserved in later account captures',
	description='Desde la cuenta tomada se difundió una falsa oferta de 10.000 NFT y el dominio de phishing «goblintowm.wtf». Las pérdidas de NFT son alegaciones de usuarios y análisis posteriores, no una cifra total confirmada.',
	updated_at=transaction_timestamp()
WHERE id='kEKQwXahOoGwh7lpayLHN';

UPDATE incident_chronology_events SET
	event_type='disclosure',
	event_date_raw='Victim Instagram statement dated 4 June 2022, preserved as a visible image on the IPYS page',
	description='El Universal advirtió en Instagram que @ElUniversal no era su cuenta oficial en ese momento y que los mensajes publicados allí no eran responsabilidad del medio.',
	updated_at=transaction_timestamp()
WHERE id='nrlca4vCa6S98dahcdeYD';

INSERT INTO incident_chronology_events (id,incident_id,sequence,occurred_at,event_date_raw,event_type,description,created_at,updated_at) VALUES
('audit-row99-ipys-alert-20220621','m4gbJkgk3rEA1rMW9tuzW',4,DATE '2022-06-21','Visible IPYS publication date','disclosure','IPYS publicó su alerta y citó al jefe de información de El Universal: el equipo técnico había determinado que se trataba de un hackeo y seguía esperando la respuesta de Twitter para recuperar la cuenta.',transaction_timestamp(),transaction_timestamp());

UPDATE incident_attackers SET
	aliases='[]'::jsonb,
	incident_role='unknown',
	observed_summary='Actor no identificado. «goblintown.wtf» fue el nombre visible colocado en la cuenta y «goblintowm.wtf» el dominio fraudulento; ninguno constituye una identidad de actor. Los análisis de billetera no prueban quién obtuvo acceso a @ElUniversal.',
	attribution_confidence='unknown',
	attribution_basis=NULL,
	claim_source_id=NULL,
	updated_at=transaction_timestamp()
WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' AND attacker_id='UFclUDqtixWulbmulGaQ-';

UPDATE incident_classifications SET
	confidence_level='high',
	rationale='El perfil archivado, la declaración del medio preservada por IPYS y fuentes contemporáneas demuestran una toma no autorizada de la cuenta social. La clasificación se limita a la cuenta de Twitter y no implica compromiso de sistemas editoriales.',
	source_id='audit-row99-wayback-eluniversal-20220609',
	updated_at=transaction_timestamp()
WHERE id='ed181e56-5fab-4e44-b0e7-21492ba7443e';

UPDATE incident_vectors SET
	vector='unknown',
	vector_detail='No se publicó el método de acceso inicial a la cuenta. El dominio «goblintowm.wtf» fue el destino de phishing difundido después de la toma y no prueba el vector usado contra El Universal.',
	confidence_level='unknown',
	source_id=NULL,
	updated_at=transaction_timestamp()
WHERE id='70b43042-2f10-483f-98c2-8b6c6a19fb83';

UPDATE incident_impacts SET
	exfiltration_claimed=false,
	exfiltration_confirmed=NULL,
	data_leak_confirmed=NULL,
	contains_payment_data=NULL,
	contains_personal_data=NULL,
	contains_credentials=NULL,
	affected_system_types='["cuenta de Twitter/X", "presencia pública en redes sociales"]'::jsonb,
	exposed_data_types='[]'::jsonb,
	exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL,
	affected_person_count=NULL,
	impact_description='El Universal perdió el control de @ElUniversal al menos entre el 4 y el 21 de junio, con alteración de identidad y exposición de unos 5,1 millones de seguidores a phishing. El sitio web y la cuenta de Instagram del medio siguieron operando. Un usuario alegó perder diez NFT y otras fuentes describieron billeteras relacionadas, pero no existe una cuantificación total validada ni evidencia de filtración interna del diario. La fecha exacta de recuperación no se conoce.',
	service_disrupted=true,
	estimated_downtime_hours=NULL,
	financial_impact=NULL,
	financial_impact_currency=NULL,
	cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL,
	integrity_impacted=true,
	availability_impacted=true,
	data_impacted=NULL,
	people_impacted=true,
	systems_impacted=true,
	money_impacted=NULL,
	service_availability_impacted=true,
	updated_at=transaction_timestamp()
WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW';

UPDATE incident_severity_assessments SET
	severity_level='medium',
	functional_impact='minimal',
	information_impact='integrity_loss',
	recoverability='extended',
	affected_scope='multiple_users',
	critical_service_impact='none',
	public_confidence_impact='limited',
	rationale='La toma alteró una cuenta verificada con unos 5,1 millones de seguidores y privó al medio de control por al menos 17 días, pero su sitio web y otra cuenta social siguieron operando. No se confirmó acceso a sistemas editoriales, filtración interna ni pérdida financiera total.',
	confidence_level='medium',
	updated_at=transaction_timestamp()
WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW';

UPDATE incident_verifications SET
	has_official_statement=true,
	strongest_source_url='https://ipysvenezuela.org/alerta/alerta-ipysve-hackearon-cuenta-de-twitter-de-el-universal/',
	missing_evidence_items='["método de acceso inicial y artefactos técnicos de la toma de cuenta", "identidad o atribución verificable del actor", "fecha y confirmación directa de la recuperación de @ElUniversal", "cuantificación completa e independiente de las pérdidas causadas por el phishing"]'::jsonb,
	conflicting_evidence_items='["la alerta de IPYS fue publicada el 21 de junio, no el 4 de junio", "el nombre visible fue goblintown.wtf mientras el dominio fraudulento cambió la n por m: goblintowm.wtf", "las cifras de diez NFT y de una billetera con 64 NFT/16.5 ETH son observaciones o alegaciones distintas y no deben sumarse ni tratarse como pérdida total"]'::jsonb,
	analyst_notes='["El owner y dos helpers/challenges Luna/xhigh/Fast revisaron esta fila; Root trató cada resultado como propuesta y volvió a inspeccionar el grafo y las fuentes.", "Root renderizó las tres páginas almacenadas, el perfil Wayback, Web3 is Going Just Great y la página IPYS; descargó y leyó el PDF de RedesAyuda y visualizó su página relevante.", "Root inspeccionó individualmente los cuatro estados X exactos añadidos mediante embeds oficiales: 1533537929569751042, 1534839844005978112, 1534845640521523200 y 1532936674216386561; todos estaban visibles y se leyó su contenido, no sólo su estado HTTP.", "La publicación de Instagram CeaA3xqtT4U ya no está disponible directamente, pero su texto completo y la identidad de El Universal se conservan visualmente en IPYS; esto sustenta has_official_statement=true con una limitación explícita.", "Las imágenes de CryptoSlate y BeInCrypto son ilustraciones genéricas; la captura Web3/Wayback y la imagen de IPYS sí muestran el estado o declaración específicos. Todos los resultados de fuente se documentan por separado en el informe.", "No existe duplicado entre los 360 incidentes; el caso IVSS de julio de 2022 comparte modus operandi, pero tiene otra víctima, cuenta, fecha y fuentes."]'::jsonb,
	review_recommendation='retain_with_corrections',
	verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/fast/cli-099-r5;source-helper:gpt-5.6-luna/xhigh/fast/cli-099-source-r6;challenge:gpt-5.6-luna/xhigh/fast/cli-099-source-r9;collab-challenge:gpt-5.6-luna/xhigh/inc-099-challenge-fast-selector-unavailable',
	updated_at=transaction_timestamp()
WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW';

-- Row 100: claim/publication concerning the Bolivarian Navy evaluation board.
UPDATE incidents SET
	title='DataConfirmada publicó una reclamación de TeamHDP sobre archivos de la Junta Permanente de Evaluación de la Armada Bolivariana (junio de 2022)',
	description='El 27 de junio de 2022, DataConfirmada publicó una reclamación atribuida a TeamHDP según la cual el grupo habría obtenido más de 5.000 archivos de la Junta Permanente de Evaluación de la Armada Bolivariana, relacionada con el Ministerio del Poder Popular para la Defensa. La página anunció una primera entrega de 500 archivos y enumeró supuestos contenidos sobre la Guardia de Honor, la DGCIM, el SEBIN, funcionarios y operativos en el exterior. Infobae reprodujo esa publicación; La Patilla y eju.tv reprodujeron o acreditaron el reporte de Infobae y no constituyen corroboración independiente. La página y una imagen de un formulario atribuido a la Junta demuestran que la reclamación y la publicación pública existieron, pero no autentican los materiales ni confirman acceso no autorizado, exfiltración, integridad, confidencialidad, cantidad o alcance. No se encontró declaración oficial, cadena forense pública ni evidencia de interrupción de servicios.',
	updated_at=transaction_timestamp()
WHERE id='UtEfx9noKIrz-w9RUZGW9';

UPDATE incident_evidence_sources SET
	title='Un grupo de hackers venezolanos obtuvo más de 5 mil archivos confidenciales del régimen de Maduro',
	publisher_name='Infobae',
	published_at=DATE '2022-06-27',
	published_at_raw='Visible publication timestamp: 27 June 2022 14:09 EST; JSON-LD datePublished 2022-06-27 18:09:35 UTC',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article and both substantive article images visibly inspected by Root in T3 collaborative browser on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='medium',
	supported_claims='["Infobae attributes to DataConfirmada a TeamHDP claim of more than 5,000 files from the Junta", "Infobae reports that a first 500-file delivery was published", "the alleged categories include Honor Guard, DGCIM, SEBIN, officials and foreign operatives", "the article provides no victim statement, technical method, hashes or forensic chain"]'::jsonb,
	traceability='[{"inspection":"full exact live article rendered and read by Root","checked_at":"2026-09-01"},{"media":"one generic hacker photograph and one purported Junta service-evaluation form visibly inspected; the form contains apparent personal data but has no authenticated provenance","sha256":["b2a8da82fb06dd82cbb6fd7a524a12df169e790c81c9dad04c35994ddfa2b701","86a5a9b93a9dae5012cf177c54136fb28906c078b729432fc6897c895eb635dd"]},{"x_check":"article quotes a purported TeamHDP tweet but supplies no exact status URL"}]'::jsonb,
	uncertainty_explanation='Contemporaneous secondary report derived from DataConfirmada. The public form image is not authenticated and does not prove how it was obtained or validate the claimed count.',
	relevance_explanation='Retained as the principal contemporary secondary report, not as independent proof of compromise or exfiltration.',
	updated_at=transaction_timestamp()
WHERE id='Cll0-MkbTUiDp0z7bIOKC';

UPDATE incident_evidence_sources SET
	title='Hackers venezolanos obtuvieron miles de archivos confidenciales del régimen de Maduro',
	publisher_name='La Patilla; texto acreditado a Infobae',
	published_at=DATE '2022-06-27',
	published_at_raw='Visible publication timestamp: 27 June 2022 14:48; JSON-LD datePublished 2022-06-27 18:48:26 UTC',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article and its substantive image visibly inspected by Root in T3 collaborative browser on 2026-09-01 UTC',
	archived_url='https://web.archive.org/web/20220629161846/https://www.lapatilla.com/2022/06/27/hackers-venezolanos-maduro/',
	source_category='media_report',
	evidence_purpose='timeline',
	confidence_level='low',
	supported_claims='["The page republishes the more-than-5,000-file and first-500-file claims", "the body explicitly says Por Infobae", "it adds no independent artifact, official response or technical validation"]'::jsonb,
	traceability='[{"inspection":"full exact live page visibly rendered and read by Root","checked_at":"2026-09-01"},{"lineage":"body explicitly credits Por Infobae"},{"media":"generic hacker photograph matching the Infobae stock image, not incident evidence","image_sha256":"efcb27ddeec9382c65b0fa9c385e890206973e7c8d6d07f43e97c811d1ae5b66"},{"x_check":"no exact incident-status URL exposed"}]'::jsonb,
	uncertainty_explanation='Derivative republication of Infobae/DataConfirmada; it cannot be counted as independent corroboration.',
	relevance_explanation='Retained only as transparent publication/timeline provenance.',
	updated_at=transaction_timestamp()
WHERE id='LPEbI_EeidrnBYuny1kQr';

UPDATE incident_evidence_sources SET
	title='Un grupo de hackers venezolanos obtuvo más de 5 mil archivos confidenciales del régimen de Maduro',
	publisher_name='eju.tv; fuente acreditada: Infobae.com',
	published_at=DATE '2022-06-27',
	published_at_raw='Visible date: 27 June 2022; HTML time 2022-06-27 14:34:11 -04:00',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live page visibly rendered and read by Root in T3 collaborative browser on 2026-09-01 UTC',
	archived_url='https://web.archive.org/web/20220627185433/https://eju.tv/2022/06/un-grupo-de-hackers-venezolanos-obtuvo-mas-de-5-mil-archivos-confidenciales-del-regimen-de-maduro/',
	source_category='media_report',
	evidence_purpose='timeline',
	confidence_level='low',
	supported_claims='["The page republishes the more-than-5,000-file and first-500-file claims", "the page explicitly labels its source as Infobae.com", "it supplies no independent artifact, victim response or technical validation"]'::jsonb,
	traceability='[{"inspection":"full exact live page visibly rendered and read by Root","checked_at":"2026-09-01"},{"lineage":"visible label Fuente: Infobae.com"},{"media":"no substantive incident image rendered on the current page"},{"x_check":"no exact incident-status URL exposed"}]'::jsonb,
	uncertainty_explanation='Derivative republication of Infobae/DataConfirmada; it cannot be counted as independent corroboration.',
	relevance_explanation='Retained only as transparent publication/timeline provenance.',
	updated_at=transaction_timestamp()
WHERE id='hzI_bpnYKdAtQKpXRmIJB';

UPDATE incident_evidence_sources SET
	title='The Penguin Unmasked: Inside TeamHDP — The Venezuelan Hacktivist Group That Hacks Airports, Deploys Ransomware, and Blackmails Its Own People',
	publisher_name='Ringmast4r / Patrick Quirk',
	published_at=DATE '2026-02-23',
	published_at_raw='Visible and JSON-LD publication timestamp: 23 February 2026 04:44:22 UTC',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article rendered and the incident-specific passage read by Root in T3 collaborative browser on 2026-09-01 UTC',
	source_category='security_research',
	evidence_purpose='context',
	confidence_level='low',
	language='en',
	supported_claims='["The retrospective timeline repeats a June 2022 TeamHDP Ministry of Defense/Junta claim of more than 5,000 files", "the article supplies no incident-specific artifact, victim statement or forensic validation", "the same article is broad actor-profile context and is reused on another distinct registry incident"]'::jsonb,
	traceability='[{"inspection":"full live article rendered and target paragraph read by Root","checked_at":"2026-09-01"},{"media":"current substantive images are broad article/author context and do not evidence this incident"},{"x_check":"no exact target-incident X status used as proof"}]'::jsonb,
	uncertainty_explanation='Retrospective secondary OSINT synthesis. It repeats the claim and is not independent confirmation of the 2022 event.',
	relevance_explanation='Retained only as low-confidence actor/campaign context; the shared URL does not make row 100 a duplicate of row 93.',
	updated_at=transaction_timestamp()
WHERE id='MMIHHjHhbXpHxp550OZ_p';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language) VALUES
('audit-row100-dataconfirmada-part1-20220627','UtEfx9noKIrz-w9RUZGW9',5,'https://www.dataconfirmada.com/team-hdp-vulnera-seguridad-del-ministerio-de-la-defensa-y-filtra-mas-de-5-mil-archivos-confidenciales-parte-i/','Team HDP vulnera seguridad del Ministerio de la Defensa y filtra más de 5 mil archivos confidenciales (PARTE I)','Data Confirmada',DATE '2022-06-27','Archived page JSON-LD datePublished 2022-06-27 00:59:29 UTC and dateModified 2022-06-27 13:57:06 UTC',transaction_timestamp(),'Live page was Cloudflare-blocked for Root; exact 2022-06-27 Wayback body and metadata were downloaded/read, target image was downloaded and visibly inspected, and all seven exposed exact X statuses were individually opened in official browser embeds on 2026-09-01 UTC','media_report','primary','low',NULL,'["The page itself makes a TeamHDP-attributed claim of more than 5,000 files from the Junta", "it announces a first public delivery of 500 files", "it lists alleged Honor Guard, DGCIM, SEBIN, official and foreign-operative content", "it exposes seven exact TeamHDP-attributed X links and public file links", "the page proves the claim/publication existed but does not authenticate the files or prove unauthorized access"]'::jsonb,'[{"inspection":"exact 2022-06-27 Wayback HTML body and JSON-LD downloaded and read by Root after current live page returned Cloudflare","checked_at":"2026-09-01","archive":"https://web.archive.org/web/20220627142051/https://www.dataconfirmada.com/team-hdp-vulnera-seguridad-del-ministerio-de-la-defensa-y-filtra-mas-de-5-mil-archivos-confidenciales-parte-i/"},{"media":"article hero is an editorial composite, not a technical artifact","image_sha256":"a46c3295de8aabc3ecc8c01f8a6c18b1bd288f4476a6ce26dc154887669afffb"},{"x_check":"official browser embeds for exact statuses 1541259842953912321, 1541261463662239744, 1541264767154896898, 1541268112363986944, 1541272828766478336, 1541273452010737666 and 1541283671159742465 each visibly returned Not found; none was accepted from HTTP status or quoted HTML"},{"safety":"linked PDF/ZIP materials were not downloaded or authenticated; public-link existence was preserved without treating leaked files as verified"}]'::jsonb,
	'Primary only for the existence and wording of the public claim/publication. The publisher is not shown to be the actor, all seven original X posts are currently unavailable, and there is no victim confirmation, chain of custody or forensic validation.',
	'Added as the direct contemporaneous publication underlying the three media copies; classification and attribution remain low-confidence and claim-scoped.',transaction_timestamp(),transaction_timestamp(),'https://web.archive.org/web/20220627142051/https://www.dataconfirmada.com/team-hdp-vulnera-seguridad-del-ministerio-de-la-defensa-y-filtra-mas-de-5-mil-archivos-confidenciales-parte-i/','es');

UPDATE incident_date_summaries SET
	probable_start_date=NULL,
	publicly_reported_at=DATE '2022-06-27',
	attacker_claimed_at=DATE '2022-06-27',
	official_statement_date=NULL,
	primary_timeline_date=DATE '2022-06-27',
	best_estimated_incident_date_confidence='low',
	updated_at=transaction_timestamp()
WHERE incident_id='UtEfx9noKIrz-w9RUZGW9';

DELETE FROM incident_chronology_events WHERE id='pF52Htj_TuaCN0l7rRNF7' AND incident_id='UtEfx9noKIrz-w9RUZGW9';

UPDATE incident_chronology_events SET
	sequence=1,
	event_date_raw='DataConfirmada publication and claim date; not a confirmed compromise date',
	event_type='claim',
	description='DataConfirmada publicó una reclamación atribuida a TeamHDP sobre más de 5.000 archivos de la Junta Permanente de Evaluación. La fecha acredita la reclamación pública, no acceso no autorizado ni autenticidad de los materiales.',
	updated_at=transaction_timestamp()
WHERE id='nZNpM1md_vk9cGrimoF3f';

UPDATE incident_chronology_events SET
	sequence=2,
	event_date_raw='DataConfirmada first-part publication date',
	event_type='publication',
	description='DataConfirmada anunció una primera entrega pública de 500 archivos y expuso enlaces a materiales. La existencia de la publicación no autentica los archivos ni confirma su origen, cantidad, confidencialidad o método de obtención.',
	updated_at=transaction_timestamp()
WHERE id='aBuE18B_8b1mv-isaSe6F';

UPDATE incident_victims SET
	name='Junta Permanente de Evaluación de la Armada Bolivariana',
	updated_at=transaction_timestamp()
WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' AND victim_id='T_tRxcmrwVj84ZFTbSbIJ';

UPDATE incident_attackers SET
	incident_role='claimed_actor',
	observed_summary='DataConfirmada atribuyó la reclamación y la publicación a TeamHDP. Los siete estados X exactos enlazados por esa página devolvieron «Not found» en inspección individual de navegador, y no existe atribución forense o confirmación oficial.',
	attribution_confidence='low',
	attribution_basis='actor_claim',
	claim_source_id='audit-row100-dataconfirmada-part1-20220627',
	updated_at=transaction_timestamp()
WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' AND attacker_id='vkTBRBHSOzCVdcOhyH66K';

UPDATE incident_classifications SET
	confidence_level='low',
	rationale='DataConfirmada publicó una reclamación y enlaces a materiales atribuidos a TeamHDP. La categoría representa la supuesta divulgación de información confidencial, pero no confirma acceso, exfiltración, autenticidad, cantidad o impacto.',
	source_id='audit-row100-dataconfirmada-part1-20220627',
	updated_at=transaction_timestamp()
WHERE id='c7d5ff74-1204-441e-85da-e5fde3f6abe8';

UPDATE incident_vectors SET
	vector='unknown',
	vector_detail='No se publicó evidencia verificable del vector de acceso inicial ni se estableció que hubiera acceso no autorizado.',
	confidence_level='unknown',
	source_id=NULL,
	updated_at=transaction_timestamp()
WHERE id='295c584c-5f21-4c45-b826-a9927be5a326';

UPDATE incident_impacts SET
	exfiltration_claimed=true,
	exfiltration_confirmed=NULL,
	data_leak_confirmed=NULL,
	contains_payment_data=NULL,
	contains_personal_data=NULL,
	contains_credentials=NULL,
	affected_system_types='["archivos o sistemas de defensa alegados"]'::jsonb,
	exposed_data_types='["documentos internos o expedientes de evaluación alegados"]'::jsonb,
	exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL,
	affected_person_count=NULL,
	impact_description='DataConfirmada afirmó que TeamHDP obtuvo más de 5.000 archivos y publicó una primera entrega de 500; una imagen pública aparenta ser un formulario de evaluación de la Junta. No se autenticaron los materiales, su origen, el conteo, la confidencialidad, el acceso no autorizado ni la exfiltración. No se halló prueba de interrupción. El valor obligatorio service_disrupted=false expresa ausencia de evidencia de indisponibilidad, no una disponibilidad normal verificada.',
	service_disrupted=false,
	estimated_downtime_hours=NULL,
	financial_impact=NULL,
	financial_impact_currency=NULL,
	cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL,
	integrity_impacted=NULL,
	availability_impacted=NULL,
	data_impacted=NULL,
	people_impacted=NULL,
	systems_impacted=NULL,
	money_impacted=NULL,
	service_availability_impacted=NULL,
	updated_at=transaction_timestamp()
WHERE incident_id='UtEfx9noKIrz-w9RUZGW9';

UPDATE incident_severity_assessments SET
	severity_level='medium',
	functional_impact='none',
	information_impact='suspected',
	recoverability='unknown',
	affected_scope='organization',
	critical_service_impact='none',
	public_confidence_impact='limited',
	rationale='La publicación alegó una divulgación potencialmente sensible, pero acceso, autenticidad, confidencialidad, cantidad y alcance no están confirmados. No se documentó interrupción operativa o de un servicio crítico; por ello la severidad es cautelar y de baja confianza.',
	confidence_level='low',
	updated_at=transaction_timestamp()
WHERE incident_id='UtEfx9noKIrz-w9RUZGW9';

UPDATE incident_verifications SET
	has_official_statement=false,
	strongest_source_url='https://www.dataconfirmada.com/team-hdp-vulnera-seguridad-del-ministerio-de-la-defensa-y-filtra-mas-de-5-mil-archivos-confidenciales-parte-i/',
	missing_evidence_items='["declaración de la Armada o del Ministerio que confirme o niegue el incidente", "copia autenticada, hashes o cadena forense de los archivos alegados", "confirmación independiente del acceso no autorizado, exfiltración y conteo de archivos"]'::jsonb,
	conflicting_evidence_items='["La Patilla acredita el texto como Por Infobae y eju.tv como Fuente: Infobae.com; la aparente corroboración de tres medios procede de la misma cadena DataConfirmada/Infobae", "la cronología de octubre de 2021 pertenecía al evento DGCIM/SEBIN y fue retirada de esta fila", "el formulario visible aparenta corresponder a la Junta pero carece de autenticación y procedencia forense"]'::jsonb,
	analyst_notes='["El owner, dos helpers/challenges Luna/xhigh/Fast y un challenge Luna/xhigh de colaboración revisaron individualmente esta fila; Root trató todos los resultados como propuestas y volvió a inspeccionar el grafo.", "Root renderizó y leyó Infobae, La Patilla, eju.tv y Ringmast4r; descargó y leyó el HTML archivado exacto de DataConfirmada porque la página actual mostró Cloudflare.", "Root inspeccionó visualmente las dos imágenes sustantivas de Infobae, la imagen de La Patilla y el hero de DataConfirmada. Una imagen aparenta ser un formulario de la Junta, pero ninguna cadena de custodia o autenticación prueba su origen.", "Los siete estados X exactos expuestos por DataConfirmada —1541259842953912321, 1541261463662239744, 1541264767154896898, 1541268112363986944, 1541272828766478336, 1541273452010737666 y 1541283671159742465— fueron abiertos uno por uno en embeds oficiales y todos mostraron Not found; no se aceptó curl ni estado HTTP como prueba.", "Por seguridad, los PDF/ZIP enlazados como supuestos materiales filtrados no fueron descargados ni autenticados. La existencia pública de enlaces se conserva como procedencia, no como validación del contenido.", "No hay duplicado entre 360 incidentes. Los casos Armada de 2017/2024 y DGCIM de 2021 tienen fechas, actores, víctimas o superficies distintas; la reutilización del artículo Ringmast4r en la fila 93 es contexto compartido, no duplicidad."]'::jsonb,
	review_recommendation='retain_with_corrections',
	verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/fast/cli-100;source-helper:gpt-5.6-luna/xhigh/fast/cli-100-source-r6;challenge:gpt-5.6-luna/xhigh/fast/cli-100-source-r9;collab-challenge:gpt-5.6-luna/xhigh/inc-100-challenge-fast-selector-unavailable',
	updated_at=transaction_timestamp()
WHERE incident_id='UtEfx9noKIrz-w9RUZGW9';

DO $$ DECLARE n integer; BEGIN
	SELECT count(*) INTO n FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id AND e.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id AND e.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) q;
	IF n<>0 THEN RAISE EXCEPTION 'Batch 98 dangling refs'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW')<>10
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW')<>4
		OR (SELECT count(*) FROM record_translations WHERE record_id IN (
			SELECT 'm4gbJkgk3rEA1rMW9tuzW' UNION ALL
			SELECT id FROM incident_evidence_sources WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' UNION ALL
			SELECT id FROM incident_chronology_events WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' UNION ALL
			SELECT id::text FROM incident_classifications WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' UNION ALL
			SELECT id::text FROM incident_vectors WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' UNION ALL
			SELECT attacker_id FROM incident_attackers WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' UNION ALL
			SELECT victim_id FROM incident_victims WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW' UNION ALL
			SELECT incident_id||':'||victim_id FROM incident_victims WHERE incident_id='m4gbJkgk3rEA1rMW9tuzW'
		))<>3
	THEN RAISE EXCEPTION 'Batch 98 row 99 final graph count'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='UtEfx9noKIrz-w9RUZGW9')<>5
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='UtEfx9noKIrz-w9RUZGW9')<>2
		OR (SELECT count(*) FROM record_translations WHERE record_id IN (
			SELECT 'UtEfx9noKIrz-w9RUZGW9' UNION ALL
			SELECT id FROM incident_evidence_sources WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
			SELECT id FROM incident_chronology_events WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
			SELECT id::text FROM incident_classifications WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
			SELECT id::text FROM incident_vectors WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
			SELECT attacker_id FROM incident_attackers WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
			SELECT victim_id FROM incident_victims WHERE incident_id='UtEfx9noKIrz-w9RUZGW9' UNION ALL
			SELECT incident_id||':'||victim_id FROM incident_victims WHERE incident_id='UtEfx9noKIrz-w9RUZGW9'
		))<>5
	THEN RAISE EXCEPTION 'Batch 98 row 100 final graph count'; END IF;
END $$;

COMMIT;
