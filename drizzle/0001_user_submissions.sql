CREATE TYPE "reported_record_type" AS ENUM('incident', 'attacker', 'objective');
--> statement-breakpoint
CREATE TYPE "user_submission_status" AS ENUM('new', 'reviewing', 'accepted', 'rejected', 'archived');
--> statement-breakpoint
CREATE TABLE "record_correction_reports" (
	"id" text PRIMARY KEY NOT NULL,
	"record_type" "reported_record_type" NOT NULL,
	"record_id" text NOT NULL,
	"record_title" text,
	"page_url" text,
	"issue" text NOT NULL,
	"suggested_correction" text,
	"source_url" text,
	"contact_email" text,
	"status" "user_submission_status" DEFAULT 'new' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "incident_submissions" (
	"id" text PRIMARY KEY NOT NULL,
	"title" text NOT NULL,
	"description" text,
	"incident_date" date,
	"target_name" text,
	"attacker_name" text,
	"links" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"contact_email" text,
	"status" "user_submission_status" DEFAULT 'new' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE INDEX "record_correction_reports_record_idx" ON "record_correction_reports" USING btree ("record_type", "record_id");
--> statement-breakpoint
CREATE INDEX "record_correction_reports_status_idx" ON "record_correction_reports" USING btree ("status");
--> statement-breakpoint
CREATE INDEX "incident_submissions_status_idx" ON "incident_submissions" USING btree ("status");
--> statement-breakpoint
CREATE INDEX "incident_submissions_created_at_idx" ON "incident_submissions" USING btree ("created_at");
