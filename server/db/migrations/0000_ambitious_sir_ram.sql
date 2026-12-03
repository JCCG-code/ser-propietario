CREATE TABLE "analisis" (
	"id" serial PRIMARY KEY NOT NULL,
	"usuario_id" integer NOT NULL,
	"anuncio_clave" text NOT NULL,
	"fecha" timestamp with time zone DEFAULT now() NOT NULL,
	"datos" jsonb NOT NULL,
	CONSTRAINT "analisis_usuario_anuncio" UNIQUE("usuario_id","anuncio_clave")
);
--> statement-breakpoint
CREATE TABLE "anuncio" (
	"clave" text PRIMARY KEY NOT NULL,
	"fuente" text NOT NULL,
	"id_portal" text NOT NULL,
	"url" text,
	"img" text,
	"titulo" text,
	"tipo" text,
	"categoria" text NOT NULL,
	"obra_nueva" boolean DEFAULT false NOT NULL,
	"regimen" text,
	"zona_portal" text,
	"calle" text,
	"lat" double precision,
	"lon" double precision,
	"barrio" text,
	"barrios_posibles" text[] DEFAULT '{}'::text[] NOT NULL,
	"barrio_metodo" text,
	"precio" integer,
	"precio_mas_iva" boolean,
	"m2" real,
	"hab" integer,
	"hab_opciones" integer[],
	"banos" integer,
	"planta" text,
	"exterior" integer,
	"ascensor" integer,
	"garaje" text,
	"conservacion" text NOT NULL,
	"marcas" text[] DEFAULT '{}'::text[] NOT NULL,
	"alarmas" text[] DEFAULT '{}'::text[] NOT NULL,
	"compra" integer,
	"impuestos" text,
	"reforma_estimada" integer,
	"texto" text,
	"unidades" jsonb,
	"estado" text DEFAULT 'activo' NOT NULL,
	"primera_vez" timestamp with time zone DEFAULT now() NOT NULL,
	"ultima_vez" timestamp with time zone DEFAULT now() NOT NULL,
	"retirado_desde" timestamp with time zone,
	"ultima_revision" timestamp with time zone,
	"dudas" integer DEFAULT 0 NOT NULL
);
--> statement-breakpoint
CREATE TABLE "cambio" (
	"id" serial PRIMARY KEY NOT NULL,
	"anuncio_clave" text NOT NULL,
	"escaneo_id" integer,
	"fecha" timestamp with time zone DEFAULT now() NOT NULL,
	"tipo" text NOT NULL,
	"antes" jsonb,
	"despues" jsonb
);
--> statement-breakpoint
CREATE TABLE "duplicado" (
	"id" serial PRIMARY KEY NOT NULL,
	"usuario_id" integer NOT NULL,
	"a" text NOT NULL,
	"b" text NOT NULL,
	"motivo" text NOT NULL,
	"estado" text DEFAULT 'pendiente' NOT NULL,
	"creado" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "duplicado_par" UNIQUE("usuario_id","a","b")
);
--> statement-breakpoint
CREATE TABLE "escaneo" (
	"id" serial PRIMARY KEY NOT NULL,
	"tanda" uuid NOT NULL,
	"usuario_id" integer NOT NULL,
	"tipo" text NOT NULL,
	"fuente" text NOT NULL,
	"estado" text DEFAULT 'en_curso' NOT NULL,
	"inicio" timestamp with time zone DEFAULT now() NOT NULL,
	"fin" timestamp with time zone,
	"latido" timestamp with time zone DEFAULT now() NOT NULL,
	"progreso" jsonb,
	"total_portal" integer,
	"paginas" integer,
	"leidos" integer,
	"completo" boolean,
	"errores" text[] DEFAULT '{}'::text[] NOT NULL,
	"resumen" jsonb
);
--> statement-breakpoint
CREATE TABLE "usuario" (
	"id" serial PRIMARY KEY NOT NULL,
	"nombre" text NOT NULL,
	"creado" timestamp with time zone DEFAULT now() NOT NULL,
	"presupuesto_ideal" integer NOT NULL,
	"presupuesto_objetivo" integer NOT NULL,
	"presupuesto_maximo" integer NOT NULL,
	"reforma_tope_m2" integer NOT NULL,
	"webs" text[] DEFAULT '{}'::text[] NOT NULL,
	"filtros" jsonb NOT NULL,
	"pesos" jsonb
);
--> statement-breakpoint
CREATE TABLE "vivienda" (
	"id" serial PRIMARY KEY NOT NULL,
	"usuario_id" integer NOT NULL,
	"creada" timestamp with time zone DEFAULT now() NOT NULL,
	"marca" text,
	"nota" text
);
--> statement-breakpoint
CREATE TABLE "vivienda_anuncio" (
	"usuario_id" integer NOT NULL,
	"anuncio_clave" text NOT NULL,
	"vivienda_id" integer NOT NULL,
	CONSTRAINT "vivienda_anuncio_usuario_id_anuncio_clave_pk" PRIMARY KEY("usuario_id","anuncio_clave")
);
--> statement-breakpoint
ALTER TABLE "analisis" ADD CONSTRAINT "analisis_usuario_id_usuario_id_fk" FOREIGN KEY ("usuario_id") REFERENCES "public"."usuario"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "analisis" ADD CONSTRAINT "analisis_anuncio_clave_anuncio_clave_fk" FOREIGN KEY ("anuncio_clave") REFERENCES "public"."anuncio"("clave") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cambio" ADD CONSTRAINT "cambio_anuncio_clave_anuncio_clave_fk" FOREIGN KEY ("anuncio_clave") REFERENCES "public"."anuncio"("clave") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cambio" ADD CONSTRAINT "cambio_escaneo_id_escaneo_id_fk" FOREIGN KEY ("escaneo_id") REFERENCES "public"."escaneo"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "duplicado" ADD CONSTRAINT "duplicado_usuario_id_usuario_id_fk" FOREIGN KEY ("usuario_id") REFERENCES "public"."usuario"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "duplicado" ADD CONSTRAINT "duplicado_a_anuncio_clave_fk" FOREIGN KEY ("a") REFERENCES "public"."anuncio"("clave") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "duplicado" ADD CONSTRAINT "duplicado_b_anuncio_clave_fk" FOREIGN KEY ("b") REFERENCES "public"."anuncio"("clave") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "escaneo" ADD CONSTRAINT "escaneo_usuario_id_usuario_id_fk" FOREIGN KEY ("usuario_id") REFERENCES "public"."usuario"("id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "vivienda" ADD CONSTRAINT "vivienda_usuario_id_usuario_id_fk" FOREIGN KEY ("usuario_id") REFERENCES "public"."usuario"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "vivienda_anuncio" ADD CONSTRAINT "vivienda_anuncio_usuario_id_usuario_id_fk" FOREIGN KEY ("usuario_id") REFERENCES "public"."usuario"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "vivienda_anuncio" ADD CONSTRAINT "vivienda_anuncio_anuncio_clave_anuncio_clave_fk" FOREIGN KEY ("anuncio_clave") REFERENCES "public"."anuncio"("clave") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "vivienda_anuncio" ADD CONSTRAINT "vivienda_anuncio_vivienda_id_vivienda_id_fk" FOREIGN KEY ("vivienda_id") REFERENCES "public"."vivienda"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "anuncio_fuente_idx" ON "anuncio" USING btree ("fuente");--> statement-breakpoint
CREATE INDEX "cambio_anuncio_idx" ON "cambio" USING btree ("anuncio_clave");--> statement-breakpoint
CREATE INDEX "cambio_fecha_idx" ON "cambio" USING btree ("fecha");--> statement-breakpoint
CREATE INDEX "escaneo_tanda_idx" ON "escaneo" USING btree ("tanda");--> statement-breakpoint
CREATE INDEX "vivienda_anuncio_viv_idx" ON "vivienda_anuncio" USING btree ("vivienda_id");