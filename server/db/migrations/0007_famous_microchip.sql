ALTER TABLE "escaneo" ADD COLUMN "auto" boolean DEFAULT false NOT NULL;--> statement-breakpoint
ALTER TABLE "escaneo" ADD COLUMN "avisado" timestamp with time zone;--> statement-breakpoint
ALTER TABLE "usuario" ADD COLUMN "escaneo_diario" text;--> statement-breakpoint
ALTER TABLE "usuario" ADD COLUMN "correo" text;