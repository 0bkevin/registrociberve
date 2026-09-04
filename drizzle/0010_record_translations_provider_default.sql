DO $$ BEGIN
	IF to_regclass('public.record_translations') IS NOT NULL THEN
		ALTER TABLE "record_translations"
			ALTER COLUMN "provider" SET DEFAULT 'script';
	END IF;
END $$;
