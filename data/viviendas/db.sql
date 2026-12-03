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
    nota text,
    principal text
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
\.


--
-- Data for Name: analisis; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.analisis (id, usuario_id, anuncio_clave, fecha, datos) FROM stdin;
\.


--
-- Data for Name: anuncio; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.anuncio (clave, fuente, id_portal, url, img, titulo, tipo, categoria, obra_nueva, regimen, zona_portal, calle, lat, lon, barrio, barrios_posibles, barrio_metodo, precio, precio_mas_iva, m2, hab, hab_opciones, banos, planta, exterior, ascensor, garaje, conservacion, marcas, alarmas, compra, impuestos, reforma_estimada, estado, primera_vez, ultima_vez, retirado_desde, ultima_revision, dudas, promocion, unidad, plano, telefono, anunciante, imgs, huellas) FROM stdin;
idealista:109381856	idealista	109381856	https://www.idealista.com/inmueble/109381856/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a9/39/56/1372955955.jpg	Casa o chalet en Campo de la Verdad, Córdoba	Casa o chalet	casa	f	\N	Campo de la Verdad	\N	\N	\N	Campo de la Verdad-Miraflores	{"Campo de la Verdad-Miraflores"}	zona del anuncio	140000	\N	196	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+garaje}	{}	146900	ITP 3,5 %	29400	activo	2026-12-03 13:30:01.753486+01	2026-12-03 13:30:01.753486+01	\N	\N	0	\N	\N	\N	\N	Inmobiliaria Forte	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a9/39/56/1372955955.jpg}	{03c646f68612a0c1}
idealista:113172566	idealista	113172566	https://www.idealista.com/inmueble/113172566/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/47/93/36/1495525316.jpg	Piso en Calle de Damasco, Ciudad Jardín, Córdoba	Piso	piso	f	\N	Ciudad Jardín	Calle de Damasco	\N	\N	Ciudad Jardín	{"Ciudad Jardín"}	zona del anuncio	163000	\N	80	3	\N	\N	7ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje}	{}	176410	ITP 7,0 %	12000	activo	2026-12-03 12:15:11.211586+01	2026-12-03 13:30:01.708+01	\N	2026-12-03 13:30:01.708+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/47/93/36/1495525316.jpg}	{0117171733b3a3a5}
idealista:109936524	idealista	109936524	https://www.idealista.com/inmueble/109936524/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/68/81/f1/1390245100.jpg	Casa o chalet independiente en Villarrubia, Córdoba	Casa o chalet independiente	casa	f	\N	Villarrubia	\N	\N	\N	Villarubia	{Villarubia}	zona del anuncio	160000	\N	300	5	\N	\N	\N	\N	\N	mencionado	reformado	{+reformado,+garaje}	{}	173200	ITP 7,0 %	0	activo	2026-12-03 13:30:01.753486+01	2026-12-03 13:30:01.753486+01	\N	\N	0	\N	\N	\N	\N	Inmobiliaria Forte	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/68/81/f1/1390245100.jpg}	{169e1babab828383}
idealista:108577186	idealista	108577186	https://www.idealista.com/inmueble/108577186/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/63/ab/88/1348944457.jpg	Piso en Pasaje Solidaridad, Fuensanta - Arcángel - Santuario, Córdoba	Piso	piso	f	\N	Fuensanta - Arcángel - Santuario	Pasaje Solidaridad	\N	\N	\N	{Arcángel,Santuario,"Polígono de la Fuensanta"}	zona del anuncio (varios barrios posibles)	144000	\N	148	4	\N	\N	5ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+terraza,+garaje,+trastero}	{}	151040	ITP 3,5 %	22200	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.722+01	\N	2026-12-03 13:30:01.722+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/63/ab/88/1348944457.jpg}	{7d34373706171157}
idealista:113100958	idealista	113100958	https://www.idealista.com/inmueble/113100958/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/61/bd/e7/1493060825.jpg	Piso en Agrupacion Cordoba, Valdeolleros - Zumbacón - Camping, Córdoba	Piso	piso	f	\N	Valdeolleros - Zumbacón - Camping	Agrupacion Cordoba	\N	\N	\N	{Valdeolleros,Camping,Zumbacón-Gavilán}	zona del anuncio (varios barrios posibles)	170000	\N	77	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	reformado	{+reformado,+garaje}	{}	183900	ITP 7,0 %	0	activo	2026-12-03 12:15:11.211586+01	2026-12-03 13:30:01.67+01	\N	2026-12-03 13:30:01.67+01	0	\N	\N	\N	\N	Carlos Lucena Asesoramiento Inmobiliario	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/61/bd/e7/1493060825.jpg}	{7724ad78d9722939}
idealista:111168185	idealista	111168185	https://www.idealista.com/inmueble/111168185/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/b6/99/4b/1433910521.jpg	Piso en Naranjo - Mirabueno, Córdoba	Piso	piso	f	\N	Naranjo - Mirabueno	\N	\N	\N	El Naranjo	{"El Naranjo"}	zona del anuncio	135000	\N	100	2	\N	\N	Bajo exterior sin ascensor	1	0	mencionado	reformado	{+reformado,+patio,+garaje}	{}	141725	ITP 3,5 %	0	activo	2026-12-03 13:30:01.753486+01	2026-12-03 13:30:01.753486+01	\N	\N	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/b6/99/4b/1433910521.jpg}	{1f1f37373737333d}
idealista:112642336	idealista	112642336	https://www.idealista.com/inmueble/112642336/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/94/ff/c9/1476962959.jpg	Casa o chalet independiente en Campo de la Verdad, Córdoba	Casa o chalet independiente	casa	f	\N	Campo de la Verdad	\N	\N	\N	Campo de la Verdad-Miraflores	{"Campo de la Verdad-Miraflores"}	zona del anuncio	140000	\N	196	3	\N	\N	\N	\N	\N	mencionado	reformado	{+reformado,+garaje}	{}	146900	ITP 3,5 %	0	activo	2026-12-03 13:30:01.753486+01	2026-12-03 13:30:01.753486+01	\N	\N	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/94/ff/c9/1476962959.jpg}	{55114165e58d4e47}
idealista:109636454	idealista	109636454	https://www.idealista.com/inmueble/109636454/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/c0/3e/01/1380853540.jpg	Piso en Fuensanta - Arcángel - Santuario, Córdoba	Piso	piso	f	\N	Fuensanta - Arcángel - Santuario	\N	\N	\N	\N	{Arcángel,Santuario,"Polígono de la Fuensanta"}	zona del anuncio (varios barrios posibles)	155000	\N	80	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+terraza,+garaje}	{}	167850	ITP 7,0 %	12000	activo	2026-12-03 13:30:01.753486+01	2026-12-03 13:30:01.753486+01	\N	\N	0	\N	\N	\N	\N	Inmobiliaria Forte	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/c0/3e/01/1380853540.jpg}	{0f0c189e9c1f1e99}
idealista:108551041	idealista	108551041	https://www.idealista.com/inmueble/108551041/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/62/b5/3a/1348213036.jpg	Chalet pareado en Calle 7, Las Quemadas - Las Quemadillas, Córdoba	Chalet pareado	casa	f	\N	Las Quemadas - Las Quemadillas	Calle 7	\N	\N	\N	{}	sin barrio	183000	\N	275	5	\N	\N	\N	\N	\N	mencionado	desconocido	{+patio,+garaje,+piscina}	{}	197810	ITP 7,0 %	41250	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.677+01	\N	2026-12-03 13:30:01.677+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/62/b5/3a/1348213036.jpg}	{389c363e076767e7}
fotocasa:190342301	fotocasa	190342301	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking-terraza-trastero-ascensor-no-amueblado/190342301/d	https://static.fotocasa.es/images/ads/43a208be-ef08-4d72-9955-5f8917e38929?rule=web_412x257	Flat en Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	f	\N	Poniente-Norte - Miralbaida - Parque Azahara	\N	37.88524416333678	-4.816025726333712	Miralbaida	{Miralbaida}	coordenadas	169900	\N	95	3	\N	2	\N	\N	1	incluido	desconocido	{+garaje,+trastero,+terraza}	{}	183793	ITP 7,0 %	14250	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:54:50.139+01	\N	2026-12-03 12:36:27.028+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/43a208be-ef08-4d72-9955-5f8917e38929?rule=web_412x257}	\N
fotocasa:190956687	fotocasa	190956687	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20788798/190956687	https://static.fotocasa.es/images/ads/95694be8-53fe-4e9e-884b-ad7d8d7da9ef?rule=web_412x257	Flat en Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	t	\N	Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	\N	37.8815353	-4.8145552	Parque Azahara	{"Parque Azahara"}	coordenadas	186000	\N	83	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	208832	IVA 10 % + AJD	0	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:54:50.141+01	\N	2026-12-03 12:36:27.032+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/95694be8-53fe-4e9e-884b-ad7d8d7da9ef?rule=web_412x257}	\N
fotocasa:190956331	fotocasa	190956331	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20788798/190956331	https://static.fotocasa.es/images/ads/51e896f6-0be6-4713-8401-b0e16148c1b3?rule=web_412x257	Flat en Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	t	\N	Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	\N	37.8815353	-4.8145552	Parque Azahara	{"Parque Azahara"}	coordenadas	186000	\N	82	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	208832	IVA 10 % + AJD	0	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:54:50.131+01	\N	2026-12-03 12:36:27.036+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/51e896f6-0be6-4713-8401-b0e16148c1b3?rule=web_412x257}	\N
fotocasa:190394659	fotocasa	190394659	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-trastero-ascensor/190394659/d	https://static.fotocasa.es/images/ads/fc713fa0-535f-4ab3-b77c-6e9bc6f15dc4?rule=web_412x257	Flat en Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	f	\N	Poniente-Norte - Miralbaida - Parque Azahara	\N	37.885936616136334	-4.818313656125361	Parque Azahara	{"Parque Azahara"}	coordenadas fuera de barrio	169900	\N	90	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+trastero,+balcon}	{}	183793	ITP 7,0 %	7200	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:54:50.135+01	\N	2026-12-03 12:36:27.024+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/fc713fa0-535f-4ab3-b77c-6e9bc6f15dc4?rule=web_412x257}	\N
fotocasa:191156858	fotocasa	191156858	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-ascensor/191156858/d	https://static.fotocasa.es/images/ads/bf208034-1e1c-4914-9a25-e2d89192df7f?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.86087144341244	-4.7846411537647855	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	126000	\N	136	3	\N	2	\N	\N	1	incluido	desconocido	{+balcon,+garaje}	{}	132410	ITP 3,5 %	20400	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:54:50.148+01	\N	2026-12-03 12:36:27.122+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/bf208034-1e1c-4914-9a25-e2d89192df7f?rule=web_412x257}	\N
idealista:113009333	idealista	113009333	https://www.idealista.com/inmueble/113009333/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a2/ca/cd/1489762081.jpg	Chalet adosado en Campo de la Verdad, Córdoba	Chalet adosado	casa	f	\N	Campo de la Verdad	\N	\N	\N	Campo de la Verdad-Miraflores	{"Campo de la Verdad-Miraflores"}	zona del anuncio	139900	\N	100	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+patio,+garaje,+trastero}	{}	146797	ITP 3,5 %	15000	activo	2026-12-03 12:15:11.211586+01	2026-12-03 13:30:01.68+01	\N	2026-12-03 13:30:01.68+01	0	\N	\N	\N	\N	Interiorismo Stylo 10 S.L.U.	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a2/ca/cd/1489762081.jpg}	{1f1b9b9b9b9a9a9e}
fotocasa:191542612	fotocasa	191542612	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/191542612/d	https://static.fotocasa.es/images/ads/93d3a131-85fc-4d98-a405-d1437a32e97e?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.73248407758183	-4.634571206612487	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/93d3a131-85fc-4d98-a405-d1437a32e97e?rule=web_412x257}	\N
fotocasa:191533468	fotocasa	191533468	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/191533468/d	https://static.fotocasa.es/images/ads/48b6a64c-134c-4c3e-ad51-ace74c04152c?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.73287566621078	-4.63452916431009	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/48b6a64c-134c-4c3e-ad51-ace74c04152c?rule=web_412x257}	\N
fotocasa:191051536	fotocasa	191051536	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-amueblado/191051536/d	https://static.fotocasa.es/images/ads/0801712c-49ce-4f6c-aa00-09f3018f0613?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88655775995822	-4.773321618119784	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	incluido	buena	{+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/0801712c-49ce-4f6c-aa00-09f3018f0613?rule=web_412x257}	\N
fotocasa:186367074	fotocasa	186367074	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking-jardin-terraza-trastero/186367074/d	https://static.fotocasa.es/images/ads/1c6f939d-6cde-4e28-a59d-cfdb52836575?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.84070634460431	-4.893172500308598	Villarubia	{Villarubia}	coordenadas (pedanía)	189999	\N	150	4	\N	2	\N	\N	\N	incluido	buena	{+jardin,+terraza,+garaje,+trastero}	{}	205299	ITP 7,0 %	12000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/1c6f939d-6cde-4e28-a59d-cfdb52836575?rule=web_412x257}	\N
idealista:110677758	idealista	110677758	https://www.idealista.com/inmueble/110677758/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/76/e8/57/1412102097.jpg	Piso en La Viñuela, Córdoba	Piso	piso	f	\N	La Viñuela	\N	\N	\N	Viñuela-Rescatado	{Viñuela-Rescatado}	zona del anuncio	153500	\N	100	3	\N	\N	1ª planta exterior sin ascensor	1	0	mencionado	reformado	{+reformado,+garaje,+trastero}	{}	166245	ITP 7,0 %	0	activo	2026-12-03 12:15:11.211586+01	2026-12-03 13:30:01.687+01	\N	2026-12-03 13:30:01.687+01	0	\N	\N	\N	\N	Casabank	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/76/e8/57/1412102097.jpg}	{7c7c1c6a2e3624ad}
idealista:108842841	idealista	108842841	https://www.idealista.com/inmueble/108842841/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/e5/04/25/1356729435.jpg	Casa o chalet en El Higuerón, Córdoba	Casa o chalet	casa	f	\N	El Higuerón	\N	\N	\N	El Higuerón	{"El Higuerón"}	zona del anuncio	105000	\N	84	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+garaje}	{}	110675	ITP 3,5 %	12600	activo	2026-12-03 12:15:11.211586+01	2026-12-03 13:30:01.689+01	\N	2026-12-03 13:30:01.689+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/e5/04/25/1356729435.jpg}	{3051900c2c2e367f}
idealista:108028426	idealista	108028426	https://www.idealista.com/inmueble/108028426/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/30/12/cf/1331645376.jpg	Casa o chalet en Calle Valdeolleros, Valdeolleros - Zumbacón - Camping, Córdoba	Casa o chalet	casa	f	\N	Valdeolleros - Zumbacón - Camping	Calle Valdeolleros	\N	\N	\N	{Valdeolleros,Camping,Zumbacón-Gavilán}	zona del anuncio (varios barrios posibles)	165000	\N	135	2	\N	\N	\N	\N	\N	mencionado	desconocido	{+garaje,+trastero}	{}	178550	ITP 7,0 %	20250	activo	2026-12-03 12:15:11.211586+01	2026-12-03 13:30:01.682+01	\N	2026-12-03 13:30:01.682+01	0	\N	\N	\N	\N	Inmobiliaria Séneca	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/30/12/cf/1331645376.jpg}	{0e8d9991898cc8c0}
idealista:112971840	idealista	112971840	https://www.idealista.com/inmueble/112971840/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a1/ed/a4/1496518112.jpg	Piso en Plaza del Conde de Gavia, 7, Casco Histórico - Corredera - Ribera, Córdoba	Piso	piso	f	\N	Casco Histórico - Corredera - Ribera	Plaza del Conde de Gavia, 7	\N	\N	\N	{"La Magdalena","San Pedro","San Andrés-San Pablo","San Francisco-Ribera",Ribera}	zona del anuncio (varios barrios posibles)	178900	\N	83	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+patio,+garaje,+trastero}	{}	193423	ITP 7,0 %	12450	activo	2026-12-03 12:15:11.211586+01	2026-12-03 13:30:01.684+01	\N	2026-12-03 13:30:01.684+01	0	\N	\N	\N	\N	INMOBILIARIA DOMUS	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a1/ed/a4/1496518112.jpg}	{4b446a4a7c723b31}
idealista:112735209	idealista	112735209	https://www.idealista.com/inmueble/112735209/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/02/2e/87/1496564609.jpg	Piso en Calle Hermanos López Diéguez, Casco Histórico - Ollerías - Marrubial, Córdoba	Piso	piso	f	\N	Casco Histórico - Ollerías - Marrubial	Calle Hermanos López Diéguez	\N	\N	\N	{"Santa Marina","San Lorenzo",Ollerías,"Cerro de la Golondrina"}	zona del anuncio (varios barrios posibles)	180000	\N	127	3	\N	\N	1ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+garaje,+trastero}	{}	194600	ITP 7,0 %	19050	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.694+01	\N	2026-12-03 13:30:01.694+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/02/2e/87/1496564609.jpg}	{6baaa36b694d6423}
idealista:112596062	idealista	112596062	https://www.idealista.com/inmueble/112596062/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/f9/e0/a6/1480989970.jpg	Piso en Calle Pelagio, Fuensanta - Arcángel - Santuario, Córdoba	Piso	piso	f	\N	Fuensanta - Arcángel - Santuario	Calle Pelagio	\N	\N	\N	{Arcángel,Santuario,"Polígono de la Fuensanta"}	zona del anuncio (varios barrios posibles)	163000	\N	78	3	\N	\N	1ª planta exterior sin ascensor	1	0	mencionado	reformado	{+reformado,+garaje,+trastero}	{}	176410	ITP 7,0 %	0	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.691+01	\N	2026-12-03 13:30:01.691+01	0	\N	\N	\N	\N	Inmobiliaria Séneca	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/f9/e0/a6/1480989970.jpg}	{0e0e0c5cde8e7e36}
idealista:113212139	idealista	113212139	https://www.idealista.com/inmueble/113212139/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/fa/44/77/1496950770.jpg	Piso en Cercadilla - Medina Azahara, Córdoba	Piso	piso	f	\N	Cercadilla - Medina Azahara	\N	\N	\N	Cercadilla-Medina Azahara	{"Cercadilla-Medina Azahara"}	zona del anuncio	199000	\N	103	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+terraza,+garaje,+trastero}	{}	214930	ITP 7,0 %	15450	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.696+01	\N	2026-12-03 13:30:01.696+01	0	\N	\N	\N	\N	Sócialcasa Inmobiliaria	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/fa/44/77/1496950770.jpg}	{0f1f1b5f5f69e163}
idealista:102342391	idealista	102342391	https://www.idealista.com/inmueble/102342391/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/c7/e6/8b/1152497850.jpg	Casa o chalet independiente en Cerro Muriano, Córdoba	Casa o chalet independiente	casa	f	\N	Cerro Muriano	\N	\N	\N	\N	{}	sin barrio	199000	\N	110	2	\N	\N	\N	\N	\N	mencionado	reformado	{+reformado,+garaje,+piscina}	{}	214930	ITP 7,0 %	0	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.701+01	\N	2026-12-03 13:30:01.701+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/c7/e6/8b/1152497850.jpg}	{f26669f1f17f7b3b}
idealista:112848010	idealista	112848010	https://www.idealista.com/inmueble/112848010/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/35/f2/7f/1484207852.jpg	Piso en Poeta Blanco Criado, 10, La Viñuela, Córdoba	Piso	piso	f	\N	La Viñuela	Poeta Blanco Criado, 10	\N	\N	Viñuela-Rescatado	{Viñuela-Rescatado}	zona del anuncio	200000	\N	75	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero}	{}	216000	ITP 7,0 %	11250	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.699+01	\N	2026-12-03 13:30:01.699+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/35/f2/7f/1484207852.jpg}	{979f9787abeb6991}
fotocasa:189993511	fotocasa	189993511	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-jardin-piscina-amueblado/189993511/d	https://static.fotocasa.es/images/ads/66965299-b1ae-4b93-a9d5-a4bf0a29e564?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.86460171937717	-4.879821390909378	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	153000	\N	75	3	\N	2	\N	\N	\N	incluido	desconocido	{+jardin,+piscina,+trastero,+garaje}	{}	165710	ITP 7,0 %	11250	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/66965299-b1ae-4b93-a9d5-a4bf0a29e564?rule=web_412x257}	\N
fotocasa:189022301	fotocasa	189022301	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-jardin-piscina-amueblado/189022301/d	https://static.fotocasa.es/images/ads/4a0e792a-bd64-48ea-b049-b0f4ca0469c6?rule=web_412x257	House_Chalet en Las Jaras	House_Chalet	casa	f	\N	Las Jaras	\N	37.92380975859737	-4.868813504351195	\N	{}	coordenadas fuera de barrio	199000	\N	160	6	\N	2	\N	\N	\N	incluido	desconocido	{+garaje,+jardin,+piscina,+trastero}	{}	214930	ITP 7,0 %	24000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/4a0e792a-bd64-48ea-b049-b0f4ca0469c6?rule=web_412x257}	\N
fotocasa:182857067	fotocasa	182857067	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking-trastero-patio-no-amueblado/182857067/d	https://static.fotocasa.es/images/ads/576a328d-d2f8-4d2e-a4d4-34254ab92e14?rule=web_412x257	House_Chalet en Campo de la Verdad - Miraflores	House_Chalet	casa	f	\N	Campo de la Verdad - Miraflores	\N	37.866622292208156	-4.771740764059105	Fray Albino	{"Fray Albino"}	coordenadas	140000	\N	196	3	\N	2	\N	\N	\N	incluido	buena	{+patio,+terraza,+garaje,+trastero}	{}	146900	ITP 3,5 %	15680	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/576a328d-d2f8-4d2e-a4d4-34254ab92e14?rule=web_412x257}	\N
fotocasa:185481078	fotocasa	185481078	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza-patio/185481078/d	https://static.fotocasa.es/images/ads/caa25c70-960f-40e1-9781-27c82bc1405c?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.92435168442947	-4.65798752215341	Alcolea	{Alcolea}	coordenadas (pedanía)	174000	\N	180	4	\N	2	\N	\N	\N	incluido	desconocido	{+garaje,+terraza,+patio}	{}	188180	ITP 7,0 %	27000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/caa25c70-960f-40e1-9781-27c82bc1405c?rule=web_412x257}	\N
idealista:112610892	idealista	112610892	https://www.idealista.com/inmueble/112610892/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/97/67/7f/1475852084.jpg	Piso en Avenida de Mirasierra, 2, Miralbaida - Parque Azahara, Córdoba	Piso	piso	f	\N	Miralbaida - Parque Azahara	Avenida de Mirasierra, 2	\N	\N	\N	{Moreras,Miralbaida,"Parque Azahara",Palmeras,Electromecánicas,"Camino de Turruñuelos"}	zona del anuncio (varios barrios posibles)	186000	\N	82	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero}	{}	201020	ITP 7,0 %	12300	activo	2026-12-03 12:15:11.211586+01	2026-12-03 13:30:01.703+01	\N	2026-12-03 13:30:01.703+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/97/67/7f/1475852084.jpg}	{0f1a28ea6b8b8e4d}
idealista:112607562	idealista	112607562	https://www.idealista.com/inmueble/112607562/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/77/41/62/1475843950.jpg	Piso en Avenida de Mirasierra, 2, Miralbaida - Parque Azahara, Córdoba	Piso	piso	f	\N	Miralbaida - Parque Azahara	Avenida de Mirasierra, 2	\N	\N	\N	{Moreras,Miralbaida,"Parque Azahara",Palmeras,Electromecánicas,"Camino de Turruñuelos"}	zona del anuncio (varios barrios posibles)	186000	\N	83	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero}	{}	201020	ITP 7,0 %	12450	activo	2026-12-03 12:15:11.211586+01	2026-12-03 13:30:01.706+01	\N	2026-12-03 13:30:01.706+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/77/41/62/1475843950.jpg}	{0f1a28ea6b8b8e4d}
fotocasa:183704548	fotocasa	183704548	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-jardin-terraza-trastero-ascensor/183704548/d	https://static.fotocasa.es/images/ads/0e5a6be4-3fd6-427a-884f-d002a98af800?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.86141933398371	-4.784823213612635	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	158600	\N	85	3	\N	2	\N	\N	1	incluido	reformado	{+reformado,+terraza,+garaje,+trastero,+jardin}	{}	171702	ITP 7,0 %	0	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:54:50.143+01	\N	2026-12-03 12:36:27.04+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/0e5a6be4-3fd6-427a-884f-d002a98af800?rule=web_412x257}	\N
fotocasa:190140276	fotocasa	190140276	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-trastero-zona-comunitaria-ascensor-amueblado-piscina/190140276/d	https://static.fotocasa.es/images/ads/a5b52bff-c593-4170-9941-87b4f354e315?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.86067991391555	-4.780110079784382	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	115000	\N	110	3	\N	2	\N	\N	1	incluido	desconocido	{+garaje,+piscina,+balcon,+trastero}	{}	121025	ITP 3,5 %	16500	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:54:50.15+01	\N	2026-12-03 12:36:27.126+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/a5b52bff-c593-4170-9941-87b4f354e315?rule=web_412x257}	\N
fotocasa:191493204	fotocasa	191493204	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-terraza/191493204/d	https://static.fotocasa.es/images/ads/aac1214d-8830-4f90-82b0-6d5deb78060d?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.89452472721751	-4.786312261316224	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	174000	\N	117	3	\N	2	\N	\N	\N	mencionado	buena	{+terraza,+garaje}	{}	188180	ITP 7,0 %	9360	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:54:50.145+01	\N	2026-12-03 12:36:27.118+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/aac1214d-8830-4f90-82b0-6d5deb78060d?rule=web_412x257}	\N
fotocasa:191162952	fotocasa	191162952	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-jardin-patio-piscina-amueblado-television/191162952/d	https://static.fotocasa.es/images/ads/8e8ef858-f30d-4bcc-88e2-595b5f6c3db7?rule=web_412x257	House_Chalet en Villarrubia	House_Chalet	casa	f	\N	Villarrubia	\N	37.83815426672784	-4.9385551064029665	Villarubia	{Villarubia}	coordenadas (pedanía)	144900	\N	120	3	\N	2	\N	\N	\N	incluido	buena	{+jardin,+piscina,+patio,+garaje}	{}	151972	ITP 3,5 %	9600	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:54:50.152+01	\N	2026-12-03 12:36:27.13+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/8e8ef858-f30d-4bcc-88e2-595b5f6c3db7?rule=web_412x257}	\N
idealista:112985957	idealista	112985957	https://www.idealista.com/inmueble/112985957/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/ed/e0/19/1488957105.jpg	Piso en Calle Hermanos López Diéguez, Casco Histórico - Ollerías - Marrubial, Córdoba	Piso	piso	f	\N	Casco Histórico - Ollerías - Marrubial	Calle Hermanos López Diéguez	\N	\N	\N	{"Santa Marina","San Lorenzo",Ollerías,"Cerro de la Golondrina"}	zona del anuncio (varios barrios posibles)	180000	\N	127	3	\N	\N	1ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+garaje}	{}	194600	ITP 7,0 %	19050	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.713+01	\N	2026-12-03 13:30:01.713+01	0	\N	\N	\N	\N	HABITACOR Servicios Inmobiliarios	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/ed/e0/19/1488957105.jpg}	{0d07173333c38787}
idealista:112928764	idealista	112928764	https://www.idealista.com/inmueble/112928764/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/75/13/84/1486971673.jpg	Piso en Calle Hermanos López Diéguez, Casco Histórico - Ollerías - Marrubial, Córdoba	Piso	piso	f	\N	Casco Histórico - Ollerías - Marrubial	Calle Hermanos López Diéguez	\N	\N	\N	{"Santa Marina","San Lorenzo",Ollerías,"Cerro de la Golondrina"}	zona del anuncio (varios barrios posibles)	180000	\N	127	3	\N	\N	1ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+garaje,+trastero}	{}	194600	ITP 7,0 %	19050	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.715+01	\N	2026-12-03 13:30:01.715+01	0	\N	\N	\N	\N	MAR Real Estate	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/75/13/84/1486971673.jpg}	{46cccccec613313e}
idealista:112691199	idealista	112691199	https://www.idealista.com/inmueble/112691199/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/28/79/39/1488454989.jpg	Piso en Calle Hermanos López Diéguez, Casco Histórico - Ollerías - Marrubial, Córdoba	Piso	piso	f	\N	Casco Histórico - Ollerías - Marrubial	Calle Hermanos López Diéguez	\N	\N	\N	{"Santa Marina","San Lorenzo",Ollerías,"Cerro de la Golondrina"}	zona del anuncio (varios barrios posibles)	180000	\N	127	3	\N	\N	1ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+garaje}	{}	194600	ITP 7,0 %	19050	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.717+01	\N	2026-12-03 13:30:01.717+01	0	\N	\N	\N	\N	INMOBILIARIA DOMUS	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/28/79/39/1488454989.jpg}	{1363296161216161}
idealista:107357390	idealista	107357390	https://www.idealista.com/inmueble/107357390/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/84/3f/19/1461681527.jpg	Casa o chalet en Alcolea, Córdoba	Casa o chalet	casa	f	\N	Alcolea	\N	\N	\N	Alcolea	{Alcolea}	zona del anuncio	168000	\N	256	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+patio,+garaje}	{}	181760	ITP 7,0 %	38400	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.719+01	\N	2026-12-03 13:30:01.719+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/84/3f/19/1461681527.jpg}	{989a9a9b397a6849}
idealista:112747977	idealista	112747977	https://www.idealista.com/inmueble/112747977/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/49/f5/38/1494130288.jpg	Piso en Calle Pintor el Greco s/n, Vistalegre - Parque Cruz - Universidades, Córdoba	Piso	piso	f	\N	Vistalegre - Parque Cruz - Universidades	Calle Pintor el Greco s/n	\N	\N	\N	{"Vista Alegre","Parque Cruz Conde"}	zona del anuncio (varios barrios posibles)	168000	\N	100	2	\N	\N	6ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje}	{}	181760	ITP 7,0 %	15000	activo	2026-12-03 12:15:11.211586+01	2026-12-03 13:30:01.71+01	\N	2026-12-03 13:30:01.71+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/49/f5/38/1494130288.jpg}	{0c4c44556d6d8d8b}
fotocasa:191505496	fotocasa	191505496	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-trastero-ascensor/191505496/d	https://static.fotocasa.es/images/ads/01bd02e2-e49d-4270-8834-b8cba91e934f?rule=web_412x257	Flat en Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	f	\N	Poniente-Norte - Miralbaida - Parque Azahara	\N	37.8871005753169	-4.813634093283368	Huerta de Santa Isabel Oeste	{"Huerta de Santa Isabel Oeste"}	coordenadas	138500	\N	130	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+trastero}	{}	145348	ITP 3,5 %	10400	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:54:50.154+01	\N	2026-12-03 12:36:27.114+01	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/01bd02e2-e49d-4270-8834-b8cba91e934f?rule=web_412x257}	\N
fotocasa:191131207	fotocasa	191131207	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-ascensor-amueblado/191131207/d	https://static.fotocasa.es/images/ads/317101da-8996-44ce-a436-f639aa2c5696?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.86083751391875	-4.7718118971446275	Fray Albino	{"Fray Albino"}	coordenadas	139000	\N	85	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje}	{}	145865	ITP 3,5 %	6800	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/317101da-8996-44ce-a436-f639aa2c5696?rule=web_412x257}	\N
fotocasa:191061068	fotocasa	191061068	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-jardin/191061068/d	https://static.fotocasa.es/images/ads/b42a6ac4-0d2f-4749-9103-cebd1905763a?rule=web_412x257	Flat en Fuensanta- Arcángel	Flat	piso	f	\N	Fuensanta- Arcángel	\N	37.87792991512458	-4.767483927773909	Arcángel	{Arcángel}	coordenadas	154500	\N	97	3	\N	2	\N	\N	\N	mencionado	buena	{+terraza,+garaje,+jardin}	{}	167315	ITP 7,0 %	7760	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/b42a6ac4-0d2f-4749-9103-cebd1905763a?rule=web_412x257}	\N
fotocasa:191282779	fotocasa	191282779	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza-trastero/191282779/d	https://static.fotocasa.es/images/ads/2d0c3824-e4bc-4f27-a276-8a3f39794e53?rule=web_412x257	Flat en El Brillante -El Naranjo - El Tablero	Flat	piso	f	\N	El Brillante -El Naranjo - El Tablero	\N	37.910146372154465	-4.777578446893621	El Naranjo	{"El Naranjo"}	coordenadas	212000	\N	115	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje,+trastero}	{}	228840	ITP 7,0 %	9200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/2d0c3824-e4bc-4f27-a276-8a3f39794e53?rule=web_412x257}	\N
fotocasa:163762516	fotocasa	163762516	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-jardin-terraza-trastero-patio-piscina/163762516/d	https://static.fotocasa.es/images/ads/97b7d7a3-427f-4bee-aa02-93a9faa81199?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.83430427825691	-4.84857833938267	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	190000	\N	245	4	\N	3	\N	\N	\N	incluido	reformado	{+terraza,+piscina,+trastero,+balcon,+patio,+jardin,+garaje}	{}	205300	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/97b7d7a3-427f-4bee-aa02-93a9faa81199?rule=web_412x257}	\N
idealista:113000493	idealista	113000493	https://www.idealista.com/inmueble/113000493/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/2b/97/51/1489456386.jpg	Piso en Huerta de la Reina, Córdoba	Piso	piso	f	\N	Huerta de la Reina	\N	\N	\N	Huerta de la Reina	{"Huerta de la Reina"}	zona del anuncio	200000	\N	115	3	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+terraza,+garaje}	{}	216000	ITP 7,0 %	17250	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.726+01	\N	2026-12-03 13:30:01.726+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/2b/97/51/1489456386.jpg}	{cecec6e6a6e36363}
idealista:112629128	idealista	112629128	https://www.idealista.com/inmueble/112629128/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/61/32/f9/1495843366.jpg	Piso en Santa Rosa - San José, Córdoba	Piso	piso	f	\N	Santa Rosa - San José	\N	\N	\N	\N	{"Santa Rosa","Huerta de San Rafael"}	zona del anuncio (varios barrios posibles)	189500	\N	80	3	\N	\N	3ª planta exterior sin ascensor	1	0	mencionado	desconocido	{+terraza,+balcon,+garaje}	{}	204765	ITP 7,0 %	12000	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.729+01	\N	2026-12-03 13:30:01.729+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/61/32/f9/1495843366.jpg}	{3de4a4e5d7f4fe1d}
idealista:112858511	idealista	112858511	https://www.idealista.com/inmueble/112858511/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/1d/c3/d8/1485683243.jpg	Piso en Sector sur - Santa Cruz, Córdoba	Piso	piso	f	\N	Sector sur - Santa Cruz	\N	\N	\N	\N	{"Sector Sur","Polígono Guadalquivir","Fray Albino"}	zona del anuncio (varios barrios posibles)	138900	\N	103	2	\N	\N	3ª planta exterior con ascensor	1	1	mencionado	desconocido	{+terraza,+balcon,+garaje}	{}	145762	ITP 3,5 %	15450	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.731+01	\N	2026-12-03 13:30:01.731+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/1d/c3/d8/1485683243.jpg}	{4041555a1a18cc8e}
idealista:111458634	idealista	111458634	https://www.idealista.com/inmueble/111458634/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/fd/e5/df/1495905962.jpg	Piso en El Cairo, Córdoba	Piso	piso	f	\N	El Cairo	\N	\N	\N	\N	{}	sin barrio	205000	\N	96	3	\N	\N	2ª planta exterior con ascensor	1	1	mencionado	desconocido	{+terraza,+garaje,+trastero}	{}	221350	ITP 7,0 %	14400	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.733+01	\N	2026-12-03 13:30:01.733+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/fd/e5/df/1495905962.jpg}	{3919191d1c327e76}
idealista:113209623	idealista	113209623	https://www.idealista.com/inmueble/113209623/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/f2/3e/2c/1496850854.jpg	Piso en Pasaje Maruja Cazalla, Tablero, Córdoba	Piso	piso	f	\N	Tablero	Pasaje Maruja Cazalla	\N	\N	El Tablero	{"El Tablero"}	zona del anuncio	190000	\N	90	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero}	{}	205300	ITP 7,0 %	13500	activo	2026-12-03 12:51:03.223619+01	2026-12-03 13:30:01.724+01	\N	2026-12-03 13:30:01.724+01	0	\N	\N	\N	\N	\N	{https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/f2/3e/2c/1496850854.jpg}	{e0e0e8e8f8ececec}
fotocasa:191559737	fotocasa	191559737	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20792789/191559737	https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257	Flat en El Higuerón	Flat	piso	t	\N	El Higuerón	\N	37.87956	-4.81995	Parque Azahara	{"Parque Azahara"}	coordenadas	197000	\N	90	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	221064	IVA 10 % + AJD	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257}	\N
fotocasa:190991811	fotocasa	190991811	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/190991811/d	https://static.fotocasa.es/images/ads/534075fb-ba81-44da-addf-5d4f23422c92?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.73432954622751	-4.631588357765477	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/534075fb-ba81-44da-addf-5d4f23422c92?rule=web_412x257}	\N
fotocasa:189714357	fotocasa	189714357	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-piscina/189714357/d	https://static.fotocasa.es/images/ads/4acbd1af-c3a2-4d76-90dd-0e69efb86f8e?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.891934960738844	-4.7212393819077905	Alcolea	{Alcolea}	coordenadas fuera de barrio	205000	\N	180	3	\N	3	\N	\N	\N	incluido	buena	{+garaje,+piscina}	{}	221350	ITP 7,0 %	14400	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/4acbd1af-c3a2-4d76-90dd-0e69efb86f8e?rule=web_412x257}	\N
fotocasa:189662059	fotocasa	189662059	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-terraza-trastero-ascensor/189662059/d	https://static.fotocasa.es/images/ads/9fb569c5-cd5c-4fd2-b2bf-b9272b7e8896?rule=web_412x257	Flat en Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	f	\N	Poniente-Norte - Miralbaida - Parque Azahara	\N	37.88572585215531	-4.816876546208672	Parque Azahara	{"Parque Azahara"}	coordenadas fuera de barrio	138500	\N	130	3	\N	2	\N	\N	1	incluido	reformar	{+terraza,+garaje,+trastero,+jardin}	{}	145348	ITP 3,5 %	84500	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/9fb569c5-cd5c-4fd2-b2bf-b9272b7e8896?rule=web_412x257}	\N
fotocasa:191233973	fotocasa	191233973	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-amueblado/191233973/d	https://static.fotocasa.es/images/ads/56ee81c3-303d-41b4-a2e2-077ef3aedce9?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88654047577082	-4.773111071561956	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	incluido	buena	{+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/56ee81c3-303d-41b4-a2e2-077ef3aedce9?rule=web_412x257}	\N
fotocasa:185327914	fotocasa	185327914	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/alcolea/185327914/d	https://static.fotocasa.es/images/ads/cae24129-2e0a-4008-89c7-1a9ccea98a0b?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.927653964009096	-4.658447550017914	Alcolea	{Alcolea}	coordenadas (pedanía)	109000	\N	177	3	\N	2	\N	\N	\N	mencionado	buena	{+patio,+terraza,+garaje,+trastero}	{}	114815	ITP 3,5 %	14160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/cae24129-2e0a-4008-89c7-1a9ccea98a0b?rule=web_412x257}	\N
fotocasa:190238007	fotocasa	190238007	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-terraza-no-amueblado/190238007/d	https://static.fotocasa.es/images/ads/ce3dce88-81ac-4e7e-bdeb-0cdb4f94f9a3?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.89377978622052	-4.7852581053913115	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	195000	\N	110	4	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+patio,+terraza,+garaje,+trastero}	{}	210650	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/ce3dce88-81ac-4e7e-bdeb-0cdb4f94f9a3?rule=web_412x257}	\N
fotocasa:191067861	fotocasa	191067861	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking-terraza/191067861/d	https://static.fotocasa.es/images/ads/9f41cf36-ce5b-41ab-8a60-0279573a48fb?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.89584991831001	-4.786484092563011	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	199800	\N	120	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	215786	ITP 7,0 %	9600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/9f41cf36-ce5b-41ab-8a60-0279573a48fb?rule=web_412x257}	\N
fotocasa:190059835	fotocasa	190059835	https://www.fotocasa.es/es/comprar/vivienda/cordoba/terraza-trastero/190059835/d	https://static.fotocasa.es/images/ads/ce172b26-97bb-4f17-a3f1-e58dcec0c0d8?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.893217206556066	-4.785797730270065	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	190000	\N	107	4	\N	2	\N	\N	\N	mencionado	buena	{+terraza,+garaje,+trastero,+balcon}	{}	205300	ITP 7,0 %	8560	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/ce172b26-97bb-4f17-a3f1-e58dcec0c0d8?rule=web_412x257}	\N
fotocasa:191233939	fotocasa	191233939	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191233939/d	https://static.fotocasa.es/images/ads/af6954eb-bd84-4300-beea-a1579cd5a35e?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.886590991031	-4.7732949911255	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/af6954eb-bd84-4300-beea-a1579cd5a35e?rule=web_412x257}	\N
fotocasa:191063598	fotocasa	191063598	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/el-higueron/191063598/d	https://static.fotocasa.es/images/ads/d17634b6-c23b-474a-b541-68126b92414f?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.8680194	-4.8518479	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	192000	\N	135	3	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+terraza,+garaje}	{}	207440	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/d17634b6-c23b-474a-b541-68126b92414f?rule=web_412x257}	\N
fotocasa:189693536	fotocasa	189693536	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-terraza-ascensor/189693536/d	https://static.fotocasa.es/images/ads/f15b0e33-68ab-4818-9163-5ea1d611dc64?rule=web_412x257	Flat en Fátima - Levante	Flat	piso	f	\N	Fátima - Levante	\N	37.89501183450675	-4.753126128672359	Levante	{Levante}	coordenadas	205000	\N	96	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+trastero}	{}	221350	ITP 7,0 %	7680	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/f15b0e33-68ab-4818-9163-5ea1d611dc64?rule=web_412x257}	\N
fotocasa:189114774	fotocasa	189114774	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza-trastero-ascensor-amueblado/189114774/d	https://static.fotocasa.es/images/ads/c26cdc1a-0766-44fe-a157-1a6e0a847a58?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.89342960885103	-4.784923309668981	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	205000	\N	85	2	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+trastero}	{}	221350	ITP 7,0 %	6800	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/c26cdc1a-0766-44fe-a157-1a6e0a847a58?rule=web_412x257}	\N
fotocasa:188801262	fotocasa	188801262	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-trastero/188801262/d	https://static.fotocasa.es/images/ads/07b95d40-6cb7-4c01-87b5-e5ebaf7aa77a?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88457486973524	-4.771735858618474	San Pedro	{"San Pedro"}	coordenadas	204500	\N	105	3	\N	2	\N	\N	\N	mencionado	buena	{+garaje,+trastero,+balcon}	{}	220815	ITP 7,0 %	8400	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/07b95d40-6cb7-4c01-87b5-e5ebaf7aa77a?rule=web_412x257}	\N
fotocasa:190425885	fotocasa	190425885	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-terraza/190425885/d	https://static.fotocasa.es/images/ads/249c3cd7-6144-4cf9-844a-045bccb9bf66?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.89527087800837	-4.784585454873431	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	199000	\N	120	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	214930	ITP 7,0 %	9600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/249c3cd7-6144-4cf9-844a-045bccb9bf66?rule=web_412x257}	\N
fotocasa:191233935	fotocasa	191233935	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191233935/d	https://static.fotocasa.es/images/ads/1ad75918-7ab4-4b9e-b830-7ad588b18fc2?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88658359564726	-4.773346596085685	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/1ad75918-7ab4-4b9e-b830-7ad588b18fc2?rule=web_412x257}	\N
fotocasa:191404238	fotocasa	191404238	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-patio-no-amueblado/191404238/d	https://static.fotocasa.es/images/ads/a3b21734-76bf-4f9a-adde-12133c2785ba?rule=web_412x257	SemidetachedHouse en Villarrubia	SemidetachedHouse	casa	f	\N	Villarrubia	\N	37.8393061	-4.9352781	Villarubia	{Villarubia}	coordenadas (pedanía)	149500	\N	205	4	\N	2	\N	\N	\N	incluido	buena	{+patio,+terraza,+balcon,+garaje}	{}	156733	ITP 3,5 %	16400	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/a3b21734-76bf-4f9a-adde-12133c2785ba?rule=web_412x257}	\N
fotocasa:190926258	fotocasa	190926258	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-trastero-patio/190926258/d	https://static.fotocasa.es/images/ads/b1ccd0d3-8ef0-4b3b-ad41-61a17ed27dfd?rule=web_412x257	House_Chalet en Campo de la Verdad - Miraflores	House_Chalet	casa	f	\N	Campo de la Verdad - Miraflores	\N	37.86609818214787	-4.772590876999015	Fray Albino	{"Fray Albino"}	coordenadas	140000	\N	196	3	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+patio,+garaje,+trastero}	{}	146900	ITP 3,5 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/b1ccd0d3-8ef0-4b3b-ad41-61a17ed27dfd?rule=web_412x257}	\N
fotocasa:191424300	fotocasa	191424300	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza-trastero/191424300/d	https://static.fotocasa.es/images/ads/6be33cb5-7a97-464f-8b56-bc585a718522?rule=web_412x257	Flat en El Brillante -El Naranjo - El Tablero	Flat	piso	f	\N	El Brillante -El Naranjo - El Tablero	\N	37.909019388360214	-4.776638070446757	El Naranjo	{"El Naranjo"}	coordenadas	212000	\N	115	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje,+trastero}	{}	228840	ITP 7,0 %	9200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/6be33cb5-7a97-464f-8b56-bc585a718522?rule=web_412x257}	\N
fotocasa:190403710	fotocasa	190403710	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-jardin-terraza-trastero-patio-piscina-amueblado-internet/190403710/d	https://static.fotocasa.es/images/ads/aa77430a-cbe2-4c0d-afd1-3b3cb4b8679e?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.85493570353967	-4.901521460732087	Villarubia	{Villarubia}	coordenadas (pedanía)	180000	\N	166	5	\N	2	\N	\N	\N	incluido	buena	{+patio,+garaje,+jardin,+piscina,+trastero,+terraza}	{}	194600	ITP 7,0 %	13280	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/aa77430a-cbe2-4c0d-afd1-3b3cb4b8679e?rule=web_412x257}	\N
fotocasa:191559868	fotocasa	191559868	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20792789/191559868	https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257	Flat en El Higuerón	Flat	piso	t	\N	El Higuerón	\N	37.87956	-4.81995	Parque Azahara	{"Parque Azahara"}	coordenadas	202000	\N	90	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	226624	IVA 10 % + AJD	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257}	\N
fotocasa:191375896	fotocasa	191375896	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-no-amueblado/191375896/d	https://static.fotocasa.es/images/ads/fd40091e-b99b-4494-af51-5982cd8c9c6f?rule=web_412x257	Flat en El Brillante -El Naranjo - El Tablero	Flat	piso	f	\N	El Brillante -El Naranjo - El Tablero	\N	37.91071863780972	-4.778221582898852	El Naranjo	{"El Naranjo"}	coordenadas	212000	\N	115	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	228840	ITP 7,0 %	9200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/fd40091e-b99b-4494-af51-5982cd8c9c6f?rule=web_412x257}	\N
fotocasa:190912322	fotocasa	190912322	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza-trastero-patio-amueblado-television-internet/190912322/d	https://static.fotocasa.es/images/anuncio/2026/09/23/190912284/5014668681.jpg?rule=web_412x257	Flat en Santa Cruz	Flat	piso	f	\N	Santa Cruz	\N	37.7344419	-4.6326792	\N	{}	coordenadas fuera de barrio	150000	\N	190	4	\N	2	\N	\N	\N	incluido	buena	{+patio,+garaje,+terraza,+balcon,+trastero}	{}	157250	ITP 3,5 %	15200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/anuncio/2026/09/23/190912284/5014668681.jpg?rule=web_412x257}	\N
fotocasa:190375540	fotocasa	190375540	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-trastero-patio-piscina/190375540/d	https://static.fotocasa.es/images/ads/aa7a2e90-7185-4a95-b960-528512c2e45c?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.8463867	-4.8811157	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	135000	\N	130	3	\N	2	\N	\N	\N	incluido	desconocido	{+patio,+piscina,+jardin,+garaje,+trastero}	{}	141725	ITP 3,5 %	19500	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/aa7a2e90-7185-4a95-b960-528512c2e45c?rule=web_412x257}	\N
fotocasa:191289995	fotocasa	191289995	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/191289995/d	https://static.fotocasa.es/images/ads/2b4f7a14-2333-4547-8a17-9a33da667119?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.89436837452912	-4.785864543406333	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	199000	\N	117	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	214930	ITP 7,0 %	9360	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/2b4f7a14-2333-4547-8a17-9a33da667119?rule=web_412x257}	\N
fotocasa:164723938	fotocasa	164723938	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-trastero-ascensor-patio-amueblado/164723938/d	https://static.fotocasa.es/images/ads/b5f63295-d8c3-49d7-a5e2-9ee9c177157f?rule=web_412x257	Flat en Alcolea	Flat	piso	f	\N	Alcolea	\N	37.93205	-4.67302	Alcolea	{Alcolea}	coordenadas (pedanía)	155000	\N	110	3	\N	2	\N	\N	1	incluido	desconocido	{+garaje,+trastero,+balcon,+patio}	{}	167850	ITP 7,0 %	16500	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/b5f63295-d8c3-49d7-a5e2-9ee9c177157f?rule=web_412x257}	\N
fotocasa:182482068	fotocasa	182482068	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-trastero-piscina/182482068/d	https://static.fotocasa.es/images/ads/54e6d0c7-b502-4725-afe7-4cf4f4edafb3?rule=web_412x257	CountryHouse en Villarrubia	CountryHouse	casa	f	\N	Villarrubia	\N	37.8489106179156	-4.918165371603074	Villarubia	{Villarubia}	coordenadas (pedanía)	210000	\N	120	4	\N	2	\N	\N	\N	incluido	buena	{+garaje,+jardin,+piscina,+trastero}	{}	226700	ITP 7,0 %	9600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/54e6d0c7-b502-4725-afe7-4cf4f4edafb3?rule=web_412x257}	\N
fotocasa:191546068	fotocasa	191546068	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191546068/d	https://static.fotocasa.es/images/ads/9d430253-0000-4bcb-8efb-c5162bd3d5f5?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88652327768098	-4.773148589386855	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/9d430253-0000-4bcb-8efb-c5162bd3d5f5?rule=web_412x257}	\N
fotocasa:191237211	fotocasa	191237211	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191237211/d	https://static.fotocasa.es/images/ads/cf1b11f3-cde2-4b0c-8aea-8cb9394cd02d?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.886416883538345	-4.7734593214784065	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/cf1b11f3-cde2-4b0c-8aea-8cb9394cd02d?rule=web_412x257}	\N
fotocasa:191531680	fotocasa	191531680	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191531680/d	https://static.fotocasa.es/images/ads/f6b9d9cd-ba1f-4cb1-bc70-2e79e6f4bb62?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88668485659707	-4.7734321526525445	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/f6b9d9cd-ba1f-4cb1-bc70-2e79e6f4bb62?rule=web_412x257}	\N
fotocasa:191514713	fotocasa	191514713	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191514713/d	https://static.fotocasa.es/images/ads/adf67142-8466-4e3d-93c3-c6e63aaec236?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88639131309636	-4.7732229964724215	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/adf67142-8466-4e3d-93c3-c6e63aaec236?rule=web_412x257}	\N
fotocasa:191233850	fotocasa	191233850	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191233850/d	https://static.fotocasa.es/images/ads/23ca6a37-60a8-4fb8-8dac-0d6cbdbecd21?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88648820977175	-4.773492593390232	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/23ca6a37-60a8-4fb8-8dac-0d6cbdbecd21?rule=web_412x257}	\N
fotocasa:191470853	fotocasa	191470853	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza-trastero/191470853/d	https://static.fotocasa.es/images/ads/1ab96cee-4cd4-46b3-b039-16220f25a639?rule=web_412x257	Flat en El Brillante -El Naranjo - El Tablero	Flat	piso	f	\N	El Brillante -El Naranjo - El Tablero	\N	37.90921858912899	-4.778153249761932	El Naranjo	{"El Naranjo"}	coordenadas	212000	\N	115	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje,+trastero}	{}	228840	ITP 7,0 %	9200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/1ab96cee-4cd4-46b3-b039-16220f25a639?rule=web_412x257}	\N
fotocasa:191375947	fotocasa	191375947	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza-trastero/191375947/d	https://static.fotocasa.es/images/ads/1252d286-a441-449b-b521-942111dbbcb2?rule=web_412x257	Flat en El Brillante -El Naranjo - El Tablero	Flat	piso	f	\N	El Brillante -El Naranjo - El Tablero	\N	37.909512116483846	-4.77844351353509	El Naranjo	{"El Naranjo"}	coordenadas	212000	\N	115	3	\N	2	\N	\N	\N	incluido	buena	{+terraza,+garaje,+trastero}	{}	228840	ITP 7,0 %	9200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/1252d286-a441-449b-b521-942111dbbcb2?rule=web_412x257}	\N
fotocasa:189755812	fotocasa	189755812	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking-jardin-terraza-zona-comunitaria-patio-piscina-amueblado/189755812/d	https://static.fotocasa.es/images/ads/f0812f6a-f025-47b0-aef0-64f35863563b?rule=web_412x257	CountryHouse en Alcolea	CountryHouse	casa	f	\N	Alcolea	\N	37.89606480592195	-4.713907594617535	Alcolea	{Alcolea}	coordenadas fuera de barrio	165000	\N	155	3	\N	2	\N	\N	\N	incluido	reformado	{+reformado,+garaje,+jardin,+piscina,+trastero,+terraza,+balcon,+patio}	{}	178550	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/f0812f6a-f025-47b0-aef0-64f35863563b?rule=web_412x257}	\N
fotocasa:191453131	fotocasa	191453131	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191453131/d	https://static.fotocasa.es/images/ads/7c306481-914c-4c0c-9d94-b06fafdd2d70?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.8608821	-4.7844774	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	155000	\N	85	3	\N	2	\N	\N	\N	mencionado	buena	{+garaje,+trastero,+balcon}	{}	167850	ITP 7,0 %	6800	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/7c306481-914c-4c0c-9d94-b06fafdd2d70?rule=web_412x257}	\N
fotocasa:191254257	fotocasa	191254257	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-trastero-piscina/191254257/d	https://static.fotocasa.es/images/ads/3bf12ebd-f770-4cab-9c90-63919cafb57b?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.84363524053435	-4.861901596937263	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	183600	\N	140	3	\N	2	\N	\N	\N	incluido	buena	{+garaje,+piscina,+trastero}	{}	198452	ITP 7,0 %	11200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/3bf12ebd-f770-4cab-9c90-63919cafb57b?rule=web_412x257}	\N
fotocasa:190902967	fotocasa	190902967	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-trastero-patio/190902967/d	https://static.fotocasa.es/images/ads/9a50fe78-6dd2-43d3-ad73-d59336c4a7a5?rule=web_412x257	House_Chalet en Villarrubia	House_Chalet	casa	f	\N	Villarrubia	\N	37.83808906557991	-4.938522028634088	Villarubia	{Villarubia}	coordenadas (pedanía)	160000	\N	165	5	\N	2	\N	\N	\N	incluido	buena	{+patio,+jardin,+garaje,+trastero}	{}	173200	ITP 7,0 %	13200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/9a50fe78-6dd2-43d3-ad73-d59336c4a7a5?rule=web_412x257}	\N
fotocasa:191549027	fotocasa	191549027	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/191549027/d	https://static.fotocasa.es/images/ads/014f81c4-244f-433c-819c-9e20462bd1ee?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.73442750323728	-4.632469815835023	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/014f81c4-244f-433c-819c-9e20462bd1ee?rule=web_412x257}	\N
fotocasa:191546731	fotocasa	191546731	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/191546731/d	https://static.fotocasa.es/images/ads/2e8ce284-32ee-4bbc-bd88-66fe3e5a3f72?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.735053072775166	-4.633017252505818	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/2e8ce284-32ee-4bbc-bd88-66fe3e5a3f72?rule=web_412x257}	\N
fotocasa:191544007	fotocasa	191544007	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/191544007/d	https://static.fotocasa.es/images/ads/148cc9af-a50f-49a4-8d52-d23030f87635?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.7355356984365	-4.636214140442012	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/148cc9af-a50f-49a4-8d52-d23030f87635?rule=web_412x257}	\N
fotocasa:191543460	fotocasa	191543460	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza/191543460/d	https://static.fotocasa.es/images/ads/44249973-f660-4d69-aa5a-0ebb5dfca314?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.73379505490641	-4.634386729155344	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/44249973-f660-4d69-aa5a-0ebb5dfca314?rule=web_412x257}	\N
fotocasa:188622012	fotocasa	188622012	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-no-amueblado/188622012/d	https://static.fotocasa.es/images/ads/832da549-41d9-4cf9-b3a3-71b7ad160e53?rule=web_412x257	House_Chalet en Casco Histórico  - Ribera - San Basilio	House_Chalet	casa	f	\N	Casco Histórico  - Ribera - San Basilio	\N	37.879494378851	-4.76723581785058	Arcángel	{Arcángel}	coordenadas	210000	\N	111	4	\N	2	\N	\N	\N	mencionado	buena	{+patio,+terraza,+garaje,+trastero}	{}	226700	ITP 7,0 %	8880	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/832da549-41d9-4cf9-b3a3-71b7ad160e53?rule=web_412x257}	\N
fotocasa:191302043	fotocasa	191302043	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191302043/d	https://static.fotocasa.es/images/ads/a204fc2d-4e94-4639-bbdc-f21e3c250fcd?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88649499342079	-4.773472705202523	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/a204fc2d-4e94-4639-bbdc-f21e3c250fcd?rule=web_412x257}	\N
fotocasa:191441037	fotocasa	191441037	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-trastero/191441037/d	https://static.fotocasa.es/images/ads/7cc881ea-f64e-4da9-b78c-0d5e79d44e9c?rule=web_412x257	House_Chalet en Campo de la Verdad - Miraflores	House_Chalet	casa	f	\N	Campo de la Verdad - Miraflores	\N	37.86362137828146	-4.773567791563986	Sector Sur	{"Sector Sur"}	coordenadas	160000	\N	196	4	\N	3	\N	\N	\N	incluido	reformado	{+reformado,+terraza,+garaje,+balcon,+trastero}	{}	173200	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/7cc881ea-f64e-4da9-b78c-0d5e79d44e9c?rule=web_412x257}	\N
fotocasa:188495915	fotocasa	188495915	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/el-higueron/188495915/d	https://static.fotocasa.es/images/ads/82696626-29fd-4f0b-bf40-f124a51e5282?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.84635841364167	-4.883306931092061	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	183600	\N	320	6	\N	3	\N	\N	\N	mencionado	buena	{+terraza,+balcon,+garaje,+piscina,+trastero}	{}	198452	ITP 7,0 %	25600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/82696626-29fd-4f0b-bf40-f124a51e5282?rule=web_412x257}	\N
fotocasa:190956289	fotocasa	190956289	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-piscina/190956289/d	https://static.fotocasa.es/images/ads/891916b6-1887-443b-910e-7a4e344fe5ae?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.862741421863994	-4.7819303819522005	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	75000	\N	83	3	\N	2	\N	\N	\N	incluido	reformar	{vpo,+reformar,+terraza,+piscina,+garaje}	{vpo}	79625	ITP 3,5 %	53950	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/891916b6-1887-443b-910e-7a4e344fe5ae?rule=web_412x257}	\N
fotocasa:190342300	fotocasa	190342300	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-terraza-trastero-ascensor-amueblado/190342300/d	https://static.fotocasa.es/images/ads/874d58da-5b60-4ba4-a8e5-64747c22e2ea?rule=web_412x257	Flat en Viñuela - Rescatado	Flat	piso	f	\N	Viñuela - Rescatado	\N	37.89036458542547	-4.762597823828368	Viñuela-Rescatado	{Viñuela-Rescatado}	coordenadas	208000	\N	92	3	\N	2	\N	\N	1	mencionado	desconocido	{+terraza,+garaje,+trastero}	{}	224560	ITP 7,0 %	13800	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/874d58da-5b60-4ba4-a8e5-64747c22e2ea?rule=web_412x257}	\N
fotocasa:189616959	fotocasa	189616959	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-ascensor-patio-amueblado/189616959/d	https://static.fotocasa.es/images/ads/6f1592ba-c222-40b5-8a78-18e5c34c15be?rule=web_412x257	Flat en Santa Rosa - Valdeolleros	Flat	piso	f	\N	Santa Rosa - Valdeolleros	\N	37.896048129436004	-4.774017173581045	Valdeolleros	{Valdeolleros}	coordenadas	179000	\N	108	3	\N	2	\N	\N	1	mencionado	buena	{+patio,+garaje}	{}	193530	ITP 7,0 %	8640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/6f1592ba-c222-40b5-8a78-18e5c34c15be?rule=web_412x257}	\N
fotocasa:191461823	fotocasa	191461823	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/patio-amueblado/191461823/d	https://static.fotocasa.es/images/ads/312ddd33-7720-49f1-a112-314821c3fb62?rule=web_412x257	Flat en Viñuela - Rescatado	Flat	piso	f	\N	Viñuela - Rescatado	\N	37.88987867523074	-4.756126939846521	Cañero	{Cañero}	coordenadas	215300	\N	109	3	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+garaje,+piscina,+trastero,+patio}	{}	232371	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/312ddd33-7720-49f1-a112-314821c3fb62?rule=web_412x257}	\N
fotocasa:191559846	fotocasa	191559846	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20792789/191559846	https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257	Flat en El Higuerón	Flat	piso	t	\N	El Higuerón	\N	37.87956	-4.81995	Parque Azahara	{"Parque Azahara"}	coordenadas	200000	\N	90	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	224400	IVA 10 % + AJD	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257}	\N
fotocasa:191559772	fotocasa	191559772	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20792789/191559772	https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257	Flat en El Higuerón	Flat	piso	t	\N	El Higuerón	\N	37.87956	-4.81995	Parque Azahara	{"Parque Azahara"}	coordenadas	199000	\N	90	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	223288	IVA 10 % + AJD	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/486abd54-d91e-4b1b-9e9d-6deef1801950?rule=web_412x257}	\N
fotocasa:191237444	fotocasa	191237444	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-amueblado/191237444/d	https://static.fotocasa.es/images/ads/aabcf532-2ac1-4111-9ff4-5a6c2dbb2214?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.8867365601896	-4.773201208516564	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	incluido	buena	{+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/aabcf532-2ac1-4111-9ff4-5a6c2dbb2214?rule=web_412x257}	\N
fotocasa:191233526	fotocasa	191233526	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191233526/d	https://static.fotocasa.es/images/ads/0a38acf5-1043-4b28-b3f2-6277f8b1b343?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88656100059046	-4.773344909548426	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/0a38acf5-1043-4b28-b3f2-6277f8b1b343?rule=web_412x257}	\N
fotocasa:191544163	fotocasa	191544163	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-ascensor-no-amueblado/191544163/d	https://static.fotocasa.es/images/ads/d60cd950-70d9-4c83-83f9-ac8fbf1741d9?rule=web_412x257	Flat en Ciudad Jardín - Zoco	Flat	piso	f	\N	Ciudad Jardín - Zoco	\N	37.88386732961877	-4.789891633094166	Ciudad Jardín	{"Ciudad Jardín"}	coordenadas	199000	\N	103	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+trastero}	{}	214930	ITP 7,0 %	8240	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/d60cd950-70d9-4c83-83f9-ac8fbf1741d9?rule=web_412x257}	\N
fotocasa:190372374	fotocasa	190372374	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-terraza-ascensor-amueblado/190372374/d	https://static.fotocasa.es/images/ads/8f58f598-d236-4bd7-983c-01350b179f5f?rule=web_412x257	Flat en Fátima - Levante	Flat	piso	f	\N	Fátima - Levante	\N	37.90070286602488	-4.757869784017343	Fátima	{Fátima}	coordenadas	214000	\N	93	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+balcon}	{}	230980	ITP 7,0 %	7440	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/8f58f598-d236-4bd7-983c-01350b179f5f?rule=web_412x257}	\N
fotocasa:189029392	fotocasa	189029392	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-trastero-patio/189029392/d	https://static.fotocasa.es/images/ads/6c9453ea-c289-444d-9715-c545d235efbb?rule=web_412x257	House_Chalet en Villarrubia	House_Chalet	casa	f	\N	Villarrubia	\N	37.840001485041604	-4.936153985406795	Villarubia	{Villarubia}	coordenadas (pedanía)	160000	\N	165	5	\N	2	\N	\N	\N	incluido	buena	{+patio,+jardin,+trastero,+garaje}	{}	173200	ITP 7,0 %	13200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/6c9453ea-c289-444d-9715-c545d235efbb?rule=web_412x257}	\N
fotocasa:189474877	fotocasa	189474877	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-jardin-terraza-trastero-patio-piscina-amueblado/189474877/d	https://static.fotocasa.es/images/ads/fea90cc9-748f-408b-99bd-0c2d4b08cefa?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.881461004130784	-4.707049503674665	Alcolea	{Alcolea}	coordenadas fuera de barrio	204000	\N	115	3	\N	3	\N	\N	\N	incluido	buena	{+terraza,+jardin,+piscina,+trastero,+balcon,+patio,+garaje}	{}	220280	ITP 7,0 %	9200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/fea90cc9-748f-408b-99bd-0c2d4b08cefa?rule=web_412x257}	\N
fotocasa:191233646	fotocasa	191233646	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191233646/d	https://static.fotocasa.es/images/ads/fec2a43e-ba62-4548-80da-19c04ce00258?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.884885912055935	-4.774693629478544	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/fec2a43e-ba62-4548-80da-19c04ce00258?rule=web_412x257}	\N
fotocasa:189517740	fotocasa	189517740	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-terraza-trastero-ascensor-amueblado/189517740/d	https://static.fotocasa.es/images/ads/af86e0a1-cdd8-40db-a525-a21285fba2fd?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88914994609833	-4.764635643228154	Cerro de la Golondrina	{"Cerro de la Golondrina"}	coordenadas	211500	\N	100	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+trastero,+balcon,+garaje}	{}	228305	ITP 7,0 %	8000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/af86e0a1-cdd8-40db-a525-a21285fba2fd?rule=web_412x257}	\N
fotocasa:165334258	fotocasa	165334258	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-trastero-patio-piscina-internet/165334258/d	https://static.fotocasa.es/images/ads/5b6dcf88-0cf5-4ac1-a22c-e606e70f65d9?rule=web_412x257	CountryHouse en El Higuerón	CountryHouse	casa	f	\N	El Higuerón	\N	37.8384717	-4.8827048	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	200000	\N	140	4	\N	2	\N	\N	\N	incluido	desconocido	{+patio,+jardin,+garaje,+trastero,+piscina}	{}	216000	ITP 7,0 %	21000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/5b6dcf88-0cf5-4ac1-a22c-e606e70f65d9?rule=web_412x257}	\N
fotocasa:165334113	fotocasa	165334113	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-trastero-piscina-internet/165334113/d	https://static.fotocasa.es/images/ads/136acd6e-eb35-4c23-92a5-0bf526af0294?rule=web_412x257	CountryHouse en El Higuerón	CountryHouse	casa	f	\N	El Higuerón	\N	37.8381696	-4.8849788	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	200000	\N	140	4	\N	2	\N	\N	\N	incluido	desconocido	{+piscina,+trastero,+jardin,+garaje}	{}	216000	ITP 7,0 %	21000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/136acd6e-eb35-4c23-92a5-0bf526af0294?rule=web_412x257}	\N
fotocasa:190967319	fotocasa	190967319	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/190967319/d	https://static.fotocasa.es/images/ads/01f0b56a-8c55-4981-93a4-315bc9fd8a7b?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.886592951087906	-4.773211621082056	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/01f0b56a-8c55-4981-93a4-315bc9fd8a7b?rule=web_412x257}	\N
fotocasa:190020532	fotocasa	190020532	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza-patio-amueblado/190020532/d	https://static.fotocasa.es/images/ads/19db55e6-42b7-44dd-a86e-21a44d5048e4?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.9232613953969	-4.651394462976283	Alcolea	{Alcolea}	coordenadas (pedanía)	98500	\N	156	3	\N	2	\N	\N	\N	incluido	actualizar	{+terraza,+garaje,+balcon,+patio}	{}	103947	ITP 3,5 %	39000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/19db55e6-42b7-44dd-a86e-21a44d5048e4?rule=web_412x257}	\N
fotocasa:191222056	fotocasa	191222056	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin/191222056/d	https://static.fotocasa.es/images/ads/78c590d6-93b4-4f87-8cf7-61d25ed4c6e2?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.85808659536601	-4.879456005305553	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	190000	\N	185	3	\N	3	\N	\N	\N	incluido	buena	{+garaje,+trastero,+jardin}	{}	205300	ITP 7,0 %	14800	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/78c590d6-93b4-4f87-8cf7-61d25ed4c6e2?rule=web_412x257}	\N
fotocasa:186451633	fotocasa	186451633	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-jardin-terraza-piscina-amueblado/186451633/d	https://static.fotocasa.es/images/ads/7796db95-5be9-4f32-a4a7-84bd3888f768?rule=web_412x257	House_Chalet en Las Jaras	House_Chalet	casa	f	\N	Las Jaras	\N	37.926728400568166	-4.86316043308301	\N	{}	coordenadas fuera de barrio	202000	\N	170	6	\N	2	\N	\N	\N	incluido	buena	{+garaje,+jardin,+piscina,+trastero,+terraza}	{}	218140	ITP 7,0 %	13600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/7796db95-5be9-4f32-a4a7-84bd3888f768?rule=web_412x257}	\N
fotocasa:182420909	fotocasa	182420909	https://www.fotocasa.es/es/comprar/vivienda/cordoba/parking-jardin-trastero-piscina/182420909/d	https://static.fotocasa.es/images/ads/06b68b8f-d539-4f27-ab9b-c32a1d61e674?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.86520793306757	-4.885066016715566	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	204500	\N	115	4	\N	3	\N	\N	\N	incluido	buena	{+garaje,+jardin,+piscina,+trastero}	{}	220815	ITP 7,0 %	9200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/06b68b8f-d539-4f27-ab9b-c32a1d61e674?rule=web_412x257}	\N
fotocasa:182419675	fotocasa	182419675	https://www.fotocasa.es/es/comprar/vivienda/cordoba/terraza-trastero/182419675/d	https://static.fotocasa.es/images/ads/1188f1eb-8b33-4089-982d-4d239f69daad?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.8387274063926	-4.885130212025415	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	123000	\N	205	4	\N	3	\N	\N	\N	mencionado	buena	{+garaje,+trastero,+terraza}	{}	129305	ITP 3,5 %	16400	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/1188f1eb-8b33-4089-982d-4d239f69daad?rule=web_412x257}	\N
fotocasa:182420365	fotocasa	182420365	https://www.fotocasa.es/es/comprar/vivienda/cordoba/parking-trastero-piscina/182420365/d	https://static.fotocasa.es/images/ads/6fb590b9-be95-473b-b39c-d0e76846cf7d?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.84767645444729	-4.868862146443662	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	204000	\N	140	3	\N	3	\N	\N	\N	incluido	buena	{+garaje,+jardin,+piscina,+trastero}	{}	220280	ITP 7,0 %	11200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/6fb590b9-be95-473b-b39c-d0e76846cf7d?rule=web_412x257}	\N
fotocasa:182420802	fotocasa	182420802	https://www.fotocasa.es/es/comprar/vivienda/cordoba/parking-jardin-trastero-piscina/182420802/d	https://static.fotocasa.es/images/ads/d52fc7dc-de79-4a1a-a8e5-e7a3258b67c7?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.859182611811434	-4.855818518691002	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	195850	\N	170	5	\N	3	\N	\N	\N	incluido	buena	{+garaje,+jardin,+piscina,+trastero}	{}	211560	ITP 7,0 %	13600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/d52fc7dc-de79-4a1a-a8e5-e7a3258b67c7?rule=web_412x257}	\N
fotocasa:187660088	fotocasa	187660088	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-no-amueblado/187660088/d	https://static.fotocasa.es/images/ads/65b4fc7a-5974-4f96-bdf2-043f6891b52a?rule=web_412x257	House_Chalet en Campo de la Verdad - Miraflores	House_Chalet	casa	f	\N	Campo de la Verdad - Miraflores	\N	37.86405914740653	-4.774785497546961	Sector Sur	{"Sector Sur"}	coordenadas	140000	\N	196	3	\N	2	\N	\N	\N	incluido	reformado	{+reformado,+garaje,+trastero}	{}	146900	ITP 3,5 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/65b4fc7a-5974-4f96-bdf2-043f6891b52a?rule=web_412x257}	\N
fotocasa:187909287	fotocasa	187909287	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-terraza-no-amueblado/187909287/d	https://static.fotocasa.es/images/ads/1311e072-9d16-44b5-87b5-2df4546f0cf9?rule=web_412x257	Flat en Fuensanta- Arcángel	Flat	piso	f	\N	Fuensanta- Arcángel	\N	37.87931045233007	-4.768012716993419	Arcángel	{Arcángel}	coordenadas	155000	\N	80	3	\N	2	\N	\N	\N	mencionado	desconocido	{+terraza,+garaje}	{}	167850	ITP 7,0 %	12000	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/1311e072-9d16-44b5-87b5-2df4546f0cf9?rule=web_412x257}	\N
fotocasa:188545781	fotocasa	188545781	https://www.fotocasa.es/es/comprar/vivienda/cordoba/patio-no-amueblado/188545781/d	https://static.fotocasa.es/images/ads/a1f717d2-03df-439a-9c0c-5bb97e878a8d?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.88539346172056	-4.774395951539608	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	150000	\N	90	3	\N	2	\N	\N	\N	mencionado	reformar	{+reformar,+patio,+garaje}	{}	157250	ITP 3,5 %	58500	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/a1f717d2-03df-439a-9c0c-5bb97e878a8d?rule=web_412x257}	\N
fotocasa:187117833	fotocasa	187117833	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking/187117833/d	https://static.fotocasa.es/images/ads/d570df01-dcc2-4259-8fd8-886b6f2bfd5a?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.841647643870814	-4.883642951928229	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	183600	\N	140	5	\N	3	\N	\N	\N	incluido	buena	{+jardin,+piscina,+garaje}	{}	198452	ITP 7,0 %	11200	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/d570df01-dcc2-4259-8fd8-886b6f2bfd5a?rule=web_412x257}	\N
fotocasa:185821052	fotocasa	185821052	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking/185821052/d	https://static.fotocasa.es/images/ads/054e2d22-cba0-4868-9b97-06bad3db1609?rule=web_412x257	SemidetachedHouse en Sta. Marina - San Andrés - San Pablo - San Lorenzo	SemidetachedHouse	casa	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.883401208258306	-4.770367468347784	San Pedro	{"San Pedro"}	coordenadas	190000	\N	85	2	\N	2	\N	\N	\N	incluido	buena	{+garaje}	{}	205300	ITP 7,0 %	6800	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/054e2d22-cba0-4868-9b97-06bad3db1609?rule=web_412x257}	\N
fotocasa:189522990	fotocasa	189522990	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-piscina-amueblado-television-internet/189522990/d	https://static.fotocasa.es/images/ads/85d020a7-f723-4fe6-8378-1d3bc3755c3e?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.884579389772746	-4.709958906273898	Alcolea	{Alcolea}	coordenadas fuera de barrio	205000	\N	928	3	\N	2	\N	\N	\N	incluido	reformado	{+reformado,+garaje,+piscina}	{}	221350	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/85d020a7-f723-4fe6-8378-1d3bc3755c3e?rule=web_412x257}	\N
fotocasa:184922585	fotocasa	184922585	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-trastero/184922585/d	https://static.fotocasa.es/images/ads/c8771850-6c75-48e7-9a8d-7b269bfcb47b?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.8521177294351	-4.834744209932458	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	119000	\N	145	3	\N	\N	\N	\N	\N	incluido	reformar	{+reformar,+patio,+garaje,+trastero}	{}	125165	ITP 3,5 %	94250	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/c8771850-6c75-48e7-9a8d-7b269bfcb47b?rule=web_412x257}	\N
fotocasa:189097150	fotocasa	189097150	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza-no-amueblado/189097150/d	https://static.fotocasa.es/images/ads/e848385b-444f-4d20-922b-8fd640ebe17e?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.734349384753635	-4.632848583648173	\N	{}	coordenadas fuera de barrio	190000	\N	298	5	\N	5	\N	\N	\N	incluido	buena	{+terraza,+garaje,+balcon}	{}	205300	ITP 7,0 %	23840	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/e848385b-444f-4d20-922b-8fd640ebe17e?rule=web_412x257}	\N
fotocasa:190879170	fotocasa	190879170	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/190879170/d	https://static.fotocasa.es/images/ads/f3ec14b3-7ff7-4ef8-9a82-d2dd702038df?rule=web_412x257	House_Chalet en Campo de la Verdad - Miraflores	House_Chalet	casa	f	\N	Campo de la Verdad - Miraflores	\N	37.86789517482942	-4.774388083237067	Fray Albino	{"Fray Albino"}	coordenadas	140000	\N	180	3	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+patio,+garaje,+trastero}	{}	146900	ITP 3,5 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/f3ec14b3-7ff7-4ef8-9a82-d2dd702038df?rule=web_412x257}	\N
fotocasa:177067647	fotocasa	177067647	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-trastero-piscina-amueblado/177067647/d	https://static.fotocasa.es/images/ads/f3d96bfa-70db-4b13-9f92-499b86aeb2ac?rule=web_412x257	CountryHouse en El Higuerón	CountryHouse	casa	f	\N	El Higuerón	\N	37.9064299	-4.8525802	El Higuerón	{"El Higuerón"}	coordenadas fuera de barrio	160000	\N	120	4	\N	2	\N	\N	\N	incluido	reformado	{+reformado,+jardin,+garaje,+trastero,+piscina}	{}	173200	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/f3d96bfa-70db-4b13-9f92-499b86aeb2ac?rule=web_412x257}	\N
fotocasa:190281279	fotocasa	190281279	https://www.fotocasa.es/es/comprar/vivienda/cordoba/huerta-de-la-reina-trassierra/190281279/d	https://static.fotocasa.es/images/ads/9ca81884-22c0-4f67-ba51-32e158af5178?rule=web_412x257	GroundFloorWithGarden en Huerta de la Reina - Trassierra	GroundFloorWithGarden	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.894058246944134	-4.788158592993396	Moreras	{Moreras}	coordenadas	195000	\N	115	4	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+terraza,+garaje,+trastero}	{}	210650	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/9ca81884-22c0-4f67-ba51-32e158af5178?rule=web_412x257}	\N
fotocasa:191154610	fotocasa	191154610	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/calefaccion-parking-jardin-terraza-trastero-ascensor-piscina-amueblado/191154610/d	https://static.fotocasa.es/images/anuncio/2026/10/20/191154610/5051428398.jpg?rule=web_412x257	Apartment en Ciudad Jardín - Zoco	Apartment	piso	f	\N	Ciudad Jardín - Zoco	\N	37.88276554620412	-4.790991432448753	Ciudad Jardín	{"Ciudad Jardín"}	coordenadas	110000	\N	110	3	\N	2	\N	\N	1	incluido	desconocido	{+terraza,+jardin,+garaje,+trastero,+piscina}	{}	115850	ITP 3,5 %	16500	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/anuncio/2026/10/20/191154610/5051428398.jpg?rule=web_412x257}	\N
fotocasa:191432838	fotocasa	191432838	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-terraza-ascensor/191432838/d	https://static.fotocasa.es/images/ads/75e65743-aa5a-4c57-a1cf-00337016f7f7?rule=web_412x257	Flat en Fátima - Levante	Flat	piso	f	\N	Fátima - Levante	\N	37.899390532930134	-4.762925983053421	Fátima	{Fátima}	coordenadas	215000	\N	110	4	\N	2	\N	\N	1	mencionado	reformado	{+reformado,+terraza,+garaje}	{}	232050	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/75e65743-aa5a-4c57-a1cf-00337016f7f7?rule=web_412x257}	\N
fotocasa:191302266	fotocasa	191302266	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza/191302266/d	https://static.fotocasa.es/images/ads/554eda50-5c7e-4555-aeb6-c1186383eabc?rule=web_412x257	House_Chalet en Santa Cruz	House_Chalet	casa	f	\N	Santa Cruz	\N	37.73441900096044	-4.632985399623626	\N	{}	coordenadas fuera de barrio	165000	\N	233	7	\N	5	\N	\N	\N	incluido	buena	{+terraza,+garaje}	{}	178550	ITP 7,0 %	18640	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/554eda50-5c7e-4555-aeb6-c1186383eabc?rule=web_412x257}	\N
fotocasa:191368816	fotocasa	191368816	https://www.fotocasa.es/es/comprar/vivienda/cordoba/parking-ascensor-patio/191368816/d	https://static.fotocasa.es/images/ads/3363fc05-ef8d-434a-820f-45025c61547d?rule=web_412x257	Flat en Viñuela - Rescatado	Flat	piso	f	\N	Viñuela - Rescatado	\N	37.89066277718044	-4.762680251663205	Viñuela-Rescatado	{Viñuela-Rescatado}	coordenadas	198000	\N	78	3	\N	2	\N	\N	1	incluido	buena	{+garaje,+patio}	{}	213860	ITP 7,0 %	6240	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/3363fc05-ef8d-434a-820f-45025c61547d?rule=web_412x257}	\N
fotocasa:191233649	fotocasa	191233649	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/amueblado/191233649/d	https://static.fotocasa.es/images/ads/76eb6b8c-891f-4774-85d5-e503802d2cf3?rule=web_412x257	Flat en Sta. Marina - San Andrés - San Pablo - San Lorenzo	Flat	piso	f	\N	Sta. Marina - San Andrés - San Pablo - San Lorenzo	\N	37.886702596524835	-4.773303497435326	San Andrés-San Pablo	{"San Andrés-San Pablo"}	coordenadas	180000	\N	127	3	\N	2	\N	\N	\N	mencionado	buena	{+balcon,+garaje,+trastero}	{}	194600	ITP 7,0 %	10160	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/76eb6b8c-891f-4774-85d5-e503802d2cf3?rule=web_412x257}	\N
fotocasa:190793071	fotocasa	190793071	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza-trastero-piscina-amueblado/190793071/d	https://static.fotocasa.es/images/ads/2bafbb00-4c6b-414c-8c9e-2d649d80e0ce?rule=web_412x257	House_Chalet en Alcolea	House_Chalet	casa	f	\N	Alcolea	\N	37.900147738918974	-4.7105065710383816	Alcolea	{Alcolea}	coordenadas fuera de barrio	205000	\N	115	3	\N	3	\N	\N	\N	incluido	desconocido	{+garaje,+piscina,+terraza,+trastero}	{}	221350	ITP 7,0 %	17250	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/2bafbb00-4c6b-414c-8c9e-2d649d80e0ce?rule=web_412x257}	\N
fotocasa:188004713	fotocasa	188004713	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-jardin-piscina-amueblado/188004713/d	https://static.fotocasa.es/images/ads/3011d739-da98-4d35-9618-15ce4c24aaf0?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.87687110923299	-4.839141591610458	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	205000	\N	120	4	\N	2	\N	\N	\N	incluido	buena	{+piscina,+trastero,+jardin,+garaje}	{}	221350	ITP 7,0 %	9600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/3011d739-da98-4d35-9618-15ce4c24aaf0?rule=web_412x257}	\N
fotocasa:187602515	fotocasa	187602515	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-jardin-patio-piscina-amueblado/187602515/d	https://static.fotocasa.es/images/ads/a55abe97-2de8-416c-bf7f-1e9146c386aa?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.870153409058595	-4.870899411771662	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	189000	\N	137	3	\N	2	\N	\N	\N	incluido	buena	{+garaje,+piscina,+patio,+jardin}	{}	204230	ITP 7,0 %	10960	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/a55abe97-2de8-416c-bf7f-1e9146c386aa?rule=web_412x257}	\N
fotocasa:189024830	fotocasa	189024830	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-jardin-piscina-amueblado/189024830/d	https://static.fotocasa.es/images/ads/720809dc-dea5-4b87-8399-565915a2e66b?rule=web_412x257	House_Chalet en Las Jaras	House_Chalet	casa	f	\N	Las Jaras	\N	37.92633924680647	-4.864257512200383	\N	{}	coordenadas fuera de barrio	199000	\N	180	6	\N	2	\N	\N	\N	incluido	buena	{+garaje,+jardin,+piscina}	{}	214930	ITP 7,0 %	14400	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/720809dc-dea5-4b87-8399-565915a2e66b?rule=web_412x257}	\N
fotocasa:189459970	fotocasa	189459970	https://www.fotocasa.es/es/comprar/vivienda/cordoba/parking-terraza-no-amueblado/189459970/d	https://static.fotocasa.es/images/ads/c2d1d645-68b2-47e0-8541-eeb465bd9d46?rule=web_412x257	Flat en Sagunto - Edisol	Flat	piso	f	\N	Sagunto - Edisol	\N	37.89150793325161	-4.756762544044516	Viñuela-Rescatado	{Viñuela-Rescatado}	coordenadas	170000	\N	125	4	\N	2	\N	\N	\N	incluido	desconocido	{+terraza,+garaje}	{}	183900	ITP 7,0 %	18750	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/c2d1d645-68b2-47e0-8541-eeb465bd9d46?rule=web_412x257}	\N
fotocasa:187603124	fotocasa	187603124	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-jardin-piscina-amueblado/187603124/d	https://static.fotocasa.es/images/ads/4d3c60d0-305d-4ee7-9665-515bd339d722?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.872304921178745	-4.8710566386875005	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	193600	\N	137	3	\N	2	\N	\N	\N	incluido	desconocido	{+garaje,+piscina,+trastero,+jardin}	{}	209152	ITP 7,0 %	20550	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/4d3c60d0-305d-4ee7-9665-515bd339d722?rule=web_412x257}	\N
fotocasa:189936930	fotocasa	189936930	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-terraza-amueblado/189936930/d	https://static.fotocasa.es/images/ads/ab438ce8-be99-4acb-950a-daefc2c2d176?rule=web_412x257	House_Chalet en El Higuerón	House_Chalet	casa	f	\N	El Higuerón	\N	37.86710033428014	-4.862569773712639	El Higuerón	{"El Higuerón"}	coordenadas (pedanía)	215000	\N	190	4	\N	2	\N	\N	\N	mencionado	reformado	{+reformado,+garaje,+trastero,+terraza}	{}	232050	ITP 7,0 %	0	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/ab438ce8-be99-4acb-950a-daefc2c2d176?rule=web_412x257}	\N
fotocasa:186974823	fotocasa	186974823	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-parking-terraza-trastero-zona-comunitaria-piscina-amueblado-piscina/186974823/d	https://static.fotocasa.es/images/ads/92908b92-893a-4b7b-b489-cbe930408769?rule=web_412x257	House_Chalet en Las Jaras	House_Chalet	casa	f	\N	Las Jaras	\N	37.96554282654432	-4.839377449299463	\N	{}	coordenadas fuera de barrio	195000	\N	84	3	\N	2	\N	\N	\N	incluido	desconocido	{+jardin,+piscina,+trastero,+terraza,+garaje}	{}	210650	ITP 7,0 %	12600	activo	2026-12-03 12:54:50.180278+01	2026-12-03 12:54:50.180278+01	\N	\N	0	\N	\N	\N	\N	\N	{https://static.fotocasa.es/images/ads/92908b92-893a-4b7b-b489-cbe930408769?rule=web_412x257}	\N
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
\.


--
-- Data for Name: duplicado; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.duplicado (id, usuario_id, a, b, motivo, estado, creado, tipo) FROM stdin;
189	1	fotocasa:190342301	fotocasa:190394659	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 169.900 € · 3 dorm. · 95 y 90 m² · a 215 m	confirmado	2026-12-03 13:08:09.477813+01	misma
1	1	fotocasa:190956687	idealista:112610892	Parque Azahara · 2 dorm. · 83 y 82 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01	misma
2	1	fotocasa:190956687	idealista:112607562	Parque Azahara · 2 dorm. · 83 y 83 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01	misma
3	1	fotocasa:190956331	idealista:112610892	Parque Azahara · 2 dorm. · 82 y 82 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01	misma
4	1	fotocasa:190956331	idealista:112607562	Parque Azahara · 2 dorm. · 82 y 83 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01	misma
229	1	fotocasa:189662059	fotocasa:191505496	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 138.500 € · 3 dorm. · 130 y 130 m² · a 323 m	confirmado	2026-12-03 13:08:09.477813+01	misma
301	1	fotocasa:189029392	fotocasa:190902967	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 160.000 € · 5 dorm. · 165 y 165 m² · a 298 m	confirmado	2026-12-03 13:08:09.477813+01	misma
504	1	fotocasa:187909287	idealista:109636454	Arcángel/Santuario/Polígono de la Fuensanta · 3 dorm. · 80 m² · 155.000 € y 155.000 €	pendiente	2026-12-03 13:30:01.778891+01	misma
505	1	idealista:112607562	idealista:112610892	1 foto igual	confirmado	2026-12-03 13:30:02.06166+01	fotos
193	1	fotocasa:191542612	fotocasa:191549027	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 285 m	pendiente	2026-12-03 13:08:09.477813+01	misma
194	1	fotocasa:191542612	fotocasa:191546731	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 317 m	pendiente	2026-12-03 13:08:09.477813+01	misma
195	1	fotocasa:191542612	fotocasa:191544007	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 369 m	pendiente	2026-12-03 13:08:09.477813+01	misma
196	1	fotocasa:191542612	fotocasa:191543460	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 147 m	pendiente	2026-12-03 13:08:09.477813+01	misma
197	1	fotocasa:191533468	fotocasa:191542612	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 44 m	pendiente	2026-12-03 13:08:09.477813+01	misma
198	1	fotocasa:191533468	fotocasa:191549027	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 250 m	pendiente	2026-12-03 13:08:09.477813+01	misma
199	1	fotocasa:191533468	fotocasa:191546731	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 277 m	pendiente	2026-12-03 13:08:09.477813+01	misma
200	1	fotocasa:191533468	fotocasa:191544007	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 331 m	pendiente	2026-12-03 13:08:09.477813+01	misma
201	1	fotocasa:191533468	fotocasa:191543460	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 103 m	pendiente	2026-12-03 13:08:09.477813+01	misma
202	1	fotocasa:191051536	fotocasa:191233973	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 19 m	pendiente	2026-12-03 13:08:09.477813+01	misma
203	1	fotocasa:191051536	fotocasa:191233939	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 4 m	pendiente	2026-12-03 13:08:09.477813+01	misma
204	1	fotocasa:191051536	fotocasa:191233935	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 4 m	pendiente	2026-12-03 13:08:09.477813+01	misma
205	1	fotocasa:191051536	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 16 m	pendiente	2026-12-03 13:08:09.477813+01	misma
206	1	fotocasa:191051536	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 20 m	pendiente	2026-12-03 13:08:09.477813+01	misma
207	1	fotocasa:191051536	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 17 m	pendiente	2026-12-03 13:08:09.477813+01	misma
208	1	fotocasa:191051536	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 20 m	pendiente	2026-12-03 13:08:09.477813+01	misma
209	1	fotocasa:191051536	fotocasa:191233850	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 17 m	pendiente	2026-12-03 13:08:09.477813+01	misma
210	1	fotocasa:191051536	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 15 m	pendiente	2026-12-03 13:08:09.477813+01	misma
211	1	fotocasa:191051536	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 23 m	pendiente	2026-12-03 13:08:09.477813+01	misma
212	1	fotocasa:191051536	fotocasa:191233526	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 2 m	pendiente	2026-12-03 13:08:09.477813+01	misma
213	1	fotocasa:191051536	fotocasa:191233646	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 222 m	pendiente	2026-12-03 13:08:09.477813+01	misma
214	1	fotocasa:191051536	fotocasa:191233649	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 16 m	pendiente	2026-12-03 13:08:09.477813+01	misma
215	1	fotocasa:182857067	fotocasa:190926258	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 140.000 € · 3 dorm. · 196 y 196 m² · a 95 m	pendiente	2026-12-03 13:08:09.477813+01	misma
216	1	fotocasa:182857067	fotocasa:187660088	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 140.000 € · 3 dorm. · 196 y 196 m² · a 391 m	pendiente	2026-12-03 13:08:09.477813+01	misma
217	1	fotocasa:182857067	fotocasa:190879170	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 140.000 € · 3 dorm. · 196 y 180 m² · a 272 m	pendiente	2026-12-03 13:08:09.477813+01	misma
218	1	fotocasa:191282779	fotocasa:191424300	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 150 m	pendiente	2026-12-03 13:08:09.477813+01	misma
219	1	fotocasa:191282779	fotocasa:191375896	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 85 m	pendiente	2026-12-03 13:08:09.477813+01	misma
220	1	fotocasa:191282779	fotocasa:191470853	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 115 m	pendiente	2026-12-03 13:08:09.477813+01	misma
221	1	fotocasa:191282779	fotocasa:191375947	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 104 m	pendiente	2026-12-03 13:08:09.477813+01	misma
222	1	fotocasa:190991811	fotocasa:191542612	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 333 m	pendiente	2026-12-03 13:08:09.477813+01	misma
223	1	fotocasa:190991811	fotocasa:191533468	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 305 m	pendiente	2026-12-03 13:08:09.477813+01	misma
224	1	fotocasa:190991811	fotocasa:191549027	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 78 m	pendiente	2026-12-03 13:08:09.477813+01	misma
225	1	fotocasa:190991811	fotocasa:191546731	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 149 m	pendiente	2026-12-03 13:08:09.477813+01	misma
226	1	fotocasa:190991811	fotocasa:191544007	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 429 m	pendiente	2026-12-03 13:08:09.477813+01	misma
227	1	fotocasa:190991811	fotocasa:191543460	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 253 m	pendiente	2026-12-03 13:08:09.477813+01	misma
191	1	fotocasa:190956331	fotocasa:190956687	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 186.000 € · 2 dorm. · 82 y 83 m² · a 0 m	rechazado	2026-12-03 13:08:09.477813+01	misma
228	1	fotocasa:190991811	fotocasa:191302266	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 123 m	pendiente	2026-12-03 13:08:09.477813+01	misma
230	1	fotocasa:191233973	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 4 m	pendiente	2026-12-03 13:08:09.477813+01	misma
231	1	fotocasa:191233973	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 34 m	pendiente	2026-12-03 13:08:09.477813+01	misma
232	1	fotocasa:191233973	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 32 m	pendiente	2026-12-03 13:08:09.477813+01	misma
233	1	fotocasa:191233973	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 19 m	pendiente	2026-12-03 13:08:09.477813+01	misma
234	1	fotocasa:191233973	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 32 m	pendiente	2026-12-03 13:08:09.477813+01	misma
235	1	fotocasa:191233973	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 23 m	pendiente	2026-12-03 13:08:09.477813+01	misma
236	1	fotocasa:190238007	fotocasa:190281279	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 195.000 € · 4 dorm. · 110 y 115 m² · a 257 m	pendiente	2026-12-03 13:08:09.477813+01	misma
237	1	fotocasa:191233939	fotocasa:191233973	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 17 m	pendiente	2026-12-03 13:08:09.477813+01	misma
238	1	fotocasa:191233939	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 15 m	pendiente	2026-12-03 13:08:09.477813+01	misma
239	1	fotocasa:191233939	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 24 m	pendiente	2026-12-03 13:08:09.477813+01	misma
240	1	fotocasa:191233939	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 16 m	pendiente	2026-12-03 13:08:09.477813+01	misma
241	1	fotocasa:191233939	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 23 m	pendiente	2026-12-03 13:08:09.477813+01	misma
242	1	fotocasa:191233939	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 19 m	pendiente	2026-12-03 13:08:09.477813+01	misma
243	1	fotocasa:191233939	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 18 m	pendiente	2026-12-03 13:08:09.477813+01	misma
244	1	fotocasa:190425885	fotocasa:191289995	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 199.000 € · 3 dorm. · 120 y 117 m² · a 151 m	pendiente	2026-12-03 13:08:09.477813+01	misma
245	1	fotocasa:191233935	fotocasa:191233973	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	pendiente	2026-12-03 13:08:09.477813+01	misma
246	1	fotocasa:191233935	fotocasa:191233939	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 5 m	pendiente	2026-12-03 13:08:09.477813+01	misma
247	1	fotocasa:191233935	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 19 m	pendiente	2026-12-03 13:08:09.477813+01	misma
248	1	fotocasa:191233935	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	pendiente	2026-12-03 13:08:09.477813+01	misma
249	1	fotocasa:191233935	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 14 m	pendiente	2026-12-03 13:08:09.477813+01	misma
250	1	fotocasa:191233935	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 24 m	pendiente	2026-12-03 13:08:09.477813+01	misma
251	1	fotocasa:191233935	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 15 m	pendiente	2026-12-03 13:08:09.477813+01	misma
252	1	fotocasa:191233935	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	pendiente	2026-12-03 13:08:09.477813+01	misma
253	1	fotocasa:191424300	fotocasa:191470853	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 135 m	pendiente	2026-12-03 13:08:09.477813+01	misma
254	1	fotocasa:191375896	fotocasa:191424300	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 235 m	pendiente	2026-12-03 13:08:09.477813+01	misma
255	1	fotocasa:191375896	fotocasa:191470853	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 167 m	pendiente	2026-12-03 13:08:09.477813+01	misma
256	1	fotocasa:191375896	fotocasa:191375947	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 136 m	pendiente	2026-12-03 13:08:09.477813+01	misma
257	1	fotocasa:191237211	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 30 m	pendiente	2026-12-03 13:08:09.477813+01	misma
258	1	fotocasa:191237211	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 30 m	pendiente	2026-12-03 13:08:09.477813+01	misma
259	1	fotocasa:191237211	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	pendiente	2026-12-03 13:08:09.477813+01	misma
260	1	fotocasa:191237211	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 9 m	pendiente	2026-12-03 13:08:09.477813+01	misma
261	1	fotocasa:191237211	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 42 m	pendiente	2026-12-03 13:08:09.477813+01	misma
262	1	fotocasa:191531680	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 31 m	pendiente	2026-12-03 13:08:09.477813+01	misma
263	1	fotocasa:191514713	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 16 m	pendiente	2026-12-03 13:08:09.477813+01	misma
264	1	fotocasa:191514713	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 37 m	pendiente	2026-12-03 13:08:09.477813+01	misma
265	1	fotocasa:191233850	fotocasa:191233973	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 34 m	pendiente	2026-12-03 13:08:09.477813+01	misma
266	1	fotocasa:191233850	fotocasa:191233939	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	pendiente	2026-12-03 13:08:09.477813+01	misma
267	1	fotocasa:191233850	fotocasa:191233935	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 17 m	pendiente	2026-12-03 13:08:09.477813+01	misma
268	1	fotocasa:191233850	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 30 m	pendiente	2026-12-03 13:08:09.477813+01	misma
269	1	fotocasa:191233850	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 8 m	pendiente	2026-12-03 13:08:09.477813+01	misma
270	1	fotocasa:191233850	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 23 m	pendiente	2026-12-03 13:08:09.477813+01	misma
271	1	fotocasa:191233850	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 26 m	pendiente	2026-12-03 13:08:09.477813+01	misma
272	1	fotocasa:191233850	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 2 m	pendiente	2026-12-03 13:08:09.477813+01	misma
273	1	fotocasa:191233850	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 38 m	pendiente	2026-12-03 13:08:09.477813+01	misma
274	1	fotocasa:191375947	fotocasa:191424300	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 168 m	pendiente	2026-12-03 13:08:09.477813+01	misma
275	1	fotocasa:191375947	fotocasa:191470853	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 212.000 € · 3 dorm. · 115 y 115 m² · a 41 m	pendiente	2026-12-03 13:08:09.477813+01	misma
276	1	fotocasa:191546731	fotocasa:191549027	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 85 m	pendiente	2026-12-03 13:08:09.477813+01	misma
277	1	fotocasa:191544007	fotocasa:191549027	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 352 m	pendiente	2026-12-03 13:08:09.477813+01	misma
278	1	fotocasa:191544007	fotocasa:191546731	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 287 m	pendiente	2026-12-03 13:08:09.477813+01	misma
279	1	fotocasa:191543460	fotocasa:191549027	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 183 m	pendiente	2026-12-03 13:08:09.477813+01	misma
280	1	fotocasa:191543460	fotocasa:191546731	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 185 m	pendiente	2026-12-03 13:08:09.477813+01	misma
281	1	fotocasa:191543460	fotocasa:191544007	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 252 m	pendiente	2026-12-03 13:08:09.477813+01	misma
282	1	fotocasa:191302043	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 29 m	pendiente	2026-12-03 13:08:09.477813+01	misma
283	1	fotocasa:191302043	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	pendiente	2026-12-03 13:08:09.477813+01	misma
284	1	fotocasa:191302043	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 25 m	pendiente	2026-12-03 13:08:09.477813+01	misma
285	1	fotocasa:191237444	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 24 m	pendiente	2026-12-03 13:08:09.477813+01	misma
286	1	fotocasa:191237444	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	pendiente	2026-12-03 13:08:09.477813+01	misma
287	1	fotocasa:191237444	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 38 m	pendiente	2026-12-03 13:08:09.477813+01	misma
288	1	fotocasa:191237444	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 36 m	pendiente	2026-12-03 13:08:09.477813+01	misma
289	1	fotocasa:191233526	fotocasa:191233973	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 21 m	pendiente	2026-12-03 13:08:09.477813+01	misma
290	1	fotocasa:191233526	fotocasa:191233939	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 6 m	pendiente	2026-12-03 13:08:09.477813+01	misma
291	1	fotocasa:191233526	fotocasa:191233935	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 3 m	pendiente	2026-12-03 13:08:09.477813+01	misma
292	1	fotocasa:191233526	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 18 m	pendiente	2026-12-03 13:08:09.477813+01	misma
293	1	fotocasa:191233526	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 19 m	pendiente	2026-12-03 13:08:09.477813+01	misma
294	1	fotocasa:191233526	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 16 m	pendiente	2026-12-03 13:08:09.477813+01	misma
295	1	fotocasa:191233526	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 22 m	pendiente	2026-12-03 13:08:09.477813+01	misma
296	1	fotocasa:191233526	fotocasa:191233850	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 15 m	pendiente	2026-12-03 13:08:09.477813+01	misma
297	1	fotocasa:191233526	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 13 m	pendiente	2026-12-03 13:08:09.477813+01	misma
298	1	fotocasa:191233526	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 23 m	pendiente	2026-12-03 13:08:09.477813+01	misma
299	1	fotocasa:191233526	fotocasa:191233646	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 221 m	pendiente	2026-12-03 13:08:09.477813+01	misma
300	1	fotocasa:191233526	fotocasa:191233649	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 16 m	pendiente	2026-12-03 13:08:09.477813+01	misma
302	1	fotocasa:191233646	fotocasa:191233973	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 231 m	pendiente	2026-12-03 13:08:09.477813+01	misma
303	1	fotocasa:191233646	fotocasa:191233939	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 226 m	pendiente	2026-12-03 13:08:09.477813+01	misma
304	1	fotocasa:191233646	fotocasa:191233935	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 223 m	pendiente	2026-12-03 13:08:09.477813+01	misma
305	1	fotocasa:191233646	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 227 m	pendiente	2026-12-03 13:08:09.477813+01	misma
306	1	fotocasa:191233646	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 202 m	pendiente	2026-12-03 13:08:09.477813+01	misma
307	1	fotocasa:191233646	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 229 m	pendiente	2026-12-03 13:08:09.477813+01	misma
308	1	fotocasa:191233646	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 212 m	pendiente	2026-12-03 13:08:09.477813+01	misma
309	1	fotocasa:191233646	fotocasa:191233850	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 207 m	pendiente	2026-12-03 13:08:09.477813+01	misma
310	1	fotocasa:191233646	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 209 m	pendiente	2026-12-03 13:08:09.477813+01	misma
311	1	fotocasa:191233646	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 244 m	pendiente	2026-12-03 13:08:09.477813+01	misma
312	1	fotocasa:191233646	fotocasa:191233649	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 236 m	pendiente	2026-12-03 13:08:09.477813+01	misma
313	1	fotocasa:165334113	fotocasa:165334258	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 200.000 € · 4 dorm. · 140 y 140 m² · a 203 m	pendiente	2026-12-03 13:08:09.477813+01	misma
314	1	fotocasa:190967319	fotocasa:191051536	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 10 m	pendiente	2026-12-03 13:08:09.477813+01	misma
315	1	fotocasa:190967319	fotocasa:191233973	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 11 m	pendiente	2026-12-03 13:08:09.477813+01	misma
316	1	fotocasa:190967319	fotocasa:191233939	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 7 m	pendiente	2026-12-03 13:08:09.477813+01	misma
317	1	fotocasa:190967319	fotocasa:191233935	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 12 m	pendiente	2026-12-03 13:08:09.477813+01	misma
318	1	fotocasa:190967319	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 10 m	pendiente	2026-12-03 13:08:09.477813+01	misma
319	1	fotocasa:190967319	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 29 m	pendiente	2026-12-03 13:08:09.477813+01	misma
320	1	fotocasa:190967319	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 22 m	pendiente	2026-12-03 13:08:09.477813+01	misma
321	1	fotocasa:190967319	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 22 m	pendiente	2026-12-03 13:08:09.477813+01	misma
322	1	fotocasa:190967319	fotocasa:191233850	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 27 m	pendiente	2026-12-03 13:08:09.477813+01	misma
323	1	fotocasa:190967319	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 25 m	pendiente	2026-12-03 13:08:09.477813+01	misma
324	1	fotocasa:190967319	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 16 m	pendiente	2026-12-03 13:08:09.477813+01	misma
325	1	fotocasa:190967319	fotocasa:191233526	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 12 m	pendiente	2026-12-03 13:08:09.477813+01	misma
326	1	fotocasa:190967319	fotocasa:191233646	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 230 m	pendiente	2026-12-03 13:08:09.477813+01	misma
327	1	fotocasa:190967319	fotocasa:191233649	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 15 m	pendiente	2026-12-03 13:08:09.477813+01	misma
328	1	fotocasa:187660088	fotocasa:190926258	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 140.000 € · 3 dorm. · 196 y 196 m² · a 298 m	pendiente	2026-12-03 13:08:09.477813+01	misma
329	1	fotocasa:187660088	fotocasa:190879170	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 140.000 € · 3 dorm. · 196 y 180 m² · a 428 m	pendiente	2026-12-03 13:08:09.477813+01	misma
330	1	fotocasa:190879170	fotocasa:190926258	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 140.000 € · 3 dorm. · 180 y 196 m² · a 255 m	pendiente	2026-12-03 13:08:09.477813+01	misma
331	1	fotocasa:191302266	fotocasa:191542612	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 257 m	pendiente	2026-12-03 13:08:09.477813+01	misma
332	1	fotocasa:191302266	fotocasa:191533468	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 219 m	pendiente	2026-12-03 13:08:09.477813+01	misma
333	1	fotocasa:191302266	fotocasa:191549027	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 45 m	pendiente	2026-12-03 13:08:09.477813+01	misma
334	1	fotocasa:191302266	fotocasa:191546731	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 71 m	pendiente	2026-12-03 13:08:09.477813+01	misma
335	1	fotocasa:191302266	fotocasa:191544007	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 310 m	pendiente	2026-12-03 13:08:09.477813+01	misma
336	1	fotocasa:191302266	fotocasa:191543460	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 165.000 € · 7 dorm. · 233 y 233 m² · a 142 m	pendiente	2026-12-03 13:08:09.477813+01	misma
337	1	fotocasa:191233649	fotocasa:191233973	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 25 m	pendiente	2026-12-03 13:08:09.477813+01	misma
338	1	fotocasa:191233649	fotocasa:191233939	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 12 m	pendiente	2026-12-03 13:08:09.477813+01	misma
339	1	fotocasa:191233649	fotocasa:191233935	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 14 m	pendiente	2026-12-03 13:08:09.477813+01	misma
340	1	fotocasa:191233649	fotocasa:191546068	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 24 m	pendiente	2026-12-03 13:08:09.477813+01	misma
341	1	fotocasa:191233649	fotocasa:191237211	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 35 m	pendiente	2026-12-03 13:08:09.477813+01	misma
342	1	fotocasa:191233649	fotocasa:191531680	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 11 m	pendiente	2026-12-03 13:08:09.477813+01	misma
343	1	fotocasa:191233649	fotocasa:191514713	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 35 m	pendiente	2026-12-03 13:08:09.477813+01	misma
344	1	fotocasa:191233649	fotocasa:191233850	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 29 m	pendiente	2026-12-03 13:08:09.477813+01	misma
345	1	fotocasa:191233649	fotocasa:191302043	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 27 m	pendiente	2026-12-03 13:08:09.477813+01	misma
346	1	fotocasa:191233649	fotocasa:191237444	Mismo anunciante o mismo piso publicado dos veces en fotocasa: 180.000 € · 3 dorm. · 127 y 127 m² · a 10 m	pendiente	2026-12-03 13:08:09.477813+01	misma
\.


--
-- Data for Name: escaneo; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.escaneo (id, tanda, usuario_id, tipo, fuente, estado, inicio, fin, latido, progreso, total_portal, paginas, leidos, completo, errores, resumen) FROM stdin;
3	ca55b4a4-2992-47bb-84d0-d83d8ec49843	1	nuevas	obranuevaencordoba	ok	2026-12-03 12:20:29.819633+01	2026-12-03 12:21:05.654+01	2026-12-03 12:21:05.638+01	{"nota": "7 anuncios leídos", "hecho": 8, "total": 8}	7	8	7	t	{}	{"leidos": 7, "nuevas": 3, "descartadas": 1, "fuera_de_filtros": 3, "quedan_sin_guardar": 0}
6	15b4eb15-402e-4be7-9e9f-e2ce3d296bf3	1	revision	fotocasa	ok	2026-12-03 12:35:48.36755+01	2026-12-03 12:36:27.144+01	2026-12-03 12:36:27.139+01	{"nota": "10 de 10 anuncios abiertos", "hecho": 10, "total": 10}	\N	\N	\N	\N	{}	{"vivas": 10, "revisadas": 10}
4	d5fec3fd-8e0b-406e-bcfd-d3513d1f96d2	1	nuevas	idealista	detenido	2026-12-03 12:26:52.90418+01	2026-12-03 12:27:01.594+01	2026-12-03 12:27:00.806+01	{"nota": "60 anuncios leídos", "hecho": 2, "total": 63}	\N	\N	\N	\N	{}	\N
9	56e5ec5b-d768-40ac-9318-2d892ecb9ca3	1	nuevas	fotocasa	ok	2026-12-03 12:51:03.294872+01	2026-12-03 12:54:50.25+01	2026-12-03 12:54:50.212+01	{"nota": "1530 anuncios leídos", "hecho": 51, "total": 51}	1557	51	1530	t	{}	{"leidos": 1530, "nuevas": 106, "descartadas": 75, "ya_guardadas": 10, "fuera_de_filtros": 1339}
7	15b4eb15-402e-4be7-9e9f-e2ce3d296bf3	1	revision	obranuevaencordoba	ok	2026-12-03 12:36:27.191701+01	2026-12-03 12:36:40.409+01	2026-12-03 12:36:40.404+01	{"nota": "3 de 3 anuncios abiertos", "hecho": 3, "total": 3}	\N	\N	\N	\N	{}	{"vivas": 3, "revisadas": 3}
1	ca55b4a4-2992-47bb-84d0-d83d8ec49843	1	nuevas	idealista	ok	2026-12-03 12:10:49.698351+01	2026-12-03 12:15:11.237+01	2026-12-03 12:15:11.219+01	{"nota": "1470 anuncios leídos", "hecho": 49, "total": 63}	1885	49	1470	f	{"HTTP 504 en la página 50"}	{"leidos": 1470, "nuevas": 10, "descartadas": 3, "fuera_de_filtros": 1441, "quedan_sin_guardar": 16}
12	00a605e4-bdaf-4503-a262-a664d5ab29c3	1	escaneo	idealista	ok	2026-12-03 13:27:02.425968+01	2026-12-03 13:30:02.137+01	2026-12-03 13:30:02.129+01	{"nota": "Comparando fotos: 30 de 31 anuncios", "hecho": 30, "total": 31}	1303	38	1110	t	{}	{"leidos": 1110, "nuevas": 5, "descartadas": 4, "ya_guardadas": 26, "fotos_comparadas": 31, "fuera_de_filtros": 1075, "juntadas_por_fotos": 1}
13	00a605e4-bdaf-4503-a262-a664d5ab29c3	1	escaneo	fotocasa	en_curso	2026-12-03 13:30:02.168711+01	\N	2026-12-03 13:30:02.168711+01	{"hecho": 0}	\N	\N	\N	\N	{}	\N
5	15b4eb15-402e-4be7-9e9f-e2ce3d296bf3	1	revision	idealista	ok	2026-12-03 12:35:05.000989+01	2026-12-03 12:35:48.332+01	2026-12-03 12:35:48.327+01	{"nota": "10 de 10 anuncios abiertos", "hecho": 10, "total": 10}	\N	\N	\N	\N	{}	{"vivas": 10, "revisadas": 10}
2	ca55b4a4-2992-47bb-84d0-d83d8ec49843	1	nuevas	fotocasa	ok	2026-12-03 12:15:11.278237+01	2026-12-03 12:20:29.786+01	2026-12-03 12:20:29.764+01	{"nota": "2159 anuncios leídos", "hecho": 72, "total": 72}	2221	72	2159	t	{}	{"leidos": 2159, "nuevas": 10, "descartadas": 75, "fuera_de_filtros": 1967, "quedan_sin_guardar": 107}
10	56e5ec5b-d768-40ac-9318-2d892ecb9ca3	1	nuevas	obranuevaencordoba	ok	2026-12-03 12:54:50.297727+01	2026-12-03 12:55:27.84+01	2026-12-03 12:55:27.834+01	{"nota": "7 anuncios leídos", "hecho": 8, "total": 8}	7	8	7	t	{}	{"leidos": 7, "nuevas": 0, "descartadas": 1, "ya_guardadas": 3, "fuera_de_filtros": 3}
8	56e5ec5b-d768-40ac-9318-2d892ecb9ca3	1	nuevas	idealista	ok	2026-12-03 12:47:56.965491+01	2026-12-03 12:51:03.252+01	2026-12-03 12:51:03.233+01	{"nota": "990 anuncios leídos", "hecho": 33, "total": 44}	1303	33	990	f	{"HTTP 500 en la página 34"}	{"leidos": 990, "nuevas": 16, "descartadas": 3, "ya_guardadas": 10, "fuera_de_filtros": 961}
\.


--
-- Data for Name: lista_negra; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.lista_negra (usuario_id, anuncio_clave, fecha) FROM stdin;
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

COPY public.vivienda (id, usuario_id, creada, marca, nota, principal) FROM stdin;
2	1	2026-12-03 12:15:11.226798+01	\N	\N	\N
3	1	2026-12-03 12:15:11.226798+01	\N	\N	\N
4	1	2026-12-03 12:15:11.226798+01	\N	\N	\N
6	1	2026-12-03 12:15:11.226798+01	\N	\N	\N
7	1	2026-12-03 12:15:11.226798+01	\N	\N	\N
8	1	2026-12-03 12:15:11.226798+01	\N	\N	\N
9	1	2026-12-03 12:15:11.226798+01	\N	\N	\N
10	1	2026-12-03 12:15:11.226798+01	\N	\N	\N
13	1	2026-12-03 12:20:29.769316+01	\N	\N	\N
14	1	2026-12-03 12:20:29.769316+01	\N	\N	\N
15	1	2026-12-03 12:20:29.769316+01	\N	\N	\N
16	1	2026-12-03 12:20:29.769316+01	\N	\N	\N
17	1	2026-12-03 12:20:29.769316+01	\N	\N	\N
18	1	2026-12-03 12:20:29.769316+01	\N	\N	\N
19	1	2026-12-03 12:20:29.769316+01	\N	\N	\N
20	1	2026-12-03 12:20:29.769316+01	\N	\N	\N
24	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
25	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
26	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
27	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
28	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
29	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
30	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
31	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
32	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
33	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
34	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
35	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
36	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
37	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
38	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
39	1	2026-12-03 12:51:03.238735+01	\N	\N	\N
40	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
41	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
42	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
43	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
44	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
45	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
46	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
47	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
48	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
49	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
50	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
52	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
53	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
54	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
55	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
56	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
57	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
58	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
59	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
60	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
61	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
62	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
63	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
64	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
65	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
66	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
67	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
68	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
69	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
70	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
71	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
72	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
73	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
74	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
75	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
76	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
77	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
78	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
79	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
80	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
81	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
82	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
83	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
84	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
85	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
86	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
87	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
88	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
89	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
90	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
91	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
92	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
93	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
94	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
95	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
96	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
97	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
98	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
99	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
100	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
101	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
102	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
103	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
105	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
106	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
107	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
108	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
109	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
110	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
111	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
112	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
113	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
114	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
115	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
116	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
117	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
118	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
119	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
120	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
121	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
122	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
123	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
124	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
125	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
126	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
127	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
128	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
129	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
130	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
131	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
132	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
133	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
134	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
135	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
136	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
137	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
138	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
139	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
140	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
141	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
142	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
143	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
144	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
145	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
11	1	2026-12-03 12:20:29.769316+01	\N	\N	\N
12	1	2026-12-03 12:20:29.769316+01	\N	\N	\N
1	1	2026-12-03 12:15:11.226798+01	\N	\N	\N
51	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
104	1	2026-12-03 12:54:50.220646+01	\N	\N	\N
146	1	2026-12-03 13:30:01.765686+01	\N	\N	\N
147	1	2026-12-03 13:30:01.765686+01	\N	\N	\N
148	1	2026-12-03 13:30:01.765686+01	\N	\N	\N
149	1	2026-12-03 13:30:01.765686+01	\N	\N	\N
150	1	2026-12-03 13:30:01.765686+01	\N	\N	\N
5	1	2026-12-03 12:15:11.226798+01	\N	\N	\N
\.


--
-- Data for Name: vivienda_anuncio; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.vivienda_anuncio (usuario_id, anuncio_clave, vivienda_id) FROM stdin;
1	idealista:113009333	1
1	idealista:113100958	2
1	idealista:108028426	3
1	idealista:112607562	5
1	idealista:112971840	6
1	idealista:113172566	7
1	idealista:112747977	8
1	idealista:110677758	9
1	idealista:108842841	10
1	fotocasa:190956687	13
1	fotocasa:190956331	14
1	fotocasa:183704548	15
1	fotocasa:191493204	17
1	fotocasa:191156858	18
1	fotocasa:190140276	19
1	fotocasa:191162952	20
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
1	fotocasa:191542612	40
1	fotocasa:191533468	41
1	fotocasa:191051536	42
1	fotocasa:186367074	43
1	fotocasa:191131207	44
1	fotocasa:191061068	45
1	fotocasa:191282779	46
1	fotocasa:163762516	47
1	fotocasa:191559737	48
1	fotocasa:190991811	49
1	fotocasa:189714357	50
1	fotocasa:189662059	51
1	fotocasa:191233973	52
1	fotocasa:185327914	53
1	fotocasa:190238007	54
1	fotocasa:191067861	55
1	fotocasa:190059835	56
1	fotocasa:191233939	57
1	fotocasa:191063598	58
1	fotocasa:189693536	59
1	fotocasa:189114774	60
1	fotocasa:188801262	61
1	fotocasa:190425885	62
1	fotocasa:191233935	63
1	fotocasa:191404238	64
1	fotocasa:190926258	65
1	fotocasa:191424300	66
1	fotocasa:190403710	67
1	fotocasa:191559868	68
1	fotocasa:190912322	69
1	fotocasa:190375540	70
1	fotocasa:191289995	71
1	fotocasa:164723938	72
1	fotocasa:182482068	73
1	fotocasa:191546068	74
1	fotocasa:191237211	75
1	fotocasa:191531680	76
1	fotocasa:191514713	77
1	fotocasa:191233850	78
1	fotocasa:191375896	79
1	fotocasa:191470853	80
1	fotocasa:191375947	81
1	fotocasa:189755812	82
1	fotocasa:191453131	83
1	fotocasa:191254257	84
1	fotocasa:191549027	86
1	fotocasa:191546731	87
1	fotocasa:191544007	88
1	fotocasa:191543460	89
1	fotocasa:188622012	90
1	fotocasa:191302043	91
1	fotocasa:191441037	92
1	fotocasa:188495915	93
1	fotocasa:190956289	94
1	fotocasa:190342300	95
1	fotocasa:189616959	96
1	fotocasa:191461823	97
1	fotocasa:191559846	98
1	fotocasa:191559772	99
1	fotocasa:191237444	100
1	fotocasa:191233526	101
1	fotocasa:191544163	102
1	fotocasa:190372374	103
1	fotocasa:189029392	104
1	fotocasa:189474877	105
1	fotocasa:191233646	106
1	fotocasa:189517740	107
1	fotocasa:165334258	108
1	fotocasa:165334113	109
1	fotocasa:190967319	110
1	fotocasa:190020532	111
1	fotocasa:191222056	112
1	fotocasa:186451633	113
1	fotocasa:182420909	114
1	fotocasa:182419675	115
1	fotocasa:182420365	116
1	fotocasa:182420802	117
1	fotocasa:187660088	118
1	fotocasa:187909287	119
1	fotocasa:188545781	120
1	fotocasa:187117833	121
1	fotocasa:185821052	122
1	fotocasa:189522990	123
1	fotocasa:184922585	124
1	fotocasa:189097150	125
1	fotocasa:190879170	126
1	fotocasa:177067647	127
1	fotocasa:190281279	128
1	fotocasa:191154610	129
1	fotocasa:191432838	130
1	fotocasa:191302266	131
1	fotocasa:191368816	132
1	fotocasa:191233649	133
1	fotocasa:190793071	134
1	fotocasa:188004713	135
1	fotocasa:190342301	12
1	fotocasa:190394659	12
1	fotocasa:191505496	51
1	fotocasa:190902967	104
1	idealista:112610892	5
1	fotocasa:187602515	136
1	fotocasa:189024830	137
1	fotocasa:189459970	138
1	fotocasa:187603124	139
1	fotocasa:189936930	140
1	fotocasa:186974823	141
1	fotocasa:189993511	142
1	fotocasa:189022301	143
1	fotocasa:182857067	144
1	fotocasa:185481078	145
1	idealista:109381856	146
1	idealista:109636454	147
1	idealista:109936524	148
1	idealista:111168185	149
1	idealista:112642336	150
\.


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE SET; Schema: drizzle; Owner: -
--

SELECT pg_catalog.setval('drizzle.__drizzle_migrations_id_seq', 6, true);


--
-- Name: analisis_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.analisis_id_seq', 1, false);


--
-- Name: cambio_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cambio_id_seq', 150, true);


--
-- Name: duplicado_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.duplicado_id_seq', 505, true);


--
-- Name: escaneo_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.escaneo_id_seq', 13, true);


--
-- Name: usuario_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.usuario_id_seq', 1, true);


--
-- Name: vivienda_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.vivienda_id_seq', 150, true);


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



