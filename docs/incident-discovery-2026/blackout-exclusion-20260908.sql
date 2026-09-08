-- User-directed scope amendment after checkpoint 73d592a. LOCAL ONLY.
-- Preserve the prior dump and apply this delta to its local reviewed clone.
BEGIN;
DO $$ BEGIN
	IF current_database() <> 'incident_registry_scope_followup_20260908_test' THEN
		RAISE EXCEPTION 'Wrong database: local review clone required';
	END IF;
END $$;
LOCK TABLE incidents, record_translations IN SHARE ROW EXCLUSIVE MODE;
DO $$ BEGIN
	IF NOT EXISTS (SELECT 1 FROM incidents WHERE id='VJP6uzzISiTQmDVWfIijq'
		AND registry_status='pending_verification' AND registry_reason_code='insufficient_evidence')
		OR (SELECT count(*) FROM incidents) <> 360
		OR (SELECT count(*) FROM incidents WHERE registry_status='pending_verification') <> 4
		OR (SELECT count(*) FROM incidents WHERE registry_status='excluded') <> 9
		OR (SELECT count(*) FROM record_translations WHERE id='scope-review-20260908-reason-VJP6uzzISiTQmDVWfIijq') <> 1 THEN
		RAISE EXCEPTION 'Expected pre-amendment checkpoint not present';
	END IF;
END $$;
UPDATE incidents SET
	registry_status='excluded',
	registry_reason_code='insufficient_evidence',
	registry_reason='Excluido por decisión editorial: las fuentes documentan el apagón de 2019 y la atribución oficial a un ciberataque, pero no aportan evidencia suficiente de un ataque informático de terceros. No se admite el apagón como incidente cibernético en el registro. Se preservan la alegación y sus fuentes como contexto histórico; esta decisión no establece que hubo una fabricación deliberada ni determina la causa definitiva del apagón.',
	registry_decided_at=transaction_timestamp(),
	registry_decided_by='Root: explicit user-directed exclusion, 2026-09-08; local only',
	updated_at=transaction_timestamp()
WHERE id='VJP6uzzISiTQmDVWfIijq';
UPDATE record_translations t SET
	source_text=i.registry_reason,
	source_hash=encode(sha256(convert_to(i.registry_reason,'UTF8')),'hex'),
	translated_text='Excluded by editorial decision: the sources document the 2019 blackout and the official attribution to a cyberattack, but provide insufficient evidence of a third-party cyberattack. The blackout is not admitted as a cyber incident in the registry. The allegation and its sources are retained as historical context; this decision does not establish deliberate fabrication or determine the definitive cause of the blackout.',
	updated_at=transaction_timestamp()
FROM incidents i WHERE i.id='VJP6uzzISiTQmDVWfIijq'
	AND t.id='scope-review-20260908-reason-VJP6uzzISiTQmDVWfIijq';
DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE registry_status='included') <> 347
		OR (SELECT count(*) FROM incidents WHERE registry_status='pending_verification') <> 3
		OR (SELECT count(*) FROM incidents WHERE registry_status='excluded') <> 10
		OR (SELECT count(*) FROM incident_evidence_sources) <> 1411
		OR (SELECT count(*) FROM record_translations) <> 1204 THEN
		RAISE EXCEPTION 'Unexpected post-amendment counts';
	END IF;
END $$;
COMMIT;
