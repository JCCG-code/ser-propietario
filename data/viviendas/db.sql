--
-- PostgreSQL database dump
--



-- Dumped from database version 17.12
-- Dumped by pg_dump version 17.12

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: drizzle; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA drizzle;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: __drizzle_migrations; Type: TABLE; Schema: drizzle; Owner: -
--

CREATE TABLE drizzle.__drizzle_migrations (
    id integer NOT NULL,
    hash text NOT NULL,
    created_at bigint
);


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE; Schema: drizzle; Owner: -
--

CREATE SEQUENCE drizzle.__drizzle_migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: drizzle; Owner: -
--

ALTER SEQUENCE drizzle.__drizzle_migrations_id_seq OWNED BY drizzle.__drizzle_migrations.id;


--
-- Name: analisis; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.analisis (
    id integer NOT NULL,
    usuario_id integer NOT NULL,
    anuncio_clave text NOT NULL,
    fecha timestamp with time zone DEFAULT now() NOT NULL,
    datos jsonb NOT NULL
);


--
-- Name: analisis_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.analisis_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: analisis_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.analisis_id_seq OWNED BY public.analisis.id;


--
-- Name: anuncio; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.anuncio (
    clave text NOT NULL,
    fuente text NOT NULL,
    id_portal text NOT NULL,
    url text,
    img text,
    titulo text,
    tipo text,
    categoria text NOT NULL,
    obra_nueva boolean DEFAULT false NOT NULL,
    regimen text,
    zona_portal text,
    calle text,
    lat double precision,
    lon double precision,
    barrio text,
    barrios_posibles text[] DEFAULT '{}'::text[] NOT NULL,
    barrio_metodo text,
    precio integer,
    precio_mas_iva boolean,
    m2 real,
    hab integer,
    hab_opciones integer[],
    banos integer,
    planta text,
    exterior integer,
    ascensor integer,
    garaje text,
    conservacion text NOT NULL,
    marcas text[] DEFAULT '{}'::text[] NOT NULL,
    alarmas text[] DEFAULT '{}'::text[] NOT NULL,
    compra integer,
    impuestos text,
    reforma_estimada integer,
    estado text DEFAULT 'activo'::text NOT NULL,
    primera_vez timestamp with time zone DEFAULT now() NOT NULL,
    ultima_vez timestamp with time zone DEFAULT now() NOT NULL,
    retirado_desde timestamp with time zone,
    ultima_revision timestamp with time zone,
    dudas integer DEFAULT 0 NOT NULL,
    promocion text,
    unidad text,
    plano text,
    telefono text,
    anunciante text,
    imgs text[] DEFAULT '{}'::text[] NOT NULL,
    huellas text[]
);


--
-- Name: cambio; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cambio (
    id integer NOT NULL,
    anuncio_clave text NOT NULL,
    escaneo_id integer,
    fecha timestamp with time zone DEFAULT now() NOT NULL,
    tipo text NOT NULL,
    antes jsonb,
    despues jsonb
);


--
-- Name: cambio_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.cambio_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cambio_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.cambio_id_seq OWNED BY public.cambio.id;


--
-- Name: duplicado; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.duplicado (
    id integer NOT NULL,
    usuario_id integer NOT NULL,
    a text NOT NULL,
    b text NOT NULL,
    motivo text NOT NULL,
    estado text DEFAULT 'pendiente'::text NOT NULL,
    creado timestamp with time zone DEFAULT now() NOT NULL,
    tipo text DEFAULT 'misma'::text NOT NULL
);


--
-- Name: duplicado_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.duplicado_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: duplicado_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.duplicado_id_seq OWNED BY public.duplicado.id;


--
-- Name: escaneo; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.escaneo (
    id integer NOT NULL,
    tanda uuid NOT NULL,
    usuario_id integer NOT NULL,
    tipo text NOT NULL,
    fuente text NOT NULL,
    estado text DEFAULT 'en_curso'::text NOT NULL,
    inicio timestamp with time zone DEFAULT now() NOT NULL,
    fin timestamp with time zone,
    latido timestamp with time zone DEFAULT now() NOT NULL,
    progreso jsonb,
    total_portal integer,
    paginas integer,
    leidos integer,
    completo boolean,
    errores text[] DEFAULT '{}'::text[] NOT NULL,
    resumen jsonb,
    auto boolean DEFAULT false NOT NULL,
    avisado timestamp with time zone
);


--
-- Name: escaneo_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.escaneo_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: escaneo_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.escaneo_id_seq OWNED BY public.escaneo.id;


--
-- Name: lista_negra; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lista_negra (
    usuario_id integer NOT NULL,
    anuncio_clave text NOT NULL,
    fecha timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: usuario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario (
    id integer NOT NULL,
    nombre text NOT NULL,
    creado timestamp with time zone DEFAULT now() NOT NULL,
    presupuesto_ideal integer NOT NULL,
    presupuesto_objetivo integer NOT NULL,
    presupuesto_maximo integer NOT NULL,
    reforma_tope_m2 integer NOT NULL,
    webs text[] DEFAULT '{}'::text[] NOT NULL,
    filtros jsonb NOT NULL,
    pesos jsonb,
    escaneo_diario text,
    correo text
);


--
-- Name: usuario_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.usuario_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: usuario_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.usuario_id_seq OWNED BY public.usuario.id;


--
-- Name: vivienda; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.vivienda (
    id integer NOT NULL,
    usuario_id integer NOT NULL,
    creada timestamp with time zone DEFAULT now() NOT NULL,
    marca text,
    nota text,
    principal text,
    exterior boolean
);


--
-- Name: vivienda_anuncio; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.vivienda_anuncio (
    usuario_id integer NOT NULL,
    anuncio_clave text NOT NULL,
    vivienda_id integer NOT NULL
);


--
-- Name: vivienda_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.vivienda_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: vivienda_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.vivienda_id_seq OWNED BY public.vivienda.id;


--
-- Name: __drizzle_migrations id; Type: DEFAULT; Schema: drizzle; Owner: -
--

ALTER TABLE ONLY drizzle.__drizzle_migrations ALTER COLUMN id SET DEFAULT nextval('drizzle.__drizzle_migrations_id_seq'::regclass);


--
-- Name: analisis id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analisis ALTER COLUMN id SET DEFAULT nextval('public.analisis_id_seq'::regclass);


--
-- Name: cambio id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cambio ALTER COLUMN id SET DEFAULT nextval('public.cambio_id_seq'::regclass);


--
-- Name: duplicado id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.duplicado ALTER COLUMN id SET DEFAULT nextval('public.duplicado_id_seq'::regclass);


--
-- Name: escaneo id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.escaneo ALTER COLUMN id SET DEFAULT nextval('public.escaneo_id_seq'::regclass);


--
-- Name: usuario id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario ALTER COLUMN id SET DEFAULT nextval('public.usuario_id_seq'::regclass);


--
-- Name: vivienda id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vivienda ALTER COLUMN id SET DEFAULT nextval('public.vivienda_id_seq'::regclass);


--
-- Data for Name: __drizzle_migrations; Type: TABLE DATA; Schema: drizzle; Owner: -
--

COPY drizzle.__drizzle_migrations (id, hash, created_at) FROM stdin;
1	a0fd4df9e7489c2f75a07174bf91df91bcda921822c41654dbbc5ad72eb5c42a	1796293286262
2	4582b833bda570615dac9489df57d79027121cf09737e8f3daefacfb8fefbf2b	1796297337267
3	6cec3afd189060fc3663c1aec656fc0abefd8e1d14da1ce889177ffc99fcf031	1796297811350
4	1e8f7e861e380c8139d5161d54f6a15a7f75316dda7133d8a3d9bb5a29908e26	1796297897921
5	90a4ac265dd1c026dfb2286b732b096483239399e9a5da7461146d93b3d26c6a	1796299544311
6	4afa9afdd138294c1c2e8bf991175da978259b6d1590f528ce903c5eea6a9c4d	1796299545482
7	cf339b511b811eb6e1abc6fbc23a12cc0d675ee53ba2e709d7da45d96efca6fc	1796311154631
8	8c5f81300a92a55a0c57f41fa0fb96927c7f28744e77369f8c66d8da17b22c5e	1796314532816
\.


--
-- Data for Name: analisis; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.analisis (id, usuario_id, anuncio_clave, fecha, datos) FROM stdin;
1	1	idealista:113009333	2026-12-03 14:21:37.146042+01	{"clave": "idealista:113009333", "fecha": "2026-12-03", "a_favor": ["Precio muy bajo: 139.900 € para una casa de dos plantas con cochera, patio, azotea y dos trasteros.", "Por debajo de 150.000 €: ITP al 3,5 %.", "Estructura de 2000, mejor que la de tu casa de referencia (1987).", "Exterior propio por partida doble (patio y azotea), ideal para los gatos.", "Cochera grande que también sirve de taller o almacén.", "Barrio en el puesto 8 de 67 para casas; a 18 minutos andando de las Tendillas."], "reforma": {"partidas": [{"max": 11000, "min": 6000, "partida": "Ventanas de aluminio con RPT o PVC con doble vidrio de control solar (~15 m² de huecos)"}, {"max": 6000, "min": 3000, "partida": "Bomba de calor: 3–4 splits inverter (salón y dormitorios)"}, {"max": 14500, "min": 7000, "partida": "Reimpermeabilizar y aislar la azotea (peor caso, ~97 m²)"}, {"max": 4500, "min": 2500, "partida": "Revisión eléctrica + certificado (CIE) y pintura completa"}, {"max": 5400, "min": 2800, "partida": "Imprevistos (15 %)"}], "total_max": 41400, "total_min": 21300}, "resumen": "Adosado de dos plantas (unos 97 m² cada una): abajo cochera grande, aseo y trastero; arriba 3 dormitorios, salón, cocina con salida a patio y baño, más azotea con otro trastero. La estructura es de una época sin riesgo de aluminosis y la casa está cuidada, pero la envolvente es la de origen: certificado energético G, ventanas de aluminio probablemente sin rotura de puente térmico y sin calefacción. Incluso con ventanas nuevas, climatización y aislamiento de la azotea, el total queda unos 40.000–55.000 € por debajo de tus 220.000 €. Antes de seguir, comprueba si pagas tú los honorarios de la agencia y cuántos m² tiene en el Catastro.", "titular": "Casa del año 2000 con cochera, patio y azotea, para entrar a vivir: muy por debajo del presupuesto, pero fría en invierno y calurosa en verano (certificado G, sin calefacción).", "elementos": [{"nota": "🟢", "grupo": "A", "porque": "Construida en 2000 según el anuncio: hormigón armado y viguetas de después de 1977, sin riesgo de aluminosis. Falta confirmar el año en el Catastro.", "elemento": "Cimentación y estructura"}, {"nota": "🟢", "grupo": "A", "porque": "En las fotos no se ven flechas ni grietas; los techos de la planta baja están rectos.", "elemento": "Forjados"}, {"nota": "🟡", "grupo": "B", "porque": "Certificado energético G (el peor). Ladrillo de la NBE-CT-79 con poco aislamiento. Sin calefacción.", "elemento": "Fachada y aislamiento"}, {"nota": "❓", "grupo": "B", "porque": "Azotea transitable con baldosa de barro; no se sabe si alguna vez se ha reimpermeabilizado o aislado. Ahí entra casi todo el calor del verano a los dormitorios.", "elemento": "Cubierta (azotea)"}, {"nota": "❓", "grupo": "B", "porque": "En la cochera, una pared tiene manchas y parches de yeso. Puede ser solo un arreglo o humedad por capilaridad: mirarlo en la visita.", "elemento": "Humedades"}, {"nota": "🟡", "grupo": "C", "porque": "Aluminio blanco y oscuro de origen, con persianas y rejas; por la época y el certificado G, casi seguro sin RPT y con vidrio simple o doble básico.", "elemento": "Ventanas"}, {"nota": "🟢", "grupo": "C", "porque": "Tiene persianas en dormitorios y salón, y el patio está alicatado y cerrado (fresco).", "elemento": "Protección solar"}, {"nota": "🟢", "grupo": "D", "porque": "Del año 2000: toma de tierra, diferencial y cobre o multicapa. Basta una revisión.", "elemento": "Electricidad y fontanería"}, {"nota": "🟡", "grupo": "D", "porque": "No tiene calefacción y no se ven aparatos de aire acondicionado: hay que poner bomba de calor por estancias.", "elemento": "Climatización"}, {"nota": "🟢", "grupo": "E", "porque": "Mármol y terrazo en buen estado; baño y cocina del año 2000, anticuados pero funcionales («para entrar a vivir»). Cambiarlos es opcional.", "elemento": "Suelos, baños y cocina"}], "en_contra": ["Certificado G y sin calefacción: sin ventanas nuevas y sin aislar la azotea, la planta de arriba será muy calurosa en verano.", "La vivienda propiamente dicha está en una sola planta (~85–90 m² útiles); la planta baja es cochera.", "Las escaleras entre la cochera, la vivienda y la azotea pueden ser un problema más adelante.", "Zona inundable en el periodo de 500 años (riesgo bajo, pero puede encarecer el seguro).", "Baño y cocina anticuados: no hay que cambiarlos, pero si quieres reformarlos suma 10.000–25.000 €."], "preguntas": ["¿Los honorarios de la agencia los paga el comprador? El anuncio dice que no están incluidos en el precio; si es así, son unos 4.000–5.000 € más.", "Referencia catastral y nota simple: año, m² construidos (el anuncio dice 100 m² pero describe dos plantas de 97 m²) y que la azotea, el trastero de arriba y la cochera estén declarados.", "Certificado energético completo (consumo y qué recomienda mejorar).", "¿Cuándo se impermeabilizó la azotea por última vez? ¿Ha habido goteras?", "Las manchas de la pared de la cochera: ¿humedad o un arreglo?", "¿De qué material son las ventanas? ¿Tienen doble vidrio?", "Dirección exacta: la zona es inundable en el periodo de 500 años; comprobar que la calle no esté en la de 100 años."], "veredicto": "amarillo", "coste_total": {"max": 188200, "min": 168100}}
2	1	idealista:108028426	2026-12-03 16:38:34.930652+01	{"clave": "idealista:108028426", "fecha": "2026-12-03", "a_favor": ["Exterior doble: patio y azotea amplia.", "Cochera y trastero.", "Valdeolleros es un barrio con todos los servicios."], "reforma": {"partidas": [{"max": 132000, "min": 88000, "partida": "Opción reforma integral (~110 m² útiles × 800–1.200 €/m², sin contar refuerzo de estructura)"}, {"max": 8000, "min": 3000, "partida": "Retirada de fibrocemento y nueva cubierta (incluida arriba solo en parte)"}], "total_max": 140000, "total_min": 91000}, "resumen": "Casa de 1950 en Valdeolleros con 135 m² construidos en dos plantas, patio, azotea, cochera y trastero. El vendedor la anuncia como para derribar y la vende como oportunidad de inversión. Con 165.000 € de precio y el ITP al 7 %, solo te quedan unos 41.000 € para obra: unos 380 €/m², muy por debajo de lo que costaría una reforma integral de una casa de 1950 (800–1.200 €/m²) o una casa nueva (1.300–1.800 €/m²). Por cualquier camino el total supera los 240.000 €.", "titular": "El propio anuncio dice que la casa es «para derribar»: es un solar con casa vieja, y rehacerla o reformarla se sale de tu presupuesto.", "elementos": [{"nota": "🔴", "grupo": "A", "porque": "El vendedor dice «para derribar». Es de 1950 (autarquía: hormigones pobres y calidad muy variable). Sin un informe técnico que diga lo contrario, cuenta como descarte.", "elemento": "Estructura y cimentación"}, {"nota": "❓", "grupo": "A", "porque": "No se ven en las fotos. De 1950 pueden ser mixtos o de madera.", "elemento": "Forjados"}, {"nota": "🔴", "grupo": "B", "porque": "El patio y algunas estancias de la azotea están cubiertos con chapa ondulada gris; de antes de 2002, probablemente fibrocemento (amianto). Habría que retirarla con una empresa autorizada.", "elemento": "Cubiertas"}, {"nota": "🔴", "grupo": "B", "porque": "Pintura levantada y manchas en la parte baja de las paredes de los dormitorios: típico de humedad por capilaridad.", "elemento": "Humedades"}, {"nota": "🟡", "grupo": "B", "porque": "Muros de 1950 sin aislamiento. El certificado energético es E.", "elemento": "Fachada y aislamiento"}, {"nota": "🟡", "grupo": "C", "porque": "Aluminio antiguo con vidrio simple y rejas.", "elemento": "Ventanas"}, {"nota": "🟡", "grupo": "D", "porque": "Antiguas. Tiene un split de aire acondicionado, pero la electricidad y la fontanería habría que rehacerlas.", "elemento": "Instalaciones"}, {"nota": "🟡", "grupo": "E", "porque": "Cocina y baño antiguos aunque usables; zócalos de azulejo en patio y pasillo.", "elemento": "Acabados"}], "en_contra": ["El propio vendedor dice que es para derribar.", "Es de 1950 y probablemente tiene amianto en las cubiertas de chapa y humedad en las paredes.", "Por encima de 150.000 € el ITP sube al 7 %: unos 11.550 € de impuestos.", "Reformarla o rehacerla pasa de los 240.000 € en cualquier caso.", "Solo 2 dormitorios y 1 baño en 135 m²."], "preguntas": ["¿Por qué la anuncian como «para derribar»? ¿Hay algún informe técnico o una orden municipal?", "Dirección y referencia catastral exactas (la ubicación del anuncio es aproximada).", "¿Los honorarios de la agencia los paga el comprador? El anuncio dice que no están incluidos."], "veredicto": "rojo", "coste_total": {"max": 318550, "min": 269550}}
3	1	fotocasa:176616053	2026-12-03 18:07:29.082653+01	{"clave": "fotocasa:176616053", "fecha": "2026-12-03", "a_favor": ["Exterior de sobra: patio y dos terrazas, bueno para los gatos.", "Cochera propia.", "Cañero es un barrio de casas bajas, a mano del centro.", "Si la estructura está bien, es una casa de barriada fácil de redistribuir a tu gusto."], "reforma": {"partidas": [{"max": 4300, "min": 3000, "partida": "Instalación eléctrica completa + certificado"}, {"max": 6000, "min": 3000, "partida": "Fontanería completa"}, {"max": 10000, "min": 5000, "partida": "Baño"}, {"max": 15000, "min": 6000, "partida": "Cocina"}, {"max": 7500, "min": 4000, "partida": "Ventanas de aluminio con RPT o PVC con doble vidrio (~10 m² de huecos)"}, {"max": 12000, "min": 5000, "partida": "Revocos y pintura de toda la casa"}, {"max": 9000, "min": 4200, "partida": "Impermeabilizar y aislar las azoteas (~60 m²)"}, {"max": 6800, "min": 3400, "partida": "Suelos (85 m² de porcelánico)"}, {"max": 5000, "min": 2000, "partida": "Cambiar la escalera metálica exterior"}, {"max": 6000, "min": 3000, "partida": "Climatización: 3–4 splits"}, {"max": 3200, "min": 1750, "partida": "Puertas interiores"}, {"max": 5000, "min": 2000, "partida": "Licencia de obra y proyecto"}, {"max": 13450, "min": 6350, "partida": "Imprevistos (15 %)"}], "total_max": 103250, "total_min": 48700}, "resumen": "Casa de barriada (las de alrededor son de 1953 según el Catastro), con certificado energético G y anunciada «a reformar». Abajo tiene dos dormitorios, baño, cocina, salón, patio y cochera; arriba, un dormitorio pequeño y dos terrazas. Hay que rehacerlo prácticamente todo: instalaciones, cocina, baño, revocos, azoteas, ventanas y la escalera metálica exterior. Con la compra a 165.700 € (ITP al 7 %), la reforma te deja entre 214.000 y 269.000 €: cabe en tu objetivo solo si sale en la parte baja, y antes hay que confirmar la estructura y los metros reales.", "titular": "Casa de los años 50 en Cañero con patio, dos terrazas y cochera, pero hay que reformarla entera: solo cuadra si la estructura está sana y la obra sale barata.", "elementos": [{"nota": "❓", "grupo": "A", "porque": "Barriada de 1953: muros de carga de ladrillo y forjados de viguetas o vigas, de la época de la autarquía (calidad muy variable). En la planta de arriba se ve una grieta en la esquina entre pared y techo: puede ser solo del enlucido o un movimiento. Que lo mire un técnico.", "elemento": "Estructura y cimentación"}, {"nota": "❓", "grupo": "A", "porque": "No se ven. Entre 1950 y 1977 hay riesgo de viguetas con cemento aluminoso: hay que comprobarlo en la visita o con una cata.", "elemento": "Forjados"}, {"nota": "🟡", "grupo": "B", "porque": "Paredes desconchadas y con el enlucido caído en las habitaciones de arriba; un hueco tapiado con ladrillo visto. Sin aislamiento (certificado G).", "elemento": "Fachada y muros"}, {"nota": "🟡", "grupo": "B", "porque": "Azoteas de baldosa de barro de origen, con un faldón de teja al lado. Hay que impermeabilizarlas y aislarlas.", "elemento": "Cubiertas y terrazas"}, {"nota": "❓", "grupo": "B", "porque": "Paredes manchadas en la parte baja de la cocina y del salón; puede ser humedad o suciedad.", "elemento": "Humedades"}, {"nota": "🟡", "grupo": "C", "porque": "Aluminio antiguo con vidrio simple; hay que cambiarlas todas.", "elemento": "Ventanas"}, {"nota": "🟡", "grupo": "D", "porque": "Electricidad y fontanería antiguas, a rehacer enteras. La calefacción es eléctrica y no se ve aire acondicionado.", "elemento": "Instalaciones"}, {"nota": "🟡", "grupo": "E", "porque": "Cocina sin electrodomésticos y con azulejos arrancados; el baño es de mármol y aprovechable con arreglos; suelos de terrazo; la escalera metálica exterior está oxidada.", "elemento": "Acabados"}], "en_contra": ["Hay que reformarla entera: el total va de 214.000 a 269.000 € y solo la parte baja cabe en tu objetivo.", "Entre 573 y 1.210 €/m², roza tu tope de 1.200 €/m² en el peor caso.", "Estructura de los años 50 sin comprobar, con una grieta visible.", "Por pasar de 150.000 €, el ITP es del 7 %.", "Un dormitorio está en otra planta, subiendo por una escalera metálica exterior."], "preguntas": ["Dirección y referencia catastral: el anuncio dice 85 m², pero las casas de alrededor tienen unos 150 m² construidos. ¿Los 85 son útiles o solo de una parte?", "Año de construcción exacto y si los forjados son de viguetas, para descartar aluminosis.", "La grieta de la esquina del techo en la habitación de arriba: ¿desde cuándo está y ha crecido?", "¿Están legalizadas las construcciones de la tercera planta (terraza y cuartos de arriba)? Si no coinciden con el Catastro, la casa podría no ser hipotecable.", "¿Los honorarios de la agencia los paga el comprador?", "Margen de negociación: por debajo de 150.000 € el ITP baja al 3,5 % y te ahorras unos 5.000 €."], "veredicto": "condicionado", "coste_total": {"max": 268960, "min": 214410}}
4	1	fotocasa:191232734	2026-12-03 18:39:28.980972+01	{"clave": "fotocasa:191232734", "fecha": "2026-12-03", "a_favor": ["Para entrar a vivir: cocina, fontanería, electricidad y patio reformados.", "Patio propio (bueno para los gatos) y además patio andaluz comunitario.", "Pleno casco histórico, junto a San Pedro: es la misma zona de tu casa actual.", "Comunidad pequeña (10 vecinos) y barata: 75 €/mes con el agua incluida; IBI de 95 €.", "Muy por debajo de tu presupuesto: unos 20.000–25.000 € de margen."], "reforma": {"partidas": [{"max": 4500, "min": 0, "partida": "Opcional: 2–3 splits en los dormitorios"}, {"max": 6000, "min": 0, "partida": "Opcional a medio plazo: ventanas con RPT y doble vidrio (~8 m² de huecos)"}], "total_max": 10500, "total_min": 0}, "resumen": "Bajo de 3 dormitorios, un baño, cocina equipada y patio propio pequeño, en un edificio de 10 vecinos con patio andaluz comunitario, en la Plaza Conde de Gavia (casco histórico). Está reformado y bien cuidado, y con todo sale por unos 193.000–200.000 €. Dos condiciones antes de seguir: el edificio es de 1975 (época de riesgo de aluminosis), así que hay que pedir la ITE o IEE; y la cochera y el trastero son de alquiler (se puede subrogar), no tuyos, así que no cumple tu filtro de cochera propia.", "titular": "Bajo reformado con patio propio en San Pedro, para entrar a vivir y muy por debajo del presupuesto, pero el edificio es de 1975 y la cochera no va incluida: es un alquiler.", "elementos": [{"nota": "❓", "grupo": "A", "porque": "Catastro: edificio de 1975, con sótano de aparcamiento de 387 m². Las viguetas de 1950–1977 pueden tener cemento aluminoso: pedir la ITE/IEE del edificio. En las fotos no se ven grietas ni flechas.", "elemento": "Estructura y forjados"}, {"nota": "🟡", "grupo": "B", "porque": "Certificado E. Fachada de ladrillo enfoscado, sin aislamiento apreciable. El patio da al norte: fresco en verano y frío en invierno.", "elemento": "Fachada y aislamiento"}, {"nota": "❓", "grupo": "B", "porque": "Azotea comunitaria transitable; en un bajo no te afecta directamente, pero si hay que rehacerla llega como derrama.", "elemento": "Cubierta"}, {"nota": "🟡", "grupo": "B", "porque": "En un bajo de 1975 sobre sótano no se ven manchas en las fotos, pero hay que mirar los zócalos en la visita.", "elemento": "Humedades"}, {"nota": "🟡", "grupo": "C", "porque": "Mezcla de ventanas de madera y de aluminio blanco con persianas y rejas; no parecen de rotura de puente térmico. Se pueden cambiar más adelante.", "elemento": "Ventanas"}, {"nota": "🟢", "grupo": "D", "porque": "Reformadas según el anuncio; termo eléctrico de 80 l.", "elemento": "Electricidad y fontanería"}, {"nota": "🟡", "grupo": "D", "porque": "Solo un split en el salón y ventiladores de techo en los dormitorios.", "elemento": "Climatización"}, {"nota": "🟢", "grupo": "E", "porque": "Suelos de gres claro, cocina moderna equipada y baño en buen estado. Listo para entrar.", "elemento": "Acabados"}], "en_contra": ["La cochera es de alquiler, no propia: si la quieres en propiedad, en el casco cuesta unos 35.000 € más.", "Edificio de 1975: hay que descartar aluminosis antes de comprar.", "Bajo con orientación norte: poca luz directa en el salón y el patio.", "Solo un baño.", "Por pasar de 150.000 €, el ITP es del 7 % (unos 12.500 €)."], "preguntas": ["ITE/IEE del edificio (es de 1975): ¿se ha revisado si las viguetas tienen cemento aluminoso?", "Actas de la comunidad de los últimos años: ¿hay derramas previstas (azotea, fachada, bajantes)?", "¿Cuánto cuesta al mes el alquiler de la cochera y el trastero? ¿Está en el sótano del propio edificio? ¿Se podrían comprar?", "¿Cuál de los tres bajos es (A, B o C)? En el Catastro miden 99, 92 y 137 m² con zonas comunes; el anuncio dice 83 m².", "Valor de referencia del Catastro: el ITP se paga sobre el mayor entre ese valor y el precio.", "El mismo piso lo anuncian varias agencias: elegir la que diga por escrito que no cobra honorarios al comprador (en este anuncio, los del vendedor van incluidos)."], "veredicto": "condicionado", "coste_total": {"max": 203923, "min": 193423}}
\.


--
-- Data for Name: anuncio; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.anuncio (clave, fuente, id_portal, url, img, titulo, tipo, categoria, obra_nueva, regimen, zona_portal, calle, lat, lon, barrio, barrios_posibles, barrio_metodo, precio, precio_mas_iva, m2, hab, hab_opciones, banos, planta, exterior, ascensor, garaje, conservacion, marcas, alarmas, compra, impuestos, reforma_estimada, estado, primera_vez, ultima_vez, retirado_desde, ultima_revision, dudas, promocion, unidad, plano, telefono, anunciante, imgs, huellas) FROM stdin;
idealista:112642336	idealista	112642336	https://www.idealista.com/inmueble/112642336/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/94/ff/c9/1476962959.jpg	Casa o chalet independiente en Campo de la Verdad, Córdoba	Casa o chalet independiente	casa	f	\N	Campo de la Verdad	\N	\N	\N	Campo de la Verdad-Miraflores	{"Campo de la Verdad-Miraflores"}	zona del anuncio	140000	\N	196	3	\N	3	\N	\N	\N	mencionado	reformado	{+reformado,+garaje,+jardin}	{}	146900	ITP 3,5 %	0	activo	2026-12-03 13:30:01.753486+01	2026-12-03 18:41:54.003+01	\N	2026-12-03 18:41:54.003+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/94/ff/c9/1476962959.jpg}	{55114165e58d4e47}
idealista:113172566	idealista	113172566	https://www.idealista.com/inmueble/113172566/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/47/93/36/1495525316.jpg	Piso en Calle de Damasco, Ciudad Jardín, Córdoba	Piso	piso	f	\N	Ciudad Jardín	Calle de Damasco	\N	\N	Ciudad Jardín	{"Ciudad Jardín"}	zona del anuncio	163000	\N	80	3	\N	1	7ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje}	{}	176410	ITP 7,0 %	12000	activo	2026-12-03 12:15:11.211586+01	2026-12-03 18:41:54.007+01	\N	2026-12-03 18:41:54.007+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/47/93/36/1495525316.jpg}	{0117171733b3a3a5}
idealista:109636454	idealista	109636454	https://www.idealista.com/inmueble/109636454/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/c0/3e/01/1380853540.jpg	Piso en Fuensanta - Arcángel - Santuario, Córdoba	Piso	piso	f	\N	Fuensanta - Arcángel - Santuario	\N	37.879335	-4.7684395	Arcángel	{Arcángel}	coordenadas de la ficha	155000	\N	80	3	\N	2	\N	\N	\N	\N	desconocido	{+terraza,+garaje,+balcon}	{}	167850	ITP 7,0 %	12000	activo	2026-12-03 13:30:01.753486+01	2026-12-03 15:47:21.163+01	\N	2026-12-03 15:47:21.163+01	0	\N	\N	\N	\N	Inmobiliaria Forte	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/c0/3e/01/1380853540.jpg}	{0f0c189e9c1f1e99}
idealista:109936524	idealista	109936524	https://www.idealista.com/inmueble/109936524/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/68/81/f1/1390245100.jpg	Casa o chalet independiente en Villarrubia, Córdoba	Casa o chalet independiente	casa	f	\N	Villarrubia	\N	\N	\N	Villarubia	{Villarubia}	zona del anuncio	160000	\N	300	5	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+azotea,+garaje,+jardin,+trastero}	{}	173200	ITP 7,0 %	0	activo	2026-12-03 13:30:01.753486+01	2026-12-03 18:41:53.999+01	\N	2026-12-03 18:41:53.999+01	0	\N	\N	\N	\N	Inmobiliaria Forte	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/68/81/f1/1390245100.jpg}	{169e1babab828383}
idealista:111168185	idealista	111168185	https://www.idealista.com/inmueble/111168185/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/b6/99/4b/1433910521.jpg	Piso en Naranjo - Mirabueno, Córdoba	Piso	piso	f	\N	Naranjo - Mirabueno	\N	\N	\N	El Naranjo	{"El Naranjo"}	zona del anuncio	135000	\N	100	2	\N	1	Bajo exterior sin ascensor	1	0	opcional	reformado	{+reformado,+patio,+garaje,+terraza,+trastero}	{}	141725	ITP 3,5 %	0	activo	2026-12-03 13:30:01.753486+01	2026-12-03 14:11:08.949+01	\N	2026-12-03 14:11:08.949+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/b6/99/4b/1433910521.jpg}	{1f1f37373737333d}
idealista:108577186	idealista	108577186	https://www.idealista.com/inmueble/108577186/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/63/ab/88/1348944457.jpg	Piso en Pasaje Solidaridad, Fuensanta - Arcángel - Santuario, Córdoba	Piso	piso	f	\N	Fuensanta - Arcángel - Santuario	Pasaje Solidaridad	37.8793895	-4.760979	Arcángel	{Arcángel}	coordenadas de la ficha	144000	\N	148	4	\N	2	5ª planta exterior sin ascensor	1	0	\N	desconocido	{+terraza,+garaje,+trastero}	{}	151040	ITP 3,5 %	22200	activo	2026-12-03 12:51:03.223619+01	2026-12-03 15:47:21.153+01	\N	2026-12-03 15:47:21.153+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/63/ab/88/1348944457.jpg}	{7d34373706171157}
idealista:113100958	idealista	113100958	https://www.idealista.com/inmueble/113100958/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/61/bd/e7/1493060825.jpg	Piso en Agrupacion Cordoba, Valdeolleros - Zumbacón - Camping, Córdoba	Piso	piso	f	\N	Valdeolleros - Zumbacón - Camping	Agrupacion Cordoba	37.895931	-4.7689265	Zumbacón-Gavilán	{Zumbacón-Gavilán}	coordenadas de la ficha	170000	\N	77	2	\N	1	1ª planta exterior con ascensor	1	1	mencionado	reformado	{+reformado,+garaje}	{}	183900	ITP 7,0 %	0	activo	2026-12-03 12:15:11.211586+01	2026-12-03 18:41:54.01+01	\N	2026-12-03 18:41:54.01+01	0	\N	\N	\N	\N	Carlos Lucena Asesoramiento Inmobiliario	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/61/bd/e7/1493060825.jpg}	{7724ad78d9722939}
fotocasa:191233939	fotocasa	191233939	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191233939/d	https://static.fotocasa.es/images/ads/af6954eb-bd84-4300-beea-a1579cd5a35e?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.886590991031	-4.7732949911255	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+azotea,+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.496+01	\N	2026-12-03 18:45:38.496+01	0	\N	\N	\N	\N	LAMSA INMOBILIARIA	{https://static.fotocasa.es/images/ads/af6954eb-bd84-4300-beea-a1579cd5a35e?rule=web_412x257,https://static.fotocasa.es/images/ads/a89f26a2-2b6e-4a5f-aece-c885316254c5?rule=web_412x257,https://static.fotocasa.es/images/ads/1a9cc2d5-a3f4-4c6a-9849-304691059b2b?rule=web_412x257,https://static.fotocasa.es/images/ads/b6b94d63-cb42-4520-a6ca-8249f41db69c?rule=web_412x257,https://static.fotocasa.es/images/ads/e0b1d490-24b7-4b99-bfd9-30f0f36555ec?rule=web_412x257}	{0e17133333c38307,cc4c4c4cc203313f,beaeb6fbcb63cbc3,9f9d9dfd5c4e6c2c,0c1c3d1535367727}
fotocasa:190342301	fotocasa	190342301	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking-terraza-trastero-ascensor-no-amueblado/190342301/d	https://static.fotocasa.es/images/ads/43a208be-ef08-4d72-9955-5f8917e38929?rule=web_412x257	Flat en Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	f	\N	Poniente-Norte - Miralbaida - Parque Azahara	\N	37.88524416333678	-4.816025726333712	Miralbaida	{Miralbaida}	coordenadas	169900	\N	95	3	\N	2	\N	\N	1	incluido	desconocido	{+garaje,+trastero,+terraza}	{}	183793	ITP 7,0 %	14250	activo	2026-12-03 12:20:29.755273+01	2026-12-03 18:45:38.503+01	\N	2026-12-03 18:45:38.503+01	0	\N	\N	\N	\N	Inmobiliaria Forte	{https://static.fotocasa.es/images/ads/43a208be-ef08-4d72-9955-5f8917e38929?rule=web_412x257,https://static.fotocasa.es/images/ads/93bc5d7c-4c56-441b-9794-47c125649869?rule=web_412x257,https://static.fotocasa.es/images/ads/7decba33-fb95-4505-a256-cfee5206297c?rule=web_412x257,https://static.fotocasa.es/images/ads/d40efcf3-4f85-4aa1-9288-6cbae01c6811?rule=web_412x257,https://static.fotocasa.es/images/ads/44a4644f-c0a5-4532-9b57-54621d8eea81?rule=web_412x257}	{583c3c7cdc8cd0e0,0b8b8b8bcbcbcbe3,583c3c7cdc8cd0e0,c9d1e8f3f397df7d,39391dcf1f3d2ded}
obranuevaencordoba:edificio-conecta/esc2-2-c	obranuevaencordoba	edificio-conecta/esc2-2-c	https://obranuevaencordoba.es/promocion/edificio-conecta/	https://obranuevaencordoba.es/wp-content/uploads/2026/09/Edificio-Conecta-01.jpg	Edificio Conecta · ESC2. 2º C	Obra nueva	piso	t	VPO	\N	\N	37.87914088381128	-4.819447661428849	Parque Azahara	{"Parque Azahara"}	coordenadas	171000	t	79.23	2	\N	2	2ª planta	\N	\N	incluido	nueva	{vpo,cooperativa,+terraza,+garaje,+piscina,+trastero}	{vpo,cooperativa}	192152	IVA 10 % + AJD	0	activo	2026-12-03 13:34:41.458106+01	2026-12-03 18:46:21.926+01	\N	2026-12-03 18:46:21.926+01	0	Edificio Conecta	ESC2. 2º C	https://obranuevaencordoba.es/wp-content/uploads/2026/09/Conecta_ESC02-2-C.jpghttps://obranuevaencordoba.es/wp-content/uploads/2026/09/Conecta_ESC02-2-C.jpg	957111190	\N	{https://obranuevaencordoba.es/wp-content/uploads/2026/09/Edificio-Conecta-01.jpg}	\N
obranuevaencordoba:edificio-conecta/esc1-2-c	obranuevaencordoba	edificio-conecta/esc1-2-c	https://obranuevaencordoba.es/promocion/edificio-conecta/	https://obranuevaencordoba.es/wp-content/uploads/2026/09/Edificio-Conecta-01.jpg	Edificio Conecta · ESC1. 2º C	Obra nueva	piso	t	VPO	\N	\N	37.87914088381128	-4.819447661428849	Parque Azahara	{"Parque Azahara"}	coordenadas	213900	t	104.9	3	\N	2	2ª planta	\N	\N	incluido	nueva	{vpo,cooperativa,+terraza,+garaje,+piscina,+trastero}	{vpo,cooperativa}	239857	IVA 10 % + AJD	0	activo	2026-12-03 13:34:41.458106+01	2026-12-03 18:46:21.92+01	\N	2026-12-03 18:46:21.92+01	0	Edificio Conecta	ESC1. 2º C	https://obranuevaencordoba.es/wp-content/uploads/2026/09/Conecta_ESC01-2-C.jpg	957111190	\N	{https://obranuevaencordoba.es/wp-content/uploads/2026/09/Edificio-Conecta-01.jpg}	\N
obranuevaencordoba:edificio-conecta/esc1-1-a	obranuevaencordoba	edificio-conecta/esc1-1-a	https://obranuevaencordoba.es/promocion/edificio-conecta/	https://obranuevaencordoba.es/wp-content/uploads/2026/09/Edificio-Conecta-01.jpg	Edificio Conecta · ESC1. 1º A	Obra nueva	piso	t	VPO	\N	\N	37.87914088381128	-4.819447661428849	Parque Azahara	{"Parque Azahara"}	coordenadas	212600	t	104.48	3	\N	2	1ª planta	\N	\N	incluido	nueva	{vpo,cooperativa,+terraza,+garaje,+piscina,+trastero}	{vpo,cooperativa}	238411	IVA 10 % + AJD	0	activo	2026-12-03 13:34:41.458106+01	2026-12-03 18:46:21.929+01	\N	2026-12-03 18:46:21.929+01	0	Edificio Conecta	ESC1. 1º A	https://obranuevaencordoba.es/wp-content/uploads/2026/09/Conecta_ESC01-1-A.jpg	957111190	\N	{https://obranuevaencordoba.es/wp-content/uploads/2026/09/Edificio-Conecta-01.jpg}	\N
fotocasa:190956687	fotocasa	190956687	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20788798/190956687	https://static.fotocasa.es/images/ads/95694be8-53fe-4e9e-884b-ad7d8d7da9ef?rule=web_412x257	Flat en Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	t	\N	Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	\N	37.8815353	-4.8145552	Parque Azahara	{"Parque Azahara"}	coordenadas	186000	\N	83	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	208832	IVA 10 % + AJD	0	activo	2026-12-03 12:20:29.755273+01	2026-12-03 18:45:38.5+01	\N	2026-12-03 18:45:38.5+01	0	RESIDENCIAL ALAMEDA DE AZAHARA	\N	\N	\N	Residencial Alameda De Azahara	{https://static.fotocasa.es/images/ads/95694be8-53fe-4e9e-884b-ad7d8d7da9ef?rule=web_412x257,https://static.fotocasa.es/images/ads/8e53b8b2-188b-47bc-b9f7-a272320b5866?rule=web_412x257,https://static.fotocasa.es/images/ads/5456a785-2ff6-4f47-b263-b823d496c845?rule=web_412x257,https://static.fotocasa.es/images/ads/37621bad-52e6-400b-a3b7-2285e2454f35?rule=web_412x257,https://static.fotocasa.es/images/ads/36edccfe-e502-46a6-a478-9b3a67940c2f?rule=web_412x257}	\N
obranuevaencordoba:edificio-conecta/esc2-3-b	obranuevaencordoba	edificio-conecta/esc2-3-b	https://obranuevaencordoba.es/promocion/edificio-conecta/	https://obranuevaencordoba.es/wp-content/uploads/2026/09/Edificio-Conecta-01.jpg	Edificio Conecta · ESC2. 3º B	Obra nueva	piso	t	VPO	\N	\N	37.87914088381128	-4.819447661428849	Parque Azahara	{"Parque Azahara"}	coordenadas	183600	t	84.55	2	\N	2	3ª planta	\N	\N	incluido	nueva	{vpo,cooperativa,+terraza,+garaje,+piscina,+trastero}	{vpo,cooperativa}	206163	IVA 10 % + AJD	0	activo	2026-12-03 13:34:41.458106+01	2026-12-03 18:46:21.923+01	\N	2026-12-03 18:46:21.923+01	0	Edificio Conecta	ESC2. 3º B	https://obranuevaencordoba.es/wp-content/uploads/2026/09/Conecta_ESC02-3-B.jpg	957111190	\N	{https://obranuevaencordoba.es/wp-content/uploads/2026/09/Edificio-Conecta-01.jpg}	\N
fotocasa:191559737	fotocasa	191559737	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20792789/191559737	https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257	Flat en El Higuerón	Flat	piso	t	\N	El Higuerón	\N	37.87956	-4.81995	Parque Azahara	{"Parque Azahara"}	coordenadas	197000	\N	90	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	221064	IVA 10 % + AJD	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.509+01	\N	2026-12-03 18:45:38.509+01	0	Insur Avora	\N	\N	\N	GRUPO INSUR	{https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257,https://static.fotocasa.es/images/ads/27ea59d2-6ecf-49ea-9e7b-0cfa461c4565?rule=web_412x257,https://static.fotocasa.es/images/ads/1e20db45-5a26-4ef0-9e81-a0ed8d699320?rule=web_412x257,https://static.fotocasa.es/images/ads/0374fdc2-13f1-4f77-9268-f5f44f2573ef?rule=web_412x257,https://static.fotocasa.es/images/ads/940d55f8-6d04-484a-88a3-9a53b71a76f4?rule=web_412x257}	\N
fotocasa:191156858	fotocasa	191156858	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-ascensor/191156858/d	https://static.fotocasa.es/images/ads/bf208034-1e1c-4914-9a25-e2d89192df7f?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.86087144341244	-4.7846411537647855	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	126000	\N	136	3	\N	2	\N	\N	1	incluido	desconocido	{+balcon,+garaje}	{}	132410	ITP 3,5 %	20400	activo	2026-12-03 12:20:29.755273+01	2026-12-03 18:45:38.511+01	\N	2026-12-03 18:45:38.511+01	0	\N	\N	\N	\N	Tecnocasa DESARROLLO SENECA	{https://static.fotocasa.es/images/ads/bf208034-1e1c-4914-9a25-e2d89192df7f?rule=web_412x257,https://static.fotocasa.es/images/ads/00d973bb-32d0-457e-bd6f-922d6c66f06d?rule=web_412x257,https://static.fotocasa.es/images/ads/538f34c4-8afe-4bee-966a-90b6197aeb4f?rule=web_412x257,https://static.fotocasa.es/images/ads/755d8529-e979-404e-9934-49876a653165?rule=web_412x257,https://static.fotocasa.es/images/ads/9cdb6cdc-7fbe-4994-9cf8-6f0ab7613e9d?rule=web_412x257}	{090101c1c3c3e3e3,8991a3a7a781c383,4f4f4f4f0f4f478f,6c6464e66c7470c4,c9dedededada9a8e}
obranuevaencordoba:insur-avora/p3-2d	obranuevaencordoba	insur-avora/p3-2d	https://obranuevaencordoba.es/promocion/insur-avora/	https://obranuevaencordoba.es/wp-content/uploads/2026/10/261123-Insur-Avora-destacada.jpg	Insur Avora · P3 2D	Obra nueva	piso	t	Libre	\N	\N	37.879390044125095	-4.820562457669757	Parque Azahara	{"Parque Azahara"}	coordenadas	202000	t	89.56	2	\N	2	\N	\N	\N	incluido	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	226624	IVA 10 % + AJD	0	activo	2026-12-03 13:34:41.458106+01	2026-12-03 18:46:21.931+01	\N	2026-12-03 18:46:21.931+01	0	Insur Avora	P3 2D	https://obranuevaencordoba.es/wp-content/uploads/2026/12/Insur-Avora-P3-2D.jpg	957796246	\N	{https://obranuevaencordoba.es/wp-content/uploads/2026/10/261123-Insur-Avora-destacada.jpg}	\N
obranuevaencordoba:insur-avora/p4-1f	obranuevaencordoba	insur-avora/p4-1f	https://obranuevaencordoba.es/promocion/insur-avora/	https://obranuevaencordoba.es/wp-content/uploads/2026/10/261123-Insur-Avora-destacada.jpg	Insur Avora · P4 1F	Obra nueva	piso	t	Libre	\N	\N	37.879390044125095	-4.820562457669757	Parque Azahara	{"Parque Azahara"}	coordenadas	199000	t	90.66	2	\N	2	\N	\N	\N	incluido	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	223288	IVA 10 % + AJD	0	activo	2026-12-03 13:34:41.458106+01	2026-12-03 18:46:21.934+01	\N	2026-12-03 18:46:21.934+01	0	Insur Avora	P4 1F	https://obranuevaencordoba.es/wp-content/uploads/2026/12/Insur-Avora-P4-1F.jpg	957796246	\N	{https://obranuevaencordoba.es/wp-content/uploads/2026/10/261123-Insur-Avora-destacada.jpg}	\N
obranuevaencordoba:insur-avora/p3-1c	obranuevaencordoba	insur-avora/p3-1c	https://obranuevaencordoba.es/promocion/insur-avora/	https://obranuevaencordoba.es/wp-content/uploads/2026/10/261123-Insur-Avora-destacada.jpg	Insur Avora · P3 1C	Obra nueva	piso	t	Libre	\N	\N	37.879390044125095	-4.820562457669757	Parque Azahara	{"Parque Azahara"}	coordenadas	197000	t	89.62	2	\N	2	\N	\N	\N	incluido	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	221064	IVA 10 % + AJD	0	activo	2026-12-03 13:34:41.458106+01	2026-12-03 18:46:21.936+01	\N	2026-12-03 18:46:21.936+01	0	Insur Avora	P3 1C	https://obranuevaencordoba.es/wp-content/uploads/2026/12/Insur-Avora-P3-1C.jpg	957796246	\N	{https://obranuevaencordoba.es/wp-content/uploads/2026/10/261123-Insur-Avora-destacada.jpg}	\N
obranuevaencordoba:insur-avora/p4-2f	obranuevaencordoba	insur-avora/p4-2f	https://obranuevaencordoba.es/promocion/insur-avora/	https://obranuevaencordoba.es/wp-content/uploads/2026/10/261123-Insur-Avora-destacada.jpg	Insur Avora · P4 2F	Obra nueva	piso	t	Libre	\N	\N	37.879390044125095	-4.820562457669757	Parque Azahara	{"Parque Azahara"}	coordenadas	200000	t	90.66	2	\N	2	\N	\N	\N	incluido	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	224400	IVA 10 % + AJD	0	activo	2026-12-03 13:34:41.458106+01	2026-12-03 18:46:21.939+01	\N	2026-12-03 18:46:21.939+01	0	Insur Avora	P4 2F	https://obranuevaencordoba.es/wp-content/uploads/2026/12/Insur-Avora-P4-2F.jpg	957796246	\N	{https://obranuevaencordoba.es/wp-content/uploads/2026/10/261123-Insur-Avora-destacada.jpg}	\N
fotocasa:191282779	fotocasa	191282779	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza-trastero/191282779/d	https://static.fotocasa.es/images/ads/2d0c3824-e4bc-4f27-a276-8a3f39794e53?rule=web_412x257	Flat en El Brillante -El Naranjo - El Tablero	Flat	piso	f	\N	El Brillante -El Naranjo - El Tablero	\N	37.910146372154465	-4.777578446893621	El Naranjo	{"El Naranjo"}	coordenadas	212000	\N	115	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje,+trastero}	{}	228840	ITP 7,0 %	9200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.506+01	\N	2026-12-03 18:45:38.506+01	0	\N	\N	\N	\N	INMOBILIARIA CALIFAL	{https://static.fotocasa.es/images/ads/2d0c3824-e4bc-4f27-a276-8a3f39794e53?rule=web_412x257,https://static.fotocasa.es/images/ads/f9327601-cdf2-4089-bc79-e66cabee7ba9?rule=web_412x257,https://static.fotocasa.es/images/ads/ddec4480-0426-4ff1-8500-fabc9fc10a2f?rule=web_412x257,https://static.fotocasa.es/images/ads/baf01a65-0b7e-43ca-aa30-82bd35a0a09a?rule=web_412x257,https://static.fotocasa.es/images/ads/63851bdf-bb13-4c38-ae0a-3f548c66e95d?rule=web_412x257}	{71816c6e646e7475,2c2628287c494f23,001c2f2307070600,1c1c845458581e9e,001515373939a104}
idealista:108551041	idealista	108551041	https://www.idealista.com/inmueble/108551041/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/62/b5/3a/1348213036.jpg	Chalet pareado en Calle 7, Las Quemadas - Las Quemadillas, Córdoba	Chalet pareado	casa	f	\N	Las Quemadas - Las Quemadillas	Calle 7	37.895323	-4.7034405	\N	{}	sin barrio	183000	\N	275	5	\N	4	\N	\N	\N	mencionado	desconocido	{+patio,+garaje,+piscina,+terraza,+balcon,+jardin,+trastero}	{}	197810	ITP 7,0 %	41250	activo	2026-12-03 12:51:03.223619+01	2026-12-03 18:41:54.013+01	\N	2026-12-03 18:41:54.013+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/62/b5/3a/1348213036.jpg}	{389c363e076767e7}
idealista:113009333	idealista	113009333	https://www.idealista.com/inmueble/113009333/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a2/ca/cd/1489762081.jpg	Chalet adosado en Campo de la Verdad, Córdoba	Chalet adosado	casa	f	\N	Campo de la Verdad	\N	\N	\N	Campo de la Verdad-Miraflores	{"Campo de la Verdad-Miraflores"}	zona del anuncio	139900	\N	100	3	\N	2	\N	\N	\N	mencionado	desconocido	{+patio,+azotea,+garaje,+trastero,+terraza}	{}	146797	ITP 3,5 %	15000	activo	2026-12-03 12:15:11.211586+01	2026-12-03 18:41:54.019+01	\N	2026-12-03 18:41:54.019+01	0	\N	\N	\N	\N	Interiorismo Stylo 10 S.L.U.	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a2/ca/cd/1489762081.jpg}	{1f1b9b9b9b9a9a9e}
fotocasa:191453131	fotocasa	191453131	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191453131/d	https://static.fotocasa.es/images/ads/7c306481-914c-4c0c-9d94-b06fafdd2d70?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.8608821	-4.7844774	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	155000	\N	85	3	\N	2	\N	\N	\N	mencionado	buena	{+garaje,+trastero,+balcon}	{}	167850	ITP 7,0 %	6800	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.517+01	\N	2026-12-03 18:45:38.517+01	0	\N	\N	\N	\N	Paco  Rguez 	{https://static.fotocasa.es/images/ads/7c306481-914c-4c0c-9d94-b06fafdd2d70?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/11/20/191453060/5062795027.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/11/20/191453060/5062795029.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/11/20/191453060/5062795054.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/11/20/191453060/5062795028.jpg?rule=web_412x257}	{5ad8da9c9c1a94da,4c4c08081e402007,d89c9c1cdc9cba39,83878383c74f0f07,ccfcecf2eaccccdc}
idealista:109381856	idealista	109381856	https://www.idealista.com/inmueble/109381856/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a9/39/56/1372955955.jpg	Casa o chalet en Campo de la Verdad, Córdoba	Casa o chalet	casa	f	\N	Campo de la Verdad	\N	\N	\N	Campo de la Verdad-Miraflores	{"Campo de la Verdad-Miraflores"}	zona del anuncio	140000	\N	196	3	\N	2	\N	\N	\N	mencionado	desconocido	{+azotea,+garaje}	{}	146900	ITP 3,5 %	29400	activo	2026-12-03 13:30:01.753486+01	2026-12-03 18:41:54.016+01	\N	2026-12-03 18:41:54.016+01	0	\N	\N	\N	\N	Inmobiliaria Forte	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a9/39/56/1372955955.jpg}	{03c646f68612a0c1}
fotocasa:191542612	fotocasa	191542612	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/191542612/d	https://static.fotocasa.es/images/ads/93d3a131-85fc-4d98-a405-d1437a32e97e?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.73248407758183	-4.634571206612487	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+azotea,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.514+01	\N	2026-12-03 18:45:38.514+01	0	\N	\N	\N	\N	Metro Cuadrado en Córdoba inmobiliaria	{https://static.fotocasa.es/images/ads/93d3a131-85fc-4d98-a405-d1437a32e97e?rule=web_412x257,https://static.fotocasa.es/images/ads/ba697d77-9296-42f0-9bbd-f49b1e35253c?rule=web_412x257,https://static.fotocasa.es/images/ads/1187635b-3f5d-4a02-9a23-0864dae4e9f5?rule=web_412x257,https://static.fotocasa.es/images/ads/c58d165f-00ca-4992-aa25-595687426a44?rule=web_412x257,https://static.fotocasa.es/images/ads/25ab1526-3228-4da5-a6c8-a00c49d58d8f?rule=web_412x257}	{59694968646f6f27,0983d23b50c88223,3e3c2e342e29393d,999a938bcb265e9b,7e7d8cecdcfbf9fe}
idealista:108842841	idealista	108842841	https://www.idealista.com/inmueble/108842841/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/e5/04/25/1356729435.jpg	Casa o chalet en El Higuerón, Córdoba	Casa o chalet	casa	f	\N	El Higuerón	\N	\N	\N	El Higuerón	{"El Higuerón"}	zona del anuncio	105000	\N	84	3	\N	1	\N	\N	\N	mencionado	desconocido	{+garaje,+terraza,+trastero}	{}	110675	ITP 3,5 %	12600	activo	2026-12-03 12:15:11.211586+01	2026-12-03 18:41:54.022+01	\N	2026-12-03 18:41:54.022+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/e5/04/25/1356729435.jpg}	{3051900c2c2e367f}
idealista:108028426	idealista	108028426	https://www.idealista.com/inmueble/108028426/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/30/12/cf/1331645376.jpg	Casa o chalet en Calle Valdeolleros, Valdeolleros - Zumbacón - Camping, Córdoba	Casa o chalet	casa	f	\N	Valdeolleros - Zumbacón - Camping	Calle Valdeolleros	37.8979325	-4.7752485	Valdeolleros	{Valdeolleros}	coordenadas de la ficha	165000	\N	135	2	\N	1	\N	\N	\N	mencionado	desconocido	{+garaje,+trastero}	{}	178550	ITP 7,0 %	20250	activo	2026-12-03 12:15:11.211586+01	2026-12-03 18:41:54.024+01	\N	2026-12-03 18:41:54.024+01	0	\N	\N	\N	\N	Inmobiliaria Séneca	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/30/12/cf/1331645376.jpg}	{0e8d9991898cc8c0}
idealista:112971840	idealista	112971840	https://www.idealista.com/inmueble/112971840/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a1/ed/a4/1496518112.jpg	Piso en Plaza del Conde de Gavia, 7, Casco Histórico - Corredera - Ribera, Córdoba	Piso	piso	f	\N	Casco Histórico - Corredera - Ribera	Plaza del Conde de Gavia, 7	37.883263	-4.7693125	Ribera	{Ribera}	coordenadas de la ficha	178900	\N	83	3	\N	1	\N	\N	\N	\N	desconocido	{+patio,+garaje,+trastero}	{}	193423	ITP 7,0 %	12450	activo	2026-12-03 12:15:11.211586+01	2026-12-03 15:47:21.172+01	\N	2026-12-03 15:47:21.172+01	0	\N	\N	\N	\N	INMOBILIARIA DOMUS	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a1/ed/a4/1496518112.jpg}	{4b446a4a7c723b31}
idealista:110677758	idealista	110677758	https://www.idealista.com/inmueble/110677758/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/76/e8/57/1412102097.jpg	Piso en La Viñuela, Córdoba	Piso	piso	f	\N	La Viñuela	\N	\N	\N	Viñuela-Rescatado	{Viñuela-Rescatado}	zona del anuncio	153500	\N	100	3	\N	1	1ª planta exterior sin ascensor	1	0	\N	reformado	{+reformado,+garaje,+trastero}	{}	166245	ITP 7,0 %	0	activo	2026-12-03 12:15:11.211586+01	2026-12-03 14:11:51.995+01	\N	2026-12-03 14:11:51.995+01	0	\N	\N	\N	\N	Casabank	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/76/e8/57/1412102097.jpg}	{7c7c1c6a2e3624ad}
idealista:112798316	idealista	112798316	https://www.idealista.com/inmueble/112798316/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/9c/6f/18/1482468390.jpg	Casa o chalet independiente en El Higuerón, Córdoba	Casa o chalet independiente	casa	f	\N	El Higuerón	\N	\N	\N	El Higuerón	{"El Higuerón"}	zona del anuncio	130000	\N	75	2	\N	2	\N	\N	\N	mencionado	desconocido	{+garaje,+piscina,+jardin,+trastero}	{}	136550	ITP 3,5 %	11250	activo	2026-12-03 13:58:35.177984+01	2026-12-03 18:41:54.03+01	\N	2026-12-03 18:41:54.03+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/9c/6f/18/1482468390.jpg}	{84940f8989a08990}
idealista:102342391	idealista	102342391	https://www.idealista.com/inmueble/102342391/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/c7/e6/8b/1152497850.jpg	Casa o chalet independiente en Cerro Muriano, Córdoba	Casa o chalet independiente	casa	f	\N	Cerro Muriano	\N	37.9973915	-4.7670705	\N	{}	sin barrio	199000	\N	110	2	\N	1	\N	\N	\N	\N	reformado	{+reformado,+garaje,+piscina}	{}	214930	ITP 7,0 %	0	activo	2026-12-03 12:51:03.223619+01	2026-12-03 15:47:21.181+01	\N	2026-12-03 15:47:21.181+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/c7/e6/8b/1152497850.jpg}	{f26669f1f17f7b3b}
idealista:112735209	idealista	112735209	https://www.idealista.com/inmueble/112735209/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/02/2e/87/1496564609.jpg	Piso en Calle Hermanos López Diéguez, Casco Histórico - Ollerías - Marrubial, Córdoba	Piso	piso	f	\N	Casco Histórico - Ollerías - Marrubial	Calle Hermanos López Diéguez	37.886521	-4.772356	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas de la ficha	180000	\N	127	3	\N	2	1ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+garaje,+trastero}	{}	194600	ITP 7,0 %	19050	activo	2026-12-03 12:51:03.223619+01	2026-12-03 18:41:54.036+01	\N	2026-12-03 18:41:54.036+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/02/2e/87/1496564609.jpg}	{6baaa36b694d6423}
idealista:112848010	idealista	112848010	https://www.idealista.com/inmueble/112848010/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/35/f2/7f/1484207852.jpg	Piso en Poeta Blanco Criado, 10, La Viñuela, Córdoba	Piso	piso	f	\N	La Viñuela	Poeta Blanco Criado, 10	\N	\N	Viñuela-Rescatado	{Viñuela-Rescatado}	zona del anuncio	200000	\N	75	2	\N	1	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero,+terraza}	{}	216000	ITP 7,0 %	11250	activo	2026-12-03 12:51:03.223619+01	2026-12-03 18:41:54.039+01	\N	2026-12-03 18:41:54.039+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/35/f2/7f/1484207852.jpg}	{979f9787abeb6991}
idealista:112596062	idealista	112596062	https://www.idealista.com/inmueble/112596062/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/f9/e0/a6/1480989970.jpg	Piso en Calle Pelagio, Fuensanta - Arcángel - Santuario, Córdoba	Piso	piso	f	\N	Fuensanta - Arcángel - Santuario	Calle Pelagio	37.881324	-4.766189	Arcángel	{Arcángel}	coordenadas de la ficha	163000	\N	78	3	\N	1	1ª planta exterior sin ascensor	1	0	mencionado	reformado	{+reformado,+garaje,+trastero,+balcon}	{}	176410	ITP 7,0 %	0	activo	2026-12-03 12:51:03.223619+01	2026-12-03 18:41:54.033+01	\N	2026-12-03 18:41:54.033+01	0	\N	\N	\N	\N	Inmobiliaria Séneca	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/f9/e0/a6/1480989970.jpg}	{0e0e0c5cde8e7e36}
fotocasa:190425885	fotocasa	190425885	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-terraza/190425885/d	https://static.fotocasa.es/images/ads/249c3cd7-6144-4cf9-844a-045bccb9bf66?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.89527087800837	-4.784585454873431	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	199000	\N	120	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	214930	ITP 7,0 %	9600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.522+01	\N	2026-12-03 18:45:38.522+01	0	\N	\N	\N	\N	INMOVIDA	{https://static.fotocasa.es/images/ads/249c3cd7-6144-4cf9-844a-045bccb9bf66?rule=web_412x257,https://static.fotocasa.es/images/ads/c658d0cd-2211-4fac-8f40-61609bc31683?rule=web_412x257,https://static.fotocasa.es/images/ads/3b182028-2643-469a-a09f-c3c2411fbb68?rule=web_412x257,https://static.fotocasa.es/images/ads/cd3d0eb3-9148-4eb6-a003-1ad2a1fb25ba?rule=web_412x257,https://static.fotocasa.es/images/ads/2cbd95e3-df7b-43ce-97f2-4c44c9e55337?rule=web_412x257}	{cc8c840607074d62,480888880c5c1e8d,4c485859584848d8,f8f8d8c8e8e8e859,3e9e86ce7478f8fe}
idealista:113212139	idealista	113212139	https://www.idealista.com/inmueble/113212139/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/fa/44/77/1496950770.jpg	Piso en Cercadilla - Medina Azahara, Córdoba	Piso	piso	f	\N	Cercadilla - Medina Azahara	\N	\N	\N	Cercadilla-Medina Azahara	{"Cercadilla-Medina Azahara"}	zona del anuncio	199000	\N	103	3	\N	2	\N	\N	\N	mencionado	desconocido	{+terraza,+garaje,+trastero}	{}	214930	ITP 7,0 %	15450	activo	2026-12-03 12:51:03.223619+01	2026-12-03 18:41:54.027+01	\N	2026-12-03 18:41:54.027+01	0	\N	\N	\N	\N	Sócialcasa Inmobiliaria	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/fa/44/77/1496950770.jpg}	{0f1f1b5f5f69e163}
fotocasa:191559868	fotocasa	191559868	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20792789/191559868	https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257	Flat en El Higuerón	Flat	piso	t	\N	El Higuerón	\N	37.87956	-4.81995	Parque Azahara	{"Parque Azahara"}	coordenadas	202000	\N	90	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	226624	IVA 10 % + AJD	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.528+01	\N	2026-12-03 18:45:38.528+01	0	Insur Avora	\N	\N	\N	GRUPO INSUR	{https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257,https://static.fotocasa.es/images/ads/27ea59d2-6ecf-49ea-9e7b-0cfa461c4565?rule=web_412x257,https://static.fotocasa.es/images/ads/1e20db45-5a26-4ef0-9e81-a0ed8d699320?rule=web_412x257,https://static.fotocasa.es/images/ads/0374fdc2-13f1-4f77-9268-f5f44f2573ef?rule=web_412x257,https://static.fotocasa.es/images/ads/940d55f8-6d04-484a-88a3-9a53b71a76f4?rule=web_412x257}	\N
fotocasa:191289995	fotocasa	191289995	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/191289995/d	https://static.fotocasa.es/images/ads/2b4f7a14-2333-4547-8a17-9a33da667119?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.89436837452912	-4.785864543406333	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	199000	\N	117	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	214930	ITP 7,0 %	9360	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.53+01	\N	2026-12-03 18:45:38.53+01	0	\N	\N	\N	\N	KAPITAL	{https://static.fotocasa.es/images/ads/2b4f7a14-2333-4547-8a17-9a33da667119?rule=web_412x257,https://static.fotocasa.es/images/ads/bb12003e-dc0e-462f-8bb4-91a7d79bbc28?rule=web_412x257,https://static.fotocasa.es/images/ads/602e8cc5-2e36-48ff-9bca-117913817561?rule=web_412x257,https://static.fotocasa.es/images/ads/28511069-a6b4-4445-81ea-0530e3da5913?rule=web_412x257,https://static.fotocasa.es/images/ads/0eda5ed3-945a-41d7-8ddb-bc7d146556fa?rule=web_412x257}	{0b34349e96b21211,1247646445262120,3233165747466526,d0e0e4e5e4c2c38b,3333b3f191910475}
obranuevaencordoba:residencial-alameda-de-azahara/esc1-primero-b	obranuevaencordoba	residencial-alameda-de-azahara/esc1-primero-b	https://obranuevaencordoba.es/promocion/residencial-alameda-de-azahara/	https://obranuevaencordoba.es/wp-content/uploads/2026/08/Alameda-de-Azahara-01.jpg	Residencial Alameda de Azahara · ESC1.PRIMERO B	Obra nueva	piso	t	Libre	\N	\N	37.88070520050766	-4.819720746905743	Parque Azahara	{"Parque Azahara"}	coordenadas	186000	t	82.87	2	\N	2	1ª planta	\N	\N	incluido	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	208832	IVA 10 % + AJD	0	activo	2026-12-03 13:34:41.458106+01	2026-12-03 18:46:21.941+01	\N	2026-12-03 18:46:21.941+01	0	Residencial Alameda de Azahara	ESC1.PRIMERO B	https://obranuevaencordoba.es/wp-content/uploads/2026/09/Alameda-de-Azahara-P1_1-B.jpg	957496868	\N	{https://obranuevaencordoba.es/wp-content/uploads/2026/08/Alameda-de-Azahara-01.jpg}	\N
idealista:111254445	idealista	111254445	https://www.idealista.com/inmueble/111254445/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/71/5c/65/1432066754.jpg	Casa o chalet independiente en Avenida las Quemadas, 10, Las Quemadas - Las Quemadillas, Córdoba	Casa o chalet independiente	casa	f	\N	Las Quemadas - Las Quemadillas	Avenida las Quemadas, 10	37.9001848	-4.7102354	\N	{}	sin barrio	205000	\N	115	3	\N	3	\N	\N	\N	mencionado	desconocido	{+garaje,+piscina,+jardin}	{}	221350	ITP 7,0 %	17250	activo	2026-12-03 13:58:35.177984+01	2026-12-03 18:41:54.042+01	\N	2026-12-03 18:41:54.042+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/71/5c/65/1432066754.jpg}	{3d9df8f879178383}
fotocasa:191549027	fotocasa	191549027	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/191549027/d	https://static.fotocasa.es/images/ads/014f81c4-244f-433c-819c-9e20462bd1ee?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.73442750323728	-4.632469815835023	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+azotea,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.525+01	\N	2026-12-03 18:45:38.525+01	0	\N	\N	\N	\N	TuCasaCórdoba	{https://static.fotocasa.es/images/ads/014f81c4-244f-433c-819c-9e20462bd1ee?rule=web_412x257,https://static.fotocasa.es/images/ads/be41fc07-4085-414a-aaa8-a4e6ca6621dc?rule=web_412x257,https://static.fotocasa.es/images/ads/d0e18e48-7d10-4c43-9f77-411986baa29b?rule=web_412x257,https://static.fotocasa.es/images/ads/c779ffab-02b0-491f-be48-818364183832?rule=web_412x257,https://static.fotocasa.es/images/ads/9658ec52-c1e2-49df-afd5-31cced7da2f3?rule=web_412x257}	{0983d23b50c88223,3e3c2e342e29393d,999a938bcb265e9b,7e7d8cecdcfbf9fe,c464652d355ce5e1}
fotocasa:191505496	fotocasa	191505496	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-trastero-ascensor/191505496/d	https://static.fotocasa.es/images/ads/01bd02e2-e49d-4270-8834-b8cba91e934f?rule=web_412x257	Flat en Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	f	\N	Poniente-Norte - Miralbaida - Parque Azahara	\N	37.8871005753169	-4.813634093283368	Huerta de Santa Isabel Oeste	{"Huerta de Santa Isabel Oeste"}	coordenadas	138500	\N	130	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+trastero}	{}	145348	ITP 3,5 %	10400	activo	2026-12-03 12:20:29.755273+01	2026-12-03 18:45:38.535+01	\N	2026-12-03 18:45:38.535+01	0	\N	\N	\N	\N	Vivir Córdoba	{https://static.fotocasa.es/images/ads/01bd02e2-e49d-4270-8834-b8cba91e934f?rule=web_412x257,https://static.fotocasa.es/images/ads/af8afa1c-e29f-4710-a2db-0f81ea00f59d?rule=web_412x257,https://static.fotocasa.es/images/ads/372e739b-2364-44e4-80e2-5059744e510a?rule=web_412x257,https://static.fotocasa.es/images/ads/40d453d6-04cf-4c52-b15a-86a3c25142cd?rule=web_412x257,https://static.fotocasa.es/images/ads/8ab24ed3-9c4a-44c3-bc74-ad8f3138cf87?rule=web_412x257}	{f8fb0d8404b4065c,7c3c3c38181c1c24,c1c1c1c3e3d163c6,d951cfdba7a6a6a7,2507878787870717}
fotocasa:190991811	fotocasa	190991811	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/190991811/d	https://static.fotocasa.es/images/ads/534075fb-ba81-44da-addf-5d4f23422c92?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.73432954622751	-4.631588357765477	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+azotea,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.538+01	\N	2026-12-03 18:45:38.538+01	0	\N	\N	\N	\N	INMOCODIX SOLUCIONES INMOBILIARIAS 	{https://static.fotocasa.es/images/ads/534075fb-ba81-44da-addf-5d4f23422c92?rule=web_412x257,https://static.fotocasa.es/images/ads/90533d97-223a-4f69-b3e3-4ab9e1b4f01a?rule=web_412x257,https://static.fotocasa.es/images/ads/7b489ab2-20f1-417a-90e8-bfda29a335e3?rule=web_412x257,https://static.fotocasa.es/images/ads/a059fee5-181b-422f-83ce-8ca4c8aa909a?rule=web_412x257,https://static.fotocasa.es/images/ads/dfec2fbe-3afd-472a-97d8-1a24d07a8d9f?rule=web_412x257}	{0983d23b50c88223,3e3c2e342e29393d,999a938bcb265e9b,7e7d8cecdcfbf9fe,c464652d355ce5e1}
fotocasa:191546731	fotocasa	191546731	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/191546731/d	https://static.fotocasa.es/images/ads/2e8ce284-32ee-4bbc-bd88-66fe3e5a3f72?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.735053072775166	-4.633017252505818	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+azotea,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.541+01	\N	2026-12-03 18:45:38.541+01	0	\N	\N	\N	\N	INMOBILIARIA ARANDA	{https://static.fotocasa.es/images/ads/2e8ce284-32ee-4bbc-bd88-66fe3e5a3f72?rule=web_412x257,https://static.fotocasa.es/images/ads/b18f2801-d19d-4f9f-8252-59e8e74b1396?rule=web_412x257,https://static.fotocasa.es/images/ads/931adf03-9ae6-4b30-99ba-8a5a46e28e0b?rule=web_412x257,https://static.fotocasa.es/images/ads/5bf9ad9f-35d2-471a-8026-0da2852337d9?rule=web_412x257,https://static.fotocasa.es/images/ads/adf8ec4f-136d-4e09-94ae-557548585ef4?rule=web_412x257}	{0983d23b50c88223,3e3c2e342e29393d,999a938bcb265e9b,7e7d8cecdcfbf9fe,c464652d355ce5e1}
fotocasa:190342300	fotocasa	190342300	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-terraza-trastero-ascensor-amueblado/190342300/d	https://static.fotocasa.es/images/ads/874d58da-5b60-4ba4-a8e5-64747c22e2ea?rule=web_412x257	Flat en Viñuela - Rescatado	Flat	piso	f	\N	Viñuela - Rescatado	\N	37.89036458542547	-4.762597823828368	Viñuela-Rescatado	{Viñuela-Rescatado}	coordenadas	208000	\N	92	3	\N	2	\N	\N	1	mencionado	desconocido	{+terraza,+azotea,+garaje,+trastero}	{}	224560	ITP 7,0 %	13800	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.544+01	\N	2026-12-03 18:45:38.544+01	0	\N	\N	\N	\N	Inmobiliaria Forte	{https://static.fotocasa.es/images/ads/874d58da-5b60-4ba4-a8e5-64747c22e2ea?rule=web_412x257,https://static.fotocasa.es/images/ads/259d4317-cde8-496e-ba6b-8a9292b2492f?rule=web_412x257,https://static.fotocasa.es/images/ads/47803ab6-ddfc-4f6e-8e9b-355175fa57b3?rule=web_412x257,https://static.fotocasa.es/images/ads/8a45c318-9e53-41b5-b3e4-ad0d62f2b39b?rule=web_412x257,https://static.fotocasa.es/images/ads/e826105f-28b7-4bfa-a8e7-48b7cadaeba6?rule=web_412x257}	{0767272129e2d9d9,191b210d519da9e5,7f9f1d193db7dfbd,b737971717c7d7c7,464666627afaf2f0}
fotocasa:191302043	fotocasa	191302043	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191302043/d	https://static.fotocasa.es/images/ads/a204fc2d-4e94-4639-bbdc-f21e3c250fcd?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88649499342079	-4.773472705202523	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+azotea,+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.532+01	\N	2026-12-03 18:45:38.532+01	0	\N	\N	\N	\N	HABITACOR SERVICIOS INMOBILIARIOS	{https://static.fotocasa.es/images/ads/a204fc2d-4e94-4639-bbdc-f21e3c250fcd?rule=web_412x257,https://static.fotocasa.es/images/ads/d733c106-10f7-48e8-a03e-2e2b5ad66ad0?rule=web_412x257,https://static.fotocasa.es/images/ads/13827998-6ddc-42a7-aad1-b3a584f2e4ff?rule=web_412x257,https://static.fotocasa.es/images/ads/d1f6f5f7-f4fb-48a3-91e0-34d8c2b7ca07?rule=web_412x257,https://static.fotocasa.es/images/ads/a46df1a5-42bc-49b3-a5b4-9469c24cd8cd?rule=web_412x257}	{0e17133333c38307,cc4c4c4cc203313f,2f0b131373930307,17172733e307070f,2119313961414489}
fotocasa:191222056	fotocasa	191222056	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin/191222056/d	https://static.fotocasa.es/images/ads/78c590d6-93b4-4f87-8cf7-61d25ed4c6e2?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.85808659536601	-4.879456005305553	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	190000	\N	185	3	\N	3	\N	\N	\N	incluido	buena	{+garaje,+trastero,+jardin}	{}	205300	ITP 7,0 %	14800	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.549+01	\N	2026-12-03 18:45:38.549+01	0	\N	\N	\N	\N	PARCESUR	{https://static.fotocasa.es/images/ads/78c590d6-93b4-4f87-8cf7-61d25ed4c6e2?rule=web_412x257,https://static.fotocasa.es/images/ads/42b2b902-703f-4d44-90d2-f144fd08c42b?rule=web_412x257,https://static.fotocasa.es/images/ads/3db7bff3-ecdb-4274-9237-83b503638857?rule=web_412x257,https://static.fotocasa.es/images/ads/5acff6d9-ef5e-494a-9974-ae5e98ffb80b?rule=web_412x257,https://static.fotocasa.es/images/ads/a8bfa252-4375-4423-8cde-26156bffe8ea?rule=web_412x257}	{0e0e46279c19160f,734749cd4f36f3f9,f1e5adada9818183,ece44c4d090101c4,63d0c8ddd6a633fc}
fotocasa:190238007	fotocasa	190238007	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-terraza-no-amueblado/190238007/d	https://static.fotocasa.es/images/ads/ce3dce88-81ac-4e7e-bdeb-0cdb4f94f9a3?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.89377978622052	-4.7852581053913115	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	195000	\N	110	4	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+patio,+terraza,+garaje,+trastero}	{}	210650	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.552+01	\N	2026-12-03 18:45:38.552+01	0	\N	\N	\N	\N	Inmobiliaria Seneca	{https://static.fotocasa.es/images/ads/ce3dce88-81ac-4e7e-bdeb-0cdb4f94f9a3?rule=web_412x257,https://static.fotocasa.es/images/ads/993c9930-4925-4013-acad-35ad4b798c55?rule=web_412x257,https://static.fotocasa.es/images/ads/069fe8d5-e8b7-44a3-8724-e9b68b2db2cc?rule=web_412x257,https://static.fotocasa.es/images/ads/c0758245-7589-45f0-9987-db5c2a15c538?rule=web_412x257,https://static.fotocasa.es/images/ads/6a2144a3-6f41-4189-8b1d-ee6cf6af88f8?rule=web_412x257}	{d4c8dc8ccd8b87ce,077763636363e707,87cca9a9a9a9acaf,0f0707165c9c0f4f,0f171f1f0303c787}
fotocasa:189517740	fotocasa	189517740	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza-trastero-ascensor-amueblado/189517740/d	https://static.fotocasa.es/images/ads/af86e0a1-cdd8-40db-a525-a21285fba2fd?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88914994609833	-4.764635643228154	Cerro de la Golondrina	{"Cerro de la Golondrina"}	coordenadas	211500	\N	100	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+trastero,+balcon,+garaje}	{}	228305	ITP 7,0 %	8000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.554+01	\N	2026-12-03 18:45:38.554+01	0	\N	\N	\N	\N	Corduba Inmobiliaria	{https://static.fotocasa.es/images/ads/af86e0a1-cdd8-40db-a525-a21285fba2fd?rule=web_412x257,https://static.fotocasa.es/images/ads/d474c89d-72dd-4926-ba62-139e41d0fcfe?rule=web_412x257,https://static.fotocasa.es/images/ads/feaa3a37-3c2c-49c5-913f-87d92e0c4403?rule=web_412x257,https://static.fotocasa.es/images/ads/0d0a5eaf-ed74-4465-bc9d-27cfaba6d392?rule=web_412x257,https://static.fotocasa.es/images/ads/b058f221-f3a7-4cae-a8ab-69d37612d9ec?rule=web_412x257}	{4646468a8e1b141c,9f1414181c381c1c,94959413959797d1,757575656565f9d9,c9c9899b89cdc9c8}
fotocasa:186451633	fotocasa	186451633	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-jardin-terraza-piscina-amueblado/186451633/d	https://static.fotocasa.es/images/ads/7796db95-5be9-4f32-a4a7-84bd3888f768?rule=web_412x257	House_Chalet en Las Jaras	House_Chalet	casa	f	\N	Las Jaras	\N	37.926728400568166	-4.86316043308301	\N	{}	coordenadas fuera de barrio	202000	\N	170	6	\N	2	\N	\N	\N	incluido	buena	{+garaje,+jardin,+piscina,+trastero,+terraza}	{}	218140	ITP 7,0 %	13600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.557+01	\N	2026-12-03 18:45:38.557+01	0	\N	\N	\N	\N	INMOBILIARIA CONCEPCIÓN	{https://static.fotocasa.es/images/ads/7796db95-5be9-4f32-a4a7-84bd3888f768?rule=web_412x257,https://static.fotocasa.es/images/ads/dd332368-f302-47c1-8150-ccb36aaba23f?rule=web_412x257,https://static.fotocasa.es/images/ads/6b0f9a58-d74b-4c39-8517-4500d6eea448?rule=web_412x257,https://static.fotocasa.es/images/ads/7a344d87-5725-4b48-968a-f7e7c4cd79fb?rule=web_412x257,https://static.fotocasa.es/images/ads/3e0d2eb1-e04c-4b40-8431-374305fb0c30?rule=web_412x257}	{98c9cd87d96d311b,602d28130b828243,5bc766deb5688b16,6053469ff1f67a62,b7bf4bca5aceccc9}
fotocasa:186367074	fotocasa	186367074	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking-jardin-terraza-trastero/186367074/d	https://static.fotocasa.es/images/ads/1c6f939d-6cde-4e28-a59d-cfdb52836575?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.84070634460431	-4.893172500308598	Villarubia	{Villarubia}	coordenadas (pedanía)	189999	\N	150	4	\N	2	\N	\N	\N	incluido	buena	{+jardin,+terraza,+garaje,+trastero}	{}	205299	ITP 7,0 %	12000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.546+01	\N	2026-12-03 18:45:38.546+01	0	\N	\N	\N	\N	ARABELIA	{https://static.fotocasa.es/images/ads/1c6f939d-6cde-4e28-a59d-cfdb52836575?rule=web_412x257,https://static.fotocasa.es/images/ads/871c9276-fdb6-48e0-8eb1-01dd62acf7f1?rule=web_412x257,https://static.fotocasa.es/images/ads/408b26e7-e346-4375-9acf-ba35ee718b2b?rule=web_412x257,https://static.fotocasa.es/images/ads/63bffc49-218e-4f57-964d-883f06c98254?rule=web_412x257,https://static.fotocasa.es/images/ads/54a66005-8bfb-41b7-9a51-51f575bd4700?rule=web_412x257}	{99cae76f72d95b07,5c2c686c6cdc8e0d,636565e5e1c0c660,8633b7a7b3b4b7f5,d59404c591101c99}
fotocasa:189693536	fotocasa	189693536	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-terraza-ascensor/189693536/d	https://static.fotocasa.es/images/ads/f15b0e33-68ab-4818-9163-5ea1d611dc64?rule=web_412x257	Flat en Fátima - Levante	Flat	piso	f	\N	Fátima - Levante	\N	37.89501183450675	-4.753126128672359	Levante	{Levante}	coordenadas	205000	\N	96	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+trastero}	{}	221350	ITP 7,0 %	7680	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.562+01	\N	2026-12-03 18:45:38.562+01	0	\N	\N	\N	\N	INMOBILIARIA NOGUER	{https://static.fotocasa.es/images/ads/f15b0e33-68ab-4818-9163-5ea1d611dc64?rule=web_412x257,https://static.fotocasa.es/images/ads/780bcd74-f5b7-40e5-91c1-62ebf13c8883?rule=web_412x257,https://static.fotocasa.es/images/ads/b340906a-0763-4d2c-b0ad-cabc751a44df?rule=web_412x257,https://static.fotocasa.es/images/ads/5f315b17-904a-4bee-b79e-5e9a4ac2fd67?rule=web_412x257,https://static.fotocasa.es/images/ads/f84d5d84-5621-4822-b81f-63e56af774c3?rule=web_412x257}	{79191d1c1c163a77,c567a7b7b7a7a747,7d3e5f1b3b736f58,8f8118389911171d,8f890a289911171d}
fotocasa:190926258	fotocasa	190926258	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-trastero-patio/190926258/d	https://static.fotocasa.es/images/ads/b1ccd0d3-8ef0-4b3b-ad41-61a17ed27dfd?rule=web_412x257	House_Chalet en Campo de la Verdad - Miraflores	House_Chalet	casa	f	\N	Campo de la Verdad - Miraflores	\N	37.86609818214787	-4.772590876999015	Fray Albino	{"Fray Albino"}	coordenadas	140000	\N	196	3	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+patio,+azotea,+garaje,+trastero}	{}	146900	ITP 3,5 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.565+01	\N	2026-12-03 18:45:38.565+01	0	\N	\N	\N	\N	INMOBILIARIA ALBASUR	{https://static.fotocasa.es/images/ads/b1ccd0d3-8ef0-4b3b-ad41-61a17ed27dfd?rule=web_412x257,https://static.fotocasa.es/images/ads/435111be-33fc-4d07-a9e6-f5c7adabe6e6?rule=web_412x257,https://static.fotocasa.es/images/ads/a6ce7b54-53b9-4f99-8b98-f77a29e38b3b?rule=web_412x257,https://static.fotocasa.es/images/ads/ed02f873-15e6-4e61-bb46-e42df2147074?rule=web_412x257,https://static.fotocasa.es/images/ads/de05545c-5f4d-4be0-9c68-5b35a49f8e1f?rule=web_412x257}	{11414365e1ac4cc7,3f3e145515353034,7f79594b5fd3e3e7,c7c1c3c1d3c3dbdf,3c75f5777b7d3c7f}
fotocasa:187117833	fotocasa	187117833	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking/187117833/d	https://static.fotocasa.es/images/ads/d570df01-dcc2-4259-8fd8-886b6f2bfd5a?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.841647643870814	-4.883642951928229	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	183600	\N	140	5	\N	3	\N	\N	\N	incluido	buena	{+jardin,+piscina,+garaje}	{}	198452	ITP 7,0 %	11200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.568+01	\N	2026-12-03 18:45:38.568+01	0	\N	\N	\N	\N	Corduba Inmobiliaria	{https://static.fotocasa.es/images/ads/d570df01-dcc2-4259-8fd8-886b6f2bfd5a?rule=web_412x257,https://static.fotocasa.es/images/ads/daea7a5a-81ae-41fa-976d-077ed21a9e50?rule=web_412x257,https://static.fotocasa.es/images/ads/c6165026-52ec-48e3-b71b-2f22e19c8513?rule=web_412x257,https://static.fotocasa.es/images/ads/fc5b3aaa-7377-4499-a46a-3222e37ec693?rule=web_412x257,https://static.fotocasa.es/images/ads/15deea03-fbb1-4f36-bf2b-cae00c0554d4?rule=web_412x257}	{999940c8c2ec38b8,0206161686666660,06b3526363636284,e48485c4a4840404,1b1c3639111b1809}
fotocasa:191302266	fotocasa	191302266	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza/191302266/d	https://static.fotocasa.es/images/ads/554eda50-5c7e-4555-aeb6-c1186383eabc?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.73441900096044	-4.632985399623626	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+azotea,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.559+01	\N	2026-12-03 18:45:38.559+01	0	\N	\N	\N	\N	INMOLIKE	{https://static.fotocasa.es/images/ads/554eda50-5c7e-4555-aeb6-c1186383eabc?rule=web_412x257,https://static.fotocasa.es/images/ads/a650c643-caed-4754-814a-4d38c7b27139?rule=web_412x257,https://static.fotocasa.es/images/ads/51460f6b-6418-4a6d-80f8-b9e155eff4da?rule=web_412x257,https://static.fotocasa.es/images/ads/ada7bae6-1497-45ca-863f-4ffbb637a4e7?rule=web_412x257,https://static.fotocasa.es/images/ads/8b0fed37-90b4-4b4e-aa33-7aa9dba6aa47?rule=web_412x257}	{0983d23b50c88223,3e3c2e342e29393d,999a938bcb265e9b,7e7d8cecdcfbf9fe,c464652d355ce5e1}
fotocasa:184922585	fotocasa	184922585	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-trastero/184922585/d	https://static.fotocasa.es/images/ads/c8771850-6c75-48e7-9a8d-7b269bfcb47b?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.8521177294351	-4.834744209932458	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	119000	\N	145	3	\N	\N	\N	\N	\N	incluido	reformar	{+reformar,+patio,+garaje,+trastero}	{}	125165	ITP 3,5 %	94250	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:42.923+01	\N	2026-12-03 18:45:42.923+01	0	\N	\N	\N	\N	VIVANTIAL	{https://static.fotocasa.es/images/ads/c8771850-6c75-48e7-9a8d-7b269bfcb47b?rule=web_412x257,https://static.fotocasa.es/images/ads/8fd6a7d8-803c-4dda-a527-5e5da9a1b2f2?rule=web_412x257,https://static.fotocasa.es/images/ads/1ec0185f-b516-41c4-94bc-eb701f4c5448?rule=web_412x257,https://static.fotocasa.es/images/ads/50feb332-bcfe-4181-9008-5c96b58a7ed1?rule=web_412x257,https://static.fotocasa.es/images/ads/d73dfd44-3aec-433a-907f-7275db670323?rule=web_412x257}	{3ffcfcfcfeae1f3e,fafcecf616fcfc1d,0fe3b3a36303c707,031b1b1b1b874707,9fffbfcfcf6f0f1f}
fotocasa:189459970	fotocasa	189459970	https://www.fotocasa.es/es/comprar/vivienda/cordoba/parking-terraza-no-amueblado/189459970/d	https://static.fotocasa.es/images/ads/c2d1d645-68b2-47e0-8541-eeb465bd9d46?rule=web_412x257	Flat en Sagunto - Edisol	Flat	piso	f	\N	Sagunto - Edisol	\N	37.89150793325161	-4.756762544044516	Viñuela-Rescatado	{Viñuela-Rescatado}	coordenadas	170000	\N	125	4	\N	2	\N	\N	\N	incluido	desconocido	{+terraza,+garaje}	{}	183900	ITP 7,0 %	18750	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.573+01	\N	2026-12-03 18:45:38.573+01	0	\N	\N	\N	\N	Casabel inmobiliaria	{https://static.fotocasa.es/images/ads/c2d1d645-68b2-47e0-8541-eeb465bd9d46?rule=web_412x257,https://static.fotocasa.es/images/ads/2d9ffe15-75ae-4c59-827e-2b1ac3e20dba?rule=web_412x257,https://static.fotocasa.es/images/ads/d1a324cd-e7db-472c-952c-9e364f036859?rule=web_412x257,https://static.fotocasa.es/images/ads/547731a5-b74a-4851-b624-60182c280bd7?rule=web_412x257,https://static.fotocasa.es/images/ads/11452385-f242-443e-b1ae-d514d346bd2a?rule=web_412x257}	{5c692949e9cc0c1e,9ddbd9dbf1dd9e9f,dfc3098989090d04,30103818153bb8fa,3e7e7e6e7efefefe}
fotocasa:191051536	fotocasa	191051536	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-amueblado/191051536/d	https://static.fotocasa.es/images/ads/0801712c-49ce-4f6c-aa00-09f3018f0613?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88655775995822	-4.773321618119784	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	incluido	buena	{+azotea,+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.576+01	\N	2026-12-03 18:45:38.576+01	0	\N	\N	\N	\N	Encassa	{https://static.fotocasa.es/images/ads/0801712c-49ce-4f6c-aa00-09f3018f0613?rule=web_412x257,https://static.fotocasa.es/images/ads/df90b03c-1b84-4c4d-9fc1-2a84a754aef1?rule=web_412x257,https://static.fotocasa.es/images/ads/ab2db549-d206-4ffb-b77f-75cceb917ed2?rule=web_412x257,https://static.fotocasa.es/images/ads/bfa11fcf-e2d9-41e4-a2b8-dc33eb1c45d1?rule=web_412x257,https://static.fotocasa.es/images/ads/1696d893-2db9-4696-8074-919e963a5076?rule=web_412x257}	{0e17133333c38307,cc4c4c4cc203313f,3373c7673c3c6484,8f4d07cc46060501,0c68c48808000007}
fotocasa:191514713	fotocasa	191514713	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191514713/d	https://static.fotocasa.es/images/ads/adf67142-8466-4e3d-93c3-c6e63aaec236?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88639131309636	-4.7732229964724215	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+azotea,+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.579+01	\N	2026-12-03 18:45:38.579+01	0	\N	\N	\N	\N	KAPITAL	{https://static.fotocasa.es/images/ads/adf67142-8466-4e3d-93c3-c6e63aaec236?rule=web_412x257,https://static.fotocasa.es/images/ads/d3299953-594d-4345-b6a7-955e41659716?rule=web_412x257,https://static.fotocasa.es/images/ads/bd674b11-964a-446f-921a-b78c377531ef?rule=web_412x257,https://static.fotocasa.es/images/ads/1fc7a725-588f-4a24-ad87-1191ea806ad8?rule=web_412x257,https://static.fotocasa.es/images/ads/7d6b283e-3506-4711-b903-80098181fa4c?rule=web_412x257}	{0e17133333c38307,cc4c4c4cc203313f,3373c7673c3c6484,8f4d07cc46060501,0c68c48808000007}
fotocasa:191546068	fotocasa	191546068	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191546068/d	https://static.fotocasa.es/images/ads/9d430253-0000-4bcb-8efb-c5162bd3d5f5?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88652327768098	-4.773148589386855	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+azotea,+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.585+01	\N	2026-12-03 18:45:38.585+01	0	\N	\N	\N	\N	EMFISA	{https://static.fotocasa.es/images/ads/9d430253-0000-4bcb-8efb-c5162bd3d5f5?rule=web_412x257,https://static.fotocasa.es/images/ads/c3055c48-eb13-468c-b3f9-a1abbbbd4d19?rule=web_412x257,https://static.fotocasa.es/images/ads/266a11d7-9568-4514-be30-8e505877a27d?rule=web_412x257,https://static.fotocasa.es/images/ads/23ed8320-e9be-4462-9088-7d92cb00c672?rule=web_412x257,https://static.fotocasa.es/images/ads/6bf6bcf0-5d2d-4c8a-a8b6-b00c9b2bf592?rule=web_412x257}	{7e1c1c1c1f3f0f3f,0e17133333c38307,cc4c4c4cc203313f,3373c7673c3c6484,8f4d07cc46060501}
fotocasa:183704548	fotocasa	183704548	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-jardin-terraza-trastero-ascensor/183704548/d	https://static.fotocasa.es/images/ads/0e5a6be4-3fd6-427a-884f-d002a98af800?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.86141933398371	-4.784823213612635	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	158600	\N	85	3	\N	2	\N	\N	1	incluido	reformado	{+reformado,+terraza,+garaje,+trastero,+jardin}	{}	171702	ITP 7,0 %	0	activo	2026-12-03 12:20:29.755273+01	2026-12-03 18:45:38.588+01	\N	2026-12-03 18:45:38.588+01	0	\N	\N	\N	\N	INMOVIDA	{https://static.fotocasa.es/images/ads/0e5a6be4-3fd6-427a-884f-d002a98af800?rule=web_412x257,https://static.fotocasa.es/images/ads/6e5bc1e9-c16a-45ef-bcba-1fa3b75ba660?rule=web_412x257,https://static.fotocasa.es/images/ads/1639e7ac-4ecc-4c9d-9512-16fb48c71395?rule=web_412x257,https://static.fotocasa.es/images/ads/b692a864-8a0a-43ab-aeb9-74c1c27cea10?rule=web_412x257,https://static.fotocasa.es/images/ads/eca663b5-7942-4c34-be4c-783f24d7b087?rule=web_412x257}	{1929290949494949,c766666666269eaf,4f4f0ec7838ba787,46401056100a1e16,6a7c3ebf3f3e3e3d}
fotocasa:191533468	fotocasa	191533468	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/191533468/d	https://static.fotocasa.es/images/ads/48b6a64c-134c-4c3e-ad51-ace74c04152c?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.73287566621078	-4.63452916431009	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+azotea,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.591+01	\N	2026-12-03 18:45:38.591+01	0	\N	\N	\N	\N	NAVISUR	{https://static.fotocasa.es/images/ads/48b6a64c-134c-4c3e-ad51-ace74c04152c?rule=web_412x257,https://static.fotocasa.es/images/ads/73c3eae0-3c8b-4dec-8f26-03b094226271?rule=web_412x257,https://static.fotocasa.es/images/ads/e701a58d-ed83-47ed-95e6-99a54fe726aa?rule=web_412x257,https://static.fotocasa.es/images/ads/18e9e7b6-76e8-42ad-9df3-b1416c5a3916?rule=web_412x257,https://static.fotocasa.es/images/ads/2aa15530-825e-4c4b-874b-0476140c8568?rule=web_412x257}	{3f1fdb9d9fdcdcde,0983d23b50c88223,3e3c2e342e29393d,999a938bcb265e9b,7e7d8cecdcfbf9fe}
fotocasa:189114774	fotocasa	189114774	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza-trastero-ascensor-amueblado/189114774/d	https://static.fotocasa.es/images/ads/c26cdc1a-0766-44fe-a157-1a6e0a847a58?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.89342960885103	-4.784923309668981	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	205000	\N	85	2	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+trastero}	{}	221350	ITP 7,0 %	6800	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.593+01	\N	2026-12-03 18:45:38.593+01	0	\N	\N	\N	\N	Inmoverse	{https://static.fotocasa.es/images/ads/c26cdc1a-0766-44fe-a157-1a6e0a847a58?rule=web_412x257,https://static.fotocasa.es/images/ads/19df4c11-512b-4bad-980f-7c42c6739cb8?rule=web_412x257,https://static.fotocasa.es/images/ads/dd138e98-4c77-4523-bbaa-594b7e379bf7?rule=web_412x257,https://static.fotocasa.es/images/ads/7662aa7c-fe1b-4662-9e6c-16b9b28c747f?rule=web_412x257,https://static.fotocasa.es/images/ads/75ebef71-0112-42bc-a920-f52840dcb0e6?rule=web_412x257}	{8109c1040c0c8414,0727373f3e3e3e8e,2121315111513c39,f3f3e3e36363636f,3737c3cf4f4f1707}
fotocasa:190912322	fotocasa	190912322	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza-trastero-patio-amueblado-television-internet/190912322/d	https://static.fotocasa.es/images/anuncio/2026/09/23/190912284/5014668681.jpg?rule=web_412x257	Flat en Santa Cruz	Flat	piso	f	\N	Santa Cruz	\N	37.7344419	-4.6326792	\N	{}	coordenadas fuera de barrio	150000	\N	190	4	\N	2	\N	\N	\N	incluido	buena	{+patio,+garaje,+terraza,+balcon,+trastero}	{}	157250	ITP 3,5 %	15200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.582+01	\N	2026-12-03 18:45:38.582+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/anuncio/2026/09/23/190912284/5014668681.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/09/23/190912284/5014668680.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/09/22/190912284/5014668679.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/09/23/190912284/5014668685.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/09/22/190912284/5014668686.jpg?rule=web_412x257}	{0e0b8b8a888b0a83,8929292909494938,b8dc66e5656680f1,2b2babab2f270f0f,9bcbc7d0d6cb87ce}
fotocasa:189029392	fotocasa	189029392	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-trastero-patio/189029392/d	https://static.fotocasa.es/images/ads/6c9453ea-c289-444d-9715-c545d235efbb?rule=web_412x257	House_Chalet en Villarrubia	House_Chalet	casa	f	\N	Villarrubia	\N	37.840001485041604	-4.936153985406795	Villarubia	{Villarubia}	coordenadas (pedanía)	160000	\N	165	5	\N	2	\N	\N	\N	incluido	buena	{+patio,+jardin,+trastero,+garaje}	{}	173200	ITP 7,0 %	13200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.599+01	\N	2026-12-03 18:45:38.599+01	0	\N	\N	\N	\N	TuCasaCórdoba	{https://static.fotocasa.es/images/ads/6c9453ea-c289-444d-9715-c545d235efbb?rule=web_412x257,https://static.fotocasa.es/images/ads/c3c4e4e4-857e-4503-8166-09dc3402606e?rule=web_412x257,https://static.fotocasa.es/images/ads/9045db7d-22e0-4bd0-a4c5-fee2f041418f?rule=web_412x257,https://static.fotocasa.es/images/ads/2d3215c2-31c2-4975-9a73-87093aa0a1b2?rule=web_412x257,https://static.fotocasa.es/images/ads/3b2cdd4a-3bb3-46d5-a2a8-dc36ca09ac41?rule=web_412x257}	{feffffff6a9b8809,5edefeeede3f3f3f,2a2b2d343dbbb7e3,39199999854ecee4,3a2e2e6a9c0e9e0f}
fotocasa:191254257	fotocasa	191254257	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-trastero-piscina/191254257/d	https://static.fotocasa.es/images/ads/3bf12ebd-f770-4cab-9c90-63919cafb57b?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.84363524053435	-4.861901596937263	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	183600	\N	140	3	\N	2	\N	\N	\N	incluido	buena	{+garaje,+piscina,+trastero}	{}	198452	ITP 7,0 %	11200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.601+01	\N	2026-12-03 18:45:38.601+01	0	\N	\N	\N	\N	PARCESUR	{https://static.fotocasa.es/images/ads/3bf12ebd-f770-4cab-9c90-63919cafb57b?rule=web_412x257,https://static.fotocasa.es/images/ads/ac71aea9-944d-45c1-8cdf-c3043eab0c79?rule=web_412x257,https://static.fotocasa.es/images/ads/0a7beb18-4824-49a7-b5cc-2194d3abece4?rule=web_412x257,https://static.fotocasa.es/images/ads/a4a8652b-5a13-4443-a56f-d20e6e33c3bb?rule=web_412x257,https://static.fotocasa.es/images/ads/32f0feee-b37a-4779-9dd7-33c199883987?rule=web_412x257}	{30141c0706041e2c,263684cc69389c74,80a148eb0c850d12,33eb735f4f698c99,5f5f717337373f3d}
fotocasa:188622012	fotocasa	188622012	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-no-amueblado/188622012/d	https://static.fotocasa.es/images/ads/832da549-41d9-4cf9-b3a3-71b7ad160e53?rule=web_412x257	House_Chalet en Casco Histórico  - Ribera - San Basilio	House_Chalet	casa	f	\N	Casco Histórico  - Ribera - San Basilio	\N	37.879494378851	-4.76723581785058	Arcángel	{Arcángel}	coordenadas	210000	\N	111	4	\N	2	\N	\N	\N	mencionado	buena	{+patio,+terraza,+azotea,+garaje,+trastero}	{}	226700	ITP 7,0 %	8880	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.603+01	\N	2026-12-03 18:45:38.603+01	0	\N	\N	\N	\N	INMOBILIARIA ALBASUR	{https://static.fotocasa.es/images/ads/832da549-41d9-4cf9-b3a3-71b7ad160e53?rule=web_412x257,https://static.fotocasa.es/images/ads/2877ffac-ec20-4776-b869-b52d6f58b5be?rule=web_412x257,https://static.fotocasa.es/images/ads/d8d653d7-c792-4072-816e-f70963e7700c?rule=web_412x257,https://static.fotocasa.es/images/ads/5c974376-618d-4454-8fcb-723e39b9a779?rule=web_412x257,https://static.fotocasa.es/images/ads/01b05790-e3ba-4908-b988-d87ee3057eb4?rule=web_412x257}	{be1cfc7cfcfcf88b,4383838386c28018,4766672624646646,c08c8c0c8c8c8980,c7ccddeb9eafa686}
fotocasa:191441037	fotocasa	191441037	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-trastero/191441037/d	https://static.fotocasa.es/images/ads/7cc881ea-f64e-4da9-b78c-0d5e79d44e9c?rule=web_412x257	House_Chalet en Campo de la Verdad - Miraflores	House_Chalet	casa	f	\N	Campo de la Verdad - Miraflores	\N	37.86362137828146	-4.773567791563986	Sector Sur	{"Sector Sur"}	coordenadas	160000	\N	196	4	\N	3	\N	\N	\N	incluido	reformado	{+reformado,+terraza,+garaje,+balcon,+trastero}	{}	173200	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.606+01	\N	2026-12-03 18:45:38.606+01	0	\N	\N	\N	\N	Vivir Córdoba	{https://static.fotocasa.es/images/ads/7cc881ea-f64e-4da9-b78c-0d5e79d44e9c?rule=web_412x257,https://static.fotocasa.es/images/ads/943cf44f-6fb0-413a-a741-75b7459aed76?rule=web_412x257,https://static.fotocasa.es/images/ads/6cffbd0e-fe4c-4951-a9d8-a6d675f23090?rule=web_412x257,https://static.fotocasa.es/images/ads/67236c8f-e4cc-47e5-8e13-a43ac39b1fa9?rule=web_412x257,https://static.fotocasa.es/images/ads/42ca40e2-ada1-4d79-ae8b-80c1510cfdd2?rule=web_412x257}	{070f0f9f82c34707,1e2cb5afad192b64,9697f018d8c83cba,0c404424040ce48c,0f071fc7c30f1d19}
fotocasa:191237444	fotocasa	191237444	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-amueblado/191237444/d	https://static.fotocasa.es/images/ads/aabcf532-2ac1-4111-9ff4-5a6c2dbb2214?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.8867365601896	-4.773201208516564	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	incluido	buena	{+azotea,+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.596+01	\N	2026-12-03 18:45:38.596+01	0	\N	\N	\N	\N	Metro Cuadrado en Córdoba inmobiliaria	{https://static.fotocasa.es/images/ads/aabcf532-2ac1-4111-9ff4-5a6c2dbb2214?rule=web_412x257,https://static.fotocasa.es/images/ads/1def1dcb-cd09-4d23-ad0f-412936a21919?rule=web_412x257,https://static.fotocasa.es/images/ads/1ba12c08-b068-49b8-9fc6-291a6ace67ac?rule=web_412x257,https://static.fotocasa.es/images/ads/36ab0e39-8d90-470f-af39-e2028d340171?rule=web_412x257,https://static.fotocasa.es/images/ads/49ae791f-3bc4-4078-8035-12f7381c97b2?rule=web_412x257}	{cc4c4c4cc203313f,0e17133333c38307,3373c7673c3c6484,8f4d07cc46060501,0c68c48808000007}
fotocasa:189936930	fotocasa	189936930	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-terraza-amueblado/189936930/d	https://static.fotocasa.es/images/ads/ab438ce8-be99-4acb-950a-daefc2c2d176?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.86710033428014	-4.862569773712639	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	215000	\N	190	4	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+garaje,+trastero,+terraza}	{}	232050	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.611+01	\N	2026-12-03 18:45:38.611+01	0	\N	\N	\N	\N	Casabel inmobiliaria	{https://static.fotocasa.es/images/ads/ab438ce8-be99-4acb-950a-daefc2c2d176?rule=web_412x257,https://static.fotocasa.es/images/ads/00361576-5cbb-4183-a2bf-fb406dd4bc58?rule=web_412x257,https://static.fotocasa.es/images/ads/5ff64b6a-38ce-4cc7-9dcf-1b17b75e0079?rule=web_412x257,https://static.fotocasa.es/images/ads/fcc3a47f-c77c-4586-9db9-e90e8fa51b34?rule=web_412x257,https://static.fotocasa.es/images/ads/ac3bcff7-86f5-4b71-85aa-0f112bc404ec?rule=web_412x257}	{ac9c0727276bc130,161e88c6c6969a99,622363726226e0e2,7c1aaaba1e1e1e2f,9e5e1e5f7fe7e7a1}
fotocasa:182420365	fotocasa	182420365	https://www.fotocasa.es/es/comprar/vivienda/cordoba/parking-trastero-piscina/182420365/d	https://static.fotocasa.es/images/ads/6fb590b9-be95-473b-b39c-d0e76846cf7d?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.84767645444729	-4.868862146443662	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	204000	\N	140	3	\N	3	\N	\N	\N	incluido	buena	{+garaje,+jardin,+piscina,+trastero}	{}	220280	ITP 7,0 %	11200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.614+01	\N	2026-12-03 18:45:38.614+01	0	\N	\N	\N	\N	PARCESUR	{https://static.fotocasa.es/images/ads/6fb590b9-be95-473b-b39c-d0e76846cf7d?rule=web_412x257,https://static.fotocasa.es/images/ads/ef699c9f-d79a-4ee3-9dfa-d089056ed438?rule=web_412x257,https://static.fotocasa.es/images/ads/4a317d1f-3102-4380-bb50-cb10c07ec3c5?rule=web_412x257,https://static.fotocasa.es/images/ads/307af762-e28d-4abb-b276-d1a5154b0e42?rule=web_412x257,https://static.fotocasa.es/images/ads/ecdf4b75-e364-4b1b-807f-90853d837e63?rule=web_412x257}	{07f13939db71f787,af6eeebebedcf06b,3012329471484e5e,389c8cace44c5044,2626842615b7c555}
fotocasa:189522990	fotocasa	189522990	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-piscina-amueblado-television-internet/189522990/d	https://static.fotocasa.es/images/ads/85d020a7-f723-4fe6-8378-1d3bc3755c3e?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.884579389772746	-4.709958906273898	Alcolea	{Alcolea}	coordenadas fuera de barrio	205000	\N	928	3	\N	2	\N	\N	\N	incluido	reformado	{+reformado,+garaje,+piscina}	{}	221350	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.616+01	\N	2026-12-03 18:45:38.616+01	0	\N	\N	\N	\N	INMOBILIARIA ALBASUR	{https://static.fotocasa.es/images/ads/85d020a7-f723-4fe6-8378-1d3bc3755c3e?rule=web_412x257,https://static.fotocasa.es/images/ads/5efa7647-c6be-4c67-85e1-9a67c87c972f?rule=web_412x257,https://static.fotocasa.es/images/ads/884250c1-5059-44ee-aa96-a72a2a6ea51a?rule=web_412x257,https://static.fotocasa.es/images/ads/a6c5fc09-1f92-4646-b00c-6742be7ac700?rule=web_412x257,https://static.fotocasa.es/images/ads/f9444e42-a485-44ae-8734-7b53835d94bb?rule=web_412x257}	{ec3d92c2869a8187,c0c0003070710f03,d9f88d9c2c1939c8,e060111fdb5c9736,0e0cc7c7c7938f1d}
fotocasa:177067647	fotocasa	177067647	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-trastero-piscina-amueblado/177067647/d	https://static.fotocasa.es/images/ads/f3d96bfa-70db-4b13-9f92-499b86aeb2ac?rule=web_412x257	CountryHouse en El Higuerón	CountryHouse	casa	f	\N	El Higuerón	\N	37.9064299	-4.8525802	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	160000	\N	120	4	\N	2	\N	\N	\N	incluido	reformado	{+reformado,+jardin,+garaje,+trastero,+piscina}	{}	173200	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.619+01	\N	2026-12-03 18:45:38.619+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/f3d96bfa-70db-4b13-9f92-499b86aeb2ac?rule=web_412x257,https://static.fotocasa.es/images/ads/5e96fe25-2f7b-4c22-a438-9b7533482b9c?rule=web_412x257,https://static.fotocasa.es/images/ads/e50d9ac0-179d-4e37-ab05-3b2b239cea15?rule=web_412x257,https://static.fotocasa.es/images/ads/4d8aac18-d1a3-4649-905c-98da44e867f7?rule=web_412x257,https://static.fotocasa.es/images/ads/801f1ea9-afab-4497-b0a0-0df8c2e50175?rule=web_412x257}	{072121232147c098,2224203232e7ef99,74ddddd9d9f9e9f3,391d1d1d1d1d1d0f,c38b9b9393938f87}
fotocasa:191233649	fotocasa	191233649	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191233649/d	https://static.fotocasa.es/images/ads/76eb6b8c-891f-4774-85d5-e503802d2cf3?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.886702596524835	-4.773303497435326	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+azotea,+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.608+01	\N	2026-12-03 18:45:38.608+01	0	\N	\N	\N	\N	INMOLIKE	{https://static.fotocasa.es/images/ads/76eb6b8c-891f-4774-85d5-e503802d2cf3?rule=web_412x257,https://static.fotocasa.es/images/ads/0b93b264-301a-46b2-be84-1ee09e7889e2?rule=web_412x257,https://static.fotocasa.es/images/ads/e787f071-e4fc-4656-8a0c-59f0698edc4d?rule=web_412x257,https://static.fotocasa.es/images/ads/aa96ef28-f136-4176-8dfe-a5983afb1193?rule=web_412x257,https://static.fotocasa.es/images/ads/1b0ebaf8-5817-4e08-9f1d-042de892b880?rule=web_412x257}	{0e17133333c38307,cc4c4c4cc203313f,3373c7673c3c6484,8f4d07cc46060501,0c68c48808000007}
idealista:112610892	idealista	112610892	https://www.idealista.com/inmueble/112610892/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/97/67/7f/1475852084.jpg	Piso en Avenida de Mirasierra, 2, Miralbaida - Parque Azahara, Córdoba	Piso	piso	f	\N	Miralbaida - Parque Azahara	Avenida de Mirasierra, 2	37.8815353	-4.8145552	Parque Azahara	{"Parque Azahara"}	coordenadas de la ficha	186000	\N	82	2	\N	2	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero,+terraza,+piscina}	{}	201020	ITP 7,0 %	12300	activo	2026-12-03 12:15:11.211586+01	2026-12-03 18:41:54.044+01	\N	2026-12-03 18:41:54.044+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/97/67/7f/1475852084.jpg}	{0f1a28ea6b8b8e4d}
fotocasa:185481078	fotocasa	185481078	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza-patio/185481078/d	https://static.fotocasa.es/images/ads/caa25c70-960f-40e1-9781-27c82bc1405c?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.92435168442947	-4.65798752215341	Alcolea	{Alcolea}	coordenadas (pedanía)	174000	\N	180	4	\N	2	\N	\N	\N	incluido	desconocido	{+azotea,+garaje,+terraza,+patio}	{}	188180	ITP 7,0 %	27000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.622+01	\N	2026-12-03 18:45:38.622+01	0	\N	\N	\N	\N	CASA DE ANDALUCIA	{https://static.fotocasa.es/images/ads/caa25c70-960f-40e1-9781-27c82bc1405c?rule=web_412x257,https://static.fotocasa.es/images/ads/414c70b7-df0a-4b2e-b86f-44cf4be151fd?rule=web_412x257,https://static.fotocasa.es/images/ads/71cef1fc-b007-4629-b2db-e1264a3f825e?rule=web_412x257,https://static.fotocasa.es/images/ads/e066dcc2-8d7d-4c87-87dd-b9d608de9674?rule=web_412x257,https://static.fotocasa.es/images/ads/0a9ebe2d-0a9f-4c7f-8ea6-590e16967849?rule=web_412x257}	{9faf8d8989070f07,77f66bfbdbc3c387,dbddddd3c3f7f7df,f7fefefc7713834a,1d1d7d5f0f2f27ac}
fotocasa:187909287	fotocasa	187909287	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-terraza-no-amueblado/187909287/d	https://static.fotocasa.es/images/ads/1311e072-9d16-44b5-87b5-2df4546f0cf9?rule=web_412x257	Flat en Fuensanta- Arcángel	Flat	piso	f	\N	Fuensanta- Arcángel	\N	37.87931045233007	-4.768012716993419	Arcángel	{Arcángel}	coordenadas	155000	\N	80	3	\N	2	\N	\N	\N	mencionado	desconocido	{+terraza,+garaje}	{}	167850	ITP 7,0 %	12000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.624+01	\N	2026-12-03 18:45:38.624+01	0	\N	\N	\N	\N	Inmobiliaria Forte	{https://static.fotocasa.es/images/ads/1311e072-9d16-44b5-87b5-2df4546f0cf9?rule=web_412x257,https://static.fotocasa.es/images/ads/cf110408-a605-44cd-9f5e-0a117b2bf9ae?rule=web_412x257,https://static.fotocasa.es/images/ads/1a9f4696-3e34-4816-abf9-b58fd7bed997?rule=web_412x257,https://static.fotocasa.es/images/ads/6e2a5b4d-d583-43a4-a36e-a42a8b174387?rule=web_412x257,https://static.fotocasa.es/images/ads/1cdbcad0-c9de-4f59-ae31-1cea057c0538?rule=web_412x257}	{0e0c999e9c9e9e9b,87fdfbd98f176c9d,bcdcdcccdcdcdc7c,07474143c3c3c7c3,6e666e2f2f3bf3f3}
idealista:112985957	idealista	112985957	https://www.idealista.com/inmueble/112985957/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/ed/e0/19/1488957105.jpg	Piso en Calle Hermanos López Diéguez, Casco Histórico - Ollerías - Marrubial, Córdoba	Piso	piso	f	\N	Casco Histórico - Ollerías - Marrubial	Calle Hermanos López Diéguez	37.8867885	-4.7738445	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas de la ficha	180000	\N	127	3	\N	2	1ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+garaje}	{}	194600	ITP 7,0 %	19050	activo	2026-12-03 12:51:03.223619+01	2026-12-03 18:41:54.052+01	\N	2026-12-03 18:41:54.052+01	0	\N	\N	\N	\N	HABITACOR Servicios Inmobiliarios	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/ed/e0/19/1488957105.jpg}	{0d07173333c38787}
idealista:112928764	idealista	112928764	https://www.idealista.com/inmueble/112928764/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/75/13/84/1486971673.jpg	Piso en Calle Hermanos López Diéguez, Casco Histórico - Ollerías - Marrubial, Córdoba	Piso	piso	f	\N	Casco Histórico - Ollerías - Marrubial	Calle Hermanos López Diéguez	37.88729	-4.7733825	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas de la ficha	180000	\N	127	3	\N	2	1ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+garaje,+trastero}	{}	194600	ITP 7,0 %	19050	activo	2026-12-03 12:51:03.223619+01	2026-12-03 18:41:54.055+01	\N	2026-12-03 18:41:54.055+01	0	\N	\N	\N	\N	MAR Real Estate	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/75/13/84/1486971673.jpg}	{46cccccec613313e}
idealista:112691199	idealista	112691199	https://www.idealista.com/inmueble/112691199/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/28/79/39/1488454989.jpg	Piso en Calle Hermanos López Diéguez, Casco Histórico - Ollerías - Marrubial, Córdoba	Piso	piso	f	\N	Casco Histórico - Ollerías - Marrubial	Calle Hermanos López Diéguez	37.8865715	-4.774748	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas de la ficha	180000	\N	127	3	\N	2	1ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+garaje}	{}	194600	ITP 7,0 %	19050	activo	2026-12-03 12:51:03.223619+01	2026-12-03 18:41:54.058+01	\N	2026-12-03 18:41:54.058+01	0	\N	\N	\N	\N	INMOBILIARIA DOMUS	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/28/79/39/1488454989.jpg}	{1363296161216161}
fotocasa:190394659	fotocasa	190394659	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-trastero-ascensor/190394659/d	https://static.fotocasa.es/images/ads/fc713fa0-535f-4ab3-b77c-6e9bc6f15dc4?rule=web_412x257	Flat en Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	f	\N	Poniente-Norte - Miralbaida - Parque Azahara	\N	37.885936616136334	-4.818313656125361	Parque Azahara	{"Parque Azahara"}	coordenadas fuera de barrio	169900	\N	90	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+trastero,+balcon}	{}	183793	ITP 7,0 %	7200	activo	2026-12-03 12:20:29.755273+01	2026-12-03 18:45:38.63+01	\N	2026-12-03 18:45:38.63+01	0	\N	\N	\N	\N	INMOBILIARIA NOGUER	{https://static.fotocasa.es/images/ads/fc713fa0-535f-4ab3-b77c-6e9bc6f15dc4?rule=web_412x257,https://static.fotocasa.es/images/ads/13a4e779-340d-4f0b-91ea-9262b98127ae?rule=web_412x257,https://static.fotocasa.es/images/ads/679b2103-025d-4fbd-9db7-cda631ed0170?rule=web_412x257,https://static.fotocasa.es/images/ads/1d08ec14-3ed1-4411-98a0-231babba4835?rule=web_412x257,https://static.fotocasa.es/images/ads/41d61bab-66ce-4e34-a99b-175dadffebfe?rule=web_412x257}	{1d1ca91a6a666565,e1f56873b3cf3f1d,1ec69a9e1f1f5e7c,416333e341491993,85c5c34943874302}
idealista:107357390	idealista	107357390	https://www.idealista.com/inmueble/107357390/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/84/3f/19/1461681527.jpg	Casa o chalet en Alcolea, Córdoba	Casa o chalet	casa	f	\N	Alcolea	\N	\N	\N	Alcolea	{Alcolea}	zona del anuncio	168000	\N	256	3	\N	1	\N	\N	\N	mencionado	desconocido	{+patio,+garaje}	{}	181760	ITP 7,0 %	38400	activo	2026-12-03 12:51:03.223619+01	2026-12-03 18:41:54.061+01	\N	2026-12-03 18:41:54.061+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/84/3f/19/1461681527.jpg}	{989a9a9b397a6849}
idealista:112747977	idealista	112747977	https://www.idealista.com/inmueble/112747977/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/49/f5/38/1494130288.jpg	Piso en Calle Pintor el Greco s/n, Vistalegre - Parque Cruz - Universidades, Córdoba	Piso	piso	f	\N	Vistalegre - Parque Cruz - Universidades	Calle Pintor el Greco s/n	37.8704156	-4.7916125	Parque Cruz Conde	{"Parque Cruz Conde"}	coordenadas de la ficha	168000	\N	100	2	\N	1	6ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+terraza}	{}	181760	ITP 7,0 %	15000	activo	2026-12-03 12:15:11.211586+01	2026-12-03 18:41:54.048+01	\N	2026-12-03 18:41:54.048+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/49/f5/38/1494130288.jpg}	{0c4c44556d6d8d8b}
fotocasa:191493204	fotocasa	191493204	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-terraza/191493204/d	https://static.fotocasa.es/images/ads/aac1214d-8830-4f90-82b0-6d5deb78060d?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.89452472721751	-4.786312261316224	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	174000	\N	117	3	\N	2	\N	\N	\N	mencionado	buena	{+terraza,+garaje}	{}	188180	ITP 7,0 %	9360	activo	2026-12-03 12:20:29.755273+01	2026-12-03 18:45:38.627+01	\N	2026-12-03 18:45:38.627+01	0	\N	\N	\N	\N	ARABELIA	{https://static.fotocasa.es/images/ads/aac1214d-8830-4f90-82b0-6d5deb78060d?rule=web_412x257,https://static.fotocasa.es/images/ads/d8fd9f4d-4bae-4a14-857b-65bce75bbdb1?rule=web_412x257,https://static.fotocasa.es/images/ads/4faa1ce1-dc74-49c8-ae32-7b4d50db329a?rule=web_412x257,https://static.fotocasa.es/images/ads/44584e97-2583-4a60-88dc-148d95fa3393?rule=web_412x257,https://static.fotocasa.es/images/ads/06464fa4-befc-44b4-99d2-69fdbb693406?rule=web_412x257}	{1f0e6e67710f1f47,3f17273fb6f49393,270f496fcec62703,661c646464461717,130e226222121707}
idealista:111458634	idealista	111458634	https://www.idealista.com/inmueble/111458634/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/fd/e5/df/1495905962.jpg	Piso en El Cairo, Córdoba	Piso	piso	f	\N	El Cairo	\N	37.8953795	-4.7536505	Levante	{Levante}	coordenadas de la ficha	205000	\N	96	3	\N	2	2ª planta exterior con ascensor	1	1	opcional	desconocido	{+terraza,+garaje,+trastero}	{}	221350	ITP 7,0 %	14400	activo	2026-12-03 12:51:03.223619+01	2026-12-03 15:48:02.659+01	\N	2026-12-03 15:48:02.659+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/fd/e5/df/1495905962.jpg}	{3919191d1c327e76}
idealista:113209623	idealista	113209623	https://www.idealista.com/inmueble/113209623/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/f2/3e/2c/1496850854.jpg	Piso en Pasaje Maruja Cazalla, Tablero, Córdoba	Piso	piso	f	\N	Tablero	Pasaje Maruja Cazalla	\N	\N	El Tablero	{"El Tablero"}	zona del anuncio	190000	\N	90	2	\N	1	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero,+terraza}	{}	205300	ITP 7,0 %	13500	activo	2026-12-03 12:51:03.223619+01	2026-12-03 18:41:54.066+01	\N	2026-12-03 18:41:54.066+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/f2/3e/2c/1496850854.jpg}	{e0e0e8e8f8ececec}
idealista:113000493	idealista	113000493	https://www.idealista.com/inmueble/113000493/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/2b/97/51/1489456386.jpg	Piso en Huerta de la Reina, Córdoba	Piso	piso	f	\N	Huerta de la Reina	\N	\N	\N	Huerta de la Reina	{"Huerta de la Reina"}	zona del anuncio	200000	\N	115	3	\N	2	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+terraza,+garaje}	{}	216000	ITP 7,0 %	17250	activo	2026-12-03 12:51:03.223619+01	2026-12-03 18:41:54.071+01	\N	2026-12-03 18:41:54.071+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/2b/97/51/1489456386.jpg}	{cecec6e6a6e36363}
fotocasa:191544163	fotocasa	191544163	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-ascensor-no-amueblado/191544163/d	https://static.fotocasa.es/images/ads/d60cd950-70d9-4c83-83f9-ac8fbf1741d9?rule=web_412x257	Flat en Ciudad Jardín - Zoco	Flat	piso	f	\N	Ciudad Jardín - Zoco	\N	37.88386732961877	-4.789891633094166	Ciudad Jardín	{"Ciudad Jardín"}	coordenadas	199000	\N	103	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+trastero}	{}	214930	ITP 7,0 %	8240	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.633+01	\N	2026-12-03 18:45:38.633+01	0	\N	\N	\N	\N	SÓCIALCASA INMOBILIARIA	{https://static.fotocasa.es/images/ads/d60cd950-70d9-4c83-83f9-ac8fbf1741d9?rule=web_412x257,https://static.fotocasa.es/images/ads/2081d601-8606-49b6-8a7f-24bbd73ddf26?rule=web_412x257,https://static.fotocasa.es/images/ads/e3f850ce-b1c9-4983-a3a5-1843683f97e7?rule=web_412x257,https://static.fotocasa.es/images/ads/82ff165f-80d0-4de5-99d3-c96c53794de7?rule=web_412x257,https://static.fotocasa.es/images/ads/c1a5f2bc-4772-4225-8a5a-f20a5ba97c75?rule=web_412x257}	{1f1b1bdf1d6be963,0f1f191b7b7be347,93db535366e6b5e4,a3c3f3e3a69d3bff,878b899698ccd9bb}
idealista:112629128	idealista	112629128	https://www.idealista.com/inmueble/112629128/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/61/32/f9/1495843366.jpg	Piso en Santa Rosa - San José, Córdoba	Piso	piso	f	\N	Santa Rosa - San José	\N	37.8974445	-4.779828	Santa Rosa	{"Santa Rosa"}	coordenadas de la ficha	189500	\N	80	3	\N	1	3ª planta exterior sin ascensor	1	0	opcional	desconocido	{+terraza,+balcon,+garaje}	{}	204765	ITP 7,0 %	12000	activo	2026-12-03 12:51:03.223619+01	2026-12-03 15:48:02.664+01	\N	2026-12-03 15:48:02.664+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/61/32/f9/1495843366.jpg}	{3de4a4e5d7f4fe1d}
idealista:112607562	idealista	112607562	https://www.idealista.com/inmueble/112607562/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/77/41/62/1475843950.jpg	Piso en Avenida de Mirasierra, 2, Miralbaida - Parque Azahara, Córdoba	Piso	piso	f	\N	Miralbaida - Parque Azahara	Avenida de Mirasierra, 2	37.8815353	-4.8145552	Parque Azahara	{"Parque Azahara"}	coordenadas de la ficha	186000	\N	83	2	\N	2	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero,+terraza,+piscina}	{}	201020	ITP 7,0 %	12450	activo	2026-12-03 12:15:11.211586+01	2026-12-03 18:41:54.063+01	\N	2026-12-03 18:41:54.063+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/77/41/62/1475843950.jpg}	{0f1a28ea6b8b8e4d}
idealista:112858511	idealista	112858511	https://www.idealista.com/inmueble/112858511/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/1d/c3/d8/1485683243.jpg	Piso en Sector sur - Santa Cruz, Córdoba	Piso	piso	f	\N	Sector sur - Santa Cruz	\N	37.85981	-4.77811	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas de la ficha	138900	\N	103	2	\N	1	3ª planta exterior con ascensor	1	1	mencionado	desconocido	{+terraza,+balcon,+garaje}	{}	145762	ITP 3,5 %	15450	activo	2026-12-03 12:51:03.223619+01	2026-12-03 18:41:54.068+01	\N	2026-12-03 18:41:54.068+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/1d/c3/d8/1485683243.jpg}	{4041555a1a18cc8e}
fotocasa:190967319	fotocasa	190967319	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/190967319/d	https://static.fotocasa.es/images/ads/01f0b56a-8c55-4981-93a4-315bc9fd8a7b?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.886592951087906	-4.773211621082056	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+azotea,+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.638+01	\N	2026-12-03 18:45:38.638+01	0	\N	\N	\N	\N	KAPITAL	{https://static.fotocasa.es/images/ads/01f0b56a-8c55-4981-93a4-315bc9fd8a7b?rule=web_412x257,https://static.fotocasa.es/images/ads/4d1c9ff6-677e-4938-8a87-a6a77584fbdb?rule=web_412x257,https://static.fotocasa.es/images/ads/211690b4-39ed-465b-898e-905609c9677d?rule=web_412x257,https://static.fotocasa.es/images/ads/2cf40551-2a16-4d91-890c-251b8e439628?rule=web_412x257,https://static.fotocasa.es/images/ads/7d7ae606-b30c-438f-9e8c-0a1f3dec92e7?rule=web_412x257}	{0e17133333c38307,cc4c4c4cc203313f,3373c7673c3c6484,8f4d07cc46060501,0c68c48808000007}
fotocasa:191470853	fotocasa	191470853	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza-trastero/191470853/d	https://static.fotocasa.es/images/ads/1ab96cee-4cd4-46b3-b039-16220f25a639?rule=web_412x257	Flat en El Brillante -El Naranjo - El Tablero	Flat	piso	f	\N	El Brillante -El Naranjo - El Tablero	\N	37.90921858912899	-4.778153249761932	El Naranjo	{"El Naranjo"}	coordenadas	212000	\N	115	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje,+trastero}	{}	228840	ITP 7,0 %	9200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.641+01	\N	2026-12-03 18:45:38.641+01	0	\N	\N	\N	\N	INMOCODIX SOLUCIONES INMOBILIARIAS 	{https://static.fotocasa.es/images/ads/1ab96cee-4cd4-46b3-b039-16220f25a639?rule=web_412x257,https://static.fotocasa.es/images/ads/2649d553-9b71-4537-9cc1-dc2ab935d6a6?rule=web_412x257,https://static.fotocasa.es/images/ads/ae05d9b4-e135-4406-ac8c-bd227ede5317?rule=web_412x257,https://static.fotocasa.es/images/ads/6518bcae-f671-44aa-98bc-57c039d03c51?rule=web_412x257,https://static.fotocasa.es/images/ads/d5c1ba1a-4545-48e2-835d-00ad654a32dc?rule=web_412x257}	{71816c6e646e7475,2c2628287c494f23,001c2f2307070600,1c1c845458581e9e,001515373939a104}
fotocasa:190059835	fotocasa	190059835	https://www.fotocasa.es/es/comprar/vivienda/cordoba/terraza-trastero/190059835/d	https://static.fotocasa.es/images/ads/ce172b26-97bb-4f17-a3f1-e58dcec0c0d8?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.893217206556066	-4.785797730270065	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	190000	\N	107	4	\N	2	\N	\N	\N	mencionado	buena	{+terraza,+garaje,+trastero,+balcon}	{}	205300	ITP 7,0 %	8560	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.643+01	\N	2026-12-03 18:45:38.643+01	0	\N	\N	\N	\N	ARABELIA	{https://static.fotocasa.es/images/ads/ce172b26-97bb-4f17-a3f1-e58dcec0c0d8?rule=web_412x257,https://static.fotocasa.es/images/ads/cee5bb47-31cd-4db9-9cc8-85e010edf678?rule=web_412x257,https://static.fotocasa.es/images/ads/9709c451-16cb-4cdc-b003-b9b32f073f68?rule=web_412x257,https://static.fotocasa.es/images/ads/f1aede54-dd1c-4f67-8026-b618542425ca?rule=web_412x257,https://static.fotocasa.es/images/ads/59074ea3-a1a9-47ed-8fe4-7847b56dcd52?rule=web_412x257}	{0602072f2f2f371f,97c7e5e1f1f9f9dd,b008c8e0b0891181,84c4cccc84adad99,e4646564f46decce}
fotocasa:189714357	fotocasa	189714357	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-piscina/189714357/d	https://static.fotocasa.es/images/ads/4acbd1af-c3a2-4d76-90dd-0e69efb86f8e?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.891934960738844	-4.7212393819077905	Alcolea	{Alcolea}	coordenadas fuera de barrio	205000	\N	180	3	\N	3	\N	\N	\N	incluido	buena	{+garaje,+piscina}	{}	221350	ITP 7,0 %	14400	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.646+01	\N	2026-12-03 18:45:38.646+01	0	\N	\N	\N	\N	Inmobiliaria Barin	{https://static.fotocasa.es/images/ads/4acbd1af-c3a2-4d76-90dd-0e69efb86f8e?rule=web_412x257,https://static.fotocasa.es/images/ads/838d44a7-0f03-42b5-b107-2314565df347?rule=web_412x257,https://static.fotocasa.es/images/ads/358e2cae-2ee6-4c90-9b1c-7136422ddf20?rule=web_412x257,https://static.fotocasa.es/images/ads/ff6c8df6-17db-4ca5-9223-61cb13c0a677?rule=web_412x257,https://static.fotocasa.es/images/ads/d47fe421-4736-4a3c-bec8-faf4e42f9e83?rule=web_412x257}	{c0b8089010f33797,f76f52d38cc96d67,c46434161627260b,a0aa0203e2c8c1b0,17bf870707191b0d}
fotocasa:191063598	fotocasa	191063598	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/el-higueron/191063598/d	https://static.fotocasa.es/images/ads/d17634b6-c23b-474a-b541-68126b92414f?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.8680194	-4.8518479	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	192000	\N	135	3	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+terraza,+garaje}	{}	207440	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.636+01	\N	2026-12-03 18:45:38.636+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/d17634b6-c23b-474a-b541-68126b92414f?rule=web_412x257,https://static.fotocasa.es/images/ads/5eb32645-12e9-44ae-903e-5f6f8ccea690?rule=web_412x257,https://static.fotocasa.es/images/ads/00c07f2e-fe5e-4765-a79c-82e8dc9922de?rule=web_412x257,https://static.fotocasa.es/images/ads/97cf4eb8-aa46-471b-b478-2b4f66abaaaa?rule=web_412x257,https://static.fotocasa.es/images/ads/1d1e3904-f5c6-44b1-ae07-d8739b1dd244?rule=web_412x257}	{fac1b3b5ad796515,0e3c381094383130,0f0f476d4ecf8ccd,c0c0e1c0c1c3c7c2,d0d9d99884848184}
fotocasa:191061068	fotocasa	191061068	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-jardin/191061068/d	https://static.fotocasa.es/images/ads/b42a6ac4-0d2f-4749-9103-cebd1905763a?rule=web_412x257	Flat en Fuensanta- Arcángel	Flat	piso	f	\N	Fuensanta- Arcángel	\N	37.87792991512458	-4.767483927773909	Arcángel	{Arcángel}	coordenadas	154500	\N	97	3	\N	2	\N	\N	\N	mencionado	buena	{+terraza,+garaje,+jardin}	{}	167315	ITP 7,0 %	7760	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.651+01	\N	2026-12-03 18:45:38.651+01	0	\N	\N	\N	\N	Inmobiliaria Barin	{https://static.fotocasa.es/images/ads/b42a6ac4-0d2f-4749-9103-cebd1905763a?rule=web_412x257,https://static.fotocasa.es/images/ads/baa61681-e4d3-4d4b-8298-c5aca50855a3?rule=web_412x257,https://static.fotocasa.es/images/ads/3dce376f-9ed6-46fc-bfca-9a5e62f48695?rule=web_412x257,https://static.fotocasa.es/images/ads/a450a7f9-b7b5-4001-bb4d-1a4536a19dc8?rule=web_412x257,https://static.fotocasa.es/images/ads/db041ef0-a587-4b0f-8285-3919e2453999?rule=web_412x257}	{e7ee2fef998f8797,cfdfdfdcdcaf47c1,6c42676e7251d19d,fcfcfcf5350d3c76,1c683e2e0c3c0f1f}
fotocasa:191375896	fotocasa	191375896	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-no-amueblado/191375896/d	https://static.fotocasa.es/images/ads/fd40091e-b99b-4494-af51-5982cd8c9c6f?rule=web_412x257	Flat en El Brillante -El Naranjo - El Tablero	Flat	piso	f	\N	El Brillante -El Naranjo - El Tablero	\N	37.91071863780972	-4.778221582898852	El Naranjo	{"El Naranjo"}	coordenadas	212000	\N	115	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	228840	ITP 7,0 %	9200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.653+01	\N	2026-12-03 18:45:38.653+01	0	\N	\N	\N	\N	SÓCIALCASA INMOBILIARIA	{https://static.fotocasa.es/images/ads/fd40091e-b99b-4494-af51-5982cd8c9c6f?rule=web_412x257,https://static.fotocasa.es/images/ads/6883ba23-4d43-4f72-aca0-0ddd1ef67b93?rule=web_412x257,https://static.fotocasa.es/images/ads/6e1c6d66-78c5-4e80-a299-59ce526b0a16?rule=web_412x257,https://static.fotocasa.es/images/ads/c2fd1797-5d3a-4bdd-bf8e-8ad5161cc0a5?rule=web_412x257,https://static.fotocasa.es/images/ads/23dde739-166e-4a52-970d-7cf88e839bfb?rule=web_412x257}	{71b1642c242c3537,e27e2c68e608397d,2c2428387cca3e22,dc9c8cd4d8dc9c9c,67331f9cd65c9dbc}
fotocasa:191424300	fotocasa	191424300	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza-trastero/191424300/d	https://static.fotocasa.es/images/ads/6be33cb5-7a97-464f-8b56-bc585a718522?rule=web_412x257	Flat en El Brillante -El Naranjo - El Tablero	Flat	piso	f	\N	El Brillante -El Naranjo - El Tablero	\N	37.909019388360214	-4.776638070446757	El Naranjo	{"El Naranjo"}	coordenadas	212000	\N	115	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje,+trastero}	{}	228840	ITP 7,0 %	9200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.656+01	\N	2026-12-03 18:45:38.656+01	0	\N	\N	\N	\N	Encassa	{https://static.fotocasa.es/images/ads/6be33cb5-7a97-464f-8b56-bc585a718522?rule=web_412x257,https://static.fotocasa.es/images/ads/96048887-a43c-4fff-9782-ae48b9d45c7d?rule=web_412x257,https://static.fotocasa.es/images/ads/9d3a5293-a9d7-4b3f-b17c-43c6b2fcfb5a?rule=web_412x257,https://static.fotocasa.es/images/ads/729b2a76-3b87-4bd7-9ec1-e2d02e4b316e?rule=web_412x257,https://static.fotocasa.es/images/ads/621a5b47-327a-4e9b-8120-a99574f04bc5?rule=web_412x257}	{516f6b293de3d1e1,e33e6c68660d39f9,18cb694b3e1f0701,d64e867ab962c607,e6292979ecc61818}
fotocasa:189022301	fotocasa	189022301	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-jardin-piscina-amueblado/189022301/d	https://static.fotocasa.es/images/ads/4a0e792a-bd64-48ea-b049-b0f4ca0469c6?rule=web_412x257	House_Chalet en Las Jaras	House_Chalet	casa	f	\N	Las Jaras	\N	37.92380975859737	-4.868813504351195	\N	{}	coordenadas fuera de barrio	199000	\N	160	6	\N	2	\N	\N	\N	incluido	desconocido	{+garaje,+jardin,+piscina,+trastero}	{}	214930	ITP 7,0 %	24000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.66+01	\N	2026-12-03 18:45:38.66+01	0	\N	\N	\N	\N	InmayRafa	{https://static.fotocasa.es/images/ads/4a0e792a-bd64-48ea-b049-b0f4ca0469c6?rule=web_412x257,https://static.fotocasa.es/images/ads/392968c7-068f-49a6-834d-4d108895ed6d?rule=web_412x257,https://static.fotocasa.es/images/ads/65571946-fb3f-4532-9ae0-692f87b31e26?rule=web_412x257,https://static.fotocasa.es/images/ads/4048f240-3e52-4621-b33b-d04c0cca5972?rule=web_412x257,https://static.fotocasa.es/images/ads/d33d2fae-6c77-479b-ab85-fa504bf8af58?rule=web_412x257}	{98c9cf81d965390b,e02d28130b828243,1e94df0c9c0c8c84,3fede57d7de18f19,14c454448e1c7810}
fotocasa:190140276	fotocasa	190140276	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-trastero-zona-comunitaria-ascensor-amueblado-piscina/190140276/d	https://static.fotocasa.es/images/ads/a5b52bff-c593-4170-9941-87b4f354e315?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.86067991391555	-4.780110079784382	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	115000	\N	110	3	\N	2	\N	\N	1	incluido	desconocido	{+garaje,+piscina,+balcon,+trastero}	{}	121025	ITP 3,5 %	16500	activo	2026-12-03 12:20:29.755273+01	2026-12-03 18:45:38.648+01	\N	2026-12-03 18:45:38.648+01	0	\N	\N	\N	\N	GUALDALCASAS	{https://static.fotocasa.es/images/ads/a5b52bff-c593-4170-9941-87b4f354e315?rule=web_412x257,https://static.fotocasa.es/images/ads/1f01f789-0793-4749-8e37-b3fcfc3d07d0?rule=web_412x257,https://static.fotocasa.es/images/ads/c7dcaaee-9c3a-4b57-a741-4f5f9c2e1e22?rule=web_412x257,https://static.fotocasa.es/images/ads/a45c7d8b-9d79-4749-9f8d-9db0856a24d5?rule=web_412x257,https://static.fotocasa.es/images/ads/cf220f15-a4ce-4f83-a42a-410e79f68c34?rule=web_412x257}	{6c2425257179b9b9,1b1b9b9f9b6bc7c7,cec64d2d35e60c09,0397970f0f67273f,03079694881c4763}
fotocasa:191404238	fotocasa	191404238	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-patio-no-amueblado/191404238/d	https://static.fotocasa.es/images/ads/a3b21734-76bf-4f9a-adde-12133c2785ba?rule=web_412x257	SemidetachedHouse en Villarrubia	SemidetachedHouse	casa	f	\N	Villarrubia	\N	37.8393061	-4.9352781	Villarubia	{Villarubia}	coordenadas (pedanía)	149500	\N	205	4	\N	2	\N	\N	\N	incluido	buena	{+patio,+terraza,+balcon,+garaje}	{}	156733	ITP 3,5 %	16400	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.666+01	\N	2026-12-03 18:45:38.666+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/a3b21734-76bf-4f9a-adde-12133c2785ba?rule=web_412x257,https://static.fotocasa.es/images/ads/c1ccd106-f5ec-44f5-b46b-4bf3c7a8cb8d?rule=web_412x257,https://static.fotocasa.es/images/ads/d7470aa2-e447-4b06-9182-6c31fa61dfb6?rule=web_412x257,https://static.fotocasa.es/images/ads/5f79491a-b086-4c5e-b6cf-6c53086d4633?rule=web_412x257,https://static.fotocasa.es/images/ads/1fc90a0f-afa0-4f03-958b-6c87ac3e45a9?rule=web_412x257}	{9296968e8ab63636,d404051434b5b5e8,8f9f9fcb8f9ff3c6,a3e79787838f9fdf,c3c3c68787878380}
fotocasa:164723938	fotocasa	164723938	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-trastero-ascensor-patio-amueblado/164723938/d	https://static.fotocasa.es/images/ads/b5f63295-d8c3-49d7-a5e2-9ee9c177157f?rule=web_412x257	Flat en Alcolea	Flat	piso	f	\N	Alcolea	\N	37.93205	-4.67302	Alcolea	{Alcolea}	coordenadas (pedanía)	155000	\N	110	3	\N	2	\N	\N	1	incluido	desconocido	{+garaje,+trastero,+balcon,+patio}	{}	167850	ITP 7,0 %	16500	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.668+01	\N	2026-12-03 18:45:38.668+01	0	\N	\N	\N	\N	Jairo	{https://static.fotocasa.es/images/ads/b5f63295-d8c3-49d7-a5e2-9ee9c177157f?rule=web_412x257,https://static.fotocasa.es/images/ads/ff979b84-c1de-49af-a058-54ec57570e93?rule=web_412x257,https://static.fotocasa.es/images/ads/ab88ec4e-22a6-4127-8a15-b150e4c7fbe4?rule=web_412x257,https://static.fotocasa.es/images/ads/341caa16-ec4e-4da3-be24-a40130f5965c?rule=web_412x257,https://static.fotocasa.es/images/ads/1b1e2186-68ce-4f20-b2b9-ed9a447f5947?rule=web_412x257}	{fceafcfc7cdc5c8f,334f6f6723238787,5e33b7773efe9727,36360408182048d9,636163633333333a}
fotocasa:182482068	fotocasa	182482068	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-trastero-piscina/182482068/d	https://static.fotocasa.es/images/ads/54e6d0c7-b502-4725-afe7-4cf4f4edafb3?rule=web_412x257	CountryHouse en Villarrubia	CountryHouse	casa	f	\N	Villarrubia	\N	37.8489106179156	-4.918165371603074	Villarubia	{Villarubia}	coordenadas (pedanía)	210000	\N	120	4	\N	2	\N	\N	\N	incluido	buena	{+garaje,+jardin,+piscina,+trastero}	{}	226700	ITP 7,0 %	9600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.67+01	\N	2026-12-03 18:45:38.67+01	0	\N	\N	\N	\N	TuCasaCórdoba	{https://static.fotocasa.es/images/ads/54e6d0c7-b502-4725-afe7-4cf4f4edafb3?rule=web_412x257,https://static.fotocasa.es/images/ads/89ed6346-10b3-43d2-9a3c-1fc27a12f2fb?rule=web_412x257,https://static.fotocasa.es/images/ads/0b985d38-dcbc-4ebb-9089-6427253ce567?rule=web_412x257,https://static.fotocasa.es/images/ads/52643d28-5d2e-4d70-992b-c5ba344ae0a1?rule=web_412x257,https://static.fotocasa.es/images/ads/8fd32a3e-0b0d-4bc8-86cd-922bbc0a6a26?rule=web_412x257}	{f46074fcb02062e3,277ee62627391f3f,85ccc4c08433b31f,7e746e6a7e7e7e7e,03333373736b6dd8}
fotocasa:185327914	fotocasa	185327914	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/alcolea/185327914/d	https://static.fotocasa.es/images/ads/cae24129-2e0a-4008-89c7-1a9ccea98a0b?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.927653964009096	-4.658447550017914	Alcolea	{Alcolea}	coordenadas (pedanía)	109000	\N	177	3	\N	2	\N	\N	\N	mencionado	buena	{+patio,+terraza,+garaje,+trastero}	{}	114815	ITP 3,5 %	14160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.673+01	\N	2026-12-03 18:45:38.673+01	0	\N	\N	\N	\N	INMOBILIARIAS VF	{https://static.fotocasa.es/images/ads/cae24129-2e0a-4008-89c7-1a9ccea98a0b?rule=web_412x257,https://static.fotocasa.es/images/ads/17100312-943b-40aa-a014-d1265814da86?rule=web_412x257,https://static.fotocasa.es/images/ads/ea5278dd-3bcd-411a-b140-744c2d8aed08?rule=web_412x257,https://static.fotocasa.es/images/ads/1ecc48fe-3ebb-47ef-80d3-7fc9a714f4dc?rule=web_412x257,https://static.fotocasa.es/images/ads/78aa3e65-9354-4a92-81a9-70ca8d7d36e0?rule=web_412x257}	{0363636361666363,3f3f3c7e796d0f1f,2f0f170e27230f1f,03f373637373f176,270727e4e3e3e153}
fotocasa:191237211	fotocasa	191237211	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191237211/d	https://static.fotocasa.es/images/ads/cf1b11f3-cde2-4b0c-8aea-8cb9394cd02d?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.886416883538345	-4.7734593214784065	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+azotea,+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.663+01	\N	2026-12-03 18:45:38.663+01	0	\N	\N	\N	\N	INMOBILIARIA ARANDA	{https://static.fotocasa.es/images/ads/cf1b11f3-cde2-4b0c-8aea-8cb9394cd02d?rule=web_412x257,https://static.fotocasa.es/images/ads/37837022-ce7f-43ff-9c62-e293bc0610c1?rule=web_412x257,https://static.fotocasa.es/images/ads/77442a73-0ae8-47b4-8719-e110afd554bb?rule=web_412x257,https://static.fotocasa.es/images/ads/85ec4479-e591-4108-8447-9d6793a9ffc8?rule=web_412x257,https://static.fotocasa.es/images/ads/bc1af0f3-2fdf-45b3-b15d-6e25e0522bb8?rule=web_412x257}	{0e17133333c38307,cc4c4c4cc203313f,3373c7673c3c6484,8f4d07cc46060501,0c68c48808000007}
fotocasa:191543460	fotocasa	191543460	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/191543460/d	https://static.fotocasa.es/images/ads/44249973-f660-4d69-aa5a-0ebb5dfca314?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.73379505490641	-4.634386729155344	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+azotea,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.678+01	\N	2026-12-03 18:45:38.678+01	0	\N	\N	\N	\N	EMFISA	{https://static.fotocasa.es/images/ads/44249973-f660-4d69-aa5a-0ebb5dfca314?rule=web_412x257,https://static.fotocasa.es/images/ads/e2c2f0e0-4a64-487b-a3aa-e3ccc9b7f6a6?rule=web_412x257,https://static.fotocasa.es/images/ads/88c87919-8132-4927-88a9-200e5b66e57b?rule=web_412x257,https://static.fotocasa.es/images/ads/171d8997-0f4a-44ae-889b-68588c799ac3?rule=web_412x257,https://static.fotocasa.es/images/ads/9e40c943-208d-4ce6-9875-a2da15c509f6?rule=web_412x257}	{1f6d4d4d4bcf9f9c,0983d23b50c88223,3e3c2e342e29393d,999a938bcb265e9b,7e7d8cecdcfbf9fe}
fotocasa:188867585	fotocasa	188867585	https://www.fotocasa.es/es/comprar/vivienda/cordoba/parking-terraza-amueblado/188867585/d	https://static.fotocasa.es/images/ads/f6e80e1c-7746-451c-b829-eb4a80c2cebb?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.73451116228787	-4.6327276365872345	\N	{}	coordenadas fuera de barrio	88000	\N	243	4	\N	1	\N	\N	\N	incluido	actualizar	{+terraza,+garaje}	{}	93080	ITP 3,5 %	60750	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.681+01	\N	2026-12-03 18:45:38.681+01	0	\N	\N	\N	\N	Inmoverse	{https://static.fotocasa.es/images/ads/f6e80e1c-7746-451c-b829-eb4a80c2cebb?rule=web_412x257,https://static.fotocasa.es/images/ads/f6873e14-a64b-4c44-a61e-c40b34af6a06?rule=web_412x257,https://static.fotocasa.es/images/ads/5957f1f7-801d-42ab-8149-54275c61b7c3?rule=web_412x257,https://static.fotocasa.es/images/ads/55ee0831-8a93-4f2b-bc84-886eea1b59ff?rule=web_412x257,https://static.fotocasa.es/images/ads/cf091b72-32ca-4076-bd70-bd7fe71fe938?rule=web_412x257}	{b3f5b19795b59597,af2eaf2e2e2eafc7,7c59dbd7d3d39337,0f5b4bdce46c0630,393f9f1e1e3e2630}
fotocasa:191532826	fotocasa	191532826	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-patio/191532826/d	https://static.fotocasa.es/images/ads/aef50b1f-4b5e-4f91-aee8-365419bc891c?rule=web_412x257	Flat en Casco Histórico  - Ribera - San Basilio	Flat	piso	f	\N	Casco Histórico  - Ribera - San Basilio	\N	37.883283713	-4.769299574	Ribera	{Ribera}	coordenadas	178900	\N	83	3	\N	1	\N	\N	\N	mencionado	reformado	{+reformado,+patio,+azotea,+garaje,+trastero}	{}	193423	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.683+01	\N	2026-12-03 18:45:38.683+01	0	\N	\N	\N	\N	MAR REAL ESTATE CORDOBA	{https://static.fotocasa.es/images/ads/aef50b1f-4b5e-4f91-aee8-365419bc891c?rule=web_412x257,https://static.fotocasa.es/images/ads/faa82e94-be96-4bf3-b640-8ebb340ab8c6?rule=web_412x257,https://static.fotocasa.es/images/ads/919ad36b-bd17-4bfe-b7a8-b7380afe7e85?rule=web_412x257,https://static.fotocasa.es/images/ads/27bf28c1-061f-4526-b5f1-52fa7eff3066?rule=web_412x257,https://static.fotocasa.es/images/ads/20b17772-faca-4496-a3d6-52f62dfe60e7?rule=web_412x257}	{c65c4acbf8f6bb39,068ebd9b7a9ab361,88cbc376d6e6a321,c6e5ce07121f1c1e,86ecc8fec29a46ce}
fotocasa:191308534	fotocasa	191308534	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-terraza-trastero-patio-piscina-amueblado-internet/191308534/d	https://static.fotocasa.es/images/anuncio/2026/11/04/191308262/5049297291.jpg?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.94926802936592	-4.672914035618305	Alcolea	{Alcolea}	coordenadas (pedanía)	204000	\N	104	4	\N	1	\N	\N	\N	incluido	buena	{+terraza,+garaje,+piscina,+trastero,+patio,+jardin}	{}	220280	ITP 7,0 %	8320	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.691+01	\N	2026-12-03 18:45:38.691+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/anuncio/2026/11/04/191308262/5049297291.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/11/04/191308262/5049297292.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/11/04/191308262/5049297322.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/11/04/191308262/5049297293.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/11/04/191308262/5049297320.jpg?rule=web_412x257}	{1b1e8c968e2e3424,231f5735f9cecec8,8000000d696c6773,f3ec1f312363e33f,364647b40c5fe1e4}
fotocasa:186944685	fotocasa	186944685	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-piscina-amueblado/186944685/d	https://static.fotocasa.es/images/ads/b8e431e8-12af-4578-9eb2-f4b9cddbae19?rule=web_412x257	CountryHouse en El Higuerón	CountryHouse	casa	f	\N	El Higuerón	\N	37.85738017142951	-4.872487419342497	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	135000	\N	95	2	\N	1	\N	\N	\N	incluido	buena	{+garaje,+piscina}	{}	141725	ITP 3,5 %	7600	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.693+01	\N	2026-12-03 18:45:38.693+01	0	\N	\N	\N	\N	Urban Real Estate	{https://static.fotocasa.es/images/ads/b8e431e8-12af-4578-9eb2-f4b9cddbae19?rule=web_412x257,https://static.fotocasa.es/images/ads/4797f9f1-6d31-4e72-a099-0af46b88cb30?rule=web_412x257,https://static.fotocasa.es/images/ads/817b254c-ed31-4d9a-9fad-e79f60c4cdf8?rule=web_412x257,https://static.fotocasa.es/images/ads/d62c6040-95f6-402b-b8dd-209ce322f96a?rule=web_412x257,https://static.fotocasa.es/images/ads/0ccdbe0d-dfd3-4a47-9d52-4e3fb462f539?rule=web_412x257}	{0192951d6c139ce8,0a79634f5e073f3f,c73f773e0c3dc199,1333580410604000,d631b3a70e0d0104}
fotocasa:191233526	fotocasa	191233526	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191233526/d	https://static.fotocasa.es/images/ads/0a38acf5-1043-4b28-b3f2-6277f8b1b343?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88656100059046	-4.773344909548426	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+azotea,+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.685+01	\N	2026-12-03 18:45:38.685+01	0	\N	\N	\N	\N	SANGO inmobiliaria	{https://static.fotocasa.es/images/ads/0a38acf5-1043-4b28-b3f2-6277f8b1b343?rule=web_412x257,https://static.fotocasa.es/images/ads/0959d536-40e8-4a5b-9a66-a045baa06440?rule=web_412x257,https://static.fotocasa.es/images/ads/d3690cfb-71d9-4d12-8f50-38c2e817739b?rule=web_412x257,https://static.fotocasa.es/images/ads/63498bad-20a2-4c21-a39f-1c897ec5ab3b?rule=web_412x257,https://static.fotocasa.es/images/ads/d6ecd1ef-72c9-43f5-adb4-a4217fe35024?rule=web_412x257}	{cc4c4c4cc203313f,0e17133333c38307,3373c7673c3c6484,8f4d07cc46060501,0c68c48808000007}
fotocasa:191559772	fotocasa	191559772	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20792789/191559772	https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257	Flat en El Higuerón	Flat	piso	t	\N	El Higuerón	\N	37.87956	-4.81995	Parque Azahara	{"Parque Azahara"}	coordenadas	199000	\N	90	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	223288	IVA 10 % + AJD	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.688+01	\N	2026-12-03 18:45:38.688+01	0	Insur Avora	\N	\N	\N	GRUPO INSUR	{https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257,https://static.fotocasa.es/images/ads/27ea59d2-6ecf-49ea-9e7b-0cfa461c4565?rule=web_412x257,https://static.fotocasa.es/images/ads/1e20db45-5a26-4ef0-9e81-a0ed8d699320?rule=web_412x257,https://static.fotocasa.es/images/ads/0374fdc2-13f1-4f77-9268-f5f44f2573ef?rule=web_412x257,https://static.fotocasa.es/images/ads/940d55f8-6d04-484a-88a3-9a53b71a76f4?rule=web_412x257}	\N
fotocasa:191461823	fotocasa	191461823	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/patio-amueblado/191461823/d	https://static.fotocasa.es/images/ads/312ddd33-7720-49f1-a112-314821c3fb62?rule=web_412x257	Flat en Viñuela - Rescatado	Flat	piso	f	\N	Viñuela - Rescatado	\N	37.88987867523074	-4.756126939846521	Cañero	{Cañero}	coordenadas	215300	\N	109	3	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+garaje,+piscina,+trastero,+patio}	{}	232371	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.698+01	\N	2026-12-03 18:45:38.698+01	0	\N	\N	\N	\N	Metro Cuadrado en Córdoba inmobiliaria	{https://static.fotocasa.es/images/ads/312ddd33-7720-49f1-a112-314821c3fb62?rule=web_412x257,https://static.fotocasa.es/images/ads/44bdf701-ff6e-45b5-a39b-03517eb3d909?rule=web_412x257,https://static.fotocasa.es/images/ads/97e328cd-2abd-4c5c-86dc-53463be86209?rule=web_412x257,https://static.fotocasa.es/images/ads/6c986e40-5ad5-410a-84de-845253aa2887?rule=web_412x257,https://static.fotocasa.es/images/ads/fa3eaf82-9743-4759-b31a-a0de8151c507?rule=web_412x257}	{772f2f1f5edc1e1f,070f0b0b0b0f0f0f,01c16161414141c1,1317171b2b4d0f0f,070f1b1b53c1999d}
fotocasa:165334258	fotocasa	165334258	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-trastero-patio-piscina-internet/165334258/d	https://static.fotocasa.es/images/ads/5b6dcf88-0cf5-4ac1-a22c-e606e70f65d9?rule=web_412x257	CountryHouse en El Higuerón	CountryHouse	casa	f	\N	El Higuerón	\N	37.8384717	-4.8827048	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	200000	\N	140	4	\N	2	\N	\N	\N	incluido	desconocido	{+patio,+jardin,+garaje,+trastero,+piscina}	{}	216000	ITP 7,0 %	21000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.703+01	\N	2026-12-03 18:45:38.703+01	0	\N	\N	\N	\N	Maria Pozuelo	{https://static.fotocasa.es/images/ads/5b6dcf88-0cf5-4ac1-a22c-e606e70f65d9?rule=web_412x257,https://static.fotocasa.es/images/ads/6e551f3e-5d28-4b97-860b-4b5145ae3f29?rule=web_412x257,https://static.fotocasa.es/images/ads/7702108f-5425-4eee-a916-c4eabdabcb1c?rule=web_412x257,https://static.fotocasa.es/images/ads/c43c887e-8fa9-44d7-98b5-9f1997062bd1?rule=web_412x257,https://static.fotocasa.es/images/ads/69cf60c7-e967-42a1-8ec6-68b89e088c62?rule=web_412x257}	{34b534766206a61f,fdf87c3f3b383248,01181c16141c5454,72717971989896d5,3818611323546ece}
fotocasa:190020532	fotocasa	190020532	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza-patio-amueblado/190020532/d	https://static.fotocasa.es/images/ads/19db55e6-42b7-44dd-a86e-21a44d5048e4?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.9232613953969	-4.651394462976283	Alcolea	{Alcolea}	coordenadas (pedanía)	98500	\N	156	3	\N	2	\N	\N	\N	incluido	actualizar	{+terraza,+garaje,+balcon,+patio}	{}	103947	ITP 3,5 %	39000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.706+01	\N	2026-12-03 18:45:38.706+01	0	\N	\N	\N	\N	Corduba Inmobiliaria	{https://static.fotocasa.es/images/ads/19db55e6-42b7-44dd-a86e-21a44d5048e4?rule=web_412x257,https://static.fotocasa.es/images/ads/27101fcc-b2d9-40f8-a4fb-49c294df1499?rule=web_412x257,https://static.fotocasa.es/images/ads/be5dfe2d-4725-48ff-a743-fce787d727ae?rule=web_412x257,https://static.fotocasa.es/images/ads/1cfa7b56-1db3-4fdd-87b9-8fc9327f4b13?rule=web_412x257,https://static.fotocasa.es/images/ads/bb9b3409-5582-4793-9932-12a182484a1d?rule=web_412x257}	{43697c6c44e46571,202e2d2d296df5f9,1894c3c6170bc3e8,cb8365e2cd67637b,47e684b773786233}
fotocasa:188545781	fotocasa	188545781	https://www.fotocasa.es/es/comprar/vivienda/cordoba/patio-no-amueblado/188545781/d	https://static.fotocasa.es/images/ads/a1f717d2-03df-439a-9c0c-5bb97e878a8d?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88539346172056	-4.774395951539608	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	150000	\N	90	3	\N	2	\N	\N	\N	mencionado	reformar	{+reformar,+patio,+garaje}	{}	157250	ITP 3,5 %	58500	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.711+01	\N	2026-12-03 18:45:38.711+01	0	\N	\N	\N	\N	INMOBILIARIA NEW HOUSE	{https://static.fotocasa.es/images/ads/a1f717d2-03df-439a-9c0c-5bb97e878a8d?rule=web_412x257,https://static.fotocasa.es/images/ads/d95e7234-b0ff-4e61-b2dd-a323927ad777?rule=web_412x257,https://static.fotocasa.es/images/ads/2eef1831-e87f-4064-9a4f-c5bb3201ca08?rule=web_412x257,https://static.fotocasa.es/images/ads/88433e1c-e64e-4f2c-891b-0b1fe7e06009?rule=web_412x257,https://static.fotocasa.es/images/ads/0f058511-a921-4b6b-914b-668fb7f38829?rule=web_412x257}	{9383839bb3c3c331,4f6d3133ade76f73,693123ed274faf33,1c0f0e0c0e2e2c4e,5e4e4e4e4e4d4d49}
fotocasa:182420802	fotocasa	182420802	https://www.fotocasa.es/es/comprar/vivienda/cordoba/parking-jardin-trastero-piscina/182420802/d	https://static.fotocasa.es/images/ads/d52fc7dc-de79-4a1a-a8e5-e7a3258b67c7?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.859182611811434	-4.855818518691002	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	195850	\N	170	5	\N	3	\N	\N	\N	incluido	buena	{+garaje,+jardin,+piscina,+trastero}	{}	211560	ITP 7,0 %	13600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.713+01	\N	2026-12-03 18:45:38.713+01	0	\N	\N	\N	\N	PARCESUR	{https://static.fotocasa.es/images/ads/d52fc7dc-de79-4a1a-a8e5-e7a3258b67c7?rule=web_412x257,https://static.fotocasa.es/images/ads/22211946-7e07-4ab7-acf9-b547384184b5?rule=web_412x257,https://static.fotocasa.es/images/ads/d7aba1a8-19e1-45f6-abe2-3a995aa3e90d?rule=web_412x257,https://static.fotocasa.es/images/ads/898fe63b-76f5-4ae8-9ead-63dca02eec79?rule=web_412x257,https://static.fotocasa.es/images/ads/908b5b13-5e7e-4d19-9098-98a4e6aaaeb0?rule=web_412x257}	{393c9cd8b3f81e06,0c49c2b92c7e7e3c,3b3b53f21e0f071b,d8dcdcd8d8d8d8dc,0d353dadad8d9f1f}
fotocasa:185821052	fotocasa	185821052	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking/185821052/d	https://static.fotocasa.es/images/ads/054e2d22-cba0-4868-9b97-06bad3db1609?rule=web_412x257	SemidetachedHouse en Sta. Marina - San Andrés - San Pablo - San Lorenzo	SemidetachedHouse	casa	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.883401208258306	-4.770367468347784	San Pedro	{"San Pedro"}	coordenadas	190000	\N	85	2	\N	2	\N	\N	\N	incluido	buena	{+garaje}	{}	205300	ITP 7,0 %	6800	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.716+01	\N	2026-12-03 18:45:38.716+01	0	\N	\N	\N	\N	INMOBILIARIA REYES Y ASOCIADOS SCA	{https://static.fotocasa.es/images/ads/054e2d22-cba0-4868-9b97-06bad3db1609?rule=web_412x257,https://static.fotocasa.es/images/ads/7a3334d4-e9a4-4b13-accc-17a26c389dbd?rule=web_412x257,https://static.fotocasa.es/images/ads/0967662f-2cb1-4155-a8d5-d1463775e064?rule=web_412x257,https://static.fotocasa.es/images/ads/a596c874-6676-4490-aab9-32a66d4b373a?rule=web_412x257,https://static.fotocasa.es/images/ads/ee3a130b-3c60-4899-aabb-b2db496719ae?rule=web_412x257}	{6578797b6b0b4f67,fefefc7df9e18505,989a988281830301,404044c0c4c68c83,382838b078d8c781}
fotocasa:182420909	fotocasa	182420909	https://www.fotocasa.es/es/comprar/vivienda/cordoba/parking-jardin-trastero-piscina/182420909/d	https://static.fotocasa.es/images/ads/06b68b8f-d539-4f27-ab9b-c32a1d61e674?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.86520793306757	-4.885066016715566	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	204500	\N	115	4	\N	3	\N	\N	\N	incluido	buena	{+garaje,+jardin,+piscina,+trastero}	{}	220815	ITP 7,0 %	9200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.718+01	\N	2026-12-03 18:45:38.718+01	0	\N	\N	\N	\N	PARCESUR	{https://static.fotocasa.es/images/ads/06b68b8f-d539-4f27-ab9b-c32a1d61e674?rule=web_412x257,https://static.fotocasa.es/images/ads/5f7d2789-29e4-43ad-b9f4-452c7c8158a6?rule=web_412x257,https://static.fotocasa.es/images/ads/cfa9ca3d-2162-4a78-8350-6d637de5fc1f?rule=web_412x257,https://static.fotocasa.es/images/ads/92bb6231-8003-4a42-97d8-80c5ca3cfb3c?rule=web_412x257,https://static.fotocasa.es/images/ads/ab4000ee-bb39-46d2-a7ab-6ef4e890d956?rule=web_412x257}	{13f4649481c4830a,c4dcd8918a561613,f17272682c28293b,fc3f8676dcc70d1f,8083848918838383}
fotocasa:189630284	fotocasa	189630284	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-trastero-patio/189630284/d	https://static.fotocasa.es/images/ads/3e2813b8-6e5c-4a24-87af-9a69c6663b4c?rule=web_412x257	GroundFloorWithGarden en El Brillante -El Naranjo - El Tablero	GroundFloorWithGarden	piso	f	\N	El Brillante -El Naranjo - El Tablero	\N	37.90859178795327	-4.777430936130878	El Naranjo	{"El Naranjo"}	coordenadas	135000	\N	100	2	\N	1	\N	\N	\N	incluido	desconocido	{+patio,+garaje,+trastero}	{}	141725	ITP 3,5 %	15000	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.519+01	\N	2026-12-03 18:45:38.519+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/3e2813b8-6e5c-4a24-87af-9a69c6663b4c?rule=web_412x257,https://static.fotocasa.es/images/ads/e70e006f-762d-4edd-8dd2-779d251d26cf?rule=web_412x257,https://static.fotocasa.es/images/ads/50a8b08b-b070-49b7-b4df-a345fc239560?rule=web_412x257,https://static.fotocasa.es/images/ads/0b3f0475-9681-40fc-ab9f-df9a2caf091e?rule=web_412x257,https://static.fotocasa.es/images/ads/a7fad4b9-da60-495a-8d97-6175014fbd3f?rule=web_412x257}	{1f1337676737133d,0307634307274f07,30323206069ef7d7,98f0b1babbb9b3fd,368c8c8e8cac8e82}
fotocasa:191154610	fotocasa	191154610	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/calefaccion-parking-jardin-terraza-trastero-ascensor-piscina-amueblado/191154610/d	https://static.fotocasa.es/images/anuncio/2026/10/20/191154610/5051428398.jpg?rule=web_412x257	Apartment en Ciudad Jardín - Zoco	Apartment	piso	f	\N	Ciudad Jardín - Zoco	\N	37.88276554620412	-4.790991432448753	Ciudad Jardín	{"Ciudad Jardín"}	coordenadas	110000	\N	110	3	\N	2	\N	\N	1	incluido	desconocido	{+terraza,+jardin,+garaje,+trastero,+piscina}	{}	115850	ITP 3,5 %	16500	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.721+01	\N	2026-12-03 18:45:38.721+01	0	\N	\N	\N	\N	Particular	{https://static.fotocasa.es/images/anuncio/2026/10/20/191154610/5051428398.jpg?rule=web_412x257}	{83b4759eaeb7331c}
fotocasa:191432838	fotocasa	191432838	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-terraza-ascensor/191432838/d	https://static.fotocasa.es/images/ads/75e65743-aa5a-4c57-a1cf-00337016f7f7?rule=web_412x257	Flat en Fátima - Levante	Flat	piso	f	\N	Fátima - Levante	\N	37.899390532930134	-4.762925983053421	Fátima	{Fátima}	coordenadas	215000	\N	110	4	\N	2	\N	\N	1	mencionado	reformado	{+reformado,+terraza,+garaje}	{}	232050	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.724+01	\N	2026-12-03 18:45:38.724+01	0	\N	\N	\N	\N	Urus Capital Group	{https://static.fotocasa.es/images/ads/75e65743-aa5a-4c57-a1cf-00337016f7f7?rule=web_412x257,https://static.fotocasa.es/images/ads/fe3d11c3-1f9e-47f1-b3ba-2feebd82c771?rule=web_412x257,https://static.fotocasa.es/images/ads/58375131-7356-4f84-8305-ebb6e69c6441?rule=web_412x257,https://static.fotocasa.es/images/ads/aba1ac68-c625-4424-b62b-e155037f42ca?rule=web_412x257,https://static.fotocasa.es/images/ads/999d8233-257c-471e-9028-20eab1ee90e1?rule=web_412x257}	{2127e1e7e5c0c100,3f0d7e6e0e2c3efe,1ec454d4d3f0ac7c,877c35f7773cbbb3,efd6567e2eae0c0c}
fotocasa:191544007	fotocasa	191544007	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/191544007/d	https://static.fotocasa.es/images/ads/148cc9af-a50f-49a4-8d52-d23030f87635?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.7355356984365	-4.636214140442012	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+azotea,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.675+01	\N	2026-12-03 18:45:38.675+01	0	\N	\N	\N	\N	SANGO inmobiliaria	{https://static.fotocasa.es/images/ads/148cc9af-a50f-49a4-8d52-d23030f87635?rule=web_412x257,https://static.fotocasa.es/images/ads/b14fb96c-3787-4794-bb56-5c7578cdb96b?rule=web_412x257,https://static.fotocasa.es/images/ads/e24450b7-12da-4bc9-b7d2-d15ebabb09c5?rule=web_412x257,https://static.fotocasa.es/images/ads/98c235e7-b75a-47fd-87c6-754a5a46899f?rule=web_412x257,https://static.fotocasa.es/images/ads/cff97aba-35d8-45e4-a967-20a799c3517a?rule=web_412x257}	{0983d23b50c88223,3e3c2e342e29393d,999a938bcb265e9b,7e7d8cecdcfbf9fe,c464652d355ce5e1}
fotocasa:189097150	fotocasa	189097150	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza-no-amueblado/189097150/d	https://static.fotocasa.es/images/ads/e848385b-444f-4d20-922b-8fd640ebe17e?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.734349384753635	-4.632848583648173	\N	{}	coordenadas fuera de barrio	190000	\N	298	5	\N	5	\N	\N	\N	incluido	buena	{+terraza,+garaje,+balcon}	{}	205300	ITP 7,0 %	23840	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.726+01	\N	2026-12-03 18:45:38.726+01	0	\N	\N	\N	\N	Inmoverse	{https://static.fotocasa.es/images/ads/e848385b-444f-4d20-922b-8fd640ebe17e?rule=web_412x257,https://static.fotocasa.es/images/ads/8446e084-d618-47bf-b5a9-e56e564c9f71?rule=web_412x257,https://static.fotocasa.es/images/ads/bee2b819-beaf-4bcf-81cb-66dae23bf327?rule=web_412x257,https://static.fotocasa.es/images/ads/a0e9350a-b978-47ab-9947-dde03efc48ea?rule=web_412x257,https://static.fotocasa.es/images/ads/a7f56acd-e2f5-4a54-a6aa-dfc3910454cf?rule=web_412x257}	{179647e3f286b687,e9e1cba869e9e868,37123b292b3b3f3f,6060b1a1b1717161,9e5cd9d9dd5d5cdc}
fotocasa:187602515	fotocasa	187602515	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-jardin-patio-piscina-amueblado/187602515/d	https://static.fotocasa.es/images/ads/a55abe97-2de8-416c-bf7f-1e9146c386aa?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.870153409058595	-4.870899411771662	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	189000	\N	137	3	\N	2	\N	\N	\N	incluido	buena	{+garaje,+piscina,+patio,+jardin}	{}	204230	ITP 7,0 %	10960	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.732+01	\N	2026-12-03 18:45:38.732+01	0	\N	\N	\N	\N	InmayRafa	{https://static.fotocasa.es/images/ads/a55abe97-2de8-416c-bf7f-1e9146c386aa?rule=web_412x257,https://static.fotocasa.es/images/ads/9360b155-87c7-48de-9284-ed2279f698d2?rule=web_412x257,https://static.fotocasa.es/images/ads/fdde0e77-f063-4231-8b31-b5bef3cc65fd?rule=web_412x257,https://static.fotocasa.es/images/ads/8167b225-f681-4686-a901-530174e8a735?rule=web_412x257,https://static.fotocasa.es/images/ads/57bb9a75-a0c3-4860-82a5-709263fbe12e?rule=web_412x257}	{c14100c181c0e13f,ccf0f0f0d0d0f0f0,6e3f1b3bf1b96f67,727173c18f21130b,1818181806828b81}
fotocasa:189024830	fotocasa	189024830	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-jardin-piscina-amueblado/189024830/d	https://static.fotocasa.es/images/ads/720809dc-dea5-4b87-8399-565915a2e66b?rule=web_412x257	House_Chalet en Las Jaras	House_Chalet	casa	f	\N	Las Jaras	\N	37.92633924680647	-4.864257512200383	\N	{}	coordenadas fuera de barrio	199000	\N	180	6	\N	2	\N	\N	\N	incluido	buena	{+garaje,+jardin,+piscina}	{}	214930	ITP 7,0 %	14400	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.735+01	\N	2026-12-03 18:45:38.735+01	0	\N	\N	\N	\N	InmayRafa	{https://static.fotocasa.es/images/ads/720809dc-dea5-4b87-8399-565915a2e66b?rule=web_412x257,https://static.fotocasa.es/images/ads/b894024b-a575-4532-9865-d8488fca43d7?rule=web_412x257,https://static.fotocasa.es/images/ads/165e15b5-37e5-4e26-aa5c-7de48a3b364e?rule=web_412x257,https://static.fotocasa.es/images/ads/10fc874b-3bdb-4b4c-ae38-b3cd5ae7a790?rule=web_412x257,https://static.fotocasa.es/images/ads/7194c4d9-3718-4071-b6dc-c44b3fbf5824?rule=web_412x257}	{8f6a240cba9bd99e,98c9cf81d965390b,8687e79f9f8e8f0f,064e0617073fdf97,3f1707a5a5a18dbd}
fotocasa:186974823	fotocasa	186974823	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza-trastero-zona-comunitaria-piscina-amueblado-piscina/186974823/d	https://static.fotocasa.es/images/ads/92908b92-893a-4b7b-b489-cbe930408769?rule=web_412x257	House_Chalet en Las Jaras	House_Chalet	casa	f	\N	Las Jaras	\N	37.96554282654432	-4.839377449299463	\N	{}	coordenadas fuera de barrio	195000	\N	84	3	\N	2	\N	\N	\N	incluido	desconocido	{+jardin,+piscina,+trastero,+terraza,+garaje}	{}	210650	ITP 7,0 %	12600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.738+01	\N	2026-12-03 18:45:38.738+01	0	\N	\N	\N	\N	Casabel inmobiliaria	{https://static.fotocasa.es/images/ads/92908b92-893a-4b7b-b489-cbe930408769?rule=web_412x257,https://static.fotocasa.es/images/ads/3f558206-d3de-4488-a2c5-998c82342766?rule=web_412x257,https://static.fotocasa.es/images/ads/32500f57-05e5-4a6a-81fc-4326c660a909?rule=web_412x257,https://static.fotocasa.es/images/ads/7502702a-cd1c-4edb-9a21-f49102360a35?rule=web_412x257,https://static.fotocasa.es/images/ads/4e4a9be5-18cd-4fb0-9c81-f60b5dd46fde?rule=web_412x257}	{73333b0b27255c59,5f0d0d1d195dde8f,86cedfcfd1ce891c,b444658163696723,3931292969a1e041}
fotocasa:189993511	fotocasa	189993511	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-jardin-piscina-amueblado/189993511/d	https://static.fotocasa.es/images/ads/66965299-b1ae-4b93-a9d5-a4bf0a29e564?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.86460171937717	-4.879821390909378	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	153000	\N	75	3	\N	2	\N	\N	\N	incluido	desconocido	{+jardin,+piscina,+trastero,+garaje}	{}	165710	ITP 7,0 %	11250	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.74+01	\N	2026-12-03 18:45:38.74+01	0	\N	\N	\N	\N	InmayRafa	{https://static.fotocasa.es/images/ads/66965299-b1ae-4b93-a9d5-a4bf0a29e564?rule=web_412x257,https://static.fotocasa.es/images/ads/aaf4fce5-2698-4d26-a27a-d6d040129aa5?rule=web_412x257,https://static.fotocasa.es/images/ads/424309a1-e099-476c-a4d8-a7edf805435d?rule=web_412x257,https://static.fotocasa.es/images/ads/5b37336e-5924-450c-aeb3-b2f17a0899d2?rule=web_412x257,https://static.fotocasa.es/images/ads/6c61af48-3bb0-4134-97ec-ae0435dfe571?rule=web_412x257}	{cecec98e18ec8e5e,2323070fe02f0e07,c3d3434b62d37343,f03cd3f3d39b9313,01c086f27270b371}
fotocasa:165334113	fotocasa	165334113	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-trastero-piscina-internet/165334113/d	https://static.fotocasa.es/images/ads/136acd6e-eb35-4c23-92a5-0bf526af0294?rule=web_412x257	CountryHouse en El Higuerón	CountryHouse	casa	f	\N	El Higuerón	\N	37.8381696	-4.8849788	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	200000	\N	140	4	\N	2	\N	\N	\N	incluido	desconocido	{+piscina,+trastero,+jardin,+garaje}	{}	216000	ITP 7,0 %	21000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.695+01	\N	2026-12-03 18:45:38.695+01	0	\N	\N	\N	\N	Maria Pozuelo	{https://static.fotocasa.es/images/ads/136acd6e-eb35-4c23-92a5-0bf526af0294?rule=web_412x257,https://static.fotocasa.es/images/ads/285e03ec-94f7-41c3-851f-4e9c4eb29808?rule=web_412x257,https://static.fotocasa.es/images/ads/1bfe6815-1a08-4a95-8c79-dc569a5a6158?rule=web_412x257,https://static.fotocasa.es/images/ads/2bd3eb09-59fe-42ae-a3d6-64d0896d4d78?rule=web_412x257,https://static.fotocasa.es/images/ads/b4ef17f7-acda-4bac-b0c4-2aeb51527e5a?rule=web_412x257}	{d9f4f0f4d4d0d8f8,72717971989896d5,2f33737377776525,f8f0e1f13bfbf6dc,444878f0d0c4c4da}
fotocasa:191233935	fotocasa	191233935	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191233935/d	https://static.fotocasa.es/images/ads/1ad75918-7ab4-4b9e-b830-7ad588b18fc2?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88658359564726	-4.773346596085685	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+azotea,+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.746+01	\N	2026-12-03 18:45:38.746+01	0	\N	\N	\N	\N	MAR REAL ESTATE CORDOBA	{https://static.fotocasa.es/images/ads/1ad75918-7ab4-4b9e-b830-7ad588b18fc2?rule=web_412x257,https://static.fotocasa.es/images/ads/1b36f480-876b-412e-8a6b-05aadcf8e60f?rule=web_412x257,https://static.fotocasa.es/images/ads/f1eae67d-8c3c-43bb-be63-47e8d6beac96?rule=web_412x257,https://static.fotocasa.es/images/ads/a26c1ac6-79fa-4e3f-9e52-c7afc45ee402?rule=web_412x257,https://static.fotocasa.es/images/ads/10c0387b-f769-4a6a-a7c1-908ccf33aa1d?rule=web_412x257}	{cc4c4c4cc203313f,0e17133333c38307,3373c7673c3c6484,8f4d07cc46060501,0c68c48808000007}
fotocasa:163762516	fotocasa	163762516	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-jardin-terraza-trastero-patio-piscina/163762516/d	https://static.fotocasa.es/images/ads/97b7d7a3-427f-4bee-aa02-93a9faa81199?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.83430427825691	-4.84857833938267	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	190000	\N	245	4	\N	3	\N	\N	\N	incluido	reformado	{+terraza,+piscina,+trastero,+balcon,+patio,+jardin,+garaje}	{}	205300	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.749+01	\N	2026-12-03 18:45:38.749+01	0	\N	\N	\N	\N	Inmobiliaria Barin	{https://static.fotocasa.es/images/ads/97b7d7a3-427f-4bee-aa02-93a9faa81199?rule=web_412x257,https://static.fotocasa.es/images/ads/8cc18b41-7b56-4aac-b610-47819d0f388f?rule=web_412x257,https://static.fotocasa.es/images/ads/80366290-902f-4e7b-84bc-660eaa0183ce?rule=web_412x257,https://static.fotocasa.es/images/ads/cdd81e17-54b5-45c5-b4ed-55fe768185a4?rule=web_412x257,https://static.fotocasa.es/images/ads/38c3484c-3e60-4f87-9855-eca68909a504?rule=web_412x257}	{c0d09a4c1c1d1996,c63dc5d91979b9a7,fe1d59dbdb99d5c7,ce9189c291c1880d,1c474444444448cc}
fotocasa:191233973	fotocasa	191233973	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-amueblado/191233973/d	https://static.fotocasa.es/images/ads/56ee81c3-303d-41b4-a2e2-077ef3aedce9?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88654047577082	-4.773111071561956	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	incluido	buena	{+azotea,+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.751+01	\N	2026-12-03 18:45:38.751+01	0	\N	\N	\N	\N	BLUE INMOBILIARIA	{https://static.fotocasa.es/images/ads/56ee81c3-303d-41b4-a2e2-077ef3aedce9?rule=web_412x257,https://static.fotocasa.es/images/ads/16c29bb2-421b-4f25-9f9e-a21a8ededd6a?rule=web_412x257,https://static.fotocasa.es/images/ads/527fd8c2-2aed-47a9-955c-09129976985f?rule=web_412x257,https://static.fotocasa.es/images/ads/0e72c516-2130-4541-ab3f-557d252704ff?rule=web_412x257,https://static.fotocasa.es/images/ads/586b32e1-045a-4d8d-8b09-a7f700af3faa?rule=web_412x257}	{8787cf4787878fc7,0e17133333c38307,cc4c4c4cc203313f,3373c7673c3c6484,8f4d07cc46060501}
fotocasa:191067861	fotocasa	191067861	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking-terraza/191067861/d	https://static.fotocasa.es/images/ads/9f41cf36-ce5b-41ab-8a60-0279573a48fb?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.89584991831001	-4.786484092563011	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	199800	\N	120	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	215786	ITP 7,0 %	9600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.753+01	\N	2026-12-03 18:45:38.753+01	0	\N	\N	\N	\N	LA HONTANILLA	{https://static.fotocasa.es/images/ads/9f41cf36-ce5b-41ab-8a60-0279573a48fb?rule=web_412x257,https://static.fotocasa.es/images/ads/295804dd-0f59-48c7-8678-b92f632b0a60?rule=web_412x257,https://static.fotocasa.es/images/ads/38544186-ad0b-46cb-bb6e-846626348855?rule=web_412x257,https://static.fotocasa.es/images/ads/4c0438cc-3433-440e-8ddc-eb95644288a6?rule=web_412x257,https://static.fotocasa.es/images/ads/718ed65b-3d46-4879-b27e-1103ae478344?rule=web_412x257}	{07141d17971b1c1e,4e6554a5a726a75f,63ae0e4e0c4d0f2f,3333337393a32323,6f1b1f7fe7cfe190}
fotocasa:188495915	fotocasa	188495915	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/el-higueron/188495915/d	https://static.fotocasa.es/images/ads/82696626-29fd-4f0b-bf40-f124a51e5282?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.84635841364167	-4.883306931092061	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	183600	\N	320	6	\N	3	\N	\N	\N	mencionado	buena	{+terraza,+balcon,+garaje,+piscina,+trastero}	{}	198452	ITP 7,0 %	25600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.701+01	\N	2026-12-03 18:45:38.701+01	0	\N	\N	\N	\N	INMOBILIARIA NOGUER	{https://static.fotocasa.es/images/ads/82696626-29fd-4f0b-bf40-f124a51e5282?rule=web_412x257,https://static.fotocasa.es/images/ads/a78ebf66-aba1-4bd7-ae93-2d4a1493990c?rule=web_412x257,https://static.fotocasa.es/images/ads/6db6dfd8-119b-4d54-aaf8-c61a654d214d?rule=web_412x257,https://static.fotocasa.es/images/ads/10b474bb-8421-48d4-8bda-1ebfb719d5fb?rule=web_412x257,https://static.fotocasa.es/images/ads/2ac01452-6e51-4787-8d80-462364610928?rule=web_412x257}	{b9280b1347470907,790c7886ac2c1b0f,061b138393860a03,3d3d3d7d3d2d3da5,4307070714100808}
fotocasa:190956289	fotocasa	190956289	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-piscina/190956289/d	https://static.fotocasa.es/images/ads/891916b6-1887-443b-910e-7a4e344fe5ae?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.862741421863994	-4.7819303819522005	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	75000	\N	83	3	\N	2	\N	\N	\N	incluido	reformar	{vpo,+reformar,+terraza,+piscina,+garaje}	{vpo}	79625	ITP 3,5 %	53950	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.759+01	\N	2026-12-03 18:45:38.759+01	0	\N	\N	\N	\N	IKESA	{https://static.fotocasa.es/images/ads/891916b6-1887-443b-910e-7a4e344fe5ae?rule=web_412x257,https://static.fotocasa.es/images/ads/537551c6-6036-4558-83da-75522998508a?rule=web_412x257,https://static.fotocasa.es/images/ads/90ad6b74-cdb3-4f6e-aab3-2c9acd5a5d19?rule=web_412x257,https://static.fotocasa.es/images/ads/5225c2d6-2a40-4159-b943-212377eb48ce?rule=web_412x257,https://static.fotocasa.es/images/ads/f0e21642-d521-4323-bee3-b6d3befddb70?rule=web_412x257}	{071707014b4bcbe1,943c3c3939393c38,0f8b8b47673f1f3f,272f2d2d2dadada8,dcd9d9f9d999b919}
fotocasa:190375540	fotocasa	190375540	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-trastero-patio-piscina/190375540/d	https://static.fotocasa.es/images/ads/aa7a2e90-7185-4a95-b960-528512c2e45c?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.8463867	-4.8811157	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	135000	\N	130	3	\N	2	\N	\N	\N	incluido	desconocido	{+patio,+piscina,+jardin,+garaje,+trastero}	{}	141725	ITP 3,5 %	19500	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.761+01	\N	2026-12-03 18:45:38.761+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/aa7a2e90-7185-4a95-b960-528512c2e45c?rule=web_412x257,https://static.fotocasa.es/images/ads/0f6a04a6-ddce-42fb-a4a7-eafa6c4ec4a8?rule=web_412x257,https://static.fotocasa.es/images/ads/5bc7ecaa-2929-4429-81ad-8ad1261eb5b9?rule=web_412x257,https://static.fotocasa.es/images/ads/b20c2c91-7b3a-408d-a9cd-1ea2003f092c?rule=web_412x257,https://static.fotocasa.es/images/ads/f76a0bff-4855-427a-9dfa-448b6f8e8e3f?rule=web_412x257}	{082989681237c3ff,2b5ed9f9fa02f09c,33781d0d1c7ac61f,dfddcab4f0b11b3f,797b7b7121050f0f}
fotocasa:191531680	fotocasa	191531680	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191531680/d	https://static.fotocasa.es/images/ads/f6b9d9cd-ba1f-4cb1-bc70-2e79e6f4bb62?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88668485659707	-4.7734321526525445	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+azotea,+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.764+01	\N	2026-12-03 18:45:38.764+01	0	\N	\N	\N	\N	INMOCODIX SOLUCIONES INMOBILIARIAS 	{https://static.fotocasa.es/images/ads/f6b9d9cd-ba1f-4cb1-bc70-2e79e6f4bb62?rule=web_412x257,https://static.fotocasa.es/images/ads/d89522af-295d-4be0-b2df-f4525928dec9?rule=web_412x257,https://static.fotocasa.es/images/ads/ae857327-ea04-499d-8a9d-88a01a785cee?rule=web_412x257,https://static.fotocasa.es/images/ads/40fbc93a-1a37-403c-977a-c18f9a303a65?rule=web_412x257,https://static.fotocasa.es/images/ads/3a31ed88-e3ea-43c9-ac5c-c72036d989fb?rule=web_412x257}	{6ae2e369694c4c26,0e17133333c38307,cc4c4c4cc203313f,3373c7673c3c6484,8f4d07cc46060501}
fotocasa:191233850	fotocasa	191233850	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191233850/d	https://static.fotocasa.es/images/ads/23ca6a37-60a8-4fb8-8dac-0d6cbdbecd21?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88648820977175	-4.773492593390232	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+azotea,+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.767+01	\N	2026-12-03 18:45:38.767+01	0	\N	\N	\N	\N	INMOBILIARIA CALIFAL	{https://static.fotocasa.es/images/ads/23ca6a37-60a8-4fb8-8dac-0d6cbdbecd21?rule=web_412x257,https://static.fotocasa.es/images/ads/e2640c66-1b01-43ce-96e6-22c9f0a16144?rule=web_412x257,https://static.fotocasa.es/images/ads/195d94e6-8e23-42d4-b75c-b50cd57ca730?rule=web_412x257,https://static.fotocasa.es/images/ads/b17a6119-854e-4416-9da0-eef88038d038?rule=web_412x257,https://static.fotocasa.es/images/ads/98ed65d1-4599-44a7-bd69-2df4ec6a17f8?rule=web_412x257}	{0e17133333c38307,cc4c4c4cc203313f,3373c7673c3c6484,8f4d07cc46060501,0c68c48808000007}
fotocasa:189474877	fotocasa	189474877	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-jardin-terraza-trastero-patio-piscina-amueblado/189474877/d	https://static.fotocasa.es/images/ads/fea90cc9-748f-408b-99bd-0c2d4b08cefa?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.881461004130784	-4.707049503674665	Alcolea	{Alcolea}	coordenadas fuera de barrio	204000	\N	115	3	\N	3	\N	\N	\N	incluido	buena	{+terraza,+jardin,+piscina,+trastero,+balcon,+patio,+garaje}	{}	220280	ITP 7,0 %	9200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.708+01	\N	2026-12-03 18:45:38.708+01	0	\N	\N	\N	\N	Corduba Inmobiliaria	{https://static.fotocasa.es/images/ads/fea90cc9-748f-408b-99bd-0c2d4b08cefa?rule=web_412x257,https://static.fotocasa.es/images/ads/78e7f79e-5364-4159-b233-bea06b3884c4?rule=web_412x257,https://static.fotocasa.es/images/ads/e7cb7a26-2a90-4c1f-a906-ce8b2e987c0c?rule=web_412x257,https://static.fotocasa.es/images/ads/84808ccb-9848-43e2-9acf-b3c37ce3d3aa?rule=web_412x257,https://static.fotocasa.es/images/ads/111aeeab-1e4e-476d-81b6-cf6bebd6394e?rule=web_412x257}	{e18c981d1f9fbbf9,260c108265252d87,0b08cc1c30838100,4c3d3edb0986b7e6,64438685c7c647d7}
fotocasa:191368816	fotocasa	191368816	https://www.fotocasa.es/es/comprar/vivienda/cordoba/parking-ascensor-patio/191368816/d	https://static.fotocasa.es/images/ads/3363fc05-ef8d-434a-820f-45025c61547d?rule=web_412x257	Flat en Viñuela - Rescatado	Flat	piso	f	\N	Viñuela - Rescatado	\N	37.89066277718044	-4.762680251663205	Viñuela-Rescatado	{Viñuela-Rescatado}	coordenadas	198000	\N	78	3	\N	2	\N	\N	1	incluido	buena	{+garaje,+patio}	{}	213860	ITP 7,0 %	6240	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.773+01	\N	2026-12-03 18:45:38.773+01	0	\N	\N	\N	\N	CASA DE ANDALUCIA	{https://static.fotocasa.es/images/ads/3363fc05-ef8d-434a-820f-45025c61547d?rule=web_412x257,https://static.fotocasa.es/images/ads/deb4f64b-a6e3-4561-97d8-5ed1be2462c0?rule=web_412x257,https://static.fotocasa.es/images/ads/f3d189ed-469b-4c33-8bee-d5e9415e2357?rule=web_412x257,https://static.fotocasa.es/images/ads/bcc96f30-708a-44a2-842e-dd7865b6e2a8?rule=web_412x257,https://static.fotocasa.es/images/ads/f992a0b2-088b-412a-bd08-3bb9cf2e8ca2?rule=web_412x257}	{296a48ccc87a5e1f,9f8f9f9ebeb66f0f,b1b3b7b797878f8f,7874585c64701c1c,1f9e1e0e24321919}
fotocasa:190372374	fotocasa	190372374	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-terraza-ascensor-amueblado/190372374/d	https://static.fotocasa.es/images/ads/8f58f598-d236-4bd7-983c-01350b179f5f?rule=web_412x257	Flat en Fátima - Levante	Flat	piso	f	\N	Fátima - Levante	\N	37.90070286602488	-4.757869784017343	Fátima	{Fátima}	coordenadas	214000	\N	93	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+balcon}	{}	230980	ITP 7,0 %	7440	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.775+01	\N	2026-12-03 18:45:38.775+01	0	\N	\N	\N	\N	Corduba Inmobiliaria	{https://static.fotocasa.es/images/ads/8f58f598-d236-4bd7-983c-01350b179f5f?rule=web_412x257,https://static.fotocasa.es/images/ads/4441cac6-044d-46c6-83fb-be9889f94102?rule=web_412x257,https://static.fotocasa.es/images/ads/cfd87fc5-8a32-4fcc-b544-fcad3ea62272?rule=web_412x257,https://static.fotocasa.es/images/ads/597faac0-b413-4de7-8d83-08125a98d3d9?rule=web_412x257,https://static.fotocasa.es/images/ads/4c70b131-a4ef-493e-a0fe-14861018d047?rule=web_412x257}	{c7c7c3c3c7474706,115151533363635b,98191c9c9c8a9ab9,3434397971717179,8393abcbe3938fbb}
fotocasa:191233646	fotocasa	191233646	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191233646/d	https://static.fotocasa.es/images/ads/fec2a43e-ba62-4548-80da-19c04ce00258?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.884885912055935	-4.774693629478544	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+azotea,+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.778+01	\N	2026-12-03 18:45:38.778+01	0	\N	\N	\N	\N	NAVISUR	{https://static.fotocasa.es/images/ads/fec2a43e-ba62-4548-80da-19c04ce00258?rule=web_412x257,https://static.fotocasa.es/images/ads/91074b6c-f428-48f8-be4c-a95d8637730b?rule=web_412x257,https://static.fotocasa.es/images/ads/2583a7b3-f686-422d-9c5c-e7a441961e20?rule=web_412x257,https://static.fotocasa.es/images/ads/159fc884-2380-4099-941d-4d09750ac4bf?rule=web_412x257,https://static.fotocasa.es/images/ads/a14470b2-fdae-4ed9-9594-eb2287126b7c?rule=web_412x257}	{0e17133333c38307,cc4c4c4cc203313f,3373c7673c3c6484,8f4d07cc46060501,0c68c48808000007}
fotocasa:182419675	fotocasa	182419675	https://www.fotocasa.es/es/comprar/vivienda/cordoba/terraza-trastero/182419675/d	https://static.fotocasa.es/images/ads/1188f1eb-8b33-4089-982d-4d239f69daad?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.8387274063926	-4.885130212025415	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	123000	\N	205	4	\N	3	\N	\N	\N	mencionado	buena	{+azotea,+garaje,+trastero,+terraza}	{}	129305	ITP 3,5 %	16400	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.781+01	\N	2026-12-03 18:45:38.781+01	0	\N	\N	\N	\N	PARCESUR	{https://static.fotocasa.es/images/ads/1188f1eb-8b33-4089-982d-4d239f69daad?rule=web_412x257,https://static.fotocasa.es/images/ads/abea3d6c-0211-4ca4-9e19-37948933880c?rule=web_412x257,https://static.fotocasa.es/images/ads/206fc9f9-266c-43bd-8011-3e755a2880cd?rule=web_412x257,https://static.fotocasa.es/images/ads/d7584668-da5b-4cf6-8c41-0633a2c6170d?rule=web_412x257,https://static.fotocasa.es/images/ads/9abad84b-06e6-40ee-84f2-eec15875a3d2?rule=web_412x257}	{f3e2c6c6662698fc,7bc30706c6c48425,1e24a4829060c804,23239322c3c88898,3633decff6dcbef8}
fotocasa:190281279	fotocasa	190281279	https://www.fotocasa.es/es/comprar/vivienda/cordoba/huerta-de-la-reina-trassierra/190281279/d	https://static.fotocasa.es/images/ads/9ca81884-22c0-4f67-ba51-32e158af5178?rule=web_412x257	GroundFloorWithGarden en Huerta de la Reina - Trassierra	GroundFloorWithGarden	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.894058246944134	-4.788158592993396	Moreras	{Moreras}	coordenadas	195000	\N	115	4	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+terraza,+garaje,+trastero}	{}	210650	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.729+01	\N	2026-12-03 18:45:38.729+01	0	\N	\N	\N	\N	GARANTY HOME	{https://static.fotocasa.es/images/ads/9ca81884-22c0-4f67-ba51-32e158af5178?rule=web_412x257,https://static.fotocasa.es/images/ads/bd7b3a38-5405-4514-835c-39457247fefc?rule=web_412x257,https://static.fotocasa.es/images/ads/5dece7ae-f132-4f9b-83e5-7e0f8635ad92?rule=web_412x257,https://static.fotocasa.es/images/ads/76eeb909-6e47-4e5c-ac16-507ada283b8a?rule=web_412x257,https://static.fotocasa.es/images/ads/edbe4894-9e9b-47dc-b077-881e935bcc83?rule=web_412x257}	{7d75755545595d75,3535751f1f1f393d,0646dc989999191d,2f2f3d3d3d36383c,181818889818190d}
fotocasa:190403710	fotocasa	190403710	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-jardin-terraza-trastero-patio-piscina-amueblado-internet/190403710/d	https://static.fotocasa.es/images/ads/aa77430a-cbe2-4c0d-afd1-3b3cb4b8679e?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.85493570353967	-4.901521460732087	Villarubia	{Villarubia}	coordenadas (pedanía)	180000	\N	166	5	\N	2	\N	\N	\N	incluido	buena	{+patio,+garaje,+jardin,+piscina,+trastero,+terraza}	{}	194600	ITP 7,0 %	13280	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.786+01	\N	2026-12-03 18:45:38.786+01	0	\N	\N	\N	\N	Gestiones JSA	{https://static.fotocasa.es/images/ads/aa77430a-cbe2-4c0d-afd1-3b3cb4b8679e?rule=web_412x257,https://static.fotocasa.es/images/ads/94fbe7e6-dec6-4c1b-b369-70078076e7ac?rule=web_412x257,https://static.fotocasa.es/images/ads/b5f43216-41a7-4b10-80c9-78c193efba76?rule=web_412x257,https://static.fotocasa.es/images/ads/998516ec-8c61-4251-bfd7-66e8f0e0c3ab?rule=web_412x257,https://static.fotocasa.es/images/ads/b608c5ea-ea34-4b8c-99ba-fb1210d48137?rule=web_412x257}	{8e8eac66a6ce2f6f,7f98981d19191979,e9e1e1e1e1e1f0d2,fb7797dac7c3e1b2,4848cc8aab9e9b98}
fotocasa:189616959	fotocasa	189616959	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-ascensor-patio-amueblado/189616959/d	https://static.fotocasa.es/images/ads/6f1592ba-c222-40b5-8a78-18e5c34c15be?rule=web_412x257	Flat en Santa Rosa - Valdeolleros	Flat	piso	f	\N	Santa Rosa - Valdeolleros	\N	37.896048129436004	-4.774017173581045	Valdeolleros	{Valdeolleros}	coordenadas	179000	\N	108	3	\N	2	\N	\N	1	mencionado	buena	{+patio,+garaje}	{}	193530	ITP 7,0 %	8640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.789+01	\N	2026-12-03 18:45:38.789+01	0	\N	\N	\N	\N	INMOBILIARIA CONCEPCIÓN	{https://static.fotocasa.es/images/ads/6f1592ba-c222-40b5-8a78-18e5c34c15be?rule=web_412x257,https://static.fotocasa.es/images/ads/aec83cd2-d6b9-4580-9bb2-39e73aa3fcd0?rule=web_412x257,https://static.fotocasa.es/images/ads/a2175953-a7b6-44b9-b3c9-aaf858212116?rule=web_412x257,https://static.fotocasa.es/images/ads/d10a3108-fde6-473f-bef0-f23c2fb45c90?rule=web_412x257,https://static.fotocasa.es/images/ads/934528ac-fd90-4713-b2af-b8502a6578be?rule=web_412x257}	{19191919590d0d1f,e6e66eed6e664c65,b9f8c84ed46c4c84,9111918fa1b32109,c3c353c1470706c3}
fotocasa:188004713	fotocasa	188004713	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-piscina-amueblado/188004713/d	https://static.fotocasa.es/images/ads/3011d739-da98-4d35-9618-15ce4c24aaf0?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.87687110923299	-4.839141591610458	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	205000	\N	120	4	\N	2	\N	\N	\N	incluido	buena	{+azotea,+piscina,+trastero,+jardin,+garaje}	{}	221350	ITP 7,0 %	9600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.792+01	\N	2026-12-03 18:45:38.792+01	0	\N	\N	\N	\N	InmayRafa	{https://static.fotocasa.es/images/ads/3011d739-da98-4d35-9618-15ce4c24aaf0?rule=web_412x257,https://static.fotocasa.es/images/ads/e85f715d-8045-4229-a615-fc76c19d3e31?rule=web_412x257,https://static.fotocasa.es/images/ads/ffa0126b-1454-49c3-9720-3dfb8cdb44a6?rule=web_412x257,https://static.fotocasa.es/images/ads/771c08d8-1023-494f-9c4b-90963487ce1e?rule=web_412x257,https://static.fotocasa.es/images/ads/afc73476-4892-437f-9292-76e84d9cc6b9?rule=web_412x257}	{8f9f387cf67b7b7f,c10a0a0e0f9f2be3,7869e3bfa3830705,cecedadad8dcece4,8686acac9ee0f8ac}
fotocasa:191131207	fotocasa	191131207	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-ascensor-amueblado/191131207/d	https://static.fotocasa.es/images/ads/317101da-8996-44ce-a436-f639aa2c5696?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.86083751391875	-4.7718118971446275	Fray Albino	{"Fray Albino"}	coordenadas	139000	\N	85	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje}	{}	145865	ITP 3,5 %	6800	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.795+01	\N	2026-12-03 18:45:38.795+01	0	\N	\N	\N	\N	Inmobiliaria Barin	{https://static.fotocasa.es/images/ads/317101da-8996-44ce-a436-f639aa2c5696?rule=web_412x257,https://static.fotocasa.es/images/ads/0ad6ada6-1631-4b5b-a908-1a84dadeee1c?rule=web_412x257,https://static.fotocasa.es/images/ads/2d17112d-a957-490e-ad0e-693efb3c6ded?rule=web_412x257,https://static.fotocasa.es/images/ads/9b511bbe-787f-48c9-8cf3-6f68de212b71?rule=web_412x257,https://static.fotocasa.es/images/ads/b1d179fa-d398-4d34-83d3-05e6e79dc592?rule=web_412x257}	{f0f0f0d8f89f776f,1862239383810c4c,9f8f9793181f1f0f,84c812a2f2727000,32b3a7a7a7746e4f}
fotocasa:188801262	fotocasa	188801262	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-trastero/188801262/d	https://static.fotocasa.es/images/ads/07b95d40-6cb7-4c01-87b5-e5ebaf7aa77a?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88457486973524	-4.771735858618474	San Pedro	{"San Pedro"}	coordenadas	204500	\N	105	3	\N	2	\N	\N	\N	mencionado	buena	{+garaje,+trastero,+balcon}	{}	220815	ITP 7,0 %	8400	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.743+01	\N	2026-12-03 18:45:38.743+01	0	\N	\N	\N	\N	ARABELIA	{https://static.fotocasa.es/images/ads/07b95d40-6cb7-4c01-87b5-e5ebaf7aa77a?rule=web_412x257,https://static.fotocasa.es/images/ads/c1fd8631-9f7a-4161-adf6-7a716685188b?rule=web_412x257,https://static.fotocasa.es/images/ads/ba93c64b-3c96-4a5c-ad49-a546fa030cd5?rule=web_412x257,https://static.fotocasa.es/images/ads/0e39b038-ce54-48e1-8e05-864805792e3c?rule=web_412x257,https://static.fotocasa.es/images/ads/280ad65d-b505-4bee-a895-a49039520fb8?rule=web_412x257}	{595b6b6b39397b67,ebfafafafafaf26a,8c9c8ccc8c9c5c4c,9a8787e7a081b898,0c0c18684c8397f1}
fotocasa:182857067	fotocasa	182857067	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking-trastero-patio-no-amueblado/182857067/d	https://static.fotocasa.es/images/ads/576a328d-d2f8-4d2e-a4d4-34254ab92e14?rule=web_412x257	House_Chalet en Campo de la Verdad - Miraflores	House_Chalet	casa	f	\N	Campo de la Verdad - Miraflores	\N	37.866622292208156	-4.771740764059105	Fray Albino	{"Fray Albino"}	coordenadas	140000	\N	196	3	\N	2	\N	\N	\N	incluido	buena	{+patio,+terraza,+azotea,+garaje,+trastero}	{}	146900	ITP 3,5 %	15680	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.8+01	\N	2026-12-03 18:45:38.8+01	0	\N	\N	\N	\N	Fransal	{https://static.fotocasa.es/images/ads/576a328d-d2f8-4d2e-a4d4-34254ab92e14?rule=web_412x257,https://static.fotocasa.es/images/ads/7c6788c8-4263-4964-b1ef-350db1b82caf?rule=web_412x257,https://static.fotocasa.es/images/ads/ad16f1ce-1a43-4629-bcc7-d156ec1c103b?rule=web_412x257,https://static.fotocasa.es/images/ads/2e8dd62a-f484-47e8-a99d-8bfb049c4e06?rule=web_412x257,https://static.fotocasa.es/images/ads/539db97f-b278-4507-963b-34c9c7279b7a?rule=web_412x257}	{272606881b839266,3e3c383c1f1ff703,39b1a4b88e4e4e4c,57474646271f0f8f,5ec6d350c50f0707}
fotocasa:191162952	fotocasa	191162952	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-jardin-patio-piscina-amueblado-television/191162952/d	https://static.fotocasa.es/images/ads/8e8ef858-f30d-4bcc-88e2-595b5f6c3db7?rule=web_412x257	House_Chalet en Villarrubia	House_Chalet	casa	f	\N	Villarrubia	\N	37.83815426672784	-4.9385551064029665	Villarubia	{Villarubia}	coordenadas (pedanía)	144900	\N	120	3	\N	2	\N	\N	\N	incluido	buena	{+jardin,+piscina,+patio,+garaje}	{}	151972	ITP 3,5 %	9600	activo	2026-12-03 12:20:29.755273+01	2026-12-03 18:45:38.802+01	\N	2026-12-03 18:45:38.802+01	0	\N	\N	\N	\N	Inmobiliaria Jota	{https://static.fotocasa.es/images/ads/8e8ef858-f30d-4bcc-88e2-595b5f6c3db7?rule=web_412x257,https://static.fotocasa.es/images/ads/3490fa2f-16dc-4fa7-b9d8-a46e8ba4cac4?rule=web_412x257,https://static.fotocasa.es/images/ads/f862c443-8544-4c5d-85aa-a7e5120bdc95?rule=web_412x257,https://static.fotocasa.es/images/ads/385749c7-d5fa-4dfd-b52b-470d3d9a4e35?rule=web_412x257,https://static.fotocasa.es/images/ads/7dc543e4-68e2-4d15-9eda-1c9f81679070?rule=web_412x257}	{0f0f0f87d9534f3f,1b1b07071e1f3e71,43e6a4ae9e4e1f2f,5fdefef7379b1f1f,c561434111978f0d}
fotocasa:190793071	fotocasa	190793071	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza-trastero-piscina-amueblado/190793071/d	https://static.fotocasa.es/images/ads/2bafbb00-4c6b-414c-8c9e-2d649d80e0ce?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.900147738918974	-4.7105065710383816	Alcolea	{Alcolea}	coordenadas fuera de barrio	205000	\N	115	3	\N	3	\N	\N	\N	incluido	desconocido	{+garaje,+piscina,+terraza,+trastero}	{}	221350	ITP 7,0 %	17250	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.805+01	\N	2026-12-03 18:45:38.805+01	0	\N	\N	\N	\N	Inmobiliaria El Santo	{https://static.fotocasa.es/images/ads/2bafbb00-4c6b-414c-8c9e-2d649d80e0ce?rule=web_412x257,https://static.fotocasa.es/images/ads/e8a1ae49-a262-42e4-9f91-6567ff50f909?rule=web_412x257,https://static.fotocasa.es/images/ads/92c910b7-d3a1-450a-ad67-9913ae68c05d?rule=web_412x257,https://static.fotocasa.es/images/ads/b5cc0d80-bfad-4875-9547-dd7c4ec8f9d2?rule=web_412x257,https://static.fotocasa.es/images/ads/3927d2bf-aa9c-434d-b833-9ec8c982551e?rule=web_412x257}	{260c108665252d87,35dcf83cf9171383,35dcf83cf9171383,0b08cc1c3c838100,593af8fc68d05ce0}
fotocasa:190956331	fotocasa	190956331	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20788798/190956331	https://static.fotocasa.es/images/ads/51e896f6-0be6-4713-8401-b0e16148c1b3?rule=web_412x257	Flat en Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	t	\N	Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	\N	37.8815353	-4.8145552	Parque Azahara	{"Parque Azahara"}	coordenadas	186000	\N	82	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	208832	IVA 10 % + AJD	0	activo	2026-12-03 12:20:29.755273+01	2026-12-03 18:45:38.808+01	\N	2026-12-03 18:45:38.808+01	0	RESIDENCIAL ALAMEDA DE AZAHARA	\N	\N	\N	Residencial Alameda De Azahara	{https://static.fotocasa.es/images/ads/51e896f6-0be6-4713-8401-b0e16148c1b3?rule=web_412x257,https://static.fotocasa.es/images/ads/d8505941-1537-42af-ac85-42028bbfb023?rule=web_412x257,https://static.fotocasa.es/images/ads/f523128d-bcb6-4e29-b3dd-e6ace3c788d1?rule=web_412x257,https://static.fotocasa.es/images/ads/5e846812-5fb6-4202-b0fa-20dcf1bd8403?rule=web_412x257,https://static.fotocasa.es/images/ads/5b6f6f2c-fc47-42ad-9235-c11de5f7369b?rule=web_412x257}	\N
fotocasa:189755812	fotocasa	189755812	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking-jardin-terraza-zona-comunitaria-patio-piscina-amueblado/189755812/d	https://static.fotocasa.es/images/ads/f0812f6a-f025-47b0-aef0-64f35863563b?rule=web_412x257	CountryHouse en Alcolea	CountryHouse	casa	f	\N	Alcolea	\N	37.89606480592195	-4.713907594617535	Alcolea	{Alcolea}	coordenadas fuera de barrio	165000	\N	155	3	\N	2	\N	\N	\N	incluido	reformado	{+reformado,+azotea,+garaje,+jardin,+piscina,+trastero,+terraza,+balcon,+patio}	{}	178550	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.756+01	\N	2026-12-03 18:45:38.756+01	0	\N	\N	\N	\N	Propiedad Global	{https://static.fotocasa.es/images/ads/f0812f6a-f025-47b0-aef0-64f35863563b?rule=web_412x257,https://static.fotocasa.es/images/ads/7c848455-1ada-4420-a554-404510139947?rule=web_412x257,https://static.fotocasa.es/images/ads/93a33d1d-a348-4eac-b127-2b3803d757bd?rule=web_412x257,https://static.fotocasa.es/images/ads/b8d5dc2c-e27e-4cd9-a889-b53f40ddc200?rule=web_412x257,https://static.fotocasa.es/images/ads/58d358bd-7c87-40f2-83f2-69b6ef11dd36?rule=web_412x257}	{23bbfe61094ccf99,46664610381858e1,c4b038f8b0191919,06125678686cb038,4da9a9c5e1f0e8f8}
fotocasa:191375947	fotocasa	191375947	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza-trastero/191375947/d	https://static.fotocasa.es/images/ads/1252d286-a441-449b-b521-942111dbbcb2?rule=web_412x257	Flat en El Brillante -El Naranjo - El Tablero	Flat	piso	f	\N	El Brillante -El Naranjo - El Tablero	\N	37.909512116483846	-4.77844351353509	El Naranjo	{"El Naranjo"}	coordenadas	212000	\N	115	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje,+trastero}	{}	228840	ITP 7,0 %	9200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.813+01	\N	2026-12-03 18:45:38.813+01	0	\N	\N	\N	\N	BLUE INMOBILIARIA	{https://static.fotocasa.es/images/ads/1252d286-a441-449b-b521-942111dbbcb2?rule=web_412x257,https://static.fotocasa.es/images/ads/d465f8f5-efd8-4295-b31f-44b72b70b1dc?rule=web_412x257,https://static.fotocasa.es/images/ads/8185ee8c-f925-4a06-9dd1-91a298f6e8a3?rule=web_412x257,https://static.fotocasa.es/images/ads/8236f638-2da3-4f3a-bb84-e6cc7d348aea?rule=web_412x257,https://static.fotocasa.es/images/ads/4dd7314f-ce79-4373-a019-eb1efe58d709?rule=web_412x257}	{e33e6c68660d39f9,71816c6e646e7475,2c2628287c494f23,001c2f2307070600,1c1c845458581e9e}
fotocasa:189662059	fotocasa	189662059	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-terraza-trastero-ascensor/189662059/d	https://static.fotocasa.es/images/ads/9fb569c5-cd5c-4fd2-b2bf-b9272b7e8896?rule=web_412x257	Flat en Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	f	\N	Poniente-Norte - Miralbaida - Parque Azahara	\N	37.88572585215531	-4.816876546208672	Parque Azahara	{"Parque Azahara"}	coordenadas fuera de barrio	138500	\N	130	3	\N	2	\N	\N	1	incluido	reformar	{+terraza,+garaje,+trastero,+jardin}	{}	145348	ITP 3,5 %	84500	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.811+01	\N	2026-12-03 18:45:38.811+01	0	\N	\N	\N	\N	Vavel	{https://static.fotocasa.es/images/ads/9fb569c5-cd5c-4fd2-b2bf-b9272b7e8896?rule=web_412x257,https://static.fotocasa.es/images/ads/3acf6252-79c3-4b4c-8c1b-879676524ca9?rule=web_412x257,https://static.fotocasa.es/images/ads/a8975348-be00-4bbc-a7b5-2b3d339bde00?rule=web_412x257,https://static.fotocasa.es/images/ads/80ca6421-c40c-4393-8d38-b20dac6a29d5?rule=web_412x257,https://static.fotocasa.es/images/ads/539b81f8-2821-4545-96ac-aef6f8756c1b?rule=web_412x257}	{f8fb0d8404b4065c,7c3c3c38181c1c24,c1c1c1c3e3d163c6,d951cfdba7a6a6a7,2507878787870717}
fotocasa:191559846	fotocasa	191559846	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20792789/191559846	https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257	Flat en El Higuerón	Flat	piso	t	\N	El Higuerón	\N	37.87956	-4.81995	Parque Azahara	{"Parque Azahara"}	coordenadas	200000	\N	90	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	224400	IVA 10 % + AJD	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.816+01	\N	2026-12-03 18:45:38.816+01	0	Insur Avora	\N	\N	\N	GRUPO INSUR	{https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257,https://static.fotocasa.es/images/ads/27ea59d2-6ecf-49ea-9e7b-0cfa461c4565?rule=web_412x257,https://static.fotocasa.es/images/ads/1e20db45-5a26-4ef0-9e81-a0ed8d699320?rule=web_412x257,https://static.fotocasa.es/images/ads/0374fdc2-13f1-4f77-9268-f5f44f2573ef?rule=web_412x257,https://static.fotocasa.es/images/ads/940d55f8-6d04-484a-88a3-9a53b71a76f4?rule=web_412x257}	\N
fotocasa:190879170	fotocasa	190879170	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/190879170/d	https://static.fotocasa.es/images/ads/f3ec14b3-7ff7-4ef8-9a82-d2dd702038df?rule=web_412x257	House_Chalet en Campo de la Verdad - Miraflores	House_Chalet	casa	f	\N	Campo de la Verdad - Miraflores	\N	37.86789517482942	-4.774388083237067	Fray Albino	{"Fray Albino"}	coordenadas	140000	\N	180	3	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+patio,+azotea,+garaje,+trastero}	{}	146900	ITP 3,5 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.818+01	\N	2026-12-03 18:45:38.818+01	0	\N	\N	\N	\N	Inmocor	{https://static.fotocasa.es/images/ads/f3ec14b3-7ff7-4ef8-9a82-d2dd702038df?rule=web_412x257,https://static.fotocasa.es/images/ads/7863801c-157d-432e-bb52-ac72d06ffe39?rule=web_412x257,https://static.fotocasa.es/images/ads/3c4c6bdf-0fb6-4ab1-83a7-9c1f0c9bd9e3?rule=web_412x257,https://static.fotocasa.es/images/ads/079f9a0c-954f-4366-8b1a-5e9187a76542?rule=web_412x257,https://static.fotocasa.es/images/ads/a5dc578d-71fe-4f36-93c1-8de955c3c680?rule=web_412x257}	{3874dcbccdc7c7c3,0de3a5c38747c7c7,7c7c79787c6f777f,26363696a0f278fe,5d5743464f671b1b}
fotocasa:187660088	fotocasa	187660088	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-no-amueblado/187660088/d	https://static.fotocasa.es/images/ads/65b4fc7a-5974-4f96-bdf2-043f6891b52a?rule=web_412x257	House_Chalet en Campo de la Verdad - Miraflores	House_Chalet	casa	f	\N	Campo de la Verdad - Miraflores	\N	37.86405914740653	-4.774785497546961	Sector Sur	{"Sector Sur"}	coordenadas	140000	\N	196	3	\N	2	\N	\N	\N	incluido	reformado	{+reformado,+azotea,+garaje,+trastero}	{}	146900	ITP 3,5 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.769+01	\N	2026-12-03 18:45:38.769+01	0	\N	\N	\N	\N	Inmobiliaria Forte	{https://static.fotocasa.es/images/ads/65b4fc7a-5974-4f96-bdf2-043f6891b52a?rule=web_412x257,https://static.fotocasa.es/images/ads/6a5b81df-1dcb-44eb-ad52-4ba2815b9b99?rule=web_412x257,https://static.fotocasa.es/images/ads/068aae82-861d-4da7-b73b-7d4142b035f7?rule=web_412x257,https://static.fotocasa.es/images/ads/8b03972e-8afc-43f9-a879-178b05636a45?rule=web_412x257,https://static.fotocasa.es/images/ads/4412dcc3-6dde-4332-b092-8f7292113685?rule=web_412x257}	{43c746b6e62421c1,3d1b3e7ece069b49,33331370604e4763,98aaa6ce4ebad8c4,07d505e5c4e6c7d5}
fotocasa:190843501	fotocasa	190843501	https://www.fotocasa.es/es/comprar/vivienda/cordoba/parking-patio/190843501/d	https://static.fotocasa.es/images/ads/9a41e654-5143-495c-b90d-dff85cf16af3?rule=web_412x257	House_Chalet en Campo de la Verdad - Miraflores	House_Chalet	casa	f	\N	Campo de la Verdad - Miraflores	\N	37.8692895140189	-4.7733141252530835	Fray Albino	{"Fray Albino"}	coordenadas	139999	\N	194	3	\N	1	\N	\N	\N	incluido	reformado	{+reformado,+patio,+azotea,+garaje}	{}	146899	ITP 3,5 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.824+01	\N	2026-12-03 18:45:38.824+01	0	\N	\N	\N	\N	ARABELIA	{https://static.fotocasa.es/images/ads/9a41e654-5143-495c-b90d-dff85cf16af3?rule=web_412x257,https://static.fotocasa.es/images/ads/2850f97b-86dd-4beb-ad9a-804741ccfee0?rule=web_412x257,https://static.fotocasa.es/images/ads/fee7a588-6daa-4ac4-86ec-65c9f4cec53f?rule=web_412x257,https://static.fotocasa.es/images/ads/b7b0c337-62da-4dfd-a455-058f1ba654e8?rule=web_412x257,https://static.fotocasa.es/images/ads/7f7f3044-d1fc-4488-a1d7-78b8f9a27f0c?rule=web_412x257}	{c7e767e4f8dbf9f4,0f1ed8e4f09818bc,fef3bae2f21113b8,0145c64c46474347,3f3539383c3e4e8e}
fotocasa:191566324	fotocasa	191566324	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-terraza/191566324/d	https://static.fotocasa.es/images/ads/0ac9dfb8-56b4-4e65-a397-60972772f48e?rule=web_412x257	Flat en Fátima - Levante	Flat	piso	f	\N	Fátima - Levante	\N	37.89270867167462	-4.754718187186334	Levante	{Levante}	coordenadas	129000	\N	84	3	\N	1	\N	\N	\N	mencionado	actualizar	{+terraza,+garaje}	{}	135515	ITP 3,5 %	21000	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.827+01	\N	2026-12-03 18:45:38.827+01	0	\N	\N	\N	\N	TuCasaCórdoba	{https://static.fotocasa.es/images/ads/0ac9dfb8-56b4-4e65-a397-60972772f48e?rule=web_412x257,https://static.fotocasa.es/images/ads/d3b2bba1-fae1-4b75-9611-77a857d55f09?rule=web_412x257,https://static.fotocasa.es/images/ads/4ece000b-95a6-40da-a579-5512d0c8a4f8?rule=web_412x257,https://static.fotocasa.es/images/ads/5e4f1afa-6adc-47da-a111-be7c7c69bab9?rule=web_412x257,https://static.fotocasa.es/images/ads/c8f5bbc7-46f7-400c-a582-34da062cdbd6?rule=web_412x257}	{438f8387a5cd0e0e,36a1436a51999c3e,c393d839e1c18811,040c2c888a0d0f57,7b9bf3757c3e1e8f}
fotocasa:191243813	fotocasa	191243813	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-terraza-trastero-patio-piscina/191243813/d	https://static.fotocasa.es/images/ads/c99caf7f-ad12-4043-b30f-98e885f68454?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.956822225891315	-4.67248816847122	Alcolea	{Alcolea}	coordenadas fuera de barrio	209000	\N	105	4	\N	1	\N	\N	\N	incluido	reformado	{+reformado,+garaje,+piscina,+trastero,+terraza,+patio,+jardin}	{}	225630	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.83+01	\N	2026-12-03 18:45:38.83+01	0	\N	\N	\N	\N	Joaquín Gestión Inmobiliaria	{https://static.fotocasa.es/images/ads/c99caf7f-ad12-4043-b30f-98e885f68454?rule=web_412x257,https://static.fotocasa.es/images/ads/cacaa642-fa7c-4c84-9b90-ef3b27f3dce0?rule=web_412x257,https://static.fotocasa.es/images/ads/089cfb48-f67e-4d79-8b1a-cd124de113ad?rule=web_412x257,https://static.fotocasa.es/images/ads/7b1da5a3-2568-4cf8-9179-0002e99520cd?rule=web_412x257,https://static.fotocasa.es/images/ads/3bdf5499-e744-49a6-a975-694988190846?rule=web_412x257}	{f3ec1f312363e33f,0c1e26253464d686,b090050d8c8c0903,7831a5a624183420,f3ec1f312363e33f}
fotocasa:187603124	fotocasa	187603124	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-jardin-piscina-amueblado/187603124/d	https://static.fotocasa.es/images/ads/4d3c60d0-305d-4ee7-9665-515bd339d722?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.872304921178745	-4.8710566386875005	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	193600	\N	137	3	\N	2	\N	\N	\N	incluido	desconocido	{+garaje,+piscina,+trastero,+jardin}	{}	209152	ITP 7,0 %	20550	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.784+01	\N	2026-12-03 18:45:38.784+01	0	\N	\N	\N	\N	InmayRafa	{https://static.fotocasa.es/images/ads/4d3c60d0-305d-4ee7-9665-515bd339d722?rule=web_412x257,https://static.fotocasa.es/images/ads/d6024c45-e1fc-464c-a606-0790a8db423d?rule=web_412x257,https://static.fotocasa.es/images/ads/5daf32fb-d65c-48f7-9edb-b9e249c83ea7?rule=web_412x257,https://static.fotocasa.es/images/ads/b9668711-6353-4879-9d80-c83bd4808450?rule=web_412x257,https://static.fotocasa.es/images/ads/c8615d13-735d-4417-9fc4-7ac9daaff197?rule=web_412x257}	{66673cedd81d3db9,81c1c4c6e6b10813,65ad2323710f8503,8eaaaabab2bab2b8,0f0f2f2b0b0b0b0b}
fotocasa:184181580	fotocasa	184181580	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-jardin-piscina-amueblado/184181580/d	https://static.fotocasa.es/images/ads/5cf1e4b0-e4d0-4425-8a42-526099f0e57f?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.8652697577844	-4.854693700996675	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	199000	\N	140	3	\N	2	\N	\N	\N	incluido	buena	{+jardin,+piscina,+trastero,+garaje}	{}	214930	ITP 7,0 %	11200	activo	2026-12-03 13:33:43.952427+01	2026-12-03 18:45:38.797+01	\N	2026-12-03 18:45:38.797+01	0	\N	\N	\N	\N	InmayRafa	{https://static.fotocasa.es/images/ads/5cf1e4b0-e4d0-4425-8a42-526099f0e57f?rule=web_412x257,https://static.fotocasa.es/images/ads/c8b4b57c-17b7-41bc-bc8f-e67219192de6?rule=web_412x257,https://static.fotocasa.es/images/ads/a9193eb2-b2cf-47d0-bc08-334f9025d91c?rule=web_412x257,https://static.fotocasa.es/images/ads/600e8de5-3f93-455a-8f60-43aed631a634?rule=web_412x257,https://static.fotocasa.es/images/ads/29a54c88-d134-4b7c-8986-7c3b15de698f?rule=web_412x257}	{47838ba5c9c981e3,8e8ed6c0c0d2c0c0,3899c1f0fdf7461f,00981dbfef607127,c74f6363d1a37273}
fotocasa:189946387	fotocasa	189946387	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-amueblado/189946387/d	https://static.fotocasa.es/images/ads/cc3933c8-54d1-4b59-bee9-b5e1fd6487d5?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88775666226639	-4.77504883364846	Santa Marina	{"Santa Marina"}	coordenadas	169000	\N	94	3	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+azotea,+garaje,+trastero}	{}	182830	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.835+01	\N	2026-12-03 18:45:38.835+01	0	\N	\N	\N	\N	Vavel	{https://static.fotocasa.es/images/ads/cc3933c8-54d1-4b59-bee9-b5e1fd6487d5?rule=web_412x257,https://static.fotocasa.es/images/ads/30b8d00b-d0c0-4757-9f46-cf0eaa4a37a6?rule=web_412x257,https://static.fotocasa.es/images/ads/1df40b25-4e10-4675-b441-65261b062481?rule=web_412x257,https://static.fotocasa.es/images/ads/78cdc974-ebad-4959-8d31-a0a48e165689?rule=web_412x257,https://static.fotocasa.es/images/ads/cd9edf83-e2ec-43d2-a71c-d958337834fa?rule=web_412x257}	{14302443c7a6c6db,313131311d0c1c14,3333372727212500,2626a68ececbb939,2f266a2726863458}
fotocasa:190117467	fotocasa	190117467	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-terraza-ascensor-amueblado/190117467/d	https://static.fotocasa.es/images/ads/6aa3c33a-05c7-43b3-a2c7-5d1bd0762074?rule=web_412x257	Flat en Viñuela - Rescatado	Flat	piso	f	\N	Viñuela - Rescatado	\N	37.8905105	-4.7604194	Viñuela-Rescatado	{Viñuela-Rescatado}	coordenadas	189900	\N	89	3	\N	1	\N	\N	1	mencionado	reformado	{+reformado,+terraza,+garaje}	{}	205193	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.838+01	\N	2026-12-03 18:45:38.838+01	0	\N	\N	\N	\N	Tempus Inmobiliaria	{https://static.fotocasa.es/images/ads/6aa3c33a-05c7-43b3-a2c7-5d1bd0762074?rule=web_412x257,https://static.fotocasa.es/images/ads/7ae99a57-976c-41ed-82c2-d13b217c1335?rule=web_412x257,https://static.fotocasa.es/images/ads/15573d11-2885-444b-b4b9-60a535390e1b?rule=web_412x257,https://static.fotocasa.es/images/ads/d64fd40b-41b9-4d29-b85c-5f9b27ddaad3?rule=web_412x257,https://static.fotocasa.es/images/ads/45a50167-24bf-4242-b545-e4039ef19ed9?rule=web_412x257}	{4d0b9b9e9eaed233,67777313338c445c,1919193959d1b434,e9d98a8b880b339c,9090089c947cbc3c}
fotocasa:187599663	fotocasa	187599663	https://www.fotocasa.es/es/comprar/vivienda/cordoba/paraiso-arenal-la-colina/187599663/d	https://static.fotocasa.es/images/ads/32414869-6ba4-42cd-8c33-a647b5769471?rule=web_412x257	CountryHouse en Paraíso Arenal - La Colina	CountryHouse	casa	f	\N	Paraíso Arenal - La Colina	\N	37.93908167152106	-4.756860126201113	Los Morales	{"Los Morales"}	coordenadas fuera de barrio	120000	\N	174	3	\N	1	\N	\N	\N	mencionado	reformar	{+garaje,+piscina,+trastero}	{}	126200	ITP 3,5 %	113100	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.84+01	\N	2026-12-03 18:45:38.84+01	0	\N	\N	\N	\N	CASA DE ANDALUCIA	{https://static.fotocasa.es/images/ads/32414869-6ba4-42cd-8c33-a647b5769471?rule=web_412x257,https://static.fotocasa.es/images/ads/38b8e1be-350a-498b-bf13-6c8e31578109?rule=web_412x257,https://static.fotocasa.es/images/ads/4ebcc5b9-bc4e-4d1e-a8d3-c9faf942a1ab?rule=web_412x257,https://static.fotocasa.es/images/ads/714a021a-3b8d-42c3-bb94-bc1333c51f8f?rule=web_412x257,https://static.fotocasa.es/images/ads/919142c3-e965-4d60-952a-f643fed46a6f?rule=web_412x257}	{4f8f5766392f03e9,fbbf93c3cb5f3f8f,f3f3f685853ff3b9,e7834b4334272735,43438c7e4c63e393}
obranuevaencordoba:residencial-alameda-de-azahara/esc2-primero-e	obranuevaencordoba	residencial-alameda-de-azahara/esc2-primero-e	https://obranuevaencordoba.es/promocion/residencial-alameda-de-azahara/	https://obranuevaencordoba.es/wp-content/uploads/2026/08/Alameda-de-Azahara-01.jpg	Residencial Alameda de Azahara · ESC2.PRIMERO E	Obra nueva	piso	t	Libre	\N	\N	37.88070520050766	-4.819720746905743	Parque Azahara	{"Parque Azahara"}	coordenadas	186000	t	81.3	2	\N	2	1ª planta	\N	\N	incluido	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	208832	IVA 10 % + AJD	0	activo	2026-12-03 13:34:41.458106+01	2026-12-03 18:46:21.944+01	\N	2026-12-03 18:46:21.944+01	0	Residencial Alameda de Azahara	ESC2.PRIMERO E	https://obranuevaencordoba.es/wp-content/uploads/2026/09/Alameda-de-Azahara-P2_1-E.jpg	957496868	\N	{https://obranuevaencordoba.es/wp-content/uploads/2026/08/Alameda-de-Azahara-01.jpg}	\N
fotocasa:190902967	fotocasa	190902967	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-trastero-patio/190902967/d	https://static.fotocasa.es/images/ads/9a50fe78-6dd2-43d3-ad73-d59336c4a7a5?rule=web_412x257	House_Chalet en Villarrubia	House_Chalet	casa	f	\N	Villarrubia	\N	37.83808906557991	-4.938522028634088	Villarubia	{Villarubia}	coordenadas (pedanía)	160000	\N	165	5	\N	2	\N	\N	\N	incluido	buena	{+patio,+jardin,+garaje,+trastero}	{}	173200	ITP 7,0 %	13200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 18:45:38.821+01	\N	2026-12-03 18:45:38.821+01	0	\N	\N	\N	\N	Vivir Córdoba	{https://static.fotocasa.es/images/ads/9a50fe78-6dd2-43d3-ad73-d59336c4a7a5?rule=web_412x257,https://static.fotocasa.es/images/ads/237e338a-13d9-44d7-8585-dd6ce4ab8311?rule=web_412x257,https://static.fotocasa.es/images/ads/b37bdf21-b065-42ff-9875-5752374d6100?rule=web_412x257,https://static.fotocasa.es/images/ads/b4377559-e429-4cf2-ad19-440ea5d0adbc?rule=web_412x257,https://static.fotocasa.es/images/ads/39dd4646-5ee3-4acc-a463-4b8fed957b57?rule=web_412x257}	{f2a8e82d5754300c,3d1d0e52020f0f17,070307030b3b2c8e,261edce0e4f43438,949f8be8d99bc7c7}
fotocasa:191301818	fotocasa	191301818	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/terraza-trastero-piscina/191301818/d	https://static.fotocasa.es/images/ads/a0139b46-6d2e-49a1-aa9e-30e6da3f8a09?rule=web_412x257	CountryHouse en Alcolea	CountryHouse	casa	f	\N	Alcolea	\N	37.9553750563845	-4.672479931571786	Alcolea	{Alcolea}	coordenadas fuera de barrio	209000	\N	160	4	\N	1	\N	\N	\N	mencionado	buena	{+terraza,+garaje,+piscina,+trastero}	{}	225630	ITP 7,0 %	12800	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.833+01	\N	2026-12-03 18:45:38.833+01	0	\N	\N	\N	\N	TuCasaCórdoba	{https://static.fotocasa.es/images/ads/a0139b46-6d2e-49a1-aa9e-30e6da3f8a09?rule=web_412x257,https://static.fotocasa.es/images/ads/db4e0acf-8f42-4b57-b7ab-3c998c17f9dc?rule=web_412x257,https://static.fotocasa.es/images/ads/992da19d-c402-4949-bdd2-92353f7e96a1?rule=web_412x257,https://static.fotocasa.es/images/ads/bf1d9e29-3a02-4f6c-bb95-8dfd742dacea?rule=web_412x257,https://static.fotocasa.es/images/ads/c1eb1c39-f97c-4dfa-9723-eb65dbf71028?rule=web_412x257}	{313346a665c10022,1c1f2625342496a6,e01d08078c970a1c,9c7131557cdefaf2,cf068a6beb171f07}
fotocasa:191288289	fotocasa	191288289	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-terraza-ascensor/191288289/d	https://static.fotocasa.es/images/ads/5004c05c-6517-4dce-97ea-bfcf09b286cf?rule=web_412x257	Flat en Vista Alegre - Parque Cruz Conde	Flat	piso	f	\N	Vista Alegre - Parque Cruz Conde	\N	37.87011071604617	-4.791594370778641	Parque Cruz Conde	{"Parque Cruz Conde"}	coordenadas	159800	\N	78	3	\N	1	\N	\N	1	mencionado	reformado	{+reformado,+terraza,+azotea,+garaje,+trastero}	{}	172986	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.844+01	\N	2026-12-03 18:45:38.844+01	0	\N	\N	\N	\N	LA HONTANILLA	{https://static.fotocasa.es/images/ads/5004c05c-6517-4dce-97ea-bfcf09b286cf?rule=web_412x257,https://static.fotocasa.es/images/ads/7a5477b7-2977-4882-a4fc-35630870eee5?rule=web_412x257,https://static.fotocasa.es/images/ads/8a48db42-4f3d-43e8-8f14-26635b82f220?rule=web_412x257,https://static.fotocasa.es/images/ads/1b1bf6da-4b3b-4704-849a-b65f149758ef?rule=web_412x257,https://static.fotocasa.es/images/ads/7edecf14-ac9f-43ad-b2b3-32875d395624?rule=web_412x257}	{124f41111c4547c7,ffbfdffa3c39ef6f,f8f881410828186a,fcfef9e9e9c764bc,83034383a3e3ebc9}
fotocasa:191540199	fotocasa	191540199	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-patio/191540199/d	https://static.fotocasa.es/images/ads/fb52149c-e2fc-4afb-bcd2-87dced970978?rule=web_412x257	Flat en Casco Histórico  - Ribera - San Basilio	Flat	piso	f	\N	Casco Histórico  - Ribera - San Basilio	\N	37.883283713	-4.769299574	Ribera	{Ribera}	coordenadas	178900	\N	83	3	\N	1	\N	\N	\N	mencionado	actualizar	{+patio,+azotea,+garaje,+trastero}	{}	193423	ITP 7,0 %	20750	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.847+01	\N	2026-12-03 18:45:38.847+01	0	\N	\N	\N	\N	INMOCODIX SOLUCIONES INMOBILIARIAS 	{https://static.fotocasa.es/images/ads/fb52149c-e2fc-4afb-bcd2-87dced970978?rule=web_412x257,https://static.fotocasa.es/images/ads/a8072abc-fcc5-4c5f-a945-7178d85464ed?rule=web_412x257,https://static.fotocasa.es/images/ads/e498091d-1264-4e3e-a5d1-cd7a05cd2dfa?rule=web_412x257,https://static.fotocasa.es/images/ads/b8ad6827-22da-407d-9c14-9853906332f1?rule=web_412x257,https://static.fotocasa.es/images/ads/ed380953-49de-48d5-9cbe-ca7bc4137504?rule=web_412x257}	{c6e5ce07121f1c1e,068ebd9b7a9ab361,88cbc376d6e6a321,86ecc8fec29a46ce,c65c4acbf8f6bb39}
fotocasa:191530937	fotocasa	191530937	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-patio/191530937/d	https://static.fotocasa.es/images/ads/fe3f2012-6532-446f-a3ea-e82ac496529b?rule=web_412x257	Flat en Casco Histórico  - Ribera - San Basilio	Flat	piso	f	\N	Casco Histórico  - Ribera - San Basilio	\N	37.883283713	-4.769299574	Ribera	{Ribera}	coordenadas	178900	\N	83	3	\N	1	\N	\N	\N	mencionado	reformado	{+reformado,+patio,+azotea,+garaje,+trastero}	{}	193423	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.85+01	\N	2026-12-03 18:45:38.85+01	0	\N	\N	\N	\N	BLUE INMOBILIARIA	{https://static.fotocasa.es/images/ads/fe3f2012-6532-446f-a3ea-e82ac496529b?rule=web_412x257,https://static.fotocasa.es/images/ads/3c9bc2ea-b4cb-4ac6-b2ba-fadc6854938a?rule=web_412x257,https://static.fotocasa.es/images/ads/6a247034-9c10-415a-a6f6-953f81edafad?rule=web_412x257,https://static.fotocasa.es/images/ads/467d1f50-35b3-4d09-a495-1ab4cb33fa39?rule=web_412x257,https://static.fotocasa.es/images/ads/2530780d-d050-4acd-b1fb-5e3d2537cbff?rule=web_412x257}	{86ecc8fec29a46ce,068ebd9b7a9ab361,88cbc376d6e6a321,c6e5ce07121f1c1e,c65c4acbf8f6bb39}
fotocasa:191533465	fotocasa	191533465	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-patio/191533465/d	https://static.fotocasa.es/images/ads/632bf702-43d3-4564-85e5-c7a75430a5c6?rule=web_412x257	Flat en Casco Histórico  - Ribera - San Basilio	Flat	piso	f	\N	Casco Histórico  - Ribera - San Basilio	\N	37.88133445813752	-4.7706057448685755	Ribera	{Ribera}	coordenadas	178900	\N	83	3	\N	1	\N	\N	\N	mencionado	reformado	{+reformado,+patio,+azotea,+garaje,+trastero}	{}	193423	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.858+01	\N	2026-12-03 18:45:38.858+01	0	\N	\N	\N	\N	NAVISUR	{https://static.fotocasa.es/images/ads/632bf702-43d3-4564-85e5-c7a75430a5c6?rule=web_412x257,https://static.fotocasa.es/images/ads/51641f24-a483-4f71-abc1-9bf572faf362?rule=web_412x257,https://static.fotocasa.es/images/ads/deac13dc-b578-4c67-9d43-ef49e1413023?rule=web_412x257,https://static.fotocasa.es/images/ads/2221de3e-e906-4cdc-b7c4-4d04ef9dc2a9?rule=web_412x257,https://static.fotocasa.es/images/ads/cd6fa46f-c132-40c5-8083-6b995955fa05?rule=web_412x257}	{86ecc8fec29a46ce,c6e5ce07121f1c1e,068ebd9b7a9ab361,88cbc376d6e6a321,c65c4acbf8f6bb39}
fotocasa:186338428	fotocasa	186338428	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-trastero-no-amueblado/186338428/d	https://static.fotocasa.es/images/ads/e14be8c7-6982-4e19-9c62-52c5c8ac044e?rule=web_412x257	House_Chalet en Santa Rosa - Valdeolleros	House_Chalet	casa	f	\N	Santa Rosa - Valdeolleros	\N	37.899041579605424	-4.774935257344041	Valdeolleros	{Valdeolleros}	coordenadas	165000	\N	135	2	\N	1	\N	\N	\N	incluido	desconocido	{+garaje,+trastero}	{}	178550	ITP 7,0 %	20250	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.86+01	\N	2026-12-03 18:45:38.86+01	0	\N	\N	\N	\N	Inmobiliaria Seneca	{https://static.fotocasa.es/images/ads/e14be8c7-6982-4e19-9c62-52c5c8ac044e?rule=web_412x257,https://static.fotocasa.es/images/ads/e3207b2c-a179-4f12-b597-55450ece5ab9?rule=web_412x257,https://static.fotocasa.es/images/ads/81d6ac09-b559-4fb3-8d61-c5f27ed865b1?rule=web_412x257,https://static.fotocasa.es/images/ads/a64696df-285c-4388-8ef9-d666afbab1a7?rule=web_412x257,https://static.fotocasa.es/images/ads/3ecb9672-ca9e-4d8d-b0a6-8e66bc2025b5?rule=web_412x257}	{4e5edc4c4c0c4c8c,8d899991898cc8c0,b22c2c1e3a7a7e57,0bcff8ec9e7e1d0f,bcece363e3fbf3a3}
fotocasa:191191506	fotocasa	191191506	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-ascensor/191191506/d	https://static.fotocasa.es/images/ads/05e948f5-866c-4aad-a1b6-48abbbb63b4d?rule=web_412x257	Flat en Sagunto - Edisol	Flat	piso	f	\N	Sagunto - Edisol	\N	37.89633428392059	-4.759290241554396	Sagunto	{Sagunto}	coordenadas	169900	\N	82	3	\N	1	\N	\N	1	incluido	actualizar	{+terraza,+garaje}	{}	183793	ITP 7,0 %	20500	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.852+01	\N	2026-12-03 18:45:38.852+01	0	\N	\N	\N	\N	TuCasaCórdoba	{https://static.fotocasa.es/images/ads/05e948f5-866c-4aad-a1b6-48abbbb63b4d?rule=web_412x257,https://static.fotocasa.es/images/ads/35e482fe-4ce9-40e9-a79e-593426190476?rule=web_412x257,https://static.fotocasa.es/images/ads/dee17a20-2709-48d3-859d-76b2ea6354fd?rule=web_412x257,https://static.fotocasa.es/images/ads/aaefbef0-de00-4875-83db-6288fc428353?rule=web_412x257,https://static.fotocasa.es/images/ads/e4b50792-dc83-48fa-9163-49a6f3e8c088?rule=web_412x257}	{0e3e1c1c3cb41416,66e6e6eccec6a0a0,c0c9c1cbdbcfdfdd,1b1f1b9b9f0f0e2c,5e1f5a13d9c6c78f}
fotocasa:189611710	fotocasa	189611710	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-terraza-trastero-ascensor-amueblado/189611710/d	https://static.fotocasa.es/images/ads/202f1af2-f26c-471a-82c7-58e29e587520?rule=web_412x257	Flat en Viñuela - Rescatado	Flat	piso	f	\N	Viñuela - Rescatado	\N	37.887603983242464	-4.757684360895304	Cañero	{Cañero}	coordenadas	200000	\N	142	2	\N	1	\N	\N	1	mencionado	buena	{+terraza,+garaje,+trastero}	{}	216000	ITP 7,0 %	11360	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.855+01	\N	2026-12-03 18:45:38.855+01	0	\N	\N	\N	\N	INMOBILIARIA ALBASUR	{https://static.fotocasa.es/images/ads/202f1af2-f26c-471a-82c7-58e29e587520?rule=web_412x257,https://static.fotocasa.es/images/ads/e4c5cd87-82e1-470f-9d9e-d2881fab7e36?rule=web_412x257,https://static.fotocasa.es/images/ads/3d2b987d-c3a7-445b-8e5e-6010a1d83469?rule=web_412x257,https://static.fotocasa.es/images/ads/fa12a60a-207c-4273-a514-72e8bb85b10c?rule=web_412x257,https://static.fotocasa.es/images/ads/cfa80de7-2b58-474a-8e61-f46136ff9172?rule=web_412x257}	{67d3d3d9f15165c9,1511159313141023,bf8f9797eb6be53d,17173bf7f777717c,19595b59999b1723}
fotocasa:183542717	fotocasa	183542717	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-jardin-terraza-trastero-piscina/183542717/d	https://static.fotocasa.es/images/ads/befc40ce-fd1d-47f1-ae4d-eeb79270bfa4?rule=web_412x257	CountryHouse en El Higuerón	CountryHouse	casa	f	\N	El Higuerón	\N	37.87365571521763	-4.870230253890116	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	180000	\N	106	3	\N	1	\N	\N	\N	mencionado	buena	{+garaje,+jardin,+piscina,+terraza,+trastero}	{}	194600	ITP 7,0 %	8480	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.868+01	\N	2026-12-03 18:45:38.868+01	0	\N	\N	\N	\N	Joaquín Gestión Inmobiliaria	{https://static.fotocasa.es/images/ads/befc40ce-fd1d-47f1-ae4d-eeb79270bfa4?rule=web_412x257,https://static.fotocasa.es/images/ads/9ef8bd94-826a-4f26-923b-36846c78d46e?rule=web_412x257,https://static.fotocasa.es/images/ads/145cef95-d956-438d-a573-b7761f269c64?rule=web_412x257,https://static.fotocasa.es/images/ads/9e31d6d3-7585-488c-9674-08fdef9faa74?rule=web_412x257,https://static.fotocasa.es/images/ads/109efb3f-f2f2-4001-bcb4-02847745f927?rule=web_412x257}	{e2663f2726c9c783,c0301c1e071f1c39,1fa7f777594be369,230e8b2d8b0f072f,786cac584c87831a}
fotocasa:183872429	fotocasa	183872429	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-trastero-piscina/183872429/d	https://static.fotocasa.es/images/ads/2a5412be-e16c-4ea5-b6dd-6a6f841b43be?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.87211719503723	-4.872306530330854	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	183300	\N	150	3	\N	1	\N	\N	\N	mencionado	buena	{+garaje,+jardin,+piscina,+trastero}	{}	198131	ITP 7,0 %	12000	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.871+01	\N	2026-12-03 18:45:38.871+01	0	\N	\N	\N	\N	PARCESUR	{https://static.fotocasa.es/images/ads/2a5412be-e16c-4ea5-b6dd-6a6f841b43be?rule=web_412x257,https://static.fotocasa.es/images/ads/3c7b6a99-d417-4f79-a3be-d3007fee346c?rule=web_412x257,https://static.fotocasa.es/images/ads/3ddf7b59-09ba-43c0-9a3d-db055e824cba?rule=web_412x257,https://static.fotocasa.es/images/ads/80f474ff-ac8d-4c70-9a65-12c3860ff50b?rule=web_412x257,https://static.fotocasa.es/images/ads/8f74d1b3-4e94-4ba7-840b-73d5ad1c7486?rule=web_412x257}	{961fb9bb531686e7,a4e0d0e424252d25,c0751f4b525e473b,bc9c84c44694968e,079ccc01439e1333}
fotocasa:190978612	fotocasa	190978612	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/terraza-ascensor-no-amueblado/190978612/d	https://static.fotocasa.es/images/ads/819351bc-7821-4a14-a93f-a73f1e386a99?rule=web_412x257	Flat en Ciudad Jardín - Zoco	Flat	piso	f	\N	Ciudad Jardín - Zoco	\N	37.879135379091196	-4.790297513125558	Ciudad Jardín	{"Ciudad Jardín"}	coordenadas	135000	\N	76	3	\N	1	\N	\N	1	mencionado	buena	{+terraza,+garaje}	{}	141725	ITP 3,5 %	6080	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.863+01	\N	2026-12-03 18:45:38.863+01	0	\N	\N	\N	\N	SÓCIALCASA INMOBILIARIA	{https://static.fotocasa.es/images/ads/819351bc-7821-4a14-a93f-a73f1e386a99?rule=web_412x257,https://static.fotocasa.es/images/ads/77e4848f-5bae-4eab-9141-5f549b09f4e2?rule=web_412x257,https://static.fotocasa.es/images/ads/4cd8d945-a875-47dc-9946-f81e84945ace?rule=web_412x257,https://static.fotocasa.es/images/ads/66b071a1-f933-47d6-a1bf-2043d83f7237?rule=web_412x257,https://static.fotocasa.es/images/ads/6bdc87a7-e3d0-488c-8569-915d9555be28?rule=web_412x257}	{1d1e2c1e2c342c36,8f8f87c682829497,8f8f87c683839697,0e0c0f4edbcfaf07,0e0c0f4edbcfaf07}
fotocasa:191190482	fotocasa	191190482	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza-ascensor/191190482/d	https://static.fotocasa.es/images/ads/213fef60-0d48-473b-bae1-510e3138bca2?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.857893871886965	-4.775330720448413	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	138900	\N	103	2	\N	1	\N	\N	1	incluido	desconocido	{+terraza,+balcon,+garaje}	{}	145762	ITP 3,5 %	15450	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.866+01	\N	2026-12-03 18:45:38.866+01	0	\N	\N	\N	\N	Tecnocasa DESARROLLO SENECA	{https://static.fotocasa.es/images/ads/213fef60-0d48-473b-bae1-510e3138bca2?rule=web_412x257,https://static.fotocasa.es/images/ads/ad9fc136-c2b9-41df-b8b8-dd9b869fb05e?rule=web_412x257,https://static.fotocasa.es/images/ads/1df24e50-89a9-463d-abfd-3ff2a7be90f2?rule=web_412x257,https://static.fotocasa.es/images/ads/efbdcebe-03aa-44c0-aa8f-4ef24f28536a?rule=web_412x257,https://static.fotocasa.es/images/ads/f9eb3f0b-019c-4fa0-8ec3-e52f7a96c799?rule=web_412x257}	{4041551918198c8e,3a7c149c927c363c,9f9e9cd7e7e1f1f9,cc2c2c2cccec7c9c,1313327c7373734b}
fotocasa:178985946	fotocasa	178985946	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/patio/178985946/d	https://static.fotocasa.es/images/ads/57e4d34d-3cd1-4d32-ba9e-74aef2b06cb2?rule=web_412x257	Flat en Zona Centro	Flat	piso	f	\N	Zona Centro	\N	37.8900856	-4.7814974	Centro Comercial	{"Centro Comercial"}	coordenadas	177500	\N	84	2	\N	1	\N	\N	\N	mencionado	desconocido	{+patio,+garaje}	{}	191925	ITP 7,0 %	12600	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.874+01	\N	2026-12-03 18:45:38.874+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/57e4d34d-3cd1-4d32-ba9e-74aef2b06cb2?rule=web_412x257,https://static.fotocasa.es/images/ads/adac0586-c48d-4977-ac86-388567487cfd?rule=web_412x257,https://static.fotocasa.es/images/ads/58953fb7-2072-47f4-a922-69f37e9580fd?rule=web_412x257,https://static.fotocasa.es/images/ads/ebdc68db-e617-4312-9100-27e8e09c73f1?rule=web_412x257,https://static.fotocasa.es/images/ads/e4c301c2-7a9e-479f-a35f-92063eb49fa8?rule=web_412x257}	{7f5ad25252920302,1e961ccd336363cf,0fd9d1d9c9c9dbcb,c6c6cfe7d6f6f6ee,981f1f0f19ccdce0}
fotocasa:176616053	fotocasa	176616053	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/calefaccion-parking-terraza-trastero-patio/176616053/d	https://static.fotocasa.es/images/ads/74666fc5-b14e-4a7c-8b4b-23e70270283b?rule=web_412x257	House_Chalet en Cañero	House_Chalet	casa	f	\N	Cañero	\N	37.88715455156793	-4.755097581114888	Cañero	{Cañero}	coordenadas	153000	\N	85	3	\N	1	\N	\N	\N	incluido	reformar	{+patio,+terraza,+garaje,+trastero}	{}	165710	ITP 7,0 %	55250	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.876+01	\N	2026-12-03 18:45:38.876+01	0	\N	\N	\N	\N	INMOBILIARIA NOGUER	{https://static.fotocasa.es/images/ads/74666fc5-b14e-4a7c-8b4b-23e70270283b?rule=web_412x257,https://static.fotocasa.es/images/ads/71e30b0a-bf7c-43f3-891d-b3063d217ca2?rule=web_412x257,https://static.fotocasa.es/images/ads/af4bf12c-c9c8-404c-a121-3ba7903466ea?rule=web_412x257,https://static.fotocasa.es/images/ads/e2c6045f-e626-430c-bff5-0b4184bbae25?rule=web_412x257,https://static.fotocasa.es/images/ads/611145d9-ce7b-4f05-a014-bbaf42c4ebed?rule=web_412x257}	{140200108d35854d,c1e3e2f0cecec6ce,e8e8f0f0e0e0e080,c5a7e3e8cccac9f0,e0d8d8c8c998c080}
fotocasa:189431991	fotocasa	189431991	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-trastero-amueblado/189431991/d	https://static.fotocasa.es/images/ads/afc9ee60-4fe3-43a6-b659-c1f267a3800f?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.73478940852256	-4.631810001781579	\N	{}	coordenadas fuera de barrio	140000	\N	434	3	\N	1	\N	\N	\N	incluido	buena	{+terraza,+garaje,+jardin,+trastero}	{}	146900	ITP 3,5 %	34720	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.879+01	\N	2026-12-03 18:45:38.879+01	0	\N	\N	\N	\N	TuCasaCórdoba	{https://static.fotocasa.es/images/ads/afc9ee60-4fe3-43a6-b659-c1f267a3800f?rule=web_412x257,https://static.fotocasa.es/images/ads/df8ad548-b0d9-48b0-9ab8-5660d9049077?rule=web_412x257,https://static.fotocasa.es/images/ads/a414b019-bbad-4a0e-baa1-91c4a84b382e?rule=web_412x257,https://static.fotocasa.es/images/ads/bf7d95e2-caaf-483c-b2dd-7631a709d2f1?rule=web_412x257,https://static.fotocasa.es/images/ads/b016df6d-9964-429e-8bcd-cc480aa237ec?rule=web_412x257}	{ce4949c9cba3e363,81c5e7e2caccdc6b,3e1f1b0b1eb68685,073737470f13a786,1f1db131b0cdb4bc}
fotocasa:189336839	fotocasa	189336839	https://www.fotocasa.es/es/comprar/vivienda/cordoba/no-amueblado/189336839/d	https://static.fotocasa.es/images/ads/530dc8e0-ba7a-43f5-8875-dea331059238?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.92615616502964	-4.65452147612551	Alcolea	{Alcolea}	coordenadas (pedanía)	175000	\N	256	3	\N	1	\N	\N	\N	mencionado	desconocido	{+garaje}	{}	189250	ITP 7,0 %	38400	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.887+01	\N	2026-12-03 18:45:38.887+01	0	\N	\N	\N	\N	Grupo Poslo	{https://static.fotocasa.es/images/ads/530dc8e0-ba7a-43f5-8875-dea331059238?rule=web_412x257,https://static.fotocasa.es/images/ads/9bbc5d5e-1f51-4121-a98f-2bf0ac468c4a?rule=web_412x257,https://static.fotocasa.es/images/ads/c66e9615-1a68-42c9-a1e2-c5a7fe3623fe?rule=web_412x257,https://static.fotocasa.es/images/ads/a9091fc3-fcfb-467d-9d17-43e65cc8c745?rule=web_412x257,https://static.fotocasa.es/images/ads/667705ee-6e4c-4c7d-a0aa-c576bb868ed7?rule=web_412x257}	{0cb1b1e5e54d8e0e,1c3d19191919381e,da1a5e4e667e7cc1,f8f8f8f8e9e9e8e8,8d8ccccccc981c0e}
fotocasa:188886029	fotocasa	188886029	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-amueblado/188886029/d	https://static.fotocasa.es/images/ads/f6cbe384-37a1-43f9-bda7-c7e6d68ce0a2?rule=web_412x257	Flat en Viñuela - Rescatado	Flat	piso	f	\N	Viñuela - Rescatado	\N	37.89138673072755	-4.763268865383899	Viñuela-Rescatado	{Viñuela-Rescatado}	coordenadas	149900	\N	91	3	\N	1	\N	\N	\N	incluido	actualizar	{+terraza,+balcon,+garaje}	{}	157147	ITP 3,5 %	22750	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.889+01	\N	2026-12-03 18:45:38.889+01	0	\N	\N	\N	\N	Corduba Inmobiliaria	{https://static.fotocasa.es/images/ads/f6cbe384-37a1-43f9-bda7-c7e6d68ce0a2?rule=web_412x257,https://static.fotocasa.es/images/ads/7e8a43dd-0808-4d94-bbcb-800f64d69113?rule=web_412x257,https://static.fotocasa.es/images/ads/295385d7-595f-4f0e-a811-7efe40d591cc?rule=web_412x257,https://static.fotocasa.es/images/ads/81755ca2-36f7-49aa-993d-b556b4307683?rule=web_412x257,https://static.fotocasa.es/images/ads/f782a356-3e80-42ce-86e8-bc521f0a00da?rule=web_412x257}	{0ede47d1d8d8d988,7a7a987a6a6c1606,2656603cf0d8f8f0,3b37171b11343367,e2e7e7e7e7673606}
fotocasa:190707780	fotocasa	190707780	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-no-amueblado/190707780/d	https://static.fotocasa.es/images/ads/8ba9bae5-3215-4731-a480-e178ad1c6e18?rule=web_412x257	House_Chalet en Campo de la Verdad - Miraflores	House_Chalet	casa	f	\N	Campo de la Verdad - Miraflores	\N	37.87052649408423	-4.775127469815942	Fray Albino	{"Fray Albino"}	coordenadas	169900	\N	135	3	\N	1	\N	\N	\N	incluido	desconocido	{+patio,+garaje}	{}	183793	ITP 7,0 %	20250	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.881+01	\N	2026-12-03 18:45:38.881+01	0	\N	\N	\N	\N	Mosaiko Inmobiliaria	{https://static.fotocasa.es/images/ads/8ba9bae5-3215-4731-a480-e178ad1c6e18?rule=web_412x257,https://static.fotocasa.es/images/ads/b5ac9769-ffd2-4ead-bb52-e5e8a1c1ffbf?rule=web_412x257,https://static.fotocasa.es/images/ads/1d794345-dbef-40d3-bd33-518d0e6c7ff9?rule=web_412x257,https://static.fotocasa.es/images/ads/9567149d-6286-43de-8b01-2d89ee70a986?rule=web_412x257,https://static.fotocasa.es/images/ads/0c3ed27a-0923-4c7c-b532-b44775fc0380?rule=web_412x257}	{18292929290e1d0f,cce171717171e4cc,311151525243020f,0f0b0b1b1341068f,031b3b3323271f0f}
fotocasa:190199320	fotocasa	190199320	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-patio/190199320/d	https://static.fotocasa.es/images/ads/9151300e-d7f4-47f5-bef9-73d2f9b63606?rule=web_412x257	SemidetachedHouse en Santa Rosa - Valdeolleros	SemidetachedHouse	casa	f	\N	Santa Rosa - Valdeolleros	\N	37.8970208	-4.7758571	Valdeolleros	{Valdeolleros}	coordenadas	165000	\N	138	2	\N	1	\N	\N	\N	incluido	desconocido	{+patio,+garaje}	{}	178550	ITP 7,0 %	20700	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.884+01	\N	2026-12-03 18:45:38.884+01	0	\N	\N	\N	\N	Fco Rafael Sabariego	{https://static.fotocasa.es/images/ads/9151300e-d7f4-47f5-bef9-73d2f9b63606?rule=web_412x257,https://static.fotocasa.es/images/ads/89f570cc-6464-4f99-b888-dd59a744671e?rule=web_412x257,https://static.fotocasa.es/images/ads/19ad9563-e6f3-447e-9036-b576d0ad3978?rule=web_412x257,https://static.fotocasa.es/images/ads/a568469c-52ae-4be4-99e6-576baa48ce65?rule=web_412x257,https://static.fotocasa.es/images/ads/12950cff-6632-4cff-b8dc-56e6ab5eefdf?rule=web_412x257}	{1c949c9c9c9c9c9c,b4a5e1e0879bb8ac,eccce8ccccece8e8,66a66666f4fcfad2,e3eb6b6bebe3a6e3}
fotocasa:190936455	fotocasa	190936455	https://www.fotocasa.es/es/comprar/vivienda/cordoba/amueblado/190936455/d	https://static.fotocasa.es/images/ads/74b9df86-b3ec-4cb7-ae3b-fe9f45c636e8?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.8522471	-4.883445099999999	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	145000	\N	85	2	\N	1	\N	\N	\N	mencionado	buena	{+garaje,+jardin,+piscina}	{}	152075	ITP 3,5 %	6800	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.897+01	\N	2026-12-03 18:45:38.897+01	0	\N	\N	\N	\N	InmayRafa	{https://static.fotocasa.es/images/ads/74b9df86-b3ec-4cb7-ae3b-fe9f45c636e8?rule=web_412x257,https://static.fotocasa.es/images/ads/377d1cb1-c423-4603-b968-be968c6fbd0e?rule=web_412x257,https://static.fotocasa.es/images/ads/c08c7e40-d38e-4cd9-88e4-0355307ad7e1?rule=web_412x257,https://static.fotocasa.es/images/ads/c48819ae-bbd3-4cda-b82b-18a20da3fe44?rule=web_412x257,https://static.fotocasa.es/images/ads/d28134b6-b792-4414-bae0-9048563d3d79?rule=web_412x257}	{c4874181c1318bc6,f0ec6cacc4b74f73,0f4e6b534d0f073e,8f99dd8f8e0f8fee,3d93f3c205055c5e}
fotocasa:189162523	fotocasa	189162523	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking-terraza-zona-comunitaria-no-amueblado/189162523/d	https://static.fotocasa.es/images/ads/c015514d-34fa-46cb-ab14-ad8c08e17ece?rule=web_412x257	SemidetachedHouse en Sta. Marina - San Andrés - San Pablo - San Lorenzo	SemidetachedHouse	casa	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.891230295032784	-4.769946435277552	San Lorenzo	{"San Lorenzo"}	coordenadas	198000	\N	87	2	\N	1	\N	\N	\N	incluido	buena	{+terraza,+garaje,+balcon}	{}	213860	ITP 7,0 %	6960	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.899+01	\N	2026-12-03 18:45:38.899+01	0	\N	\N	\N	\N	MGR GESTIONES	{https://static.fotocasa.es/images/ads/c015514d-34fa-46cb-ab14-ad8c08e17ece?rule=web_412x257,https://static.fotocasa.es/images/ads/2b4e754f-c319-474f-bc38-8724f344794e?rule=web_412x257,https://static.fotocasa.es/images/ads/405f4374-d22e-44d9-a7bf-54077c0c9249?rule=web_412x257,https://static.fotocasa.es/images/ads/bdfccbd0-9738-40ce-b7db-b07f60d7f03b?rule=web_412x257,https://static.fotocasa.es/images/ads/ce686b10-7824-49e7-a71e-f4fbe3baf5cc?rule=web_412x257}	{303030303070f0c0,7cfcbcbc3c7ebfbf,83d065773b1f1f0a,3731393931190103,b4a491c1ed84e7c5}
fotocasa:191532242	fotocasa	191532242	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-patio/191532242/d	https://static.fotocasa.es/images/ads/57e5c31b-b56c-42ff-a34b-7e243b495c55?rule=web_412x257	Flat en Casco Histórico  - Ribera - San Basilio	Flat	piso	f	\N	Casco Histórico  - Ribera - San Basilio	\N	37.883283713	-4.769299574	Ribera	{Ribera}	coordenadas	178900	\N	83	3	\N	1	\N	\N	\N	mencionado	reformado	{+reformado,+patio,+azotea,+garaje,+trastero}	{}	193423	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.892+01	\N	2026-12-03 18:45:38.892+01	0	\N	\N	\N	\N	INMOLIKE	{https://static.fotocasa.es/images/ads/57e5c31b-b56c-42ff-a34b-7e243b495c55?rule=web_412x257,https://static.fotocasa.es/images/ads/e0e0d9ae-cea4-492c-aefb-2b0b0f05eebc?rule=web_412x257,https://static.fotocasa.es/images/ads/32b228db-d7c7-4bd3-84e5-d8e2762e508e?rule=web_412x257,https://static.fotocasa.es/images/ads/1795edb2-3e83-46a8-9c49-723938d44ae5?rule=web_412x257,https://static.fotocasa.es/images/ads/c7d34cb9-7046-4797-9b2e-f30d637d3c01?rule=web_412x257}	{068ebd9b7a9ab361,88cbc376d6e6a321,c6e5ce07121f1c1e,86ecc8fec29a46ce,c65c4acbf8f6bb39}
fotocasa:191504293	fotocasa	191504293	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-ascensor/191504293/d	https://static.fotocasa.es/images/ads/e639d87c-efe8-40cb-a5cb-62cf92b1496c?rule=web_412x257	Flat en Fuensanta- Arcángel	Flat	piso	f	\N	Fuensanta- Arcángel	\N	37.880195749990484	-4.765295267683069	Arcángel	{Arcángel}	coordenadas	175000	\N	80	3	\N	1	\N	\N	1	incluido	buena	{+terraza,+garaje}	{}	189250	ITP 7,0 %	6400	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.894+01	\N	2026-12-03 18:45:38.894+01	0	\N	\N	\N	\N	INMOLIKE	{https://static.fotocasa.es/images/ads/e639d87c-efe8-40cb-a5cb-62cf92b1496c?rule=web_412x257,https://static.fotocasa.es/images/ads/194f456b-07d6-40f7-99c2-dfd54d2ea5e7?rule=web_412x257,https://static.fotocasa.es/images/ads/20984804-92c9-4b14-b8cd-079f0048fc27?rule=web_412x257,https://static.fotocasa.es/images/ads/52103c53-1007-4af9-a334-db888750b24f?rule=web_412x257,https://static.fotocasa.es/images/ads/485603b6-cd25-464f-8641-d0620936c7d8?rule=web_412x257}	{1b0b191d1d1d3b3d,0e7c38b838dc87e7,bd393b39fdff3f3f,090d0b0b0f0b0b3b,1c6d39f878fc064f}
fotocasa:191317586	fotocasa	191317586	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-terraza-trastero-patio-piscina-amueblado/191317586/d	https://static.fotocasa.es/images/ads/a3cce531-ef2b-41a8-bad8-7a0099d79738?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.856484179584456	-4.8773747539379855	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	130000	\N	125	2	\N	1	\N	\N	\N	incluido	buena	{+garaje,+terraza,+patio,+jardin,+trastero,+piscina}	{}	136550	ITP 3,5 %	10000	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.907+01	\N	2026-12-03 18:45:38.907+01	0	\N	\N	\N	\N	Inmobiliaria Barin	{https://static.fotocasa.es/images/ads/a3cce531-ef2b-41a8-bad8-7a0099d79738?rule=web_412x257,https://static.fotocasa.es/images/ads/d4cc898d-f8f1-4647-ad9d-0b4318c74214?rule=web_412x257,https://static.fotocasa.es/images/ads/a25f1ce0-5309-4d36-99ec-616b68127833?rule=web_412x257,https://static.fotocasa.es/images/ads/5bfbff7b-80cd-4e0d-a826-d61a6010666c?rule=web_412x257,https://static.fotocasa.es/images/ads/2536c14a-4254-471a-b31e-d5a9225fb731?rule=web_412x257}	{809d1f960e2e6f09,3317bf93ec091303,6d3d7f5c4e5e1f1f,833b3efedf1d0d27,f9998b2bab1979b9}
fotocasa:190095424	fotocasa	190095424	https://www.fotocasa.es/es/comprar/vivienda/cordoba/terraza-ascensor/190095424/d	https://static.fotocasa.es/images/ads/4a0b1022-38fd-4662-b7d5-4329ed62001b?rule=web_412x257	Flat en Fuensanta- Arcángel	Flat	piso	f	\N	Fuensanta- Arcángel	\N	37.88137096801276	-4.766565629563255	Arcángel	{Arcángel}	coordenadas	164500	\N	100	3	\N	1	\N	\N	1	mencionado	buena	{+terraza,+garaje}	{}	178015	ITP 7,0 %	8000	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.91+01	\N	2026-12-03 18:45:38.91+01	0	\N	\N	\N	\N	CASA DE ANDALUCIA	{https://static.fotocasa.es/images/ads/4a0b1022-38fd-4662-b7d5-4329ed62001b?rule=web_412x257,https://static.fotocasa.es/images/ads/47fb0f68-9ad3-4dc6-a327-b5dc05293e44?rule=web_412x257,https://static.fotocasa.es/images/ads/a0cc3cc1-4693-49b5-a6eb-166a300a54ae?rule=web_412x257,https://static.fotocasa.es/images/ads/f4e01bef-885f-4a34-b8af-1f659f30dba5?rule=web_412x257,https://static.fotocasa.es/images/ads/afebfcc4-01da-498d-93da-553cc922b5d1?rule=web_412x257}	{3f2c64242f0e2e0f,1c6c6d6d6e2f0f07,7f4dc8494f1c4f0f,67333c341d1c1c1d,9f8fbd999398333f}
fotocasa:191232734	fotocasa	191232734	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-patio/191232734/d	https://static.fotocasa.es/images/ads/996c78ca-6262-4690-8d01-f3a56073f5c9?rule=web_412x257	Flat en Casco Histórico  - Ribera - San Basilio	Flat	piso	f	\N	Casco Histórico  - Ribera - San Basilio	\N	37.883283713	-4.769299574	Ribera	{Ribera}	coordenadas	178900	\N	83	3	\N	1	\N	\N	\N	mencionado	reformado	{+reformado,+patio,+azotea,+garaje,+trastero}	{}	193423	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.902+01	\N	2026-12-03 18:45:38.902+01	0	\N	\N	\N	\N	LAMSA INMOBILIARIA	{https://static.fotocasa.es/images/ads/996c78ca-6262-4690-8d01-f3a56073f5c9?rule=web_412x257,https://static.fotocasa.es/images/ads/f9128597-047f-4adf-901a-62f86bc18998?rule=web_412x257,https://static.fotocasa.es/images/ads/1cff5f74-80a8-4bec-80c5-c7ac8c98dcb8?rule=web_412x257,https://static.fotocasa.es/images/ads/c6c2d828-4ce6-4a61-9814-7a2583d9cfda?rule=web_412x257,https://static.fotocasa.es/images/ads/19e88064-6cf6-4687-8f3a-9eaffbdfa35f?rule=web_412x257}	{068ebd9b7a9ab361,88cbc376d6e6a321,c6e5ce07121f1c1e,86ecc8fec29a46ce,c65c4acbf8f6bb39}
fotocasa:190321518	fotocasa	190321518	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-terraza/190321518/d	https://static.fotocasa.es/images/ads/2a5c1faf-3020-4b0a-9811-2731b41292fa?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.89056485047773	-4.789886097146575	Las Margaritas	{"Las Margaritas"}	coordenadas	118000	\N	77	3	\N	1	\N	\N	\N	mencionado	desconocido	{+terraza,+garaje}	{}	124130	ITP 3,5 %	11550	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.904+01	\N	2026-12-03 18:45:38.904+01	0	\N	\N	\N	\N	INMOSÍ	{https://static.fotocasa.es/images/ads/2a5c1faf-3020-4b0a-9811-2731b41292fa?rule=web_412x257,https://static.fotocasa.es/images/ads/f7971a49-cf05-4397-b21c-306b30dd4a7d?rule=web_412x257,https://static.fotocasa.es/images/ads/700d4afb-45ee-414f-a0f6-8e93c7151cc7?rule=web_412x257,https://static.fotocasa.es/images/ads/ac85a0de-50c0-4286-ae22-a482fcb6b718?rule=web_412x257,https://static.fotocasa.es/images/ads/fe004c42-7a69-4a4b-9de8-f59a483963eb?rule=web_412x257}	{1d0d1d18189b1e1a,804081da52f3e171,353736266666268c,fdfdffffeee6fedb,b9796c4dc7cfc373}
fotocasa:189655921	fotocasa	189655921	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-jardin-trastero-patio-piscina-amueblado/189655921/d	https://static.fotocasa.es/images/ads/db714563-f97b-4de1-b883-96ff766b101a?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.93365957548501	-4.682106989114243	Alcolea	{Alcolea}	coordenadas (pedanía)	195000	\N	270	4	\N	1	\N	\N	\N	incluido	buena	{+jardin,+piscina,+patio,+garaje,+trastero}	{}	210650	ITP 7,0 %	21600	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.915+01	\N	2026-12-03 18:45:38.915+01	0	\N	\N	\N	\N	INMOBILIARIA CONCEPCIÓN	{https://static.fotocasa.es/images/ads/db714563-f97b-4de1-b883-96ff766b101a?rule=web_412x257,https://static.fotocasa.es/images/ads/0fb6ee93-f11a-4f9c-8c8b-afcefe8779b0?rule=web_412x257,https://static.fotocasa.es/images/ads/ef046af1-ecbb-4432-9867-8fce6a7abfee?rule=web_412x257,https://static.fotocasa.es/images/ads/c06b7620-a86a-47fd-9924-7bbe8b4ce5b8?rule=web_412x257,https://static.fotocasa.es/images/ads/de276db1-45e3-4ac6-b490-1c097248f5db?rule=web_412x257}	{2b581818f0830313,44f4f5f7fcecbc23,cc8c8c8c8c8c8c8c,19c3c3a381a4a3a3,c9a1313393393c7c}
fotocasa:190875672	fotocasa	190875672	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-terraza-trastero-zona-comunitaria-no-amueblado/190875672/d	https://static.fotocasa.es/images/ads/cd732e95-6939-4d6f-be95-5d948ea7efca?rule=web_412x257	Flat en Fuensanta- Arcángel	Flat	piso	f	\N	Fuensanta- Arcángel	\N	37.880990826797515	-4.765692695702112	Arcángel	{Arcángel}	coordenadas	163000	\N	78	3	\N	1	\N	\N	\N	mencionado	reformado	{+reformado,+garaje,+trastero,+terraza}	{}	176410	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.918+01	\N	2026-12-03 18:45:38.918+01	0	\N	\N	\N	\N	Inmobiliaria Seneca	{https://static.fotocasa.es/images/ads/cd732e95-6939-4d6f-be95-5d948ea7efca?rule=web_412x257,https://static.fotocasa.es/images/ads/782f3e72-7bb4-4002-bf06-1531ae22f2fc?rule=web_412x257,https://static.fotocasa.es/images/ads/a1495019-4e01-4a89-a4aa-08b8e86fb134?rule=web_412x257,https://static.fotocasa.es/images/ads/dd4794a9-0cae-494d-a9bf-2d168629be2f?rule=web_412x257,https://static.fotocasa.es/images/ads/8542923f-5fe7-46a8-9eae-f03228a2de21?rule=web_412x257}	{8d8d8d8d8a862128,4e1e1c1edc8e1f76,6372707060645437,1373515353535333,9b9b8baba30e9f9f}
fotocasa:191565330	fotocasa	191565330	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-terraza-ascensor-amueblado/191565330/d	https://static.fotocasa.es/images/ads/4d0bfdef-7602-450b-a551-40ac1a81bb96?rule=web_412x257	Flat en Viñuela - Rescatado	Flat	piso	f	\N	Viñuela - Rescatado	\N	37.8905828	-4.7601491	Viñuela-Rescatado	{Viñuela-Rescatado}	coordenadas	189900	\N	89	3	\N	1	\N	\N	1	mencionado	reformado	{+reformado,+terraza,+garaje}	{}	205193	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.92+01	\N	2026-12-03 18:45:38.92+01	0	\N	\N	\N	\N	Tempus Inmobiliaria	{https://static.fotocasa.es/images/ads/4d0bfdef-7602-450b-a551-40ac1a81bb96?rule=web_412x257,https://static.fotocasa.es/images/ads/4ff53815-add1-496f-b8b0-e2248b91d46f?rule=web_412x257,https://static.fotocasa.es/images/ads/1984e5d3-8eb4-41b9-aa23-41d4121ce3b6?rule=web_412x257,https://static.fotocasa.es/images/ads/5c30906e-6d58-4204-8c74-e5b6f59945a5?rule=web_412x257,https://static.fotocasa.es/images/ads/e7910498-3310-42cd-93e2-d8633281911f?rule=web_412x257}	{9090089c94dc3c3c,cec6c6c6e6c60607,1963333329993838,071f61618525b992,1919193959d1b434}
fotocasa:191546067	fotocasa	191546067	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-patio/191546067/d	https://static.fotocasa.es/images/ads/5c0c32ad-86c4-486e-9b4f-3f067381f0e1?rule=web_412x257	Flat en Casco Histórico  - Ribera - San Basilio	Flat	piso	f	\N	Casco Histórico  - Ribera - San Basilio	\N	37.883283713	-4.769299574	Ribera	{Ribera}	coordenadas	178900	\N	83	3	\N	1	\N	\N	\N	mencionado	reformado	{+reformado,+patio,+azotea,+garaje,+trastero}	{}	193423	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.923+01	\N	2026-12-03 18:45:38.923+01	0	\N	\N	\N	\N	INMOBILIARIA ARANDA	{https://static.fotocasa.es/images/ads/5c0c32ad-86c4-486e-9b4f-3f067381f0e1?rule=web_412x257,https://static.fotocasa.es/images/ads/5c0dcaa8-1a5d-4aa8-8b73-6415439b7dbe?rule=web_412x257,https://static.fotocasa.es/images/ads/2e006cbf-228c-4aad-9693-ff627c2a1182?rule=web_412x257,https://static.fotocasa.es/images/ads/3be92a0e-85d6-4caf-9aa0-ed1918f499ad?rule=web_412x257,https://static.fotocasa.es/images/ads/f722deb3-d840-458b-94e0-9608061f8101?rule=web_412x257}	{068ebd9b7a9ab361,88cbc376d6e6a321,c6e5ce07121f1c1e,86ecc8fec29a46ce,c65c4acbf8f6bb39}
fotocasa:191417888	fotocasa	191417888	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-jardin-trastero-amueblado/191417888/d	https://static.fotocasa.es/images/ads/6abe8b61-0bb6-40b6-a9d6-6ad071e569cb?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.853202578253544	-4.835170153382611	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	83500	\N	90	2	\N	1	\N	\N	\N	incluido	buena	{+jardin,+piscina,+garaje,+trastero}	{}	88423	ITP 3,5 %	7200	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.913+01	\N	2026-12-03 18:45:38.913+01	0	\N	\N	\N	\N	INMOBILIARIA NEW HOUSE	{https://static.fotocasa.es/images/ads/6abe8b61-0bb6-40b6-a9d6-6ad071e569cb?rule=web_412x257,https://static.fotocasa.es/images/ads/652608dd-6237-4b21-9b51-668c1ec09d2e?rule=web_412x257,https://static.fotocasa.es/images/ads/0ba4404c-cfd3-4eb5-a6f5-8e43174b2c60?rule=web_412x257,https://static.fotocasa.es/images/ads/2dc5738f-9375-4d33-baa6-ae551cea4783?rule=web_412x257,https://static.fotocasa.es/images/ads/5c53ef04-4125-4858-bc6a-b5d0edc00981?rule=web_412x257}	{1f3f3f171c584e9f,2f23072bcfdc18c1,2103630b2b23a6a6,fdbdadafd7b6d79f,9cb494941417971b}
fotocasa:191184814	fotocasa	191184814	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-trastero-patio-piscina-amueblado/191184814/d	https://static.fotocasa.es/images/ads/026ec534-b3a4-4a81-be6e-dc7e38a4290f?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.9536741776578	-4.673453209974557	Alcolea	{Alcolea}	coordenadas (pedanía)	209000	\N	160	4	\N	1	\N	\N	\N	incluido	buena	{+piscina,+balcon,+patio,+garaje,+trastero}	{}	225630	ITP 7,0 %	12800	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.928+01	\N	2026-12-03 18:45:38.928+01	0	\N	\N	\N	\N	Inmobiliaria Barin	{https://static.fotocasa.es/images/ads/026ec534-b3a4-4a81-be6e-dc7e38a4290f?rule=web_412x257,https://static.fotocasa.es/images/ads/4820b608-533e-49dd-840f-27569362434b?rule=web_412x257,https://static.fotocasa.es/images/ads/65cd0796-d50e-4802-9851-7b016448dfe7?rule=web_412x257,https://static.fotocasa.es/images/ads/d00f2114-e5a8-4145-a30a-c86869be160d?rule=web_412x257,https://static.fotocasa.es/images/ads/78cae2ed-cd97-4be3-9dda-29d4fbf1d179?rule=web_412x257}	{844de9eccd252120,43959dade9930707,3a5262665c7c381a,870f0b4a8eb4367e,3361697373637353}
fotocasa:191531233	fotocasa	191531233	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-patio/191531233/d	https://static.fotocasa.es/images/ads/eaac6cfa-c75a-4bfe-a736-a9bfd6e14620?rule=web_412x257	Flat en Casco Histórico  - Ribera - San Basilio	Flat	piso	f	\N	Casco Histórico  - Ribera - San Basilio	\N	37.88468810561668	-4.767722249717052	La Magdalena	{"La Magdalena"}	coordenadas	178900	\N	83	3	\N	1	\N	\N	\N	mencionado	reformado	{+reformado,+patio,+azotea,+garaje,+trastero}	{}	193423	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.931+01	\N	2026-12-03 18:45:38.931+01	0	\N	\N	\N	\N	EMFISA	{https://static.fotocasa.es/images/ads/eaac6cfa-c75a-4bfe-a736-a9bfd6e14620?rule=web_412x257,https://static.fotocasa.es/images/ads/53ce12e8-6bc7-4433-aa7c-1c7f8b4b5c83?rule=web_412x257,https://static.fotocasa.es/images/ads/906d083a-1424-4a8c-b928-aab8dd78945a?rule=web_412x257,https://static.fotocasa.es/images/ads/aa94f8e4-66b0-4824-a3d9-b1dc014161bd?rule=web_412x257,https://static.fotocasa.es/images/ads/39d36bd6-c3ed-458d-96fb-0ae7719d275d?rule=web_412x257}	{c6e5ce07121f1c1e,068ebd9b7a9ab361,88cbc376d6e6a321,86ecc8fec29a46ce,c65c4acbf8f6bb39}
fotocasa:188994433	fotocasa	188994433	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-terraza-trastero-amueblado/188994433/d	https://static.fotocasa.es/images/ads/7489b040-7efe-4d45-8691-81466db69876?rule=web_412x257	House_Chalet en Sta. Marina - San Andrés - San Pablo - San Lorenzo	House_Chalet	casa	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.89120600420868	-4.769036995605413	San Lorenzo	{"San Lorenzo"}	coordenadas	198000	\N	90	2	\N	1	\N	\N	\N	mencionado	buena	{+azotea,+garaje,+trastero,+terraza}	{}	213860	ITP 7,0 %	7200	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.933+01	\N	2026-12-03 18:45:38.933+01	0	\N	\N	\N	\N	CASACOR INMOBILIARIA	{https://static.fotocasa.es/images/ads/7489b040-7efe-4d45-8691-81466db69876?rule=web_412x257,https://static.fotocasa.es/images/ads/5ddad0b5-9d9c-4838-a1b7-8e83be2155d7?rule=web_412x257,https://static.fotocasa.es/images/ads/3f61d19d-5144-4d4a-afff-5a8657f5ee62?rule=web_412x257,https://static.fotocasa.es/images/ads/63b81228-bdc2-4de9-b8da-b72f804722ea?rule=web_412x257,https://static.fotocasa.es/images/ads/31212326-aede-45ab-83a6-ec745eba9a0b?rule=web_412x257}	{2babab9d130f1307,f8bba6b6cb3d3c1c,0f7ffbc9f6fadfc6,677f7b7b7b72fe9e,b931732703f8f731}
fotocasa:191327013	fotocasa	191327013	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-terraza-trastero-patio-amueblado/191327013/d	https://static.fotocasa.es/images/ads/74a41b2c-c97d-4ab3-a6d8-d9b342700d54?rule=web_412x257	Flat en Fuensanta- Arcángel	Flat	piso	f	\N	Fuensanta- Arcángel	\N	37.880998588014435	-4.7644308320874185	Arcángel	{Arcángel}	coordenadas	163000	\N	80	3	\N	1	\N	\N	\N	incluido	reformado	{+reformado,+patio,+terraza,+garaje,+trastero,+balcon}	{}	176410	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.936+01	\N	2026-12-03 18:45:38.936+01	0	\N	\N	\N	\N	Real Estate 7D	{https://static.fotocasa.es/images/ads/74a41b2c-c97d-4ab3-a6d8-d9b342700d54?rule=web_412x257,https://static.fotocasa.es/images/ads/09dafe36-370c-4f86-8818-9853545e368f?rule=web_412x257,https://static.fotocasa.es/images/ads/bdd9568e-9434-457f-808e-8daa64f75236?rule=web_412x257,https://static.fotocasa.es/images/ads/bb9ead3a-17e9-42fc-a35f-e3c87feaebe7?rule=web_412x257,https://static.fotocasa.es/images/ads/e8b474ad-e367-4602-8d87-ce86868193f2?rule=web_412x257}	{318bcbf9b8270747,1a9a8e8686962606,bf333332368e8e8e,4f4dc3c3c1c18993,01313b11132b1149}
fotocasa:191556581	fotocasa	191556581	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-patio/191556581/d	https://static.fotocasa.es/images/ads/61c23036-dc8e-4813-9483-6a5e0e0b65cd?rule=web_412x257	Flat en Casco Histórico  - Ribera - San Basilio	Flat	piso	f	\N	Casco Histórico  - Ribera - San Basilio	\N	37.883154022608316	-4.769171309306437	Ribera	{Ribera}	coordenadas	178900	\N	83	3	\N	1	\N	\N	\N	mencionado	reformado	{+reformado,+patio,+azotea,+garaje,+trastero}	{}	193423	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.925+01	\N	2026-12-03 18:45:38.925+01	0	\N	\N	\N	\N	INMOSÍ	{https://static.fotocasa.es/images/ads/61c23036-dc8e-4813-9483-6a5e0e0b65cd?rule=web_412x257,https://static.fotocasa.es/images/ads/124458af-40a6-4b50-97c1-0447a1e83d93?rule=web_412x257,https://static.fotocasa.es/images/ads/daa090db-2ab7-48b5-b304-9e07776ad25e?rule=web_412x257,https://static.fotocasa.es/images/ads/a970cb80-7baf-4459-acd3-276dfbeed13b?rule=web_412x257,https://static.fotocasa.es/images/ads/4a0f1a60-2f6d-4ebd-ad16-6602daa3f691?rule=web_412x257}	{86ecc8fec29a46ce,068ebd9b7a9ab361,c65c4acbf8f6bb39,c6e5ce07121f1c1e,472dacbc38787c64}
fotocasa:187140380	fotocasa	187140380	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza-trastero-patio-television/187140380/d	https://static.fotocasa.es/images/ads/8c7bde50-f89f-4aef-9881-6f72a0d78ca0?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.86439457062772	-4.8779016948416345	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	105000	\N	84	3	\N	1	\N	\N	\N	incluido	desconocido	{+patio,+terraza,+azotea,+garaje,+trastero}	{}	110675	ITP 3,5 %	12600	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.941+01	\N	2026-12-03 18:45:38.941+01	0	\N	\N	\N	\N	PURI VALLEJO & CO INMOBILIARIA	{https://static.fotocasa.es/images/ads/8c7bde50-f89f-4aef-9881-6f72a0d78ca0?rule=web_412x257,https://static.fotocasa.es/images/ads/80c49863-191c-41f4-9b35-04f8d431ce85?rule=web_412x257,https://static.fotocasa.es/images/ads/78c21dbb-0526-4caf-b79e-656afa2bc43f?rule=web_412x257,https://static.fotocasa.es/images/ads/c913354f-c340-4fb4-a5a7-e7b59d87365f?rule=web_412x257,https://static.fotocasa.es/images/ads/f41e6e82-e045-474c-9c58-536c6a396e90?rule=web_412x257}	{3252808c8c2c367f,54543c8ccc4c0607,45050581c9e8d8df,f8700041090c0000,72f2f2727a0c0f0f}
fotocasa:191026376	fotocasa	191026376	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-terraza-patio/191026376/d	https://static.fotocasa.es/images/ads/c3aa3170-c668-4583-a130-c46ce911aa0f?rule=web_412x257	House_Chalet en Campo de la Verdad - Miraflores	House_Chalet	casa	f	\N	Campo de la Verdad - Miraflores	\N	37.871266144113996	-4.772433963406183	Fray Albino	{"Fray Albino"}	coordenadas	204000	\N	120	3	\N	1	\N	\N	\N	incluido	reformado	{+reformado,+terraza,+patio,+garaje}	{}	220280	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.943+01	\N	2026-12-03 18:45:38.943+01	0	\N	\N	\N	\N	INMOVIDA	{https://static.fotocasa.es/images/ads/c3aa3170-c668-4583-a130-c46ce911aa0f?rule=web_412x257,https://static.fotocasa.es/images/ads/1ac0e699-b415-4ffc-866b-cffe26735259?rule=web_412x257,https://static.fotocasa.es/images/ads/7265af07-bf69-4f17-92ba-c6e6ad9ec95b?rule=web_412x257,https://static.fotocasa.es/images/ads/5dd09047-5ad7-4bc3-aad4-6f8f99c76277?rule=web_412x257,https://static.fotocasa.es/images/ads/a61767a7-ff83-4bc7-8185-681dc2a24a5a?rule=web_412x257}	{3d3b3b381cececed,c6c6c2c061e0e0e4,d7c78e8c0e8c968d,3b39787979797978,b2b2b2f2f2e2e2d2}
fotocasa:185674076	fotocasa	185674076	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking/185674076/d	https://static.fotocasa.es/images/ads/1e399af3-b159-4546-b74d-e9286ace7d1c?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.927097872653746	-4.6522588497662145	Alcolea	{Alcolea}	coordenadas (pedanía)	168000	\N	256	3	\N	1	\N	\N	\N	incluido	desconocido	{+patio,+garaje}	{}	181760	ITP 7,0 %	38400	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.946+01	\N	2026-12-03 18:45:38.946+01	0	\N	\N	\N	\N	Altamira by doValue	{https://static.fotocasa.es/images/ads/1e399af3-b159-4546-b74d-e9286ace7d1c?rule=web_412x257,https://static.fotocasa.es/images/ads/761d7ccb-1c8e-4814-9c13-120a46877dde?rule=web_412x257,https://static.fotocasa.es/images/ads/c0e7a5f6-6ed4-4aad-b06a-82e4e39097ff?rule=web_412x257,https://static.fotocasa.es/images/ads/7f5e326a-d7f9-49b6-9a26-e450d4bc4c25?rule=web_412x257,https://static.fotocasa.es/images/ads/7db555a5-c9f1-4e0c-9175-6f279dfd5acc?rule=web_412x257}	{98ba99bb39596849,2302c26743261715,81838ec8c27a5611,5d1919191919381e,da1a5e4c6c7c65c9}
fotocasa:190711124	fotocasa	190711124	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-jardin-trastero-piscina/190711124/d	https://static.fotocasa.es/images/anuncio/2026/09/09/190711124/5003033368.jpg?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.85431543314829	-4.835933504458209	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	120000	\N	700	3	\N	1	\N	\N	\N	incluido	desconocido	{+piscina,+jardin,+garaje,+trastero}	{}	126200	ITP 3,5 %	105000	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.949+01	\N	2026-12-03 18:45:38.949+01	0	\N	\N	\N	\N	Particular	{https://static.fotocasa.es/images/anuncio/2026/09/09/190711124/5003033368.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/09/09/190711124/5003033396.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/09/09/190711124/5003033398.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/09/09/190711124/5003033399.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/09/09/190711124/5003033401.jpg?rule=web_412x257}	{fcc7c3ccb6b3b38f,030b19191c9c97c7,7f3e7e5e5e7e7f36,0b0b93238b858587,39393971f81c1c1c}
fotocasa:191530183	fotocasa	191530183	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/patio-no-amueblado/191530183/d	https://static.fotocasa.es/images/ads/fce50575-504e-4c2c-9ce3-5bf87d6c2472?rule=web_412x257	Flat en Casco Histórico  - Ribera - San Basilio	Flat	piso	f	\N	Casco Histórico  - Ribera - San Basilio	\N	37.8812618985763	-4.771107319333086	Ribera	{Ribera}	coordenadas	178900	\N	83	3	\N	1	\N	\N	\N	mencionado	reformado	{+reformado,+patio,+azotea,+garaje,+trastero}	{}	193423	ITP 7,0 %	0	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.938+01	\N	2026-12-03 18:45:38.938+01	0	\N	\N	\N	\N	SÓCIALCASA INMOBILIARIA	{https://static.fotocasa.es/images/ads/fce50575-504e-4c2c-9ce3-5bf87d6c2472?rule=web_412x257,https://static.fotocasa.es/images/ads/ac4a8542-4854-4f54-bf06-ba5ce7ff2816?rule=web_412x257,https://static.fotocasa.es/images/ads/1c13fd9c-35ce-47f0-9168-2102b260f596?rule=web_412x257,https://static.fotocasa.es/images/ads/3afd0fb1-429f-4729-bd5f-5b8abd8de922?rule=web_412x257,https://static.fotocasa.es/images/ads/dc48ec56-89c0-4431-ad91-e3b76a6e881e?rule=web_412x257}	{9e466627190d6575,068ebd9b7a9ab361,88cbc376d6e6a321,c6e5ce07121f1c1e,86ecc8fec29a46ce}
fotocasa:190864960	fotocasa	190864960	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking-terraza-ascensor-no-amueblado/190864960/d	https://static.fotocasa.es/images/ads/84fe51a2-2778-4125-9f09-278d063a8d7e?rule=web_412x257	Flat en Vista Alegre - Parque Cruz Conde	Flat	piso	f	\N	Vista Alegre - Parque Cruz Conde	\N	37.8701341	-4.7917752	Parque Cruz Conde	{"Parque Cruz Conde"}	coordenadas	168000	\N	90	2	\N	1	\N	\N	1	incluido	actualizar	{+terraza,+garaje}	{}	181760	ITP 7,0 %	22500	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.954+01	\N	2026-12-03 18:45:38.954+01	0	\N	\N	\N	\N	José Luis Monedero Agente Inmobiliario	{https://static.fotocasa.es/images/ads/84fe51a2-2778-4125-9f09-278d063a8d7e?rule=web_412x257,https://static.fotocasa.es/images/ads/9deb36b1-ee75-468f-b00f-36559d124a90?rule=web_412x257,https://static.fotocasa.es/images/ads/642da300-4482-4b3c-bc71-74c87a9cd278?rule=web_412x257,https://static.fotocasa.es/images/ads/ba904b2e-5a0d-4ebd-aa78-d971e2014dee?rule=web_412x257,https://static.fotocasa.es/images/ads/f32b004a-bfbc-44bf-8a91-e21b7d205650?rule=web_412x257}	{fe5f1f07686d396e,1f1f17171f1f1f1f,1f17575757979797,4b4b4b4b494bcf8b,717d5d49490d1fcf}
fotocasa:187857576	fotocasa	187857576	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-amueblado/187857576/d	https://static.fotocasa.es/images/ads/23c82505-83dd-48dd-8333-65ecee1f0990?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.8542452	-4.8341552	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	205000	\N	98	2	\N	1	\N	\N	\N	mencionado	buena	{+garaje,+piscina}	{}	221350	ITP 7,0 %	7840	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.956+01	\N	2026-12-03 18:45:38.956+01	0	\N	\N	\N	\N	InmayRafa	{https://static.fotocasa.es/images/ads/23c82505-83dd-48dd-8333-65ecee1f0990?rule=web_412x257,https://static.fotocasa.es/images/ads/83deeffd-39ff-47db-8db8-f745b7e33671?rule=web_412x257,https://static.fotocasa.es/images/ads/5ed4913c-ebc2-46fc-9d81-c9bc451faea1?rule=web_412x257,https://static.fotocasa.es/images/ads/b3a8421b-f6c2-4b74-9a85-ceae3ac845a9?rule=web_412x257,https://static.fotocasa.es/images/ads/c7a43ba5-2b39-431b-892d-bf2fe4427ca8?rule=web_412x257}	{6cc6c28382e03c37,17179793929e9b2f,8898d77b0f5f830b,3d3f393c9b9b5b4b,2bab0b3b189810f2}
fotocasa:191302348	fotocasa	191302348	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza-trastero-piscina-no-amueblado/191302348/d	https://static.fotocasa.es/images/ads/acef6bc2-04b0-430d-9d4c-0d3b61f7e8ab?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.94872342143254	-4.6758421314700245	Alcolea	{Alcolea}	coordenadas (pedanía)	209000	\N	160	4	\N	1	\N	\N	\N	incluido	buena	{+terraza,+balcon,+garaje,+jardin,+piscina,+trastero}	{}	225630	ITP 7,0 %	12800	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.959+01	\N	2026-12-03 18:45:38.959+01	0	\N	\N	\N	\N	Casabel inmobiliaria	{https://static.fotocasa.es/images/ads/acef6bc2-04b0-430d-9d4c-0d3b61f7e8ab?rule=web_412x257,https://static.fotocasa.es/images/ads/763fae4c-2be1-4909-ab62-a5f6c1707fea?rule=web_412x257,https://static.fotocasa.es/images/ads/5bd01692-5075-4da6-acbe-3052ccf11186?rule=web_412x257,https://static.fotocasa.es/images/ads/95f22268-8262-4a0b-9b0f-d6accd18a633?rule=web_412x257,https://static.fotocasa.es/images/ads/9eaf6f48-8494-4088-8528-6ae378e5168d?rule=web_412x257}	{4cbde6ece0eba84b,f3ec1f312363e33f,364647b40c5fe1e4,1b1e8c9e8e2e3424,231f473579cecec8}
fotocasa:188190770	fotocasa	188190770	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-jardin-piscina-amueblado/188190770/d	https://static.fotocasa.es/images/ads/5884bc94-dfb6-40e7-b130-2e9629d4f45c?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.868022458589245	-4.869759572469309	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	180000	\N	100	3	\N	1	\N	\N	\N	incluido	buena	{+garaje,+piscina,+trastero,+jardin}	{}	194600	ITP 7,0 %	8000	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.961+01	\N	2026-12-03 18:45:38.961+01	0	\N	\N	\N	\N	InmayRafa	{https://static.fotocasa.es/images/ads/5884bc94-dfb6-40e7-b130-2e9629d4f45c?rule=web_412x257,https://static.fotocasa.es/images/ads/faddb581-6f10-4498-933a-766c41c83c0c?rule=web_412x257,https://static.fotocasa.es/images/ads/4f4e14d2-f8b7-4cf2-9611-c016750e7d7e?rule=web_412x257,https://static.fotocasa.es/images/ads/e2feaa7c-dc88-432c-be18-09897a2f563b?rule=web_412x257,https://static.fotocasa.es/images/ads/69f14f04-91d8-44fe-8bde-fd92be035c09?rule=web_412x257}	{dcd91c8cce2f3918,a3b3b363e36266c7,031bc7d89b8783a3,69e4ecce2ce6e2e2,c49099d8c0c0c0c0}
fotocasa:191228752	fotocasa	191228752	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-jardin-terraza-trastero-piscina-amueblado/191228752/d	https://static.fotocasa.es/images/anuncio/2026/10/27/191228752/5042499074.jpg?rule=web_412x257	SemidetachedHouse en Alcolea	SemidetachedHouse	casa	f	\N	Alcolea	\N	37.94404938854149	-4.675302784183758	Alcolea	{Alcolea}	coordenadas (pedanía)	204000	\N	105	4	\N	1	\N	\N	\N	incluido	desconocido	{+terraza,+garaje,+piscina,+trastero,+jardin}	{}	220280	ITP 7,0 %	15750	activo	2026-12-03 17:21:32.233066+01	2026-12-03 18:45:38.951+01	\N	2026-12-03 18:45:38.951+01	0	\N	\N	\N	\N	Particular	{https://static.fotocasa.es/images/anuncio/2026/10/27/191228752/5042499074.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/10/27/191228752/5042499076.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/10/27/191228752/5042499082.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/10/27/191228752/5042499083.jpg?rule=web_412x257,https://static.fotocasa.es/images/anuncio/2026/10/27/191228752/5042499084.jpg?rule=web_412x257}	{0c1e26253464c686,64e4b1899ad1c988,b090050d8c8c0903,7831a5a624183420,1b1e8c968e0e3424}
\.


--
-- Data for Name: cambio; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cambio (id, anuncio_clave, escaneo_id, fecha, tipo, antes, despues) FROM stdin;
1	idealista:113009333	1	2026-12-03 12:15:11.211586+01	nuevo	\N	{"precio": 139900}
2	idealista:113100958	1	2026-12-03 12:15:11.211586+01	nuevo	\N	{"precio": 170000}
3	idealista:108028426	1	2026-12-03 12:15:11.211586+01	nuevo	\N	{"precio": 165000}
4	idealista:112610892	1	2026-12-03 12:15:11.211586+01	nuevo	\N	{"precio": 186000}
5	idealista:112607562	1	2026-12-03 12:15:11.211586+01	nuevo	\N	{"precio": 186000}
6	idealista:112971840	1	2026-12-03 12:15:11.211586+01	nuevo	\N	{"precio": 178900}
7	idealista:113172566	1	2026-12-03 12:15:11.211586+01	nuevo	\N	{"precio": 163000}
8	idealista:112747977	1	2026-12-03 12:15:11.211586+01	nuevo	\N	{"precio": 168000}
9	idealista:110677758	1	2026-12-03 12:15:11.211586+01	nuevo	\N	{"precio": 153500}
10	idealista:108842841	1	2026-12-03 12:15:11.211586+01	nuevo	\N	{"precio": 105000}
11	fotocasa:190394659	2	2026-12-03 12:20:29.755273+01	nuevo	\N	{"precio": 169900}
12	fotocasa:190342301	2	2026-12-03 12:20:29.755273+01	nuevo	\N	{"precio": 169900}
13	fotocasa:190956687	2	2026-12-03 12:20:29.755273+01	nuevo	\N	{"precio": 186000}
14	fotocasa:190956331	2	2026-12-03 12:20:29.755273+01	nuevo	\N	{"precio": 186000}
15	fotocasa:191505496	2	2026-12-03 12:20:29.755273+01	nuevo	\N	{"precio": 138500}
16	fotocasa:191493204	2	2026-12-03 12:20:29.755273+01	nuevo	\N	{"precio": 174000}
17	fotocasa:191156858	2	2026-12-03 12:20:29.755273+01	nuevo	\N	{"precio": 126000}
18	fotocasa:190140276	2	2026-12-03 12:20:29.755273+01	nuevo	\N	{"precio": 115000}
19	fotocasa:183704548	2	2026-12-03 12:20:29.755273+01	nuevo	\N	{"precio": 158600}
20	fotocasa:191162952	2	2026-12-03 12:20:29.755273+01	nuevo	\N	{"precio": 144900}
24	idealista:112596062	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 163000}
25	idealista:112735209	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 180000}
26	idealista:113212139	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 199000}
27	idealista:112848010	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 200000}
28	idealista:102342391	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 199000}
29	idealista:107357390	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 168000}
30	idealista:112985957	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 180000}
31	idealista:112928764	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 180000}
32	idealista:112691199	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 180000}
33	idealista:108551041	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 183000}
34	idealista:108577186	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 144000}
35	idealista:113209623	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 190000}
36	idealista:113000493	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 200000}
37	idealista:112629128	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 189500}
38	idealista:112858511	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 138900}
39	idealista:111458634	8	2026-12-03 12:51:03.223619+01	nuevo	\N	{"precio": 205000}
40	fotocasa:191131207	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 139000}
41	fotocasa:191061068	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 154500}
42	fotocasa:191282779	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 212000}
43	fotocasa:163762516	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 190000}
44	fotocasa:191559737	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 197000}
45	fotocasa:190991811	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 165000}
46	fotocasa:189714357	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 205000}
47	fotocasa:189662059	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 138500}
48	fotocasa:191233973	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
49	fotocasa:185327914	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 109000}
50	fotocasa:190238007	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 195000}
51	fotocasa:191067861	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 199800}
52	fotocasa:190059835	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 190000}
53	fotocasa:191233939	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
54	fotocasa:191063598	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 192000}
55	fotocasa:189693536	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 205000}
56	fotocasa:189114774	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 205000}
57	fotocasa:188801262	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 204500}
58	fotocasa:190425885	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 199000}
59	fotocasa:191233935	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
60	fotocasa:191404238	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 149500}
61	fotocasa:190926258	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 140000}
62	fotocasa:191424300	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 212000}
63	fotocasa:190403710	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
64	fotocasa:191559868	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 202000}
65	fotocasa:190912322	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 150000}
66	fotocasa:190375540	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 135000}
67	fotocasa:191289995	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 199000}
68	fotocasa:164723938	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 155000}
69	fotocasa:182482068	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 210000}
70	fotocasa:191546068	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
71	fotocasa:191237211	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
72	fotocasa:191531680	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
73	fotocasa:191514713	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
74	fotocasa:191233850	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
75	fotocasa:191375896	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 212000}
76	fotocasa:191470853	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 212000}
77	fotocasa:191375947	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 212000}
78	fotocasa:189755812	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 165000}
79	fotocasa:191453131	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 155000}
80	fotocasa:191254257	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 183600}
81	fotocasa:190902967	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 160000}
82	fotocasa:191549027	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 165000}
83	fotocasa:191546731	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 165000}
84	fotocasa:191544007	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 165000}
85	fotocasa:191543460	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 165000}
86	fotocasa:191542612	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 165000}
87	fotocasa:191533468	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 165000}
88	fotocasa:191051536	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
89	fotocasa:186367074	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 189999}
90	fotocasa:188622012	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 210000}
91	fotocasa:191302043	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
92	fotocasa:191441037	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 160000}
93	fotocasa:188495915	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 183600}
94	fotocasa:190956289	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 75000}
95	fotocasa:190342300	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 208000}
96	fotocasa:189616959	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 179000}
97	fotocasa:191461823	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 215300}
98	fotocasa:191559846	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 200000}
99	fotocasa:191559772	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 199000}
100	fotocasa:191237444	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
101	fotocasa:191233526	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
102	fotocasa:191544163	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 199000}
103	fotocasa:190372374	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 214000}
104	fotocasa:189029392	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 160000}
105	fotocasa:189474877	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 204000}
106	fotocasa:191233646	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
107	fotocasa:189517740	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 211500}
108	fotocasa:165334258	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 200000}
109	fotocasa:165334113	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 200000}
110	fotocasa:190967319	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
111	fotocasa:190020532	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 98500}
112	fotocasa:191222056	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 190000}
113	fotocasa:186451633	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 202000}
114	fotocasa:182420909	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 204500}
115	fotocasa:182419675	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 123000}
116	fotocasa:182420365	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 204000}
117	fotocasa:182420802	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 195850}
118	fotocasa:187660088	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 140000}
119	fotocasa:187909287	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 155000}
120	fotocasa:188545781	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 150000}
121	fotocasa:187117833	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 183600}
122	fotocasa:185821052	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 190000}
123	fotocasa:189522990	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 205000}
124	fotocasa:184922585	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 119000}
125	fotocasa:189097150	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 190000}
126	fotocasa:190879170	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 140000}
127	fotocasa:177067647	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 160000}
128	fotocasa:190281279	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 195000}
129	fotocasa:191154610	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 110000}
130	fotocasa:191432838	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 215000}
131	fotocasa:191302266	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 165000}
132	fotocasa:191368816	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 198000}
133	fotocasa:191233649	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 180000}
134	fotocasa:190793071	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 205000}
135	fotocasa:188004713	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 205000}
136	fotocasa:187602515	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 189000}
137	fotocasa:189024830	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 199000}
138	fotocasa:189459970	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 170000}
139	fotocasa:187603124	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 193600}
140	fotocasa:189936930	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 215000}
141	fotocasa:186974823	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 195000}
142	fotocasa:189993511	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 153000}
143	fotocasa:189022301	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 199000}
144	fotocasa:182857067	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 140000}
145	fotocasa:185481078	9	2026-12-03 12:54:50.180278+01	nuevo	\N	{"precio": 174000}
146	idealista:109936524	12	2026-12-03 13:30:01.753486+01	nuevo	\N	{"precio": 160000}
147	idealista:109381856	12	2026-12-03 13:30:01.753486+01	nuevo	\N	{"precio": 140000}
148	idealista:112642336	12	2026-12-03 13:30:01.753486+01	nuevo	\N	{"precio": 140000}
149	idealista:111168185	12	2026-12-03 13:30:01.753486+01	nuevo	\N	{"precio": 135000}
150	idealista:109636454	12	2026-12-03 13:30:01.753486+01	nuevo	\N	{"precio": 155000}
151	fotocasa:184181580	13	2026-12-03 13:33:43.952427+01	nuevo	\N	{"precio": 199000}
152	obranuevaencordoba:residencial-alameda-de-azahara/esc1-primero-b	14	2026-12-03 13:34:41.458106+01	nuevo	\N	{"precio": 186000}
153	obranuevaencordoba:residencial-alameda-de-azahara/esc2-primero-e	14	2026-12-03 13:34:41.458106+01	nuevo	\N	{"precio": 186000}
154	obranuevaencordoba:edificio-conecta/esc2-2-c	14	2026-12-03 13:34:41.458106+01	nuevo	\N	{"precio": 171000}
155	obranuevaencordoba:edificio-conecta/esc2-3-b	14	2026-12-03 13:34:41.458106+01	nuevo	\N	{"precio": 183600}
156	obranuevaencordoba:edificio-conecta/esc1-1-a	14	2026-12-03 13:34:41.458106+01	nuevo	\N	{"precio": 212600}
157	obranuevaencordoba:edificio-conecta/esc1-2-c	14	2026-12-03 13:34:41.458106+01	nuevo	\N	{"precio": 213900}
158	obranuevaencordoba:insur-avora/p3-1c	14	2026-12-03 13:34:41.458106+01	nuevo	\N	{"precio": 197000}
159	obranuevaencordoba:insur-avora/p4-1f	14	2026-12-03 13:34:41.458106+01	nuevo	\N	{"precio": 199000}
160	obranuevaencordoba:insur-avora/p4-2f	14	2026-12-03 13:34:41.458106+01	nuevo	\N	{"precio": 200000}
161	obranuevaencordoba:insur-avora/p3-2d	14	2026-12-03 13:34:41.458106+01	nuevo	\N	{"precio": 202000}
162	idealista:112798316	15	2026-12-03 13:58:35.177984+01	nuevo	\N	{"precio": 130000}
163	idealista:111254445	15	2026-12-03 13:58:35.177984+01	nuevo	\N	{"precio": 205000}
164	fotocasa:190321518	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 118000}
165	fotocasa:191317586	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 130000}
166	fotocasa:191232734	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 178900}
167	fotocasa:190843501	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 139999}
168	fotocasa:191243813	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 209000}
169	fotocasa:191532826	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 178900}
170	fotocasa:191301818	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 209000}
171	fotocasa:190117467	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 189900}
172	fotocasa:191417888	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 83500}
173	fotocasa:189946387	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 169000}
174	fotocasa:189655921	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 195000}
175	fotocasa:187599663	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 120000}
176	fotocasa:191565330	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 189900}
177	fotocasa:190875672	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 163000}
178	fotocasa:191288289	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 159800}
179	fotocasa:191546067	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 178900}
180	fotocasa:191540199	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 178900}
181	fotocasa:191530937	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 178900}
182	fotocasa:191308534	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 204000}
183	fotocasa:191566324	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 129000}
184	fotocasa:191556581	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 178900}
185	fotocasa:191191506	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 169900}
186	fotocasa:189611710	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 200000}
187	fotocasa:191184814	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 209000}
188	fotocasa:191533465	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 178900}
189	fotocasa:191531233	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 178900}
190	fotocasa:186338428	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 165000}
191	fotocasa:188994433	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 198000}
192	fotocasa:190978612	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 135000}
193	fotocasa:191327013	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 163000}
194	fotocasa:191190482	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 138900}
195	fotocasa:186944685	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 135000}
196	fotocasa:183542717	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 180000}
197	fotocasa:183872429	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 183300}
198	fotocasa:191530183	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 178900}
199	fotocasa:176616053	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 153000}
200	fotocasa:178985946	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 177500}
201	fotocasa:189630284	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 135000}
202	fotocasa:187140380	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 105000}
203	fotocasa:189431991	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 140000}
204	fotocasa:188867585	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 88000}
205	fotocasa:191026376	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 204000}
206	fotocasa:190707780	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 169900}
207	fotocasa:190199320	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 165000}
208	fotocasa:185674076	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 168000}
209	fotocasa:189336839	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 175000}
210	fotocasa:188886029	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 149900}
211	fotocasa:191228752	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 204000}
212	fotocasa:190711124	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 120000}
213	fotocasa:191532242	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 178900}
214	fotocasa:190864960	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 168000}
215	fotocasa:191504293	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 175000}
216	fotocasa:190936455	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 145000}
217	fotocasa:187857576	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 205000}
218	fotocasa:189162523	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 198000}
219	fotocasa:191302348	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 209000}
220	fotocasa:190095424	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 164500}
221	fotocasa:188190770	28	2026-12-03 17:21:32.233066+01	nuevo	\N	{"precio": 180000}
\.


--
-- Data for Name: duplicado; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.duplicado (id, usuario_id, a, b, motivo, estado, creado, tipo) FROM stdin;
554	1	fotocasa:191514713	idealista:112691199	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
189	1	fotocasa:190342301	fotocasa:190394659	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 169.900 € · 3 dorm. · 95 y 90 m² · a 215 m	confirmado	2026-12-03 13:08:09.477813+01	misma
1	1	fotocasa:190956687	idealista:112610892	Parque Azahara · 2 dorm. · 83 y 82 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01	misma
2	1	fotocasa:190956687	idealista:112607562	Parque Azahara · 2 dorm. · 83 y 83 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01	misma
3	1	fotocasa:190956331	idealista:112610892	Parque Azahara · 2 dorm. · 82 y 82 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01	misma
4	1	fotocasa:190956331	idealista:112607562	Parque Azahara · 2 dorm. · 82 y 83 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01	misma
556	1	fotocasa:191546068	idealista:112691199	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
558	1	fotocasa:191237444	idealista:112691199	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
560	1	fotocasa:191233649	idealista:112691199	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
562	1	idealista:112691199	idealista:112985957	Mismo anunciante o mismo piso publicado dos veces en idealista: 180.000 € · 3 dorm. · 127 y 127 m² · a 83 m	confirmado	2026-12-03 16:36:53.7892+01	misma
563	1	idealista:112691199	idealista:112928764	Mismo anunciante o mismo piso publicado dos veces en idealista: 180.000 € · 3 dorm. · 127 y 127 m² · a 144 m	confirmado	2026-12-03 16:36:53.7892+01	misma
565	1	fotocasa:190967319	idealista:112691199	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
567	1	fotocasa:191237211	idealista:112691199	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
569	1	fotocasa:191233526	idealista:112691199	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
571	1	fotocasa:191233935	idealista:112691199	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
573	1	fotocasa:191233973	idealista:112691199	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
575	1	fotocasa:191233850	idealista:112691199	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
577	1	fotocasa:191531680	idealista:112691199	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
555	1	fotocasa:191546068	idealista:112735209	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
557	1	fotocasa:191237444	idealista:112735209	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
559	1	fotocasa:191233649	idealista:112735209	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
561	1	idealista:112691199	idealista:112735209	Mismo anunciante o mismo piso publicado dos veces en idealista: 180.000 € · 3 dorm. · 127 y 127 m² · a 210 m	confirmado	2026-12-03 16:36:53.7892+01	misma
564	1	fotocasa:190967319	idealista:112735209	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
566	1	fotocasa:191237211	idealista:112735209	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
568	1	fotocasa:191233526	idealista:112735209	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
570	1	fotocasa:191233935	idealista:112735209	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
572	1	fotocasa:191233973	idealista:112735209	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
574	1	fotocasa:191233850	idealista:112735209	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
576	1	fotocasa:191531680	idealista:112735209	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
578	1	fotocasa:191233646	idealista:112735209	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
229	1	fotocasa:189662059	fotocasa:191505496	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 138.500 € · 3 dorm. · 130 y 130 m² · a 323 m	confirmado	2026-12-03 13:08:09.477813+01	misma
301	1	fotocasa:189029392	fotocasa:190902967	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 160.000 € · 5 dorm. · 165 y 165 m² · a 298 m	confirmado	2026-12-03 13:08:09.477813+01	misma
579	1	fotocasa:191233646	idealista:112691199	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
197	1	fotocasa:191533468	fotocasa:191542612	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 44 m	confirmado	2026-12-03 13:08:09.477813+01	misma
263	1	fotocasa:191514713	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 16 m	confirmado	2026-12-03 13:08:09.477813+01	misma
208	1	fotocasa:191051536	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 20 m	confirmado	2026-12-03 13:08:09.477813+01	misma
284	1	fotocasa:191302043	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 25 m	confirmado	2026-12-03 13:08:09.477813+01	misma
516	1	fotocasa:186451633	fotocasa:189022301	2 fotos iguales	confirmado	2026-12-03 13:33:53.109882+01	fotos
331	1	fotocasa:191302266	fotocasa:191542612	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 257 m	confirmado	2026-12-03 13:08:09.477813+01	misma
332	1	fotocasa:191302266	fotocasa:191533468	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 219 m	confirmado	2026-12-03 13:08:09.477813+01	misma
334	1	fotocasa:191302266	fotocasa:191546731	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 71 m	confirmado	2026-12-03 13:08:09.477813+01	misma
288	1	fotocasa:191237444	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 36 m	confirmado	2026-12-03 13:08:09.477813+01	misma
321	1	fotocasa:190967319	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 22 m	confirmado	2026-12-03 13:08:09.477813+01	misma
323	1	fotocasa:190967319	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 25 m	confirmado	2026-12-03 13:08:09.477813+01	misma
324	1	fotocasa:190967319	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 16 m	confirmado	2026-12-03 13:08:09.477813+01	misma
259	1	fotocasa:191237211	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	confirmado	2026-12-03 13:08:09.477813+01	misma
260	1	fotocasa:191237211	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 9 m	confirmado	2026-12-03 13:08:09.477813+01	misma
261	1	fotocasa:191237211	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 42 m	confirmado	2026-12-03 13:08:09.477813+01	misma
264	1	fotocasa:191514713	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 37 m	confirmado	2026-12-03 13:08:09.477813+01	misma
234	1	fotocasa:191233973	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 32 m	confirmado	2026-12-03 13:08:09.477813+01	misma
235	1	fotocasa:191233973	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 23 m	confirmado	2026-12-03 13:08:09.477813+01	misma
292	1	fotocasa:191233526	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 18 m	confirmado	2026-12-03 13:08:09.477813+01	misma
293	1	fotocasa:191233526	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 19 m	confirmado	2026-12-03 13:08:09.477813+01	misma
294	1	fotocasa:191233526	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 16 m	confirmado	2026-12-03 13:08:09.477813+01	misma
295	1	fotocasa:191233526	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 22 m	confirmado	2026-12-03 13:08:09.477813+01	misma
297	1	fotocasa:191233526	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 13 m	confirmado	2026-12-03 13:08:09.477813+01	misma
298	1	fotocasa:191233526	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 23 m	confirmado	2026-12-03 13:08:09.477813+01	misma
300	1	fotocasa:191233526	fotocasa:191233649	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 16 m	confirmado	2026-12-03 13:08:09.477813+01	misma
273	1	fotocasa:191233850	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 38 m	confirmado	2026-12-03 13:08:09.477813+01	misma
305	1	fotocasa:191233646	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 227 m	confirmado	2026-12-03 13:08:09.477813+01	misma
306	1	fotocasa:191233646	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 202 m	confirmado	2026-12-03 13:08:09.477813+01	misma
307	1	fotocasa:191233646	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 229 m	confirmado	2026-12-03 13:08:09.477813+01	misma
308	1	fotocasa:191233646	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 212 m	confirmado	2026-12-03 13:08:09.477813+01	misma
505	1	idealista:112607562	idealista:112610892	fotos iguales	confirmado	2026-12-03 13:30:02.06166+01	fotos
512	1	fotocasa:191233939	idealista:112985957	fotos iguales	confirmado	2026-12-03 13:33:48.56149+01	fotos
309	1	fotocasa:191233646	fotocasa:191233850	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 207 m	confirmado	2026-12-03 13:08:09.477813+01	misma
310	1	fotocasa:191233646	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 209 m	confirmado	2026-12-03 13:08:09.477813+01	misma
311	1	fotocasa:191233646	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 244 m	confirmado	2026-12-03 13:08:09.477813+01	misma
312	1	fotocasa:191233646	fotocasa:191233649	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 236 m	confirmado	2026-12-03 13:08:09.477813+01	misma
326	1	fotocasa:190967319	fotocasa:191233646	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 230 m	confirmado	2026-12-03 13:08:09.477813+01	misma
531	1	fotocasa:189474877	fotocasa:190793071	2 fotos iguales	confirmado	2026-12-03 13:34:03.567677+01	fotos
686	1	fotocasa:191532826	fotocasa:191546067	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 0 m	confirmado	2026-12-03 17:21:32.419737+01	misma
696	1	fotocasa:191540199	fotocasa:191546067	5 fotos iguales	confirmado	2026-12-03 17:21:32.419737+01	fotos
697	1	fotocasa:191540199	fotocasa:191556581	4 fotos iguales	confirmado	2026-12-03 17:21:32.419737+01	fotos
700	1	fotocasa:191530937	fotocasa:191546067	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 0 m	confirmado	2026-12-03 17:21:32.419737+01	misma
702	1	fotocasa:191530937	fotocasa:191556581	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 18 m	confirmado	2026-12-03 17:21:32.419737+01	misma
701	1	fotocasa:191530937	fotocasa:191540199	5 fotos iguales	confirmado	2026-12-03 17:21:32.419737+01	fotos
703	1	fotocasa:191530937	fotocasa:191533465	5 fotos iguales	confirmado	2026-12-03 17:21:32.419737+01	fotos
687	1	fotocasa:191532826	fotocasa:191540199	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 0 m	confirmado	2026-12-03 17:21:32.419737+01	misma
688	1	fotocasa:191532826	fotocasa:191556581	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 18 m	confirmado	2026-12-03 17:21:32.419737+01	misma
689	1	fotocasa:191532826	fotocasa:191533465	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 245 m	confirmado	2026-12-03 17:21:32.419737+01	misma
676	1	fotocasa:191232734	fotocasa:191532826	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 0 m	confirmado	2026-12-03 17:21:32.419737+01	misma
677	1	fotocasa:191232734	fotocasa:191546067	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 0 m	confirmado	2026-12-03 17:21:32.419737+01	misma
683	1	fotocasa:191232734	fotocasa:191530183	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 275 m	confirmado	2026-12-03 17:21:32.419737+01	misma
679	1	fotocasa:191232734	fotocasa:191530937	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 0 m	confirmado	2026-12-03 17:21:32.419737+01	misma
678	1	fotocasa:191232734	fotocasa:191540199	5 fotos iguales	confirmado	2026-12-03 17:21:32.419737+01	fotos
684	1	fotocasa:191232734	fotocasa:191532242	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 0 m	confirmado	2026-12-03 17:21:32.419737+01	misma
705	1	fotocasa:191530937	fotocasa:191532242	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 0 m	confirmado	2026-12-03 17:21:32.419737+01	misma
682	1	fotocasa:191232734	fotocasa:191531233	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 209 m	confirmado	2026-12-03 17:21:32.419737+01	misma
704	1	fotocasa:191530937	fotocasa:191531233	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 209 m	confirmado	2026-12-03 17:21:32.419737+01	misma
675	1	fotocasa:191232734	idealista:112971840	Ribera · 3 dorm. · 83 m² · 178.900 € y 178.900 €	confirmado	2026-12-03 17:21:32.419737+01	misma
685	1	fotocasa:191532826	idealista:112971840	Ribera · 3 dorm. · 83 m² · 178.900 € y 178.900 €	confirmado	2026-12-03 17:21:32.419737+01	misma
693	1	fotocasa:191546067	idealista:112971840	Ribera · 3 dorm. · 83 m² · 178.900 € y 178.900 €	confirmado	2026-12-03 17:21:32.419737+01	misma
695	1	fotocasa:191540199	idealista:112971840	Ribera · 3 dorm. · 83 m² · 178.900 € y 178.900 €	confirmado	2026-12-03 17:21:32.419737+01	misma
698	1	fotocasa:191530937	idealista:112971840	Ribera · 3 dorm. · 83 m² · 178.900 € y 178.900 €	confirmado	2026-12-03 17:21:32.419737+01	misma
706	1	fotocasa:191556581	idealista:112971840	Ribera · 3 dorm. · 83 m² · 178.900 € y 178.900 €	confirmado	2026-12-03 17:21:32.419737+01	misma
708	1	fotocasa:191533465	idealista:112971840	Ribera · 3 dorm. · 83 m² · 178.900 € y 178.900 €	confirmado	2026-12-03 17:21:32.419737+01	misma
691	1	fotocasa:190875672	idealista:112596062	Arcángel · 3 dorm. · 78 m² · 163.000 € y 163.000 €	confirmado	2026-12-03 17:21:32.419737+01	misma
692	1	fotocasa:190875672	fotocasa:191327013	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 163.000 € · 3 dorm. · 78 y 80 m² · a 111 m	confirmado	2026-12-03 17:21:32.419737+01	misma
707	1	fotocasa:191184814	fotocasa:191301818	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 209.000 € · 4 dorm. · 160 y 160 m² · a 208 m	confirmado	2026-12-03 17:21:32.419737+01	misma
504	1	fotocasa:187909287	idealista:109636454	Arcángel/Santuario/Polígono de la Fuensanta · 3 dorm. · 80 m² · 155.000 € y 155.000 €	confirmado	2026-12-03 13:30:01.778891+01	misma
631	1	fotocasa:190956687	obranuevaencordoba:residencial-alameda-de-azahara/esc1-primero-b	Piso ESC1.PRIMERO B de la promoción Residencial Alameda de Azahara: 2 dorm. · 83 m² · 186.000 €	confirmado	2026-12-03 16:37:16.911822+01	misma
641	1	fotocasa:190956331	obranuevaencordoba:residencial-alameda-de-azahara/esc1-primero-b	Piso ESC1.PRIMERO B de la promoción Residencial Alameda de Azahara: 2 dorm. · 83 m² · 186.000 € (encajan varios pisos: elige el tuyo)	rechazado	2026-12-03 16:37:16.911822+01	misma
630	1	fotocasa:190956331	obranuevaencordoba:residencial-alameda-de-azahara/esc2-primero-e	Piso ESC2.PRIMERO E de la promoción Residencial Alameda de Azahara: 2 dorm. · 81 m² · 186.000 € (encajan varios pisos: elige el tuyo)	confirmado	2026-12-03 16:37:16.911822+01	misma
633	1	fotocasa:191559737	obranuevaencordoba:insur-avora/p3-1c	Piso P3 1C de la promoción Insur Avora: 2 dorm. · 90 m² · 197.000 €	confirmado	2026-12-03 16:37:16.911822+01	misma
636	1	fotocasa:191559772	obranuevaencordoba:insur-avora/p4-1f	Piso P4 1F de la promoción Insur Avora: 2 dorm. · 91 m² · 199.000 €	confirmado	2026-12-03 16:37:16.911822+01	misma
634	1	fotocasa:191559846	obranuevaencordoba:insur-avora/p4-2f	Piso P4 2F de la promoción Insur Avora: 2 dorm. · 91 m² · 200.000 €	confirmado	2026-12-03 16:37:16.911822+01	misma
635	1	fotocasa:191559868	obranuevaencordoba:insur-avora/p3-2d	Piso P3 2D de la promoción Insur Avora: 2 dorm. · 90 m² · 202.000 €	confirmado	2026-12-03 16:37:16.911822+01	misma
709	1	fotocasa:191533465	fotocasa:191546067	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 245 m	confirmado	2026-12-03 17:21:32.419737+01	misma
710	1	fotocasa:191533465	fotocasa:191540199	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 245 m	confirmado	2026-12-03 17:21:32.419737+01	misma
711	1	fotocasa:191533465	fotocasa:191556581	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 239 m	confirmado	2026-12-03 17:21:32.419737+01	misma
714	1	fotocasa:191531233	fotocasa:191540199	5 fotos iguales	confirmado	2026-12-03 17:21:32.419737+01	fotos
718	1	fotocasa:186338428	idealista:108028426	1 foto igual	confirmado	2026-12-03 17:21:32.419737+01	fotos
723	1	fotocasa:191530183	fotocasa:191532826	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 275 m	confirmado	2026-12-03 17:21:32.419737+01	misma
721	1	fotocasa:191190482	idealista:112858511	1 foto igual	confirmado	2026-12-03 17:21:32.419737+01	fotos
712	1	fotocasa:191531233	fotocasa:191532826	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 209 m	confirmado	2026-12-03 17:21:32.419737+01	misma
713	1	fotocasa:191531233	fotocasa:191546067	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 209 m	confirmado	2026-12-03 17:21:32.419737+01	misma
725	1	fotocasa:191530183	fotocasa:191540199	4 fotos iguales	confirmado	2026-12-03 17:21:32.419737+01	fotos
715	1	fotocasa:191531233	fotocasa:191556581	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 213 m	confirmado	2026-12-03 17:21:32.419737+01	misma
716	1	fotocasa:191531233	fotocasa:191533465	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 451 m	confirmado	2026-12-03 17:21:32.419737+01	misma
724	1	fotocasa:191530183	fotocasa:191546067	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 275 m	confirmado	2026-12-03 17:21:32.419737+01	misma
726	1	fotocasa:191530183	fotocasa:191530937	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 275 m	confirmado	2026-12-03 17:21:32.419737+01	misma
727	1	fotocasa:191530183	fotocasa:191556581	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 271 m	confirmado	2026-12-03 17:21:32.419737+01	misma
728	1	fotocasa:191530183	fotocasa:191533465	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 45 m	confirmado	2026-12-03 17:21:32.419737+01	misma
729	1	fotocasa:191530183	fotocasa:191531233	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 484 m	confirmado	2026-12-03 17:21:32.419737+01	misma
719	1	fotocasa:186338428	fotocasa:190199320	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 2 dorm. · 135 y 138 m² · a 239 m	confirmado	2026-12-03 17:21:32.419737+01	misma
731	1	fotocasa:189630284	idealista:111168185	El Naranjo · 2 dorm. · 100 m² · 135.000 € y 135.000 €	confirmado	2026-12-03 17:21:32.419737+01	misma
722	1	fotocasa:191530183	idealista:112971840	Ribera · 3 dorm. · 83 m² · 178.900 € y 178.900 €	confirmado	2026-12-03 17:21:32.419737+01	misma
720	1	fotocasa:188994433	fotocasa:189162523	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 198.000 € · 2 dorm. · 90 y 87 m² · a 80 m	confirmado	2026-12-03 17:21:32.419737+01	misma
237	1	fotocasa:191233939	fotocasa:191233973	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
224	1	fotocasa:190991811	fotocasa:191549027	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
296	1	fotocasa:191233526	fotocasa:191233850	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
226	1	fotocasa:190991811	fotocasa:191544007	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
227	1	fotocasa:190991811	fotocasa:191543460	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
735	1	fotocasa:191532242	fotocasa:191532826	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 0 m	confirmado	2026-12-03 17:21:32.419737+01	misma
736	1	fotocasa:191532242	fotocasa:191546067	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 0 m	confirmado	2026-12-03 17:21:32.419737+01	misma
738	1	fotocasa:191532242	fotocasa:191556581	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 18 m	confirmado	2026-12-03 17:21:32.419737+01	misma
739	1	fotocasa:191532242	fotocasa:191533465	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 245 m	confirmado	2026-12-03 17:21:32.419737+01	misma
737	1	fotocasa:191532242	fotocasa:191540199	5 fotos iguales	confirmado	2026-12-03 17:21:32.419737+01	fotos
734	1	fotocasa:191532242	idealista:112971840	Ribera · 3 dorm. · 83 m² · 178.900 € y 178.900 €	confirmado	2026-12-03 17:21:32.419737+01	misma
732	1	fotocasa:187140380	idealista:108842841	El Higuerón · 3 dorm. · 84 m² · 105.000 € y 105.000 €	confirmado	2026-12-03 17:21:32.419737+01	misma
733	1	fotocasa:185674076	idealista:107357390	Alcolea · 3 dorm. · 256 m² · 168.000 € y 168.000 €	confirmado	2026-12-03 17:21:32.419737+01	misma
740	1	fotocasa:191243813	fotocasa:191308534	2 fotos iguales	confirmado	2026-12-03 17:21:37.670585+01	fotos
690	1	fotocasa:190117467	fotocasa:191565330	2 fotos iguales	confirmado	2026-12-03 17:21:32.419737+01	fotos
694	1	fotocasa:191546067	fotocasa:191556581	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 18 m	confirmado	2026-12-03 17:21:32.419737+01	misma
699	1	fotocasa:191530937	fotocasa:191532826	5 fotos iguales	confirmado	2026-12-03 17:21:32.419737+01	fotos
191	1	fotocasa:190956331	fotocasa:190956687	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 186.000 € · 2 dorm. · 82 y 83 m² · a 0 m	rechazado	2026-12-03 13:08:09.477813+01	misma
210	1	fotocasa:191051536	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 15 m	confirmado	2026-12-03 13:08:09.477813+01	misma
680	1	fotocasa:191232734	fotocasa:191556581	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 18 m	confirmado	2026-12-03 17:21:32.419737+01	misma
681	1	fotocasa:191232734	fotocasa:191533465	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 245 m	confirmado	2026-12-03 17:21:32.419737+01	misma
717	1	fotocasa:191531233	fotocasa:191532242	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 209 m	confirmado	2026-12-03 17:21:32.419737+01	misma
730	1	fotocasa:191530183	fotocasa:191532242	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 178.900 € · 3 dorm. · 83 y 83 m² · a 275 m	confirmado	2026-12-03 17:21:32.419737+01	misma
205	1	fotocasa:191051536	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 16 m	confirmado	2026-12-03 13:08:09.477813+01	misma
753	1	fotocasa:191228752	fotocasa:191243813	3 fotos iguales	confirmado	2026-12-03 17:21:42.07348+01	fotos
199	1	fotocasa:191533468	fotocasa:191546731	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 277 m	confirmado	2026-12-03 13:08:09.477813+01	misma
194	1	fotocasa:191542612	fotocasa:191546731	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 317 m	confirmado	2026-12-03 13:08:09.477813+01	misma
754	1	fotocasa:191302348	fotocasa:191308534	4 fotos iguales	confirmado	2026-12-03 17:21:43.581994+01	fotos
211	1	fotocasa:191051536	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 23 m	confirmado	2026-12-03 13:08:09.477813+01	misma
214	1	fotocasa:191051536	fotocasa:191233649	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 16 m	confirmado	2026-12-03 13:08:09.477813+01	misma
206	1	fotocasa:191051536	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 20 m	confirmado	2026-12-03 13:08:09.477813+01	misma
207	1	fotocasa:191051536	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 17 m	confirmado	2026-12-03 13:08:09.477813+01	misma
202	1	fotocasa:191051536	fotocasa:191233973	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 19 m	confirmado	2026-12-03 13:08:09.477813+01	misma
204	1	fotocasa:191051536	fotocasa:191233935	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 4 m	confirmado	2026-12-03 13:08:09.477813+01	misma
193	1	fotocasa:191542612	fotocasa:191549027	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 285 m	confirmado	2026-12-03 13:08:09.477813+01	misma
198	1	fotocasa:191533468	fotocasa:191549027	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 250 m	confirmado	2026-12-03 13:08:09.477813+01	misma
195	1	fotocasa:191542612	fotocasa:191544007	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 369 m	confirmado	2026-12-03 13:08:09.477813+01	misma
200	1	fotocasa:191533468	fotocasa:191544007	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 331 m	confirmado	2026-12-03 13:08:09.477813+01	misma
196	1	fotocasa:191542612	fotocasa:191543460	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 147 m	confirmado	2026-12-03 13:08:09.477813+01	misma
201	1	fotocasa:191533468	fotocasa:191543460	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 103 m	confirmado	2026-12-03 13:08:09.477813+01	misma
212	1	fotocasa:191051536	fotocasa:191233526	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 2 m	confirmado	2026-12-03 13:08:09.477813+01	misma
209	1	fotocasa:191051536	fotocasa:191233850	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 17 m	confirmado	2026-12-03 13:08:09.477813+01	misma
213	1	fotocasa:191051536	fotocasa:191233646	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 222 m	confirmado	2026-12-03 13:08:09.477813+01	misma
215	1	fotocasa:182857067	fotocasa:190926258	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 140.000 € · 3 dorm. · 196 y 196 m² · a 95 m	confirmado	2026-12-03 13:08:09.477813+01	misma
216	1	fotocasa:182857067	fotocasa:187660088	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 140.000 € · 3 dorm. · 196 y 196 m² · a 391 m	confirmado	2026-12-03 13:08:09.477813+01	misma
217	1	fotocasa:182857067	fotocasa:190879170	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 140.000 € · 3 dorm. · 196 y 180 m² · a 272 m	confirmado	2026-12-03 13:08:09.477813+01	misma
218	1	fotocasa:191282779	fotocasa:191424300	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 150 m	confirmado	2026-12-03 13:08:09.477813+01	misma
219	1	fotocasa:191282779	fotocasa:191375896	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 85 m	confirmado	2026-12-03 13:08:09.477813+01	misma
221	1	fotocasa:191282779	fotocasa:191375947	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
220	1	fotocasa:191282779	fotocasa:191470853	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
222	1	fotocasa:190991811	fotocasa:191542612	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
223	1	fotocasa:190991811	fotocasa:191533468	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
203	1	fotocasa:191051536	fotocasa:191233939	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
225	1	fotocasa:190991811	fotocasa:191546731	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
257	1	fotocasa:191237211	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 30 m	confirmado	2026-12-03 13:08:09.477813+01	misma
240	1	fotocasa:191233939	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 16 m	confirmado	2026-12-03 13:08:09.477813+01	misma
245	1	fotocasa:191233935	fotocasa:191233973	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	confirmado	2026-12-03 13:08:09.477813+01	misma
262	1	fotocasa:191531680	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 31 m	confirmado	2026-12-03 13:08:09.477813+01	misma
230	1	fotocasa:191233973	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 4 m	confirmado	2026-12-03 13:08:09.477813+01	misma
231	1	fotocasa:191233973	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 34 m	confirmado	2026-12-03 13:08:09.477813+01	misma
232	1	fotocasa:191233973	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 32 m	confirmado	2026-12-03 13:08:09.477813+01	misma
233	1	fotocasa:191233973	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 19 m	confirmado	2026-12-03 13:08:09.477813+01	misma
258	1	fotocasa:191237211	fotocasa:191531680	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
247	1	fotocasa:191233935	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 19 m	confirmado	2026-12-03 13:08:09.477813+01	misma
248	1	fotocasa:191233935	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	confirmado	2026-12-03 13:08:09.477813+01	misma
249	1	fotocasa:191233935	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 14 m	confirmado	2026-12-03 13:08:09.477813+01	misma
250	1	fotocasa:191233935	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 24 m	confirmado	2026-12-03 13:08:09.477813+01	misma
251	1	fotocasa:191233935	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 15 m	confirmado	2026-12-03 13:08:09.477813+01	misma
252	1	fotocasa:191233935	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	confirmado	2026-12-03 13:08:09.477813+01	misma
236	1	fotocasa:190238007	fotocasa:190281279	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 195.000 € · 4 dorm. · 110 y 115 m² · a 257 m	confirmado	2026-12-03 13:08:09.477813+01	misma
244	1	fotocasa:190425885	fotocasa:191289995	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 199.000 € · 3 dorm. · 120 y 117 m² · a 151 m	confirmado	2026-12-03 13:08:09.477813+01	misma
253	1	fotocasa:191424300	fotocasa:191470853	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 135 m	confirmado	2026-12-03 13:08:09.477813+01	misma
256	1	fotocasa:191375896	fotocasa:191375947	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 136 m	confirmado	2026-12-03 13:08:09.477813+01	misma
254	1	fotocasa:191375896	fotocasa:191424300	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 235 m	confirmado	2026-12-03 13:08:09.477813+01	misma
255	1	fotocasa:191375896	fotocasa:191470853	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 167 m	confirmado	2026-12-03 13:08:09.477813+01	misma
241	1	fotocasa:191233939	fotocasa:191514713	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
238	1	fotocasa:191233939	fotocasa:191546068	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
242	1	fotocasa:191233939	fotocasa:191302043	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
228	1	fotocasa:190991811	fotocasa:191302266	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
243	1	fotocasa:191233939	fotocasa:191237444	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
239	1	fotocasa:191233939	fotocasa:191237211	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
246	1	fotocasa:191233935	fotocasa:191233939	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
275	1	fotocasa:191375947	fotocasa:191470853	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 41 m	confirmado	2026-12-03 13:08:09.477813+01	misma
282	1	fotocasa:191302043	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 29 m	confirmado	2026-12-03 13:08:09.477813+01	misma
285	1	fotocasa:191237444	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 24 m	confirmado	2026-12-03 13:08:09.477813+01	misma
287	1	fotocasa:191237444	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 38 m	confirmado	2026-12-03 13:08:09.477813+01	misma
283	1	fotocasa:191302043	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	confirmado	2026-12-03 13:08:09.477813+01	misma
286	1	fotocasa:191237444	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	confirmado	2026-12-03 13:08:09.477813+01	misma
276	1	fotocasa:191546731	fotocasa:191549027	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 85 m	confirmado	2026-12-03 13:08:09.477813+01	misma
277	1	fotocasa:191544007	fotocasa:191549027	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 352 m	confirmado	2026-12-03 13:08:09.477813+01	misma
278	1	fotocasa:191544007	fotocasa:191546731	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 287 m	confirmado	2026-12-03 13:08:09.477813+01	misma
279	1	fotocasa:191543460	fotocasa:191549027	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 183 m	confirmado	2026-12-03 13:08:09.477813+01	misma
280	1	fotocasa:191543460	fotocasa:191546731	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 185 m	confirmado	2026-12-03 13:08:09.477813+01	misma
281	1	fotocasa:191543460	fotocasa:191544007	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 252 m	confirmado	2026-12-03 13:08:09.477813+01	misma
289	1	fotocasa:191233526	fotocasa:191233973	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	confirmado	2026-12-03 13:08:09.477813+01	misma
291	1	fotocasa:191233526	fotocasa:191233935	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 3 m	confirmado	2026-12-03 13:08:09.477813+01	misma
265	1	fotocasa:191233850	fotocasa:191233973	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 34 m	confirmado	2026-12-03 13:08:09.477813+01	misma
266	1	fotocasa:191233850	fotocasa:191233939	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	confirmado	2026-12-03 13:08:09.477813+01	misma
267	1	fotocasa:191233850	fotocasa:191233935	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 17 m	confirmado	2026-12-03 13:08:09.477813+01	misma
268	1	fotocasa:191233850	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 30 m	confirmado	2026-12-03 13:08:09.477813+01	misma
269	1	fotocasa:191233850	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 8 m	confirmado	2026-12-03 13:08:09.477813+01	misma
270	1	fotocasa:191233850	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 23 m	confirmado	2026-12-03 13:08:09.477813+01	misma
271	1	fotocasa:191233850	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 26 m	confirmado	2026-12-03 13:08:09.477813+01	misma
272	1	fotocasa:191233850	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 2 m	confirmado	2026-12-03 13:08:09.477813+01	misma
274	1	fotocasa:191375947	fotocasa:191424300	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 168 m	confirmado	2026-12-03 13:08:09.477813+01	misma
290	1	fotocasa:191233526	fotocasa:191233939	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
299	1	fotocasa:191233526	fotocasa:191233646	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
314	1	fotocasa:190967319	fotocasa:191051536	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 10 m	confirmado	2026-12-03 13:08:09.477813+01	misma
318	1	fotocasa:190967319	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 10 m	confirmado	2026-12-03 13:08:09.477813+01	misma
315	1	fotocasa:190967319	fotocasa:191233973	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 11 m	confirmado	2026-12-03 13:08:09.477813+01	misma
338	1	fotocasa:191233649	fotocasa:191233939	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 12 m	confirmado	2026-12-03 13:08:09.477813+01	misma
319	1	fotocasa:190967319	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 29 m	confirmado	2026-12-03 13:08:09.477813+01	misma
320	1	fotocasa:190967319	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 22 m	confirmado	2026-12-03 13:08:09.477813+01	misma
337	1	fotocasa:191233649	fotocasa:191233973	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 25 m	confirmado	2026-12-03 13:08:09.477813+01	misma
317	1	fotocasa:190967319	fotocasa:191233935	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 12 m	confirmado	2026-12-03 13:08:09.477813+01	misma
333	1	fotocasa:191302266	fotocasa:191549027	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 45 m	confirmado	2026-12-03 13:08:09.477813+01	misma
335	1	fotocasa:191302266	fotocasa:191544007	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 310 m	confirmado	2026-12-03 13:08:09.477813+01	misma
336	1	fotocasa:191302266	fotocasa:191543460	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 142 m	confirmado	2026-12-03 13:08:09.477813+01	misma
325	1	fotocasa:190967319	fotocasa:191233526	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 12 m	confirmado	2026-12-03 13:08:09.477813+01	misma
322	1	fotocasa:190967319	fotocasa:191233850	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 27 m	confirmado	2026-12-03 13:08:09.477813+01	misma
302	1	fotocasa:191233646	fotocasa:191233973	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 231 m	confirmado	2026-12-03 13:08:09.477813+01	misma
303	1	fotocasa:191233646	fotocasa:191233939	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 226 m	confirmado	2026-12-03 13:08:09.477813+01	misma
304	1	fotocasa:191233646	fotocasa:191233935	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 223 m	confirmado	2026-12-03 13:08:09.477813+01	misma
328	1	fotocasa:187660088	fotocasa:190926258	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 140.000 € · 3 dorm. · 196 y 196 m² · a 298 m	confirmado	2026-12-03 13:08:09.477813+01	misma
329	1	fotocasa:187660088	fotocasa:190879170	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 140.000 € · 3 dorm. · 196 y 180 m² · a 428 m	confirmado	2026-12-03 13:08:09.477813+01	misma
330	1	fotocasa:190879170	fotocasa:190926258	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 140.000 € · 3 dorm. · 180 y 196 m² · a 255 m	confirmado	2026-12-03 13:08:09.477813+01	misma
313	1	fotocasa:165334113	fotocasa:165334258	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 200.000 € · 4 dorm. · 140 y 140 m² · a 203 m	confirmado	2026-12-03 13:08:09.477813+01	misma
327	1	fotocasa:190967319	fotocasa:191233649	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
316	1	fotocasa:190967319	fotocasa:191233939	fotos iguales	confirmado	2026-12-03 13:08:09.477813+01	fotos
340	1	fotocasa:191233649	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 24 m	confirmado	2026-12-03 13:08:09.477813+01	misma
343	1	fotocasa:191233649	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 35 m	confirmado	2026-12-03 13:08:09.477813+01	misma
345	1	fotocasa:191233649	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 27 m	confirmado	2026-12-03 13:08:09.477813+01	misma
346	1	fotocasa:191233649	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 10 m	confirmado	2026-12-03 13:08:09.477813+01	misma
341	1	fotocasa:191233649	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 35 m	confirmado	2026-12-03 13:08:09.477813+01	misma
342	1	fotocasa:191233649	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 11 m	confirmado	2026-12-03 13:08:09.477813+01	misma
339	1	fotocasa:191233649	fotocasa:191233935	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 14 m	confirmado	2026-12-03 13:08:09.477813+01	misma
344	1	fotocasa:191233649	fotocasa:191233850	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 29 m	confirmado	2026-12-03 13:08:09.477813+01	misma
544	1	fotocasa:191233939	idealista:112691199	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
549	1	fotocasa:191302043	idealista:112691199	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
552	1	fotocasa:191051536	idealista:112691199	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
543	1	fotocasa:191233939	idealista:112735209	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
545	1	idealista:112735209	idealista:112985957	Mismo anunciante o mismo piso publicado dos veces en idealista: 180.000 € · 3 dorm. · 127 y 127 m² · a 134 m	confirmado	2026-12-03 16:36:53.7892+01	misma
546	1	idealista:112735209	idealista:112928764	Mismo anunciante o mismo piso publicado dos veces en idealista: 180.000 € · 3 dorm. · 127 y 127 m² · a 124 m	confirmado	2026-12-03 16:36:53.7892+01	misma
548	1	fotocasa:191302043	idealista:112735209	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
551	1	fotocasa:191051536	idealista:112735209	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
553	1	fotocasa:191514713	idealista:112735209	San Andrés-San Pablo · 3 dorm. · 127 m² · 180.000 € y 180.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
550	1	fotocasa:189693536	idealista:111458634	Levante · 3 dorm. · 96 m² · 205.000 € y 205.000 €	confirmado	2026-12-03 16:36:53.7892+01	misma
\.


--
-- Data for Name: escaneo; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.escaneo (id, tanda, usuario_id, tipo, fuente, estado, inicio, fin, latido, progreso, total_portal, paginas, leidos, completo, errores, resumen, auto, avisado) FROM stdin;
3	ca55b4a4-2992-47bb-84d0-d83d8ec49843	1	nuevas	obranuevaencordoba	ok	2026-12-03 12:20:29.819633+01	2026-12-03 12:21:05.654+01	2026-12-03 12:21:05.638+01	{"nota": "7 anuncios leídos", "hecho": 8, "total": 8}	7	8	7	t	{}	{"leidos": 7, "nuevas": 3, "descartadas": 1, "fuera_de_filtros": 3, "quedan_sin_guardar": 0}	f	\N
16	d9423d37-02e0-4a52-8db1-5770664851cd	1	escaneo	fotocasa	ok	2026-12-03 13:59:57.827544+01	2026-12-03 14:02:05.942+01	2026-12-03 14:02:05.937+01	{"nota": "Comprobando los que no salen en el listado: 1 de 1", "hecho": 1, "total": 1}	858	28	840	t	{}	{"vivas": 1, "leidos": 840, "nuevas": 0, "revisadas": 1, "descartadas": 74, "ya_guardadas": 116, "fuera_de_filtros": 650}	f	\N
6	15b4eb15-402e-4be7-9e9f-e2ce3d296bf3	1	revision	fotocasa	ok	2026-12-03 12:35:48.36755+01	2026-12-03 12:36:27.144+01	2026-12-03 12:36:27.139+01	{"nota": "10 de 10 anuncios abiertos", "hecho": 10, "total": 10}	\N	\N	\N	\N	{}	{"vivas": 10, "revisadas": 10}	f	\N
4	d5fec3fd-8e0b-406e-bcfd-d3513d1f96d2	1	nuevas	idealista	detenido	2026-12-03 12:26:52.90418+01	2026-12-03 12:27:01.594+01	2026-12-03 12:27:00.806+01	{"nota": "60 anuncios leídos", "hecho": 2, "total": 63}	\N	\N	\N	\N	{}	\N	f	\N
9	56e5ec5b-d768-40ac-9318-2d892ecb9ca3	1	nuevas	fotocasa	ok	2026-12-03 12:51:03.294872+01	2026-12-03 12:54:50.25+01	2026-12-03 12:54:50.212+01	{"nota": "1530 anuncios leídos", "hecho": 51, "total": 51}	1557	51	1530	t	{}	{"leidos": 1530, "nuevas": 106, "descartadas": 75, "ya_guardadas": 10, "fuera_de_filtros": 1339}	f	\N
7	15b4eb15-402e-4be7-9e9f-e2ce3d296bf3	1	revision	obranuevaencordoba	ok	2026-12-03 12:36:27.191701+01	2026-12-03 12:36:40.409+01	2026-12-03 12:36:40.404+01	{"nota": "3 de 3 anuncios abiertos", "hecho": 3, "total": 3}	\N	\N	\N	\N	{}	{"vivas": 3, "revisadas": 3}	f	\N
1	ca55b4a4-2992-47bb-84d0-d83d8ec49843	1	nuevas	idealista	ok	2026-12-03 12:10:49.698351+01	2026-12-03 12:15:11.237+01	2026-12-03 12:15:11.219+01	{"nota": "1470 anuncios leídos", "hecho": 49, "total": 63}	1885	49	1470	f	{"HTTP 504 en la página 50"}	{"leidos": 1470, "nuevas": 10, "descartadas": 3, "fuera_de_filtros": 1441, "quedan_sin_guardar": 16}	f	\N
13	00a605e4-bdaf-4503-a262-a664d5ab29c3	1	escaneo	fotocasa	ok	2026-12-03 13:30:02.168711+01	2026-12-03 13:34:03.576+01	2026-12-03 13:34:03.57+01	{"nota": "Comparando fotos: 110 de 111 anuncios", "hecho": 110, "total": 111}	1559	51	1530	t	{}	{"leidos": 1530, "nuevas": 1, "descartadas": 75, "ya_guardadas": 116, "fotos_comparadas": 111, "fuera_de_filtros": 1338, "juntadas_por_fotos": 26}	f	\N
12	00a605e4-bdaf-4503-a262-a664d5ab29c3	1	escaneo	idealista	ok	2026-12-03 13:27:02.425968+01	2026-12-03 13:30:02.137+01	2026-12-03 13:30:02.129+01	{"nota": "Comparando fotos: 30 de 31 anuncios", "hecho": 30, "total": 31}	1303	38	1110	t	{}	{"leidos": 1110, "nuevas": 5, "descartadas": 4, "ya_guardadas": 26, "fotos_comparadas": 31, "fuera_de_filtros": 1075, "juntadas_por_fotos": 1}	f	\N
5	15b4eb15-402e-4be7-9e9f-e2ce3d296bf3	1	revision	idealista	ok	2026-12-03 12:35:05.000989+01	2026-12-03 12:35:48.332+01	2026-12-03 12:35:48.327+01	{"nota": "10 de 10 anuncios abiertos", "hecho": 10, "total": 10}	\N	\N	\N	\N	{}	{"vivas": 10, "revisadas": 10}	f	\N
21	74b88afa-6ed9-45f3-aed4-65647deec2fa	1	escaneo	fotocasa	ok	2026-12-03 14:12:50.578867+01	2026-12-03 14:14:52.743+01	2026-12-03 14:14:52.737+01	{"nota": "Abriendo fichas (siguen publicadas, baños…): 1 de 1", "hecho": 1, "total": 1}	858	28	840	t	{}	{"vivas": 1, "leidos": 840, "nuevas": 0, "revisadas": 1, "descartadas": 74, "ya_guardadas": 116, "fuera_de_filtros": 650}	f	\N
14	00a605e4-bdaf-4503-a262-a664d5ab29c3	1	escaneo	obranuevaencordoba	ok	2026-12-03 13:34:03.600423+01	2026-12-03 13:34:41.487+01	2026-12-03 13:34:41.466+01	{"nota": "37 anuncios leídos", "hecho": 8, "total": 8}	7	8	37	t	{}	{"leidos": 37, "nuevas": 10, "descartadas": 1, "fuera_de_filtros": 26}	f	\N
2	ca55b4a4-2992-47bb-84d0-d83d8ec49843	1	nuevas	fotocasa	ok	2026-12-03 12:15:11.278237+01	2026-12-03 12:20:29.786+01	2026-12-03 12:20:29.764+01	{"nota": "2159 anuncios leídos", "hecho": 72, "total": 72}	2221	72	2159	t	{}	{"leidos": 2159, "nuevas": 10, "descartadas": 75, "fuera_de_filtros": 1967, "quedan_sin_guardar": 107}	f	\N
15	d9423d37-02e0-4a52-8db1-5770664851cd	1	escaneo	idealista	ok	2026-12-03 13:58:07.500446+01	2026-12-03 13:59:57.78+01	2026-12-03 13:59:57.774+01	{"nota": "Comprobando los que no salen en el listado: 18 de 18", "hecho": 18, "total": 18}	176	6	176	t	{}	{"vivas": 18, "leidos": 176, "nuevas": 2, "revisadas": 18, "descartadas": 4, "ya_guardadas": 13, "fotos_comparadas": 2, "fuera_de_filtros": 157}	f	\N
10	56e5ec5b-d768-40ac-9318-2d892ecb9ca3	1	nuevas	obranuevaencordoba	ok	2026-12-03 12:54:50.297727+01	2026-12-03 12:55:27.84+01	2026-12-03 12:55:27.834+01	{"nota": "7 anuncios leídos", "hecho": 8, "total": 8}	7	8	7	t	{}	{"leidos": 7, "nuevas": 0, "descartadas": 1, "ya_guardadas": 3, "fuera_de_filtros": 3}	f	\N
17	d9423d37-02e0-4a52-8db1-5770664851cd	1	escaneo	obranuevaencordoba	ok	2026-12-03 14:02:05.983204+01	2026-12-03 14:02:44.035+01	2026-12-03 14:02:44.026+01	{"nota": "37 anuncios leídos", "hecho": 8, "total": 8}	7	8	37	t	{}	{"leidos": 37, "nuevas": 0, "descartadas": 1, "ya_guardadas": 10, "fuera_de_filtros": 26}	f	\N
8	56e5ec5b-d768-40ac-9318-2d892ecb9ca3	1	nuevas	idealista	ok	2026-12-03 12:47:56.965491+01	2026-12-03 12:51:03.252+01	2026-12-03 12:51:03.233+01	{"nota": "990 anuncios leídos", "hecho": 33, "total": 44}	1303	33	990	f	{"HTTP 500 en la página 34"}	{"leidos": 990, "nuevas": 16, "descartadas": 3, "ya_guardadas": 10, "fuera_de_filtros": 961}	f	\N
20	74b88afa-6ed9-45f3-aed4-65647deec2fa	1	escaneo	idealista	ok	2026-12-03 14:09:56.611099+01	2026-12-03 14:12:50.55+01	2026-12-03 14:12:50.544+01	{"nota": "Abriendo fichas (siguen publicadas, baños…): 33 de 33", "hecho": 33, "total": 33}	176	6	176	t	{}	{"vivas": 33, "leidos": 176, "nuevas": 0, "revisadas": 33, "descartadas": 4, "ya_guardadas": 15, "fuera_de_filtros": 157, "fichas_completadas": 33}	f	\N
22	74b88afa-6ed9-45f3-aed4-65647deec2fa	1	escaneo	obranuevaencordoba	ok	2026-12-03 14:14:52.771538+01	2026-12-03 14:15:28.623+01	2026-12-03 14:15:28.612+01	{"nota": "37 anuncios leídos", "hecho": 8, "total": 8}	7	8	37	t	{}	{"leidos": 37, "nuevas": 0, "descartadas": 1, "ya_guardadas": 10, "fuera_de_filtros": 26}	f	\N
24	365e6a75-b66b-4fbb-b392-9119b1cf461e	1	escaneo	idealista	ok	2026-12-03 15:46:10.537915+01	2026-12-03 15:48:02.678+01	2026-12-03 15:48:02.669+01	{"nota": "Abriendo fichas (siguen publicadas, baños, ubicación…): 19 de 19", "hecho": 19, "total": 19}	176	6	176	t	{}	{"vivas": 19, "leidos": 176, "nuevas": 0, "revisadas": 19, "descartadas": 4, "ya_guardadas": 15, "fuera_de_filtros": 157, "fichas_completadas": 19}	f	\N
36	44bd5036-bf13-46f3-898c-bf920cd43135	1	escaneo	idealista	ok	2026-12-03 18:41:12.237944+01	2026-12-03 18:41:54.101+01	2026-12-03 18:41:54.084+01	{"nota": "257 anuncios leídos", "hecho": 9, "total": 9}	257	9	257	t	{}	{"leidos": 257, "nuevas": 0, "descartadas": 3, "ya_guardadas": 25, "fuera_de_filtros": 229}	f	\N
25	365e6a75-b66b-4fbb-b392-9119b1cf461e	1	escaneo	fotocasa	ok	2026-12-03 15:48:02.713768+01	2026-12-03 15:50:05.486+01	2026-12-03 15:50:05.479+01	{"nota": "Abriendo fichas (siguen publicadas, baños, ubicación…): 1 de 1", "hecho": 1, "total": 1}	862	28	840	t	{}	{"vivas": 1, "leidos": 840, "nuevas": 0, "revisadas": 1, "descartadas": 74, "ya_guardadas": 116, "fuera_de_filtros": 650}	f	\N
30	864bab05-3e57-4d02-aea5-efc8fbe1e4e5	1	escaneo	idealista	interrumpido	2026-12-03 17:43:20.325899+01	2026-12-03 17:45:29.116+01	2026-12-03 17:43:27.909+01	{"nota": "60 anuncios leídos", "hecho": 2, "total": 9}	\N	\N	\N	\N	{}	\N	t	2026-12-03 17:45:29.121+01
35	bd1c5e4b-9885-4d43-a22d-e29e01ea7caf	1	escaneo	obranuevaencordoba	ok	2026-12-03 18:11:07.759408+01	2026-12-03 18:11:42.914+01	2026-12-03 18:11:42.897+01	{"nota": "37 anuncios leídos", "hecho": 8, "total": 8}	7	8	37	t	{}	{"leidos": 37, "nuevas": 0, "descartadas": 1, "ya_guardadas": 10, "fuera_de_filtros": 26}	t	2026-12-03 18:11:42.918+01
28	80d5a266-a9cf-42c4-8555-f3ff9d70cce8	1	escaneo	fotocasa	ok	2026-12-03 17:17:43.616064+01	2026-12-03 17:21:47.126+01	2026-12-03 17:21:47.119+01	{"nota": "Abriendo fichas (siguen publicadas, baños, ubicación…): 1 de 1", "hecho": 1, "total": 1}	1560	51	1530	t	{}	{"vivas": 1, "leidos": 1530, "nuevas": 58, "revisadas": 1, "descartadas": 90, "ya_guardadas": 117, "fotos_comparadas": 58, "fuera_de_filtros": 1265, "juntadas_por_fotos": 15}	f	\N
33	bd1c5e4b-9885-4d43-a22d-e29e01ea7caf	1	escaneo	idealista	ok	2026-12-03 18:06:42.080556+01	2026-12-03 18:07:19.743+01	2026-12-03 18:07:19.726+01	{"nota": "256 anuncios leídos", "hecho": 9, "total": 9}	256	9	256	t	{}	{"leidos": 256, "nuevas": 0, "descartadas": 3, "ya_guardadas": 25, "fuera_de_filtros": 228}	t	2026-12-03 18:07:19.747+01
26	365e6a75-b66b-4fbb-b392-9119b1cf461e	1	escaneo	obranuevaencordoba	ok	2026-12-03 15:50:05.516509+01	2026-12-03 15:50:41.634+01	2026-12-03 15:50:41.62+01	{"nota": "37 anuncios leídos", "hecho": 8, "total": 8}	7	8	37	t	{}	{"leidos": 37, "nuevas": 0, "descartadas": 1, "ya_guardadas": 10, "fuera_de_filtros": 26}	f	\N
34	bd1c5e4b-9885-4d43-a22d-e29e01ea7caf	1	escaneo	fotocasa	ok	2026-12-03 18:07:19.782881+01	2026-12-03 18:11:07.712+01	2026-12-03 18:11:07.702+01	{"nota": "Abriendo fichas (siguen publicadas, baños, ubicación…): 1 de 1", "hecho": 1, "total": 1}	1560	51	1530	t	{}	{"vivas": 1, "leidos": 1530, "nuevas": 0, "revisadas": 1, "descartadas": 90, "ya_guardadas": 175, "fuera_de_filtros": 1265}	t	2026-12-03 18:11:07.717+01
37	44bd5036-bf13-46f3-898c-bf920cd43135	1	escaneo	fotocasa	ok	2026-12-03 18:41:54.140846+01	2026-12-03 18:45:42.934+01	2026-12-03 18:45:42.926+01	{"nota": "Abriendo fichas (siguen publicadas, baños, ubicación…): 1 de 1", "hecho": 1, "total": 1}	1559	51	1530	t	{}	{"vivas": 1, "leidos": 1530, "nuevas": 0, "revisadas": 1, "descartadas": 90, "ya_guardadas": 175, "fuera_de_filtros": 1265}	f	\N
29	80d5a266-a9cf-42c4-8555-f3ff9d70cce8	1	escaneo	obranuevaencordoba	ok	2026-12-03 17:21:47.177459+01	2026-12-03 17:22:24.468+01	2026-12-03 17:22:24.454+01	{"nota": "37 anuncios leídos", "hecho": 8, "total": 8}	7	8	37	t	{}	{"leidos": 37, "nuevas": 0, "descartadas": 1, "ya_guardadas": 10, "fuera_de_filtros": 26}	f	\N
38	44bd5036-bf13-46f3-898c-bf920cd43135	1	escaneo	obranuevaencordoba	ok	2026-12-03 18:45:42.967133+01	2026-12-03 18:46:21.962+01	2026-12-03 18:46:21.949+01	{"nota": "37 anuncios leídos", "hecho": 8, "total": 8}	7	8	37	t	{}	{"leidos": 37, "nuevas": 0, "descartadas": 1, "ya_guardadas": 10, "fuera_de_filtros": 26}	f	\N
32	c901426b-0745-4c43-99c8-b812290f85a0	1	escaneo	fotocasa	interrumpido	2026-12-03 18:01:37.252983+01	2026-12-03 18:06:40.26+01	2026-12-03 18:04:38.336+01	{"nota": "1200 anuncios leídos", "hecho": 40, "total": 51}	\N	\N	\N	\N	{}	\N	t	2026-12-03 18:06:40.264+01
27	80d5a266-a9cf-42c4-8555-f3ff9d70cce8	1	escaneo	idealista	ok	2026-12-03 17:16:59.758855+01	2026-12-03 17:17:43.552+01	2026-12-03 17:17:43.532+01	{"nota": "256 anuncios leídos", "hecho": 9, "total": 9}	256	9	256	t	{}	{"leidos": 256, "nuevas": 0, "descartadas": 3, "ya_guardadas": 25, "fuera_de_filtros": 228}	f	\N
31	c901426b-0745-4c43-99c8-b812290f85a0	1	escaneo	idealista	ok	2026-12-03 18:00:54.649008+01	2026-12-03 18:01:37.21+01	2026-12-03 18:01:37.193+01	{"nota": "256 anuncios leídos", "hecho": 9, "total": 9}	256	9	256	t	{}	{"leidos": 256, "nuevas": 0, "descartadas": 3, "ya_guardadas": 25, "fuera_de_filtros": 228}	t	2026-12-03 18:01:37.215+01
39	d6e06efd-6114-420a-861d-f368a3e94e97	1	escaneo	idealista	detenido	2026-12-04 10:53:35.212406+01	2026-12-04 10:53:48.52+01	2026-12-04 10:53:46.799+01	{"nota": "60 anuncios leídos", "hecho": 2, "total": 9}	\N	\N	\N	\N	{}	\N	t	2026-12-04 10:53:48.525+01
\.


--
-- Data for Name: lista_negra; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.lista_negra (usuario_id, anuncio_clave, fecha) FROM stdin;
1	fotocasa:191154610	2026-12-03 16:13:40.616255+01
\.


--
-- Data for Name: usuario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.usuario (id, nombre, creado, presupuesto_ideal, presupuesto_objetivo, presupuesto_maximo, reforma_tope_m2, webs, filtros, pesos, escaneo_diario, correo) FROM stdin;
1	Yo	2026-12-03 11:22:28.716974+01	200000	220000	240000	1200	{idealista,fotocasa,obranuevaencordoba}	{"tipo": "ambos", "garaje": true, "m2_min": 75, "hab_min": 2, "exterior": true, "banos_min": 1, "ascensor_o_bajo": false, "excluir_reformar": false, "precio_max_portal": 225000}	\N	09:00	jccuadradogracia@gmail.com
\.


--
-- Data for Name: vivienda; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.vivienda (id, usuario_id, creada, marca, nota, principal, exterior) FROM stdin;
2	1	2026-12-03 12:15:11.226798+01	\N	\N	\N	\N
4	1	2026-12-03 12:15:11.226798+01	\N	\N	\N	\N
6	1	2026-12-03 12:15:11.226798+01	\N	\N	\N	\N
7	1	2026-12-03 12:15:11.226798+01	\N	\N	\N	\N
8	1	2026-12-03 12:15:11.226798+01	\N	\N	\N	\N
9	1	2026-12-03 12:15:11.226798+01	\N	\N	\N	\N
10	1	2026-12-03 12:15:11.226798+01	\N	\N	\N	\N
15	1	2026-12-03 12:20:29.769316+01	\N	\N	\N	\N
16	1	2026-12-03 12:20:29.769316+01	\N	\N	\N	\N
17	1	2026-12-03 12:20:29.769316+01	\N	\N	\N	\N
18	1	2026-12-03 12:20:29.769316+01	\N	\N	\N	\N
19	1	2026-12-03 12:20:29.769316+01	\N	\N	\N	\N
20	1	2026-12-03 12:20:29.769316+01	\N	\N	\N	\N
24	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
25	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
26	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
27	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
28	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
29	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
30	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
31	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
32	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
33	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
34	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
35	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
36	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
37	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
38	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
39	1	2026-12-03 12:51:03.238735+01	\N	\N	\N	\N
40	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
41	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
43	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
44	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
45	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
47	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
52	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
53	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
55	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
56	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
58	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
60	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
61	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
64	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
65	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
66	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
67	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
69	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
70	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
71	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
72	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
73	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
74	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
75	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
76	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
77	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
78	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
79	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
80	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
81	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
82	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
83	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
85	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
86	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
87	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
88	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
89	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
90	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
91	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
92	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
93	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
94	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
95	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
97	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
100	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
102	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
103	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
106	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
107	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
108	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
111	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
112	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
114	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
115	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
116	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
117	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
118	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
120	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
121	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
124	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
125	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
126	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
127	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
128	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
129	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
130	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
131	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
132	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
133	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
134	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
135	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
136	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
137	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
138	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
139	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
140	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
141	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
142	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
143	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
145	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
109	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
54	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
11	1	2026-12-03 12:20:29.769316+01	\N	\N	\N	\N
122	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	f
3	1	2026-12-03 12:15:11.226798+01	\N	\N	\N	t
162	1	2026-12-03 13:58:35.188004+01	\N	\N	\N	\N
57	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
144	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
163	1	2026-12-03 13:58:35.188004+01	\N	\N	\N	\N
50	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	t
84	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	t
51	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
104	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
146	1	2026-12-03 13:30:01.765686+01	\N	\N	\N	\N
147	1	2026-12-03 13:30:01.765686+01	\N	\N	\N	\N
148	1	2026-12-03 13:30:01.765686+01	\N	\N	\N	\N
149	1	2026-12-03 13:30:01.765686+01	\N	\N	\N	\N
150	1	2026-12-03 13:30:01.765686+01	\N	\N	\N	\N
5	1	2026-12-03 12:15:11.226798+01	\N	\N	\N	\N
151	1	2026-12-03 13:33:43.963127+01	\N	\N	\N	\N
105	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
152	1	2026-12-03 13:34:41.470943+01	\N	\N	\N	\N
113	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
119	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
42	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
153	1	2026-12-03 13:34:41.470943+01	\N	\N	\N	\N
154	1	2026-12-03 13:34:41.470943+01	\N	\N	\N	\N
155	1	2026-12-03 13:34:41.470943+01	\N	\N	\N	\N
156	1	2026-12-03 13:34:41.470943+01	\N	\N	\N	\N
110	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
63	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
157	1	2026-12-03 13:34:41.470943+01	\N	\N	\N	\N
158	1	2026-12-03 13:34:41.470943+01	\N	\N	\N	\N
159	1	2026-12-03 13:34:41.470943+01	\N	\N	\N	\N
160	1	2026-12-03 13:34:41.470943+01	\N	\N	\N	\N
161	1	2026-12-03 13:34:41.470943+01	\N	\N	\N	\N
62	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
1	1	2026-12-03 12:15:11.226798+01	favorita	\N	\N	\N
46	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
123	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	t
98	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
12	1	2026-12-03 12:20:29.769316+01	\N	\N	\N	\N
49	1	2026-12-03 12:54:50.220646+01	descartada	\N	\N	\N
96	1	2026-12-03 12:54:50.220646+01	descartada	\N	\N	\N
13	1	2026-12-03 12:20:29.769316+01	\N	\N	\N	\N
14	1	2026-12-03 12:20:29.769316+01	\N	\N	\N	\N
48	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
68	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
101	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
99	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
59	1	2026-12-03 12:54:50.220646+01	\N	\N	\N	\N
164	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
165	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
167	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
169	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
170	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
171	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
173	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
174	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
175	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
177	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
179	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
180	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
168	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
172	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
166	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
181	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
176	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	t
178	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
183	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
184	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
185	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
186	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
188	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
192	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
193	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
196	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
197	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
199	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
200	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
203	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
204	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
205	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
206	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
207	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
210	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
212	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
214	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
215	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
216	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
218	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
220	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
221	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
182	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
194	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
213	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
189	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
211	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
219	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
195	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	t
209	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	f
217	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	t
190	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	t
201	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
198	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
191	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
202	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
208	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
187	1	2026-12-03 17:21:32.380767+01	\N	\N	\N	\N
\.


--
-- Data for Name: vivienda_anuncio; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.vivienda_anuncio (usuario_id, anuncio_clave, vivienda_id) FROM stdin;
1	idealista:113009333	1
1	idealista:113100958	2
1	idealista:112691199	101
1	idealista:112607562	5
1	idealista:113172566	7
1	idealista:112747977	8
1	idealista:110677758	9
1	idealista:112735209	101
1	fotocasa:190956687	13
1	fotocasa:190956331	14
1	fotocasa:183704548	15
1	idealista:111458634	59
1	fotocasa:191493204	17
1	fotocasa:191156858	18
1	fotocasa:190140276	19
1	fotocasa:191162952	20
1	fotocasa:190321518	164
1	fotocasa:191317586	165
1	idealista:113212139	24
1	idealista:113209623	27
1	fotocasa:190843501	167
1	idealista:112629128	29
1	idealista:102342391	30
1	idealista:112848010	32
1	idealista:108551041	33
1	idealista:113000493	35
1	idealista:108577186	38
1	fotocasa:191566324	169
1	idealista:108028426	190
1	fotocasa:186367074	43
1	fotocasa:191131207	44
1	fotocasa:191061068	45
1	fotocasa:191282779	46
1	fotocasa:163762516	47
1	fotocasa:191559737	48
1	fotocasa:190991811	49
1	fotocasa:189714357	50
1	fotocasa:189662059	51
1	idealista:112858511	194
1	fotocasa:185327914	53
1	fotocasa:190238007	54
1	fotocasa:191067861	55
1	fotocasa:190059835	56
1	fotocasa:191063598	58
1	fotocasa:189693536	59
1	fotocasa:189114774	60
1	fotocasa:188801262	61
1	fotocasa:190425885	62
1	fotocasa:191404238	64
1	fotocasa:191232734	198
1	fotocasa:190403710	67
1	fotocasa:191559868	68
1	fotocasa:190912322	69
1	fotocasa:190375540	70
1	fotocasa:191243813	219
1	fotocasa:164723938	72
1	fotocasa:182482068	73
1	idealista:112971840	198
1	idealista:112596062	178
1	idealista:108842841	202
1	idealista:107357390	208
1	fotocasa:189755812	82
1	fotocasa:191453131	83
1	fotocasa:191254257	84
1	fotocasa:188622012	90
1	fotocasa:191441037	92
1	fotocasa:188495915	93
1	fotocasa:190956289	94
1	fotocasa:190342300	95
1	fotocasa:189616959	96
1	fotocasa:191461823	97
1	fotocasa:191559846	98
1	fotocasa:191559772	99
1	fotocasa:191233526	101
1	fotocasa:191544163	102
1	fotocasa:190372374	103
1	fotocasa:189029392	104
1	fotocasa:189474877	105
1	fotocasa:189517740	107
1	fotocasa:165334113	109
1	fotocasa:190020532	111
1	fotocasa:191222056	112
1	fotocasa:186451633	113
1	fotocasa:182420909	114
1	fotocasa:182419675	115
1	fotocasa:182420365	116
1	fotocasa:182420802	117
1	fotocasa:187909287	119
1	fotocasa:188545781	120
1	fotocasa:187117833	121
1	fotocasa:185821052	122
1	fotocasa:189522990	123
1	fotocasa:184922585	124
1	fotocasa:189097150	125
1	fotocasa:177067647	127
1	fotocasa:191154610	129
1	fotocasa:191432838	130
1	fotocasa:191368816	132
1	fotocasa:188004713	135
1	fotocasa:190342301	12
1	fotocasa:190394659	12
1	fotocasa:191505496	51
1	fotocasa:190902967	104
1	idealista:112610892	5
1	fotocasa:191375947	46
1	fotocasa:191470853	46
1	fotocasa:191542612	49
1	fotocasa:191533468	49
1	fotocasa:191546731	49
1	fotocasa:191302266	49
1	fotocasa:191549027	49
1	fotocasa:191544007	49
1	fotocasa:191543460	49
1	fotocasa:191233935	101
1	fotocasa:190967319	101
1	fotocasa:191051536	101
1	fotocasa:191233939	101
1	fotocasa:191514713	101
1	fotocasa:191233649	101
1	fotocasa:191233850	101
1	fotocasa:191233646	101
1	fotocasa:190793071	105
1	fotocasa:190281279	54
1	fotocasa:190926258	144
1	fotocasa:187660088	144
1	fotocasa:190879170	144
1	fotocasa:191289995	62
1	fotocasa:191424300	46
1	fotocasa:191375896	46
1	fotocasa:165334258	109
1	idealista:112928764	101
1	fotocasa:187602515	136
1	fotocasa:189024830	137
1	fotocasa:189459970	138
1	fotocasa:187603124	139
1	fotocasa:189936930	140
1	fotocasa:186974823	141
1	fotocasa:189993511	142
1	obranuevaencordoba:residencial-alameda-de-azahara/esc2-primero-e	14
1	fotocasa:182857067	144
1	fotocasa:185481078	145
1	obranuevaencordoba:insur-avora/p3-1c	48
1	obranuevaencordoba:insur-avora/p4-1f	99
1	idealista:109936524	148
1	obranuevaencordoba:insur-avora/p4-2f	98
1	fotocasa:184181580	151
1	obranuevaencordoba:insur-avora/p3-2d	68
1	fotocasa:189022301	113
1	fotocasa:190117467	172
1	fotocasa:191417888	173
1	fotocasa:189946387	174
1	fotocasa:189655921	175
1	fotocasa:187599663	176
1	fotocasa:190875672	178
1	fotocasa:191288289	179
1	fotocasa:191237211	101
1	fotocasa:191531680	101
1	fotocasa:191233973	101
1	fotocasa:191546068	101
1	fotocasa:191302043	101
1	fotocasa:191237444	101
1	idealista:112985957	101
1	obranuevaencordoba:edificio-conecta/esc1-1-a	152
1	obranuevaencordoba:edificio-conecta/esc1-2-c	153
1	obranuevaencordoba:edificio-conecta/esc2-2-c	154
1	obranuevaencordoba:edificio-conecta/esc2-3-b	155
1	idealista:109636454	119
1	idealista:111254445	162
1	idealista:112798316	163
1	idealista:109381856	1
1	idealista:112642336	1
1	obranuevaencordoba:residencial-alameda-de-azahara/esc1-primero-b	13
1	fotocasa:191191506	185
1	fotocasa:189611710	186
1	fotocasa:191184814	187
1	fotocasa:186338428	190
1	fotocasa:188994433	191
1	fotocasa:190978612	192
1	fotocasa:191190482	194
1	fotocasa:186944685	195
1	fotocasa:183542717	196
1	fotocasa:183872429	197
1	fotocasa:191530183	198
1	fotocasa:176616053	199
1	fotocasa:178985946	200
1	fotocasa:189630284	201
1	fotocasa:187140380	202
1	fotocasa:189431991	203
1	fotocasa:188867585	204
1	fotocasa:191026376	205
1	fotocasa:190707780	206
1	fotocasa:185674076	208
1	fotocasa:189336839	209
1	fotocasa:188886029	210
1	fotocasa:190711124	212
1	fotocasa:190864960	214
1	fotocasa:191504293	215
1	fotocasa:190936455	216
1	fotocasa:187857576	217
1	fotocasa:191302348	219
1	fotocasa:190095424	220
1	fotocasa:188190770	221
1	fotocasa:191565330	172
1	fotocasa:191531233	198
1	fotocasa:191532242	198
1	fotocasa:191530937	198
1	fotocasa:191540199	198
1	fotocasa:191546067	198
1	fotocasa:191556581	198
1	fotocasa:191533465	198
1	fotocasa:191532826	198
1	fotocasa:191228752	219
1	fotocasa:191308534	219
1	fotocasa:190199320	190
1	idealista:111168185	201
1	fotocasa:189162523	191
1	fotocasa:191327013	178
1	fotocasa:191301818	187
\.


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE SET; Schema: drizzle; Owner: -
--

SELECT pg_catalog.setval('drizzle.__drizzle_migrations_id_seq', 8, true);


--
-- Name: analisis_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.analisis_id_seq', 4, true);


--
-- Name: cambio_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cambio_id_seq', 221, true);


--
-- Name: duplicado_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.duplicado_id_seq', 754, true);


--
-- Name: escaneo_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.escaneo_id_seq', 39, true);


--
-- Name: usuario_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.usuario_id_seq', 1, true);


--
-- Name: vivienda_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.vivienda_id_seq', 221, true);


--
-- Name: __drizzle_migrations __drizzle_migrations_pkey; Type: CONSTRAINT; Schema: drizzle; Owner: -
--

ALTER TABLE ONLY drizzle.__drizzle_migrations
    ADD CONSTRAINT __drizzle_migrations_pkey PRIMARY KEY (id);


--
-- Name: analisis analisis_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analisis
    ADD CONSTRAINT analisis_pkey PRIMARY KEY (id);


--
-- Name: analisis analisis_usuario_anuncio; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analisis
    ADD CONSTRAINT analisis_usuario_anuncio UNIQUE (usuario_id, anuncio_clave);


--
-- Name: anuncio anuncio_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.anuncio
    ADD CONSTRAINT anuncio_pkey PRIMARY KEY (clave);


--
-- Name: cambio cambio_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cambio
    ADD CONSTRAINT cambio_pkey PRIMARY KEY (id);


--
-- Name: duplicado duplicado_par; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.duplicado
    ADD CONSTRAINT duplicado_par UNIQUE (usuario_id, a, b);


--
-- Name: duplicado duplicado_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.duplicado
    ADD CONSTRAINT duplicado_pkey PRIMARY KEY (id);


--
-- Name: escaneo escaneo_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.escaneo
    ADD CONSTRAINT escaneo_pkey PRIMARY KEY (id);


--
-- Name: lista_negra lista_negra_usuario_id_anuncio_clave_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lista_negra
    ADD CONSTRAINT lista_negra_usuario_id_anuncio_clave_pk PRIMARY KEY (usuario_id, anuncio_clave);


--
-- Name: usuario usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id);


--
-- Name: vivienda_anuncio vivienda_anuncio_usuario_id_anuncio_clave_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vivienda_anuncio
    ADD CONSTRAINT vivienda_anuncio_usuario_id_anuncio_clave_pk PRIMARY KEY (usuario_id, anuncio_clave);


--
-- Name: vivienda vivienda_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vivienda
    ADD CONSTRAINT vivienda_pkey PRIMARY KEY (id);


--
-- Name: anuncio_fuente_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX anuncio_fuente_idx ON public.anuncio USING btree (fuente);


--
-- Name: cambio_anuncio_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cambio_anuncio_idx ON public.cambio USING btree (anuncio_clave);


--
-- Name: cambio_fecha_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cambio_fecha_idx ON public.cambio USING btree (fecha);


--
-- Name: escaneo_tanda_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX escaneo_tanda_idx ON public.escaneo USING btree (tanda);


--
-- Name: vivienda_anuncio_viv_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX vivienda_anuncio_viv_idx ON public.vivienda_anuncio USING btree (vivienda_id);


--
-- Name: analisis analisis_anuncio_clave_anuncio_clave_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analisis
    ADD CONSTRAINT analisis_anuncio_clave_anuncio_clave_fk FOREIGN KEY (anuncio_clave) REFERENCES public.anuncio(clave) ON DELETE CASCADE;


--
-- Name: analisis analisis_usuario_id_usuario_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.analisis
    ADD CONSTRAINT analisis_usuario_id_usuario_id_fk FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: cambio cambio_anuncio_clave_anuncio_clave_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cambio
    ADD CONSTRAINT cambio_anuncio_clave_anuncio_clave_fk FOREIGN KEY (anuncio_clave) REFERENCES public.anuncio(clave) ON DELETE CASCADE;


--
-- Name: cambio cambio_escaneo_id_escaneo_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cambio
    ADD CONSTRAINT cambio_escaneo_id_escaneo_id_fk FOREIGN KEY (escaneo_id) REFERENCES public.escaneo(id) ON DELETE SET NULL;


--
-- Name: duplicado duplicado_a_anuncio_clave_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.duplicado
    ADD CONSTRAINT duplicado_a_anuncio_clave_fk FOREIGN KEY (a) REFERENCES public.anuncio(clave) ON DELETE CASCADE;


--
-- Name: duplicado duplicado_b_anuncio_clave_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.duplicado
    ADD CONSTRAINT duplicado_b_anuncio_clave_fk FOREIGN KEY (b) REFERENCES public.anuncio(clave) ON DELETE CASCADE;


--
-- Name: duplicado duplicado_usuario_id_usuario_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.duplicado
    ADD CONSTRAINT duplicado_usuario_id_usuario_id_fk FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: escaneo escaneo_usuario_id_usuario_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.escaneo
    ADD CONSTRAINT escaneo_usuario_id_usuario_id_fk FOREIGN KEY (usuario_id) REFERENCES public.usuario(id);


--
-- Name: lista_negra lista_negra_anuncio_clave_anuncio_clave_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lista_negra
    ADD CONSTRAINT lista_negra_anuncio_clave_anuncio_clave_fk FOREIGN KEY (anuncio_clave) REFERENCES public.anuncio(clave) ON DELETE CASCADE;


--
-- Name: lista_negra lista_negra_usuario_id_usuario_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lista_negra
    ADD CONSTRAINT lista_negra_usuario_id_usuario_id_fk FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: vivienda_anuncio vivienda_anuncio_anuncio_clave_anuncio_clave_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vivienda_anuncio
    ADD CONSTRAINT vivienda_anuncio_anuncio_clave_anuncio_clave_fk FOREIGN KEY (anuncio_clave) REFERENCES public.anuncio(clave) ON DELETE CASCADE;


--
-- Name: vivienda_anuncio vivienda_anuncio_usuario_id_usuario_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vivienda_anuncio
    ADD CONSTRAINT vivienda_anuncio_usuario_id_usuario_id_fk FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- Name: vivienda_anuncio vivienda_anuncio_vivienda_id_vivienda_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vivienda_anuncio
    ADD CONSTRAINT vivienda_anuncio_vivienda_id_vivienda_id_fk FOREIGN KEY (vivienda_id) REFERENCES public.vivienda(id) ON DELETE CASCADE;


--
-- Name: vivienda vivienda_usuario_id_usuario_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vivienda
    ADD CONSTRAINT vivienda_usuario_id_usuario_id_fk FOREIGN KEY (usuario_id) REFERENCES public.usuario(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--



