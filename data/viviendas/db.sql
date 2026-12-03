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
2	4582b833bda570615dac9489df57d79027121cf09737e8f3daefacfb8fefbf2b	1796297337267
3	6cec3afd189060fc3663c1aec656fc0abefd8e1d14da1ce889177ffc99fcf031	1796297811350
4	1e8f7e861e380c8139d5161d54f6a15a7f75316dda7133d8a3d9bb5a29908e26	1796297897921
\.


--
-- Data for Name: analisis; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.analisis (id, usuario_id, anuncio_clave, fecha, datos) FROM stdin;
\.


--
-- Data for Name: anuncio; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.anuncio (clave, fuente, id_portal, url, img, titulo, tipo, categoria, obra_nueva, regimen, zona_portal, calle, lat, lon, barrio, barrios_posibles, barrio_metodo, precio, precio_mas_iva, m2, hab, hab_opciones, banos, planta, exterior, ascensor, garaje, conservacion, marcas, alarmas, compra, impuestos, reforma_estimada, unidades, estado, primera_vez, ultima_vez, retirado_desde, ultima_revision, dudas) FROM stdin;
idealista:113100958	idealista	113100958	https://www.idealista.com/inmueble/113100958/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/61/bd/e7/1493060825.jpg	Piso en Agrupacion Cordoba, Valdeolleros - Zumbacón - Camping, Córdoba	Piso	piso	f	\N	Valdeolleros - Zumbacón - Camping	Agrupacion Cordoba	\N	\N	\N	{Valdeolleros,Camping,Zumbacón-Gavilán}	zona del anuncio (varios barrios posibles)	170000	\N	77	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	reformado	{+reformado,+garaje}	{}	183900	ITP 7,0 %	0	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:51:03.181+01	\N	2026-12-03 12:35:48.285+01	0
idealista:112610892	idealista	112610892	https://www.idealista.com/inmueble/112610892/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/97/67/7f/1475852084.jpg	Piso en Avenida de Mirasierra, 2, Miralbaida - Parque Azahara, Córdoba	Piso	piso	f	\N	Miralbaida - Parque Azahara	Avenida de Mirasierra, 2	\N	\N	\N	{Moreras,Miralbaida,"Parque Azahara",Palmeras,Electromecánicas,"Camino de Turruñuelos"}	zona del anuncio (varios barrios posibles)	186000	\N	82	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero}	{}	201020	ITP 7,0 %	12300	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:51:03.184+01	\N	2026-12-03 12:35:48.293+01	0
idealista:112607562	idealista	112607562	https://www.idealista.com/inmueble/112607562/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/77/41/62/1475843950.jpg	Piso en Avenida de Mirasierra, 2, Miralbaida - Parque Azahara, Córdoba	Piso	piso	f	\N	Miralbaida - Parque Azahara	Avenida de Mirasierra, 2	\N	\N	\N	{Moreras,Miralbaida,"Parque Azahara",Palmeras,Electromecánicas,"Camino de Turruñuelos"}	zona del anuncio (varios barrios posibles)	186000	\N	83	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero}	{}	201020	ITP 7,0 %	12450	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:51:03.187+01	\N	2026-12-03 12:35:48.297+01	0
idealista:113172566	idealista	113172566	https://www.idealista.com/inmueble/113172566/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/47/93/36/1495525316.jpg	Piso en Calle de Damasco, Ciudad Jardín, Córdoba	Piso	piso	f	\N	Ciudad Jardín	Calle de Damasco	\N	\N	Ciudad Jardín	{"Ciudad Jardín"}	zona del anuncio	163000	\N	80	3	\N	\N	7ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje}	{}	176410	ITP 7,0 %	12000	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:51:03.189+01	\N	2026-12-03 12:35:48.305+01	0
idealista:112747977	idealista	112747977	https://www.idealista.com/inmueble/112747977/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/49/f5/38/1494130288.jpg	Piso en Calle Pintor el Greco s/n, Vistalegre - Parque Cruz - Universidades, Córdoba	Piso	piso	f	\N	Vistalegre - Parque Cruz - Universidades	Calle Pintor el Greco s/n	\N	\N	\N	{"Vista Alegre","Parque Cruz Conde"}	zona del anuncio (varios barrios posibles)	168000	\N	100	2	\N	\N	6ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje}	{}	181760	ITP 7,0 %	15000	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:51:03.191+01	\N	2026-12-03 12:35:48.309+01	0
fotocasa:190956331	fotocasa	190956331	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20788798/190956331	https://static.fotocasa.es/images/ads/51e896f6-0be6-4713-8401-b0e16148c1b3?rule=web_412x257	Flat en Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	t	\N	Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	\N	37.8815353	-4.8145552	Parque Azahara	{"Parque Azahara"}	coordenadas	186000	\N	82	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	208832	IVA 10 % + AJD	0	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.036+01	\N	2026-12-03 12:36:27.036+01	0
fotocasa:190394659	fotocasa	190394659	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-trastero-ascensor/190394659/d	https://static.fotocasa.es/images/ads/fc713fa0-535f-4ab3-b77c-6e9bc6f15dc4?rule=web_412x257	Flat en Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	f	\N	Poniente-Norte - Miralbaida - Parque Azahara	\N	37.885936616136334	-4.818313656125361	Parque Azahara	{"Parque Azahara"}	coordenadas fuera de barrio	169900	\N	90	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+trastero,+balcon}	{}	183793	ITP 7,0 %	7200	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.024+01	\N	2026-12-03 12:36:27.024+01	0
fotocasa:190342301	fotocasa	190342301	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking-terraza-trastero-ascensor-no-amueblado/190342301/d	https://static.fotocasa.es/images/ads/43a208be-ef08-4d72-9955-5f8917e38929?rule=web_412x257	Flat en Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	f	\N	Poniente-Norte - Miralbaida - Parque Azahara	\N	37.88524416333678	-4.816025726333712	Miralbaida	{Miralbaida}	coordenadas	169900	\N	95	3	\N	2	\N	\N	1	incluido	desconocido	{+garaje,+trastero,+terraza}	{}	183793	ITP 7,0 %	14250	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.028+01	\N	2026-12-03 12:36:27.028+01	0
fotocasa:190956687	fotocasa	190956687	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20788798/190956687	https://static.fotocasa.es/images/ads/95694be8-53fe-4e9e-884b-ad7d8d7da9ef?rule=web_412x257	Flat en Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	t	\N	Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	\N	37.8815353	-4.8145552	Parque Azahara	{"Parque Azahara"}	coordenadas	186000	\N	83	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	208832	IVA 10 % + AJD	0	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.032+01	\N	2026-12-03 12:36:27.032+01	0
fotocasa:183704548	fotocasa	183704548	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-jardin-terraza-trastero-ascensor/183704548/d	https://static.fotocasa.es/images/ads/0e5a6be4-3fd6-427a-884f-d002a98af800?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.86141933398371	-4.784823213612635	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	158600	\N	85	3	\N	2	\N	\N	1	incluido	reformado	{+reformado,+terraza,+garaje,+trastero,+jardin}	{}	171702	ITP 7,0 %	0	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.04+01	\N	2026-12-03 12:36:27.04+01	0
idealista:108551041	idealista	108551041	https://www.idealista.com/inmueble/108551041/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/62/b5/3a/1348213036.jpg	Chalet pareado en Calle 7, Las Quemadas - Las Quemadillas, Córdoba	Chalet pareado	casa	f	\N	Las Quemadas - Las Quemadillas	Calle 7	\N	\N	\N	{}	sin barrio	183000	\N	275	5	\N	\N	\N	\N	\N	mencionado	desconocido	{+patio,+garaje,+piscina}	{}	197810	ITP 7,0 %	41250	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
fotocasa:191493204	fotocasa	191493204	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-terraza/191493204/d	https://static.fotocasa.es/images/ads/aac1214d-8830-4f90-82b0-6d5deb78060d?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.89452472721751	-4.786312261316224	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	174000	\N	117	3	\N	2	\N	\N	\N	mencionado	buena	{+terraza,+garaje}	{}	188180	ITP 7,0 %	9360	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.118+01	\N	2026-12-03 12:36:27.118+01	0
fotocasa:191156858	fotocasa	191156858	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-ascensor/191156858/d	https://static.fotocasa.es/images/ads/bf208034-1e1c-4914-9a25-e2d89192df7f?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.86087144341244	-4.7846411537647855	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	126000	\N	136	3	\N	2	\N	\N	1	incluido	desconocido	{+balcon,+garaje}	{}	132410	ITP 3,5 %	20400	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.122+01	\N	2026-12-03 12:36:27.122+01	0
fotocasa:190140276	fotocasa	190140276	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-trastero-zona-comunitaria-ascensor-amueblado-piscina/190140276/d	https://static.fotocasa.es/images/ads/a5b52bff-c593-4170-9941-87b4f354e315?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.86067991391555	-4.780110079784382	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	115000	\N	110	3	\N	2	\N	\N	1	incluido	desconocido	{+garaje,+piscina,+balcon,+trastero}	{}	121025	ITP 3,5 %	16500	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.126+01	\N	2026-12-03 12:36:27.126+01	0
fotocasa:191162952	fotocasa	191162952	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-jardin-patio-piscina-amueblado-television/191162952/d	https://static.fotocasa.es/images/ads/8e8ef858-f30d-4bcc-88e2-595b5f6c3db7?rule=web_412x257	House_Chalet en Villarrubia	House_Chalet	casa	f	\N	Villarrubia	\N	37.83815426672784	-4.9385551064029665	Villarubia	{Villarubia}	coordenadas (pedanía)	144900	\N	120	3	\N	2	\N	\N	\N	incluido	buena	{+jardin,+piscina,+patio,+garaje}	{}	151972	ITP 3,5 %	9600	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.13+01	\N	2026-12-03 12:36:27.13+01	0
obranuevaencordoba:residencial-alameda-de-azahara	obranuevaencordoba	residencial-alameda-de-azahara	https://obranuevaencordoba.es/promocion/residencial-alameda-de-azahara/	https://obranuevaencordoba.es/wp-content/uploads/2026/08/Alameda-de-Azahara-01.jpg	Residencial Alameda de Azahara	Obra nueva	piso	t	Libre	\N	\N	37.88070520050766	-4.819720746905743	Parque Azahara	{"Parque Azahara"}	coordenadas	186000	t	82.87	2	{2,3,4}	2	\N	\N	\N	incluido	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	208832	IVA 10 % + AJD	0	[{"m2": 82.87, "hab": 2, "banos": 2, "garaje": null, "nombre": "ESC1.PRIMERO B", "precio": 186000, "mas_iva": true}, {"m2": 81.3, "hab": 2, "banos": 2, "garaje": null, "nombre": "ESC2.PRIMERO E", "precio": 186000, "mas_iva": true}, {"m2": 106.48, "hab": 3, "banos": 2, "garaje": null, "nombre": "ESC2.PRIMERO A", "precio": 230000, "mas_iva": true}, {"m2": 106.48, "hab": 3, "banos": 2, "garaje": null, "nombre": "ESC2.SEGUNDO A", "precio": 233000, "mas_iva": true}, {"m2": 104.64, "hab": 3, "banos": 2, "garaje": null, "nombre": "ESC2.PRIMERO C", "precio": 234000, "mas_iva": true}, {"m2": 107.23, "hab": 3, "banos": 2, "garaje": null, "nombre": "ESC5.PRIMERO A", "precio": 236000, "mas_iva": true}, {"m2": 103.92, "hab": 3, "banos": 2, "garaje": null, "nombre": "ESC5.SEGUNDO B", "precio": 236000, "mas_iva": true}, {"m2": 103.86, "hab": 3, "banos": 2, "garaje": null, "nombre": "ESC5.ATICO C", "precio": 263000, "mas_iva": true}, {"m2": 102.81, "hab": 3, "banos": 2, "garaje": null, "nombre": "ESC2.ATICO C", "precio": 264000, "mas_iva": true}, {"m2": 121.72, "hab": 4, "banos": 2, "garaje": null, "nombre": "ESC3.PRIMERO A", "precio": 299000, "mas_iva": true}]	activo	2026-12-03 12:21:05.633281+01	2026-12-03 12:36:40.4+01	\N	2026-12-03 12:36:40.4+01	0
obranuevaencordoba:insur-avora	obranuevaencordoba	insur-avora	https://obranuevaencordoba.es/promocion/insur-avora/	https://obranuevaencordoba.es/wp-content/uploads/2026/10/261123-Insur-Avora-destacada.jpg	Insur Avora	Obra nueva	piso	t	Libre	\N	\N	37.879390044125095	-4.820562457669757	Parque Azahara	{"Parque Azahara"}	coordenadas	197000	t	89.62	2	{2,3}	2	\N	\N	\N	incluido	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	221064	IVA 10 % + AJD	0	[{"m2": 89.62, "hab": 2, "banos": 2, "garaje": true, "nombre": "P3 1C", "precio": 197000, "mas_iva": true}, {"m2": 90.66, "hab": 2, "banos": 2, "garaje": true, "nombre": "P4 1F", "precio": 199000, "mas_iva": true}, {"m2": 90.66, "hab": 2, "banos": 2, "garaje": true, "nombre": "P4 2F", "precio": 200000, "mas_iva": true}, {"m2": 89.56, "hab": 2, "banos": 2, "garaje": true, "nombre": "P3 2D", "precio": 202000, "mas_iva": true}, {"m2": 111.82, "hab": 3, "banos": 2, "garaje": true, "nombre": "P3 1F", "precio": 239000, "mas_iva": true}, {"m2": 108.32, "hab": 3, "banos": 2, "garaje": true, "nombre": "P3 2E", "precio": 240000, "mas_iva": true}, {"m2": 108.34, "hab": 3, "banos": 2, "garaje": true, "nombre": "P3 1H", "precio": 241000, "mas_iva": true}, {"m2": 111.82, "hab": 3, "banos": 2, "garaje": true, "nombre": "P3 3E", "precio": 242000, "mas_iva": true}]	activo	2026-12-03 12:21:05.633281+01	2026-12-03 12:36:40.402+01	\N	2026-12-03 12:36:40.402+01	0
idealista:113009333	idealista	113009333	https://www.idealista.com/inmueble/113009333/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a2/ca/cd/1489762081.jpg	Chalet adosado en Campo de la Verdad, Córdoba	Chalet adosado	casa	f	\N	Campo de la Verdad	\N	\N	\N	Campo de la Verdad-Miraflores	{"Campo de la Verdad-Miraflores"}	zona del anuncio	139900	\N	100	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+patio,+garaje,+trastero}	{}	146797	ITP 3,5 %	15000	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:51:03.194+01	\N	2026-12-03 12:35:48.272+01	0
idealista:108028426	idealista	108028426	https://www.idealista.com/inmueble/108028426/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/30/12/cf/1331645376.jpg	Casa o chalet en Calle Valdeolleros, Valdeolleros - Zumbacón - Camping, Córdoba	Casa o chalet	casa	f	\N	Valdeolleros - Zumbacón - Camping	Calle Valdeolleros	\N	\N	\N	{Valdeolleros,Camping,Zumbacón-Gavilán}	zona del anuncio (varios barrios posibles)	165000	\N	135	2	\N	\N	\N	\N	\N	mencionado	desconocido	{+garaje,+trastero}	{}	178550	ITP 7,0 %	20250	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:51:03.196+01	\N	2026-12-03 12:35:48.289+01	0
idealista:112971840	idealista	112971840	https://www.idealista.com/inmueble/112971840/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a1/ed/a4/1496518112.jpg	Piso en Plaza del Conde de Gavia, 7, Casco Histórico - Corredera - Ribera, Córdoba	Piso	piso	f	\N	Casco Histórico - Corredera - Ribera	Plaza del Conde de Gavia, 7	\N	\N	\N	{"La Magdalena","San Pedro","San Andrés-San Pablo","San Francisco-Ribera",Ribera}	zona del anuncio (varios barrios posibles)	178900	\N	83	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+patio,+garaje,+trastero}	{}	193423	ITP 7,0 %	12450	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:51:03.198+01	\N	2026-12-03 12:35:48.301+01	0
idealista:110677758	idealista	110677758	https://www.idealista.com/inmueble/110677758/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/76/e8/57/1412102097.jpg	Piso en La Viñuela, Córdoba	Piso	piso	f	\N	La Viñuela	\N	\N	\N	Viñuela-Rescatado	{Viñuela-Rescatado}	zona del anuncio	153500	\N	100	3	\N	\N	1ª planta exterior sin ascensor	1	0	mencionado	reformado	{+reformado,+garaje,+trastero}	{}	166245	ITP 7,0 %	0	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:51:03.201+01	\N	2026-12-03 12:35:48.313+01	0
idealista:108842841	idealista	108842841	https://www.idealista.com/inmueble/108842841/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/e5/04/25/1356729435.jpg	Casa o chalet en El Higuerón, Córdoba	Casa o chalet	casa	f	\N	El Higuerón	\N	\N	\N	El Higuerón	{"El Higuerón"}	zona del anuncio	105000	\N	84	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+garaje}	{}	110675	ITP 3,5 %	12600	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:51:03.204+01	\N	2026-12-03 12:35:48.317+01	0
idealista:112985957	idealista	112985957	https://www.idealista.com/inmueble/112985957/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/ed/e0/19/1488957105.jpg	Piso en Calle Hermanos López Diéguez, Casco Histórico - Ollerías - Marrubial, Córdoba	Piso	piso	f	\N	Casco Histórico - Ollerías - Marrubial	Calle Hermanos López Diéguez	\N	\N	\N	{"Santa Marina","San Lorenzo",Ollerías,"Cerro de la Golondrina"}	zona del anuncio (varios barrios posibles)	180000	\N	127	3	\N	\N	1ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+garaje}	{}	194600	ITP 7,0 %	19050	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
idealista:112928764	idealista	112928764	https://www.idealista.com/inmueble/112928764/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/75/13/84/1486971673.jpg	Piso en Calle Hermanos López Diéguez, Casco Histórico - Ollerías - Marrubial, Córdoba	Piso	piso	f	\N	Casco Histórico - Ollerías - Marrubial	Calle Hermanos López Diéguez	\N	\N	\N	{"Santa Marina","San Lorenzo",Ollerías,"Cerro de la Golondrina"}	zona del anuncio (varios barrios posibles)	180000	\N	127	3	\N	\N	1ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+garaje,+trastero}	{}	194600	ITP 7,0 %	19050	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
idealista:112691199	idealista	112691199	https://www.idealista.com/inmueble/112691199/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/28/79/39/1488454989.jpg	Piso en Calle Hermanos López Diéguez, Casco Histórico - Ollerías - Marrubial, Córdoba	Piso	piso	f	\N	Casco Histórico - Ollerías - Marrubial	Calle Hermanos López Diéguez	\N	\N	\N	{"Santa Marina","San Lorenzo",Ollerías,"Cerro de la Golondrina"}	zona del anuncio (varios barrios posibles)	180000	\N	127	3	\N	\N	1ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+garaje}	{}	194600	ITP 7,0 %	19050	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
fotocasa:191505496	fotocasa	191505496	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-trastero-ascensor/191505496/d	https://static.fotocasa.es/images/ads/01bd02e2-e49d-4270-8834-b8cba91e934f?rule=web_412x257	Flat en Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	f	\N	Poniente-Norte - Miralbaida - Parque Azahara	\N	37.8871005753169	-4.813634093283368	Huerta de Santa Isabel Oeste	{"Huerta de Santa Isabel Oeste"}	coordenadas	138500	\N	130	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+trastero}	{}	145348	ITP 3,5 %	10400	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.114+01	\N	2026-12-03 12:36:27.114+01	0
obranuevaencordoba:edificio-conecta	obranuevaencordoba	edificio-conecta	https://obranuevaencordoba.es/promocion/edificio-conecta/	https://obranuevaencordoba.es/wp-content/uploads/2026/09/Edificio-Conecta-01.jpg	Edificio Conecta	Obra nueva	piso	t	VPO	\N	\N	37.87914088381128	-4.819447661428849	Parque Azahara	{"Parque Azahara"}	coordenadas	171000	t	79.23	2	{2,3}	2	\N	\N	\N	incluido	nueva	{vpo,cooperativa,+terraza,+garaje,+piscina,+trastero}	{vpo,cooperativa}	192152	IVA 10 % + AJD	0	[{"m2": 79.23, "hab": 2, "banos": 2, "garaje": true, "nombre": "ESC2. 2º C", "precio": 171000, "mas_iva": true}, {"m2": 84.55, "hab": 2, "banos": 2, "garaje": true, "nombre": "ESC2. 3º B", "precio": 183600, "mas_iva": true}, {"m2": 104.48, "hab": 3, "banos": 2, "garaje": true, "nombre": "ESC1. 1º A", "precio": 212600, "mas_iva": true}, {"m2": 104.9, "hab": 3, "banos": 2, "garaje": true, "nombre": "ESC1. 2º C", "precio": 213900, "mas_iva": true}, {"m2": 105.62, "hab": 3, "banos": 2, "garaje": true, "nombre": "ESC1. 3º B", "precio": 214100, "mas_iva": true}, {"m2": 104.44, "hab": 3, "banos": 2, "garaje": true, "nombre": "ESC2. 3º D", "precio": 218200, "mas_iva": true}]	activo	2026-12-03 12:21:05.633281+01	2026-12-03 12:36:40.398+01	\N	2026-12-03 12:36:40.398+01	0
idealista:112596062	idealista	112596062	https://www.idealista.com/inmueble/112596062/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/f9/e0/a6/1480989970.jpg	Piso en Calle Pelagio, Fuensanta - Arcángel - Santuario, Córdoba	Piso	piso	f	\N	Fuensanta - Arcángel - Santuario	Calle Pelagio	\N	\N	\N	{Arcángel,Santuario,"Polígono de la Fuensanta"}	zona del anuncio (varios barrios posibles)	163000	\N	78	3	\N	\N	1ª planta exterior sin ascensor	1	0	mencionado	reformado	{+reformado,+garaje,+trastero}	{}	176410	ITP 7,0 %	0	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
idealista:112735209	idealista	112735209	https://www.idealista.com/inmueble/112735209/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/02/2e/87/1496564609.jpg	Piso en Calle Hermanos López Diéguez, Casco Histórico - Ollerías - Marrubial, Córdoba	Piso	piso	f	\N	Casco Histórico - Ollerías - Marrubial	Calle Hermanos López Diéguez	\N	\N	\N	{"Santa Marina","San Lorenzo",Ollerías,"Cerro de la Golondrina"}	zona del anuncio (varios barrios posibles)	180000	\N	127	3	\N	\N	1ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+garaje,+trastero}	{}	194600	ITP 7,0 %	19050	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
idealista:113212139	idealista	113212139	https://www.idealista.com/inmueble/113212139/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/fa/44/77/1496950770.jpg	Piso en Cercadilla - Medina Azahara, Córdoba	Piso	piso	f	\N	Cercadilla - Medina Azahara	\N	\N	\N	Cercadilla-Medina Azahara	{"Cercadilla-Medina Azahara"}	zona del anuncio	199000	\N	103	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+terraza,+garaje,+trastero}	{}	214930	ITP 7,0 %	15450	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
idealista:112848010	idealista	112848010	https://www.idealista.com/inmueble/112848010/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/35/f2/7f/1484207852.jpg	Piso en Poeta Blanco Criado, 10, La Viñuela, Córdoba	Piso	piso	f	\N	La Viñuela	Poeta Blanco Criado, 10	\N	\N	Viñuela-Rescatado	{Viñuela-Rescatado}	zona del anuncio	200000	\N	75	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero}	{}	216000	ITP 7,0 %	11250	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
idealista:102342391	idealista	102342391	https://www.idealista.com/inmueble/102342391/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/c7/e6/8b/1152497850.jpg	Casa o chalet independiente en Cerro Muriano, Córdoba	Casa o chalet independiente	casa	f	\N	Cerro Muriano	\N	\N	\N	\N	{}	sin barrio	199000	\N	110	2	\N	\N	\N	\N	\N	mencionado	reformado	{+reformado,+garaje,+piscina}	{}	214930	ITP 7,0 %	0	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
idealista:107357390	idealista	107357390	https://www.idealista.com/inmueble/107357390/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/84/3f/19/1461681527.jpg	Casa o chalet en Alcolea, Córdoba	Casa o chalet	casa	f	\N	Alcolea	\N	\N	\N	Alcolea	{Alcolea}	zona del anuncio	168000	\N	256	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+patio,+garaje}	{}	181760	ITP 7,0 %	38400	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
idealista:108577186	idealista	108577186	https://www.idealista.com/inmueble/108577186/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/63/ab/88/1348944457.jpg	Piso en Pasaje Solidaridad, Fuensanta - Arcángel - Santuario, Córdoba	Piso	piso	f	\N	Fuensanta - Arcángel - Santuario	Pasaje Solidaridad	\N	\N	\N	{Arcángel,Santuario,"Polígono de la Fuensanta"}	zona del anuncio (varios barrios posibles)	144000	\N	148	4	\N	\N	5ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+terraza,+garaje,+trastero}	{}	151040	ITP 3,5 %	22200	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
idealista:113209623	idealista	113209623	https://www.idealista.com/inmueble/113209623/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/f2/3e/2c/1496850854.jpg	Piso en Pasaje Maruja Cazalla, Tablero, Córdoba	Piso	piso	f	\N	Tablero	Pasaje Maruja Cazalla	\N	\N	El Tablero	{"El Tablero"}	zona del anuncio	190000	\N	90	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero}	{}	205300	ITP 7,0 %	13500	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
idealista:113000493	idealista	113000493	https://www.idealista.com/inmueble/113000493/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/2b/97/51/1489456386.jpg	Piso en Huerta de la Reina, Córdoba	Piso	piso	f	\N	Huerta de la Reina	\N	\N	\N	Huerta de la Reina	{"Huerta de la Reina"}	zona del anuncio	200000	\N	115	3	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+terraza,+garaje}	{}	216000	ITP 7,0 %	17250	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
idealista:112629128	idealista	112629128	https://www.idealista.com/inmueble/112629128/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/61/32/f9/1495843366.jpg	Piso en Santa Rosa - San José, Córdoba	Piso	piso	f	\N	Santa Rosa - San José	\N	\N	\N	\N	{"Santa Rosa","Huerta de San Rafael"}	zona del anuncio (varios barrios posibles)	189500	\N	80	3	\N	\N	3ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+terraza,+balcon,+garaje}	{}	204765	ITP 7,0 %	12000	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
idealista:112858511	idealista	112858511	https://www.idealista.com/inmueble/112858511/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/1d/c3/d8/1485683243.jpg	Piso en Sector sur - Santa Cruz, Córdoba	Piso	piso	f	\N	Sector sur - Santa Cruz	\N	\N	\N	\N	{"Sector Sur","Polígono Guadalquivir","Fray Albino"}	zona del anuncio (varios barrios posibles)	138900	\N	103	2	\N	\N	3ª planta exterior con ascensor	1	1	mencionado	desconocido	{+terraza,+balcon,+garaje}	{}	145762	ITP 3,5 %	15450	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
idealista:111458634	idealista	111458634	https://www.idealista.com/inmueble/111458634/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/fd/e5/df/1495905962.jpg	Piso en El Cairo, Córdoba	Piso	piso	f	\N	El Cairo	\N	\N	\N	\N	{}	sin barrio	205000	\N	96	3	\N	\N	2ª planta exterior con ascensor	1	1	mencionado	desconocido	{+terraza,+garaje,+trastero}	{}	221350	ITP 7,0 %	14400	\N	activo	2026-12-03 12:51:03.223619+01	2026-12-03 12:51:03.223619+01	\N	\N	0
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
21	obranuevaencordoba:edificio-conecta	3	2026-12-03 12:21:05.633281+01	nuevo	\N	{"precio": 171000}
22	obranuevaencordoba:residencial-alameda-de-azahara	3	2026-12-03 12:21:05.633281+01	nuevo	\N	{"precio": 186000}
23	obranuevaencordoba:insur-avora	3	2026-12-03 12:21:05.633281+01	nuevo	\N	{"precio": 197000}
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
\.


--
-- Data for Name: duplicado; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.duplicado (id, usuario_id, a, b, motivo, estado, creado, tipo) FROM stdin;
1	1	fotocasa:190956687	idealista:112610892	Parque Azahara · 2 dorm. · 83 y 82 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01	misma
2	1	fotocasa:190956687	idealista:112607562	Parque Azahara · 2 dorm. · 83 y 83 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01	misma
3	1	fotocasa:190956331	idealista:112610892	Parque Azahara · 2 dorm. · 82 y 82 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01	misma
4	1	fotocasa:190956331	idealista:112607562	Parque Azahara · 2 dorm. · 82 y 83 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01	misma
21	1	idealista:112610892	obranuevaencordoba:residencial-alameda-de-azahara	Coincide con el piso ESC2.PRIMERO E de la promoción: 2 dorm. · 81 m² · 186.000 €	pendiente	2026-12-03 12:39:46.149086+01	promocion
22	1	idealista:112607562	obranuevaencordoba:residencial-alameda-de-azahara	Coincide con el piso ESC1.PRIMERO B de la promoción: 2 dorm. · 83 m² · 186.000 €	pendiente	2026-12-03 12:39:46.149086+01	promocion
24	1	fotocasa:190956331	obranuevaencordoba:residencial-alameda-de-azahara	Coincide con el piso ESC2.PRIMERO E de la promoción: 2 dorm. · 81 m² · 186.000 €	pendiente	2026-12-03 12:39:46.149086+01	promocion
26	1	fotocasa:190956687	obranuevaencordoba:residencial-alameda-de-azahara	Coincide con el piso ESC1.PRIMERO B de la promoción: 2 dorm. · 83 m² · 186.000 €	pendiente	2026-12-03 12:39:46.149086+01	promocion
\.


--
-- Data for Name: escaneo; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.escaneo (id, tanda, usuario_id, tipo, fuente, estado, inicio, fin, latido, progreso, total_portal, paginas, leidos, completo, errores, resumen) FROM stdin;
3	ca55b4a4-2992-47bb-84d0-d83d8ec49843	1	nuevas	obranuevaencordoba	ok	2026-12-03 12:20:29.819633+01	2026-12-03 12:21:05.654+01	2026-12-03 12:21:05.638+01	{"nota": "7 anuncios leídos", "hecho": 8, "total": 8}	7	8	7	t	{}	{"leidos": 7, "nuevas": 3, "descartadas": 1, "fuera_de_filtros": 3, "quedan_sin_guardar": 0}
6	15b4eb15-402e-4be7-9e9f-e2ce3d296bf3	1	revision	fotocasa	ok	2026-12-03 12:35:48.36755+01	2026-12-03 12:36:27.144+01	2026-12-03 12:36:27.139+01	{"nota": "10 de 10 anuncios abiertos", "hecho": 10, "total": 10}	\N	\N	\N	\N	{}	{"vivas": 10, "revisadas": 10}
4	d5fec3fd-8e0b-406e-bcfd-d3513d1f96d2	1	nuevas	idealista	detenido	2026-12-03 12:26:52.90418+01	2026-12-03 12:27:01.594+01	2026-12-03 12:27:00.806+01	{"nota": "60 anuncios leídos", "hecho": 2, "total": 63}	\N	\N	\N	\N	{}	\N
7	15b4eb15-402e-4be7-9e9f-e2ce3d296bf3	1	revision	obranuevaencordoba	ok	2026-12-03 12:36:27.191701+01	2026-12-03 12:36:40.409+01	2026-12-03 12:36:40.404+01	{"nota": "3 de 3 anuncios abiertos", "hecho": 3, "total": 3}	\N	\N	\N	\N	{}	{"vivas": 3, "revisadas": 3}
1	ca55b4a4-2992-47bb-84d0-d83d8ec49843	1	nuevas	idealista	ok	2026-12-03 12:10:49.698351+01	2026-12-03 12:15:11.237+01	2026-12-03 12:15:11.219+01	{"nota": "1470 anuncios leídos", "hecho": 49, "total": 63}	1885	49	1470	f	{"HTTP 504 en la página 50"}	{"leidos": 1470, "nuevas": 10, "descartadas": 3, "fuera_de_filtros": 1441, "quedan_sin_guardar": 16}
5	15b4eb15-402e-4be7-9e9f-e2ce3d296bf3	1	revision	idealista	ok	2026-12-03 12:35:05.000989+01	2026-12-03 12:35:48.332+01	2026-12-03 12:35:48.327+01	{"nota": "10 de 10 anuncios abiertos", "hecho": 10, "total": 10}	\N	\N	\N	\N	{}	{"vivas": 10, "revisadas": 10}
2	ca55b4a4-2992-47bb-84d0-d83d8ec49843	1	nuevas	fotocasa	ok	2026-12-03 12:15:11.278237+01	2026-12-03 12:20:29.786+01	2026-12-03 12:20:29.764+01	{"nota": "2159 anuncios leídos", "hecho": 72, "total": 72}	2221	72	2159	t	{}	{"leidos": 2159, "nuevas": 10, "descartadas": 75, "fuera_de_filtros": 1967, "quedan_sin_guardar": 107}
8	56e5ec5b-d768-40ac-9318-2d892ecb9ca3	1	nuevas	idealista	ok	2026-12-03 12:47:56.965491+01	2026-12-03 12:51:03.252+01	2026-12-03 12:51:03.233+01	{"nota": "990 anuncios leídos", "hecho": 33, "total": 44}	1303	33	990	f	{"HTTP 500 en la página 34"}	{"leidos": 990, "nuevas": 16, "descartadas": 3, "ya_guardadas": 10, "fuera_de_filtros": 961}
9	56e5ec5b-d768-40ac-9318-2d892ecb9ca3	1	nuevas	fotocasa	en_curso	2026-12-03 12:51:03.294872+01	\N	2026-12-03 12:51:03.294872+01	{"hecho": 0}	\N	\N	\N	\N	{}	\N
\.


--
-- Data for Name: usuario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.usuario (id, nombre, creado, presupuesto_ideal, presupuesto_objetivo, presupuesto_maximo, reforma_tope_m2, webs, filtros, pesos) FROM stdin;
1	Yo	2026-12-03 11:22:28.716974+01	200000	220000	240000	1200	{idealista,fotocasa,obranuevaencordoba}	{"tipo": "ambos", "garaje": true, "m2_min": 75, "hab_min": 2, "exterior": true, "banos_min": 2, "ascensor_o_bajo": false, "excluir_reformar": false, "precio_max_portal": 225000}	\N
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
11	1	2026-12-03 12:20:29.769316+01	\N	\N
12	1	2026-12-03 12:20:29.769316+01	\N	\N
13	1	2026-12-03 12:20:29.769316+01	\N	\N
14	1	2026-12-03 12:20:29.769316+01	\N	\N
15	1	2026-12-03 12:20:29.769316+01	\N	\N
16	1	2026-12-03 12:20:29.769316+01	\N	\N
17	1	2026-12-03 12:20:29.769316+01	\N	\N
18	1	2026-12-03 12:20:29.769316+01	\N	\N
19	1	2026-12-03 12:20:29.769316+01	\N	\N
20	1	2026-12-03 12:20:29.769316+01	\N	\N
21	1	2026-12-03 12:21:05.643115+01	\N	\N
22	1	2026-12-03 12:21:05.643115+01	\N	\N
23	1	2026-12-03 12:21:05.643115+01	\N	\N
24	1	2026-12-03 12:51:03.238735+01	\N	\N
25	1	2026-12-03 12:51:03.238735+01	\N	\N
26	1	2026-12-03 12:51:03.238735+01	\N	\N
27	1	2026-12-03 12:51:03.238735+01	\N	\N
28	1	2026-12-03 12:51:03.238735+01	\N	\N
29	1	2026-12-03 12:51:03.238735+01	\N	\N
30	1	2026-12-03 12:51:03.238735+01	\N	\N
31	1	2026-12-03 12:51:03.238735+01	\N	\N
32	1	2026-12-03 12:51:03.238735+01	\N	\N
33	1	2026-12-03 12:51:03.238735+01	\N	\N
34	1	2026-12-03 12:51:03.238735+01	\N	\N
35	1	2026-12-03 12:51:03.238735+01	\N	\N
36	1	2026-12-03 12:51:03.238735+01	\N	\N
37	1	2026-12-03 12:51:03.238735+01	\N	\N
38	1	2026-12-03 12:51:03.238735+01	\N	\N
39	1	2026-12-03 12:51:03.238735+01	\N	\N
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
1	fotocasa:190394659	11
1	fotocasa:190342301	12
1	fotocasa:190956687	13
1	fotocasa:190956331	14
1	fotocasa:183704548	15
1	fotocasa:191505496	16
1	fotocasa:191493204	17
1	fotocasa:191156858	18
1	fotocasa:190140276	19
1	fotocasa:191162952	20
1	obranuevaencordoba:edificio-conecta	21
1	obranuevaencordoba:residencial-alameda-de-azahara	22
1	obranuevaencordoba:insur-avora	23
1	idealista:113212139	24
1	idealista:107357390	25
1	idealista:111458634	26
1	idealista:113209623	27
1	idealista:112928764	28
1	idealista:112629128	29
1	idealista:102342391	30
1	idealista:112858511	31
1	idealista:112848010	32
1	idealista:108551041	33
1	idealista:112985957	34
1	idealista:113000493	35
1	idealista:112596062	36
1	idealista:112691199	37
1	idealista:108577186	38
1	idealista:112735209	39
\.


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE SET; Schema: drizzle; Owner: -
--

SELECT pg_catalog.setval('drizzle.__drizzle_migrations_id_seq', 4, true);


--
-- Name: analisis_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.analisis_id_seq', 1, false);


--
-- Name: cambio_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cambio_id_seq', 39, true);


--
-- Name: duplicado_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.duplicado_id_seq', 26, true);


--
-- Name: escaneo_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.escaneo_id_seq', 9, true);


--
-- Name: usuario_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.usuario_id_seq', 1, true);


--
-- Name: vivienda_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.vivienda_id_seq', 39, true);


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



