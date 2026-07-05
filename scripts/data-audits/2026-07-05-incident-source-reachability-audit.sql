-- Incident source reachability and specificity audit.
--
-- Scope:
-- - replace stale DarkForums mirrors with public darkforums.ru mirrors verified
--   by matching the thread title and incident subject;
-- - add public corroboration where single-source rows depended on unavailable
--   forum/onion URLs;
-- - remove records whose only evidence is a dead X post, an auth-gated catalog,
--   or a non-specific campaign source.
--
-- Important: these changes do not confirm actor claims. Forum and OSINT posts
-- remain claims unless corroborated by official or independent analysis.

BEGIN;

WITH replacements (incident_id, source_id, old_url, new_url) AS (
	VALUES
		('tu67M26YKuaan8PUYVc5t', 'wFln1fzZx5N2-s7fNJMyi', 'https://darkforums.su/Thread-DATABASE-Payrolls-of-the-Ministry-of-Education-Defense-and-Health-of-Venezuela-2026-425k', 'https://darkforums.ru/Thread-DATABASE-Payrolls-of-the-Ministry-of-Education-Defense-and-Health-of-Venezuela-2026-425k'),
		('mSbWQM0bLBm_nDhFKDGFT', 'E2XGocX1qzvs_AHCxZLkJ', 'https://darkforums.su/Thread-DATABASE-L4TAMFUCK3RS-BD-INTT-Venezuela-2026-788k-Records-National-Transit-Registry', 'https://darkforums.ru/Thread-DATABASE-L4TAMFUCK3RS-BD-INTT-Venezuela-2026-788k-Records-National-Transit-Registry'),
		('Wsjt1BbW2PvA7Ck3Ue65K', 'uRxZwAQKcIJpkZTnsgFKM', 'https://darkforums.su/Thread-DATABASE-L4TAMFUCK3R-BD-DIGITEL-2026-VENEZUELA-394K-USERS-DATA', 'https://darkforums.ru/Thread-DATABASE-L4TAMFUCK3R-BD-DIGITEL-2026-VENEZUELA-394K-USERS-DATA'),
		('0C95VXPGeZUF9-KR3umCV', 'my0nGqhrTf3_WJlatoq6J', 'https://darkforums.su/Thread-VENEZUELA-SUNACOOP-58-2K-INFORMATION-CONFIDENTIAL-02-06-2026', 'https://darkforums.ru/Thread-VENEZUELA-SUNACOOP-58-2K-INFORMATION-CONFIDENTIAL-02-06-2026'),
		('cn6r31fd9pAfncxYnCb30', 'KU2altDDbKLtlg0GyEal4', 'https://darkforums.su/Thread-VENEZUELA-SENIAT-24-MILLION-CONFIDENTIAL-DATA-30-GB-01-06-2026', 'https://darkforums.ru/Thread-VENEZUELA-SENIAT-24-MILLION-CONFIDENTIAL-DATA-30-GB-01-06-2026'),
		('W4lrlzhOG90zuhbxGMPr5', 't2is03oGgzO_pRWolBb7g', 'https://darkforums.su/Thread-DATABASE-MOVISTAR-VENEZUELA-2026-DB-4-15-Million-Customer-Numbers', 'https://darkforums.ru/Thread-DATABASE-MOVISTAR-VENEZUELA-2026-DB-4-15-Million-Customer-Numbers'),
		('p5tNkLSwcRYS-w5hhzwqy', 'bGTN3tcj8rK4Rj3RH49u6', 'https://darkforums.su/Thread-DATABASE-CANTV-ABA-ULTRA-Venezuela-2026-7-5K-Personal-Data-4K-Data-OLT-GPON-Fiber-Optic', 'https://darkforums.ru/Thread-DATABASE-CANTV-ABA-ULTRA-Venezuela-2026-7-5K-Personal-Data-4K-Data-OLT-GPON-Fiber-Optic'),
		('xI-WLDZtAkOK6KaI8NQG7', 'Tm9vzfb-rZNEdVVLeV12I', 'https://darkforums.su/Thread-VENEZUELA-APP-RIDERY-12K-DRIVERS-INFORMATION-CONFIDENTIAL-13-05-2026', 'https://darkforums.ru/Thread-VENEZUELA-APP-RIDERY-12K-DRIVERS-INFORMATION-CONFIDENTIAL-13-05-2026'),
		('y3gqgb0mfajM5DddGQAF4', 'FjYVAgpGTgvaWARHgPS-M', 'https://darkforums.su/Thread-DATABASE-Full-SAIME-DB-35-2M-SAREN-Birth-Certificates-13-4M-Carnet-Fronterizo-92K', 'https://darkforums.ru/Thread-DATABASE-Full-SAIME-DB-35-2M-SAREN-Birth-Certificates-13-4M-Carnet-Fronterizo-92K'),
		('MI2toi6FSKEMLPkCb8NE7', 'fRseAcET7Eon-IelmKGt6', 'https://darkforums.su/Thread-DATABASE-MOVILNET-200K-PHONE-NUMBERS-SENSITIVE-DATA-LEAK-2026-VENEZUELA', 'https://darkforums.ru/Thread-DATABASE-MOVILNET-200K-PHONE-NUMBERS-SENSITIVE-DATA-LEAK-2026-VENEZUELA'),
		('W-il9FSVwlPWd8kJoAUUm', 'S0VDVOUFHmOmG-ik1T7Cz', 'https://darkforums.su/Thread-credix-net-Fibextelecom-credit-service-Data-leak-44548-rows-Venezuela', 'https://darkforums.ru/Thread-credix-net-Fibextelecom-credit-service-Data-leak-44548-rows-Venezuela'),
		('L5V1o_pVhQ9HJAgiZQbJp', '6wsdBvB2iZP2w81tUul6s', 'https://darkforums.su/Thread-DATABASE-pepelmao-smartbuy-online-Complete-database-leak-Venezuela', 'https://darkforums.ru/Thread-DATABASE-pepelmao-smartbuy-online-Complete-database-leak-Venezuela'),
		('IrP50tiPyqlt8YMmHyZoh', 'pgJ4q2O6h7qSejqAyD-WS', 'https://darkforums.su/Thread-DATABASE-SENIAT-2026-VENEZUELA-13-8M-DATA-RECORDS-EMAILS-ADDRESSES-AND-PHONE-NUMBERS', 'https://darkforums.ru/Thread-DATABASE-SENIAT-2026-VENEZUELA-13-8M-DATA-RECORDS-EMAILS-ADDRESSES-AND-PHONE-NUMBERS'),
		('4nlch1dTjv2LHI_Pb_srO', 'MmQWjPVmcHMQNFEuTbXMe', 'https://darkforums.su/Thread-Document-National-Electric-System-SEN-CORPOELEC-Venezuela-2026', 'https://darkforums.ru/Thread-Document-National-Electric-System-SEN-CORPOELEC-Venezuela-2026'),
		('VXbVQQ0ZLMSuH-O4VfyAl', 'BvX-4Tf_9xzkL6iQ49eDh', 'https://darkforums.su/Thread-Document-MRW-VENEZUELA-7-6-MILLIONS-CONFIDENTIAL-DATA-14-04-2026', 'https://darkforums.ru/Thread-Document-MRW-VENEZUELA-7-6-MILLIONS-CONFIDENTIAL-DATA-14-04-2026'),
		('c-pMalXMyanDpySaZtJXj', 'KbjukYY2l3QMYakI-4mcl', 'https://darkforums.su/Thread-Document-RAFFLES-VENEZUELA-26-MILLIONS-CONFIDENTIAL-DATA-03-04-2026', 'https://darkforums.ru/Thread-Document-RAFFLES-VENEZUELA-26-MILLIONS-CONFIDENTIAL-DATA-03-04-2026'),
		('Z0HiCp8XQUAwE2ppKVhLQ', 'C9ZRWXa56rO65cGME6Xuk', 'https://darkforums.su/Thread-Document-AIRLINE-QUOVADIS-VENEZUELA-43K-CONFIDENTIAL-DATA-17-03-2026', 'https://darkforums.ru/Thread-Document-AIRLINE-QUOVADIS-VENEZUELA-43K-CONFIDENTIAL-DATA-17-03-2026'),
		('zkrb6VuxAWwoUb9IMsUYg', 'dxrxR86CdunWZT2gk0nee', 'https://darkforums.su/Thread-Document-BT-TRAVEL-VENEZUELA-90K-CONFIDENTIAL-DATA-16-03-2026', 'https://darkforums.ru/Thread-Document-BT-TRAVEL-VENEZUELA-90K-CONFIDENTIAL-DATA-16-03-2026'),
		('nx4NOkggZBo1YjurOQKWj', 'xKJ0GBtri9LMHOi73soWU', 'https://darkforums.me/Thread-CASHEA-APP-VENEZUELA-79-MILLION-CONFIDENTIAL-DATA-46-5-GB-21-02-2026--67988', 'https://darkforums.ru/Thread-CASHEA-APP-VENEZUELA-79-MILLION-CONFIDENTIAL-DATA-46-5-GB-21-02-2026'),
		('bNj0BhOusDCN5Ju0lkGDc', 'NKdP-8_xqgmwjbwL4w8jW', 'https://darkforums.me/Thread-Full-Access-To-The-Banco-Central-de-Venezuela-BCV-Webmail-System', 'https://darkforums.ru/Thread-Full-Access-To-The-Banco-Central-de-Venezuela-BCV-Webmail-System'),
		('XkeMKxe-WacUJAUTbJGry', '1v7nzDj-KL2C29n6DuT38', 'https://darkforums.su/Thread-Document-VENEZUELA-ARMED-FORCES-MASSIVE-420GB-23-01-2026', 'https://darkforums.ru/Thread-Document-VENEZUELA-ARMED-FORCES-MASSIVE-420GB-23-01-2026'),
		('Sn0Bjgf3qBb0yHMdJUQSi', 'Obxoxd0DqwSOieyPGMjU9', 'https://darkforums.io/Thread-Document-VENEZUELA-INTT-500GB-National-Institute-of-Land-Transportation-16-01-2026', 'https://darkforums.ru/Thread-Document-VENEZUELA-INTT-500GB-National-Institute-of-Land-Transportation-16-01-2026'),
		('jfLw0wzIKIkOI8K-75zz4', 'NoozHPHt27zgTZTyN00SD', 'https://darkforums.io/Thread-VENEZUELA-CHACAO-POLICE-31-7GB-25-12-2025', 'https://darkforums.ru/Thread-VENEZUELA-CHACAO-POLICE-31-7GB-25-12-2025'),
		('X6OzPo3gmSFVO9vjcVjrQ', 'TCeOAO0nV_QqcO1iJgID1', 'https://darkforums.io/Thread-VENEZUELA-207-5GB-PNB-Bolivarian-National-Police-Update-20-12-2025', 'https://darkforums.ru/Thread-VENEZUELA-207-5GB-PNB-Bolivarian-National-Police-Update-20-12-2025'),
		('W1NaT2JPiU9DW5LfA4FpZ', 'zadvZYEfCqhwwSK_FjFSz', 'https://darkforums.st/Thread-VENEZUELA-CPNB-Bolivarian-National-Police-Corps-16-10-2025', 'https://darkforums.ru/Thread-VENEZUELA-CPNB-Bolivarian-National-Police-Corps-16-10-2025'),
		('eK5BJtAAjsb4kUVuZREJP', 'cRrDNC2fk49h6SDvYzOPt', 'https://darkforums.st/Thread-DATABASE-Bolivarian-National-Police-Database-27k-Images-txt-With-ID-Numbers-And-Full-Names', 'https://darkforums.ru/Thread-DATABASE-Bolivarian-National-Police-Database-27k-Images-txt-With-ID-Numbers-And-Full-Names'),
		('560eMcWQgGkFvLRncyAXL', 'be3d5Tpw5VzGu0bPwPJnc', 'https://darkforums.st/Thread-Document-%F0%9F%98%8E%F0%9F%91%BD%E2%9C%A8Free-30k-Venezuelan-Military-Data-3k-with-images-ID-numbers-and-emails%E2%9C%A8%F0%9F%91%BD%F0%9F%98%8E', 'https://darkforums.ru/Thread-Document-%F0%9F%98%8E%F0%9F%91%BD%E2%9C%A8Free-30k-Venezuelan-Military-Data-3k-with-images-ID-numbers-and-emails%E2%9C%A8%F0%9F%91%BD%F0%9F%98%8E'),
		('Y30st5avYxNuYezJU1Xs-', 'BneUJcZ4qRoJgwtsRANy-', 'https://darkforums.st/Thread-VENEZUELA-CORDIALITO-leaks-betting-house-423K-lines', 'https://darkforums.ru/Thread-VENEZUELA-CORDIALITO-leaks-betting-house-423K-lines'),
		('bGTC2o7fJirGLxWk_LbO4', 'X0TcZiOWWLHg387AuCYCF', 'https://darkforums.st/Thread-VENEZUELA-Bolivarian-Militia-UPDATED-163-5k-15-2GB', 'https://darkforums.ru/Thread-VENEZUELA-Bolivarian-Militia-UPDATED-163-5k-15-2GB'),
		('hmCHt9azYwsS4glqtZiNw', 'h3U3sUqylHXLU1wMZSW0w', 'https://darkforums.st/Thread-DATABASE-%F0%9F%94%A5%F0%9F%9A%A8-Data-Leak-of-Venezuelan-Mining-Companies-RIF-Email-Phone-Number-%F0%9F%9A%A8%F0%9F%94%A5', 'https://darkforums.ru/Thread-DATABASE-%F0%9F%94%A5%F0%9F%9A%A8-Data-Leak-of-Venezuelan-Mining-Companies-RIF-Email-Phone-Number-%F0%9F%9A%A8%F0%9F%94%A5'),
		('rPyrjUP4sQsDUrxICc576', 'j7qLKLkNwhGpv_UgIFgdT', 'https://darkforums.st/Thread-National-Armed-Forces-of-Venezuela-and-main-entities-corrupt-UPDATE-DATA-27-09-2025', 'https://darkforums.ru/Thread-National-Armed-Forces-of-Venezuela-and-main-entities-corrupt-UPDATE-DATA-27-09-2025'),
		('YAgw_eo4-h0swB4zTV7no', 'nkXNiLzRguPwWOuG4RvD8', 'https://darkforums.st/Thread-DATABASE-LEAK-inces-gob-ve-%E2%80%94-18-8K-Venezuelan-Citizens-PII-Patria-Codes-Hashes', 'https://darkforums.ru/Thread-DATABASE-LEAK-inces-gob-ve-%E2%80%94-18-8K-Venezuelan-Citizens-PII-Patria-Codes-Hashes'),
		('zFDq1lOrlksdsQv29iOEt', '8qht4qQUE6IeidgyAXSfs', 'https://darkforums.st/Thread-DATABASE-Universidad-de-carabobo-VENEZUELA', 'https://darkforums.ru/Thread-DATABASE-Universidad-de-carabobo-VENEZUELA'),
		('pcsfoOIJN7m2d4mOfQzfZ', 'Ln2-z5vZlHF_OtDkHZR6p', 'https://darkforums.st/Thread-DATABASE-GOBIERNO-BOLIVARIANO-DE-VENEZUELA', 'https://darkforums.ru/Thread-DATABASE-GOBIERNO-BOLIVARIANO-DE-VENEZUELA')
)
UPDATE incident_evidence_sources es
SET
	url = r.new_url,
	publisher_name = 'darkforums.ru',
	uncertainty_explanation = concat_ws(
		E'\n\n',
		nullif(es.uncertainty_explanation, ''),
		'2026-07-05 source audit: stale/unresolving DarkForums URL replaced with a publicly reachable darkforums.ru mirror after matching the thread title and incident subject. Treat as an actor/forum claim, not independent confirmation.'
	),
	updated_at = now()
FROM replacements r
WHERE es.id = r.source_id
	AND es.incident_id = r.incident_id;

WITH replacements (incident_id, old_url, new_url) AS (
	VALUES
		('bNj0BhOusDCN5Ju0lkGDc', 'https://darkforums.me/Thread-Full-Access-To-The-Banco-Central-de-Venezuela-BCV-Webmail-System', 'https://darkforums.ru/Thread-Full-Access-To-The-Banco-Central-de-Venezuela-BCV-Webmail-System'),
		('X6OzPo3gmSFVO9vjcVjrQ', 'https://darkforums.io/Thread-VENEZUELA-207-5GB-PNB-Bolivarian-National-Police-Update-20-12-2025', 'https://darkforums.ru/Thread-VENEZUELA-207-5GB-PNB-Bolivarian-National-Police-Update-20-12-2025'),
		('W1NaT2JPiU9DW5LfA4FpZ', 'https://darkforums.st/Thread-VENEZUELA-CPNB-Bolivarian-National-Police-Corps-16-10-2025', 'https://darkforums.ru/Thread-VENEZUELA-CPNB-Bolivarian-National-Police-Corps-16-10-2025'),
		('eK5BJtAAjsb4kUVuZREJP', 'https://darkforums.st/Thread-DATABASE-Bolivarian-National-Police-Database-27k-Images-txt-With-ID-Numbers-And-Full-Names', 'https://darkforums.ru/Thread-DATABASE-Bolivarian-National-Police-Database-27k-Images-txt-With-ID-Numbers-And-Full-Names'),
		('Y30st5avYxNuYezJU1Xs-', 'https://darkforums.st/Thread-VENEZUELA-CORDIALITO-leaks-betting-house-423K-lines', 'https://darkforums.ru/Thread-VENEZUELA-CORDIALITO-leaks-betting-house-423K-lines'),
		('bGTC2o7fJirGLxWk_LbO4', 'https://darkforums.st/Thread-VENEZUELA-Bolivarian-Militia-UPDATED-163-5k-15-2GB', 'https://darkforums.ru/Thread-VENEZUELA-Bolivarian-Militia-UPDATED-163-5k-15-2GB'),
		('hmCHt9azYwsS4glqtZiNw', 'https://darkforums.st/Thread-DATABASE-%F0%9F%94%A5%F0%9F%9A%A8-Data-Leak-of-Venezuelan-Mining-Companies-RIF-Email-Phone-Number-%F0%9F%9A%A8%F0%9F%94%A5', 'https://darkforums.ru/Thread-DATABASE-%F0%9F%94%A5%F0%9F%9A%A8-Data-Leak-of-Venezuelan-Mining-Companies-RIF-Email-Phone-Number-%F0%9F%9A%A8%F0%9F%94%A5'),
		('rPyrjUP4sQsDUrxICc576', 'https://darkforums.st/Thread-National-Armed-Forces-of-Venezuela-and-main-entities-corrupt-UPDATE-DATA-27-09-2025', 'https://darkforums.ru/Thread-National-Armed-Forces-of-Venezuela-and-main-entities-corrupt-UPDATE-DATA-27-09-2025'),
		('YAgw_eo4-h0swB4zTV7no', 'https://darkforums.st/Thread-DATABASE-LEAK-inces-gob-ve-%E2%80%94-18-8K-Venezuelan-Citizens-PII-Patria-Codes-Hashes', 'https://darkforums.ru/Thread-DATABASE-LEAK-inces-gob-ve-%E2%80%94-18-8K-Venezuelan-Citizens-PII-Patria-Codes-Hashes'),
		('zFDq1lOrlksdsQv29iOEt', 'https://darkforums.st/Thread-DATABASE-Universidad-de-carabobo-VENEZUELA', 'https://darkforums.ru/Thread-DATABASE-Universidad-de-carabobo-VENEZUELA'),
		('pcsfoOIJN7m2d4mOfQzfZ', 'https://darkforums.st/Thread-DATABASE-GOBIERNO-BOLIVARIANO-DE-VENEZUELA', 'https://darkforums.ru/Thread-DATABASE-GOBIERNO-BOLIVARIANO-DE-VENEZUELA')
)
UPDATE incident_verifications v
SET
	strongest_source_url = r.new_url,
	analyst_notes = v.analyst_notes || '["2026-07-05 source audit: strongest source URL updated to reachable darkforums.ru mirror; claim remains unconfirmed unless otherwise corroborated."]'::jsonb,
	updated_at = now()
FROM replacements r
WHERE v.incident_id = r.incident_id
	AND v.strongest_source_url = r.old_url;

-- Public corroboration for cases previously depending on unavailable primary URLs.
INSERT INTO incident_evidence_sources (
	id,
	incident_id,
	display_order,
	url,
	title,
	publisher_name,
	published_at,
	accessed_at,
	source_category,
	evidence_purpose,
	confidence_level,
	supported_claims,
	language,
	uncertainty_explanation,
	relevance_explanation
)
VALUES
	(
		'audit-src-360net-vecert-x-20260705',
		'46IsQOWu3K4CIxB9dTSwC',
		2,
		'https://x.com/VECERTRadar/status/2053809620410335454',
		'VECERT Radar: alleged infrastructure data leak - 360NET C.A. / fibra360.net',
		'VECERT Radar / X',
		'2026-05-11',
		now(),
		'social_media',
		'corroborating',
		'medium',
		'["public OSINT post", "360NET C.A.", "fibra360.net", "prtsc", "alleged infrastructure data exposure", "unconfirmed"]'::jsonb,
		'en',
		'Public X metadata is visible and names the claim, but this is a secondary OSINT post and does not confirm the compromise or the authenticity of any data.',
		'Adds a clearnet public source for the 360NET claim so the record no longer depends only on an onion forum URL.'
	),
	(
		'audit-src-bancrecer-brinztech-20260705',
		'G1GVPdn0UIpFp3QyHuWVw',
		2,
		'https://www.brinztech.com/breach-alerts/brinztech-alert-the-alleged-database-of-bancrecer-venezuela-is-on-sale/',
		'Brinztech Alert: The Alleged Database of Bancrecer Venezuela is on Sale',
		'Brinztech',
		'2026-02-13',
		now(),
		'security_research',
		'corroborating',
		'medium',
		'["Bancrecer Venezuela", "65,000 records", "alleged database sale", "financial records", "unconfirmed"]'::jsonb,
		'en',
		'Secondary breach-alert source; it reports the marketplace claim but does not independently prove that the data is authentic.',
		'Directly names Bancrecer Venezuela and the alleged 65,000-record database sale, providing public corroboration for the existing actor-claim record.'
	),
	(
		'audit-src-bancrecer-vecert-x-20260705',
		'G1GVPdn0UIpFp3QyHuWVw',
		3,
		'https://x.com/VECERTRadar/status/2021794473026400522',
		'VECERT Radar: Bancrecer Venezuela data breach claim',
		'VECERT Radar / X',
		'2026-02-11',
		now(),
		'social_media',
		'corroborating',
		'medium',
		'["Bancrecer", "GordonFreeman", "65,000 records", "account numbers", "phone numbers", "full names"]'::jsonb,
		'en',
		'Public X metadata supports the existence of the claim, but it is still a threat-intelligence/social post rather than victim confirmation.',
		'Directly identifies Bancrecer, GordonFreeman, the alleged volume, and data types.'
	),
	(
		'audit-src-bcv-vecert-x-20260705',
		'bNj0BhOusDCN5Ju0lkGDc',
		2,
		'https://x.com/VECERTRadar/status/2021185740898525674',
		'VECERT Radar: Banco Central de Venezuela webmail compromise claim',
		'VECERT Radar / X',
		'2026-02-10',
		now(),
		'social_media',
		'corroborating',
		'medium',
		'["Banco Central de Venezuela", "BCV", "GordonFreeman", "webmail system", "unauthorized access claim"]'::jsonb,
		'en',
		'Public X metadata supports the existence of the claim, but it does not confirm that BCV was actually compromised.',
		'Directly names the BCV webmail claim and the alleged actor.'
	),
	(
		'audit-src-banco-plaza-gm7-20260705',
		'3UxDQPLI0ZjHhmId6QvN6',
		3,
		'https://www.gm7.org/archives/43393',
		'Chinese OSINT summary of recent Venezuela cyber claims',
		'gm7.org',
		'2026-02-16',
		now(),
		'security_research',
		'corroborating',
		'low',
		'["Omoikane", "Banco Plaza", "security weaknesses", "no data sample", "unconfirmed"]'::jsonb,
		'zh',
		'Secondary summary; useful only to corroborate that the Banco Plaza/Omoikane claim was observed. It explicitly notes lack of sample evidence.',
		'Directly mentions Omoikane and Banco Plaza and characterizes the claim as unverified.'
	),
	(
		'audit-src-lamundial-breachsense-20260705',
		'sgf5Vxt1KYeSkhSxSgcue',
		2,
		'https://www.breachsense.com/breaches/la-mundial-de-seguros-data-breach/',
		'La Mundial de Seguros data breach listing',
		'BreachSense',
		'2024-12-14',
		now(),
		'security_research',
		'corroborating',
		'medium',
		'["La Mundial de Seguros", "FunkSec", "ransomware claim", "unconfirmed"]'::jsonb,
		'en',
		'Breach tracker listing; corroborates the claim but not victim confirmation.',
		'Provides a public victim-specific tracker page for the FunkSec / La Mundial de Seguros claim.'
	),
	(
		'audit-src-lamundial-redpacket-20260705',
		'sgf5Vxt1KYeSkhSxSgcue',
		3,
		'https://www.redpacketsecurity.com/funksec-ransomware-victim-lamundialdeseguros-com/',
		'FunkSec ransomware victim: lamundialdeseguros.com',
		'RedPacket Security',
		'2024-12-13',
		now(),
		'security_research',
		'corroborating',
		'medium',
		'["La Mundial de Seguros", "FunkSec", "lamundialdeseguros.com", "ransomware claim"]'::jsonb,
		'en',
		'Ransomware-victim tracker; does not independently verify leaked data authenticity.',
		'Public victim-specific corroboration for the FunkSec claim.'
	),
	(
		'audit-src-abras-dailydarkweb-20260705',
		'EwWcUg5YIegfIpO7gTf0p',
		2,
		'https://dailydarkweb.net/hacktivist-group-glorysec-targets-venezuelan-websites/',
		'Hacktivist Group GlorySec Targets Venezuelan Websites',
		'Daily Dark Web',
		NULL,
		now(),
		'security_research',
		'corroborating',
		'medium',
		'["GlorySec", "Venezuelan websites", "ABRAS, CA", "OPVenezuela", "defacement campaign"]'::jsonb,
		'en',
		'Secondary report; supports GlorySec targeting ABRAS but does not replace direct archive verification of the defaced page.',
		'Adds public corroboration for the GlorySec/Abras target relationship while the Wayback URL may be rate-limited.'
	)
ON CONFLICT (id) DO UPDATE SET
	url = EXCLUDED.url,
	title = EXCLUDED.title,
	publisher_name = EXCLUDED.publisher_name,
	published_at = EXCLUDED.published_at,
	accessed_at = EXCLUDED.accessed_at,
	source_category = EXCLUDED.source_category,
	evidence_purpose = EXCLUDED.evidence_purpose,
	confidence_level = EXCLUDED.confidence_level,
	supported_claims = EXCLUDED.supported_claims,
	language = EXCLUDED.language,
	uncertainty_explanation = EXCLUDED.uncertainty_explanation,
	relevance_explanation = EXCLUDED.relevance_explanation,
	updated_at = now();

INSERT INTO incident_evidence_sources (
	id,
	incident_id,
	display_order,
	url,
	title,
	publisher_name,
	published_at,
	accessed_at,
	source_category,
	evidence_purpose,
	confidence_level,
	supported_claims,
	language,
	uncertainty_explanation,
	relevance_explanation
)
VALUES
	(
		'audit-src-amb-telegram-mirror-20260705',
		'0tlBPLgtSrY4b5oMNZAqK',
		2,
		'https://t.me/s/anonymousvzla?before=522',
		'Anonymous Venezuela Telegram mirror around AMB / red militar claim',
		'Anonymous Venezuela / Telegram',
		'2024-09-03',
		now(),
		'social_media',
		'corroborating',
		'medium',
		'["Anonymous Venezuela", "red militar venezolana", "aviacion.mil.ve context", "AMB context", "unconfirmed actor claim"]'::jsonb,
		'es',
		'Telegram mirror and public screenshots support the existence of the actor claim and AMB/aviacion.mil.ve context, but do not independently validate the data payload or authenticity.',
		'Provides a public corroborating mirror for the corrected AnonymousVene10 post ID and AMB-related claim.'
	),
	(
		'audit-src-bancrecer-github-20260705',
		'G1GVPdn0UIpFp3QyHuWVw',
		4,
		'https://github.com/Ringmast4r/vecert-exposed/blob/master/TeamHDP-Accomplices.md',
		'Ringmast4r VECERT exposed investigation: TeamHDP accomplices',
		'Ringmast4r / GitHub',
		NULL,
		now(),
		'security_research',
		'corroborating',
		'medium',
		'["Bancrecer", "GordonFreeman", "2026-02-11", "65,000 records", "unconfirmed marketplace claim"]'::jsonb,
		'en',
		'Investigation repository corroborates the public threat-intelligence trail and exact date, but is not victim confirmation and does not validate the data.',
		'Corroborates the Bancrecer/GordonFreeman claim timeline referenced by the Substack investigation.'
	),
	(
		'audit-src-serimar-breachsense-20260705',
		'GmGA6k4ecCgd-iqERNEr6',
		2,
		'https://www.breachsense.com/breaches/miranda-produce-data-breach/',
		'Miranda Produce data breach listing',
		'BreachSense',
		NULL,
		now(),
		'security_research',
		'corroborating',
		'medium',
		'["Miranda Produce", "LockBit", "mirandaproduce.com.ve", "ransomware listing", "unconfirmed victim impact"]'::jsonb,
		'en',
		'Public tracker supports a LockBit listing for the Miranda Produce domain. It does not independently confirm data authenticity, operational impact, or that the listing maps cleanly to every Alimentos Serimar/Yolo label in the record.',
		'Provides a public victim-domain-specific tracker for the LockBit claim, while preserving uncertainty about the exact objective label.'
	),
	(
		'audit-src-serimar-ransomlook-20260705',
		'GmGA6k4ecCgd-iqERNEr6',
		3,
		'https://www.ransomlook.io/group/lockbit3',
		'RansomLook LockBit 3.0 group listing',
		'RansomLook',
		NULL,
		now(),
		'security_research',
		'context',
		'low',
		'["LockBit 3.0 tracker context", "ransomware group", "not victim-specific in URL"]'::jsonb,
		'en',
		'Group-level tracker context only; use alongside victim-specific sources, not as standalone proof for this objective.',
		'Adds public context for the LockBit 3.0 listing ecosystem referenced by the incident.'
	),
	(
		'audit-src-cerveceria-databreaches-20260705',
		'TZLSHWHEQ5tCsjaPsO5yv',
		4,
		'https://databreaches.net/2022/12/30/bits-n-pieces-trozos-y-piezas-21/',
		'Bits n pieces / trozos y piezas: Play ransomware victim mentions',
		'DataBreaches.net',
		'2022-12-30',
		now(),
		'media_report',
		'corroborating',
		'medium',
		'["Cerveceria Regional", "Play ransomware", "public victim listing", "unconfirmed data categories"]'::jsonb,
		'en',
		'Public secondary report corroborates the Play listing. It should not be read as independent confirmation of the exact data categories or volume without the original leak-site evidence.',
		'Adds a public clearnet source for the Cerveceria Regional / Play ransomware listing after removing non-public onion URLs.'
	)
ON CONFLICT (id) DO UPDATE SET
	url = EXCLUDED.url,
	title = EXCLUDED.title,
	publisher_name = EXCLUDED.publisher_name,
	published_at = EXCLUDED.published_at,
	accessed_at = EXCLUDED.accessed_at,
	source_category = EXCLUDED.source_category,
	evidence_purpose = EXCLUDED.evidence_purpose,
	confidence_level = EXCLUDED.confidence_level,
	supported_claims = EXCLUDED.supported_claims,
	language = EXCLUDED.language,
	uncertainty_explanation = EXCLUDED.uncertainty_explanation,
	relevance_explanation = EXCLUDED.relevance_explanation,
	updated_at = now();

UPDATE incidents
SET
	description = 'El 11 de febrero de 2026, fuentes públicas de inteligencia de amenazas registraron que GordonFreeman afirmó estar vendiendo una supuesta base de datos de Bancrecer Venezuela con aproximadamente 65.000 registros financieros. Las fuentes describen números de cuenta, nombres, teléfonos y otros detalles financieros alegados, pero no hay confirmación de Bancrecer ni validación independiente de la autenticidad de los datos.',
	updated_at = now()
WHERE id = 'G1GVPdn0UIpFp3QyHuWVw';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://ringmast4r.substack.com/p/the-spiders-web-inside-teamhdps-criminal',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: added Brinztech, VECERT and Ringmast4r GitHub public corroboration; keep as unconfirmed actor/marketplace claim, not confirmed breach."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'G1GVPdn0UIpFp3QyHuWVw';

UPDATE incidents
SET
	description = 'El 10 de febrero de 2026, fuentes públicas registraron que GordonFreeman afirmó tener acceso no autorizado al sistema de correo web del Banco Central de Venezuela (BCV). Un espejo público de DarkForums y una publicación pública de VECERT documentan la existencia del reclamo, pero no hay confirmación oficial ni evidencia independiente de que el acceso fuera real, explotado o vendido.',
	updated_at = now()
WHERE id = 'bNj0BhOusDCN5Ju0lkGDc';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://x.com/VECERTRadar/status/2021185740898525674',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: DarkForums mirror and VECERT post support the existence of the BCV webmail claim; authenticity remains unverified."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'bNj0BhOusDCN5Ju0lkGDc';

UPDATE incidents
SET
	description = 'El 8 de febrero de 2026, Omoikane afirmó haber identificado debilidades de seguridad que afectaban a Banco Plaza en Venezuela. Las fuentes públicas disponibles corroboran la existencia del reclamo, pero no muestran una muestra de datos, detalles técnicos suficientes ni confirmación de explotación.',
	updated_at = now()
WHERE id = '3UxDQPLI0ZjHhmId6QvN6';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://x.com/VECERTRadar/status/2020498206178599196',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: added GM7 summary; record remains unverified because public sources describe no sample evidence or victim confirmation."]'::jsonb,
	updated_at = now()
WHERE incident_id = '3UxDQPLI0ZjHhmId6QvN6';

UPDATE incident_evidence_sources
SET
	url = 'https://x.com/AnonymousVene10/status/1831111169836241019',
	title = 'Publicacion de @AnonymousVene10 sobre red militar venezolana / AMB',
	publisher_name = 'Anonymous Venezuela / X',
	uncertainty_explanation = '2026-07-05 source audit: original stored status ID was unavailable. Corrected to the public post ID identified in the audit. The post and mirror support the actor claim and AMB/aviacion.mil.ve context only; payload authenticity remains unverified.',
	relevance_explanation = 'Corrected X post ID for the September 3, 2024 Anonymous Venezuela AMB/red militar claim.',
	updated_at = now()
WHERE id = 'LANsjp0WQ4ovrzZDW2jCc'
	AND incident_id = '0tlBPLgtSrY4b5oMNZAqK';

UPDATE incidents
SET
	description = 'El 3 de septiembre de 2024, Anonymous Venezuela publico un reclamo sobre una red militar venezolana. El post publico corregido y un espejo de Telegram aportan contexto de AMB/aviacion.mil.ve mediante texto e imagenes, pero no hay confirmacion oficial ni validacion independiente del acceso, del contenido de las capturas o de un paquete de datos descargable. El registro debe tratarse como reclamo de actor no confirmado dentro del contexto de #OpVenezuela.',
	updated_at = now()
WHERE id = '0tlBPLgtSrY4b5oMNZAqK';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://x.com/AnonymousVene10/status/1831111169836241019',
	missing_evidence_items = '["No hay comunicado oficial de la Aviacion Militar Bolivariana (AMB).", "No se verifico publicamente el contenido completo del supuesto payload ni un enlace de descarga durable.", "Las imagenes publicas soportan contexto AMB/aviacion.mil.ve, pero no prueban autenticidad forense."]'::jsonb,
	analyst_notes = analyst_notes || '["2026-07-05 source audit: corrected AnonymousVene10 status ID to 1831111169836241019 and added Telegram mirror. Keep as unconfirmed actor claim; do not state data exposure as confirmed."]'::jsonb,
	updated_at = now()
WHERE incident_id = '0tlBPLgtSrY4b5oMNZAqK';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = false,
	exposed_record_count = NULL,
	affected_person_count = NULL,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	impact_description = 'El actor alego acceso o exposicion relacionada con una red militar venezolana/AMB, pero la auditoria solo encontro evidencia publica del reclamo y capturas. No hay confirmacion publica de exfiltracion, volumen, afectados o interrupcion operativa.',
	updated_at = now()
WHERE incident_id = '0tlBPLgtSrY4b5oMNZAqK';

UPDATE incidents
SET
	description = 'El 14 de julio de 2025, fuentes sociales publicas registraron un reclamo de CyberTeam contra el Ministerio del Poder Popular para Relaciones Exteriores (MPPRE) de Venezuela en el contexto de #OpVenezuela. La fuente publica disponible es corroboracion social del reclamo; no se conserva como hecho verificado la supuesta desfiguracion de regong.mppre.gob.ve/regong/31_poder.pdf porque el post original del actor no es publicamente recuperable y no se encontro confirmacion independiente.',
	updated_at = now()
WHERE id = 'bI76alojvvyLk_tcPhHe_';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://x.com/_venarixES_/status/1944810871940862312',
	missing_evidence_items = '["El post original de CyberTeam no fue publicamente recuperable en la auditoria.", "No se encontro confirmacion oficial del MPPRE ni validacion independiente.", "No se conserva como confirmado el detalle de regong.mppre.gob.ve/regong/31_poder.pdf sin una fuente publica directa."]'::jsonb,
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed dead CyberTeam X source and retained VenariX only as public social corroboration of the MPPRE/CyberTeam claim. Specific regong PDF defacement detail was softened."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'bI76alojvvyLk_tcPhHe_';

UPDATE incidents
SET
	description = 'El 22 de diciembre de 2025, una publicacion publica de DarkForums atribuida a malconguerra2 anuncio un supuesto conjunto de datos de 207,5 GB asociado con la Policia Nacional Bolivariana (PNB). El hilo visible indica formatos JSON/PNG/PDF y "TOTAL JSON INFORMATION: 153.5K"; esa cifra se registra como cantidad de registros expuestos reclamada, no como numero confirmado de personas afectadas. No se encontro confirmacion oficial.',
	updated_at = now()
WHERE id = 'X6OzPo3gmSFVO9vjcVjrQ';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = false,
	exposed_record_count = 153500,
	affected_person_count = NULL,
	impact_description = 'El actor afirma 207,5 GB de datos y 153,5K registros JSON en el hilo publico de DarkForums. La autenticidad, completitud y numero de personas afectadas no estan confirmados por fuente oficial o forense independiente.',
	updated_at = now()
WHERE incident_id = 'X6OzPo3gmSFVO9vjcVjrQ';

UPDATE incidents
SET
	description = 'El 11 de mayo de 2026, VECERT documento publicamente un reclamo de prtsc sobre una supuesta filtracion de documentos e infraestructura de 360NET C.A. / fibra360.net. La fuente publica respalda el objetivo, el actor y categorias generales de documentos, pero no confirma compromiso real, autenticidad del material, volumen de 5,5 GB ni precio de 350 USDT.',
	updated_at = now()
WHERE id = '46IsQOWu3K4CIxB9dTSwC';

UPDATE incident_date_summaries
SET
	publicly_reported_at = '2026-05-11',
	attacker_claimed_at = '2026-05-10',
	primary_timeline_date = '2026-05-10',
	updated_at = now()
WHERE incident_id = '46IsQOWu3K4CIxB9dTSwC';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://x.com/VECERTRadar/status/2053809620410335454',
	missing_evidence_items = '["No hay confirmacion oficial de 360NET C.A.", "La fuente onion original no se conserva como evidencia publica.", "La fuente publica no confirma volumen, precio ni autenticidad del material."]'::jsonb,
	analyst_notes = analyst_notes || '["2026-07-05 source audit: replaced onion-only dependency with public VECERT post; removed unsupported 5.5 GB and 350 USDT as asserted facts."]'::jsonb,
	updated_at = now()
WHERE incident_id = '46IsQOWu3K4CIxB9dTSwC';

UPDATE incidents
SET
	description = 'En agosto de 2024, fuentes publicas de contexto reportaron que La Iguana TV fue afectada dentro de una ola de ataques DDoS contra medios venezolanos. Los posts de X que sostenian la atribucion especifica a Anonymous/Jh0n_Wick-Bl4ckHat y el supuesto acceso no autorizado ya no son publicamente recuperables; por tanto, el registro se limita a la afectacion DDoS en el contexto de la campana y no confirma intrusiones ni exfiltracion.',
	updated_at = now()
WHERE id = 'YSgFEhfY81-uC4lXb1QyO';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://nicaleaks.com/ante-los-ciberataques-la-justicia-oportuna',
	missing_evidence_items = '["Los posts de X de atribucion especifica no son publicamente recuperables.", "No se encontro confirmacion publica de acceso no autorizado o exfiltracion.", "Las fuentes vivas sostienen contexto DDoS, no una brecha de datos."]'::jsonb,
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed dead X sources and narrowed La Iguana TV record to DDoS-wave context. Anonymous/Jh0n_Wick attribution is not treated as verified."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'YSgFEhfY81-uC4lXb1QyO';

UPDATE incidents
SET
	title = 'Reclamo publico de exposicion de IPs de usuarios de vestado51.com',
	description = 'El 26 de mayo de 2026, publicaciones publicas de Giuseppe Gangi y un repost en Threads alertaron que participantes de la encuesta Venezuela Estado 51 / vestado51.com habrian tenido expuestas IPs reales y datos de geolocalizacion, con una cifra alegada de 47.000 participantes. Las fuentes publicas disponibles no sostienen de forma directa la atribucion a Proxy99 porque las URLs de BreachForums ya no resuelven, por lo que el actor queda sin verificar.',
	updated_at = now()
WHERE id = 'UpCW6dKPxgo5ReCZa_sNa';

UPDATE incident_verifications
SET
	missing_evidence_items = '["Las URLs de BreachForums que atribuian el reclamo a Proxy99 no resuelven publicamente.", "No hay confirmacion oficial de Estado 51 / vestado51.com.", "No se valido forensemente el dataset completo."]'::jsonb,
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed unreachable BreachForums rows. Public evidence supports the 47,000-IP exposure allegation, but not the Proxy99 attribution."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'UpCW6dKPxgo5ReCZa_sNa';

DELETE FROM incident_attackers
WHERE incident_id = 'UpCW6dKPxgo5ReCZa_sNa'
	AND attacker_id = 'uvXlwub8LvtN6dvdWhpQu';

UPDATE incidents
SET
	title = 'LockBit reclama ataque contra Miranda Produce / Alimentos Serimar (Yolo)',
	description = 'En 2024, trackers publicos registraron un reclamo de LockBit 3.0 asociado con Miranda Produce / mirandaproduce.com.ve y la relacion comercial con Alimentos Serimar (Yolo) requiere tratarse con cautela. La evidencia publica disponible respalda una lista de ransomware para ese dominio relacionado, pero no confirma impacto operativo, autenticidad de datos, ni detalles especificos como cedulas o tarjetas.',
	updated_at = now()
WHERE id = 'GmGA6k4ecCgd-iqERNEr6';

UPDATE incident_verifications
SET
	missing_evidence_items = '["No hay declaracion oficial de Alimentos Serimar, Yolo o Miranda Produce.", "La fuente publica victima-especifica apunta a mirandaproduce.com.ve, por lo que la relacion exacta con Alimentos Serimar/Yolo debe mantenerse con cautela.", "No se confirmaron cedulas, tarjetas, volumen ni autenticidad de datos."]'::jsonb,
	analyst_notes = analyst_notes || '["2026-07-05 source audit: added BreachSense and RansomLook public sources. Removed unsupported ID/card details and marked objective naming mismatch Miranda Produce / Alimentos Serimar-Yolo as unresolved."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'GmGA6k4ecCgd-iqERNEr6';

UPDATE incidents
SET
	description = 'En diciembre de 2022, Cerveceria Regional aparecio en rastreadores publicos como victima del grupo de ransomware Play. Se conserva el registro como reclamo publico de ransomware, pero las categorias exactas de datos ("personal", "private" o acuerdos) dependen de fuentes onion no publicas o de reportes secundarios y no estan confirmadas por la empresa.',
	updated_at = now()
WHERE id = 'TZLSHWHEQ5tCsjaPsO5yv';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://ransomware.live/id/Q2VydmVjZXLDrWEgUmVnaW9uYWxAcGxheQ==',
	missing_evidence_items = '["No hay comunicado oficial de Cerveceria Regional.", "No se confirmo publicamente el volumen ni las categorias exactas de datos.", "Las URLs onion fueron retiradas como evidencia publica."]'::jsonb,
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed Play onion rows and added DataBreaches public corroboration. Keep data-category details as unconfirmed."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'TZLSHWHEQ5tCsjaPsO5yv';

UPDATE incidents
SET
	description = 'En agosto/septiembre de 2021, trackers publicos registraron un reclamo de LockBit 2.0 contra cenco-zotti.com / Cencozotti S.A. Se retira como hecho verificable el detalle de 44,7 GiB y el archivo RT35V.zip porque dependia de URLs onion no publicas o fuentes no recuperables. No hay confirmacion oficial de exfiltracion o impacto material.',
	updated_at = now()
WHERE id = 'iyhuKwhkyYDNo5Zo7Yz1j';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://ransomware.live/id/Y2VuY28tem90dGkuY29tQGxvY2tiaXQy',
	missing_evidence_items = '["No hay declaracion oficial de Cencozotti S.A.", "Las URLs onion fueron retiradas como evidencia publica.", "No se confirma volumen, RT35V.zip ni autenticidad de datos."]'::jsonb,
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed non-public onion rows and RedPacket 403 source; keep only public tracker evidence for the LockBit claim."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'iyhuKwhkyYDNo5Zo7Yz1j';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://zone.ci/secarticles/wx/473194.html',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed dead DarkForums source for unnamed Venezuelan bank; ZONE.CI remains as public evidence for an unverified sale claim only."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'cbICNMuWzPEeKup0ZPSvQ';

UPDATE incidents
SET
	description = 'El 8 de mayo de 2023, medios venezolanos reportaron que TeamHDP desfiguro una pagina de Conviasa y mostro mensajes politicos contra el gobierno. Las URLs publicas corregidas de RDN Venezuela y The Freedom Post respaldan la desfiguracion y la fecha de reporte del 9 de mayo de 2023; no hay confirmacion de exfiltracion de datos o impacto material adicional.',
	updated_at = now()
WHERE id = '1trkXlpreSA-tiAAfFA5u';

UPDATE incident_date_summaries
SET
	publicly_reported_at = '2023-05-09',
	attacker_claimed_at = '2023-05-08',
	primary_timeline_date = '2023-05-08',
	updated_at = now()
WHERE incident_id = '1trkXlpreSA-tiAAfFA5u';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://rdnvenezuela.com/team-hdp-hackea-la-pagina-de-conviasa/',
	missing_evidence_items = '["No hay declaracion oficial de Conviasa que confirme detalles tecnicos.", "No se confirmo exfiltracion de datos.", "El articulo de El Espanol se conserva solo como contexto del actor TeamHDP, no como evidencia directa de Conviasa."]'::jsonb,
	analyst_notes = analyst_notes || '["2026-07-05 source audit: corrected RDN and The Freedom Post URLs, removed unavailable Noticia al Minuto source, and kept no-data-loss caveat."]'::jsonb,
	updated_at = now()
WHERE incident_id = '1trkXlpreSA-tiAAfFA5u';

UPDATE incident_evidence_sources
SET
	url = 'https://rdnvenezuela.com/team-hdp-hackea-la-pagina-de-conviasa/',
	publisher_name = 'RDN Venezuela',
	uncertainty_explanation = '2026-07-05 source audit: corrected moved domain from rdnoticiasven.net to rdnvenezuela.com. Public article supports the Conviasa/TeamHDP defacement report, not data loss.',
	updated_at = now()
WHERE id = 'A2Nd-9BG1vW8wpZSsFLYB'
	AND incident_id = '1trkXlpreSA-tiAAfFA5u';

UPDATE incident_evidence_sources
SET
	url = 'https://thefreedompost.com/2023/05/09/team-hdp-hackea-la-pagina-de-conviasa-y-pone-el-cartel-del-precio-de-las-cabezas-del-chavismo/',
	publisher_name = 'The Freedom Post',
	uncertainty_explanation = '2026-07-05 source audit: corrected moved domain from thefreedompost.net to thefreedompost.com. Public article supports the Conviasa/TeamHDP defacement report, not data loss.',
	updated_at = now()
WHERE id = 'HBp54mtHTMgVKaNpU1n5j'
	AND incident_id = '1trkXlpreSA-tiAAfFA5u';

UPDATE incident_evidence_sources
SET
	url = 'https://www.aporrea.org/contraloria/n415859.html',
	title = 'Aporrea mirror of Banca y Negocios: Cashea confirma filtracion de datos',
	publisher_name = 'Aporrea / Banca y Negocios',
	uncertainty_explanation = '2026-07-05 source audit: direct Banca y Negocios URL was unavailable; replaced with a public Aporrea mirror of the same report.',
	updated_at = now()
WHERE id = 'QJ3kM9hrfWaCpFbCpGrwh'
	AND incident_id = 'nx4NOkggZBo1YjurOQKWj';

UPDATE incident_evidence_sources
SET
	url = 'https://darkforums.ru/Thread-Selling-Venezuela-1-100-000-PII-from-familybox-store--76185',
	publisher_name = 'darkforums.ru',
	uncertainty_explanation = concat_ws(
		E'\n\n',
		nullif(uncertainty_explanation, ''),
		'2026-07-05 source audit: stale darkforums.su URL replaced with a publicly reachable darkforums.ru mirror after matching the FamilyBox thread title and incident subject. Treat as an actor/forum claim, not independent confirmation.'
	),
	updated_at = now()
WHERE id = 'ySkmbPF35pSb33R9l_CaX'
	AND incident_id = 'kqvO4WH3hsXzWVg3Pf32L';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://darkforums.ru/Thread-Selling-Venezuela-1-100-000-PII-from-familybox-store--76185',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: FamilyBox DarkForums URL updated from stale darkforums.su to reachable darkforums.ru mirror; claim remains unconfirmed by victim."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'kqvO4WH3hsXzWVg3Pf32L';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://0.zone/dailyDetails/n_nd35sBp1ppm_bbkYgZ',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed non-public BreachForums source for CICPC and kept public 0.zone dark-web intelligence report as corroboration of the actor claim."]'::jsonb,
	updated_at = now()
WHERE incident_id = '3sqsQ-94sXGTy_n3wg0Vh';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://0.zone/dailyDetails/iCsF4pkBp1ppm_bbr0Zf',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed stale DarkForums source for Patria and kept public 0.zone dark-web intelligence report as corroboration of the actor claim."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'DyWzqbdc8diOkObs8RI_z';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://hackeralert.it/index.php?page=entryDetails&id=154471',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed stale DarkForums source for Ministry of Defense and kept public HackerAlert index as low/medium-confidence corroboration."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'MnVuRX20E8MA1ECVEJy-l';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://darkforums.ru/Thread-Document-VENEZUELA-ARMED-FORCES-MASSIVE-420GB-23-01-2026',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed non-public BreachForums armed-forces source because a public darkforums.ru mirror already supports the same malconguerra2 claim."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'XkeMKxe-WacUJAUTbJGry';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://darknetsearch.com/knowledge/news/en/kfc-venezuela-suffers-alleged-data-breach-exposing-1-million-customer-records',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed stale DarkForums KFC source and kept public DarknetSearch/HackerAlert sources."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'aNllpBe1_T6ztaV7wCyzg';

UPDATE incident_verifications
SET
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed stale DarkForums payroll source; Daily Dark Web remains as the strongest public report for the 31-agency payroll claim."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'bM7j28catjesPY-EESLxi';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://www.asilodigital.com/p/filtracion-movistar-venezuela',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed stale DarkForums Movistar source; Asilo Digital and Efecto Cocuyo remain as public reports, with VE Sin Filtro verification caveat."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'zQ-WNupgcJNafnEQ5mj8X';

UPDATE incident_evidence_sources
SET
	url = 'https://www.bbc.com/news/world-latin-america-40853490',
	publisher_name = 'BBC News',
	uncertainty_explanation = concat_ws(
		E'\n\n',
		nullif(uncertainty_explanation, ''),
		'2026-07-05 source audit: stale BBC feed URL replaced with the public BBC article URL.'
	),
	updated_at = now()
WHERE id IN ('u4hBB_o8LdKw5yTo3yOEQ', 'Fqly68Dim0USoVr527ou6');

UPDATE incident_evidence_sources
SET
	url = 'https://thefreedompost.com/2023/05/05/portal-web-de-ministerio-publico-venezolano-fue-hackeado-por-el-teamhdp/',
	publisher_name = 'The Freedom Post',
	uncertainty_explanation = concat_ws(
		E'\n\n',
		nullif(uncertainty_explanation, ''),
		'2026-07-05 source audit: moved domain corrected from thefreedompost.net to thefreedompost.com.'
	),
	updated_at = now()
WHERE id = 'WyffVVgvgle8oVKnmLlDL'
	AND incident_id = 'gA28R8GIKXbbXHuY5xZIl';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://hackerdose.com/dark-web/venezuelan-military-leaked/',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed unavailable BreachForums source for Venezuela Army database claim; HackerDose and other public reporting remain."]'::jsonb,
	updated_at = now()
WHERE incident_id = '0kku5JSXz6cQz0XuoRoAD';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://x.com/VECERTRadar/status/2054581131333488818',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed dead breached.st source for Consorcio Credicard; public media and VECERT sources remain."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'sHT52nWrOjrrm_Y6wGYHT';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://esmol.be/index.php/nl/nieuws/cybersecurity-incident-gael-platform-delf-dalf-1',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed fetch-failing Grenoble CUEF source; other public DELF/DALF cybersecurity incident notices remain."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'sjwDw2gZbtpRHkPpHzvTW';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://therecord.media/hackers-venezuela-wiper-malware-oil',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed fetch-failing Banca y Negocios PDVSA source; The Record, BleepingComputer, El Nacional, Security Affairs and other public sources remain."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'BQ5j35c4hnNSKMOyYWFQU';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://eldiario.com/2026/03/09/yummy-detecto-un-intento-de-extraccion-de-datos',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: removed fetch-failing Banca y Negocios Yummy source; El Diario, El Nacional, El Pitazo and other public sources remain."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'UacgPE1qSXFFVjeMZhRG0';

-- Replace source rows that depended on non-public onion/forum pages with public
-- OSINT posts when a public post directly names the same claim.
UPDATE incident_evidence_sources
SET
	url = 'https://x.com/VECERTRadar/status/2007981166096220665',
	title = 'VECERT Radar: alleged 270K Venezuela credit-card/personal-information data sale',
	publisher_name = 'VECERT Radar / X',
	published_at = '2026-01-05',
	source_category = 'social_media',
	evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["ShinchanReal", "270K", "Venezuela", "credit card data", "personal information", "unconfirmed actor claim"]'::jsonb,
	language = 'en',
	uncertainty_explanation = 'Replaces an unavailable BreachForums URL with public X metadata from VECERT. This supports the existence of the claim only; no data authenticity is confirmed.',
	relevance_explanation = 'The public post names the same alleged 270K Venezuela credit-card/personal-information claim tracked in this incident.',
	updated_at = now()
WHERE id = 'yGOKx7WYUa6PWvSwSL_vK'
	AND incident_id = 'I6lWDrc43DlisHCs75Nvd';

UPDATE incident_date_summaries
SET
	publicly_reported_at = '2026-01-05',
	attacker_claimed_at = NULL,
	primary_timeline_date = '2026-01-05',
	updated_at = now()
WHERE incident_id = 'I6lWDrc43DlisHCs75Nvd';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://x.com/VECERTRadar/status/2007981166096220665',
	analyst_notes = analyst_notes || '["2026-07-05 source audit: BreachForums URL was not publicly reachable; replaced with public VECERT post. Actor claim date is unknown from public evidence, so timeline uses public report date."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'I6lWDrc43DlisHCs75Nvd';

-- Remove source rows that are dead X/status links or non-public onion pages when
-- other public evidence remains on the incident.
DELETE FROM incident_evidence_sources
WHERE id IN (
	'Ru5rB0LK_zMwBYi3NnvzP', -- La Iguana TV: base X status now 404; other sources remain.
	'nsKkD_N8dBgyCb-K2IkdI', -- La Iguana TV: X photo URL only; base post not public.
	'RvQ5HUw4OoMK1s-7fuugk', -- MPPRE/CyberTeam: original actor X post not public; VenariX corroboration remains.
	'Up9kpbkaft9SEybaZrP1x', -- 360NET: true onion URL; public VECERT source remains.
	'sveV1lpxWAUxtJ_ftyD-b', -- Banco Plaza: BreachForums URL not public; VECERT/GM7 remain.
	'jCMJ99MMoyxUMZEEJ3OKm', -- Estado 51: BreachForums thread unavailable; public social sources remain.
	'RHxuwZvRRO8BnFQyi0i-C', -- Estado 51: BreachForums profile unavailable.
	'rQHDAhcycJI_-nHcr6aSh', -- Estado 51: BreachForums listing unavailable.
	'DGBc51l2RlwhX5edL4h-8', -- Cencozotti: RedPacket source is not public/retrievable; public trackers remain.
	'XNneiAPsqEBGBvHmdE4Uj', -- Unnamed Venezuelan bank: DarkForums URL not public; ZONE.CI remains.
	'QSWSwuCskYZskPY5ORr9H', -- Conviasa: Noticia al Minuto returned 403; corrected RDN/FreedomPost sources remain.
	'966926f756bd5eb5f65d8', -- Cashea: Noticiero Digital direct page not readable; multiple stronger sources remain.
	'0f72bfebd0571437a79d6', -- Cashea: generic La Red roundup mismatches actor and is not needed as direct evidence.
	'0kmli9T1nCgpVd4kTZrYA', -- CICPC: BreachForums URL unavailable; public 0.zone report remains.
	'no285h3PZ9yB8qDa-lyu-', -- Patria: DarkForums URL unavailable; public 0.zone report remains.
	'DoYaWd5rNPs5-ZKsUtzPz', -- Ministry of Defense: DarkForums URL unavailable; HackerAlert remains.
	'nse1OBbR8b_oiyuiBB4Vz', -- Armed Forces 420GB: BreachForums URL unavailable; public darkforums.ru mirror remains.
	'wHTlUcP6-xxGwCjgErWIi', -- KFC Venezuela: DarkForums URL unavailable; DarknetSearch/HackerAlert remain.
	'0lONi5gZIscB5GFaMv1b7', -- 31-agency payrolls: DarkForums URL unavailable; Daily Dark Web remains.
	's9dZML7N03j5pmWZfkF3O', -- Movistar Venezuela: DarkForums URL unavailable; public media and VE Sin Filtro context remain.
	'QEBn5qqnpfsYzuop6q2_K', -- Bolsa de Valores de Caracas: photo-only X URL did not expose readable public post body; other official/context sources remain.
	'ThPaD6kNAh4srHT7V3Izz', -- CANTV/PDVSA/CrediCard 2016: source returned server error; stronger sources remain.
	'6yn7kGgu795DQZEzgS4zN', -- Venezuela Army: unavailable BreachForums source; public reporting remains.
	'qZxonXT8cCjwR7v0-cVvp', -- Carnet de la Patria: NotiTotal fetch failed; stronger sources remain.
	'GNERlgni9EAiWoDvZ-6C4', -- Kapustkiy: OpenText/Webroot community fetch failed; stronger public sources remain.
	'__FaimTLH-Ub8YyOU3uKG', -- Krece: BreachForums source 404; DiarioBitcoin and X source remain.
	'veHZlz0GqnC4rgbyVjRgr', -- TSJ/TeamHDP: ABC Noticias source 404; Ringmast4r and other sources remain.
	'2D4RborKnOvctG_ZiSVpe', -- GlorySec USB worm: source returned server error; Daily Dark Web remains.
	'vo0AqS2d1z8uJVpGxbMJL', -- Movilnet 2017: eNCA source 404; Phys.org and other syndicated reports remain.
	'mj_7A_1OLPclSOlNKdujJ', -- Grupo Vargas: security-chu source 404; ransomware.live remains.
	'oBuhflR_bjFTH5qbkkS9s', -- Sistema Patria: Noticia al Dia fetch failed; NTN24 and other sources remain.
	'eTJgymurA43v-4PbulNY0', -- 2019 Guri blackout: teleSUR URL returned 413 in audit; Al Jazeera and other sources remain.
	'Sjr9ES7Hi45asCRCU1TvN', -- CANTV defacement: Lea Noticias source 404; stronger sources remain.
	'JM75uhF8-v0TA4_6aJ4bm', -- Rio Supermarket: DataInTheDark source 404; ransomware.live remains.
	'Ia6TmFGCBf7JUHWYEUbuu', -- IVSS Twitter compromise: Radio Mundial fetch failed; Espacio Publico remains.
	'G119-C7KUns4txtlpj76a', -- Luis Chataing Twitter compromise: Confirmado fetch failed; Espacio Publico remains.
	'GxSVf2egScwwabVLDWhY-', -- Consorcio Credicard: breached.st source 404; public media and VECERT remain.
	'SYJZnV2DZX9AwIXLP_IBw', -- DELF/DALF: Grenoble CUEF source fetch failed; other public notices remain.
	'JlGoMeiWni1RvoY5drlU8', -- PDVSA/Lotus: Banca y Negocios source fetch failed; stronger public sources remain.
	'BaVh2kd3yGGJKQKFJhBgU', -- Asamblea Nacional DDoS: Radio Mundial source fetch failed; multiple public sources remain.
	'CpKl1j8d-BUbUzQqKLoSf', -- Yummy Rides: Banca y Negocios source fetch failed; multiple public sources remain.
	'XQuiWk6h5Kw5j_vpLz3aX', -- Granja Alconca: true onion URL; public tracker sources remain.
	'-obPKXQsa0qyQPINPhJCw', -- Amazing Global: true onion URL; public tracker sources remain.
	'5hUhM21J-EDaC58WErK9H', -- Cerveceria Regional: true onion URL; ransomware.live remains.
	'W5VRjUl7mPilGBwwzI1F6', -- Cerveceria Regional: true onion URL; ransomware.live remains.
	'akKj4ItVbR1w_SiLVft4Y', -- Cencozotti: true onion URL; public trackers remain.
	'cQzPqL7DV6oUInzAxAPR8' -- Cencozotti: true onion URL; public trackers remain.
);

UPDATE incident_evidence_sources
SET display_order = 1, updated_at = now()
WHERE id = 'vly8iob90Fuf6M27AisJc'
	AND incident_id = 'bI76alojvvyLk_tcPhHe_';

UPDATE incident_evidence_sources
SET display_order = 1, updated_at = now()
WHERE id = 'audit-src-360net-vecert-x-20260705'
	AND incident_id = '46IsQOWu3K4CIxB9dTSwC';

UPDATE incident_evidence_sources
SET display_order = 1, updated_at = now()
WHERE id = 'audit-src-omoikane-vecert-20260704'
	AND incident_id = '3UxDQPLI0ZjHhmId6QvN6';

UPDATE incident_evidence_sources
SET display_order = 2, updated_at = now()
WHERE id = 'audit-src-banco-plaza-gm7-20260705'
	AND incident_id = '3UxDQPLI0ZjHhmId6QvN6';

UPDATE incident_evidence_sources
SET display_order = 1, updated_at = now()
WHERE id = '3mqqtpbVyp5E3P1A69nDw'
	AND incident_id = 'UpCW6dKPxgo5ReCZa_sNa';

UPDATE incident_evidence_sources
SET display_order = 2, updated_at = now()
WHERE id = 'AoafrBN_HPBUvX7hOyxQx'
	AND incident_id = 'UpCW6dKPxgo5ReCZa_sNa';

UPDATE incident_evidence_sources
SET display_order = 3, updated_at = now()
WHERE id = 'SZeO3fFC8KEZsHEUZVV1W'
	AND incident_id = 'UpCW6dKPxgo5ReCZa_sNa';

UPDATE incident_evidence_sources
SET display_order = 1, updated_at = now()
WHERE id = 'btk3AuRJs2n8YYDhLAkEI'
	AND incident_id = 'TZLSHWHEQ5tCsjaPsO5yv';

UPDATE incident_evidence_sources
SET display_order = 2, updated_at = now()
WHERE id = 'audit-src-cerveceria-databreaches-20260705'
	AND incident_id = 'TZLSHWHEQ5tCsjaPsO5yv';

UPDATE incident_evidence_sources
SET display_order = 1, updated_at = now()
WHERE id = 'Qd-2O1XTQbFicEQMSTgxt'
	AND incident_id = 'iyhuKwhkyYDNo5Zo7Yz1j';

UPDATE incident_evidence_sources
SET display_order = 2, updated_at = now()
WHERE id = 'uy7yvdU8D5SPXDp8sgN5J'
	AND incident_id = 'iyhuKwhkyYDNo5Zo7Yz1j';

UPDATE incident_evidence_sources
SET display_order = 1, updated_at = now()
WHERE id = 'ROyGBJ1VbBx51wM2jivDv'
	AND incident_id = 'cbICNMuWzPEeKup0ZPSvQ';

UPDATE incident_evidence_sources
SET display_order = 1, updated_at = now()
WHERE id = 'fTySTey_c7niZ8rHtLU9J'
	AND incident_id = '3sqsQ-94sXGTy_n3wg0Vh';

UPDATE incident_evidence_sources
SET display_order = 1, updated_at = now()
WHERE id = 'FqL4LnitAAxtxL-5cOTQa'
	AND incident_id = 'DyWzqbdc8diOkObs8RI_z';

UPDATE incident_evidence_sources
SET display_order = 1, updated_at = now()
WHERE id = 'es-lzX_x6wh3ItIXlIhEF'
	AND incident_id = 'MnVuRX20E8MA1ECVEJy-l';

UPDATE incident_evidence_sources
SET display_order = 1, updated_at = now()
WHERE id = '1v7nzDj-KL2C29n6DuT38'
	AND incident_id = 'XkeMKxe-WacUJAUTbJGry';

UPDATE incident_evidence_sources
SET display_order = 1, updated_at = now()
WHERE id = 'yeeKSlr3Ac_09EiC_g9pd'
	AND incident_id = 'aNllpBe1_T6ztaV7wCyzg';

UPDATE incident_evidence_sources
SET display_order = 2, updated_at = now()
WHERE id = 'amJugYO_ndW6edZmZk7IJ'
	AND incident_id = 'aNllpBe1_T6ztaV7wCyzg';

UPDATE incident_evidence_sources
SET display_order = 1, updated_at = now()
WHERE id = 'AFhNvfjgQGjaItfOz92eX'
	AND incident_id = 'bM7j28catjesPY-EESLxi';

UPDATE incident_evidence_sources
SET display_order = 1, updated_at = now()
WHERE id = '6nW1JyiktafRlgz3XEqoI'
	AND incident_id = 'zQ-WNupgcJNafnEQ5mj8X';

UPDATE incident_evidence_sources
SET display_order = 2, updated_at = now()
WHERE id = 'oaYihG9FBDysK7SXo0CvY'
	AND incident_id = 'zQ-WNupgcJNafnEQ5mj8X';

-- Remove unsupported incident records. Each of these depended on a dead X post,
-- an auth-gated catalog without a specific victim/objective, or a non-retrievable
-- archive plus non-specific campaign coverage.
DELETE FROM incidents
WHERE id IN (
	'QoTNQH-qD5yafVso8todO', -- Urbavia/GlorySec: only Wayback capture returned 429 and live page is not proof of defacement.
	'kW3PF5OO6Ld1LITEw4htc', -- INTT/HvcKMvsoneria33: DarkForums source dead; no public source found for this specific Nov. 29 2025 / 8.5M-license claim.
	'j-eOcXrnsNpX1UrgGisto', -- Digitel September 2024 data claim: dead X + WeTransfer shell, not public durable evidence.
	'oE90xzfSl30n4wf969_jS', -- sirx .ve catalog: auth-gated generic marketplace search, no specific objective.
	'kMGh37ZdiL6cghZ-FYP0u', -- injectioninferno2 catalog: generic sales listing, no specific victim/objective incident.
	'1X9bQ0DXOC4WtJO2H5JFs', -- TotalSAT: base X post now 404 and no independent public corroboration found.
	'IiDeIady9lVZZtnERT6f8' -- PSUV Nueva Esparta: exact archive source was not retrievable in audit; remaining sources were dead or campaign-level only.
);

DELETE FROM victims v
WHERE v.id IN (
	'jwA0RZ0I9nE8meyQqDwtt'
)
	AND NOT EXISTS (
		SELECT 1
		FROM incident_victims iv
		WHERE iv.victim_id = v.id
	);

DELETE FROM attackers a
WHERE a.id IN (
	'uvXlwub8LvtN6dvdWhpQu',
	'M6sMZh4Ds1WRRDU2PVxtp',
	'5oyqYwTnUpOmXJaoHqtoC',
	'lqZzVThfR0LPW2YVb9Uux'
)
	AND NOT EXISTS (
		SELECT 1
		FROM incident_attackers ia
		WHERE ia.attacker_id = a.id
	);

COMMIT;
