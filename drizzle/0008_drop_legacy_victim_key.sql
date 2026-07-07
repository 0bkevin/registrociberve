ALTER TABLE "victims" DROP CONSTRAINT IF EXISTS "victims_victim_key_key";
--> statement-breakpoint
ALTER TABLE "victims" DROP COLUMN IF EXISTS "victim_key";
