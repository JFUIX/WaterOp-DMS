-- Additive schema only. Existing businesses and operational records are unchanged.
ALTER TABLE saas_business ADD COLUMN archived_at TEXT;
--> statement-breakpoint
ALTER TABLE saas_business ADD COLUMN archive_until TEXT;
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS saas_user_activity (user_id TEXT PRIMARY KEY, email TEXT NOT NULL, first_seen TEXT NOT NULL, last_seen TEXT NOT NULL);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS saas_access_event (id TEXT PRIMARY KEY, user_id TEXT NOT NULL, kind TEXT NOT NULL, created_at TEXT NOT NULL);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS saas_access_event_date ON saas_access_event(created_at);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS saas_admin_event (id TEXT PRIMARY KEY, actor_id TEXT NOT NULL, business_id TEXT, action TEXT NOT NULL, reason TEXT NOT NULL, detail TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS saas_admin_event_date ON saas_admin_event(created_at);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS saas_access_event_identity ON saas_access_event(user_id,kind,created_at);
