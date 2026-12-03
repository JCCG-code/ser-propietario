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
    texto text,
    unidades jsonb,
    estado text DEFAULT 'activo'::text NOT NULL,
    primera_vez timestamp with time zone DEFAULT now() NOT NULL,
    ultima_vez timestamp with time zone DEFAULT now() NOT NULL,
    retirado_desde timestamp with time zone,
    ultima_revision timestamp with time zone,
    dudas integer DEFAULT 0 NOT NULL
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
    creado timestamp with time zone DEFAULT now() NOT NULL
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
    resumen jsonb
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
    pesos jsonb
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
    nota text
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
\.


--
-- Data for Name: analisis; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.analisis (id, usuario_id, anuncio_clave, fecha, datos) FROM stdin;
\.


--
-- Data for Name: anuncio; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.anuncio (clave, fuente, id_portal, url, img, titulo, tipo, categoria, obra_nueva, regimen, zona_portal, calle, lat, lon, barrio, barrios_posibles, barrio_metodo, precio, precio_mas_iva, m2, hab, hab_opciones, banos, planta, exterior, ascensor, garaje, conservacion, marcas, alarmas, compra, impuestos, reforma_estimada, texto, unidades, estado, primera_vez, ultima_vez, retirado_desde, ultima_revision, dudas) FROM stdin;
idealista:113009333	idealista	113009333	https://www.idealista.com/inmueble/113009333/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a2/ca/cd/1489762081.jpg	Chalet adosado en Campo de la Verdad, Córdoba	Chalet adosado	casa	f	\N	Campo de la Verdad	\N	\N	\N	Campo de la Verdad-Miraflores	{"Campo de la Verdad-Miraflores"}	zona del anuncio	139900	\N	100	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+patio,+garaje,+trastero}	{}	146797	ITP 3,5 %	15000	Se vende casa en la parte alta del Campo de la Verdad, junto al instituto San Álvaro, lista para entrar a vivir. Cuenta con dos plantas de 97 m2 cada una, más azotea, distribuidas así: Planta baja: cochera, aseo y trastero. Planta superior: tres dormitorios, salón, cocina con salida a un patio y baño completo. Azote	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:15:11.211586+01	\N	\N	0
idealista:113100958	idealista	113100958	https://www.idealista.com/inmueble/113100958/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/61/bd/e7/1493060825.jpg	Piso en Agrupacion Cordoba, Valdeolleros - Zumbacón - Camping, Córdoba	Piso	piso	f	\N	Valdeolleros - Zumbacón - Camping	Agrupacion Cordoba	\N	\N	\N	{Valdeolleros,Camping,Zumbacón-Gavilán}	zona del anuncio (varios barrios posibles)	170000	\N	77	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	reformado	{+reformado,+garaje}	{}	183900	ITP 7,0 %	0	Precioso Piso Completamente Reformado con garaje - Listo para Vivir. ¡Descubre tu nuevo hogar en una ubicación privilegiada! Te presentamos este magnífico piso de 77 m² completamente reformado con acabados de primera calidad. Situado en planta primera con ascensor, y exterior este inmueble combina amplitud y luminosi	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:15:11.211586+01	\N	\N	0
idealista:108028426	idealista	108028426	https://www.idealista.com/inmueble/108028426/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/30/12/cf/1331645376.jpg	Casa o chalet en Calle Valdeolleros, Valdeolleros - Zumbacón - Camping, Córdoba	Casa o chalet	casa	f	\N	Valdeolleros - Zumbacón - Camping	Calle Valdeolleros	\N	\N	\N	{Valdeolleros,Camping,Zumbacón-Gavilán}	zona del anuncio (varios barrios posibles)	165000	\N	135	2	\N	\N	\N	\N	\N	mencionado	desconocido	{+garaje,+trastero}	{}	178550	ITP 7,0 %	20250	CASA EN VALDOLLEROS La vivienda cuenta con 135 m² construidos y se encuentra para derribar, ofreciendo una excelente oportunidad para construir una nueva casa a medida o desarrollar un nuevo proyecto inmobiliario. Actualmente dispone de dos habitaciones, un baño, garaje privado, trastero y aire acondicionado instalado	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:15:11.211586+01	\N	\N	0
idealista:112610892	idealista	112610892	https://www.idealista.com/inmueble/112610892/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/97/67/7f/1475852084.jpg	Piso en Avenida de Mirasierra, 2, Miralbaida - Parque Azahara, Córdoba	Piso	piso	f	\N	Miralbaida - Parque Azahara	Avenida de Mirasierra, 2	\N	\N	\N	{Moreras,Miralbaida,"Parque Azahara",Palmeras,Electromecánicas,"Camino de Turruñuelos"}	zona del anuncio (varios barrios posibles)	186000	\N	82	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero}	{}	201020	ITP 7,0 %	12300	BIENESTAR DISEÑADO PARA TI Una nueva promoción de 102 viviendas con garajes y trasteros, ubicada en una zona residencial consolidada como es el barrio de Parque Azahara, excelentemente conectada gracias a su proximidad a la Ronda de Poniente y muy próxima al Centro Comercial Los Patios de Azahara. Se trata de una exc	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:15:11.211586+01	\N	\N	0
idealista:112607562	idealista	112607562	https://www.idealista.com/inmueble/112607562/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/77/41/62/1475843950.jpg	Piso en Avenida de Mirasierra, 2, Miralbaida - Parque Azahara, Córdoba	Piso	piso	f	\N	Miralbaida - Parque Azahara	Avenida de Mirasierra, 2	\N	\N	\N	{Moreras,Miralbaida,"Parque Azahara",Palmeras,Electromecánicas,"Camino de Turruñuelos"}	zona del anuncio (varios barrios posibles)	186000	\N	83	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero}	{}	201020	ITP 7,0 %	12450	BIENESTAR DISEÑADO PARA TI Una nueva promoción de 102 viviendas con garajes y trasteros, ubicada en una zona residencial consolidada como es el barrio de Parque Azahara, excelentemente conectada gracias a su proximidad a la Ronda de Poniente y muy próxima al Centro Comercial Los Patios de Azahara. Se trata de una exc	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:15:11.211586+01	\N	\N	0
idealista:112971840	idealista	112971840	https://www.idealista.com/inmueble/112971840/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a1/ed/a4/1496518112.jpg	Piso en Plaza del Conde de Gavia, 7, Casco Histórico - Corredera - Ribera, Córdoba	Piso	piso	f	\N	Casco Histórico - Corredera - Ribera	Plaza del Conde de Gavia, 7	\N	\N	\N	{"La Magdalena","San Pedro","San Andrés-San Pablo","San Francisco-Ribera",Ribera}	zona del anuncio (varios barrios posibles)	178900	\N	83	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+patio,+garaje,+trastero}	{}	193423	ITP 7,0 %	12450	BONITO PISO CON PATIO EN PLAZA CONDE DE GAVIA, PLENO CASCO HISTÓRICO DE CÓRDOBA. ¡LISTO PARA ENTRAR A VIVIR! 83 m2 | 3 dormitorios | 1 baño | Patio privado | Garaje y trastero en alquiler Si buscas vivir en pleno corazón de Córdoba, en un entorno lleno de historia y encanto, esta vivienda puede ser lo que estás buscan	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:15:11.211586+01	\N	\N	0
idealista:113172566	idealista	113172566	https://www.idealista.com/inmueble/113172566/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/47/93/36/1495525316.jpg	Piso en Calle de Damasco, Ciudad Jardín, Córdoba	Piso	piso	f	\N	Ciudad Jardín	Calle de Damasco	\N	\N	Ciudad Jardín	{"Ciudad Jardín"}	zona del anuncio	163000	\N	80	3	\N	\N	7ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje}	{}	176410	ITP 7,0 %	12000	PISO EN LA ZONA DE COSTA SOL SUPER LUMINOSO 3 HABITACIONES 1 BAÑO PLATO DE DUCHA CON MAMPARA SALON COCINA PARKING EN SOTANO CON ASCENSOR DIRECTO AL PISO 2 ASCENSORES EN EL PISO HAY CONEXION DE GASNATURAL PARA LA COCINA Y PARA EL TERMO Videoportero con conexion por telefono movil, siempre sabes quien llama a casa, a	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:15:11.211586+01	\N	\N	0
idealista:112747977	idealista	112747977	https://www.idealista.com/inmueble/112747977/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/49/f5/38/1494130288.jpg	Piso en Calle Pintor el Greco s/n, Vistalegre - Parque Cruz - Universidades, Córdoba	Piso	piso	f	\N	Vistalegre - Parque Cruz - Universidades	Calle Pintor el Greco s/n	\N	\N	\N	{"Vista Alegre","Parque Cruz Conde"}	zona del anuncio (varios barrios posibles)	168000	\N	100	2	\N	\N	6ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje}	{}	181760	ITP 7,0 %	15000	Vistalegre - Parque Cruz Conde - Universidades. VENTA PISO CON PLAZA DE PARKING Te imaginas poder vivir cerca de tu trabajo y poder ir andando? o poder estudiar junto a las universidades y no tener que perder tiempo en aparcar. ¡Descubre tu nuevo hogar en una de las zonas más privilegiadas de Córdoba! Este magnífico	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:15:11.211586+01	\N	\N	0
idealista:110677758	idealista	110677758	https://www.idealista.com/inmueble/110677758/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/76/e8/57/1412102097.jpg	Piso en La Viñuela, Córdoba	Piso	piso	f	\N	La Viñuela	\N	\N	\N	Viñuela-Rescatado	{Viñuela-Rescatado}	zona del anuncio	153500	\N	100	3	\N	\N	1ª planta exterior sin ascensor	1	0	mencionado	reformado	{+reformado,+garaje,+trastero}	{}	166245	ITP 7,0 %	0	Ref. 28048 Zona Viñuela-Jesus Rescatado. Piso exterior REFORMADO con TRASTERO incluido en el precio y cochera opcional en calle cercana, primera planta en bloque sin ascensor, 100m2 construidos, 3 dormitorios, 1 baño, 2 armarios empotrados, cocina amueblada, climatizacion central, cierres de aluminio y suelo de gres. P	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:15:11.211586+01	\N	\N	0
idealista:108842841	idealista	108842841	https://www.idealista.com/inmueble/108842841/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/e5/04/25/1356729435.jpg	Casa o chalet en El Higuerón, Córdoba	Casa o chalet	casa	f	\N	El Higuerón	\N	\N	\N	El Higuerón	{"El Higuerón"}	zona del anuncio	105000	\N	84	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+garaje}	{}	110675	ITP 3,5 %	12600	Oportunidad. Casa en una planta, con garaje y jardín anejo en Carretera Palma del Río. Captación en exclusiva. Atención inversores o familias, magnífica oportunidad para adquirir está estupenda casa como segunda residencia, o inversión para alquiler. La vivienda dispone de una sola planta, en muy buen estado de conserv	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:15:11.211586+01	\N	\N	0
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
\.


--
-- Data for Name: duplicado; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.duplicado (id, usuario_id, a, b, motivo, estado, creado) FROM stdin;
\.


--
-- Data for Name: escaneo; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.escaneo (id, tanda, usuario_id, tipo, fuente, estado, inicio, fin, latido, progreso, total_portal, paginas, leidos, completo, errores, resumen) FROM stdin;
1	ca55b4a4-2992-47bb-84d0-d83d8ec49843	1	nuevas	idealista	ok	2026-12-03 12:10:49.698351+01	2026-12-03 12:15:11.237+01	2026-12-03 12:15:11.219+01	{"nota": "1470 anuncios leídos", "hecho": 49, "total": 63}	1885	49	1470	f	{"HTTP 504 en la página 50"}	{"leidos": 1470, "nuevas": 10, "descartadas": 3, "fuera_de_filtros": 1441, "quedan_sin_guardar": 16}
2	ca55b4a4-2992-47bb-84d0-d83d8ec49843	1	nuevas	fotocasa	en_curso	2026-12-03 12:15:11.278237+01	\N	2026-12-03 12:15:11.278237+01	{"hecho": 0}	\N	\N	\N	\N	{}	\N
\.


--
-- Data for Name: usuario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.usuario (id, nombre, creado, presupuesto_ideal, presupuesto_objetivo, presupuesto_maximo, reforma_tope_m2, webs, filtros, pesos) FROM stdin;
1	Yo	2026-12-03 11:22:28.716974+01	200000	220000	240000	1200	{idealista,fotocasa,obranuevaencordoba}	{"tipo": "ambos", "garaje": true, "m2_min": 75, "hab_min": 2, "exterior": true, "banos_min": 2, "ascensor_o_bajo": false, "max_por_escaneo": 10, "excluir_reformar": false, "precio_max_portal": 225000}	\N
\.


--
-- Data for Name: vivienda; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.vivienda (id, usuario_id, creada, marca, nota) FROM stdin;
1	1	2026-12-03 12:15:11.226798+01	\N	\N
2	1	2026-12-03 12:15:11.226798+01	\N	\N
3	1	2026-12-03 12:15:11.226798+01	\N	\N
4	1	2026-12-03 12:15:11.226798+01	\N	\N
5	1	2026-12-03 12:15:11.226798+01	\N	\N
6	1	2026-12-03 12:15:11.226798+01	\N	\N
7	1	2026-12-03 12:15:11.226798+01	\N	\N
8	1	2026-12-03 12:15:11.226798+01	\N	\N
9	1	2026-12-03 12:15:11.226798+01	\N	\N
10	1	2026-12-03 12:15:11.226798+01	\N	\N
\.


--
-- Data for Name: vivienda_anuncio; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.vivienda_anuncio (usuario_id, anuncio_clave, vivienda_id) FROM stdin;
1	idealista:113009333	1
1	idealista:113100958	2
1	idealista:108028426	3
1	idealista:112610892	4
1	idealista:112607562	5
1	idealista:112971840	6
1	idealista:113172566	7
1	idealista:112747977	8
1	idealista:110677758	9
1	idealista:108842841	10
\.


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE SET; Schema: drizzle; Owner: -
--

SELECT pg_catalog.setval('drizzle.__drizzle_migrations_id_seq', 1, true);


--
-- Name: analisis_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.analisis_id_seq', 1, false);


--
-- Name: cambio_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cambio_id_seq', 10, true);


--
-- Name: duplicado_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.duplicado_id_seq', 1, false);


--
-- Name: escaneo_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.escaneo_id_seq', 2, true);


--
-- Name: usuario_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.usuario_id_seq', 1, true);


--
-- Name: vivienda_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.vivienda_id_seq', 10, true);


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



