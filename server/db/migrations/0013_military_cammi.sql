CREATE TABLE "perfil" (
	"usuario_id" integer PRIMARY KEY NOT NULL,
	"nacimiento" date
);
--> statement-breakpoint
ALTER TABLE "perfil" ADD CONSTRAINT "perfil_usuario_id_usuario_id_fk" FOREIGN KEY ("usuario_id") REFERENCES "public"."usuario"("id") ON DELETE cascade ON UPDATE no action;