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
    dudas integer DEFAULT 0 NOT NULL,
    ficha_leida timestamp with time zone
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
2	4582b833bda570615dac9489df57d79027121cf09737e8f3daefacfb8fefbf2b	1796297337267
\.


--
-- Data for Name: analisis; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.analisis (id, usuario_id, anuncio_clave, fecha, datos) FROM stdin;
\.


--
-- Data for Name: anuncio; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.anuncio (clave, fuente, id_portal, url, img, titulo, tipo, categoria, obra_nueva, regimen, zona_portal, calle, lat, lon, barrio, barrios_posibles, barrio_metodo, precio, precio_mas_iva, m2, hab, hab_opciones, banos, planta, exterior, ascensor, garaje, conservacion, marcas, alarmas, compra, impuestos, reforma_estimada, texto, unidades, estado, primera_vez, ultima_vez, retirado_desde, ultima_revision, dudas, ficha_leida) FROM stdin;
idealista:113100958	idealista	113100958	https://www.idealista.com/inmueble/113100958/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/61/bd/e7/1493060825.jpg	Piso en Agrupacion Cordoba, Valdeolleros - Zumbacón - Camping, Córdoba	Piso	piso	f	\N	Valdeolleros - Zumbacón - Camping	Agrupacion Cordoba	\N	\N	\N	{Valdeolleros,Camping,Zumbacón-Gavilán}	zona del anuncio (varios barrios posibles)	170000	\N	77	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	reformado	{+reformado,+garaje,+terraza,+trastero}	{}	183900	ITP 7,0 %	0	Precioso Piso Completamente Reformado con garaje - Listo para Vivir.\n\n¡Descubre tu nuevo hogar en una ubicación privilegiada! Te presentamos este magnífico piso de 77 m² completamente reformado con acabados de primera calidad. Situado en planta primera con ascensor, y exterior este inmueble combina amplitud y luminosidad en cada rincón, ofreciendo el espacio perfecto tanto para vivir como para invertir.\n\nEl piso es ideal tanto para vivienda como para inversion cuenta con 2 dormitorios espaciosos, 1 baño completo y armarios empotrados que optimizan el almacenaje. La reforma integral reciente ha dotado al inmueble de modernidad y confort, con aire acondicionado y bomba de frío/calor para disfrutar de la temperatura ideal en cualquier estación.\n\nLa ubicación es excepcional, rodeada de servicios y con acceso muy fácil a todas las zonas de interés. El edificio dispone de ascensor, facilitando el acceso a tu nuevo hogar. Entre las pertenencias incluidas destacan: plaza de garaje, trastero y terraza, complementos ideales para aprovechar al máximo tu inversión.\n\nEste inmueble de segunda mano en buen estado cuenta con calefacción mediante bomba de frío/calor y aire acondicionado.\n\nAdemás cuenta con una plaza de aparcamiento incluida en el precio convirtiéndolo en un inmueble de gran valor. No dejes pasar esta oportunidad única.\n\nInformación al consumidor: El precio de venta indicado no incluye los impuestos que correspondan a la compraventa (ITP o, en su caso, IVA y AJD), ni los gastos de notaría y Registro de la Propiedad. Los honorarios de intermediación inmobiliaria se informarán expresamente. El consumidor tiene a su disposición la documentación informativa de la vivienda conforme a la normativa vigente en Andalucía. La información publicada es orientativa y puede estar sujeta a modificaciones.	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:35:48.285+01	\N	2026-12-03 12:35:48.285+01	0	2026-12-03 12:35:48.287+01
idealista:112610892	idealista	112610892	https://www.idealista.com/inmueble/112610892/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/97/67/7f/1475852084.jpg	Piso en Avenida de Mirasierra, 2, Miralbaida - Parque Azahara, Córdoba	Piso	piso	f	\N	Miralbaida - Parque Azahara	Avenida de Mirasierra, 2	\N	\N	\N	{Moreras,Miralbaida,"Parque Azahara",Palmeras,Electromecánicas,"Camino de Turruñuelos"}	zona del anuncio (varios barrios posibles)	186000	\N	82	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero,+terraza,+piscina}	{}	201020	ITP 7,0 %	12300	BIENESTAR DISEÑADO PARA TI\n\nUna nueva promoción de 102 viviendas con garajes y trasteros, ubicada en una zona residencial consolidada como es el barrio de Parque Azahara, excelentemente conectada gracias a su proximidad a la Ronda de Poniente y muy próxima al Centro Comercial Los Patios de Azahara.\n\nSe trata de una exclusiva promoción de baja altura, compuesta por dos plantas más ático, con viviendas de 2, 3 y 4 dormitorios. La urbanización cuenta con jardines y piscina, y destaca por sus excelentes calidades, pensadas para garantizar el confort y el bienestar de toda la familia.\n\nEl proyecto, diseñado por Castelló Arquitectura, apuesta por un concepto de vivienda pensado para vivir, crecer y disfrutar. Su atractivo diseño exterior se combina con distribuciones funcionales, que incluyen dos baños y una clara separación entre zonas de día y de noche.\n\nMAGTEL: EL RESPALDO DE UNA GRAN EMPRESA\n\nLa promoción cuenta con la garantía de MAGTEL, empresa cordobesa con más de 35 años de trayectoria y una sólida experiencia en sectores como la energía, las telecomunicaciones y la construcción.\n\nUna compañía que apuesta por la innovación, la sostenibilidad y la diversificación como pilares fundamentales de su crecimiento.\n\nVIVIENDAS PARA DISFRUTAR CADA ESPACIO\n\nViviendas muy luminosas y completamente exteriores, sin patios interiores, que ofrecen una sensación de amplitud y bienestar en cada rincón. Los salones abiertos a la cocina crean espacios modernos y funcionales, pensados para compartir y disfrutar. Cada vivienda dispone de dos baños completos y un dormitorio principal en suite, que garantiza privacidad y confort.\n\nTodas cuentan con terrazas que amplían el espacio de vida y permiten disfrutar del exterior con total comodidad.\n\nCada detalle ha sido cuidadosamente diseñado para ofrecer funcionalidad, estilo y calidad de vida, creando hogares donde la comodidad se convierte en parte del día a día.\n\nZONAS COMUNES: EXTENSIÓN NATURAL DE TU HOGAR\n\nLas zonas comunes han sido diseñadas como espacios para compartir, relajarse y disfrutar sin salir de casa. Espacios para el encuentro social con areas ajardinadas, zonas de paseo, piscinas y un amplio salón social convierten a Alameda de Azahara en un entorno pensado para el bienestar.\n\nCOMERCIALIZA: INMOCÓRDOBA, inmobiliaria con casi 30 años de trayectoria empresarial, avalada por la experiencia, la profesionalidad y un profundo conocimiento del mercado inmobiliario de Córdoba.\nUn equipo comprometido con ofrecer un servicio cercano y personalizado, acompañando a cada cliente durante todo el proceso con la máxima confianza y profesionalidad.	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:35:48.293+01	\N	2026-12-03 12:35:48.293+01	0	2026-12-03 12:35:48.295+01
idealista:112607562	idealista	112607562	https://www.idealista.com/inmueble/112607562/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/77/41/62/1475843950.jpg	Piso en Avenida de Mirasierra, 2, Miralbaida - Parque Azahara, Córdoba	Piso	piso	f	\N	Miralbaida - Parque Azahara	Avenida de Mirasierra, 2	\N	\N	\N	{Moreras,Miralbaida,"Parque Azahara",Palmeras,Electromecánicas,"Camino de Turruñuelos"}	zona del anuncio (varios barrios posibles)	186000	\N	83	2	\N	\N	1ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+trastero,+terraza,+piscina}	{}	201020	ITP 7,0 %	12450	BIENESTAR DISEÑADO PARA TI\n\nUna nueva promoción de 102 viviendas con garajes y trasteros, ubicada en una zona residencial consolidada como es el barrio de Parque Azahara, excelentemente conectada gracias a su proximidad a la Ronda de Poniente y muy próxima al Centro Comercial Los Patios de Azahara.\n\nSe trata de una exclusiva promoción de baja altura, compuesta por dos plantas más ático, con viviendas de 2, 3 y 4 dormitorios. La urbanización cuenta con jardines y piscina, y destaca por sus excelentes calidades, pensadas para garantizar el confort y el bienestar de toda la familia.\n\nEl proyecto, diseñado por Castelló Arquitectura, apuesta por un concepto de vivienda pensado para vivir, crecer y disfrutar. Su atractivo diseño exterior se combina con distribuciones funcionales, que incluyen dos baños y una clara separación entre zonas de día y de noche.\n\nMAGTEL: EL RESPALDO DE UNA GRAN EMPRESA\n\nLa promoción cuenta con la garantía de MAGTEL, empresa cordobesa con más de 35 años de trayectoria y una sólida experiencia en sectores como la energía, las telecomunicaciones y la construcción.\n\nUna compañía que apuesta por la innovación, la sostenibilidad y la diversificación como pilares fundamentales de su crecimiento.\n\nVIVIENDAS PARA DISFRUTAR CADA ESPACIO\n\nViviendas muy luminosas y completamente exteriores, sin patios interiores, que ofrecen una sensación de amplitud y bienestar en cada rincón. Los salones abiertos a la cocina crean espacios modernos y funcionales, pensados para compartir y disfrutar. Cada vivienda dispone de dos baños completos y un dormitorio principal en suite, que garantiza privacidad y confort.\n\nTodas cuentan con terrazas que amplían el espacio de vida y permiten disfrutar del exterior con total comodidad.\n\nCada detalle ha sido cuidadosamente diseñado para ofrecer funcionalidad, estilo y calidad de vida, creando hogares donde la comodidad se convierte en parte del día a día.\n\nZONAS COMUNES: EXTENSIÓN NATURAL DE TU HOGAR\n\nLas zonas comunes han sido diseñadas como espacios para compartir, relajarse y disfrutar sin salir de casa. Espacios para el encuentro social con areas ajardinadas, zonas de paseo, piscinas y un amplio salón social convierten a Alameda de Azahara en un entorno pensado para el bienestar.\n\nCOMERCIALIZA: INMOCÓRDOBA, inmobiliaria con casi 30 años de trayectoria empresarial, avalada por la experiencia, la profesionalidad y un profundo conocimiento del mercado inmobiliario de Córdoba.\nUn equipo comprometido con ofrecer un servicio cercano y personalizado, acompañando a cada cliente durante todo el proceso con la máxima confianza y profesionalidad.	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:35:48.297+01	\N	2026-12-03 12:35:48.297+01	0	2026-12-03 12:35:48.299+01
idealista:113172566	idealista	113172566	https://www.idealista.com/inmueble/113172566/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/47/93/36/1495525316.jpg	Piso en Calle de Damasco, Ciudad Jardín, Córdoba	Piso	piso	f	\N	Ciudad Jardín	Calle de Damasco	\N	\N	Ciudad Jardín	{"Ciudad Jardín"}	zona del anuncio	163000	\N	80	3	\N	\N	7ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje}	{}	176410	ITP 7,0 %	12000	PISO EN LA ZONA DE COSTA SOL SUPER LUMINOSO\n\n3 HABITACIONES\n1 BAÑO PLATO DE DUCHA CON MAMPARA\nSALON\nCOCINA\nPARKING EN SOTANO CON ASCENSOR DIRECTO AL PISO\n2 ASCENSORES\nEN EL PISO HAY CONEXION DE GASNATURAL PARA LA COCINA Y PARA EL TERMO\nVideoportero con conexion por telefono movil, siempre sabes quien llama a casa, atendiendo incluso en vacaciones.\n\nPOSIBILIDAD DE PARKING EN EL MISMO EDIFICIO 34900 EUROS\nPLAZA DE GRAN TAMAÑO MOTO Y COCHE\n\nCOMUNIDAD DEL PARKING Y EL PISO 80 EUROS MENSUALES INCLUYE EL AGUA\n\nIBI 210 EUROS AL AÑO\n\nINFORMACIÓN ADICIONAL. :\nEn cumplimiento de la normativa vigente en materia de información y protección de las personas consumidoras, se informa de que el precio anunciado corresponde exclusivamente al inmueble y no incluye los gastos e impuestos derivados de la compraventa, que serán de cuenta de la parte compradora, salvo aquellos que legalmente correspondan a la parte vendedora. Entre los gastos e impuestos que pueden resultar de aplicación se encuentran, entre otros, gastos de notaría y registro conforme a los aranceles vigentes, gestoría en caso de contratarse, e impuesto sobre transmisiones patrimoniales, conforme a la normativa vigente en Andalucía y a las circunstancias de cada operación. Los honorarios de intermediación correspondientes al vendedor están incluidos en el precio anunciado. En caso de que la parte compradora contrate servicios de intermediación, asesoramiento o gestión mediante el correspondiente encargo de servicios, los honorarios serán del 3% del precio final en operaciones sin exclusiva o del 5% en operaciones en exclusiva, más el IVA vigente, con un importe mínimo de 3.500€ más IVA. Dichos honorarios serán siempre informados y aceptados previamente por escrito. La información completa y personalizada sobre el inmueble, su situación jurídica, gastos, impuestos y demás condiciones de la operación se facilitará a la persona interesada mediante el Documento Informativo Abreviado(D. I. A. ), cuando proceda y, en todo caso, antes de la formalización de cualquier compromiso.\n\nSi necesitas ayuda con la financiación nosotros te ayudamos (según perfil con estudio previo y gratuito).\n\nVisítalo sin compromiso en Inmobiliaria SNAPHome\n\nEstamos situados en Ciudad Jardín en la calle Damasco nº10 (local). Córdoba\n\nEstamos situados en Av moliere 36 2 piso oficina 2.2 edificio cristal Málaga.	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:35:48.305+01	\N	2026-12-03 12:35:48.305+01	0	2026-12-03 12:35:48.307+01
idealista:112747977	idealista	112747977	https://www.idealista.com/inmueble/112747977/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/49/f5/38/1494130288.jpg	Piso en Calle Pintor el Greco s/n, Vistalegre - Parque Cruz - Universidades, Córdoba	Piso	piso	f	\N	Vistalegre - Parque Cruz - Universidades	Calle Pintor el Greco s/n	\N	\N	\N	{"Vista Alegre","Parque Cruz Conde"}	zona del anuncio (varios barrios posibles)	168000	\N	100	2	\N	\N	6ª planta exterior con ascensor	1	1	mencionado	desconocido	{+garaje,+terraza}	{}	181760	ITP 7,0 %	15000	Vistalegre - Parque Cruz Conde - Universidades.\n\nVENTA PISO CON PLAZA DE PARKING\n\nTe imaginas poder vivir cerca de tu trabajo y poder ir andando? o poder estudiar junto a las universidades y no tener que perder tiempo en aparcar.\n\n¡Descubre tu nuevo hogar en una de las zonas más privilegiadas de Córdoba! Este magnífico piso de 90 m² construidos (88 m² útiles) se encuentra ubicado en el exclusivo Parque Cruz Conde, frente al Hospital Provincial, una localización estratégica que combina tranquilidad y excelente conectividad con el centro de la ciudad. Una oportunidad única para vivir e invertir en una zona de gran demanda.\n\nLa vivienda cuenta con una distribución inteligente que incluye 2 amplios dormitorios con armarios empotrados, un baño completo totalmente equipado y una cocina de generosas dimensiones, perfecta para los amantes de la gastronomía. El salón-comedor es especialmente luminoso y espacioso, con acceso directo a una hermosa terraza con vistas totalmente limpias que te permitirá disfrutar del aire libre en cualquier momento del día.\n\nLa comodidad está garantizada gracias al aire acondicionado centralizado que proporciona climatización de frío y calor durante todo el año. El inmueble, construido en 1972 y en buen estado de conservación, se encuentra en la planta 6 con orientación exterior, lo que asegura una excelente iluminación natural. Acceso mediante ascensor para mayor comodidad.\n\nComo valor añadido, incluye una plaza de garaje en zona privada, lo que facilita enormemente el aparcamiento en esta zona céntrica. El barrio ofrece todos los servicios necesarios: comercios, restaurantes, farmacias, educación y sanidad a tu alcance. Una inversión segura en una ubicación de referencia en Córdoba.\n\nDISPONEMOS DE DEPARTAMENTO FINANCIERO.\n\nHONORARIOS DE INTERMEDIACION INMOBILIARIA 3.500€ MAS IVA (4.235)IVA INCLUIDO.\nEn cumplimiento de las obligaciones de información previstas en la Ley 10/2025, de 28 de diciembre, de servicios de atención a la clientela y transparencia, así como en la normativa sectorial vigente, el precio indicado no incluye los gastos e impuestos inherentes a la adquisición, los cuales se desglosan estimados o con posibilidad de calcularlos a continuación; los gastos más ajustados serán dados en el documento D.I.A., en la visita a inmuebles, o antes.\n*Gastos de Notaría: La Minuta se calculará según al arancel notarial oficial: Anexo I, del Real\nDecreto 1426/1989, de 17 de noviembre. Enlace:\n*Gastos de Registro de la Propiedad: La inscripción se facturará según el arancel oficial: ANEXO I,\ndel Real Decreto 1427/1989, de 17 de noviembre. Igual enlace anterior\n*Gastos de Gestión (Gestoría): Los honorarios por la tramitación administrativa, liquidación de\nimpuestos e inscripción registral ascienden de forma estimativa a [363 € aprox.] (IVA incluido), aunque depende de cada caso, y su dificultad.\n\n*Honorarios Agencia del comprador: La agencia prestará los servicios de información, asesoramiento y acompañamiento previstos en el Encargo de Servicios y en el D.I.A. Si solicita servicios adicionales o personalizados, sus honorarios serán informados previamente, de forma individualizada y por escrito, conforme a la libertad de pactos y a la normativa vigente.\n*Impuesto sobre Transmisiones Patrimoniales (ITP): Se aplicará el tipo impositivo vigente en Andalucía (generalmente el 7%, sin perjuicio de tipos reducidos del 6%. 3,5%, etc, aplicables según las circunstancias personales del comprador o las características del inmueble). El impuesto se devenga sobre el superior entre: 1.- Valor de Referencia de Catastro; y 2.- Precio de venta. Puede calcular su situación personal en el portal oficial de la A.T. de Andalucía.	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:35:48.309+01	\N	2026-12-03 12:35:48.309+01	0	2026-12-03 12:35:48.311+01
fotocasa:190956331	fotocasa	190956331	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20788798/190956331	https://static.fotocasa.es/images/ads/51e896f6-0be6-4713-8401-b0e16148c1b3?rule=web_412x257	Flat en Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	t	\N	Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	\N	37.8815353	-4.8145552	Parque Azahara	{"Parque Azahara"}	coordenadas	186000	\N	82	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	208832	IVA 10 % + AJD	0	BIENESTAR DISEÑADO PARA TI\n\nUna nueva promoción de 102 viviendas con garajes y trasteros, ubicada en una zona residencial consolidada como es el barrio de Parque Azahara, excelentemente conectada gracias a su proximidad a la Ronda de Poniente y muy próxima al Centro Comercial Los Patios de Azahara.\n\nSe trata de una exclusiva promoción de baja altura, compuesta por dos plantas más ático, con viviendas de 2, 3 y 4 dormitorios. La urbanización cuenta con jardines y piscina, y destaca por sus excelentes calidades, pensadas para garantizar el confort y el bienestar de toda la familia.\n\nEl proyecto, diseñado por Castelló Arquitectura, apuesta por un concepto de vivienda pensado para vivir, crecer y disfrutar. Su atractivo diseño exterior se combina con distribuciones funcionales, que incluyen dos baños y una clara separación entre zonas de día y de noche.\n\nMAGTEL: EL RESPALDO DE UNA GRAN EMPRESA\n\nLa promoción cuenta con la garantía de MAGTEL, empresa cordobesa con más de 35 años de trayectoria y una sólida experiencia en sectores como la energía, las telecomunicaciones y la construcción.\n\nUna compañía que apuesta por la innovación, la sostenibilidad y la diversificación como pilares fundamentales de su crecimiento.\n\nVIVIENDAS PARA DISFRUTAR CADA ESPACIO\n\nViviendas muy luminosas y completamente exteriores, sin patios interiores, que ofrecen una sensación de amplitud y bienestar en cada rincón. Los salones abiertos a la cocina crean espacios modernos y funcionales, pensados para compartir y disfrutar. Cada vivienda dispone de dos baños completos y un dormitorio principal en suite, que garantiza privacidad y confort.\n\nTodas cuentan con terrazas que amplían el espacio de vida y permiten disfrutar del exterior con total comodidad.\n\nCada detalle ha sido cuidadosamente diseñado para ofrecer funcionalidad, estilo y calidad de vida, creando hogares donde la comodidad se convierte en parte del día a día.\n\nZONAS COMUNES: EXTENSIÓN NATURAL DE TU HOGAR\n\nLas zonas comunes han sido diseñadas como espacios para compartir, relajarse y disfrutar sin salir de casa. Espacios para el encuentro social con areas ajardinadas, zonas de paseo, piscinas y un amplio salón social convierten a Alameda de Azahara en un entorno pensado para el bienestar.\n\nCOMERCIALIZA: INMOCÓRDOBA, inmobiliaria con casi 30 años de trayectoria empresarial, avalada por la experiencia, la profesionalidad y un profundo conocimiento del mercado inmobiliario de Córdoba.\nUn equipo comprometido con ofrecer un servicio cercano y personalizado, acompañando a cada cliente durante todo el proceso con la máxima confianza y profesionalidad.	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.036+01	\N	2026-12-03 12:36:27.036+01	0	2026-12-03 12:36:27.037+01
fotocasa:190394659	fotocasa	190394659	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-trastero-ascensor/190394659/d	https://static.fotocasa.es/images/ads/fc713fa0-535f-4ab3-b77c-6e9bc6f15dc4?rule=web_412x257	Flat en Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	f	\N	Poniente-Norte - Miralbaida - Parque Azahara	\N	37.885936616136334	-4.818313656125361	Parque Azahara	{"Parque Azahara"}	coordenadas fuera de barrio	169900	\N	90	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+trastero,+balcon}	{}	183793	ITP 7,0 %	7200	Piso en Albolafia consta de hall de entrada , tres dormitorios, amplio salón con acceso a terraza , dos baños (uno de ellos en suite) , cocina amueblada y equipada con lavadero , consola frío/calor (salón),  exterior, ascensor , TRASTERO Y GARAJE INCLUIDO\n\nPrecio : 169.900 euros \n\nINFORMACIÓN IMPORTANTE. En cumplimiento de la normativa vigente tenemos a disposición del cliente Documento de información Abreviada. Los precios indicados no tienen caducidad, pero pueden ser alterados sin previo aviso. Los GASTOS DE LA COMPRA son Según ley (Notaria, Registro, Impuestos ) y no están incluidos Los Honorarios de la inmobiliaria.\nA menos que la oferta así lo especifique, el precio del inmueble no incluye el contenido: mobiliario, electrodomésticos, ropa, herramientas, vehículos o cualquier artículo o elemento decorativo que puedan aparecer en las imágenes.	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.024+01	\N	2026-12-03 12:36:27.024+01	0	2026-12-03 12:36:27.026+01
fotocasa:190342301	fotocasa	190342301	https://www.fotocasa.es/es/comprar/vivienda/cordoba/aire-acondicionado-calefaccion-parking-terraza-trastero-ascensor-no-amueblado/190342301/d	https://static.fotocasa.es/images/ads/43a208be-ef08-4d72-9955-5f8917e38929?rule=web_412x257	Flat en Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	f	\N	Poniente-Norte - Miralbaida - Parque Azahara	\N	37.88524416333678	-4.816025726333712	Miralbaida	{Miralbaida}	coordenadas	169900	\N	95	3	\N	2	\N	\N	1	incluido	desconocido	{+garaje,+trastero,+terraza}	{}	183793	ITP 7,0 %	14250	DISPOSICIÓN DE LA VIVIENDA: Hall de entrada, cocina amueblada y equipada, lavadero, salón independiente , tres habitaciones y dos baños completos.\nCALIDADES: Suelo de gres , ventanas de aluminio  y puertas de madera.  \nOTROS ELEMENTOS: La vivienda está climatizada mediante splits en el salón. Garaje y trastero.\nHABITABILIDAD: Este precioso piso está para entrar a vivir.\nELEMENTOS COMUNES: Dispone de zonas ajardinadas. La comunidad está muy bien conservada. Dispone de ascensor (primera Planta ).\nENTORNO DEL EDIFICIO: Ubicado en Miralbaida , zona muy tranquila, con vistas a la calle y despejadas\nFINANCIACIÓN: Con estudio previo gratuito y personalizado.\nINFORMACIÓN IMPORTANTE: Para cumplir con la normativa vigente, tenemos a disposición del cliente Documento de Información Abreviada D.I.A. Los precios indicados no tienen caducidad, pero pueden ser alterados sin previo aviso.\nGASTOS DE LA COMPRA: Según Ley (Notaría, Registro e Impuestos) no incluidos. Los honorarios de la Agencia Inmobiliaria no están incluidos.	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.028+01	\N	2026-12-03 12:36:27.028+01	0	2026-12-03 12:36:27.03+01
fotocasa:190956687	fotocasa	190956687	https://www.fotocasa.es/es/comprar/vivienda/obra-nueva/cordoba-capital/20788798/190956687	https://static.fotocasa.es/images/ads/95694be8-53fe-4e9e-884b-ad7d8d7da9ef?rule=web_412x257	Flat en Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	t	\N	Avenida de Mirasierra, 2, Poniente-Norte - Miralbaida - Parque Azahara	\N	37.8815353	-4.8145552	Parque Azahara	{"Parque Azahara"}	coordenadas	186000	\N	83	2	\N	2	\N	\N	1	mencionado	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	208832	IVA 10 % + AJD	0	BIENESTAR DISEÑADO PARA TI\n\nUna nueva promoción de 102 viviendas con garajes y trasteros, ubicada en una zona residencial consolidada como es el barrio de Parque Azahara, excelentemente conectada gracias a su proximidad a la Ronda de Poniente y muy próxima al Centro Comercial Los Patios de Azahara.\n\nSe trata de una exclusiva promoción de baja altura, compuesta por dos plantas más ático, con viviendas de 2, 3 y 4 dormitorios. La urbanización cuenta con jardines y piscina, y destaca por sus excelentes calidades, pensadas para garantizar el confort y el bienestar de toda la familia.\n\nEl proyecto, diseñado por Castelló Arquitectura, apuesta por un concepto de vivienda pensado para vivir, crecer y disfrutar. Su atractivo diseño exterior se combina con distribuciones funcionales, que incluyen dos baños y una clara separación entre zonas de día y de noche.\n\nMAGTEL: EL RESPALDO DE UNA GRAN EMPRESA\n\nLa promoción cuenta con la garantía de MAGTEL, empresa cordobesa con más de 35 años de trayectoria y una sólida experiencia en sectores como la energía, las telecomunicaciones y la construcción.\n\nUna compañía que apuesta por la innovación, la sostenibilidad y la diversificación como pilares fundamentales de su crecimiento.\n\nVIVIENDAS PARA DISFRUTAR CADA ESPACIO\n\nViviendas muy luminosas y completamente exteriores, sin patios interiores, que ofrecen una sensación de amplitud y bienestar en cada rincón. Los salones abiertos a la cocina crean espacios modernos y funcionales, pensados para compartir y disfrutar. Cada vivienda dispone de dos baños completos y un dormitorio principal en suite, que garantiza privacidad y confort.\n\nTodas cuentan con terrazas que amplían el espacio de vida y permiten disfrutar del exterior con total comodidad.\n\nCada detalle ha sido cuidadosamente diseñado para ofrecer funcionalidad, estilo y calidad de vida, creando hogares donde la comodidad se convierte en parte del día a día.\n\nZONAS COMUNES: EXTENSIÓN NATURAL DE TU HOGAR\n\nLas zonas comunes han sido diseñadas como espacios para compartir, relajarse y disfrutar sin salir de casa. Espacios para el encuentro social con areas ajardinadas, zonas de paseo, piscinas y un amplio salón social convierten a Alameda de Azahara en un entorno pensado para el bienestar.\n\nCOMERCIALIZA: INMOCÓRDOBA, inmobiliaria con casi 30 años de trayectoria empresarial, avalada por la experiencia, la profesionalidad y un profundo conocimiento del mercado inmobiliario de Córdoba.\nUn equipo comprometido con ofrecer un servicio cercano y personalizado, acompañando a cada cliente durante todo el proceso con la máxima confianza y profesionalidad.	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.032+01	\N	2026-12-03 12:36:27.032+01	0	2026-12-03 12:36:27.034+01
fotocasa:183704548	fotocasa	183704548	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-jardin-terraza-trastero-ascensor/183704548/d	https://static.fotocasa.es/images/ads/0e5a6be4-3fd6-427a-884f-d002a98af800?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.86141933398371	-4.784823213612635	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	158600	\N	85	3	\N	2	\N	\N	1	incluido	reformado	{+reformado,+terraza,+garaje,+trastero,+jardin}	{}	171702	ITP 7,0 %	0	1. Piso → Piso en Córdoba zona Guadalquivir, 85.00 m. de superficie, 3 habitaciones dobles, 2 baños, propiedad reformada, suelo de mármol, carpinteria exterior de aluminio lacado.\nExtras: agua, ascensor, bomba frío y calor (2 split), jardín (comunitario), luminoso, luz, puerta blindada, techos altos, terraza, terraza acristalada (terraza lavadero), trastero, autobuses, árboles, centros comerciales, colegios, supermercados, urbanización, garaje  incluido\nGastos de comunidad: 50 Eur.\n\n Venta: 158600 €	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.04+01	\N	2026-12-03 12:36:27.04+01	0	2026-12-03 12:36:27.111+01
fotocasa:191493204	fotocasa	191493204	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-terraza/191493204/d	https://static.fotocasa.es/images/ads/aac1214d-8830-4f90-82b0-6d5deb78060d?rule=web_412x257	Flat en Huerta de la Reina - Trassierra	Flat	piso	f	\N	Huerta de la Reina - Trassierra	\N	37.89452472721751	-4.786312261316224	Huerta de la Reina	{"Huerta de la Reina"}	coordenadas	174000	\N	117	3	\N	2	\N	\N	\N	mencionado	buena	{+terraza,+garaje}	{}	188180	ITP 7,0 %	9360	Luminoso piso de 117 m2 listo para entrar a vivir en Huerta de la Reina (Córdoba), a un paso del Vial Norte y la estación de AVE 🚄. Ideal para familias o como inversión segura 📈.\n\n🛏️ 3 amplios dormitorios dobles\n\n🛁 2 baños completos\n\n☀️ Totalmente exterior y con terraza privada 🌿\n\n🚗 Plaza de garaje opcional: 25.000 €\n\n📍 Rodeado de colegios, comercios y zonas infantiles\n\n💶 Precio: 174.000 € (Gastos e impuestos no incluidos).\n\n📞 ¡Contáctanos y ven a visitarlo sin compromiso!\n\nEn cumplimiento al artículo 5° del Decreto 21805 de 11 de Octubre, por el que se aprueba el Reglamento de Información al Consumidor en la compraventa de vivienda en Andalucía.\nPara cumplir con la normativa vigente, tenemos a disposición del cliente el Documento de Información Abreviada D. I. A. En el precio señalado del inmueble no están incluidos los gastos derivados de la compraventa que serán según ley (Notaria, Registro e Impuestos). Los honorarios de la agencia inmobiliaria no están incluidos en el precio.\n\nEste anuncio no es vinculante y puede contener errores.	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.118+01	\N	2026-12-03 12:36:27.118+01	0	2026-12-03 12:36:27.12+01
fotocasa:191156858	fotocasa	191156858	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-ascensor/191156858/d	https://static.fotocasa.es/images/ads/bf208034-1e1c-4914-9a25-e2d89192df7f?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.86087144341244	-4.7846411537647855	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	126000	\N	136	3	\N	2	\N	\N	1	incluido	desconocido	{+balcon,+garaje}	{}	132410	ITP 3,5 %	20400	¡PISO EN VENTA EN RESIDENCIAL LOS JARDINES!\nLa vivienda consta de:\n-3 dormitorios\n-2 baños\n-Cocina\n-Salón\n-Balcón\n-Ascensor\n-Plaza garaje\n-82 metros\nLa vivienda se encuentra cerca de pequeños y grandes comercios y de comercios locales como bares, peluquerías, estancos, farmacias... a escasos metros hay negocios como Mercadona, kiwoko, cine sur, McDonald's...\nLa zona abarca gran espacio para aparcar y tiene buena comunicación con la autovía.\nPiso exclusivo de Tecnocasa, la inmobiliaria de Córdoba que te ofrece:\n-Posibilidad de financiar tu vivienda el 100% gracias a nuestra financiera Kiron.\n-Un asesoramiento personalizado por agente exclusivos de la zona.\n-Exclusividad, no encontrarás este inmueble en otras inmobiliarias.\n-Te atenderán profesionales con un amplio conocimiento del mercado local y del barrio de Fátima y Sector Sur-Campo de la Verdad. Trabajamos en exclusiva.\n-Amplio horario comercial que se adapta a tu tiempo disponible.\n-Reunión con los propietarios para conocer el inmueble al detalle.\n-Servicio postventa.\nRecuerda, se trata de la oportunidad de conseguir una completa vivienda familiar para vivir confortablemente en la ciudad de Córdoba\nPrecio que puedes financiar el 100%\nLlama a Tecnocasa Polígono Guadalquivir 957 966 768/ 613 18 16 92\nGlorieta Ciudad de Córdoba 1 ( edificio embajador)	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.122+01	\N	2026-12-03 12:36:27.122+01	0	2026-12-03 12:36:27.124+01
fotocasa:190140276	fotocasa	190140276	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-parking-trastero-zona-comunitaria-ascensor-amueblado-piscina/190140276/d	https://static.fotocasa.es/images/ads/a5b52bff-c593-4170-9941-87b4f354e315?rule=web_412x257	Flat en Sector Sur	Flat	piso	f	\N	Sector Sur	\N	37.86067991391555	-4.780110079784382	Polígono Guadalquivir	{"Polígono Guadalquivir"}	coordenadas	115000	\N	110	3	\N	2	\N	\N	1	incluido	desconocido	{+garaje,+piscina,+balcon,+trastero}	{}	121025	ITP 3,5 %	16500	¡Tu nuevo hogar te está esperando! Luminosidad, comodidad y excelentes zonas comunes.\n\nTe presentamos este fantástico piso en primera planta con ascensor, una vivienda ideal para familias o para quienes buscan amplitud y calidad de vida.\n\nLa vivienda dispone de 3 amplios dormitorios, 2 baños completos, una cocina amueblada lista para entrar a vivir y un espacioso salón, muy luminoso gracias a su excelente entrada de luz natural, creando un ambiente cálido y acogedor.\n\nAdemás, podrás disfrutar de unas magníficas zonas comunes con piscina, perfectas para relajarte y aprovechar los días de buen tiempo sin salir de casa.\n\nComo valor añadido, la vivienda incluye plaza de garaje, aportando la comodidad y tranquilidad que necesitas en tu día a día.\n\nUna oportunidad única para vivir en un entorno cómodo, con todos los servicios a tu alcance y una vivienda preparada para disfrutar desde el primer día.\n\n¡No dejes escapar esta oportunidad y solicita tu visita!	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.126+01	\N	2026-12-03 12:36:27.126+01	0	2026-12-03 12:36:27.128+01
fotocasa:191162952	fotocasa	191162952	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/aire-acondicionado-calefaccion-parking-jardin-patio-piscina-amueblado-television/191162952/d	https://static.fotocasa.es/images/ads/8e8ef858-f30d-4bcc-88e2-595b5f6c3db7?rule=web_412x257	House_Chalet en Villarrubia	House_Chalet	casa	f	\N	Villarrubia	\N	37.83815426672784	-4.9385551064029665	Villarubia	{Villarubia}	coordenadas (pedanía)	144900	\N	120	3	\N	2	\N	\N	\N	incluido	buena	{+jardin,+piscina,+patio,+garaje}	{}	151972	ITP 3,5 %	9600	🏡 PARCELA DE 3.000 m² CON VIVIENDA CON PISCINA Y NAVE – VILLARUBIA\n\n🌳 ESPACIO, TRANQUILIDAD Y MÚLTIPLES POSIBILIDADES\n\nSi buscas una finca con terreno, vivienda y espacio adicional para almacenamiento o diferentes usos, esta propiedad en VILLARUBIA puede ser una gran oportunidad.\n\nCon una parcela de aproximadamente 3.000 m², combina una vivienda unifamiliar con una nave adosada y una amplia zona exterior para disfrutar del entorno.\n\n🏠 VIVIENDA UNIFAMILIAR\n\n📐 120 m² construidos\n\n🛋️ Salón-cocina.\n🛏️ 3 dormitorios.\n🚿 2 cuartos de baño.\n🚪 Hall de entrada y pasillo distribuidor.\n🏡 Porche delantero.\n🏠 Cubierta inclinada a dos aguas.\n\n🏭 NAVE ADOSADA\n\n📐 55 m² construidos según nota simple.\n\nUn espacio adicional que ofrece posibilidades para almacenamiento, herramientas, materiales o para disponer de una zona auxiliar, según las necesidades y la normativa aplicable.\n\n🌿 TERRENO Y EXTERIORES\n\n🌳 Parcela de 3.000 m².\n🏊 Piscina privada, ideal para refrescarse y disfrutar durante los meses de verano.\n🌱 Amplia superficie exterior libre alrededor de las construcciones.\n💡 Dispone de suministro de luz y agua de pozo.\n\n📍 UBICACIÓN\n\nSituada en el término municipal de Almodóvar del Río, ideal para quienes buscan espacio y tranquilidad fuera del entorno urbano.\n\n✨ Una finca que reúne vivienda, nave y terreno en una misma propiedad, ofreciendo múltiples posibilidades para disfrutar del campo.\n\n📞 ¡No dude en ponerse en contacto con nosotros y venga a visitarla!\n\n💰 📌 Información adicional\n\n⚠ El precio no incluye gastos de compra ni honorarios de agencia.\n\n📑 En cumplimiento de la normativa vigente, se informa que:\n\nHonorarios agencia comprador: 2,5% + IVA (mínimo 3.500€ + IVA)\n\nITP: 7% (tipo general en Andalucía, sujeto a condiciones)\n\nNotaría, Registro y Gestoría: según arancel oficial\n\nEste anuncio no es vinculante y puede contener errores.	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.13+01	\N	2026-12-03 12:36:27.13+01	0	2026-12-03 12:36:27.132+01
idealista:113009333	idealista	113009333	https://www.idealista.com/inmueble/113009333/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a2/ca/cd/1489762081.jpg	Chalet adosado en Campo de la Verdad, Córdoba	Chalet adosado	casa	f	\N	Campo de la Verdad	\N	\N	\N	Campo de la Verdad-Miraflores	{"Campo de la Verdad-Miraflores"}	zona del anuncio	139900	\N	100	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+patio,+garaje,+trastero}	{}	146797	ITP 3,5 %	15000	Se vende casa en la parte alta del Campo de la Verdad, junto al instituto San Álvaro, lista para entrar a vivir.\nCuenta con dos plantas de 97 m2 cada una, más azotea, distribuidas así:\n� Planta baja: cochera, aseo y trastero.\n� Planta superior: tres dormitorios, salón, cocina con salida a un patio y baño completo.\n� Azotea: espacio al aire libre para disfrutar del sol, con otro trastero.\nUna casa para quienes buscan espacio, comodidad y la tranquilidad de tener su propio hogar.\n\nINFORMACIÓN RELEVANTE. Para cumplir con la normativa vigente tenemos a disposición del cliente el Documento Informativo Abreviado (DIA) así como la información mínima solicitada en el artículo 31 de la Ley 12/2023, de 24 de mayo, por el Derecho a la Vivienda. Los precios indicados no tienen caducidad, pero pueden ser alterados sin previo aviso. En caso de venta, el precio corresponde únicamente al inmueble. Los gastos de la compraventa serán según ley (Notaría, Registro de la Propiedad e Impuestos) y no están incluidos en el precio del inmueble reflejado, al igual que no están incluidos los honorarios de la Agencia Inmobiliaria.	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:35:48.272+01	\N	2026-12-03 12:35:48.272+01	0	2026-12-03 12:35:48.283+01
obranuevaencordoba:residencial-alameda-de-azahara	obranuevaencordoba	residencial-alameda-de-azahara	https://obranuevaencordoba.es/promocion/residencial-alameda-de-azahara/	https://obranuevaencordoba.es/wp-content/uploads/2026/08/Alameda-de-Azahara-01.jpg	Residencial Alameda de Azahara	Obra nueva	piso	t	Libre	\N	\N	37.88070520050766	-4.819720746905743	Parque Azahara	{"Parque Azahara"}	coordenadas	186000	t	82.87	2	{2,3,4}	2	\N	\N	\N	incluido	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	208832	IVA 10 % + AJD	0	Descripción Residencial Alameda de Azahara, bienestar diseñado para ti Residencial Alameda de Azahara, una nueva promoción de 102 viviendas con garajes y trasteros, ubicada en una zona residencial consolidada como es el barrio de Parque Azahara, excelentemente conectada gracias a su proximidad a la Ronda de Poniente y muy próxima al Centro Comercial Los Patios de Azahara. Se trata de una exclusiva promoción de baja altura, compuesta por dos plantas más ático, con viviendas de 2, 3 y 4 dormitorios. La urbanización cuenta con jardines y piscina, y destaca por sus excelentes calidades, pensadas para garantizar el confort y el bienestar de toda la familia. El proyecto, diseñado por Castelló Arquitectura, apuesta por un concepto de vivienda pensado para vivir, crecer y disfrutar. Su atractivo diseño exterior se combina con distribuciones funcionales, que incluyen dos baños y una clara separación entre zonas de día y de noche. CONCEDIDA LICENCIA DE OBRAS Magtel: el respaldo de una gran empresa La promoción cuenta con la garantía de MAGTEL, empresa cordobesa con más de 35 años de trayectoria y una sólida experiencia en sectores como la energía, las telecomunicaciones y la construcción. Una compañía que apuesta por la innovación, la sostenibilidad y la diversificación como pilares fundamentales de su crecimiento. VIVIENDAS PARA DISFRUTAR CADA ESPACIO Viviendas muy luminosas y completamente exteriores, sin patios interiores, que ofrecen una sensación de amplitud y bienestar en cada ri	[{"m2": 82.87, "hab": 2, "banos": 2, "garaje": null, "nombre": "ESC1.PRIMERO B", "precio": 186000, "mas_iva": true}, {"m2": 81.3, "hab": 2, "banos": 2, "garaje": null, "nombre": "ESC2.PRIMERO E", "precio": 186000, "mas_iva": true}, {"m2": 106.48, "hab": 3, "banos": 2, "garaje": null, "nombre": "ESC2.PRIMERO A", "precio": 230000, "mas_iva": true}, {"m2": 106.48, "hab": 3, "banos": 2, "garaje": null, "nombre": "ESC2.SEGUNDO A", "precio": 233000, "mas_iva": true}, {"m2": 104.64, "hab": 3, "banos": 2, "garaje": null, "nombre": "ESC2.PRIMERO C", "precio": 234000, "mas_iva": true}, {"m2": 107.23, "hab": 3, "banos": 2, "garaje": null, "nombre": "ESC5.PRIMERO A", "precio": 236000, "mas_iva": true}, {"m2": 103.92, "hab": 3, "banos": 2, "garaje": null, "nombre": "ESC5.SEGUNDO B", "precio": 236000, "mas_iva": true}, {"m2": 103.86, "hab": 3, "banos": 2, "garaje": null, "nombre": "ESC5.ATICO C", "precio": 263000, "mas_iva": true}, {"m2": 102.81, "hab": 3, "banos": 2, "garaje": null, "nombre": "ESC2.ATICO C", "precio": 264000, "mas_iva": true}, {"m2": 121.72, "hab": 4, "banos": 2, "garaje": null, "nombre": "ESC3.PRIMERO A", "precio": 299000, "mas_iva": true}]	activo	2026-12-03 12:21:05.633281+01	2026-12-03 12:36:40.4+01	\N	2026-12-03 12:36:40.4+01	0	\N
obranuevaencordoba:insur-avora	obranuevaencordoba	insur-avora	https://obranuevaencordoba.es/promocion/insur-avora/	https://obranuevaencordoba.es/wp-content/uploads/2026/10/261123-Insur-Avora-destacada.jpg	Insur Avora	Obra nueva	piso	t	Libre	\N	\N	37.879390044125095	-4.820562457669757	Parque Azahara	{"Parque Azahara"}	coordenadas	197000	t	89.62	2	{2,3}	2	\N	\N	\N	incluido	nueva	{+terraza,+garaje,+piscina,+trastero}	{}	221064	IVA 10 % + AJD	0	Descripción Insur Avora es un residencial de 156 viviendas de 1, 2 y 3 dormitorios diseñado para quienes buscan confort, eficiencia y calidad de vida a un paso del centro de Córdoba. Las viviendas cuentan con cocinas amuebladas independientes del salón y han sido diseñadas para ofrecer espacios luminosos, donde cada detalle está pensado para mejorar el día a día. Los interiores cuentan con un diseño muy funcional creando de esta manera espacios amplios y muy versátiles. Además, las viviendas cuentan con acceso a la terraza desde el salón y la cocina, creando un espacio ideal para disfrutar del exterior y aportar mayor amplitud a la vivienda. El proyecto contempla la posibilidad de personalizar aspectos del hogar, como la integración entre cocina y salón, adaptándose así a las preferencias y estilo de vida de cada residente. Zonas comunes para disfrutar en familia Insur Avora está formado por un conjunto cerrado concebido para ofrecer confort y bienestar en el día a día. Sus completas zonas comunes crean un entorno pensado para disfrutar, compartir y desconectar sin salir de casa, donde cada espacio invita a vivir con más calma. Las zonas comunes cuentan con piscina para adultos y niños, gimnasio equipado, zona de coworking, club social y áreas ajardinadas. Un nuevo proyecto diseñado a través de procesos constructivos innovadores El proyecto se ha diseñado mediante procesos constructivos que optimizan la ejecución del residencial, haciéndolo más sostenible y eficiente. Además,	[{"m2": 89.62, "hab": 2, "banos": 2, "garaje": true, "nombre": "P3 1C", "precio": 197000, "mas_iva": true}, {"m2": 90.66, "hab": 2, "banos": 2, "garaje": true, "nombre": "P4 1F", "precio": 199000, "mas_iva": true}, {"m2": 90.66, "hab": 2, "banos": 2, "garaje": true, "nombre": "P4 2F", "precio": 200000, "mas_iva": true}, {"m2": 89.56, "hab": 2, "banos": 2, "garaje": true, "nombre": "P3 2D", "precio": 202000, "mas_iva": true}, {"m2": 111.82, "hab": 3, "banos": 2, "garaje": true, "nombre": "P3 1F", "precio": 239000, "mas_iva": true}, {"m2": 108.32, "hab": 3, "banos": 2, "garaje": true, "nombre": "P3 2E", "precio": 240000, "mas_iva": true}, {"m2": 108.34, "hab": 3, "banos": 2, "garaje": true, "nombre": "P3 1H", "precio": 241000, "mas_iva": true}, {"m2": 111.82, "hab": 3, "banos": 2, "garaje": true, "nombre": "P3 3E", "precio": 242000, "mas_iva": true}]	activo	2026-12-03 12:21:05.633281+01	2026-12-03 12:36:40.402+01	\N	2026-12-03 12:36:40.402+01	0	\N
idealista:108028426	idealista	108028426	https://www.idealista.com/inmueble/108028426/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/30/12/cf/1331645376.jpg	Casa o chalet en Calle Valdeolleros, Valdeolleros - Zumbacón - Camping, Córdoba	Casa o chalet	casa	f	\N	Valdeolleros - Zumbacón - Camping	Calle Valdeolleros	\N	\N	\N	{Valdeolleros,Camping,Zumbacón-Gavilán}	zona del anuncio (varios barrios posibles)	165000	\N	135	2	\N	\N	\N	\N	\N	mencionado	desconocido	{+garaje,+trastero}	{}	178550	ITP 7,0 %	20250	CASA EN VALDOLLEROS\nLa vivienda cuenta con 135 m² construidos y se encuentra para derribar, ofreciendo una excelente oportunidad para construir una nueva casa a medida o desarrollar un nuevo proyecto inmobiliario.\n\nActualmente dispone de dos habitaciones, un baño, garaje privado, trastero y aire acondicionado instalado. Su ubicación en Valdolleros, con todos los servicios cercanos, la convierte en una opción muy interesante para inversión.\n\nCaracterísticas generales:\n135 m²2 Habitaciones1 bañoGaraje privadoTrastero incluidoAire acondicionado instalado\n\nPara más información y concertar una visita, contacte con:\nINMOBILIARIA SÉNECA\n957 958 065\nFINANCIACIÓN: Con un estudio previo gratuito y personalizado.\nINFORMACIÓN IMPORTANTE: Para cumplir con la normativa vigente, tenemos a disposición del cliente Documento de Información Abreviada D. I. A. Los precios indicados no tienen caducidad, pero pueden ser alterados sin previo aviso.\nGASTOS DE LA COMPRA: Según Ley (Notaría, Registro e Impuestos) no incluidos. Los honorarios de la Agencia Inmobiliaria no están incluidos.\nVisita nuestra agencia\n\nNOTA DE INTERÉS: SE RECOMIENDA A LOS INTERESADOS EN ESTA VIVIENDA QUE AL CONTACTAR CON NOSOTROS NOS FACILITEN EL NUMERO DE TELEFONO PARA PODER ATENDERLES DE FORMA RAPIDA Y EFICAZ.	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:35:48.289+01	\N	2026-12-03 12:35:48.289+01	0	2026-12-03 12:35:48.291+01
idealista:112971840	idealista	112971840	https://www.idealista.com/inmueble/112971840/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/a1/ed/a4/1496518112.jpg	Piso en Plaza del Conde de Gavia, 7, Casco Histórico - Corredera - Ribera, Córdoba	Piso	piso	f	\N	Casco Histórico - Corredera - Ribera	Plaza del Conde de Gavia, 7	\N	\N	\N	{"La Magdalena","San Pedro","San Andrés-San Pablo","San Francisco-Ribera",Ribera}	zona del anuncio (varios barrios posibles)	178900	\N	83	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+patio,+garaje,+trastero,+reformado}	{}	193423	ITP 7,0 %	12450	BONITO PISO CON PATIO EN PLAZA CONDE DE GAVIA, PLENO CASCO HISTÓRICO DE CÓRDOBA. ¡LISTO PARA ENTRAR A VIVIR!\n83 m2 | 3 dormitorios | 1 baño | Patio privado | Garaje y trastero en alquiler\n\nSi buscas vivir en pleno corazón de Córdoba, en un entorno lleno de historia y encanto, esta vivienda puede ser lo que estás buscando.\n\nSituada en Plaza Conde de Gavia, junto a la emblemática Basílica de San Pedro y la Facultad de Derecho, disfruta de una ubicación privilegiada, rodeada de comercios, supermercados, colegios, universidades y todo tipo de servicios.\n\nLa vivienda, en planta baja, cuenta con 83 m2 construidos, distribuidos en amplio salón-comedor exterior, tres dormitorios (uno doble y dos individuales), baño completo con placa de ducha y cocina totalmente amueblada y equipada con salida a un agradable patio privado.\n\nEstá lista para entrar a vivir y dispone de cocina, patio, fontanería y electricidad reformadas. Cuenta además con aire acondicionado en el salón, ventiladores de techo en salón y dormitorios y termo eléctrico de 80 litros.\n\nForma parte de una comunidad tranquila de solo 10 vecinos, con un bonito patio comunitario de estilo andaluz. El edificio dispone de azotea transitable con tendederos.\n\nComo valor añadido, posibilidad de continuar con el alquiler de una plaza de garaje y un trastero en las inmediaciones.\n\nGastos: Comunidad: 75 €/mes (agua incluida). IBI: 95,25 €.\n\n¡Una magnífica oportunidad para disfrutar de una vivienda cómoda, con patio propio y en una de las zonas con más encanto de Córdoba! En cumplimiento de las obligaciones de información previstas en la Ley 10/2025, de 28 de diciembre, de servicios de atención a la clientela y transparencia, así como en la normativa sectorial vigente, el precio indicado no incluye los gastos e impuestos inherentes a la adquisición, los cuales se desglosan estimados o con posibilidad de calcularlos a continuación; los gastos más ajustados serán dados en el documento ficha informativa en segundas o ulteriores transmisiones de vivienda, en la visita a inmuebles, o antes.\n*Gastos de Notaría: La Minuta se calculará según al arancel notarial oficial: Anexo I, del Real Decreto 1426/1989, de 17 de noviembre. Enlace: de Registro de la Propiedad: La inscripción se facturará según el arancel oficial: ANEXO I,del Real Decreto 1427/1989, de 17 de noviembre. Igual enlace anterior\n*Gastos de Gestión (Gestoría): Los honorarios por la tramitación administrativa, liquidación de impuestos e inscripción registral ascienden de forma estimativa a [363 € aprox.] (IVA incluido), aunque depende de cada caso, y su dificultad.\n*Honorarios Agencia del Vendedor: incluidos en el PVP.\n*Honorarios Agencia del comprador: La agencia prestará los servicios de información, asesoramiento y acompañamiento previstos en el Encargo de Servicios y en el documento ficha informativa en segundas o ulteriores transmisiones de vivienda. Si solicita servicios adicionales o personalizados, sus honorarios serán informados previamente, de forma individualizada y por escrito, conforme a la libertad de pactos y a la normativa vigente.\n*Si necesita Financiación, su banco le informará.\n*Impuesto sobre Transmisiones Patrimoniales (ITP): Se aplicará el tipo impositivo vigente en\nAndalucía (generalmente el 7%, sin perjuicio de tipos reducidos del 6%. 3,5%, etc, aplicables según las circunstancias personales del comprador o las características del inmueble). El impuesto se devenga sobre el superior entre: 1.- Valor de Referencia de Catastro; y 2.- Precio de venta. Puede calcular su situación personal en el portal oficial de la A.T. de Andalucía.\nenlace.	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:35:48.301+01	\N	2026-12-03 12:35:48.301+01	0	2026-12-03 12:35:48.303+01
idealista:110677758	idealista	110677758	https://www.idealista.com/inmueble/110677758/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/76/e8/57/1412102097.jpg	Piso en La Viñuela, Córdoba	Piso	piso	f	\N	La Viñuela	\N	\N	\N	Viñuela-Rescatado	{Viñuela-Rescatado}	zona del anuncio	153500	\N	100	3	\N	\N	1ª planta exterior sin ascensor	1	0	mencionado	reformado	{+reformado,+garaje,+trastero}	{}	166245	ITP 7,0 %	0	Ref. 28048 Zona Viñuela-Jesus Rescatado. Piso exterior REFORMADO con TRASTERO incluido en el precio y cochera opcional en calle cercana, primera planta en bloque sin ascensor, 100m2 construidos, 3 dormitorios, 1 baño, 2 armarios empotrados, cocina amueblada, climatizacion central, cierres de aluminio y suelo de gres. Precio: 153.500€.	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:35:48.313+01	\N	2026-12-03 12:35:48.313+01	0	2026-12-03 12:35:48.315+01
idealista:108842841	idealista	108842841	https://www.idealista.com/inmueble/108842841/	https://img4.idealista.com/blur/480_360_mq/0/id.pro.es.image.master/e5/04/25/1356729435.jpg	Casa o chalet en El Higuerón, Córdoba	Casa o chalet	casa	f	\N	El Higuerón	\N	\N	\N	El Higuerón	{"El Higuerón"}	zona del anuncio	105000	\N	84	3	\N	\N	\N	\N	\N	mencionado	desconocido	{+garaje,+patio,+terraza}	{}	110675	ITP 3,5 %	12600	Oportunidad. Casa en una planta, con garaje y jardín anejo en Carretera Palma del Río. Captación en exclusiva. Atención inversores o familias, magnífica oportunidad para adquirir está estupenda casa como segunda residencia, o inversión para alquiler. La vivienda dispone de una sola planta, en muy buen estado de conservación, con amplio patio de unos 15m, y gran azotea perfecta pata habilitar zona de terraza y pérgola. Además, cuenta con un garaje cerrado, y un jardín de 385m anejo, que se encuentra junto a la casa, todo incluido en el precio. Consta de recibidor, tres dormitorios dobles, salón con salida al patio, otra habitación para uso de invitados, cocina amueblada, cuarto lavadero y un amplio baño completo. Climatizada con 2 splits, ventanas de aluminio, suelo de cerámica y porcelánico en patio. El terreno anejo de 385m cuenta con pozo legalizado con bomba extractora y árboles frutales. Para ampliar información o concertar una visita contacte en el 6.9. 3.2. 4.6. 3.4. 1. o envíe un correo con sus datos y le atenderemos lo antes posible.	\N	activo	2026-12-03 12:15:11.211586+01	2026-12-03 12:35:48.317+01	\N	2026-12-03 12:35:48.317+01	0	2026-12-03 12:35:48.319+01
fotocasa:191505496	fotocasa	191505496	https://www.fotocasa.es/es/comprar/vivienda/cordoba-capital/parking-terraza-trastero-ascensor/191505496/d	https://static.fotocasa.es/images/ads/01bd02e2-e49d-4270-8834-b8cba91e934f?rule=web_412x257	Flat en Poniente-Norte - Miralbaida - Parque Azahara	Flat	piso	f	\N	Poniente-Norte - Miralbaida - Parque Azahara	\N	37.8871005753169	-4.813634093283368	Huerta de Santa Isabel Oeste	{"Huerta de Santa Isabel Oeste"}	coordenadas	138500	\N	130	3	\N	2	\N	\N	1	incluido	buena	{+terraza,+garaje,+trastero}	{}	145348	ITP 3,5 %	10400	En Miralbaida, en la zona de Poniente Norte, te espera una vivienda amplia y luminosa, en un barrio de ambiente familiar y cotidiano. Rodeado de parques y zonas verdes, este entorno ofrece la tranquilidad de un barrio consolidado y la cercanía a colegios, comercios y otros servicios. Además, cuenta con buenas comunicaciones con el resto de Córdoba y tiene la sierra cordobesa muy cerca.\n\nLa vivienda forma parte de una urbanización con jardines y cuenta con 97 m2 construidos. Su distribución separa cómodamente la zona de día de la zona de descanso.\n\nAl entrar, un pasillo distribuidor en forma de L organiza los espacios. El salón-comedor, amplio y acogedor, tiene salida a una terraza techada con vistas a los jardines de la urbanización y a la calle Barítono. Un espacio agradable para tomar un café, leer o disfrutar del aire libre.\n\nLa zona de descanso dispone de tres dormitorios, dos de ellos con armarios empotrados y vistas despejadas a los jardines. La vivienda cuenta también con dos baños completos, uno junto al dormitorio principal. La cocina es amplia y tiene un práctico cuarto lavadero independiente.\n\nAdemás, incluye en el precio una plaza de garaje de 10 m2 y un trastero de 3 m2, dos extras muy prácticos para el día a día.\n\nUna vivienda con espacio para toda la familia, zonas verdes alrededor y servicios a mano. Ven a conocerla y descubre todo lo que puede ofrecerte.\n\nHonorarios de intermediación: 3.200 € + IVA, no incluidos en el precio de venta. La parte obligada al pago y las condiciones del servicio se informarán antes de formalizar cualquier compromiso.\n\nInformación legal: el Documento Informativo Abreviado (DIA) está a disposición de las personas interesadas. También podrá solicitarse la información mínima sobre la vivienda y las condiciones de la operación prevista en el artículo 31 de la Ley 12/2023, de 24 de mayo. La información del anuncio es orientativa; el precio puede modificarse sin previo aviso. Los gastos e impuestos derivados de la compraventa —como notaría, Registro de la Propiedad e impuestos— no están incluidos y se abonarán conforme a la legislación vigente. Ley 12/2023, artículo 31, Decreto 218/2005 de Andalucía.\n\nMás información o visitas — Vivir Córdoba\nTel.: 624 141 143\nCorreo: vivircordobainmobiliaria@gmail.com\nWeb: www.vivircordoba.com	\N	activo	2026-12-03 12:20:29.755273+01	2026-12-03 12:36:27.114+01	\N	2026-12-03 12:36:27.114+01	0	2026-12-03 12:36:27.116+01
obranuevaencordoba:edificio-conecta	obranuevaencordoba	edificio-conecta	https://obranuevaencordoba.es/promocion/edificio-conecta/	https://obranuevaencordoba.es/wp-content/uploads/2026/09/Edificio-Conecta-01.jpg	Edificio Conecta	Obra nueva	piso	t	VPO	\N	\N	37.87914088381128	-4.819447661428849	Parque Azahara	{"Parque Azahara"}	coordenadas	171000	t	79.23	2	{2,3}	2	\N	\N	\N	incluido	nueva	{vpo,cooperativa,+terraza,+garaje,+piscina,+trastero}	{vpo,cooperativa}	192152	IVA 10 % + AJD	0	Descripción Edificio Conecta es una promoción, de 41 Viviendas con garaje y trastero, de Protección Oficial en régimen de cooperativa, que combina diseño contemporáneo, funcionalidad y eficiencia. Una oportunidad para acceder a un hogar moderno en una zona en expansión, bien conectada y con alto potencial en Córdoba. Esta ubicación permite disfrutar de algo cada vez más difícil en la ciudad: espacio, tranquilidad y la cercanía de zonas verdes donde desconectar, sin dejar de tener todo lo que necesitas a pocos minutos de casa. Viviendas protegidas en régimen de vivienda de precio limitado, optimizadas para tu primera residencia. Diseño urbano pensado para tu comodidad. Construcción eficiente, con distribución práctica y accesos cómodos para todos, distribución funcional orientada a maximizar iluminación y ventilación natural. Viviendas con calidades que garantizan confort y practicidad, ambientes de alta calidad y diseño, con terrazas prácticas que garantizan la luz natural y el confort. Planos y precios de Edificio Conecta ViviendaDormitoriosBañosSup. construida m²Sup. terraza m²Precio desdeAparcamiento y trasteroPlano ESC2. 2º C2279.233.50171.000 € + IVASíVer plano ESC2. 3º B2284.556.30183.600 € + IVASíVer plano ESC1. 1º A32104.486.45212.600 € + IVASíVer plano ESC1. 2º C32104.907.15213.900 € + IVASíVer plano ESC1. 3º B32105.626.60214.100 € + IVASíVer plano ESC2. 3º D32104.446.30218.200 € + IVASíVer plano Incluye una plaza de aparcamiento y trastero. A los precios anunciados 	[{"m2": 79.23, "hab": 2, "banos": 2, "garaje": true, "nombre": "ESC2. 2º C", "precio": 171000, "mas_iva": true}, {"m2": 84.55, "hab": 2, "banos": 2, "garaje": true, "nombre": "ESC2. 3º B", "precio": 183600, "mas_iva": true}, {"m2": 104.48, "hab": 3, "banos": 2, "garaje": true, "nombre": "ESC1. 1º A", "precio": 212600, "mas_iva": true}, {"m2": 104.9, "hab": 3, "banos": 2, "garaje": true, "nombre": "ESC1. 2º C", "precio": 213900, "mas_iva": true}, {"m2": 105.62, "hab": 3, "banos": 2, "garaje": true, "nombre": "ESC1. 3º B", "precio": 214100, "mas_iva": true}, {"m2": 104.44, "hab": 3, "banos": 2, "garaje": true, "nombre": "ESC2. 3º D", "precio": 218200, "mas_iva": true}]	activo	2026-12-03 12:21:05.633281+01	2026-12-03 12:36:40.398+01	\N	2026-12-03 12:36:40.398+01	0	\N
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
\.


--
-- Data for Name: duplicado; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.duplicado (id, usuario_id, a, b, motivo, estado, creado) FROM stdin;
1	1	fotocasa:190956687	idealista:112610892	Parque Azahara · 2 dorm. · 83 y 82 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01
2	1	fotocasa:190956687	idealista:112607562	Parque Azahara · 2 dorm. · 83 y 83 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01
7	1	fotocasa:190956687	obranuevaencordoba:residencial-alameda-de-azahara	Parque Azahara · 2 dorm. · 83 y 83 m² · 186000 y 186000 €	rechazado	2026-12-03 12:21:05.649921+01
3	1	fotocasa:190956331	idealista:112610892	Parque Azahara · 2 dorm. · 82 y 82 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01
4	1	fotocasa:190956331	idealista:112607562	Parque Azahara · 2 dorm. · 82 y 83 m² · 186000 y 186000 €	rechazado	2026-12-03 12:20:29.778581+01
8	1	fotocasa:190956331	obranuevaencordoba:residencial-alameda-de-azahara	Parque Azahara · 2 dorm. · 83 y 82 m² · 186000 y 186000 €	rechazado	2026-12-03 12:21:05.649921+01
5	1	idealista:112610892	obranuevaencordoba:residencial-alameda-de-azahara	Parque Azahara · 2 dorm. · 83 y 82 m² · 186000 y 186000 €	rechazado	2026-12-03 12:21:05.649921+01
6	1	idealista:112607562	obranuevaencordoba:residencial-alameda-de-azahara	Parque Azahara · 2 dorm. · 83 y 83 m² · 186000 y 186000 €	rechazado	2026-12-03 12:21:05.649921+01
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
\.


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE SET; Schema: drizzle; Owner: -
--

SELECT pg_catalog.setval('drizzle.__drizzle_migrations_id_seq', 2, true);


--
-- Name: analisis_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.analisis_id_seq', 1, false);


--
-- Name: cambio_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cambio_id_seq', 23, true);


--
-- Name: duplicado_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.duplicado_id_seq', 8, true);


--
-- Name: escaneo_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.escaneo_id_seq', 7, true);


--
-- Name: usuario_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.usuario_id_seq', 1, true);


--
-- Name: vivienda_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.vivienda_id_seq', 23, true);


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



