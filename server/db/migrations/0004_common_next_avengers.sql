CREATE TABLE "lista_negra" (
	"usuario_id" integer NOT NULL,
	"anuncio_clave" text NOT NULL,
	"fecha" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "lista_negra_usuario_id_anuncio_clave_pk" PRIMARY KEY("usuario_id","anuncio_clave")
);
--> statement-breakpoint
ALTER TABLE "anuncio" ADD COLUMN "promocion" text;--> statement-breakpoint
ALTER TABLE "anuncio" ADD COLUMN "unidad" text;--> statement-breakpoint
ALTER TABLE "anuncio" ADD COLUMN "plano" text;--> statement-breakpoint
ALTER TABLE "anuncio" ADD COLUMN "telefono" text;--> statement-breakpoint
ALTER TABLE "anuncio" ADD COLUMN "anunciante" text;--> statement-breakpoint
ALTER TABLE "anuncio" ADD COLUMN "imgs" text[] DEFAULT '{}'::text[] NOT NULL;--> statement-breakpoint
ALTER TABLE "anuncio" ADD COLUMN "huellas" text[];--> statement-breakpoint
ALTER TABLE "vivienda" ADD COLUMN "principal" text;--> statement-breakpoint
ALTER TABLE "lista_negra" ADD CONSTRAINT "lista_negra_usuario_id_usuario_id_fk" FOREIGN KEY ("usuario_id") REFERENCES "public"."usuario"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "lista_negra" ADD CONSTRAINT "lista_negra_anuncio_clave_anuncio_clave_fk" FOREIGN KEY ("anuncio_clave") REFERENCES "public"."anuncio"("clave") ON DELETE cascade ON UPDATE no action;