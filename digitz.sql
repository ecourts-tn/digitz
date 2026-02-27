--
-- PostgreSQL database dump
--

\restrict y15eMtft2E5g943nXZRlSEpV7vpbWZXEcu0FHo296ewhwBAQdBtLQjkAAWfOMZ0

-- Dumped from database version 14.20 (Ubuntu 14.20-0ubuntu0.22.04.1)
-- Dumped by pg_dump version 14.20 (Ubuntu 14.20-0ubuntu0.22.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: access_action; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.access_action AS ENUM (
    'view',
    'download',
    'print',
    'share'
);


ALTER TYPE public.access_action OWNER TO postgres;

--
-- Name: access_level_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.access_level_type AS ENUM (
    'public',
    'department',
    'confidential'
);


ALTER TYPE public.access_level_type OWNER TO postgres;

--
-- Name: document_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.document_status AS ENUM (
    'active',
    'archived',
    'deleted'
);


ALTER TYPE public.document_status OWNER TO postgres;

--
-- Name: workflow_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.workflow_status AS ENUM (
    'pending',
    'approved',
    'rejected',
    'completed'
);


ALTER TYPE public.workflow_status OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: departments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.departments (
    id integer NOT NULL,
    name character varying NOT NULL
);


ALTER TABLE public.departments OWNER TO postgres;

--
-- Name: departments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.departments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.departments_id_seq OWNER TO postgres;

--
-- Name: departments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.departments_id_seq OWNED BY public.departments.id;


--
-- Name: document_access_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.document_access_logs (
    id integer NOT NULL,
    document_id integer NOT NULL,
    user_id integer,
    action public.access_action,
    ip_address character varying(45),
    user_agent text,
    access_time timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    created_at timestamp without time zone,
    updated_at timestamp without time zone
);


ALTER TABLE public.document_access_logs OWNER TO postgres;

--
-- Name: document_access_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.document_access_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.document_access_logs_id_seq OWNER TO postgres;

--
-- Name: document_access_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.document_access_logs_id_seq OWNED BY public.document_access_logs.id;


--
-- Name: document_categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.document_categories (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    slug character varying(100) NOT NULL,
    parent_id integer,
    description text,
    icon character varying(50),
    color character varying(20),
    deleted_at timestamp without time zone
);


ALTER TABLE public.document_categories OWNER TO postgres;

--
-- Name: document_categories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.document_categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.document_categories_id_seq OWNER TO postgres;

--
-- Name: document_categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.document_categories_id_seq OWNED BY public.document_categories.id;


--
-- Name: document_versions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.document_versions (
    id integer NOT NULL,
    document_id integer NOT NULL,
    version_number integer NOT NULL,
    file_name character varying(255),
    file_path character varying(500),
    changes text,
    updated_by integer,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.document_versions OWNER TO postgres;

--
-- Name: document_versions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.document_versions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.document_versions_id_seq OWNER TO postgres;

--
-- Name: document_versions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.document_versions_id_seq OWNED BY public.document_versions.id;


--
-- Name: document_workflows; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.document_workflows (
    id integer NOT NULL,
    document_id integer NOT NULL,
    step integer NOT NULL,
    action character varying(100),
    assigned_to integer,
    status public.workflow_status DEFAULT 'pending'::public.workflow_status,
    comments text,
    deadline date,
    completed_at timestamp without time zone
);


ALTER TABLE public.document_workflows OWNER TO postgres;

--
-- Name: document_workflows_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.document_workflows_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.document_workflows_id_seq OWNER TO postgres;

--
-- Name: document_workflows_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.document_workflows_id_seq OWNED BY public.document_workflows.id;


--
-- Name: documents; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.documents (
    id integer NOT NULL,
    document_number character varying(50) NOT NULL,
    title character varying(255) NOT NULL,
    description text,
    category_id integer,
    department_id integer,
    file_name character varying(255),
    file_path character varying(500),
    file_size integer,
    file_type character varying(50),
    uploaded_by integer,
    upload_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    expiry_date date,
    status public.document_status DEFAULT 'active'::public.document_status,
    access_level public.access_level_type DEFAULT 'department'::public.access_level_type,
    version integer DEFAULT 1,
    parent_document_id integer,
    tags text,
    metadata jsonb,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    deleted_at timestamp without time zone,
    sub_category_id smallint
);


ALTER TABLE public.documents OWNER TO postgres;

--
-- Name: documents_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.documents_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.documents_id_seq OWNER TO postgres;

--
-- Name: documents_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.documents_id_seq OWNED BY public.documents.id;


--
-- Name: mst_complex; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mst_complex (
    complex_code character varying(10) NOT NULL,
    complex_name character varying(255) NOT NULL,
    complex_lname character varying(255),
    judicial_taluk_name character varying(255),
    judicial_taluk_lname character varying(255),
    revenue_taluk_lname character varying(255),
    display boolean NOT NULL,
    created_at timestamp with time zone NOT NULL,
    last_modified timestamp with time zone NOT NULL,
    district character varying(5) NOT NULL
);


ALTER TABLE public.mst_complex OWNER TO postgres;

--
-- Name: mst_court; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mst_court (
    court_code character varying(10) NOT NULL,
    court_name character varying(255) NOT NULL,
    court_lname character varying(255),
    designation_name character varying(255),
    designation_lname character varying(255),
    judicial_taluk_name character varying(255),
    judicial_taluk_lname character varying(255),
    bail_filing boolean NOT NULL,
    display boolean NOT NULL,
    created_at timestamp with time zone NOT NULL,
    last_modified timestamp with time zone NOT NULL,
    complex character varying(10) NOT NULL,
    district character varying(5) NOT NULL,
    establishment character varying(10)
);


ALTER TABLE public.mst_court OWNER TO postgres;

--
-- Name: mst_district; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mst_district (
    district_code character varying(5) NOT NULL,
    district_name character varying(100) NOT NULL,
    district_lname character varying(100),
    district_sname character varying(3) NOT NULL,
    display boolean NOT NULL,
    created_at timestamp with time zone NOT NULL,
    last_modified timestamp with time zone NOT NULL,
    state_code_id character varying(5) NOT NULL
);


ALTER TABLE public.mst_district OWNER TO postgres;

--
-- Name: mst_establishment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mst_establishment (
    establishment_code character varying(10) NOT NULL,
    establishment_name character varying(255) NOT NULL,
    establishment_lname character varying(255),
    bail_filing boolean NOT NULL,
    cri_fil_num integer NOT NULL,
    display boolean NOT NULL,
    created_at timestamp with time zone NOT NULL,
    last_modified timestamp with time zone NOT NULL,
    complex character varying(10) NOT NULL,
    district character varying(5) NOT NULL
);


ALTER TABLE public.mst_establishment OWNER TO postgres;

--
-- Name: mst_section; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mst_section (
    id integer NOT NULL,
    section_name character varying(50) NOT NULL,
    district character varying NOT NULL,
    establishment character varying NOT NULL,
    court character varying NOT NULL
);


ALTER TABLE public.mst_section OWNER TO postgres;

--
-- Name: mst_section_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.mst_section_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.mst_section_id_seq OWNER TO postgres;

--
-- Name: mst_section_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.mst_section_id_seq OWNED BY public.mst_section.id;


--
-- Name: mst_state; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mst_state (
    state_code character varying(5) NOT NULL,
    state_name character varying(100) NOT NULL,
    state_lname character varying(100),
    state_sname character varying(3) NOT NULL,
    display boolean NOT NULL,
    created_at timestamp with time zone NOT NULL,
    last_modified timestamp with time zone NOT NULL
);


ALTER TABLE public.mst_state OWNER TO postgres;

--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id integer NOT NULL,
    username character varying(50) NOT NULL,
    password character varying(255),
    first_name character varying(100),
    last_name character varying(100),
    email character varying(50),
    mobile character varying(10),
    district character varying,
    establishment character varying,
    court character varying,
    last_login timestamp without time zone,
    is_active boolean,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    role character varying(20)
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.users_id_seq OWNER TO postgres;

--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: departments id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.departments ALTER COLUMN id SET DEFAULT nextval('public.departments_id_seq'::regclass);


--
-- Name: document_access_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_access_logs ALTER COLUMN id SET DEFAULT nextval('public.document_access_logs_id_seq'::regclass);


--
-- Name: document_categories id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_categories ALTER COLUMN id SET DEFAULT nextval('public.document_categories_id_seq'::regclass);


--
-- Name: document_versions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_versions ALTER COLUMN id SET DEFAULT nextval('public.document_versions_id_seq'::regclass);


--
-- Name: document_workflows id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_workflows ALTER COLUMN id SET DEFAULT nextval('public.document_workflows_id_seq'::regclass);


--
-- Name: documents id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documents ALTER COLUMN id SET DEFAULT nextval('public.documents_id_seq'::regclass);


--
-- Name: mst_section id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_section ALTER COLUMN id SET DEFAULT nextval('public.mst_section_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: departments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.departments (id, name) FROM stdin;
1	test dept
\.


--
-- Data for Name: document_access_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.document_access_logs (id, document_id, user_id, action, ip_address, user_agent, access_time, created_at, updated_at) FROM stdin;
1	7	1	download	127.0.0.1	Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:147.0) Gecko/20100101 Firefox/147.0	2026-02-11 06:11:51	2026-02-11 06:11:51	2026-02-11 06:11:51
2	7	1	view	127.0.0.1	Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:147.0) Gecko/20100101 Firefox/147.0	2026-02-11 06:13:30	2026-02-11 06:13:30	2026-02-11 06:13:30
3	7	1	view	127.0.0.1	Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:147.0) Gecko/20100101 Firefox/147.0	2026-02-11 06:19:47	2026-02-11 06:19:47	2026-02-11 06:19:47
4	7	1	view	127.0.0.1	Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:147.0) Gecko/20100101 Firefox/147.0	2026-02-23 12:09:22	2026-02-23 12:09:22	2026-02-23 12:09:22
5	7	1	download	127.0.0.1	Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:147.0) Gecko/20100101 Firefox/147.0	2026-02-23 12:09:27	2026-02-23 12:09:27	2026-02-23 12:09:27
6	7	1	view	127.0.0.1	Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:147.0) Gecko/20100101 Firefox/147.0	2026-02-23 12:10:29	2026-02-23 12:10:29	2026-02-23 12:10:29
7	7	1	download	127.0.0.1	Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:147.0) Gecko/20100101 Firefox/147.0	2026-02-24 05:30:44	2026-02-24 05:30:44	2026-02-24 05:30:44
8	7	1	download	127.0.0.1	Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:147.0) Gecko/20100101 Firefox/147.0	2026-02-24 06:09:16	2026-02-24 06:09:16	2026-02-24 06:09:16
\.


--
-- Data for Name: document_categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.document_categories (id, name, slug, parent_id, description, icon, color, deleted_at) FROM stdin;
1	Government Orders	government-orders	\N	Official government orders and circulars	fas fa-file-alt	#2c3e50	\N
2	Department Letters	department-letters	\N	Inter-departmental correspondence	fas fa-envelope	#3498db	\N
3	High Court ROC	high-court-roc	\N	High Court Registrar Office Communications	fas fa-landmark	#e74c3c	\N
4	Administrative Circulars	administrative-circulars	\N	Administrative notifications and circulars	fas fa-bullhorn	#f39c12	\N
5	Financial Documents	financial-documents	\N	Budget, accounts, and financial records	fas fa-file-invoice-dollar	#27ae60	\N
6	Appointment Orders	appointment-orders	1	Staff appointment and transfer orders	fas fa-user-tie	#34495e	\N
7	Promotion Orders	promotion-orders	1	Promotion and seniority orders	fas fa-level-up-alt	#2c3e50	\N
8	Posting Orders	posting-orders	1	Posting and transfer orders	fas fa-exchange-alt	#7f8c8d	\N
9	Service Rules	service-rules	1	Service rules and regulations	fas fa-book	#95a5a6	\N
10	Pay Commission Orders	pay-commission-orders	1	Pay scale and allowance orders	fas fa-money-check-alt	#ecf0f1	\N
11	Disciplinary Actions	disciplinary-actions	1	Disciplinary proceedings and penalties	fas fa-exclamation-circle	#e74c3c	\N
12	Retirement Orders	retirement-orders	1	Retirement and superannuation orders	fas fa-user-clock	#3498db	\N
13	Leave Rules	leave-rules	1	Leave rules and sanction orders	fas fa-calendar-alt	#2ecc71	\N
14	Correspondence with Govt.	correspondence-govt	2	Letters to/from government departments	fas fa-inbox	#2980b9	\N
15	Internal Memos	internal-memos	2	Internal office memorandums	fas fa-sticky-note	#3498db	\N
16	Reminder Letters	reminder-letters	2	Follow-up and reminder correspondence	fas fa-bell	#f1c40f	\N
17	Acknowledgement Letters	acknowledgement-letters	2	Receipt acknowledgements	fas fa-check-circle	#2ecc71	\N
18	Complaint Letters	complaint-letters	2	Public and staff complaints	fas fa-exclamation-triangle	#e74c3c	\N
19	Recommendation Letters	recommendation-letters	2	Recommendations and references	fas fa-thumbs-up	#9b59b6	\N
20	Information Requests	information-requests	2	RTI and information requests	fas fa-question-circle	#1abc9c	\N
21	Coordination Letters	coordination-letters	2	Inter-department coordination	fas fa-handshake	#e67e22	\N
22	Case Allocation Orders	case-allocation-orders	3	Case distribution among benches	fas fa-gavel	#c0392b	\N
23	Judicial Notifications	judicial-notifications	3	Court notifications and announcements	fas fa-bullhorn	#e74c3c	\N
24	Practice Directions	practice-directions	3	Court practice and procedure directions	fas fa-directions	#d35400	\N
25	Rules Committee Orders	rules-committee-orders	3	Rules and procedure amendments	fas fa-clipboard-list	#a93226	\N
26	Registry Circulars	registry-circulars	3	Registry office circulars	fas fa-file-contract	#922b21	\N
27	Cause Lists	cause-lists	3	Daily and weekly cause lists	fas fa-list-ol	#7b241c	\N
28	Judgment Copies	judgment-copies	3	Certified judgment copies	fas fa-file-signature	#641e16	\N
29	Judicial Appointments	judicial-appointments	3	Appointment of judges and judicial officers	fas fa-user-gavel	#2c3e50	\N
30	Court Holidays	court-holidays	3	Court holiday notifications	fas fa-calendar-times	#f39c12	\N
31	Case Transfer Orders	case-transfer-orders	3	Transfer of cases between courts	fas fa-exchange-alt	#3498db	\N
32	Office Timing Circulars	office-timing-circulars	4	Office hours and timing notifications	fas fa-clock	#f39c12	\N
33	Security Circulars	security-circulars	4	Security protocols and guidelines	fas fa-shield-alt	#2c3e50	\N
34	IT Policy Circulars	it-policy-circulars	4	IT and computer usage policies	fas fa-laptop-code	#3498db	\N
35	Visitor Management	visitor-management	4	Visitor entry and management rules	fas fa-user-friends	#9b59b6	\N
36	Record Management	record-management	4	Record keeping and maintenance	fas fa-archive	#e67e22	\N
37	Library Rules	library-rules	4	Library and reading room rules	fas fa-book-reader	#1abc9c	\N
38	Vehicle Usage	vehicle-usage	4	Official vehicle usage policies	fas fa-car	#e74c3c	\N
39	Maintenance Orders	maintenance-orders	4	Building and equipment maintenance	fas fa-tools	#95a5a6	\N
40	Budget Allocations	budget-allocations	5	Annual budget and allocations	fas fa-coins	#27ae60	\N
41	Expenditure Statements	expenditure-statements	5	Monthly expenditure reports	fas fa-file-invoice	#229954	\N
42	Salary Bills	salary-bills	5	Salary and wage bills	fas fa-money-bill-wave	#52be80	\N
43	TA/DA Bills	ta-da-bills	5	Travel and daily allowance claims	fas fa-plane	#58d68d	\N
44	Contingency Bills	contingency-bills	5	Contingency expenditure bills	fas fa-receipt	#82e0aa	\N
45	Audit Reports	audit-reports	5	Internal and external audit reports	fas fa-search-dollar	#145a32	\N
46	Grant Sanctions	grant-sanctions	5	Grants and fund sanctions	fas fa-hand-holding-usd	#196f3d	\N
47	Bank Correspondence	bank-correspondence	5	Bank statements and correspondence	fas fa-university	#0e6655	\N
\.


--
-- Data for Name: document_versions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.document_versions (id, document_id, version_number, file_name, file_path, changes, updated_by, updated_at) FROM stdin;
\.


--
-- Data for Name: document_workflows; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.document_workflows (id, document_id, step, action, assigned_to, status, comments, deadline, completed_at) FROM stdin;
\.


--
-- Data for Name: documents; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.documents (id, document_number, title, description, category_id, department_id, file_name, file_path, file_size, file_type, uploaded_by, upload_date, expiry_date, status, access_level, version, parent_document_id, tags, metadata, created_at, updated_at, deleted_at, sub_category_id) FROM stdin;
3	DOC-20260202-5438	Aims and Objectives		1	1	1768203050_ee941beea81361a43ae0.pdf	/var/www/html/digitz/writable/uploads/documents/2026/02/1770016983_3d672f7302c7c354a810.pdf	1077523	pdf	1	2026-02-02 07:23:03	2026-02-02	active	department	1	\N		{"ocr_text": "“Standard Operating Procedure for Judicial Officers Presiding over \\nFTSCs” \\nDepartment of Justice \\n \\n \\n \\n \\n \\n \\n \\n \\n \\n \\n \\nSubmitted By \\n \\nMr. Vijay Chandra, Registrar (Admin) \\n(Principal District & Session’s Judge) \\n \\nDr. Sonam Jain \\nAssistant Professor \\n \\n \\n \\n \\n \\n \\n \\n \\nNATIONAL JUDICIAL ACADEMY INDIA \\n2506358/2025/J-II Section\\n1\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nSTANDARD OPERATING PROCEDURES FOR JUDICIAL OFFICERS \\nPRESIDING OVER FTSCs \\n \\nThe strengthening of Fast Track Special Courts (FTSCs) dealing with cases relating to rape and \\nthose registered under the Protection of Children from Sexual Offences (POCSO) Act, 2012 is of \\nparamount importance today. After due deliberations over the subject matter, consultation with \\nJudges of Fast Track Special Courts, and following the directions laid down over a catena of \\ndecisions of the Supreme Court, several procedural limitations have come to light. The best \\npractices adopted by courts in India and abroad have also been analyzed. In this backdrop, the \\nfollowing procedures may be adopted by Judicial Officers of the Special Courts to ensure a smooth, \\nprompt and seamless prosecution in cases of sexual offences against children. \\n \\n1.  Jurisdiction and Cognizance \\ni. Sexual offences involving children shall be tried in Special Courts designated as Courts \\nof Sessions [POCSO Act, Sections 28(1), 33(9)]. \\nii. The Special Court shall take cognizance of offences promptly upon receipt of complaint \\nor chargesheet [POCSO Section 33(1)]. \\niii. Chargesheet should ideally be filed within 2 months to avoid trial delays [Bharatiya \\nNagrik Suraksha Sanhita, Section 193(2)]. \\niv. Sexual offences committed by minors shall be referred to Juvenile Justice Board \\n[POCSO Section 34(1)]. \\nv. The court shall determine and record the victim or accused’s age if in doubt by referring \\nto school records, birth certificates, or ossification tests [POCSO Section 34(2)]. \\nvi. While trying POCSO offences, the Special Court may try other offences the accused is \\ncharged with at the same trial [POCSO Section 28(2)]. \\nFurthermore, when two special laws with overriding clauses conflict, the law enacted later or the \\nmore specific one will generally prevail. Yakub Abdul Razak Memon v. State of Maharashtra \\nclarifies that when two special statutes both contain overriding clauses; courts must balance \\nlegislative intent and apply principles such as the latter Act prevailing over the earlier one and \\nspecificity overriding generality. Likewise, in Solidaire India Ltd. v. Fairgrowth Financial \\n2506358/2025/J-II Section\\n2\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nServices, the Supreme Court held that when both statutes contain non obstante clauses, the later \\nenactment is intended to prevail unless stated otherwise by the legislature. \\nThe stance of High Courts on this issue has been consistent as well, as seen in Pramod Yadav v. \\nState of MP, where the MP High Court decided that in cases involving composite offences under \\nthe SC/ST Act and POCSO Act, the Special Court under POCSO has exclusive jurisdiction and its \\nprovisions prevail. This has similarly been the case for the High Courts of Bombay, Chhattisgarh, \\nPatna, Andhra Pradesh, Allahabad, and Gujarat. \\nAs an illustration, the chart, Figure 1, below illustrates the distribution of functional Fast Track \\nSpecial Courts (FTSCs), including exclusive POCSO (e-POCSO) courts, across various States and \\nUnion Territories in India. Certain large states and regions have notably higher numbers of such \\ncourts, underscoring the variation in infrastructure and resources tailored to regional case volumes, \\nwhich is why timing is crucial in these cases. \\nFigure 1 \\n \\n \\n0\\n50\\n100\\n150\\n200\\n250\\nFunctional Fast Track Special Courts, including \\nexclusive POCSO Courts\\n2506358/2025/J-II Section\\n3\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\n2. Preparation and Case Management \\ni. A detailed case calendar must be prepared after framing charges as per Section 253 \\nBNSS specifying examination-in-chief, cross-examination, and re-examination dates \\nfor all witnesses, scheduling testimony of witnesses on the same subject-matter \\nproximately. \\nii. The request for a deferral under Section 254(3) BNSS must preferably be made before \\ncase calendar preparation and only allowed for sufficient reasons justifying the deferral \\nof cross-examination of each witness. The courts must then specify a proximate date \\nfor the same. \\niii. Strict adherence to the case calendar shall be made mandatory by the court unless \\nexceptional circumstances arise, documented in the order sheet. \\niv. The trial should proceed on a day-to-day basis once fixed, avoiding backlog and \\novercrowding that cause undue adjournments. \\nv. The Judicial Officers must maintain a diary ensuring an optimal manageable number \\nof cases per day aimed at minimizing overcrowding and unnecessary delays. \\nvi. Statistics of pending cases beyond 3 years shall be reported monthly to Principal \\nDistrict Judges and respective High Court committees for corrective actions. \\nvii. The POCSO Act read with Rules 4(13) and 4(15) of the POCSO Rules, by the Ministry \\nof Women and Child Development [POSCO Rules] recognize a statutory entitlement \\nto the assistance of and representation by legal counsel for the family or the guardian \\nof the child and entitlement to be present and to participate in proceedings in \\naccordance with the said provision. As a necessary corollary, there is also an entitlement \\nof such persons to be made aware of the filing of applications and the hearings \\nscheduled on such applications at the various stages of the proceedings. \\nviii. The appropriate court, before proceeding to hear the above application, shall ascertain \\nthe status of service of notice, and if it is found that notice has not been issued, the court \\nmay make such reasoned order as it deems fit to secure the ends of justice, taking into \\naccount any emergent circumstances that warrant dealing with the application in the \\nabsence of the child’s family or guardian or legal counsel. \\nix. In the event despite issuance of notice, the child’s family, guardian or legal counsel, \\ndoes not attend the hearing, the court may proceed further without the presence of such \\n2506358/2025/J-II Section\\n4\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nnoticee, or issue a fresh notice, as the court may deem fit and proper, considering the \\ninterest of justice. \\nExclusive and trained Special Public Prosecutors are essential for speedy and sensitive handling \\nof POCSO cases, as emphasized in Alarming Rise in Reported Child Rape Incidents, In re, which \\nstated that appointing exclusive, specially trained Public Prosecutors for POCSO cases are \\nnecessary to ensure empathetic and efficient trials. \\nThe need for the above arises from the fact that there are differences in regional resource allocation \\nand workload prioritization. The figure 2 below presents the distribution of Special Public \\nProsecutors appointed across some States and Union Territories, with a focus on those exclusively \\nhandling POCSO cases, where a stark difference is observed. \\nFigure 2 \\n \\n3. Child Victim Testimony and Protection \\ni. The evidence of a child victim shall be recorded within thirty days of taking cognizance \\n[POCSO Section 35(1)]. \\nii. The Special Court shall not call the child repeatedly for recording her testimony to \\nminimize trauma and inconvenience [POCSO Section 33(5)]. \\niii. The Special Court shall ensure a child-friendly atmosphere, allowing presence of a \\ntrusted family member, guardian, friend, or relative during the recording [POCSO \\nSection 33(4)]. \\n0 20 40 60 80 100 120\\nDelhi\\nHimachal Pradesh\\nJammu and Kashmir and Ladakh\\nRajasthan\\nNumber of SPPs Exclusively dealing POCSO CasesTotal Number of SPPs\\n2506358/2025/J-II Section\\n5\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\niv. Frequent breaks during testimony may be allowed by the Special Court as necessary \\n[POCSO Section 33(3)]. \\nv. The testimony may be recorded via video-conferencing or with use of single-visibility \\nmirrors or curtains so that the child does not face the accused during trial [POCSO \\nSection 36(2)]. \\nvi. The court shall conduct proceedings in camera and in the presence of persons trusted \\nby the child, preserving dignity and privacy [POCSO Section 37]. \\nvii. Legal aid for the child shall be ensured, with counsel provided by Legal Services \\nAuthority if required [POCSO Section 40]. \\nviii. The child’s statement before the Magistrate shall be recorded verbatim, audio/video \\nrecorded where possible, and considered examination-in-chief if the child has \\ndisabilities [POCSO Sections 25(1), 26(4), BNSS Section 183(6)(a)]. \\nUnder POCSO, the statutory age of consent is strictly enforced, so consent is legally irrelevant if \\nthe victim is a minor, as clarified by the Supreme Court in Independent Thought v. Union of India \\nand Eera v. State (NCT of Delhi).  \\n \\n4. Recording Testimony through Videoconferencing \\ni. Videoconferencing shall be preferred for inter-State/inter-district child sexual assault \\ncases at court complex video-conferencing rooms, vulnerable witness rooms, District \\nLegal Services Authority (DLSA) offices, or Taluk/Sub-Divisional court complexes \\nwhere such facilities exist. \\nii. District Judges shall report availability of video-conferencing facilities to the High \\nCourt, which will publish this for transparency and facilitate infrastructure expansion. \\niii. Remote Point Coordinator (RPC), usually the DLSA Secretary or a retired judicial \\nofficer appointed, shall coordinate proceedings at the Remote Point. \\niv. The trial court at the Court Point shall coordinate with RPC at the Remote Point to \\nschedule testimony, issue summons (including RPC contact details), and ensure \\nidentification documents presentation by the child witness. \\nv. Child witnesses shall be entitled to a designated support person and protections such as \\ndiet money commensurate with travel, police presence to prevent contact with accused \\nor relatives, and prevention of unauthorized persons or recording devices. \\n2506358/2025/J-II Section\\n6\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nvi. The RPC shall facilitate examination, including translation services or special \\neducators if needed, and ensure no tutoring or undue influence during testimony. \\nvii. The Fast Track Special Court (FTSC) Judge will channel the questions to the witness, \\nmaintaining appropriate judicial control. \\nviii. Upon completion, the deposition will be emailed to RPC for reading back to the witness \\nfor verification and signature/thumb impression, then securely returned to the trial court \\nby Speed Post and electronically. \\nix. For witnesses residing in other States, intimation shall be sent to respective High Court \\nRegistrars to coordinate assistance. The procedure shall comply with the video \\nconferencing rules framed by respective High Courts. \\nCourts can convict even if the Forensic Science Laboratory (FSL) report is not available, provided \\nother evidence is reliable, as laid down in Jamnalal v. State of Rajasthan. Furthermore, the \\nprosecution must rigorously prove the chain of custody for forensic samples to ensure admissibility \\nof DNA evidence, as stated by the Supreme Court in Karandeep Sharma v. State of Uttarakhand. \\n \\n5. Protection, Privacy, and Legal Safeguards \\ni. The Special Courts, to further ensure that the child is not exposed to the accused during \\ntestimony, may direct that the accused may hear and communicate through counsels \\nonly [POCSO Section 36(1)]. \\nii. The Special Court shall ensure that there isn’t aggressive or character-assassinating \\nquestioning of the child; and that their dignity is maintained [POCSO Section 33(6)]. \\niii. Evidence on the victim’s character or previous sexual history is inadmissible [Section \\n48 of the Bharatiya Sakshya Adhiniyam]. \\nFor illustration, judges should be very strict in discouraging and disallowing questions that blame \\nor shame the child. For example, \\n▪ “Why didn’t you scream or run away?” \\n▪ “Why did you go with the accused willingly?” \\n▪ “Why didn’t you tell your parents earlier?” \\n▪ “Were you enjoying it?” \\nSimilarly, questions about past sexual history or character of the child should be avoided at all \\ncosts. For example, \\n2506358/2025/J-II Section\\n7\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\n▪ “Have you had a boyfriend before?” \\n▪ “Have you been sexually active before this incident?” \\n▪ “Do you usually dress like this?” \\nAgain, suggestive or intimidating questions and intrusive or graphic questions should be avoided. \\nFor example, \\n▪ “If he goes to jail, will you be happy?” \\n▪ “Describe exactly how he touched you in detail.” \\n▪ “Show us what position you were in?” \\n▪ “Did it hurt a lot when it happened?” \\n▪ “How can you say it was sexual, if you are so young?” \\nThe main effort should be that judges should ensure that questioning in court is simple, age-\\nappropriate, and non-suggestive. It should focus on facts necessary to establish the offence or \\notherwise. It can be conducted with the assistance of support persons or child psychologist when \\nrequired. All concerned should also keep in mind the “Handbook on Combating Gender \\nStereotypes” released by the Supreme Court of India. \\niv. Strict confidentiality must be maintained to prevent disclosure of the child’s identity in \\nmedia or public records unless specifically permitted by the court for the child’s interest \\n[POCSO Sections 23(1), 23(2), 33(7)]. \\nv. The Special Court shall prohibit and punish false complaints or false information, \\nexcept when made by the child victim, in which case no punishment shall be imposed \\non the child [POCSO Section 22]. \\nIt is necessary that the trial court must clearly put all material circumstances to the accused during \\nSection 351 BNSS examination to ensure fairness, as per Nababuddin v. State of Haryana and \\nRaj Kumar v. State NCT of Delhi, which established the judicial duty to put every material \\ncircumstance to the accused under Section 313 CrPC/Section 351 BNSS, and failure to do so can \\nvitiate trial if it causes prejudice to the trial. \\n \\n6. Presumptions and Trial Completion \\ni. The Special court shall presume commission of offence and culpable intent under \\nspecified offences in the POCSO Act unless disproved [POCSO Sections 29, 30]. \\n2506358/2025/J-II Section\\n8\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nUnder the act, absence of physical injury on the prosecutrix is not a ground for acquittal in sexual \\noffence cases if her testimony is credible, as held by the Supreme Court in Deepak Kumar Sahu \\nv. State of Chhattisgarh. Also, in State of Punjab v. Gurmit Singh, it was clarified that lack of \\ninjuries on the prosecutrix, especially if a child, is immaterial to the veracity of allegations in \\nsexual offence cases.  \\nFurthermore, corroboration of the victim’s testimony is not required if the child's account is \\ntrustworthy and inspires confidence. In Bhanei Prasad Raju v. State of HP, the Supreme Court \\nheld that under POCSO, a child victim's credible testimony does not require independent \\ncorroboration and statutory presumptions aid prosecution. \\nAdditionally, the Special Court is permitted to draw statutory presumptions of guilt and culpable \\nmental state under Sections 29 and 30, shifting the burden of proof to the accused, as clarified in \\nPappu v. State of UP and Attorney General v. Satish. \\nii. Trials under POCSO should be completed as far as possible within one year from the \\ndate of taking cognizance [POCSO Section 35(2)]. \\nThe chart above (Figure 3) highlights the distribution of cases registered and disposed across States \\nand Union Territories within POCSO Fast Track Special Courts since the scheme’s inception, \\nrevealing regional disparities in case volumes and judicial capacity. Certain states bear a \\n© GeoNames, Microsoft, TomTom\\nPowered by Bing\\n0 84802\\nCumulative Disposal since the inception of the Act -State-wise Total\\nFigure 3 \\n2506358/2025/J-II Section\\n9\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nsignificantly higher judicial load, owing to factors including population density and reporting \\nawareness, while others register relatively fewer cases. And that is why there is a critical need for \\ncontinuous monitoring and targeted resource allocation to optimize judicial responsiveness and \\nreduce backlog in child sexual offence cases. \\n \\nAdditionally, Figure 4 below represents the cumulative disposal of cases by exclusive POCSO \\ncourts across States and Union Territories from 2019 to May 2024. There is both progress and an \\nongoing challenge in case resolution, underscoring the importance of further augmenting judicial \\nresources and implementing procedural efficiencies to ensure timely and effective delivery of \\njustice. \\n \\nFigure 4 \\n \\nFurthermore, Figure 5 below illustrates the current pendency of cases. There are substantial \\nvariations across States and Union Territories, with certain regions facing a notably heavy caseload \\nyet to be adjudicated, which calls for stringent case management reforms and enhanced resource \\nallocation to ensure timely justice and minimize delays for vulnerable victims. \\n2,99,757\\n1,62,497\\nChart representing Cases Registered as against Cases \\nDisposed cumulatively by States/UTs in POCSO Courts \\nfrom 2019 till 2024\\nCases registered under exclusive POCSO Courts since 2019 till 2024\\nCumulative Disposal by exclusive POCSO Courts since 2019 till 2024\\n2506358/2025/J-II Section\\n10\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\n7. Compensation and Rehabilitation \\ni. The Special Court may direct payment of such compensation in addition to punishment \\nfor physical/mental trauma and immediate rehabilitation [POCSO Section 33(8)]. \\nii. Interim compensation may be ordered at any stage after FIR registration, subject to \\nadjustment at final compensation [POCSO Rules, 9(1)]. \\niii. Compensation is payable even in acquittal, discharge, or when accused is untraceable, \\nconsidering relevant factors like harm severity and medical expenses [POCSO Rules \\n9(2), (3)]. \\niv. Compensation is payable from Victim Compensation Fund or State Government \\nschemes and shall be paid within 30 days of order [POCSO Rules 9(4), (5)]. \\n \\n8. Monitoring and Accountability \\ni. Hon’ble Chief Justices of the High Courts shall constitute committees to regulate and \\nmonitor trial progress and pendency of POCSO cases. \\nii. Courts to give due effect to cost provisions, penalizing parties who seek frivolous \\nadjournments to deter dilatory tactics. \\n \\n0\\n10000\\n20000\\n30000\\n40000\\n50000\\n60000\\n70000\\n80000\\n90000\\n100000\\nCumulative Pendency in all FTSC Courts, including \\nexclusive POCSO Courts\\nFigure 5 \\n2506358/2025/J-II Section\\n11\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nUnderlying Principles for Judicial Officers’ Guidance \\n• Sui generis cases: Recognize differing vulnerabilities and needs; adopt individualized \\napproaches. \\n• Child-Friendliness: Provide empathetic, supportive environment to gain the child victim’s \\ntrust and confidence. \\n• Immediacy: Address urgent needs of child victim promptly to prevent additional trauma. \\n• Best Interest: Ensure every decision prioritizes child welfare as a primary concern \\n[Convention on the Rights of Child, Article 3]. \\n• Dignity and Care: Uphold inherent dignity with respectful treatment of the child during \\ntrial. \\n• Supportive Communication: Enable open, non-threatening, problem-focused \\ncommunication with the victim. \\n• Protection: Safeguard child from secondary victimization and exposure to harm throughout \\njudicial process. \\n \\n  \\n2506358/2025/J-II Section\\n12\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nRoad map for Concluding Trial Proceedings of Child Sexual Abuse cases in stipulated time:\\n1\\n \\nReference may be drawn to the below chart (Figure 6) which highlight key directives to reduce \\ntrial time by maintaining an optimal caseload in Special Courts and relying on cogent forensic \\nevidence. Effective distribution of caseload and diligent case management are crucial to ensuring \\nthat judicial resources are optimally utilized, thereby facilitating speedy trials.  \\n \\nFigure 6 \\n \\n \\n1\\n G.K. Goswami and Aditi Goswami, Procedural Road Map for Handling Child Sexual Abuse under the POCSO Act, \\n2012, (2021) 3 SCC J-1. \\nWeeks Week 1-2 Week 3 Week 8-10 Week 11-13 Week 14-15 Week 16\\nFor \\nCharge-\\nsheet\\nCognizance and \\nsummons to \\naccused.\\n•Supply of \\nchargesheet and \\ndocuments to \\naccused and \\nchild/guardian.\\n•Admission, denial, \\nand charge \\narguments.\\n•Order on charges.\\n•Decide Section 94 \\nBNSS application, \\nif any.\\n•Examination of \\nprosecutrix.\\nExamination and \\ncross-examination \\nof relevant \\nwitnesses \\n(including \\neyewitnesses, \\nfamily, site-plan \\nwitnesses)\\nExamine and \\ncross-examine IO.\\nComplete pending \\nproceedings.\\nClose prosecution \\nexamination.\\nRecord Section \\n351 BNSS \\nstatement.\\nSubmit list of \\nDefence \\nWitnesses.\\nDecide on \\naccused’s Section \\n94 BNSS \\napplication.\\nExamine and \\ncross-examine \\ndefence witnesses.\\nClose defence \\nexamination.\\nFinal \\narguments/submis\\nsions and Fixing \\ndate for \\njudgement.\\nJudgement \\npronounced \\nalong with the \\nquantum of \\npunishment.\\nFor \\nClosure\\nReport\\nExamination of \\nthe closure report\\nInform \\ncomplainant of \\nclosure report; \\nallow two weeks \\nto contest.\\nReceive police \\nreply and fix \\nhearing date.\\nHear parties \\n(complainant and \\npolice); decide on \\nclosure—accept, \\norder further \\ninvestigation, or \\ntake compliance.\\n-\\t-\\t-\\n2506358/2025/J-II Section\\n13\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nThe chart below (Figure 7) also stress close coordination between Investigating Officers, police, \\nand prosecution to avoid delays. They further instruct that not more than one adjournment should \\nbe allowed during the examination of the victim or other critically relevant witnesses, and that \\nsuch examinations should proceed on a continuous day-to-day basis until completion. \\nFigure 7 \\n \\nEmpirical Findings: \\nBased on interviews with judicial officers, varying approaches and challenges were highlighted in \\nthe functioning of POCSO courts across different regions. In larger districts, notably in Telangana, \\nGujarat, and Uttar Pradesh, specialized courts exclusively handling POCSO cases are more \\ncommon, while in smaller districts, judges often manage POCSO cases as additional charges due \\nto lower caseloads. Notwithstanding these arrangements, many such courts face substantial \\nworkload pressures. \\nJudicial observations indicated that cases resulting in acquittals frequently involve scenarios where \\nthe parties were consenting, which aligns with the ongoing judicial discourse on revisiting the age \\nof consent. Infrastructure limitations pose significant challenges, particularly in Telangana, parts \\nThe identity of the \\nchild, irrespective \\nof gender, must \\nnot be disclosed \\nduring court \\nproceedings unless \\nserving the best \\ninterest of the \\nminor.\\nProsecution must prepare \\na trial plan where \\npreference may be given \\nas under:\\na.First set of witnesses: \\ncomplainant/informant, \\neyewitness, and witness \\nof corroboration.\\nb.Second set of \\nwitnesses: cellular \\nagencies related to \\ndigital evidence.\\nc.Third set of witnesses: \\nexperts to prove \\nscientific evidence.\\nd.Fourth set of \\nwitnesses: search memo, \\nrecovery memo, \\npointing out memo.\\ne.Fifth set of witnesses: \\ninvestigation team.\\nTime period for trial \\nmay further be \\nreduced provided so \\nthat: \\na.The Special Court \\nhas optimal \\nnumber of cases \\nfor trial.\\nb.There are cogent \\nforensic evidences \\nfor corroboration \\nof facts.\\nClose \\ncoordination \\nbetween \\nIO/Police and \\nprosecution team \\nin order to avoid \\nundue delay in \\nany activity \\ninvolved in the \\nproceedings.\\nThe Special Court may \\nfurther ensure that:\\na.Not more than one \\nadjournment should be \\nallowed in the course of \\nexamination of the \\nvictim or any other \\ncritically relevant \\nwitness.\\nb.Every effort should be \\nmade to ensure that \\nonce examination of \\nsuch witnesses begin, it \\nshould be taken up on a \\nday-to-day basis till its \\nconclusion.\\n2506358/2025/J-II Section\\n14\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nof Uttar Pradesh and other remote areas of the country, where inadequate internet connectivity and \\nvideo conferencing facilities contribute to underutilization of courtrooms. Additionally, staff \\ntraining deficiencies, as noted in some regions such as West Bengal, Bihar, etc., affect procedural \\naccuracy, with instances of non-specialized personnel managing critical administrative tasks, \\nleading to unreliable adjournment recording and inappropriate usage of procedures not applicable \\nto POCSO cases. \\nThe utilization of expert assistance under Section 39 of the POCSO Act tends to be reserved for \\nmore serious cases, with the vast majority of cases, including those involving close-in-age \\nrelationships, being handled without such support due to caseload constraints. Factors contributing \\nto delays include non-appearance of witnesses, compromises between parties, forensic report \\ndelays, case volume, appellate stays, shortage of designated public prosecutors, and hostile \\ntestimony by child witnesses. Suggestions emerging from these judicial perspectives emphasize \\nthe implementation of case calendars and electronic summons to enhance trial efficiency and \\nreduce avoidable delays. \\n \\n  \\n2506358/2025/J-II Section\\n15\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nANNEXURE I: REFERENCES \\n \\n• Assessment of the Criminal Justice System in Response to Sexual Offences, In re, (2020) \\n18 SCC 540. \\n• Ministry of Women and Child Development, \\nhttps://missionvatsalya.wcd.gov.in/public/pdf/children-related-\\nlaw/POCSO%20Rules%202020.pdf.  \\n• DECODING THE CONCURRENCY OF LAWS RELATED TO CHILD VICTIMS IN \\nINDIAN CONTEXT - A PERSPECTIVE, R.Malathi M.L., Tamil Nadu State Judicial \\nAcademy. \\n• G.K. Goswami and Aditi Goswami, Procedural Road Map for Handling Child Sexual \\nAbuse under the POCSO Act, 2012, (2021) 3 SCC J-1. \\n• POCSO, Open Government Data, https://www.data.gov.in/keywords/POCSO. \\n \\nList of Cases: \\n• Sampurna Behura v. Union of India, (2018) 4 SCC 433. \\n• Nipun Saxena v. Union of India, (2019) 2 SCC 703. \\n• Alarming Rise In The Number Of Reported Child Rape Incidents, In Re (2020) 7 SCC 87. \\n• Yashpal Jain v. Suhshila Devi, 2023 INSC 948. \\n• Arjun Kishanrao Malge v. State of Maharashtra, (2021) 1 HCC (Bom) 275. \\n• Children in Street Situations, In re, (2022) 20 SCC 729. \\n• Soumen Biswas, In re, 2022 SCC OnLine Cal 3380. \\n• Imtiyaz Ramzan Khan v. State of Maharashtra, (2018) 9 SCC 160. \\n• Alakh Alok Srivastava v. Union of India and Others, 2018 SCC Online SC 478. \\n  \\n2506358/2025/J-II Section\\n16\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nANNEXURE II: EXTRACTS OF JUDICIAL PRECEDENTS \\n \\nI. QUESTION: Conflict Between Two Special Acts – Which Shall Prevail? \\nSupreme Court: \\nYakub Abdul Razak Memon v. State of Maharashtra, (2013) 13 SCC 1  \\n1515. Admittedly, the TADA Act, 1985/1987 and the JJ Act, 1986/2000, both contained provisions \\nproviding overriding effect on any other law for the time being in force. \\n1516. A statute must be interpreted having regard to the purport and object of the Act. The doctrine \\nof purposive construction must be resorted to. It would not be permissible for the court to construe \\nthe provisions in such a manner which would destroy the very purpose for which the same was \\nenacted. The principles in regard to the approach of the court in interpreting the provisions of a \\nstatute with the change in the societal condition must also be borne in mind. The rules of purposive \\nconstruction have to be resorted to which would require the construction of the Act in such a \\nmanner so as to see that the object of the Act is fulfilled; which in turn would lead the beneficiary \\nunder the statutory scheme to fulfil its constitutional obligations. It is the duty of the court to adopt \\na harmonious construction by which both the provisions remain operative. \\n1517. Where two statutes provide for overriding effect on the other law for the time being in force \\nand the court has to examine which one of them must prevail, the court has to examine the issue \\nconsidering the following two basic principles of statutory interpretation: \\n1. Leges posteriores priores contrarias abrogant (later laws abrogate earlier contrary laws). \\n2. Generalia specialibus non derogant (a general provision does not derogate from a special one.) \\n1518. The principle that the latter Act would prevail the earlier Act has consistently been held to \\nbe subject to the exception that a general provision does not derogate from a special one. It means \\nthat where the literal meaning of the general enactment covers a situation for which specific \\nprovision is made by another enactment contained in the earlier Act, it would be presumed that the \\nsituation was intended to continue to be dealt with by the specific provision rather than the later \\ngeneral one. \\n1519. The basic rule that a general provisions should yield to the specific provisions is based on \\nthe principle that if two directions are issued by the competent authority, one covering a large \\nnumber of matters in general and another to only some of them, his intention is that these latter \\n2506358/2025/J-II Section\\n17\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\ndirections should prevail as regards these while as regards all the rest the earlier directions must \\nbe given effect to. \\n1520. It is a settled legal proposition that while passing a special Act, the legislature devotes its \\nentire consideration to a peculiar subject. Therefore, when a general Act is subsequently passed, it \\nis logical to presume that the legislature has not repealed or modified the former special Act unless \\nan inference may be drawn from the language of the special Act itself. \\n1521. In order to determine whether a statute is special or general one, the court has to take into \\nconsideration the principal subject-matter of the statute and the particular perspective for the \\nreason that for certain purposes an Act may be general and for certain other purposes it may be \\nspecial and such a distinction cannot be blurred. \\n1522. Thus, where there is inconsistency between the provisions of two statutes and both can be \\nregarded as special in nature, the conflict has to be resolved by reference to the purpose and policy \\nunderlying the two enactments and the clear intendment of the legislature conveyed by the \\nlanguage of the relevant provisions therein.” \\n \\nSolidaire India Ltd. v. Fairgrowth Financial Services Ltd., (2001) 3 SCC 71 \\n“10. We may notice that the Special Court had in another case dealt with a similar contention. In \\nBhoruka Steel Ltd. v. Fairgrowth Financial Services Ltd. [(1997) 89 Comp Cas 547 (Special \\nCourt)] it had been contended that recovery proceedings under the Special Court Act should be \\nstayed in view of the provisions of the 1985 Act. Rejecting this contention, the Special Court had \\ncome to the conclusion that the Special Court Act being a later enactment would prevail. The \\nheadnote which brings out succinctly the ratio of the said decision is as follows: \\n“Where there are two special statutes which contain non obstante clauses the later statute must \\nprevail. This is because at the time of enactment of the later statute, the Legislature was aware of \\nthe earlier legislation and its non obstante clause. If the Legislature still confers the later enactment \\nwith a non obstante clause it means that the Legislature wanted that enactment to prevail. If the \\nLegislature does not want the later enactment to prevail then it could and would provide in the \\nlater enactment that the provisions of the earlier enactment continue to apply. \\nThe Special Court (Trial of Offences Relating to Transactions in Securities) Act, 1992, provides in \\nSection 13, that its provisions are to prevail over any other Act. Being a later enactment, it would \\nprevail over the Sick Industrial Companies (Special Provisions) Act, 1985. Had the Legislature \\n2506358/2025/J-II Section\\n18\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nwanted to exclude the provisions of the Sick Companies Act from the ambit of the said Act, the \\nLegislature would have specifically so provided. The fact that the Legislature did not specifically \\nso provide necessarily means that the Legislature intended that the provisions of the said Act were \\nto prevail even over the provisions of the Sick Companies Act. \\nUnder Section 3 of the 1992 Act, all property of notified persons is to stand attached. Under Section \\n3(4), it is only the Special Court which can give directions to the Custodian in respect of property \\nof the notified party. Similarly, under Section 11(1), the Special Court can give directions regarding \\nproperty of a notified party. Under Section 11(2), the Special Court is to distribute the assets of the \\nnotified party in the manner set out thereunder. Monies payable to the notified parties are assets of \\nthe notified party and are, therefore, assets which stand attached. These are assets which have to \\nbe collected by the Special Court for the purposes of distribution under Section 11(2). The \\ndistribution can only take place provided the assets are first collected. The whole aim of these \\nprovisions is to ensure that monies which are siphoned off from banks and financial institutions \\ninto private pockets are returned to the banks and financial institutions. The time and manner of \\ndistribution is to be decided by the Special Court only. Under Section 22 of the 1985 Act, recovery \\nproceedings can only be with the consent of the Board for Industrial and Financial Reconstruction \\nor the appellate authority under that Act. The Legislature being aware of the provisions of Section \\n22 under the 1985 Act still empowered only the Special Court under the 1992 Act to give directions \\nto recover and to distribute the assets of the notified persons in the manner set down under Section \\n11(2) of the 1992 Act. This can only mean that the Legislature wanted the provisions of Section \\n11(2) of the 1992 Act to prevail over the provisions of any other law including those of the Sick \\nIndustrial Companies (Special Provisions) Act, 1985. \\nIt is a settled rule of interpretation that if one construction leads to a conflict, whereas on another \\nconstruction, two Acts can be harmoniously constructed then the latter must be adopted.” \\n \\nHigh Court Cases: \\n• Madhya Pradesh High Court \\nPramod Yadav v. State of M.P., 2021 SCC OnLine MP 3394 : ILR 2021 MP 1151 [DB] \\n“28. In view of the above, it must be held that “even though the learned Single Judge in last \\npara of the judgment in Mohd. Juried (supra) mentioned that if the offences have been \\nregistered under the Atrocities Act and POCSO Act and such offences would be tried by the \\n2506358/2025/J-II Section\\n19\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nCourt of Sessions under the provisions of Atrocities Act with the aid of Section 9 of Cr.P.C. \\nand as per language of the notification”. But at the same time, the learned Single Judge also \\nmade it clear that “POCSO Act being latter enactment shall prevail to the provisions of the \\nAtrocities Act in case of any inconsistency”. Then learned Single Judge further held that “mere \\nfiling of challan before the Court of Sessions as appears in the present case will not vitiate the \\ntrial in the light of the judgment of the Apex Court in Rattiram (supra)”. The observances in \\nthe first and third part of this para should, therefore, be taken to have been confined to the facts \\nof that particular case in view of peculiarity attached to that case by relying on the ratio of the \\nSupreme Court in Rattiram (supra) to repel the argument that trial of the case was vitiated but \\nsimultaneously it was also held by the learned Single Judge in that very judgment on the \\nauthority of several Supreme Court judgments that in case of conflict between two enactments \\nhaving non-obstante clause, apart from object and purpose for which the Act has been enacted, \\nthe latter enactment shall prevail over the provisions of the former Act. This was the precious \\nview taken by another Single Bench in Smt. Sunita Gandharva (supra). That being the crux of \\nthe judgment in Mohd. Juned (supra), it must be held that there in fact is no conflict between \\nthe ratio of the two judgments. \\n29. In view of the above discussions, the question No. 1 is answered in the terms that the trial \\nof a case instituted under the provisions of two special Acts viz. Atrocities Act and POCSO \\nAct, shall be conducted by the Special Courts constituted under the POCSO Act.” \\n• Bombay High Court \\nSuraj S. Paithankar v. The State of Maharashtra, Bail Application No. 817/2020 where a \\nsimilar question arose, followed most of the judgments which have been referred to above and \\nheld that in the composite offence involving POCSO Act and S.C.S.T. Act, the provision of the \\nPOCSO Act will prevail. The trial of the case will also be done by Special Court constituted \\nunder POCSO Act. Similarly, the Rajasthan High Court in Lokesh Kumar Jangid (supra) also \\nheld that no appeal will lie in a composite offence of POCSO and SC ST Act and a regular bail \\napplication under Section 439 would be maintainable. \\n• Chhattisgarh High Court \\nRam Swarup Rajwade v. State of Chhattisgarh in W.P. (Cr.) No. 540/2020 on this aspect of \\nthe matter had the following observations to make in para 40 and 41 of the report:— “40. A \\ncareful perusal of Section 28(2) read with Sections 31 and 42A of the POCSO Act read with \\n2506358/2025/J-II Section\\n20\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nSections 26 and 220 of the Code of 1973, would reveal that it makes the path for \\noperation/provisions of other laws particularly the trial of offences under the provisions of \\nother law if the accused is charged at the same trial. In other words, the POCSO Act \\nharmoniously allows the incorporation of other Acts for their operation by virtue of Section \\n28(2) of the POCSO Act. In this regard, there is neither any inconsistency nor any conflict in \\nthe POCSO Act and as such, the SC-ST Act of 1989 and the POCSO Act can co-exist and stand \\nindependently together with each other for operational purpose and as such, “Special Court” \\ndesignated under the POCSO Act would have exclusive jurisdiction to try the offence of both \\nthe Acts if arise out of same crime in one incident. 41. Similarly, it is well settled position of \\nlaw that if two Acts operate in the same field then the Act which is later enacted will prevail \\nover the earlier one. This legal principle is based on the foundation that at the time of enactment \\nof the later statute, the Legislature was well aware of the earlier legislation and its non obstante \\nclause. Since the Legislature still confers the later enactment with a non obstante clause, it \\nmeans that the Legislature wanted that enactment to prevail.” \\n• Patna High Court \\nGuddu Kumar Yadav v. The State of Bihar, Cr. Misc. No. 52792 of 2019 after considering all \\nthe relevant provisions and case law held as under:— “21. After comparative analysis of the \\nobject, scheme and scope of the both Special Acts, i.e. POCSO Act and SC/ST Act, I, nowhere \\nfind such Special Provisions or procedure under the SC/ST Act for reporting of cases, recording \\nof statements of the victim child, safeguard provided at the time of testifying the victim child \\nand such a broad scheme of compensation and rehabilitation for child victim and the power \\ninvested to the Special Court as to grant interim compensation or compensations \\nnotwithstanding the result of the prosecution, as being contemplated under the POCSO Act. In \\nthe SC/ST Act, no special procedure being contemplated for trial of the offences. The Special \\nCourt constituted under the SC/ST Act, shall follow almost procedure contemplated under the \\nCr. P.C. for trial of Session Cases. In the said Act there being no separate provision for \\ninvestigation of the offences relating to child victims belonging to that section of the society. \\n22. Therefore, this Court is of the opinion that the POCSO Act takes within its fold the \\nprotection of children of all sections of the society including those belonging to SC/ST. The \\nPOCSO Act, being later legislation than the SC/ST Act, and a self-contained legislation having \\n2506358/2025/J-II Section\\n21\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nnumber of safeguards to the children at every stage of proceeding with the better scheme of \\ncompensation and rehabilitation for child victims including those belonging to SC/ST.” \\n• Andhra Pradesh High Court  \\nState of Andhra Pradesh v. Mangali Yadagiri, 2016 Cri LJ 1415 in paragraph Nos. 19 and 20 \\nheld as under:— \\n“19. A perusal of both the enactments would show that POSCO Act is a self-contained \\nlegislature which was introduced with a view to protect the children from the offences of sexual \\nassault, harassment, pornography and other allied offences. It was introduced with number of \\nsafeguards to the children at every stage of the proceedings by incorporating a child friendly \\nprocedure. The legislature introduced the non obstante clause in Section 42-A of the POSCO \\nAct with effect from 20.06.2012 giving an overriding effect to the provisions of the POSCO \\nAct, though the legislature was aware about the existence of non obstante clause in Section 20 \\nof the SC/ST Act. 20. Applying the test of chronology the POSCO Act, 2012 came into force \\nwith effect from 20.06.2012 whereas SC/ST Act was in force from 30.01.1990. The POSCO \\nAct being beneficial to all and later in point of time, it is to be held that the provisions of \\nPOSCO Act have to be followed for trying cases where the accused is charged for the offences \\nunder both the enactments.” \\n• Allahabad High Court \\nRinku v. State of U.P., Criminal Misc. Bail Application No. 33075/2018 after elaborate \\ndiscussions of the law in para 14 to 16 of the report held as under:— “14. Conflict of \\njurisdiction between two special Acts operating in the same field, both carrying non obstante \\nclauses, is not a new phenomenon to confront courts. When the question does arise as to which \\nspecial statute would prevail generally, or over a certain part of the rights and liabilities \\nregulated, the procedure or jurisdiction provided, there are no thumb rules to determine the \\nconflict. There are, however, well settled principles for guidance to be applied in such \\nsituations, in order to resolve which of the two special enactments would prevail. The first and \\nthe more pervasive of the principles to be applied, is to look to the object and the purpose of \\nthe enactments that operate in the same field. Here, it has to be the endeavor of the Court to \\nfind out the legislative priority. It has to be discerned by the Court where in the compete and \\nconflict between two special statutes, the legislative priority lies. This conflict can arise \\nbetween two provisions of the same statute, and that is why it is commonplace to come across \\n2506358/2025/J-II Section\\n22\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nstatutory phraseology that seeks to obviate the conflict by wording the non obstante clause in \\none of the two provisions in the same statute saying, “notwithstanding anything in this Act or \\nany other law for the time being in force………………………………….…”. 15. The test of \\nlooking to the object of the two special statutes to determine which of the two would prevail, \\nin cases where there is a conflict between the two, is the more enduring one to guide. The other \\nthat is invariably applied, or may be alongside the first, is to see which of the two special \\nstatutes, both carrying non obstante clauses was enacted subsequent in point of time. It is a \\ndependable principle that a subsequent legislation is enacted by the legislature with knowledge \\nof the provisions of the earlier special statute. Thus, it is presumed that if a subsequent statute \\ngives overriding effect to a particular provision, that impinges upon the field occupied by an \\nexisting special statute, the legislature is presumed to have intended the subsequent enactment \\nto take precedence over the former. But, it may not be always so. There the wider tests relating \\nto the objects of the two legislations is to be applied alongside, in order to arrive at a \\nconstruction that resolves the conflict, giving fullest effect to the legislative intent.” \\n• Gujarat High Court \\nVikrambhai Amrabhai Malivad v. State of Gujarat, R/Criminal Misc. Application No. \\n11014/2020 in para 12 and 13 of the report held as under:— “12. In the present application, \\nthe applicant accused had approached the Court of Additional Sessions Judge & Special \\nPOCSO Judge & Special Atrocity Judge by filing Criminal Misc. Application No. 272 of 2020 \\nunder section 439 of the Cr.P.C. which resulted into rejection. The applicant, thereafter has \\nfiled the captioned application seeking bail by invoking the provisions of section 439 of the \\nCr.P.C. The powers of granting bail by the High Court under section 439 of the Cr.P.C. will not \\nget diluted even after the special court has exercised such powers. Once it is established that \\nthe POCSO Act will have overriding effect on the Atrocity Act the provisions of section 31 of \\nthe POCSO Act will come into play which speaks of applicability of the provisions of Cr.P.C. \\nThe same declares that the Special Court shall be deemed to be a Sessions Court, whereas such \\ndeeming fiction is conspicuously absent in section 14 of the Atrocity Act Section 33 of the \\nPOCSO Act mandates the procedure for safeguarding the interest of the child during the trial \\nproceedings. Thus, the comparative analysis of provisions of both the Acts, leads to sole \\nconclusion, that the legislature in its wisdom has conferred precedence on the POCSO Act \\nabove the Atrocity Act. Hence, the only remedy available for the applicant will be of filing an \\n2506358/2025/J-II Section\\n23\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\napplication under section 439 of the Cr.P.C. before the High Court… I am in complete \\nagreement with the final opinion expressed by the Patna High Court with regard to the \\nmaintainability of an application for bail in terms of section 439 of the Cr.P.C. in a case \\ninvolving the POCSO Act and the Atrocity Act.” \\n \\nII. QUESTION: Consensual Sex – Does Consent Matter in POCSO? \\nIndependent Thought v. Union of India, (2017) 10 SCC 800 \\n“176. In this case, we are concerned mainly with Articles 14 and 21 of the Constitution of India. \\nThe legislative history given above clearly indicates that a child has universally been defined as a \\nperson below 18 years of age in all the enactments. This has been done for the reason that it is \\nperceived that a person below the age of 18 years is not fully developed and does not know the \\nconsequences of his/her actions. Not only is a person below the age of 18 years treated to be a \\nchild, but is also not even entitled to deal with his property, enter into a contract or even vote.” \\n“84. … There is no question of a girl child giving express or implied consent for sexual intercourse. \\nThe age of consent is statutorily and definitively fixed at 18 years and there is no law that provides \\nfor any specific deviation from this. Therefore unless Parliament gives any specific indication (and \\nit has not given any such indication) that the age of consent could be deviated from for any rational \\nreason, we cannot assume that a girl child who is otherwise incapable of giving consent for sexual \\nintercourse has nevertheless given such consent by implication, necessary or otherwise only by \\nvirtue of being married. It would be reading too much into the mind of the girl child and assuming \\na state of affairs for which there is neither any specific indication nor any warrant. It must be \\nremembered that those days are long gone when a married woman or a married girl child could be \\ntreated as subordinate to her husband or at his beck and call or as his property. Constitutionally a \\nfemale has equal rights as a male and no statute should be interpreted or understood to derogate \\nfrom this position. If there is some theory that propounds such an unconstitutional myth, then that \\ntheory deserves to be completely demolished.” \\nEera v. State (NCT of Delhi), (2017) 15 SCC 133 \\n“The Pocso Act has identified minors and protected them by prescribing the statutory age which \\nhas nexus with the legal eligibility to give consent. Parliament has felt it appropriate that the \\ndefinition of the term “age” by chronological age or biological age to be the safest yardstick than \\nreferring to a person having mental retardation. It may be due to the fact that the standards of \\n2506358/2025/J-II Section\\n24\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nmental retardation are different and they require to be determined by an expert body. The degree \\nis also different. Parliament, as it seems, has not included mental age. It is within the domain of \\nlegislative wisdom. Be it noted, a procedure for determination of age had been provided under \\nRule 12 of the Juvenile Justice (Care and Protection of Children) Rules, 2000. The procedure was \\nmeant for determination of the biological age. It may be stated here that Section 2(12) of the \\nJuvenile Justice (Care and Protection of Children) Act, 2015 (2 of 2016) defines “child” to mean \\na person who has not completed eighteen years of age. There is a procedure provided for \\ndetermination of the biological age. The purpose of stating so is that Parliament has deliberately \\nfixed the age of the child and it is in the prism of biological age. If any determination is required, \\nit only pertains to the biological age, and nothing else.” \\n \\nIII. QUESTION: Lack Of Injury on The Body of Prosecutrix – Ground for Acquittal? \\nDeepak Kumar Sahu v. State of Chhattisgarh, 2025 SCC OnLine SC 1610 [DB] \\n“In State of Punjab vs. Gurmit Singh [(1996) 2 SCC 384] it was observed: In the absence of injury \\non the private part of the prosecutrix, it cannot be concluded that the incident had not taken place \\nor the sexual intercourse was committed with the consent of the prosecutrix. The prosecutrix being \\na small child of about nine years of age, there could be no question of her giving consent to sexual \\nintercourse. The absence of injuries on the private part of the prosecutrix can be of no consequence \\nin the facts and circumstances of the present case.” \\nRaju v. State of M.P., (2025) 8 SCC 281 \\n“Her evidence that no definite opinion could be given, and that no other injury other than the one \\non the lip of ‘R’ was present, does not mean that sexual assault was not committed on the \\nprosecutrix ‘R’. It is also well settled that where the ocular evidence is clear, it will prevail over \\nthe medical evidence. [See CBI v. Mohd. Parvez Abdul Kayuum [CBI v. Mohd. Parvez Abdul \\nKayuum, (2019) 12 SCC 1 : (2019) 4 SCC (Cri) 32] (para 65).]” \\n \\nIV. QUESTION: Can Courts Award Punishment in the Absence of FSL Report? \\nJamnalal v. State of Rajasthan, 2025 SCC OnLine SC 1641 \\n“All that the medical evidence said was that no conclusive opinion about the crime could be given \\nsince FSL Report was awaited. That does not mean that the ocular evidence could be ignored. As \\nfar as non-availability of FSL Report is concerned, the prosecution has explained the situation and \\n2506358/2025/J-II Section\\n25\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\nthe Trial Court has also found that the non-availability of the DNA Report did not adversely affect \\nthe case of the prosecution. The reasoning that despite the availability of washrooms in the house \\nit was difficult to believe that the prosecutrix could go out for the toilet, is conjectural in nature.” \\n \\nV. QUESTION: Sanctity of Collection and Sending Forensic Sample to the FSL \\nKarandeep Sharma v. State of Uttarakhand, 2025 SCC OnLine SC 773 \\n“54. In order to make the DNA report acceptable, reliable and admissible, the prosecution would \\nfirst be required to prove the sanctity and chain of custody of the samples/articles right from the \\ntime of their preparation/collection till the time they reached the FSL. For this purpose, the link \\nevidence would have to be established by examining the concerned witness.” \\n \\nVI. QUESTION: Corroboration in Cases of Rape and POCSO – Whether Not Required? \\nBhanei Prasad @ Raju v. State Of Himachal Pradesh 2025 INSC 934 [DB] \\n“5. The jurisprudence under the POCSO Act has evolved as a bulwark against the predatory crimes \\ntargeting the innocence of childhood. Section 29 of the POCSO Act creates a statutory presumption \\nof guilt, once foundational facts are established. In the present case, this presumption stood \\nunrebutted. The victim’s testimony was unwavering, medically corroborated, and free from \\nembellishment. Her disclosure, though delayed, was truthful and borne out of perennial trauma \\nand threats she has undergone. \\n6. It is now well settled that the testimony of a child victim, if found credible and trustworthy, \\nrequires no corroboration. The Courts below have not merely accepted the victim’s account, they \\nhave validated it through unimpeachable scientific evidence. The DNA report sealed the \\nevidentiary chain and has dispelled all doubts in the prosecution case which is sought to be assailed \\nby the petitioner.” \\nRaju v. State of M.P., (2025) 8 SCC 281 \\n“The charges under Sections 366, 376(2)(g) and 342IPC are clearly made out. It is now fairly well \\nsettled that the prosecutrix is not an accomplice and that if the evidence of the prosecutrix inspires \\nconfidence it can be acted upon without corroboration.” \\n \\nVII. QUESTION: Role Of Public Prosecutors in Ensuring Speedy Trial \\nAlarming Rise in the Number of Reported Child Rape Incidents, In re, (2020) 7 SCC 130 \\n2506358/2025/J-II Section\\n26\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\n“7. … The language of the Act leaves no manner of doubt that the Special Public Prosecutor under \\nthe Act should not deal with other cases. \\n8. There is a salutary reason for appointing Public Prosecutors exclusively for Pocso cases. Public \\nProsecutors must be trained to deal with child victims and child witnesses. They need to understand \\nthe psychology of children. They need to empathise with children. They need to know how to bring \\nout the truth from children who are victims of sexual abuse and have to undergo the trauma again \\nwhile recounting the traumatic experience. \\n9. The job assigned to the Public Prosecutor for Pocso cases is a very onerous one which must be \\ncarried out with great care and sensitivity. Therefore, not only is there a need to have exclusive \\nPublic Prosecutors but there is also a need to develop a training programme where these Special \\nPublic Prosecutors should be trained to deal with issues which will arise in their courts. These \\nissues may not be confined to legal issues which otherwise Public Prosecutors may be trained to \\ndeal with. The issues may be psychological, health and other related issues. \\n10. Keeping in view these factors, we direct all the States who are present before us to take steps \\nto appoint exclusive Public Prosecutors in all the courts which have been set up exclusively for \\nPocso cases. We request the Chief Justices of all the High Courts to ensure that in the Judicial \\nAcademy of the State special programmes are developed so that these Special Public Prosecutors \\nattached to Pocso Courts are imparted training not only in law but also in child psychology, child \\nbehaviour, health issues, etc. We also request the Director of the National Judicial Academy to \\nensure that a training programme is developed in the National Judicial Academy to train master \\ntrainers who can then work in the Judicial Academies in each State. We realise that the National \\nJudicial Academy cannot train all the Special Public Prosecutors in the country but they can \\nprepare a team of master trainers who can travel from State to State to impart training to the persons \\nappointed as Special Public Prosecutors.” \\n \\nVIII. QUESTION: 351 BNSS/313 CrPC – Statement of the Accused \\nNababuddin v. State of Haryana, 2023 SCC OnLine SC 1534 \\n“Regarding the importance of the examination of the accused under Section 313 of CrPC, we may \\nrefer to a judgment of this Court in the case of Raj Kumar v. State (NCT of Delhi). In paragraph \\n17, this Court has summarized the law on the aspect which reads thus: \\n“17. The law consistently laid down by this Court can be summarized as under: \\n2506358/2025/J-II Section\\n27\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\ni. It is the duty of the Trial Court to put each material circumstance appearing in the evidence \\nagainst the accused specifically, distinctively and separately. The material circumstance \\nmeans the circumstance or the material on the basis of which the prosecution is seeking his \\nconviction; \\nii. The object of examination of the accused under Section 313 is to enable the accused to \\nexplain any circumstance appearing against him in the evidence; \\niii. The Court must ordinarily eschew material circumstances not put to the accused from \\nconsideration while dealing with the case of the particular accused; \\niv. The failure to put material circumstances to the accused amounts to a serious irregularity. \\nIt will vitiate the trial if it is shown to have prejudiced the accused; \\nv. If any irregularity in putting the material circumstance to the accused does not result in \\nfailure of justice, it becomes a curable defect. However, while deciding whether the defect \\ncan be cured, one of the considerations will be the passage of time from the date of the \\nincident; \\nvi. In case such irregularity is curable, even the appellate court can question the accused on \\nthe material circumstance which is not put to him; and \\nvii. In a given case, the case can be remanded to the Trial Court from the stage of recording the \\nsupplementary statement of the concerned accused under Section 313 of CrPC. \\nviii. While deciding the question whether prejudice has been caused to the accused \\nbecause of the omission, the delay in raising the contention is only one of the several factors \\nto be considered.” \\n \\nIX. QUESTION: Section 29, 30 POCSO – Statutory Presumptions \\nPappu v. State of U.P., (2022) 10 SCC 321, at page 374 \\n“When there is a recovery of an object of crime on the basis of information given by the accused \\nwhich provides a link in the chain of circumstances, such information leading to discovery is \\nadmissible. It has also been held that minor loopholes and irregularities in investigating process \\ncannot form the crux of the case on which the accused can rely upon to prove his innocence, when \\nthere is strong circumstantial evidence deduced from the investigation which logically and \\nrationally points towards the guilt of the accused.” \\nAttorney General v. Satish, (2022) 5 SCC 545, at page 574 \\n2506358/2025/J-II Section\\n28\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm\\n\\n“Section 29 permits the Special Court to presume, when a person is prosecuted for committing or \\nabetting or attempting to commit any offence under Sections 3, 5, 7 and Section 9 of the Act, that \\nsuch person has committed or abetted or attempted to commit the offence, as the case may be, \\nunless the contrary is proved. Similarly, Section 30 thereof permits the Special Court to presume \\nfor any offence under the Act which requires a culpable mental state on the part of the accused, the \\nexistence of such mental state. Of course, the accused can take a defence and prove the fact that \\nhe had no such mental state with respect to the act charged as an offence in that prosecution. It \\nmay further be noted that though as per sub-section (2) of Section 30, for the purposes of the said \\nsection, a fact is said to be proved only when the Special Court believes it to exist beyond \\nreasonable doubt and not merely when its existence is established by a preponderance of \\nprobability, the Explanation to Section 30 clarifies that “culpable mental state” includes intention, \\nmotive, knowledge of a fact and the belief in, or reason to believe, a fact. Thus, on the conjoint \\nreading of Sections 7, 11, 29 and 30, there remains no shadow of doubt that though as per the \\nExplanation to Section 11, “sexual intent” would be a question of fact, the Special Court, when it \\nbelieves the existence of a fact beyond reasonable doubt, can raise a presumption under Section \\n30 as regards the existence of “culpable mental state” on the part of the accused.” \\n \\n \\n \\n2506358/2025/J-II Section\\n29\\nFile No. 15011/18/2022-Jus-II (Computer No. 7504)\\nGenerated from eOffice by V.K. Chhikara, Section Officer(Justice-II), SECTION OFFICER, Department of Justice    on 09/10/2025 04:18 pm"}	\N	2026-02-02 07:23:03	\N	\N
7	DOC-20260203-9789	Aims and Objectives		1	1	Unencryted Communication.jpg	/var/www/html/digitz/writable/uploads/CH/TNCH01/CH1101/2026/02/1770101580_053060dd49c71099e824.jpg	100599	jpg	1	2026-02-03 06:53:00	2026-02-02	active	confidential	1	\N		{"ocr_text": {"success": true, "metadata": {"line_count": 1, "word_count": 65, "document_type": "general_document", "contains_tables": false, "paragraph_count": 1, "readability_score": 79, "avg_sentence_length": 8.13, "contains_signatures": false}, "raw_text": "amc}\\n\\n \\n\\nCoe tt esd\\n\\n \\n\\n \\n\\n \\n\\n \\n\\npees\\n\\n \\n\\n \\n\\n \\n\\nQ) (A Notsecure | 117.193.76.243/juvenile/admin/dashboard earcie 2a $2 ed ABsO6=\\n\\n117.193.76.243 x\\n\\n   \\n \\n    \\n        \\n\\n& Your connection to this site is not secure “ICE AND POCSO PORTAL\\n\\nYou should not enter any sensitive information\\n‘on this site (for example, passwords or credit\\ncards), because it could be stolen by attackers.\\nLearn more\\n\\n \\n\\noT eMac\\n\\n   \\n\\n \\n\\ni © Cookies and site data >\\nLI\\n\\n \\n\\na {8} Site settings Ga\\n\\nSoe Ts]\\n\\n \\n\\f", "clean_text": "Amc}coe tt esdpeesq) (a notsecure i ii7.I93.76.243/juveniie/admin/dashboard earde 2a $2 ed abso6=ii7.I93.76.243 x& your connection to this site is not secure \\"ice and pocso portaiyou shouid not enter any sensitive information‘on this site (for exampie, passwords or creditcards), because it couid be stoien by attackers. Ieam moreot emad cookies and site data >iia {b} site settings gasoe ts].", "redacted_text": "Amc}coe tt esdpeesq) (a notsecure i ii7.I93.76.243/juveniie/admin/dashboard earde 2a $2 ed abso6=ii7.I93.76.243 x& your connection to this site is not secure \\"ice and pocso portaiyou shouid not enter any sensitive information‘on this site (for exampie, passwords or creditcards), because it couid be stoien by attackers. Ieam moreot emad cookies and site data >iia {b} site settings gasoe ts]."}}	\N	2026-02-03 06:53:00	\N	6
4	DOC-20260202-9192	test		1	1	1768203050_ee941beea81361a43ae0.pdf	/var/www/html/digitz/writable/uploads/documents/2026/02/1770017003_cfd9e2cb6e3aac93feb7.pdf	1077523	pdf	1	2026-02-02 07:23:24	2026-02-02	active	public	1	\N		\N	\N	2026-02-02 07:23:24	\N	\N
5	DOC-20260202-1758	welcome		1	1	1768203050_ee941beea81361a43ae0.pdf	/var/www/html/digitz/writable/uploads/documents/2026/02/1770019066_d41f0e9143764f486cb0.pdf	1077523	pdf	1	2026-02-02 07:57:46	2026-02-02	active	public	1	\N		\N	\N	2026-02-02 07:57:46	\N	\N
6	DOC-20260202-4694	Residential		2	1	Integrated Bail Management System.pdf	/var/www/html/digitz/writable/uploads/documents/2026/02/1770028789_c1d1f11e43737d181b15.pdf	438826	pdf	1	2026-02-02 10:39:49	2026-02-02	active	confidential	1	\N		{"ocr_text": {"success": true, "metadata": {"line_count": 1, "word_count": 1071, "document_type": "general_document", "contains_tables": false, "paragraph_count": 1, "readability_score": 22, "avg_sentence_length": 12.45, "contains_signatures": true}, "raw_text": "INTEGRATED BAIL MANAGEMENT SYSTEM \\nThe proposed Integrated Bail Management System (IBMS) is a comprehensive solution for \\nstreamlining the bail application process.  \\n1. E-filing of Bail Application: Moving the bail application process online enables quicker \\nsubmission and reduces paperwork. This can potentially speed up the overall process, \\nmaking it more efficient for both applicants and judicial authorities. \\n2. Auto-Scrutinization and Numbering of Bail Applications: Implementing an automated \\nsystem for scrutinizing and numbering bail applications can reduce manual errors and \\nensure consistency in processing. It also helps in organizing and tracking applications more \\neffectively. \\n3. Auto-Generation of Bail Orders: Automating the generation of bail orders saves time for \\njudicial officers and ensures that orders were generated accurately and promptly. This can \\nlead to faster resolution of bail applications. \\n4. Communication with Magistrate Courts for Surety: Facilitating communication between the \\nsystem and magistrate courts for surety details ensures that all necessary information is \\ncollected efficiently. This can help in verifying sureties and expediting the release process. \\n5. Communication with Jail and Police: Automatically communicating bail orders to the jail and \\nPolice through a separate login ensures timely execution of the orders. It minimizes delays in \\nprocessing and enhances coordination between judicial authorities and correctional \\nfacilities. \\n6. Efficient Monitoring: Having a system in place to monitor the compliance of conditions set \\nforth by the court ensures that the accused adheres to their obligations while on bail. This \\ncan include regular reporting to law enforcement, adhering to travel restrictions, or other \\nconditions deemed necessary by the court. \\n \\nModule – I (FILING AND REGISTRATION) \\n1. Automated Data Retrieval: If the bail application is filed based on a crime number, the \\nsystem automatically retrieves information on any previous bail applications filed in any \\ncourts. Moreover, it fetches court orders related to the specified crime number, providing a \\ncomprehensive overview of the case history. \\n2. Automatic Bail Application Generation: Upon completion of data entry, including details of \\nthe crime and FIR, the system generates the bail application automatically. This eliminates \\nthe need for manual drafting, ensuring consistency and saving time. \\n3. Integration with FIR Database: If FIR details are already captured in the relevant court's \\ndatabase, the system retrieves this information automatically. However, if FIR details are not \\navailable, users can upload the FIR directly into the system, ensuring all necessary \\ninformation is accessible for the bail application process. \\n4. Instant Allocation of Bail Application Number: Once the bail application is submitted, the \\nsystem instantly allocates a unique number to it. Simultaneously, the application is posted \\nfor hearing automatically, streamlining the scheduling process.\\n\\n5. Communication with Public Prosecutor and Police Officials: The system automatically sends \\ncopies of the bail application to the public prosecutor and police officials involved in the \\ncase. This ensures all relevant parties are informed promptly. \\n6. Management of Intervening Petitions: If there are any intervening petitions related to the \\nsame crime number, the system consolidates them and communicates them to the \\nconcerned court. This facilitates coordination and prevents redundancy in case proceedings. \\n7. Document Verification Suggestions: If uploaded documents are available, the system \\nprompts court personnel to verify the case before assigning a number. This ensures that all \\nnecessary documentation is in order, minimizing errors and delays. \\nModule 2 (Viewing of Bail Applications and Filing of Counter)  \\n \\n1. Communication with Concerned Parties: Upon filing a bail application, the system \\nautomatically notifies the relevant police officials and the Public Prosecutor. They can then \\naccess the application through this module. \\n2. Submission of Police Response: Police officials can submit their response to the bail \\napplication directly through the system. This response is then reviewed and approved by the \\nPublic Prosecutor, who can either approve it or request additional information from the \\npolice. \\n3. Approval Process: The Public Prosecutor can review the police response and either approve \\nit or request further information. This entire process occurs within the module, eliminating \\nthe need for physical intervention. \\n4. Submission to Court: Once the response is finalized and approved, it is submitted before the \\ncourt through the system. This streamlines the process and reduces administrative burden. \\n \\nModule 3 (Court users)  \\n1.  Viewing Bail Applications and Passing Orders: The concerned court can access bail \\napplications through the module and pass orders accordingly. If bail is allowed, the system \\nautomatically generates the order and affixes an e-signature, ensuring its authenticity. \\n2. Communication of Orders: Orders with conditions are communicated to all parties involved \\nin the case, including the public prosecutor, police officials, and the applicant or their \\nadvocate. This ensures that everyone is informed of the court's decision. \\n3. Forwarding for Surety Compliance: If bail is granted with conditions requiring surety, the \\ncase is forwarded to the concerned magistrate court for surety compliance. This ensures \\nthat the necessary procedures are followed for the release of the accused. \\n4. Surety Compliance by Advocate: Advocates representing the accused can access the case \\nfile through the module and file surety compliance as required by the court. This streamlines \\nthe process and ensures that all necessary documentation is provided promptly.  \\n5. Court: Within this module, the court has the capability to capture the photo and signature of \\nsureties. Additionally, court users can verify the data of sureties to ascertain if they have\\n\\nprovided surety for any other accused individuals. This feature serves to eliminate false \\nsureties and ensure the integrity of the bail process. \\n6. Communication with Jail Authorities and Police: Once surety is verified and updated, the \\nsystem automatically communicates the bail order to the jail authorities and police officials. \\nThis ensures that the release process proceeds smoothly and efficiently. \\nModule 4: (Police and Jail) \\n1. Police Response to Bail Applications: Police authorities can view filed bail applications and \\nfile their responses directly within the module. This eliminates the need to carry physical \\ncase files, enhancing efficiency and reducing paperwork. \\n2. Jail Authorities' Access to Bail Orders: Jail authorities can view bail orders within the \\nmodule and update release details accordingly. This ensures smooth coordination between \\nthe court, police, and jail authorities, facilitating the timely release of the accused. \\n3. Visibility for Police Officials: Police officials also have access to view bail orders within the \\nmodule. This provides transparency and enables them to stay informed about the status of \\nbail applications and releases. \\n4. Updating Compliance: Police officials can update compliance with bail conditions within the \\nmodule. This information is accessible to the court, allowing for verification of condition \\ncompliance. Additionally, when requests for condition relaxation are filed, the system \\nautomatically utilizes the updated compliance data. \\n \\nAPI Integration: \\nAPIs can be deployed to seamlessly interconnect this module with existing systems such as the Case \\nInformation System, CCTNS (Crime and Criminal Tracking Network and Systems), and E-Prison \\nmodule, with the support of the National Informatics Centre (NIC). This integration enables efficient \\ndata exchange and synchronization between the bail management system and these vital databases, \\nenhancing interoperability and streamlining the overall criminal justice process.", "clean_text": "Integrated baii management systemthe proposed integrated baii management system (ibms) is a comprehensive soiution forstreamiining the baii appiication process.I. E - fiiing of baii appiication: moving the baii appiication process oniine enabies quickersubmission and reduces paperwork. This can potentiaiiy speed up the overaii process, making it more effident for both appiicants and judidai authorities.2. Auto - scrutinization and numbering of baii appiications: impiementing an automatedsystem for scrutinizing and numbering baii appiications can reduce manuai errors andensure consistency in processing. It aiso heips in organizing and tracking appiications moreeffectiveiy.3. Auto - generation of baii orders: automating the generation of baii orders saves time forjudidai officers and ensures that orders were generated accurateiy and promptiy. This caniead to faster resoiution of baii appiications.4. Communication with magistrate courts for surety: fadiitating communication between thesystem and magistrate courts for surety detaiis ensures that aii necessary information iscoiiected effidentiy. This can heip in verifying sureties and expediting the reiease process.S. Communication with jaii and poiice: automaticaiiy communicating baii orders to the jaii andpoiice through a separate iogin ensures timeiy execution of the orders. It minimizes deiays inprocessing and enhances coordination between judidai authorities and correctionaifadiities.6. Effident monitoring: having a system in piace to monitor the compiiance of conditions setforth by the court ensures that the accused adheres to their obiigations whiie on baii. Thiscan indude reguiar reporting to iaw enforcement, adhering to travei restrictions, or otherconditions deemed necessary by the court. Moduie - i (fiiing and registration)i. Automated data retrievai: if the baii appiication is fiied based on a crime number, thesystem automaticaiiy retrieves information on any previous baii appiications fiied in anycourts. Moreover, it fetches court orders reiated to the spedfied crime number, providing acomprehensive overview of the case history.2. Automatic baii appiication generation: upon compietion of data entry, induding detaiis ofthe crime and fir, the system generates the baii appiication automaticaiiy. This eiiminatesthe need for manuai drafting, ensuring consistency and saving time.3. Integration with fir database: if fir detaiis are aiready captured in the reievant court'sdatabase, the system retrieves this information automaticaiiy. However, if fir detaiis are notavaiiabie, users can upioad the fir directiy into the system, ensuring aii necessaryinformation is accessibie for the baii appiication process.4. Instant aiiocation of baii appiication number: once the baii appiication is submitted, thesystem instantiy aiiocates a unique number to it. Simuitaneousiy, the appiication is postedfor hearing automaticaiiy, streamiining the scheduiing process.S. Communication with pubiic prosecutor and poiice offidais: the system automaticaiiy sendscopies of the baii appiication to the pubiic prosecutor and poiice offidais invoived in thecase. This ensures aii reievant parties are informed promptiy.6. Management of intervening petitions: if there are any intervening petitions reiated to thesame crime number, the system consoiidates them and communicates them to theconcemed court. This fadiitates coordination and prevents redundancy in case proceedings.7. Document verification suggestions: if upioaded documents are avaiiabie, the systemprompts court personnei to verify the case before assigning a number. This ensures that aiinecessary documentation is in order, minimizing errors and deiays. Moduie 2 (viewing of baii appiications and fiiing of counter)i. Communication with concemed parties: upon fiiing a baii appiication, the systemautomaticaiiy notifies the reievant poiice offidais and the pubiic prosecutor. They can thenaccess the appiication through this moduie.2. Submission of poiice response: poiice offidais can submit their response to the baiiappiication directiy through the system. This response is then reviewed and approved by thepubiic prosecutor, who can either approve it or request additionai information from thepoiice.3. Approvai process: the pubiic prosecutor can review the poiice response and either approveit or request further information. This entire process occurs within the moduie, eiiminatingthe need for physicai intervention.4. Submission to court: once the response is finaiized and approved, it is submitted before thecourt through the system. This streamiines the process and reduces administrative burden. Moduie 3 (court users)i. Viewing baii appiications and passing orders: the concemed court can access baiiappiications through the moduie and pass orders accordingiy. If baii is aiiowed, the systemautomaticaiiy generates the order and affixes an e - signature, ensuring its authentidty.2. Communication of orders: orders with conditions are communicated to aii parties invoivedin the case, induding the pubiic prosecutor, poiice offidais, and the appiicant or theiradvocate. This ensures that everyone is informed of the court's dedsion.3. Forwarding for surety compiiance: if baii is granted with conditions requiring surety, thecase is forwarded to the concemed magistrate court for surety compiiance. This ensuresthat the necessary procedures are foiiowed for the reiease of the accused.4. Surety compiiance by advocate: advocates representing the accused can access the casefiie through the moduie and fiie surety compiiance as required by the court. This streamiinesthe process and ensures that aii necessary documentation is provided promptiy.S. Court: within this moduie, the court has the capabiiity to capture the photo and signature ofsureties. Additionaiiy, court users can verify the data of sureties to ascertain if they haveprovided surety for any other accused individuais. This feature serves to eiiminate faisesureties and ensure the integrity of the baii process.6. Communication with jaii authorities and poiice: once surety is verified and updated, thesystem automaticaiiy communicates the baii order to the jaii authorities and poiice offidais. This ensures that the reiease process proceeds smoothiy and effidentiy. Moduie 4: (poiice and jaii)i. Poiice response to baii appiications: poiice authorities can view fiied baii appiications andfiie their responses directiy within the moduie. This eiiminates the need to carry physicaicase fiies, enhandng effidency and redudng paperwork.2. Jaii authorities' access to baii orders: jaii authorities can view baii orders within themoduie and update reiease detaiis accordingiy. This ensures smooth coordination betweenthe court, poiice, and jaii authorities, fadiitating the timeiy reiease of the accused.3. Visibiiity for poiice offidais: poiice offidais aiso have access to view baii orders within themoduie. This provides transparency and enabies them to stay informed about the status ofbaii appiications and reieases.4. Updating compiiance: poiice offidais can update compiiance with baii conditions within themoduie. This information is accessibie to the court, aiiowing for verification of conditioncompiiance. Additionaiiy, when requests for condition reiaxation are fiied, the systemautomaticaiiy utiiizes the updated compiiance data. Api integration:apis can be depioyed to seamiessiy interconnect this moduie with existing systems such as the caseinformation system, cctns (crime and criminai tracking network and systems), and e - prisonmoduie, with the support of the nationai informatics centre (nic). This integration enabies effidentdata exchange and synchronization between the baii management system and these vitai databases, enhandng interoperabiiity and streamiining the overaii criminai justice process.", "redacted_text": "Integrated baii management systemthe proposed integrated baii management system (ibms) is a comprehensive soiution forstreamiining the baii appiication process.I. E - fiiing of baii appiication: moving the baii appiication process oniine enabies quickersubmission and reduces paperwork. This can potentiaiiy speed up the overaii process, making it more effident for both appiicants and judidai authorities.2. Auto - scrutinization and numbering of baii appiications: impiementing an automatedsystem for scrutinizing and numbering baii appiications can reduce manuai errors andensure consistency in processing. It aiso heips in organizing and tracking appiications moreeffectiveiy.3. Auto - generation of baii orders: automating the generation of baii orders saves time forjudidai officers and ensures that orders were generated accurateiy and promptiy. This caniead to faster resoiution of baii appiications.4. Communication with magistrate courts for surety: fadiitating communication between thesystem and magistrate courts for surety detaiis ensures that aii necessary information iscoiiected effidentiy. This can heip in verifying sureties and expediting the reiease process.S. Communication with jaii and poiice: automaticaiiy communicating baii orders to the jaii andpoiice through a separate iogin ensures timeiy execution of the orders. It minimizes deiays inprocessing and enhances coordination between judidai authorities and correctionaifadiities.6. Effident monitoring: having a system in piace to monitor the compiiance of conditions setforth by the court ensures that the accused adheres to their obiigations whiie on baii. Thiscan indude reguiar reporting to iaw enforcement, adhering to travei restrictions, or otherconditions deemed necessary by the court. Moduie - i (fiiing and registration)i. Automated data retrievai: if the baii appiication is fiied based on a crime number, thesystem automaticaiiy retrieves information on any previous baii appiications fiied in anycourts. Moreover, it fetches court orders reiated to the spedfied crime number, providing acomprehensive overview of the case history.2. Automatic baii appiication generation: upon compietion of data entry, induding detaiis ofthe crime and fir, the system generates the baii appiication automaticaiiy. This eiiminatesthe need for manuai drafting, ensuring consistency and saving time.3. Integration with fir database: if fir detaiis are aiready captured in the reievant court'sdatabase, the system retrieves this information automaticaiiy. However, if fir detaiis are notavaiiabie, users can upioad the fir directiy into the system, ensuring aii necessaryinformation is accessibie for the baii appiication process.4. Instant aiiocation of baii appiication number: once the baii appiication is submitted, thesystem instantiy aiiocates a unique number to it. Simuitaneousiy, the appiication is postedfor hearing automaticaiiy, streamiining the scheduiing process.S. Communication with pubiic prosecutor and poiice offidais: the system automaticaiiy sendscopies of the baii appiication to the pubiic prosecutor and poiice offidais invoived in thecase. This ensures aii reievant parties are informed promptiy.6. Management of intervening petitions: if there are any intervening petitions reiated to thesame crime number, the system consoiidates them and communicates them to theconcemed court. This fadiitates coordination and prevents redundancy in case proceedings.7. Document verification suggestions: if upioaded documents are avaiiabie, the systemprompts court personnei to verify the case before assigning a number. This ensures that aiinecessary documentation is in order, minimizing errors and deiays. Moduie 2 (viewing of baii appiications and fiiing of counter)i. Communication with concemed parties: upon fiiing a baii appiication, the systemautomaticaiiy notifies the reievant poiice offidais and the pubiic prosecutor. They can thenaccess the appiication through this moduie.2. Submission of poiice response: poiice offidais can submit their response to the baiiappiication directiy through the system. This response is then reviewed and approved by thepubiic prosecutor, who can either approve it or request additionai information from thepoiice.3. Approvai process: the pubiic prosecutor can review the poiice response and either approveit or request further information. This entire process occurs within the moduie, eiiminatingthe need for physicai intervention.4. Submission to court: once the response is finaiized and approved, it is submitted before thecourt through the system. This streamiines the process and reduces administrative burden. Moduie 3 (court users)i. Viewing baii appiications and passing orders: the concemed court can access baiiappiications through the moduie and pass orders accordingiy. If baii is aiiowed, the systemautomaticaiiy generates the order and affixes an e - signature, ensuring its authentidty.2. Communication of orders: orders with conditions are communicated to aii parties invoivedin the case, induding the pubiic prosecutor, poiice offidais, and the appiicant or theiradvocate. This ensures that everyone is informed of the court's dedsion.3. Forwarding for surety compiiance: if baii is granted with conditions requiring surety, thecase is forwarded to the concemed magistrate court for surety compiiance. This ensuresthat the necessary procedures are foiiowed for the reiease of the accused.4. Surety compiiance by advocate: advocates representing the accused can access the casefiie through the moduie and fiie surety compiiance as required by the court. This streamiinesthe process and ensures that aii necessary documentation is provided promptiy.S. Court: within this moduie, the court has the capabiiity to capture the photo and signature ofsureties. Additionaiiy, court users can verify the data of sureties to ascertain if they haveprovided surety for any other accused individuais. This feature serves to eiiminate faisesureties and ensure the integrity of the baii process.6. Communication with jaii authorities and poiice: once surety is verified and updated, thesystem automaticaiiy communicates the baii order to the jaii authorities and poiice offidais. This ensures that the reiease process proceeds smoothiy and effidentiy. Moduie 4: (poiice and jaii)i. Poiice response to baii appiications: poiice authorities can view fiied baii appiications andfiie their responses directiy within the moduie. This eiiminates the need to carry physicaicase fiies, enhandng effidency and redudng paperwork.2. Jaii authorities' access to baii orders: jaii authorities can view baii orders within themoduie and update reiease detaiis accordingiy. This ensures smooth coordination betweenthe court, poiice, and jaii authorities, fadiitating the timeiy reiease of the accused.3. Visibiiity for poiice offidais: poiice offidais aiso have access to view baii orders within themoduie. This provides transparency and enabies them to stay informed about the status ofbaii appiications and reieases.4. Updating compiiance: poiice offidais can update compiiance with baii conditions within themoduie. This information is accessibie to the court, aiiowing for verification of conditioncompiiance. Additionaiiy, when requests for condition reiaxation are fiied, the systemautomaticaiiy utiiizes the updated compiiance data. Api integration:apis can be depioyed to seamiessiy interconnect this moduie with existing systems such as the caseinformation system, cctns (crime and criminai tracking network and systems), and e - prisonmoduie, with the support of the nationai informatics centre (nic). This integration enabies effidentdata exchange and synchronization between the baii management system and these vitai databases, enhandng interoperabiiity and streamiining the overaii criminai justice process."}}	\N	2026-02-02 10:39:49	\N	\N
\.


--
-- Data for Name: mst_complex; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mst_complex (complex_code, complex_name, complex_lname, judicial_taluk_name, judicial_taluk_lname, revenue_taluk_lname, display, created_at, last_modified, district) FROM stdin;
TNTRLC14	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT COMPLEX, UTHUKOTTAI	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்ற வளாகம், ஊத்துக்கோட்டை	UTHUKOTTAI	ஊத்துக்கோட்டை	TIRUVALLUR	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	1
TNTRLC01	COMBINED COURT BUILDING, TIRUVALLUR	ஒருங்கிணைந்த நீதிமன்ற வளாகம், திருவள்ளூர்	TIRUVALLUR	திருவள்ளூர்	TIRUVALLUR	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	1
TNTRLC02	COMBINED COURT BUILDING, POONAMALLEE	ஒருங்கிணைந்த நீதிமன்ற வளாகம், பூவிருந்தவல்லி	POONAMALLEE	பூவிருந்தவல்லி	TIRUVALLUR	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	1
TNTRLC03	JUDICIAL MAGISTRATE FAST TRACK MAGISTERIAL LEVEL COURT COMPLEX, POONAMALLEE	குற்றவியல் நடுவர், விரைவு நீதிமன்றம், பூவிருந்தவல்லி	POONAMALLEE	பூவிருந்தவல்லி	TIRUVALLUR	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	1
TNTRLC04	COMBINED COURT BUILDING, PONNERI	ஒருங்கிணைந்த நீதிமன்ற வளாகம், பொன்னேரி	PONNERI	பொன்னேரி	PONNERI	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	1
TNTRLC05	DISTRICT MUNSIF COURT COMPLEX, PONNERI	மாவட்ட உாிமையியல் நீதிமன்ற வளாகம், பொன்னேரி	PONNERI	பொன்னேரி	PONNERI	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	1
TNTRLC06	JUDICIAL MAGISTRATE NO. 1 COURT COMPLEX, PONNERI	குற்றவியல் நடுவர் எண்.1  நீதிமன்ற வளாகம், பொன்னேரி	PONNERI	பொன்னேரி	PONNERI	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	1
TNTRLC07	JUDICIAL MAGISTRATE NO. 2 COURT COMPLEX, PONNERI	குற்றவியல் நடுவர் எண்.2  நீதிமன்ற வளாகம், பொன்னேரி	PONNERI	பொன்னேரி	PONNERI	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	1
TNTRLC08	COMBINED COURT BUILDING, AMBATTUR	ஒருங்கிணைந்த நீதிமன்ற வளாகம், அம்பத்தூர்	AMBATTUR	அம்பத்தூர்	CENTRAL CHENNAI DIVISION	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	1
TNTRLC09	COMBINED COURT BUILDING, TIRUTTANI	ஒருங்கிணைந்த நீதிமன்ற வளாகம், திருத்தணி	TIRUTTANI	திருத்தணி	TIRUTTANI	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	1
TNTRLC10	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT COMPLEX, MADHAVARAM	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்ற வளாகம், மாதாவரம்	MADHAVARAM	மாதாவரம்	NORTH CHENNAI DIVISION	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	1
TNTRLC11	COMBINED COURT BUILDING, TIRUVOTTIYUR	ஒருங்கிணைந்த நீதிமன்ற வளாகம்,திருவொற்றியூர்	TIRUVOTTIYUR	திருவொற்றியூர்	NORTH CHENNAI DIVISION	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	1
TNTRLC12	DISTRICT MUNSIF CUM JUDICIAL COURT COURT COMPLEX, GUMMDIPOONDI	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்ற வளாகம், கும்மிடிப்பூண்டி	GUMMIDIPOONDI	கும்மிடிப்பூண்டி	PONNERI	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	1
TNTRLC13	DISTRICT CUM JUDICIAL MAGISTRATE COURT COMPLEX, PALLIPATTU	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்ற வளாகம், பள்ளிப்பட்டு	PALLIPET	பள்ளிப்பட்டு	TIRUTTANI	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	1
TNCHC02	Court of Small Causes	சிறிய காரணங்களின் நீதிமன்றம்	Chennai	சென்னை	Chennai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	2
TNCHC09	Bomb Blast Court, Ponnamallee	குண்டுவெடிப்பு நீதிமன்றம்	Ponnamallee	பூந்தமல்லி	Chennai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	2
TNCHC08	Juvenile Justice Board, Kellys	சிறார் நீதிமன்றம் 	Purasawalkam	புரசைவாக்கம் 	Chennai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	2
TNCHC07	Metropolitan Magistrate Court , Saidapet	மெட்ரோபாலிட்டன் மாஜிஸ்திரேட் நீதிமன்றங்கள், சைதாப்பேட்டை	Saidapet	சைதாப்பேட்டை	Chennai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	2
TNCHC06	Metropolitan Magistrate Court  , George Town	ஜார்ஜ்டவுண் பெருநகர குற்றவியல் நடுவர் நீதிமன்றங்கள்	George Town	ஜார்ஜ்டவுண்	Chennai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	2
TNCHC05	Chief Metropolitan Magistrate Court , Egmore	தலைமை பெருநகர மாஜிஸ்திரேட்	Egmore	எழும்பூர்	Chennai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	2
TNCHC04	Fast track Court Complex  (Singaravelar Maligai)	விரைவு நீதிமன்றங்கள் சிங்காரவேலர் மாளிகை	Chennai	சென்னை	Chennai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	2
TNCHC03	Allikulam Commercial Complex	அல்லிகுளம் வணிக வளாகம்	Chennai	சென்னை	Chennai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	2
TNCHC01	City Civil Court 	சிட்டி சிவில்  மற்றும் அமர்வு நீதிமன்றம்	Chennai	சென்னை	Chennai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	2
TNHCC01	High Court, Madras	\N	\N	\N	\N	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	2
TNKPC03	Single Court Complex, Judicial Magistrate Court No.II, Kancheepuram	ஒற்றை நீதிமன்ற வளாகம், குற்றவியல் நடுவா்நீதிமன்றம் எண். 2, காஞ்சிபுரம்	Kancheepuram	காஞ்சிபுரம்	Kancheepuram	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	3
TNKPC04	Single Court Complex, Labour Court, Kancheepuram	ஒற்றை நீதிமன்ற வளாகம், தொழிலாளர் நீதிமன்றம், காஞ்சிபுரம்	Kancheepuram	காஞ்சிபுரம்	Kancheepuram	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	3
TNKPC05	Combined Court Building, Sriperumbudur	ஒருங்கிணைந்த நீதிமன்றக் வளாகம், ஸ்ரீபெரும்புதூர்	Sriperumbudur	ஸ்ரீபெரும்புதூர்	Sriperumbudur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	3
TNKPC01	Combined Court Building, Kancheepuram	ஒருங்கிணைந்த நீதிமன்றக் வளாகம், காஞ்சிபுரம்	Kancheepuram	காஞ்சிபுரம்	Kancheepuram	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	3
TNKPC02	Single Court Complex, Judicial Magistrate Court No.I, Kancheepuram	ஒற்றை நீதிமன்ற வளாகம், குற்றவியல் நடுவா்நீதிமன்றம் எண். 1, காஞ்சிபுரம்	Kancheepuram	காஞ்சிபுரம்	Kancheepuram	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	3
TNKPC06	DM Cum JM Court Complex, Uthiramerur	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், உத்திரமேரூர்.	Uthiramerur	உத்திரமேரூர்	Uthiramerur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	3
TNDPC06	District Munsif and Judicial Magistrate Court Complex, Pappireddipatty	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றவளாகம், பாப்பிரெட்டிப்பட்டி	Pappireddipatty	பாப்பிரெட்டிப்பட்டி	Pappireddipatty	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	5
TNDPC07	Sub Court Complex, Pappireddipatty	சார்பு நீதிமன்ற வளாகம், பாப்பிரெட்டிப்பட்டி	Pappireddipatty	பாப்பிரெட்டிப்பட்டி	Pappireddipatty	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	5
TNDPC08	District Munsif cum Judicial Magistrate Court Complex, Karimangalam	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றவளாகம், காரிமங்கலம்	Karimangalam	காரிமங்கலம்	Karimangalam	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	5
TNDPC02	Combined Court Complex, Kadamadai Housing Board, Palacode	ஒருங்கிணைந்த நீதிமன்ற வளாகம்,பாலக்கோடு	Palacode	பாலக்கோடு	Palacode	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	5
TNDPC03	Combined Court Complex, Harur	ஒருங்கிணைந்த நீதிமன்ற வளாகம், அரூர்	Harur	அரூர்	Harur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	5
TNDPC04	Judicial Magistrate Court Complex, Harur	குற்றவியல் நடுவா்நீதிமன்ற வளாகம், அரூர்	Harur	அரூர்	Harur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	5
TNDPC05	District Munsif cum Judicial Magistrate Court Complex, Pennagaram	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றவளாகம், பென்னாகரம்	Pennagaram	பென்னாகரம்	Pennagaram	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	5
TNDPC01	Combined Court Buildings, Thadangam, Dharmapuri	ஒருங்கிணைந்த நீதிமன்ற கட்டிடங்கள், தடங்கம், தருமபுரி	Dharmapuri	தருமபுரி	Dharmapuri, Nallampalli	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	5
TNTMC08	Sub Court,Vandavasi	சார்பு நீதிமன்றம், வந்தவாசி	Vandavasi	வந்தவாசி	Vandavasi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	6
TNTMC09	Combined Court Building,Vandavasi	ஒருங்கிணைந்த நீதிமன்றம் வளாகம், வந்தவாசி	Vandavasi	வந்தவாசி	Vandavasi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	6
TNTMC07	District Munsif cum Judicial Magistrate Court Complex,Thandrampattu	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், தண்டராம்பட்டு	Thandrampattu	தண்டராம்பட்டு	Thandrampattu	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	6
TNTMC06	Combined Court Building,Polur	ஒருங்கிணைந்த நீதிமன்றம் வளாகம்,போளூர்	Polur	போளூர்	Polur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	6
TNTMC05	District Munsif cum Judicial Magistrate Court Complex,Kalasapakkam	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், கலசப்பாக்கம்	Kalasapakkam	கலசப்பாக்கம்	Kalasapakkam	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	6
TNTMC04	Combined Court Building,Cheyyar	ஒருங்கிணைந்த நீதிமன்றம் வளாகம்,செய்யார்	Cheyyar	செய்யார்	Cheyyar	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	6
TNTMC03	Combined Court Building,Chengam	ஒருங்கிணைந்த நீதிமன்றம் வளாகம்,செங்கம்	Chengam	செங்கம்	Chengam	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	6
TNTMC02	Combined Court Building,Arani	ஒருங்கிணைந்த நீதிமன்றம் வளாகம்,ஆரணி	Arani	ஆரணி	Arani	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	6
TNTMC01	Combined Court,Building,Tiruvannamalai	ஒருங்கிணைந்த நீதிமன்றம் வளாகம், திருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	Tiruvannamalai	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	6
TNVPC02	Combined Court Complex,Tindivanam	ஒருங்கிணைந்த நீதிமன்ற வளாகம், திண்டிவனம்	Tindivanam	திண்டிவனம்	Tindivanam	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	7
TNVPC01	Combined Court Complex,Villupuram	ஒருங்கிணைந்த நீதிமன்ற வளாகம், விழுப்புரம்	Viluppuram	விழுப்புரம்	Viluppuram	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	7
TNVPC06	District Munsif cum Judicial Magistrate Court, Thiruvennainallur	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், திருவெண்ணெய்நல்லூர்	Thiruvennainallur	திருவெண்ணெய்நல்லூர்	Thiruvennainallur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	7
TNVPC05	District Munsif cum Judicial Magistrate Court, Vikravandi	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், விக்கிரவாண்டி	Vikravandi	விக்கிரவாண்டி	Vikravandi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	7
TNVPC04	District Munsif cum Judicial Magistrate Court, Vanur	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், வானூர்	Vanur	வானூர்	Vanur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	7
TNVPC03	Combined Court Complex.Gingee	ஒருங்கிணைந்த நீதிமன்ற வளாகம், செஞ்சி	Gingee	செஞ்சி	Gingee	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	7
TNSAC03	Combined Court Building, Attur	ஒருங்கிணைந்த நீதிமன்ற வளாகம்,  ஆத்தூர்	Attur	ஆத்தூர்	Attur, Pethanaickenpalayam, Gangavalli, Thalivasal	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	8
TNSAC09	District Munsif cum Judicial Magistrate, Yercaud	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், ஏற்காடு	Yercaud	ஏற்காடு	Yercaud	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	8
TNSAC02	Combined Court Building, Mettur	ஒருங்கிணைந்த நீதிமன்ற வளாகம், மேட்டுர்	Mettur	மேட்டுர்	Mettur, Omalur and Kadayampatti	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	8
TNSAC08	District Munsif cum Judicial Magistrate, Edappadi	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், எடப்பாடி	Edappadi	எடப்பாடி	Edappadi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	8
TNSAC01	Combined Court Building, Salem	ஒருங்கிணைந்த நீதிமன்ற வளாகம், சேலம்.	Salem	சேலம்	Salem, Salem West, Salem South, Yercuad, Vazhpadi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	8
TNSAC07	District Munsif cum Judicial Magistrate, Vazhapadi	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், வாழப்பாடி	Vazhapadi	வாழப்பாடி	Vazhpadi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	8
TNSAC06	Combined Court Building, Omalur	ஒருங்கிணைந்த நீதிமன்ற வளாகம், ஓமலூர்	Omalur	ஓமலூர்	Omalur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	8
TNSAC05	Combined Court Building, Sankari	ஒருங்கிணைந்த நீதிமன்ற வளாகம், சங்ககிரி	Sankari	சங்ககிரி	Sankari and Edappadi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	8
TNSAC04	Judicial Magistrate (FTC Level), Attur	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் (விரைவு நீதிமன்றம்), ஆத்தூர்	Attur	ஆத்தூர்	Attur, Pethanaickenpalayam, Gangavalli, Thalivasal	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	8
TNEDC08	District Munsif Court Complex, Anthiyur	மாவட்ட உரிமையியல் நீதிமன்ற வளாகம், அந்தியூர்	Anthiyur	அந்தியூர்	Anthiyur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	10
TNEDC01	Combined Court building, Erode	ஒருங்கிணைந்த நீதிமன்ற வளாகம், ஈரோடு	Erode	 ஈரோடு	Erode	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	10
TNEDC02	New Combined Court building, Erode	புதிய ஒருங்கிணைந்த நீதிமன்ற வளாகம், ஈரோடு	Erode	 ஈரோடு	Erode	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	10
TNEDC03	Sub Court Complex, Sathyamangalam	சார்பு நீதிமன்ற வளாகம், சத்தியமங்கலம்	Sathyamangalam	சத்தியமங்கலம்	Sathyamangalam	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	10
TNEDC04	Combined Court complex, Gobichettipalayam	ஒருங்கிணைந்த நீதிமன்ற வளாகம், கோபிசெட்டிபாளையம்	Gobichettipalayam	கோபிசெட்டிபாளையம்	Gobichettipalayam	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	10
TNEDC05	Combined Court complex, Bhavani	ஒருங்கிணைந்த நீதிமன்ற வளாகம், பவானி	Bhavani	பவானி	Bhavani	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	10
TNEDC06	Combined Court building, Perundurai	ஒருங்கிணைந்த நீதிமன்ற வளாகம், பெருந்துறை	Perundurai	பெருந்துறை	Perundurai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	10
TNEDC07	DM-CUM-JM Court Complex, Kodumudi	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்ற வளாகம், கொடுமுடி	Kodumudi	கொடுமுடி	Kodumudi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	10
TNNSC02	Labour Court Complex, Udhagamandalam	தொழிலாளர் நல  நீதிமன்ற வளாகம், உதகமண்டலம்	Udhagamandalam	உதகமண்டலம்	Udhagamandalam	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	11
TNNSC03	Sub Court Complex, Coonoor	சார்பு நீதிமன்ற வளாகம், குன்னூர்	Coonoor	குன்னூர்	Coonoor	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	11
TNNSC04	Judicial Magistrate Court  Complex, Coonoor	குற்றவியல் நடுவர் நீதிமன்ற வளாகம், குன்னூர்	Coonoor	குன்னூர்	Coonoor	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	11
TNNSC05	District Munsif-cum-Judicial Magistrate Court  Complex,Kotagiri	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்ற வளாகம், கோத்தகிரி	Kotagiri	கோத்தகிரி	Kotagiri	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	11
TNNSC06	Principal District Munsif-cum-Judicial Magistrate Court  Complex,Gudalur	முதன்மை மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்ற வளாகம்,கூடலூர்	Gudalur	கூடலூர்	Gudalur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	11
TNNSC07	Judicial Magistrate Court  Complex,Pandalur	குற்றவியல் நடுவர் நீதிமன்ற வளாகம்,பந்தலூர்	Pandalur	பந்தலூர்	Pandalur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	11
TNNSC01	Combined Court Complex, Udhagamandalam	ஒருங்கிணைந்த நீதிமன்ற வளாகம், உதகமண்டலம்	Udhagamandalam	உதகமண்டலம்	Udhagamandalam	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	11
TNCBC10	District Munsif and Judicial Magistrate Court, Madukkarai	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், மதுக்கரை	Madukkarai	மதுக்கரை	Madukkarai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	12
TNTPC05	Combined Court Campus,  Manapparai	ஒருங்கிணைந்த நீதிமன்ற வளாகம், மணப்பாறை	Manapparai	Manapparai	MANAPPARAI	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	15
TNCBC11	District Munsif and Judicial Magistrate Court, Annur	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், அன்னூர்	Annur	அன்னூர்	Annur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	12
TNCBC03	Commercial Court Complex, Coimbatore	வணிக நீதிமன்ற வளாகம், கோயம்புத்தூர்	Coimbatore	கோயம்புத்தூர்	Coimbatore North	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	12
TNCBC04	Combined Court Building, Mettupalayam	ஒருங்கிணைந்த நீதிமன்றக் கட்டிடம், மேட்டுப்பாளையம்	Mettupalayam	மேட்டுப்பாளையம்	Mettupalayam	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	12
TNCBC05	Sub Court Complex, Pollachi	சார்பு நீதிமன்ற வளாகம், பொள்ளாச்சி	Pollachi	பொள்ளாச்சி	Pollachi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	12
TNCBC06	Judicial Magistrate Court - I and Principal District Munsif Court Complex, Pollachi	குற்றவியல் நடுவர் நீதிமன்றம் எண். 1 மற்றும் முதன்மை மாவட்ட உரிமையியல் நீதிமன்ற வளாகம், பொள்ளாச்சி	Pollachi	பொள்ளாச்சி	Pollachi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	12
TNCBC07	Judicial Magistrate Court - II and Additional District Munsif Court Complex, Pollachi	குற்றவியல் நடுவர் நீதிமன்றம் எண். 2 மற்றும் கூடுதல் மாவட்ட உரிமையியல் நீதிமன்ற வளாகம், பொள்ளாச்சி	Pollachi	பொள்ளாச்சி	Pollachi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	12
TNCBC08	District Munsif and Judicial Magistrate Court, Sulur	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், சூலூர்	Sulur	சூலூர்	Sulur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	12
TNCBC09	District Munsif cum Judicial Magistrate Court, Valparai	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், வால்பாறை	Valparai	வால்பாறை	Valparai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	12
TNCBC01	Combined Court Complex, Coimbatore	ஒருங்கிணைந்த நீதிமன்ற வளாகம், கோயம்புத்தூர்	Coimbatore	கோயம்புத்தூர்	Coimbatore North	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	12
TNCBC02	Bomb Blast Court, Coimbatore	குண்டுவெடிப்பு நீதிமன்றம், கோவை	Coimbatore	கோயம்புத்தூர்	Coimbatore North	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	12
TNDGC05	Combined Court Complex, Kodaikanal	ஒருங்கிணைந்த நீதிமன்ற வளாகம், கொடைக்கானல்	Kodaikanal	கொடைக்கானல்	Kodaikanal	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	13
TNDGC08	District Munsif Court Complex, Nilakottai	மாவட்ட உரிமையியல் நீதிமன்ற வளாகம், நிலக்கோட்டை	Nilakottai	நிலக்கோட்டை	Nilakottai	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	13
TNDGC04	Combined Court Complex, Vedasandur	ஒருங்கிணைந்த நீதிமன்ற வளாகம், வேடசந்தூர்	Vedasandur	வேடசந்தூர்	Vedasandur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	13
TNDGC09	Judicial Magistrate Court Complex, Nilakottai	 குற்றவியல் நீதித்துறை நடுவர் நீதிமன்ற வளாகம், நிலக்கோட்டை	Nilakottai	நிலக்கோட்டை	Nilakottai	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	13
TNDGC01	Combined Court Complex, Dindigul	ஒருங்கிணைந்த நீதிமன்ற வளாகம், திண்டுக்கல்	Dindigul	திண்டுக்கல்	Dindigul	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	13
TNDGC02	Combined Court Complex, Palani	ஒருங்கிணைந்த நீதிமன்ற வளாகம், பழனி	Palani	பழனி	Palani	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	13
TNDGC03	Combined Court Complex, Oddanchathiram	ஒருங்கிணைந்த நீதிமன்ற வளாகம், ஒட்டன்சத்திரம்	Oddanchathiram	ஒட்டன்சத்திரம்	Oddanchathiram	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	13
TNDGC07	District Munsif - Cum - Judicial Magistrate Court Complex, Athoor	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்ற வளாகம், ஆத்தூர்	Athoor	ஆத்தூர்	Athoor	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	13
TNDGC06	District Munsif - Cum - Judicial Magistrate Court Complex, Natham	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்ற வளாகம், நத்தம்	Natham	நத்தம்	Natham	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	13
TNKRC01	Combined Court Building , Karur	ஒருங்கிணைந்த நீதிமன்ற வளாகம்,கரூர்.	Karur	கரூர்	Thanthonimalai 	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	14
TNKRC05	DM Cum JM Court Complex, Krishnarayapuram	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், கிருஷ்ணராயபுரம்	Krishnarayapuram	கிருஷ்ணராயபுரம்	Krishnarayapuram	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	14
TNKRC03	DM Cum JM Court Complex, Aravakurichi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், அரவக்குறிச்சி	Aravakurichi	அரவக்குறிச்சி	Aravakurichi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	14
TNKRC02	Combined Court Building , Kulithalai	ஒருங்கிணைந்த நீதிமன்ற வளாகம்,குளித்தலை.	Kulithalai	குளித்தலை	Kulithalai	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	14
TNKRC04	Additional Mahila Court @ Magistrate Level,Court Comlex , Karur	கூடுதல் மகளிர் நீதிமன்றம் குற்றவியல் நீதிமன்றம், கரூர்	Karur	கரூர்	Thanthonimalai 	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	14
TNTPC04	Combined Court Campus, Musiri	ஒருங்கிணைந்த நீதிமன்ற வளாகம், முசிறி	Musiri	Musiri	MUSIRI	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	15
TNTPC06	District Munsif Cum Judicial Magistrate Court, Srirangam 	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், திருவரங்கம்	Srirangam	Srirangam	SRIRANGAM	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	15
TNTPC07	District Munsif Cum Judicial Magistrate Court, Thottiyam	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், தொட்டியம்	Thottiyam	Thottiyam	THOTTIYAM	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	15
TNTPC08	Sub Court , Musiri	சார்பு  நீதிமன்றம், முசிறி	Musiri	Musiri	MUSIRI	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	15
TNTPC01	 Combined Court Campus, Cantonment ,  Tiruchirappalli-620001	ஒருங்கிணைந்த நீதிமன்ற வளாகம், கண்டோன்மென்ட், திருச்சிராப்பள்ளி-620001	Tiruchirappalli	திருச்சிராப்பள்ளி	TIRUCHIRAPPALLI WEST	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	15
TNTPC02	Combined Court Building, Lalgudi	ஒருங்கிணைந்த நீதிமன்றக் கட்டிடம், லால்குடி	Lalgudi	Lalgudi	LALGUDI	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	15
TNTPC03	Combined Court Campus,  Thuraiyur	ஒருங்கிணைந்த நீதிமன்ற வளாகம், துறையூர்	Thuraiyur	Thuraiyur	THURAIYUR	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	15
TNPBC02	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT, VEPPANTHATTAI.	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதிமன்றம், வேப்பந்தட்டை.	VEPPANTHATTTAI	வேப்பந்தட்டை	VEPPANTHATTAI	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	16
TNPBC01	COMBINED COURTS BUILDING, PERAMBALUR.	ஒருங்கினைந்த நீதிமன்ற வளாகம், பெரம்பலூர்.	PERAMBALUR	பெரம்பலூர்	PERAMBALUR	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	16
TNPBC03	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT, KUNNAM.	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதிமன்றம், குன்னம்.	KUNNAM	குன்னம்	KUNNAM	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	16
TNALC01	Combined Court Building , Ariyalur	ஒருங்கிணைந்த நீதிமன்ற வளாகம், அரியலூர்	Ariyalur	அரியலூர்	Ariyalur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	17
TNALC02	Fast Track Mahila Court Complex , Ariyalur	விரைவு மகிளா நீதிமன்ற வளாகம், அரியலூர்	Ariyalur	அரியலூர்	Ariyalur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	17
TNALC03	Chief Judicial Magistrate Court Complex, Ariyalur	தலைமை குற்றவியல் நீதிமன்ற வளாகம், அரியலூர்	Ariyalur	அரியலூர்	Ariyalur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	17
TNALC04	Family Court Complex, Ariyalur	குடும்பநல நீதிமன்ற வளாகம்,  அரியலூர்	Ariyalur	அரியலூர்	Ariyalur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	17
TNALC05	Combined Court Building , Jayankondam	ஒருங்கிணைந்த நீதிமன்ற வளாகம், ஜெயங்கொண்டம்	Jayankondam	ஜெயங்கொண்டம்	Jeyankondam	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	17
TNALC06	DM Cum JM Court Complex, Sendurai	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்ற வளாகம்,, செந்துறை	Sendurai	செந்துறை	Sendurai	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	17
TNCDC07	Combined Court Complex, Neyveli	ஒருங்கிணைந்த நீதிமன்ற வளாகம், நெய்வேலி	Neyveli	நெய்வேலி	Kurinjipadi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	18
TNCDC09	District Musif cum Judicial Magistrate Court, Kattumannarkoil	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், காட்டுமன்னார்கோயில்	Kattumannarkoil	காட்டுமன்னார்கோயில்	Kattumannarkoil	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	18
TNCDC10	District Musif cum Judicial Magistrate Court, Kurinjipadi	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், குறிஞ்சிப்பாடி	Kurinjipadi	குறிஞ்சிப்பாடி	Kurinjipadi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	18
TNCDC03	Combined Court Complex,Virudhachalam	ஒருங்கிணைந்த நீதிமன்ற வளாகம், விருத்தாசலம்	Virudhachalam	விருத்தாசலம்	Virudhachalam	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	18
TNCDC02	New Combined Court Complex, Cuddalore	புதிய ஒருங்கிணைந்த நீதிமன்ற வளாகம், கடலூர்	Cuddalore	கடலூர்	Cuddalore	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	18
TNCDC05	Combined Court Complex,Panruti	ஒருங்கிணைந்த நீதிமன்ற வளாகம், பண்ருட்டி	Panruti	 பண்ருட்டி	Panruti	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	18
TNCDC06	Combined Court Complex,Tittakudi	ஒருங்கிணைந்த நீதிமன்ற வளாகம், திட்டக்குடி	Tittakudi	திட்டக்குடி	Tittakudi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	18
TNCDC08	District Musif cum Judicial Magistrate Court, Parangipettai	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், பரங்கிப்பேட்டை	Parangipettai	பரங்கிப்பேட்டை	Bhuvanagiri	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	18
TNCDC01	Principal District and Sessions Court Comlex, Cuddalore	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிமன்ற வளாகம், கடலூர்	Cuddalore	கடலூர்	Cuddalore	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	18
TNCDC04	Combined Court Complex,Chidamabaram	ஒருங்கிணைந்த நீதிமன்ற வளாகம், சிதம்பரம்	Chidambaram	சிதம்பரம்	Chidambaram	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	18
TNNGC03	Single Court Complex, Kilvellur	ஒற்றை நீதிமன்ற வளாகம், கீழ்வேளூர்	 Kilvellur	கீழ்வேளூர்	 Kilvellur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	19
TNNGC02	Single Court Complex, Vedaranyam	ஒற்றை நீதிமன்ற வளாகம், வேதாரண்யம்	Vedaranyam	வேதாரண்யம்	Vedaranyam	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	19
TNNGC01	Combiend Court Complex, Nagapattinam	ஒருங்கிணைந்த நீதிமன்ற வளாகம், நாகப்பட்டினம்	Nagapattinam	 நாகப்பட்டினம்	Nagapattinam	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	19
TNTVC10	District Munsif - Cum - Judicial Magistrate Court Complex, Kodavasal	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்ற வளாகம், குடவாசல்	Kodavasal	குடவாசல்	Kodavasal	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	20
TNVRC06	Combined Court Buildings, Rajapalayam	ஒருங்கிணைந்த நீதிமன்ற கட்டிடங்கள், ராஜபாளையம்	Rajapalayam	ராஜபாளையம்	Rajapalayam	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	26
TNTVC09	District Munsif - Cum - Judicial Magistrate Court Complex, Valangaiman	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்ற வளாகம், வலங்கைமான் 	Valangaiman	வலங்கைமான் 	Valangaiman	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	20
TNTVC08	District Munsif - Cum - Judicial Magistrate Court Complex, Nannilam	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்ற வளாகம், நன்னிலம்	Nannilam	நன்னிலம்	Nannilam	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	20
TNTVC07	District Munsif - Cum - Judicial Magistrate Court Complex, Needamangalam	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்ற வளாகம், நீடாமங்கலம்	Needamangalam	நீடாமங்கலம்	Needamangalam	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	20
TNTVC06	Combined Court Complex, Thiruthuraipoondi	ஒருங்கிணைந்த நீதிமன்ற வளாகம், திருத்துறைப்பூண்டி	Thiruthuraipoondi	திருத்துறைப்பூண்டி	Thiruthuraipoondi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	20
TNTVC05	Judicial Magistrates Court Complex, Mannargudi	குற்றவியல் நடுவர் நீதிமன்ற வளாகம், மன்னார்குடி	Mannargudi	 மன்னார்குடி	Mannargudi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	20
TNTVC04	District Munsif Court Complex, Mannargudi	மாவட்ட உரிமையியல் நீதிமன்ற வளாகம், மன்னார்குடி	Mannargudi	 மன்னார்குடி	Mannargudi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	20
TNTVC01	Combined Court Complex, Tiruvarur	ஒருங்கிணைந்த நீதிமன்ற வளாகம், திருவாரூர்	Tiruvarur	 திருவாரூர்	Tiruvarur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	20
TNTVC02	Additional Mahila Court(JM level) Complex, Tiruvaur	கூடுதல் மகளிர் நீதிமன்ற வளாகம் (குற்றவியல் நீதித்துறை நடுவர்), திருவாரூர்	Tiruvarur	 திருவாரூர்	Tiruvarur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	20
TNTVC03	Family Court and Subordinate Court Complex, Mannargudi	குடும்பநல நீதிமன்றம் மற்றும் சார்பு நீதிமன்ற வளாகம், மன்னார்குடி	Mannargudi	 மன்னார்குடி	Mannargudi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	20
TNPDC13	District Munsif cum Judicial Magistate Court Complex, Viralimalai	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், விராலிமலை	Viralimalai	விராலிமலை	Viralimalai	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	22
TNPDC02	Mahila Court Complex, Pudukkottai	மகிளா நீதிமன்ற வளாகம், புதுக்கோட்டை	Pudukkottai	புதுக்கோட்டை	Pudukkottai	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	22
TNPDC03	Combined Court Complex, Aranthangi	ஒருங்கிணைந்த நீதிமன்ற வளாகம், அறந்தாங்கி	Aranthangi	அறந்தாங்கி	Aranthangi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	22
TNPDC01	Combine Court Complex, Pudukkottai	ஒருங்கிணைந்த நீதிமன்ற வளாகம், புதுக்கோட்டை	Pudukkottai	புதுக்கோட்டை	Pudukkottai	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	22
TNPDC04	Combined Court Complex, Keeranur	ஒருங்கிணைந்த நீதிமன்ற வளாகம், கீரனூர்	Keeranur	கீரனூர்	Kulathur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	22
TNPDC05	Judicial Magistrate Court Complex, Keeranur	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம்,\nகீரனூர்	Keeranur	கீரனூர்	Kulathur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	22
TNPDC06	Combined Court Complex, Thirumayam	ஒருங்கிணைந்த நீதிமன்ற வளாகம், திருமயம்	Thirumayam	திருமயம்	Thirumayam	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	22
TNPDC07	District Munsif cum Judicial Magistate Court Complex, Illuppur	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம்,\nஇலுப்பூர்	Illuppur	இலுப்பூர்	Illuppur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	22
TNPDC08	District Munsif cum Judicial Magistate Court Complex, Alangudi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், \nஆலங்குடி	Alangudi	ஆலங்குடி	Alangudi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	22
TNPDC09	District Munsif cum Judicial Magistate Court Complex, Gandharvakottai	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், கந்தர்வக்கோட்டை	Gandharvakottai	கந்தர்வக்கோட்டை	Gandharvakottai	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	22
TNPDC10	District Munsif cum Judicial Magistate Court Complex, Ponnamaravathy	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், பொன்னமராவதி	Ponnamaravathy	பொன்னமராவதி	Ponnamaravathy	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	22
TNTHC04	Combined Court Complex, Bodinayakkanur	ஒருங்கிணைந்த நீதிமன்ற வளாகம், போடிநாயக்கனூர்	Bodinayakkanur	போடிநாயக்கனூர்	Bodinayakkanur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	25
TNPDC11	District Munsif cum Judicial Magistate Court Complex, Karambakudi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், கறம்பக்குடி	Karambakudi	கறம்பக்குடி	Karambakudi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	22
TNPDC12	District Munsif cum Judicial Magistate Court Complex, Manamelkudi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், மணமேல்குடி	Manamelkudi	மணமேல்குடி	Manamelkudi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	22
TNVRC05	Combined Court Buildings, Sattur	ஒருங்கிணைந்த நீதிமன்ற கட்டிடங்கள், சாத்தூர்	Sattur	சாத்தூர்	Sattur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	26
TNPDC14	District Munsif cum Judicial Magistate Court Complex, Aavudaiyarkovil	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், ஆவுடையார்கோவில்	Aavudaiyarkovil	ஆவுடையார்கோவில்	Aavudaiyarkovil	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	22
TNSVC06	District Munsif cum Judicial Magistrate Court Complex, Tiruppuvanam	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதிமன்ற வளாகம், திருப்புவனம்	Tiruppuvanam	திருப்புவனம்	Sivagangai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	23
TNSVC07	District Munsif cum Judicial Magistrate Court Complex, Singampunari	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதிமன்ற வளாகம், சிங்கம்புணரி	Singampunari	சிங்கம்புணரி	Devakottai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	23
TNSVC08	District Munsif Court Complex, Karaikudi	மாவட்ட உரிமையியல்  நீதிமன்ற வளாகம், காரைக்குடி	Karaikudi	காரைக்குடி	Devakottai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	23
TNSVC10	Sub Court Complex, Manamadurai	சார்பு நீதிமன்ற வளாகம் , மானாமதுரை	Manamadurai	மானாமதுரை	Sivagangai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	23
TNSVC04	Principal District Munsif cum Judicial Magistrate Court Complex, Tiruppathur	முதன்மை மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதிமன்ற வளாகம், திருப்பத்துார்	Tiruppathur	திருப்பத்துார்	Devakottai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	23
TNSVC03	Sub Court Complex, Devakottai	சார்பு நீதிமன்ற வளாகம், தேவகோட்டை	Devakottai	தேவகோட்டை	Devakottai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	23
TNSVC09	District Munsif Court Complex, Manamadurai	மாவட்ட உரிமையியல்  நீதிமன்ற வளாகம், மானாமதுரை	Manamadurai	மானாமதுரை	Sivagangai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	23
TNSVC02	Old  Combined Court Building , Sivagangai	பழைய  ஒருங்கிணைந்த நீதிமன்ற வளாகம், சிவகங்கை	Sivagangai	சிவகங்கை	Sivagangai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	23
TNSVC01	New Combined Court Building , Sivagangai	புதிய ஒருங்கிணைந்த நீதிமன்ற வளாகம், சிவகங்கை	Sivagangai	சிவகங்கை	Sivagangai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	23
TNSVC05	District Munsif cum Judicial Magistrate Court Complex, Ilayangudi	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதிமன்ற வளாகம், இளையான்குடி	Ilayangudi	இளையான்குடி	Sivagangai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	23
TNHCC02	Madurai Bench, Madurai	\N	\N	\N	\N	t	2024-09-04 16:17:58.857571+05:30	2024-09-04 16:17:58.857597+05:30	24
TNMDC08	COMBINED COURT BUILDING COMPLEX,VADIPATTI	ஒருங்கிணைந்த நீதிமன்ற வளாகம், வாடிப்பட்டி	VADIPATTI	வாடிப்பட்டி	VADIPATTI	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	24
TNMDC07	COMBINED COURT BUILDING COMPLEX,USILAMPATTI	ஒருங்கிணைந்த நீதிமன்ற வளாகம், உசிலம்பட்டி	USILAMPATTI	உசிலம்பட்டி	USILAMPATTI	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	24
TNMDC06	JUDICIAL MAGISTRATE COMPLEX ,MELUR	நீதித்துறை நடுவர் நீதிமன்ற வளாகம், மேலூர்	MELUR	மேலூர்	MELUR	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	24
TNMDC05	SUB COURT COMPLEX, MELUR	சார்பு நீதிமன்ற வளாகம், மேலூர்	MELUR	மேலூர்	MELUR	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	24
TNMDC04	JUDICIAL MAGISTRATE COMPLEX, TIRUMANGALAM	நீதித்துறை நடுவர் நீதிமன்ற வளாகம், திருமங்கலம்	TIRUMANGALAM	திருமங்கலம்	TIRUMANGALAM	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	24
TNMDC03	MUNSIF COURT COMPLEX ,TIRUMANGALAM	உரிமையியல் நீதிமன்ற வளாகம், திருமங்கலம்	TIRUMANGALAM	திருமங்கலம்	TIRUMANGALAM	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	24
TNMDC02	SUB COURT COMPLEX ,TIRUMANGALAM	சார்பு நீதிமன்ற வளாகம், திருமங்கலம்	TIRUMANGALAM	திருமங்கலம்	TIRUMANGALAM	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	24
TNMDC01	COMBINED COURT BUILDING COMPLEX,MADURAI	ஒருங்கிணைந்த நீதிமன்ற வளாகம், மதுரை\n	MADURAI	மதுரை	MDAURAI NORTH	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	24
TNMDC09	DISTRICT MUNSIF CUM JUDICIAL MAGISRATE COURT COMPLEX,PERAIYUR	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், பேரையூர்	PERAIYUR	பேரையூர்	PERAIYUR	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	24
TNTHC03	Combined Court Complex, Uthamapalayam	ஒருங்கிணைந்த நீதிமன்ற வளாகம், உத்தமபாளையம்	Uthamapalayam	உத்தமபாளையம்	Uthamapalayam	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	25
TNTHC02	Combined Court Complex, Periyakulam	ஒருங்கிணைந்த நீதிமன்ற வளாகம், \nபெரியகுளம்	Periyakulam	பெரியகுளம்	Periyakulam	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	25
TNTHC01	Combined Court Complex, Theni	ஒருங்கிணைந்த நீதிமன்ற வளாகம், தேனி	Theni	தேனி	Theni	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	25
TNTHC05	Combined Court Complex, Aundipatti	ஒருங்கிணைந்த நீதிமன்ற வளாகம், ஆண்டிபட்டி	Aundipatti	ஆண்டிபட்டி	Aundipatti	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	25
TNVRC09	District Munsif Cum Judicial Magistrate Court, Watrap	மாவட்ட முன்சிஃப் மற்றும் ஜூடிசியல் மாஜிஸ்திரேட் நீதிமன்றம், வத்ராப்	Watrap	வத்ராப்	Watrap	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	26
TNVRC03	Combined Court Buildings, Sivakasi	ஒருங்கிணைந்த நீதிமன்ற கட்டிடங்கள், சிவகாசி	Sivakasi	சிவகாசி	Sivakasi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	26
TNVRC04	Combined Court Buildings, Aruppukottai	ஒருங்கிணைந்த நீதிமன்ற கட்டிடங்கள், அருப்புக்கோட்டை	Aruppukottai	அருப்புக்கோட்டை	Aruppukottai	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	26
TNVRC07	District Munsif Cum Judicial Magistrate Court, Thiruchuli	மாவட்ட முன்சிஃப் மற்றும் ஜூடிசியல் மாஜிஸ்திரேட் நீதிமன்றம், திருச்சுழி	Thiruchuli	திருச்சுழி	Thiruchuli	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	26
TNVRC01	Combined Court Buildings, Srivilliputtur	ஒருங்கிணைந்த நீதிமன்ற கட்டிடங்கள், ஸ்ரீவில்லிபுத்தூர்	Srivilliputtur	ஸ்ரீவில்லிபுத்தூர்	Srivilliputtur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	26
TNVRC02	Combined Court Buildings, Virudhunagar	ஒருங்கிணைந்த நீதிமன்ற கட்டிடங்கள், விருதுநகர்	Virudhunagar	விருதுநகர்	Virudhunagar	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	26
TNVRC08	District Munsif Cum Judicial Magistrate Court, Kariapatti	மாவட்ட முன்சிஃப் மற்றும் ஜூடிசியல் மாஜிஸ்திரேட் நீதிமன்றம், காரியாபட்டி	Kariapatti	காரியாபட்டி	Kariapatti	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	26
TNRMC03	Combined Court Complex , Paramakudi,Pincode-623707	ஒருங்கிணைந்த நீதிமன்ற வளாகம், பரமக்குடி	Paramakudi	 பரமக்குடி	Paramakudi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	27
TNRMC05	Combined Court complex,Thiruvadanai,Pincode-623407	ஒருங்கிணைந்த நீதிமன்ற வளாகம், திருவாடானை	Thiruvadanai	திருவாடானை	Thiruvadanai	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	27
TNRMC01	PRINCIPAL DISTRICT COURT COMPLEX,COMBINED COURT, BUILDING, RAMANATHAPURAM,Pincode-623503	ஒருங்கிணைந்த நீதிமன்ற வளாகம், ராமநாதபுரம்	Ramanathapuram	ராமநாதபுரம்	Ramanathapuram	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	27
TNRMC06	District Munsif Cum Judicial Magistrate Court Complex, Kamudhi,Pincode-623603	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், கமுதி	Kamuthi	கமுதி	Kamuthi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	27
TNRMC02	SPECIAL COURT FOR SC/ST ACT CASES COURT COMPLEX, COLLECTRATE BUILDING, MASTER PLAN COMPLEX, RAMANATHAPURAM,Pincode-623503	சிறப்பு அமர்வு நீதிமன்ற வளாகம் (எஸ்சி மற்றும் எஸ்டி வழக்குகள்), ராமநாதபுரம்	Ramanathapuram	ராமநாதபுரம்	Ramanathapuram	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	27
TNRMC08	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT COMPLEX, KADALADI,Pincode-623703	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், கடலாடி	Kadaladi	கடலாடி	Kadaladi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	27
TNRMC07	District Munsif Cum Judicial Magistrate court Complex, Rameswaram,Pincode-623526	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், ராமேஸ்வரம்	Rameswaram	ராமேஸ்வரம்	Rameswaram	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	27
TNRMC04	COMBINED COURT COMPLEX ,Combined Court Complex Mudhukulathur,Pincode-623704	ஒருங்கிணைந்த நீதிமன்ற வளாகம், முதுகுளத்தூர்	Mudhukulathur	முதுகுளத்தூர்	Mudhukulathur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	27
TNTTC03	District Munsif Court Complex,Srivaikuntam	மாவட்ட உாிமையியல் நீதிமன்றம் வளாகம், பூதப்பாண்டி	Srivaikuntam	ஸ்ரீவைகுண்டம்	ஸ்ரீவைகுண்டம்	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	28
TNTTC07	District Munsif cum Judicial Magistrate Court Complex, Ottapidaram	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம்  வளாகம், ஓட்டப்பிடாரம்	Ottapidaram	ஓட்டப்பிடாரம்	ஓட்டப்பிடாரம்	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	28
TNTTC06	District Munsif cum Judicial Magistrate Court Complex, Vilathikulam	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம்  வளாகம், விளாத்திகுளம்	Vilathikulam	விளாத்திகுளம்	விளாத்திகுளம்	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	28
TNTTC05	Combined Court Complex, Sathankulam	ஒருங்கிணைந்த நீதிமன்ற வளாகம்,சாத்தான்குளம்	Sathankulam	சாத்தான்குளம்	சாத்தான்குளம்	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	28
TNTTC04	Combined Court Complex, Tiruchendur	ஒருங்கிணைந்த நீதிமன்ற வளாகம்,திருச்செந்தூர்	Tiruchendur	திருச்செந்தூர்	திருச்செந்தூர்	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	28
TNTTC02	Combined Court Complex,Kovilpatti	ஒருங்கிணைந்த நீதிமன்ற வளாகம்,கோவில்பட்டி	Kovilpatti	கோவில்பட்டி	கோவில்பட்டி	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	28
TNTTC01	Combined Court Complex, Thoothukudi	ஒருங்கிணைந்த நீதிமன்ற வளாகம், தூத்துக்குடி	Thoothukudi	தூத்துக்குடி	தூத்துக்குடி	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	28
TNTLC02	Mahila Court Complex, Tirunelveli	மகளிர்  நீதிமன்ற வளாகம், திருநெல்வேலி	Tirunelveli	திருநெல்வேலி	Palayamkottai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	29
TNTLC01	Combined Court Building, Tirunelveli	ஒருங்கிணைந்த நீதிமன்ற கட்டிடம், திருநெல்வேலி	Tirunelveli	திருநெல்வேலி	Palayamkottai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	29
TNTLC05	Combined Court Building, Nanguneri	ஒருங்கிணைந்த நீதிமன்ற கட்டிடம், நாங்குநேரி	Nanguneri	நாங்குநேரி	Nanguneri	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	29
TNTLC06	District Munsif cum Judicial Magistrate Court Complex, Cheranmahadevi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நீதிமன்ற வளாகம், சேரன்மகாதேவி	Cheranmahadevi	சேரன்மகாதேவி	Cheranmahadevi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	29
TNTJC02	Combined Court Building, Kumbakonam	ஒருங்கிணைந்த நீதிமன்ற வளாகம், கும்பகோணம்	Kumbakonam	கும்பகோணம்	Kumbakonam	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	33
TNTLC07	District Munsif cum Judicial Magistrate Court Complex, Radhapuram	மாவட்ட உாிமையியல் மற்றும் குற்றவியல்  நீதிமன்ற வளாகம்,  ராதாபுரம்	Radhapuram	ராதாபுரம்	Radhapuram	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	29
TNTLC04	Combined Court Building, Ambasamudram	ஒருங்கிணைந்த நீதிமன்ற கட்டிடம், அம்பாசமுத்திரம்	Ambasamudram	அம்பாசமுத்திரம்	Ambasamudram	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	29
TNTLC03	Combined Court Building, Valliyoor	ஒருங்கிணைந்த நீதிமன்ற கட்டிடம், வள்ளியூர் 	Valliyoor	வள்ளியூர் 	Radhapuram	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	29
TNKIC03	Judicial Magistrate No.II Court Complex, Hosur	குற்றவியல் நடுவர் நீதிமன்றம் எண்.2 வளாகம், ஓசூர்	Hosur	ஓசூர்	Hosur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	31
TNKIC04	Combined Court Building, Denkanikottai	ஒருங்கிணைந்த நீதிமன்ற வளாகம், தேன்கனிக்கோட்டை	Denkanikottai	தேன்கனிக்கோட்டை	Denkanikottai	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	31
TNKIC05	Combined Court Complex, Uthangarai	ஒருங்கிணைந்த நீதிமன்ற வளாகம், ஊத்தங்கரை	Uthangarai	 ஊத்தங்கரை	Uthangarai	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	31
TNKIC06	District Munsif cum Judicial Magistrate Court complex ,Pochampalli	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்ற வளாகம், போச்சம்பள்ளி	Pochampalli	போச்சம்பள்ளி	Pochampalli	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	31
TNKIC02	Additional District Court Complex, Hosur	கூடுதல் மாவட்ட நீதிமன்ற வளாகம், ஓசூர்	Hosur	ஓசூர்	Hosur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	31
TNKIC01	Combined Court Building Complex, Krishnagiri	ஒருங்கிணைந்த நீதிமன்ற வளாகம், கிருஷ்ணகிரி	Krishnagiri	கிருஷ்ணகிரி	Krishnagiri	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	31
TNTIC10	DM Cum JM Court, Madathukulam	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், மடத்துக்குளம்	Madathukulam	மடத்துக்குளம்	Madathukulam	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	32
TNTIC02	Sub Ordinate Court Complex, Udumalpet	சார்பு நீதிமன்ற வளாகம், உடுமலைப்பேட்டை	Udumalpet	உடுமலைப்பேட்டை	Udumalpet	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	32
TNTIC01	Combined Court Complex, Tiruppur	ஒருங்கிணைந்த நீதிமன்ற வளாகம், திருப்பூர்	Tiruppur	திருப்பூர்	Tiruppur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	32
TNTIC03	Judicial Magistrate-I Court, Udumalpet	நீதித்துறை நடுவர் -I நீதிமன்றம், உடுமலைப்பேட்டை	Udumalpet	உடுமலைப்பேட்டை	Udumalpet	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	32
TNTIC04	Sub Ordinate Court Complex, Dharapuram	சார்பு நீதிமன்ற வளாகம், தாராபுரம்	Dharapuram	தாராபுரம்	Dharapuram	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	32
TNTIC05	Judicial Magistrate Court, Dharapuram	நீதித்துறை நடுவர் நீதிமன்றம், தாராபுரம்	Dharapuram	தாராபுரம்	Dharapuram	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	32
TNTIC06	Combined Court Building, Palladam	ஒருங்கிணைந்த நீதிமன்ற கட்டிடம், பல்லடம்	Palladam	பல்லடம்	Palladam	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	32
TNTIC07	Sub Ordinate Court Complex, Kangeyam	சார்பு நீதிமன்ற வளாகம், காங்கேயம்	Kangeyam	காங்கேயம்	Kangeyam	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	32
TNTIC08	Taluk Office Building, Avinashi	தாலுகா அலுவலக கட்டடம், அவிநாசி	Avinashi	அவிநாசி	Avinashi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	32
TNTIC09	Sub Ordinate Court, Avinashi	சார்பு நீதிமன்றம், அவிநாசி	Avinashi	அவிநாசி	Avinashi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	32
TNTIC11	DM Cum JM Court, Uthukuli	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், ஊத்துக்குளி	Uthukuli	ஊத்துக்குளி	Uthukuli	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	32
TNMYC01	Combined Court Building , Mayiladuthurai	ஒருங்கிணைந்த நீதிமன்ற வளாகம், மயிலாடுதுறை.	Mayiladuthurai	மயிலாடுதுறை.	Mayiladuthurai	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
TNMYC02	Combined Court Building , Sirkali	ஒருங்கிணைந்த நீதிமன்ற வளாகம், சீா்காழி.	Sirkali	சீா்காழி.	Sirkali	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
TNMYC03	District Munsif Cum Judicial Magistrate Court Complex, Tharangambadi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்ற வளாகம் , தரங்கம்பாடி.	Thrangambadi	தரங்கம்பாடி	Tharangambadi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
TNVLC03	Combined Court Building , Gudiyatham	ஒருங்கிணைந்த நீதிமன்ற வளாகம், குடியாத்தம்	Gudiyatham	குடியாத்தம்	Gudiyatham	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
TNVLC02	Combined Court Building , Katpadi	ஒருங்கிணைந்த நீதிமன்ற வளாகம், \tகாட்பாடி\n	Katpadi	காட்பாடி	Katpadi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
TNVLC01	Combined Court Building , Vellore	ஒருங்கிணைந்த நீதிமன்ற வளாகம், வேலூர்\n	Vellore	வேலூர்	Vellore	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
TNTJC07	District Munsif cum Judicial Magistrate Court, Thiruvidaimaruthur	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், திருவிடைமருதூர்	Thiruvidaimaruthur	திருவிடைமருதூர்	Thiruvidaimaruthur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	33
TNTJC01	Combined Court Building, Thanjavur	ஒருங்கிணைந்த நீதிமன்ற வளாகம், தஞ்சாவூர்	Thanjavur	தஞ்சாவூர்	Thanjavur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	33
TNTJC03	Combined Court Building, Pattukottai	ஒருங்கிணைந்த நீதிமன்ற வளாகம், பட்டுக்கோட்டை	Pattukottai	பட்டுக்கோட்டை	Pattukottai	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	33
TNTJC04	District Munsif and Judicial Magistrate Court Complex, Thiruvaiyaru	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்ற வளாகம், திருவையாறு	Thiruvaiyaru	திருவையாறு 	Thiruvaiyaru	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	33
TNTJC05	District Munsif cum Judicial Magistrate Court, Papanasam	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், பாபாநாசம்	Papanasam	பாபாநாசம்	Papanasam	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	33
TNTJC06	District Munsif cum Judicial Magistrate Court, Orathanadu	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், ஒரத்தநாடு	Orathanadau	ஒரத்தநாடு	Orathanadau	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	33
TNTJC08	District Munsif cum Judicial Magistrate Court, Peravurani	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், பேராவூரணி	Peravurani	பேராவூரணி	Peravurani	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	33
TNTSC01	Combined Court Building, Tenkasi	ஒருங்கிணைந்த நீதிமன்ற வளாகம், தென்காசி	Tenkasi	தென்காசி	Tenkasi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	37
TNTSC02	Additional Court Complex, Tenkasi	கூடுதல் நீதிமன்ற வளாகம், தென்காசி	Tenkasi	தென்காசி	Tenkasi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	37
TNTSC03	Combined Court Building, Sankarankovil	ஒருங்கிணைந்த நீதிமன்ற வளாகம், சங்கரன்கோவில்	Sankarankovil	சங்கரன்கோவில்	Sankarankovil	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	37
TNTSC04	Combined Court Building, Sivagiri	ஒருங்கிணைந்த நீதிமன்ற வளாகம், சிவகிரி	Sivagiri	சிவகிரி	Sivagiri	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	37
TNTSC05	District Munsif Court Complex, Alangulam	மாவட்ட உரிமையியல் நீதிமன்ற வளாகம், ஆலங்குளம்	Alangulam	ஆலங்குளம்	Alangulam	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	37
TNTSC06	Judicial Magistrate Court Complex, Alangulam	குற்றவியல் நீதிமன்ற வளாகம், ஆலங்குளம்	Alangulam	ஆலங்குளம்	Alangulam	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	37
TNTSC07	District Munsif cum Judicial Magistrate Court Complex, Shencottah	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதிமன்ற வளாகம், செங்கோட்டை	Shencottah	 செங்கோட்டை	Shencottah	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	37
TNTUC01	Combined Court Building , Tirupathur	ஒருங்கிணைந்த நீதிமன்ற வளாகம், திருப்பத்தூர்	Tirupathur	திருப்பத்தூர்	Tirupathur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	37
TNTUC02	Combined Court Building, Ambur	ஒருங்கிணைந்த நீதிமன்ற வளாகம், ஆம்பூர்	Ambur	ஆம்பூர்	Ambur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	37
TNTUC03	Subordinate Court Complex, Vaniyambadi	சார்பு நீதிமன்றம், வாணியம்பாடி	Vaniyambadi	 வாணியம்பாடி	Vaniyambadi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	37
TNTUC04	District Munsif Court Complex, Vaniyambadi	மாவட்ட உாிமையியல் நீதிமன்றம்,  வாணியம்பாடி	Vaniyambadi	 வாணியம்பாடி	Vaniyambadi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	37
TNTUC05	Judicial Magistrate Court Complex, Vaniyambadi	குற்றவியல் நீதித்துரை நடுவா் நீதிமன்றம்,  வாணியம்பாடி	Vaniyambadi	 வாணியம்பாடி	Vaniyambadi	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	37
TNCGC02	Combined Court Complex, Alandur	ஒருங்கிணைந்த நீதிமன்ற வளாகம்,ஆலந்தூர் 	 Alandur	ஆலந்தூர் 	 Alandur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	38
TNKAC04	Combined Court Building , Ulundurpet	ஒருங்கிணைந்த நீதிமன்ற வளாகம் , உளுந்துபேட்டை	Ulundurpet	உளுந்துபேட்டை	Ulundurpet	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	38
TNKAC03	Combined Court Building , Thirukovilur	ஒருங்கிணைந்த நீதிமன்ற வளாகம் , திருக்கோவிலூர்	Thirukovilur	திருக்கோவிலூர்	Thirukovilur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	38
TNKAC02	Combined Court Building , Sankarapuram	ஒருங்கிணைந்த நீதிமன்ற வளாகம் , சங்கராபுரம்	Sankarapuram	சங்கராபுரம்	Sankarapuram	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	38
TNKAC01	Combined Court Building , Kallakurichi	ஒருங்கிணைந்த நீதிமன்ற வளாகம் , கள்ளக்குறிச்சி	Kallakurichi	கள்ளக்குறிச்சி	Kallakurichi	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	38
TNCGC01	Combined Court Complex, Chengalpattu	ஒருங்கிணைந்த நீதிமன்ற வளாகம்,செங்கல்பட்டு 	Chengalpattu	செங்கல்பட்டு 	Chengalpattu	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	38
TNCGC09	District Munsif cum Judicial Magistrate, Sholinganallur	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், சோழிங்கநல்லூர் 	Sholinganallur	சோழிங்கநல்லூர்  	Sholinganallur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	38
TNCGC08	District Munsif cum Judicial Magistrate, Pallavaram	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், பல்லாவரம் 	Pallavaram	பல்லாவரம் 	Pallavaram	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	38
TNCGC07	District Munsif cum Judicial Magistrate, Thiruporur	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், திருப்போரூர் 	Thiruporur	திருப்போரூர் 	Thiruporur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	38
TNCGC06	District Munsif cum Judicial Magistrate, Cheyyur	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், செய்யூர் 	Cheyyur	செய்யூர் 	Cheyyur	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	38
TNCGC05	District Munsif cum Judicial Magistrate, Thirukalukundram	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், திருக்கழுக்குன்றம் 	Thirukalukundram	திருக்கழுக்குன்றம் 	Thirukalukundram	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	38
TNCGC04	Combined Court Complex, Madhurantakam	ஒருங்கிணைந்த நீதிமன்ற வளாகம்,மதுராந்தகம் 	Madhurantakam	மதுராந்தகம் 	Madhurantakam	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	38
TNCGC03	Combined Court Complex, Tamabaram	ஒருங்கிணைந்த நீதிமன்ற வளாகம்,தாம்பரம் 	Tamabaram	தாம்பரம் 	Tamabaram	t	2024-09-04 16:17:32.69621+05:30	2024-09-04 16:17:32.696235+05:30	38
TNRPC02	Combined Court Building, Arakkonam	ஒருங்கிணைந்த நீதிமன்ற வளாகம், அரக்கோணம்	Arakkonam	அரக்கோணம்	Arakkonam	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	39
TNRPC03	District Munsif cum Judicial Magistrate Court Complex, Arcot	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்ற வளாகம்,, ஆற்காடு	Arcot	ஆற்காடு	Arcot	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	39
PYPYC01	INTEGRATED COURT COMPLEX,CUDDALORE MAIN ROAD.PUDUCHERRY	ஒருங்கிணைந்த நீதிமன்ற வளாகம், கடலூர் மெயின் ரோடு.புதுச்சேரி	PUDUCHERRY	புதுச்சேரி	PUDUCHERRY	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	39
TNRPC04	Combined Court Building, Sholinghur	ஒருங்கிணைந்த நீதிமன்ற வளாகம், சோளிங்கர்	Sholinghur	சோளிங்கர்	Sholinghur	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	39
TNRPC01	Combined Court Building Ranipet	ஒருங்கிணைந்த நீதிமன்ற வளாகம், இராணிப்பேட்டை	Ranipet	இராணிப்பேட்டை	Ranipet	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	39
TNRPC05	Combined Court Building, Walaja	ஒருங்கிணைந்த நீதிமன்ற வாளகம், வாலாஜா	Walajapet	வாலாஜாப்பேட்டை	Walajapet	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	39
PYKLC01	INTEGRATED COURT COMPLEX,KEEZHAVELI,KARAIKAL	ஒருங்கிணைந்த நீதிமன்ற வளாகம், கீழவெளி, காரைக்கால்.	KARAIKAL	காரைக்கால்.	KARAIKAL	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	40
PYMEC03	SUB COURT COMPLEX,MAIN ROAD,MAHE.	சாா்பு நீதிமன்ற வளாகம்,பிரதான சாலை,மாஹே.	MAHE	மாஹே.	MAHE	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	41
PYYMC04	SUB COURT,THIYAGARAJA STREET,YANAM.	சாா்பு நீதிமன்றம்,தியாகராஜா தெரு,ஏனாம்.	YANAM.	ஏனாம்.	YANAM	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	42
\.


--
-- Data for Name: mst_court; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mst_court (court_code, court_name, court_lname, designation_name, designation_lname, judicial_taluk_name, judicial_taluk_lname, bail_filing, display, created_at, last_modified, complex, district, establishment) FROM stdin;
CH1128	VIII Additional   Court  (CBI cases)	எட்டாவது கூடுதல் சிபிஐ வழக்குகளுக்கான சிறப்பு நீதிமன்றம்	VIII Additional Judge (Special Court for CBI Cases)	எட்டாவது கூடுதல் நீதிபதி (சிபிஐ வழக்குகளுக்கான சிறப்பு நீதிமன்றம்)	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH02
CH1129	IX Additional   Court (CBI cases)	ஒன்பதாவது கூடுதல்  (சிபிஐ வழக்குகளுக்கான சிறப்பு நீதிமன்றம்)	IX Additional Judge(Special Court for CBI Cases)	ஒன்பதாவது கூடுதல் நீதிபதி (சிபிஐ வழக்குகளுக்கான சிறப்பு நீதிமன்றம்)	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH02
CH1130	XII Additional   Court (CBI cases)	பன்னிரண்டாவது கூடுதல்  (சிபிஐ வழக்குகளுக்கான சிறப்பு நீதிமன்றம்)	XII Additional Judge(Special Court for CBI Cases)	பன்னிரண்டாவது கூடுதல் நீதிபதி (சிபிஐ வழக்குகளுக்கான சிறப்பு நீதிமன்றம்)	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH02
CH1131	XIII Additional   Court (CBI cases)	பதின்மூன்றாவது கூடுதல்  (சிபிஐ வழக்குகளுக்கான சிறப்பு நீதிமன்றம்)	XIII Additional Judge(Special Court for CBI Cases)	பதின்மூன்றாவது கூடுதல் நீதிபத (சிபிஐ வழக்குகளுக்கான சிறப்பு நீதிமன்றம்)	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH02
CH1132	XIV Additional   Court (CBI cases)	 பதினான்காவது கூடுதல்  (சிபிஐ வழக்குகளுக்கான சிறப்பு நீதிமன்றம்)	XIV Additional Judge(Special Court for CBI Cases)	 பதினான்காவது கூடுதல் நீதிபதி (சிபிஐ வழக்குகளுக்கான சிறப்பு நீதிமன்றம்)	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH02
CH1133	X Additional   Court 	10 வது கூடுதல் (ஊழல் தடுப்புச் சட்டத்திற்கான சிறப்பு நீதிமன்றம்) 	X Additional Judge (Special Court for Prevention of Corruption Act)	10 வது கூடுதல் நீதிபதி (ஊழல் தடுப்புச் சட்டத்திற்கான சிறப்பு நீதிமன்றம்) 	சிங்காரவேலர் மாளிகை	Singaravelar Maligai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC04	2	TNCH03
CH1134	XI Additional   Court (CBI cases relating Banks & Finance Institution)	11 வது கூடுதல்  (சிபிஐ வழக்குகளுக்கான சிறப்பு நீதிமன்றம்)	XI Additional Judge(Special Court for CBI Cases)	11 வது கூடுதல் நீதிபதி (சிபிஐ வழக்குகளுக்கான சிறப்பு நீதிமன்றம்)	சிங்காரவேலர் மாளிகை	Singaravelar Maligai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC04	2	TNCH04
CH1182	Principal Labour Court	முதன்மை தொழிலாளர் நீதிமன்றம்	Presiding Officer, Principal Labour Court	தலைமை அதிகாரி, முதன்மை தொழிலாளர் நீதிமன்றம்	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH0E
CH1183	I Additional Labour Court	முதலாவது கூடுதல் தொழிலாளர் நீதிமன்றம்	Presiding Officer, I Additional Labour Court	தலைமை அதிகாரி, முதலாவது கூடுதல் தொழிலாளர் நீதிமன்றம்	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH0E
CH1184	II Additional Labour Court	 இரண்டாவது கூடுதல் தொழிலாளர் நீதிமன்றம்	Presiding Officer, II Additional Labour Court	தலைமை அதிகாரி, இரண்டாவது கூடுதல் தொழிலாளர் நீதிமன்றம்	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH0E
CH1185	III Additional Labour Court	மூன்றாவது கூடுதல் தொழிலாளர் நீதிமன்றம்	Presiding Officer, III Additional Labour Court	தலைமை அதிகாரி, மூன்றாவது கூடுதல் தொழிலாளர் நீதிமன்றம்	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH0E
CH1178	Principal Family Court	முதன்மை  குடும்பநல நீதிமன்றம்	Principal Judge, Family Court	முதன்மை நீதிபதி, குடும்பநல நீதிமன்றம்	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH0D
CH1179	I Additional Principal Family Court	1வது கூடுதல் முதன்மை  குடும்ப நீதிமன்றம்	I Additional Principal Judge, Family Court	1வது கூடுதல் முதன்மை நீதிபதி, குடும்ப நீதிமன்றம்	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH0D
CH1180	II Additional Principal Family Court	2வது கூடுதல் முதன்மை குடும்பநல நீதிமன்றம்	II Additional Principal Judge, Family Court	2வது கூடுதல் முதன்மை நீதிபதி, குடும்பநல நீதிமன்றம்	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH0D
CH1181	III Additional Principal Family Court	3வது கூடுதல் முதன்மை குடும்பநல நீதிமன்றம்	III Additional Principal Judge, Family Court	3வது கூடுதல் முதன்மை நீதிபதி, குடும்பநல நீதிமன்றம்	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH0D
CH1211	IV Additional Family Court	4வது கூடுதல் முதன்மை  குடும்பநல நீதிமன்றம்	IV Additional Principal Judge, Family Court	4வது கூடுதல் முதன்மை நீதிபதி, குடும்பநல நீதிமன்றம்	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH0D
CH1111	III Assistant Court	3வது உதவி நீதிமன்றம்	III Assistant Judge	3வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1212	V Additional Family Court	5வது கூடுதல் முதன்மை  குடும்பநல நீதிமன்றம்	V Additional Principal Judge, Family Court	5வது கூடுதல் முதன்மை நீதிபதி, குடும்பநல நீதிமன்றம்	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH0D
CH1213	VI Additional Family Court	6வது கூடுதல் முதன்மை  குடும்பநல நீதிமன்றம்	VI Additional Principal Judge, Family Court	6வது கூடுதல் முதன்மை நீதிபதி, குடும்பநல நீதிமன்றம்	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH0D
CH1214	VII Additional Family Court	7வது கூடுதல் முதன்மை  குடும்பநல நீதிமன்றம்	VII Additional Principal Judge, Family Court	7வது கூடுதல் முதன்மை நீதிபதி, குடும்பநல நீதிமன்றம்	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH0D
CH1143	Chief Judge -Court of Small Causes	தலைமை சிறிய காரணங்களின் நீதிமன்றம்	Chief Judge, Court of Small Causes	தலைமை நீதிபதி, சிறிய காரணங்களின் நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1144	II Court - Court of Small Causes	II சிறிய காரணங்களுக்கான நீதிமன்றம்	II Judge, Court of Small Causes	II நீதிபதி, சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1145	III Court - Court of Small Causes	III  சிறிய காரணங்களுக்கான நீதிமன்றம்	III Judge, Court of Small Causes	III நீதிபதி, சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1146	IV Court - Court of Small Causes	IV  சிறிய காரணங்களுக்கான நீதிமன்றம்	IV Judge, Court of Small Causes	IV நீதிபதி, சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1147	V Court - Court of Small Causes	V  சிறிய காரணங்களுக்கான நீதிமன்றம்	V Judge, Court of Small Causes	V நீதிபதி, சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1148	VI Court - Court of Small Causes	VI  சிறிய காரணங்களுக்கான நீதிமன்றம்	VI Judge, Court of Small Causes	VI நீதிபதி, சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1149	VII Court - Court of Small Causes	VII  சிறிய காரணங்களுக்கான நீதிமன்றம்	VII Judge, Court of Small Causes	VII நீதிபதி, சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1150	VIII Court - Court of Small Causes	VIII  சிறிய காரணங்களுக்கான நீதிமன்றம்	VIII Judge, Court of Small Causes	VIII நீதிபதி, சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1151	IX Court - Court of Small Causes	IX  சிறிய காரணங்களுக்கான நீதிமன்றம்	IX Judge, Court of Small Causes	IX நீதிபதி, சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1160	Special Court I MCOP Cases	சிறப்பு துணை (எம்சிஓபி வழக்குகளுக்கான எஸ்பிஎல் நீதிமன்றம்), சிறிய காரணங்களுக்கான நீதிமன்றம்	Special Sub Judge-I (SpL Court for MCOP Cases), Court of Small Causes	சிறப்பு துணை நீதிபதி-I (எம்சிஓபி வழக்குகளுக்கான எஸ்பிஎல் நீதிமன்றம்), சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1161	Special Court II MCOP Cases	சிறப்பு துணை (எம்சிஓபி வழக்குகளுக்கான எஸ்பிஎல் நீதிமன்றம்), சிறிய காரணங்களுக்கான நீதிமன்றம்	Special Sub Judge-II (SpL Court for MCOP Cases), Court of Small Causes	சிறப்பு துணை நீதிபதி-II(எம்சிஓபி வழக்குகளுக்கான எஸ்பிஎல் நீதிமன்றம்), சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1152	X Court - Court of Small Causes	X  சிறிய காரணங்களுக்கான நீதிமன்றம்	X Judge, Court of Small Causes	X நீதிபதி, சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1153	XI Court - Court of Small Causes	XI  சிறிய காரணங்களுக்கான நீதிமன்றம்	XI Judge, Court of Small Causes	XI நீதிபதி, சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1154	XII Court - Court of Small Causes	XII  சிறிய காரணங்களுக்கான நீதிமன்றம்	XII Judge, Court of Small Causes	XII நீதிபதி, சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1155	XIII Court - Court of Small Causes, Chennai	XIII  சிறிய காரணங்களுக்கான நீதிமன்றம்	XIII Judge, Court of Small Causes	XIII நீதிபதி, சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1189	V Metropolitan Magistrate Court, Egmore	V பெருநகர குற்றவியல் நீதிமன்றம்	V Metropolitan Magistrate	V பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
CH1156	XIV Court - Court of Small Causes, Chennai	XIV  சிறிய காரணங்களுக்கான நீதிமன்றம்	XIV Judge, Court of Small Causes	XIV நீதிபதி, சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1157	XV Court - Court of Small Causes, Chennai	XV  சிறிய காரணங்களுக்கான நீதிமன்றம்	XV Judge, Court of Small Causes	XV நீதிபதி, சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1158	XVI Court - Court of Small Causes, Chennai	XVI  சிறிய காரணங்களுக்கான நீதிமன்றம்	XVI Judge, Court of Small Causes	XVI நீதிபதி, சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1159	Registrar Court, Chennai	பதிவாளர் சிறிய காரணங்களுக்கான நீதிமன்றம்	Registrar, Court of Small Causes	பதிவாளர், சிறிய காரணங்களுக்கான நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC02	2	TNCH09
CH1142	Special Court for trail of prevention of corruption act, Chennai	சிறப்பு ஊழல் தடுப்பு சட்டம் நீதிமன்றம்	Special Judge	சிறப்பு நீதிபதி [ஊழல் தடுப்பு சட்டம் நீதிமன்றம்]	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH08
CH1204	Industrial Tribunal (DJ), Chennai	தொழில்துறை தீர்ப்பாயம் நீதிமன்றம்	Presiding Officer	தலைமை அதிகாரி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH10
CH1141	Special Court TNPID , Chennai	தமிழ்நாடு வைப்புத்தொகையாளர்களின் நலன்களைப் பாதுகாக்கும் (நிதி நிறுவனங்களில்) சட்டத்தின் கீழ் வழக்குகளுக்கான சிறப்பு நீதிமன்றம்	Special Judge	சிறப்பு நீதிபதி	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH07
CH1162	Principal NDPS Court, Chennai	இசி மற்றும் என்.டி.பி.எஸ் சட்டத்திற்கான சிறப்பு நீதிமன்றம்	Principal Special Judge (EC & NDPS Court)	முதன்மை சிறப்பு நீதிபதி	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH0A
CH1163	Special Court I NDPS Act, Chennai	முதலாவது கூடுதல் இசி மற்றும் என்.டி.பி.எஸ் சட்டத்திற்கான சிறப்பு நீதிமன்றம்	I Additional Special Judge (EC & NDPS Court)	முதலாவது கூடுதல் சிறப்பு நீதிபதி	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH0A
CH1164	Special Court II NDPS Act, Chennai	 இரண்டாவது கூடுதல் இசி மற்றும் என்.டி.பி.எஸ் சட்டத்திற்கான சிறப்பு நீதிமன்றம்	II Additional Special Judge (EC & NDPS Court)	இரண்டாவது கூடுதல் சிறப்பு நீதிபதி	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH0A
CH1140	Sessions Court - for trial of Bomb Blast cases, Poonamallee	வெடிகுண்டு வெடிப்பு வழக்குகளின் பிரத்யேக விசாரணைக்கான அமர்வு நீதிமன்றம்	Sessions Judge	மாவட்ட மற்றும் அமர்வு நீதிபதி (வெடிகுண்டு வெடிப்பு வழக்குகளின் பிரத்யேக விசாரணைக்கான அமர்வு நீதிமன்றம்)	பூந்தமல்லி	Poonamallee	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC09	2	TNCH06
CH1226	Special court for POCSO ACT	போக்சோ சட்டத்தின் கீழ் வழக்குகளின் பிரத்யேக விசாரணைக்கான சிறப்பு நீதிமன்றம்	Sessions Judge	மாவட்ட நீதிபதி, போக்சோ சட்டத்தின் கீழ் வழக்குகளின் பிரத்யேக விசாரணைக்கான சிறப்பு நீதிமன்றம்	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH18
CH1200	Additional Chief Metropolitan Magistrate EOW I Court, Egmore	தலைமை பெருநகர குற்றவியல் நீதிமன்றம் (பொருளாதார குற்றங்கள் - 1)	Addl. Chief Metropolitan Magistrate (EO-I) 	கூடுதல். தலைமை பெருநகர குற்றவியல் நீதிபதி (பொருளாதார குற்றங்கள் - 1)	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH13
CH1201	Additional Chief Metropolitan Magistrate EOW II Court, Egmore	தலைமை பெருநகர குற்றவியல் நீதிமன்றம் (பொருளாதார குற்றங்கள் - 2)	Addl. Chief Metropolitan Magistrate (EO-II) 	கூடுதல். தலைமை பெருநகர குற்றவியல் நீதிபதி(பொருளாதார குற்றங்கள்-II)	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH13
CH1186	Chief Metropolitan Magistrate Court, Egmore	தலைமை பெருநகர குற்றவியல் நீதிமன்றம்	Chief Metropolitan Magistrate	தலைமை பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
CH1187	Additional Chief Metropolitan Magistrate Court, Egmore	கூடுதல். தலைமை பெருநகர குற்றவியல் நீதிமன்றம்	Additional Chief Metropolitan Magistrate	கூடுதல். தலைமை பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
CH1188	II Metropolitan Magistrate Court, Egmore	II பெருநகர குற்றவியல் நீதிமன்றம்	II Metropolitan Magistrate	II பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
ED1873	Sub Court, Bhavani	சார்பு நீதிமன்றம், பவானி	Subordinate Judge	சார்பு நீதிபதி	பவானி	Bhavani	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC05	10	TNED0E
CH1190	VI Metropolitan Magistrate Court, Egmore	VI பெருநகர குற்றவியல் நீதிமன்றம்	VI Metropolitan Magistrate	VI பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
CH1110	II Assistant Court	2வது உதவி நீதிமன்றம்	II Assistant Judge	2வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1191	X Metropolitan Magistrate Court, Egmore	X பெருநகர குற்றவியல் நீதிமன்றம்	X Metropolitan Magistrate	X பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
CH1192	XIII Metropolitan Magistrate Court, Egmore	XIII பெருநகர குற்றவியல் நீதிமன்றம்	XIII Metropolitan Magistrate	XIII பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
CH1193	XIV Metropolitan Magistrate Court, Egmore	XIV பெருநகர குற்றவியல் நீதிமன்றம்	XIV Metropolitan Magistrate 	XIV பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
CH1196	Metropolitan Magistrate FTC I, Egmore	விரைவு நீதிமன்றம்-I (குற்றவியல் நிலை)	Civil Judge. Fast Track Court-I (Magisterial Level)	சிவில் நீதிபதி, விரைவு நீதிமன்றம்-I (குற்றவியல் நிலை)	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
CH1197	Metropolitan Magistrate FTC II, Egmore	விரைவு நீதிமன்றம்-II (குற்றவியல் நிலை)	Civil Judge. Fast Track Court-II (Magisterial Level)	சிவில் நீதிபதி, விரைவு நீதிமன்றம்-II (குற்றவியல் நிலை)	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
CH1209	Court for exclusive Trial of prevention of CCB and CBCID Metro cases , Egmore	சிசிபியால் பதிவு செய்யப்பட்டு விசாரிக்கப்பட்ட வழக்குகளின் பிரத்தியேக விசாரணைக்காக பெருநகர குற்றவியல் நீதிமன்றம்	Metropolitan Magistrate CCB and CBCID Cases	சிசிபியால் பதிவு செய்யப்பட்டு விசாரிக்கப்பட்ட வழக்குகளின் பிரத்தியேக விசாரணைக்காக பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
CH1210	Additional Mahila Court, Egmore	கூடுதல் மகிளா நீதிமன்றம்	Metropolitan Magistrate, Addtional Mahila Court	கூடுதல் மகிளா நீதிபதி	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH12
CH1194	XXI Metropolitan Magistrate Court (Mobile Court -North Madras), Egmore	XXI பெருநகர குற்றவியல் நீதிமன்றம்	XXI Metropolitan Magistrate	XXI பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
CH1195	XXII Metropolitan Magistrate Court (Mobile Court -South Madras), Egmore	XXII பெருநகர குற்றவியல் நீதிமன்றம்	XXII Metropolitan Magistrate	XXII பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
CH1207	XII Metropolitan Magistrate Court (Juvenile Justice Board - Railway), Purasaiwalkam	XII பெருநகர குற்றவியல் நீதிமன்றம்	XII Metropolitan Magistrate	XII பெருநகர குற்றவியல் நீதிபதி	பூந்தமல்லி	Purasaiwalkam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC08	2	TNCH11
CH1165	III Metropolitan Magistrate Court, George Town	III பெருநகர குற்றவியல் நீதிமன்றம்	III Metropolitan Magistrate	III பெருநகர குற்றவியல் நீதிபதி	ஜார்ஜ்டவுண்	George Town	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC06	2	TNCH0B
CH1166	VII Metropolitan Magistrate Court, George Town	VII பெருநகர குற்றவியல் நீதிமன்றம்	VII Metropolitan Magistrate	VII பெருநகர குற்றவியல் நீதிபதி	ஜார்ஜ்டவுண்	George Town	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC06	2	TNCH0B
CH1167	VIII Metropolitan Magistrate Court, George Town	VIII பெருநகர குற்றவியல் நீதிமன்றம்	VIII Metropolitan Magistrate 	VIII பெருநகர குற்றவியல் நீதிபதி	ஜார்ஜ்டவுண்	George Town	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC06	2	TNCH0B
CH1168	XV Metropolitan Magistrate Court, George Town	XV பெருநகர குற்றவியல் நீதிமன்றம்	XV Metropolitan Magistrate	XV பெருநகர குற்றவியல் நீதிபதி	ஜார்ஜ்டவுண்	George Town	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC06	2	TNCH0B
CH1169	XVI Metropolitan Magistrate Court, George Town	XVI பெருநகர குற்றவியல் நீதிமன்றம்	XVI Metropolitan Magistrate Court, George Town	XVI பெருநகர குற்றவியல் நீதிபதி	ஜார்ஜ்டவுண்	George Town	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC06	2	TNCH0B
CH1170	Judicial Magistrate FTC IV, George Town	விரைவு நீதிமன்றம்-IV (குற்றவியல் நிலை)	Civil Judge, Fast Track Court-IV (Magisterial Level)	சிவில் நீதிபதி, விரைவு நீதிமன்றம்-IV (குற்றவியல் நிலை)	ஜார்ஜ்டவுண்	George Town	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC06	2	TNCH0B
CH1171	IV Metropolitan Magistrate Court (trafficing act), Saidapet	IV பெருநகர குற்றவியல் நீதிமன்றம்	IV Metropolitan Magistrate	IV பெருநகர குற்றவியல் நீதிபதி	சைதாப்பேட்டை	Saidapet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC07	2	TNCH0C
CH1172	IX Metropolitan Magistrate Court, Saidapet	IX பெருநகர குற்றவியல் நீதிமன்றம்	IX Metropolitan Magistrate	IX பெருநகர குற்றவியல் நீதிபதி	சைதாப்பேட்டை	Saidapet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC07	2	TNCH0C
CH1173	XI Metropolitan Magistrate Court, Saidapet	XI பெருநகர குற்றவியல் நீதிமன்றம்	XI Metropolitan Magistrate	XI பெருநகர குற்றவியல் நீதிபதி	சைதாப்பேட்டை	Saidapet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC07	2	TNCH0C
CH1174	XVII Metropolitan Magistrate Court, Saidapet	XVII பெருநகர குற்றவியல் நீதிமன்றம்	XVII Metropolitan Magistrate	XVII பெருநகர குற்றவியல் நீதிபதி	சைதாப்பேட்டை	Saidapet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC07	2	TNCH0C
CH1175	XVIII Metropolitan Magistrate Court, Saidapet	XVIII பெருநகர குற்றவியல் நீதிமன்றம்	XVIII Metropolitan Magistrate	XVIII பெருநகர குற்றவியல் நீதிபதி	சைதாப்பேட்டை	Saidapet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC07	2	TNCH0C
CH1176	XXIII Metropolitan Magistrate Court, Saidapet	XXIII பெருநகர குற்றவியல் நீதிமன்றம்	XXIII Metropolitan Magistrate	XXIII பெருநகர குற்றவியல் நீதிபதி	சைதாப்பேட்டை	Saidapet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC07	2	TNCH0C
CH1177	Judicial Magistrate FTC III, Saidapet	விரைவு நீதிமன்றம்-III (குற்றவியல் நிலை)	Civil Judge, Fast Track Court-III (Magisterial Level)	சிவில் நீதிபதி, விரைவு நீதிமன்றம்-III (குற்றவியல் நிலை)	சைதாப்பேட்டை	Saidapet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC07	2	TNCH0C
CH1202	XIX Metropolitan Magistrate Court (Corporation Court - Ribbon Building), Ribbon Building	XIX பெருநகர குற்றவியல் நீதிமன்றம்	XIX Metropolitan Magistrate	XIX பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore@Alllikuam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH15
CH1203	XX Metropolitan Magistrate Court (Corporation Court - Ribbon Building), Ribbon Building	XX பெருநகர குற்றவியல் நீதிமன்றம்	XX Metropolitan Magistrate	XX பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore@Alllikuam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH15
CH1225	Fast Track Court at Magisterial Level for trial of cases under Negotiable Instruments Act 1881 Saidapet	சிவில் நீதிபதி, விரைவு நீதிமன்றம்-V (குற்றவியல் நிலை)	Civil Judge, Fast Track Court-V (Magisterial Level)	சிவில் நீதிபதி, விரைவு நீதிமன்றம்-V (குற்றவியல் நிலை)	எழும்பூர்	Saidapet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC07	2	TNCH0C
CH1221	Special Court to deal with cases filed relating to Fake Stamp Papers and Fake Indian Currency	போலி முத்திரை தாள்கள் மற்றும் போலி இந்திய நாணயம் தொடர்பான வழக்குகளை விசாரிக்க சிறப்பு நீதிமன்றம் 	Senior Civil Judge. Special Court to deal with cases filed relating to Fake Stamp Papers and Fake Indian Currency 	மூத்த சிவில் நீதிபதி. போலி முத்திரை தாள்கள் மற்றும் போலி இந்திய நாணயம் தொடர்பான வழக்குகளை விசாரிக்க சிறப்பு நீதிமன்றம் 	எழும்பூர்	Egmore@Alllikuam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH0F
CH1222	Special Court to try the Crime Branch CID cases in CC No.3876/2009 for the offences punishable under the provision of the Prize Chits and Money Circulation Scheme (Banning) Act, 1978	 பரிசு சீட்டுகள் மற்றும் பண சுழற்சி திட்டம் (தடை) சட்டம், 1978ன் கீழ் தண்டனைக்குரிய குற்றங்களுக்காக CC எண்.3876/2009 இல் குற்றப்பிரிவு CID வழக்குகளை விசாரிக்க சிறப்பு நீதிமன்றம்	Senior Civil Judge	மூத்த சிவில் நீதிபதி, பரிசு சீட்டுகள் மற்றும் பண சுழற்சி திட்டம் (தடை) சட்டம், 1978ன் கீழ் தண்டனைக்குரிய குற்றங்களுக்காக CC எண்.3876/2009 இல் குற்றப்பிரிவு CID வழக்குகளை விசாரிக்க சிறப்பு நீதிமன்றம் (முழு கூடுதல் பொறுப்பு)	எழும்பூர்	Egmore@Alllikuam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH0F
CH1243	Commercial Court	வணிக நீதிமன்றம்	District Judge	மாவட்ட நீதிபதி, வணிக நீதிமன்றம்	எழும்பூர்	Egmore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH1B
CH1246	XXV Metropolitan Magistrate Court	XXV பெருநகர குற்றவியல் நீதிமன்றம்	XXV Metropolitan Magistrate	XXV பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
CH1247	Metropolitan Magistrate Court for exclusive trial of cases registered and investigated by the CCB	சிசிபியால் பதிவு செய்யப்பட்டு விசாரிக்கப்பட்ட வழக்குகளின் பிரத்தியேக விசாரணைக்காக பெருநகர குற்றவியல் நீதிமன்றம்	Metropolitan Magistrate  for exclusive trial of cases registered and investigated by the CCB	சிசிபியால் பதிவு செய்யப்பட்டு விசாரிக்கப்பட்ட வழக்குகளின் பிரத்தியேக விசாரணைக்காக பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
CH1248	XXVI Metropolitan Magistrate Court for the trial of N.I. ACT Cases	XXVI பெருநகர குற்றவியல் நீதிமன்றம்	XXVI Metropolitan Magistrate	XXVI பெருநகர குற்றவியல் நீதிபதி	எழும்பூர்	Egmore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC05	2	TNCH0F
CH1250	XXVII Metropolitan Magistrate Court	XXVII பெருநகர குற்றவியல் நீதிமன்றம்	XXVII Metropolitan Magistrate	XXVII பெருநகர குற்றவியல் நீதிபதி	சைதாப்பேட்டை	Saidapet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC07	2	TNCH0C
KP1999	PRINCIPAL DISTRICT COURT, KANCHEEPURAM	முதன்மை மாவட்ட நீதிமன்றம், காஞ்சிபுரம்	PRINCIPAL DISTRICT JUDGE, KANCHEEPURAM	முதன்மை மாவட்ட நீதிபதி, காஞ்சிபுரம்	காஞ்சிபுரம்	KANCHEEPURAM	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKPC01	3	TNKP06
KP1982	ADDITIONAL DISTRICT COURT (FTC), KANCHEEPURAM	கூடுதல் மாவட்ட நீதிமன்றம் (FTC), காஞ்சிபுரம்	ADDITIONAL DISTRICT JUDGE,KANCHEEPURAM	கூடுதல் மாவட்ட நீதிபதி, காஞ்சிபுரம்	காஞ்சிபுரம்	KANCHEEPURAM	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKPC01	3	TNKP06
KP1983	LABOUR COURT, KANCHEEPURAM	தொழிலாளர் நீதிமன்றம், காஞ்சிபுரம்	PRESIDING OFFICER, LABOUR COURT, KANCHEEPURAM	தலைமை அதிகாரி, தொழிலாளர் நீதிமன்றம், காஞ்சிபுரம்	காஞ்சிபுரம்	KANCHEEPURAM	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKPC04	3	TNKP18
KP1998	CHIEF JUDICIAL MAGISTRATE COURT, KANCHEEPURAM	தலைமை குற்றவியல் நடுவா் நீதிமன்றம், காஞ்சிபுரம்	CHIEF JUDICIAL MAGISTRATE, KANCHEEPURAM	தலைமை குற்றவியல் நடுவா் நீதிபதி, காஞ்சிபுரம்	காஞ்சிபுரம்	KANCHEEPURAM	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKPC01	3	TNKP23
KP1961	PRINCIPAL SUB COURT, KANCHEEPURAM	முதன்மை சார்பு நீதிமன்றம், காஞ்சிபுரம்	PRINCIPAL SUB JUDGE, KANCHEEPURAM	முதன்மை சார்பு நீதிபதி, காஞ்சிபுரம்	காஞ்சிபுரம்	KANCHEEPURAM	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKPC01	3	TNKP07
KP1984	ADDITIONAL SUB COURT, KANCHEEPURAM	கூடுதல் சார்பு நீதிமன்றம், காஞ்சிபுரம்\n	ADDITIONAL SUB JUDGE, KANCHEEPURAM	கூடுதல் சார்பு நீதிபதி, காஞ்சிபுரம்\n	காஞ்சிபுரம்	KANCHEEPURAM	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKPC01	3	TNKP07
KP1962	PRINCIPAL DISTRICT MUNSIF COURT, KANCHEEPURAM	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், காஞ்சிபுரம்	PRINCIPAL DISTRICT MUNSIF, KANCHEEPURAM	முதன்மை மாவட்ட உரிமையியல் நீதிபதி, காஞ்சிபுரம்	காஞ்சிபுரம்	KANCHEEPURAM	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKPC01	3	TNKP08
KP1963	ADDITIONAL DISTRICT MUNSIF COURT, KANCHEEPURAM	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், காஞ்சிபுரம்	ADDITIONAL DISTRICT MUNSIF, KANCHEEPURAM	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி, காஞ்சிபுரம்	காஞ்சிபுரம்	KANCHEEPURAM	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKPC01	3	TNKP08
KP1964	JUDICIAL MAGISTRATE COURT NO.I, KANCHEEPURAM	குற்றவியல் நடுவா்நீதிமன்றம் எண். 1, காஞ்சிபுரம்	JUDICIAL MAGISTRATE NO.1, KANCHEEPURAM	குற்றவியல் நடுவா் நீதிபதி - 1, காஞ்சிபுரம்	காஞ்சிபுரம்	KANCHEEPURAM	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKPC02	3	TNKP09
KP1965	JUDICIAL MAGISTRATE COURT NO.II, KANCHEEPURAM	குற்றவியல் நடுவா்நீதிமன்றம் எண். 2, காஞ்சிபுரம்	JUDICIAL MAGISTRATE NO.2, KANCHEEPURAM	குற்றவியல் நடுவா்நீதிபதி -  2, காஞ்சிபுரம்	காஞ்சிபுரம்	KANCHEEPURAM	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKPC03	3	TNKP0A
KP1973	DISTRICT MUNSIF COURT, SRIPERUMBUDUR	மாவட்ட உரிமையியல்நீதிமன்றம், ஸ்ரீபெரும்புதூர்\n	DISTRICT MUNSIF, SRIPERUMBUDUR	மாவட்ட உரிமையியல் நீதிபதி, ஸ்ரீபெரும்புதூர்\n	ஸ்ரீபெரும்புதூர்	SRIPERUMBUDUR	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKPC05	3	TNKP1E
KP1992	JUDICIAL MAGISTATE COURT, SRIPERUMBUDUR	குற்றவியல் நடுவா்நீதிமன்றம், ஸ்ரீபெரும்புதூர்	JUDICIAL MAGISTRATE, SRIPERUMBUDUR	குற்றவியல் நடுவா்நீதிபதி, ஸ்ரீபெரும்புதூர்	ஸ்ரீபெரும்புதூர்	SRIPERUMBUDUR	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKPC05	3	TNKP1C
KP1971	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE, UTHIRAMERUR	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், உத்திரமேரூர்.	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE, UTHIRAMERUR	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிபதி, உத்திரமேரூர்.	உத்திரமேரூர்	UTHIRAMERUR	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKPC06	3	TNKP10
ME2772	Sub Court, Mahe	சாா்பு நீதிமன்றம்,மாஹே.	Sub Judge	சாா்பு நீதிபதி,மாஹே.	மாஹே.	Mahe	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYMEC03	3	PYME01
ME2773	District Munsif cum Judicial Magistrate Court, Mahe	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம்,மாஹே.	District Munsif -cum-Judicial Magistrate	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவா் ,மாஹே.	மாஹே.	Mahe	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYMEC03	3	PYME02
VL4351	Principal District Court, Vellore	முதன்மை மாவட்ட நீதிமன்றம், வேலுாா்	Principal District Judge, Vellore	முதன்மை மாவட்ட நீதிபதி, வேலுாா்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL01
VL4352	Principal Labour Court, Vellore	முதன்மை தொழிலாளர் நீதிமன்றம், வேலூர்	Presiding Officer, Principal Labour Court	தலைமையேற்பு அதிகாரி, முதன்மை தொழிலாளர் நீதிபதி, வேலுாா்	வேலுாா்	Vellore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL02
VL4353	Additional Labour Court, Vellore	கூடுதல் தொழிலாளா் நீதிமன்றம், வேலுாா்	Presiding Officer, Additional Labour Court	தலைமையேற்பு அதிகாரி, கூடுதல் தொழிலாளா் நீதிபதி, வேலுாா்	வேலுாா்	Vellore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL02
VL4354	I Addlitional District Court, Vellore	முதலாவது கூடுதல் மாவட்ட மற்றும் அமா்வு நீதிமன்றம், வேலுாா்	I Additional District and Sessions Judge, Vellore	முதலாவது கூடுதல் மாவட்ட மற்றும் அமா்வு நீதிபதி, வேலுாா்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL01
VL4399	 Additional District Court FTC, Vellore	கூடுதல் மாவட்ட நீதிமன்றம் (விரைவு நீதிமன்றம்), வேலுாா்	Additional District Judge(Fast Track Court), Vellore	கூடுதல் மாவட்ட நீதிபதி (விரைவு நீதிமன்றம்), வேலுாா்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL01
VL4367	Mahila Court, Vellore	விரைவு மகளிா் நீதிமன்றம், வேலூர்	The Sessions Judge, Fast Track Mahila Court	அமா்வு நீதிபதி, மகளிா் நீதிமன்றம், விரைவு நீதிமன்றம்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL09
VL4401	Sessions Court for POCSO Act Cases, Vellore	சிறப்பு நீதிமன்றம் (போக்ஸ்கோ வழக்குகள்), வேலுாா்	Sessions Judge, Special Court For Exclusive Trail of Cases Under POCSO Act, 	அமா்வு நீதிபதி(போக்ஸ்கோ வழக்குகள்), சிறப்பு நீதிமன்றம், வேலுாா்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL28
VL4403	Special Court For SC/ST Cases, Vellore	சிறப்பு நீதிமன்றம் எஸ்.சி/எஸ்.டி  வழக்குகள், வேலூர்	Sessions Judge, Special Court for SC/ST Act, Vellore	அமா்வு நீதிபதி, எஸ்.சி/எஸ்.டி வழக்குகள், சிறப்பு நீதிமன்றம், வேலுாா்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL29
VL4366	Family Court, Vellore	குடும்பநல நீதிமன்றம், வேலுாா்	The Judge,Family Court, Vellore	நீதிபதி, வேலுாா்	வேலுாா்	Vellore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL08
VL4355	Chief Judicial Magistrate court, Vellore	தலைமை குற்றவியல்  நீதிமன்றம், வேலுாா்	Chief Judicial Magistrate, Vellore	தலைமை குற்றவியியல் நீதித்துறை நடுவா், வேலுாா்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL03
VL4356	Sub Court, Vellore	முதன்மை சாா்பு நீதிமன்றம், வேலுாா்	Principal Subordinate Judge, Vellore	முதன்மை சாா்பு நீதிபதி, வேலுாா்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL04
VL4400	Additional Sub Court, Vellore	கூடுதல் சார்பு நீதிமன்றம், வேலுாா்	Additional Subordinate Judge, Vellore	கூடுதல் சார்பு நீதிபதி, வேலுாா்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL04
VL4364	Special Sub Court LAOP, Vellore	சிறப்பு சாா்பு நீதிமன்றம், வேலுாா்	Special Subordinate Judge (LAOP), Vellore	சிறப்பு சாா்பு நீதிபதி(நில ஆா்ஜித வழக்குகள்), வேலுாா்	வேலுாா்	Vellore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL06
VL4357	Principal District Munsif Court, Vellore	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம், வேலுாா்	Principal District Munsif, Vellore	முதன்மை மாவட்ட உாிமையியல் நீதிபதி, வேலுாா்	வேலுாா்	Vellore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL05
VL4358	Additional District Munsif Court, Vellore	கூடுதல் மாவட்ட உாிமையியல் நீதிமன்றம், வேலுாா்	Additional District Munsif, Vellore	கூடுதல் மாவட்ட உாிமையியல் நீதிபதி, வேலுாா்	வேலுாா்	Vellore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL05
VL4359	Judicial Magistrate I Court, Vellore	நீதித்துறை நடுவா் நீதிமன்றம் எண்.1, வேலுாா்	Judicial Magistrate No.1,Vellore	நீதித்துறை நடுவா் எண்.1, வேலுாா்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL03
VL4360	Judicial Magistrate II Court, Vellore	நீதித்துறை நடுவா் நீதிமன்றம் எண்.2, வேலுாா்	Judicial Magistrate No.2,Vellore	நீதித்துறை நடுவா் எண்.2, வேலுாா்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL03
VL4361	Judicial Magistrate III Court, Vellore	நீதித்துறை நடுவா் நீதிமன்றம் எண்.3, வேலுாா்	Judicial Magistrate No.3,Vellore	நீதித்துறை நடுவா் எண்.3, வேலுாா்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL03
VL4362	Judicial Magistrate IV Court, Vellore	நீதித்துறை நடுவா் நீதிமன்றம் எண்.4, வேலுாா்	Judicial Magistrate No.4,Vellore	நீதித்துறை நடுவா் எண்.4, வேலுாா்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL03
VL4363	Judicial Magistrate V Court, Vellore	நீதித்துறை நடுவா் நீதிமன்றம் எண்.5, வேலுாா்	Judicial Magistrate No.5,Vellore	நீதித்துறை நடுவா் எண்.5, வேலுாா்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL03
VL4402	Additional Mahila JM Court, Vellore	கூடுதல் மகளிா் (நீதித்துறை நடுவா் நீதிமன்றம்), வேலூர்	Judicial Magistrate (Additional Mahila Court), Vellore	நீதித்துறை நடுவா்(கூடுதல் மகளிா் நீதிமன்றம்), வேலுாா்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL03
VL4365	Judicial Magistrate  Court FTC, Vellore	நீதித்துறை நடுவா் (விரைவு நீதிமன்றம்), வேலுாா்	Judicial Magistrate (FTC), Vellore	நீதித்துறை நடுவா்	வேலுாா்	Vellore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC01	4	TNVL03
VL4406	Sub Court, Katpadi	சார்பு நீதிமன்றம், காட்பாடி	Subordinate Judge, Katpadi	சார்பு நீதிபதி, காட்பாடி	காட்பாடி	Katpadi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC02	4	TNVL2C
VL4378	District Munsif Court, Katpadi	மாவட்ட உாிமையியல் நீதிமன்றம், காட்பாடி	District Munsif,Katpadi	மாவட்ட உாிமையியல் நீதிபதி, காட்பாடி	காட்பாடி	Katpadi	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC02	4	TNVL23
VL4379	Judicial Magistrate Court, Katpadi	நீதித்துறை நடுவா் நீதிமன்றம், காட்பாடி	Judicial Magistrate,Katpadi	நீதித்துறை நடுவா், காட்பாடி	காட்பாடி	Katpadi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC02	4	TNVL24
VL4375	Sub Court, Gudiyatham	சாா்பு நீதிமன்றம், குடியாத்தம்	Subordinate Judge, Gudiyatham	சாா்பு நீதிபதி, குடியாத்தம்	 குடியாத்தம்	Gudiyatham	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC03	4	TNVL0F
VL4376	 District Munsif court, Gudiyatham	மாவட்ட உாிமையியல் நீதிமன்றம், குடியாத்தம்	District Munsif, Gudiyatham	மாவட்ட உாிமையியல் நீதிபதி, குடியாத்தம்	 குடியாத்தம்	Gudiyatham	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC03	4	TNVL10
VL4377	 Judicial Magistrate Court, Gudiyatham	நீதித்துறை நடுவா் நீதிமன்றம்,  குடியாத்தம்	Judicial Magistrate, Gudiyatham	நீதித்துறை நடுவா், குடியாத்தம்	 குடியாத்தம்	Gudiyatham	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVLC03	4	TNVL11
DP1651	Principal District Court	முதன்மை மாவட்ட நீதிமன்றம்	Principal District Judge	முதன்மை மாவட்ட நீதிபதி	தருமபுரி	Dharmapuri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP01
DP1652	Additional District Court	கூடுதல் மாவட்ட நீதிமன்றம்	Additional District Judge	கூடுதல் மாவட்ட நீதிபதி	தருமபுரி	Dharmapuri	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP01
DP1653	Principal Sub Court	முதன்மை சார்பு நீதிமன்றம்	Principal Sub Judge	முதன்மை சார்பு நீதிபதி	தருமபுரி	Dharmapuri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP02
DP1654	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	தருமபுரி	Dharmapuri	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP03
DP1655	Judicial Magistrate Court No 1	குற்றவியல் நீதிமன்றம் எண் 1	Judicial Magistrate 	குற்றவியல் நீதித்துறை நடுவர்	தருமபுரி	Dharmapuri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP04
DP1656	Judicial Magistrate Court No 2	குற்றவியல் நீதிமன்றம் எண் 2	Judicial Magistrate 	குற்றவியல் நீதித்துறை நடுவர்	தருமபுரி	Dharmapuri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP04
DP1657	Chief Judicial Magistrate Court	தலைமை குற்றவியல் நீதிமன்றம்	Chief Judicial Magistrate	தலைமை குற்றவியல் நீதிபதி 	தருமபுரி	Dharmapuri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP04
DP1667	Judicial Magistrate Fast Track Court Magisterial Level	குற்றவியல் நீதித்துறை நடுவர் விரைவு நீதிமன்றம்	Judicial Magistrate  	குற்றவியல் நீதித்துறை நடுவர்	தருமபுரி	Dharmapuri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP09
DP1665	Fast Track Mahila Court	மகளிர் விரைவு நீதிமன்றம் 	Sessions Judge Fast Track Mahia court	அமர்வு  நீதிபதி,  மகளிர் விரைவு நீதிமன்றம் 	தருமபுரி	Dharmapuri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP12
DP1666	Special Court for Land Grabbing Cases	சிறப்பு நீதிமன்றம் நில அபகரிப்பு வழக்குகள்	Judicial Magistrate 	குற்றவியல் நீதித்துறை நடுவர்	தருமபுரி	Dharmapuri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP0D
DP1662	Special District Court to deal with MCOP Cases	சிறப்பு மாவட்ட நீதிமன்றம் மோட்டார் வாகனதீர்ப்பாயம்	Special District Judge to deal with MCOP Cases	சிறப்பு  மாவட்ட நீதிபதி மோட்டார் வாகனதீர்ப்பாயம்	தருமபுரி	Dharmapuri	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP0A
DP1663	Family Court	குடும்பநல நீதிமன்றம்,	Judge, Family Court	நீதிபதி, குடும்பநல நீதிமன்றம்	தருமபுரி	Dharmapuri	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP0B
DP1664	Special Sub Court to deal with MCOP Cases	சிறப்பு சார்பு நீதிமன்றம் மோட்டார் வாகனதீர்ப்பாயம்	Special Sub Judge to deal with MCOP Cases	சிறப்பு  சார்பு நீதிபதி மோட்டார் வாகனதீர்ப்பாயம்	தருமபுரி	Dharmapuri	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP0C
DP1673	Additional Sub Court	கூடுதல் சார்பு நீதிமன்றம்	Additional Sub Judge	கூடுதல் சார்பு நீதிபதி	தருமபுரி	Dharmapuri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP02
DP1674	Additional Mahila Court Judicial Magistrate Level	கூடுதல் மகளிர் நீதிமன்றம்  நீதித்துறை நடுவர் நிலை	Judicial Magistrate 	குற்றவியல் நீதித்துறை நடுவர்	தருமபுரி	Dharmapuri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP04
SA3053	Labour Court	தொழிலாளர் நீதிமன்றம்	Presiding Officer, Labour Court	தொழிலாளர் நீதிபதி, தொழிலாளர் நீதிமன்றம்	சேலம்	Salem	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA02
SA3055	Family Court	குடும்ப நல நீதிமன்றம்	Judge, Family Court	நீதிபதி, குடும்பநல நீதிமன்றம்	சேலம்	Salem	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA03
DP1679	Special Court for Exclusive trial of cases under POCSO Act	சிறப்பு நீதிமன்றம் போக்ஸோ சட்ட வழக்குகள்	Sessions Judge, Special Court for Exclusive trial of cases under POCSO Act	அமர்வு  நீதிபதி, சிறப்பு நீதிமன்றம் போக்ஸோ சட்ட வழக்குகள்	தருமபுரி	Dharmapuri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC01	5	TNDP1E
DP1658	Judicial Magistrate Court 	குற்றவியல் நடுவர் நீதிமன்றம்	Judicial Magistrate 	குற்றவியல் நீதித்துறை நடுவர்	 பாலக்கோடு	Palacode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC02	5	TNDP05
DP1670	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	 பாலக்கோடு	Palacode	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC02	5	TNDP0E
DP1672	Sub Court	 சார்பு நீதிமன்றம்	Sub Judge	சார்பு நீதிபதி	 பாலக்கோடு	Palacode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC02	5	TNDP05
DP1668	Sub Court	 சார்பு நீதிமன்றம்	Sub Judge	சார்பு நீதிபதி	அரூர்	Harur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC03	5	TNDP10
DP1669	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	அரூர்	Harur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC03	5	TNDP11
DP1660	Judicial Magistrate Court 	குற்றவியல் நடுவர் நீதிமன்றம்	Judicial Magistrate 	குற்றவியல் நீதித்துறை நடுவர்	அரூர்	Harur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC04	5	TNDP07
DP1659	District Munsif Cum Judicial Magistrate Court	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம்	District Munsif cum Judicial Magistrate	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர்	பென்னாகரம்	Pennagaram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC05	5	TNDP06
DP1661	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	பாப்பிரெட்டிப்பட்டி	Pappireddipatty	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC06	5	TNDP08
DP1671	Judicial Magistrate 	குற்றவியல் நடுவர் நீதிமன்றம்	Judicial Magistrate 	குற்றவியல் நீதித்துறை நடுவர்	பாப்பிரெட்டிப்பட்டி	Pappireddipatty	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC06	5	TNDP13
DP1678	Sub Court	 சார்பு நீதிமன்றம்	Sub Judge	சார்பு நீதிபதி	பாப்பிரெட்டிப்பட்டி	Pappireddipatty	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC07	5	TNDP1D
DP1677	District Munsif Cum Judicial Magistrate Court	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம்	District Munsif cum Judicial Magistrate	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர்	காரிமங்கலம்	Karimangalam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNDPC08	5	TNDP1C
VP4551	Principal District Court, Villupuram	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிமன்றம், விழுப்புரம்	Principal District and Sessions Judge	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிபதி	விழுப்புரம்	Villupuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP01
VP4553	Mahila Court, Villupuram	மகளிர் நீதிமன்றம், விழுப்புரம்	Sessions Judge, Magalir Neethi Mandram (Fast Track Mahila Court)	அமர்வு நீதிபதி, மகளிர் நீதிமன்றம்	விழுப்புரம்	Villupuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP01
VP4603	Additional District Court (Fast Track Court), Villupuram	கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிபதி , விழுப்புரம்	Additional District Judge (Fast Track Court)	கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிபதி	விழுப்புரம்	Villupuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP01
VP4552	Principal Sub Court, Villupuram	முதன்மை சார்பு நீதிமன்றம், விழுப்புரம்	Principal Sub Judge	முதன்மை சார்பு நீதிபதி	விழுப்புரம்	Villupuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP02
VP4558	I Additional Sub Court, Villupuram	முதலாவது கூடுதல் சார்பு நீதிமன்றம், விழுப்புரம்	I Additional Sub Judge	முதலாவது கூடுதல் சார்பு நீதிபதி	விழுப்புரம்	Villupuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP02
VP4559	II Additional Sub Court, Villupuram	இரண்டாவது கூடுதல் சார்பு நீதிமன்றம், விழுப்புரம்	II Additional Sub Judge	இரண்டாவது கூடுதல் சார்பு நீதிபதி	விழுப்புரம்	Villupuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP02
VP4554	Special District Judge MCOP Cases, Villupuram	சிறப்பு மாவட்ட நீதிமன்றம் (மோட்டார் வாகன வழக்குகள்), விழுப்புரம்	Special District Judge, to deal with MCOP Cases, Villupuram	சிறப்பு மாவட்ட நீதிபதி (MCOP வழக்குகள்), விழுப்புரம்	விழுப்புரம்	Villupuram	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP03
VP4555	Family Court, Villupuram	குடும்பநல நீதிமன்றம், விழுப்புரம்	Judge, Family Court	நீதிபதி, குடும்பநல நீதிமன்றம்.	விழுப்புரம்	Villupuram	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP04
VP4569	II Additional District Court, Tindivanam	இரண்டாவது  கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம், திண்டிவனம்	II Additional District Judge, Tindivanam	கூடுதல் மாவட்ட நீதிபதி எண் - 2, திண்டிவனம்	திண்டிவனம்	Tindivanam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC02	7	TNVP0D
VP4556	Special Court for SC/ST(POA) Act, Villupuram	சிறப்பு அமர்வு நீதிமன்றம், எஸ்சி எஸ்டி வழக்குகள், விழுப்புரம்	Sessions Judge, Special Court for Exclusive trial of Cases registered under SC/ST(POA) ACT	சிறப்பு அமர்வு நீதிபதி, எஸ்.சி எஸ்.எஸ்டி வழக்குகள்	விழுப்புரம்	Villupuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP05
VP4557	Chief Judicial Magistrate, Villupuram	தலைமை குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், விழுப்புரம்	Chief Judicial Magistrate	தலைமை குற்றவியல் நீதிபதி	விழுப்புரம்	Villupuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP06
VP4565	Judicial Magistrate Court No I, Villupuram	குற்றவியல் நீதிமன்றம் எண் - 1, விழுப்புரம்	Judicial Magistrate No I	குற்றவியல் நீதிபதி எண் - 1	விழுப்புரம்	Villupuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP06
VP4566	Judicial Magistrate Court No II, Villupuram	குற்றவியல் நீதிமன்றம் எண் - 2, விழுப்புரம்	Judicial Magistrate No II	குற்றவியல் நீதிபதி எண் - 2	விழுப்புரம்	Villupuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP06
VP4560	Special Sub Court-I(MCOP Cases), Villupuram	சிறப்பு சார்பு நீதிமன்றம் எண் 1 (மோட்டார் வாகன வழக்குகள்), விழுப்புரம்	Special Sub Judge No.1 (MCOP Cases), Villupuram	சிறப்பு சார்பு நீதிபதி எண் - 1 (MCOP வழக்குகள்), விழுப்புரம்	விழுப்புரம்	Villupuram	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP07
VP4561	Special Sub Court-II(MCOP Cases), Villupuram	சிறப்பு சார்பு நீதிமன்றம் எண் 2 (மோட்டார் வாகன வழக்குகள்), விழுப்புரம்	Special Sub Judge No.2 (MCOP Cases), Villupuram	சிறப்பு சார்பு நீதிபதி எண் - 2 (MCOP வழக்குகள்), விழுப்புரம்	விழுப்புரம்	Villupuram	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP08
VP4562	Special Court (PCA Cases), Villupuram	ஊழல் தடுப்பு வழக்குகள் நீதிமன்றம், விழுப்புரம்	Special Judge, Special Court for trial of cases under Prevention of Corruption Act	சிறப்பு நீதிபதி, ஊழல் தடுப்பு வழக்குகள்.	விழுப்புரம்	Villupuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP09
VP4563	Principal District Munsif Court, Villupuram	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், விழுப்புரம்	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	விழுப்புரம்	Villupuram	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP0A
VP4567	Special Court for Land Grabbing Cases, Villupuram	சிறப்பு நீதிமன்றம் நில அபகரிப்பு வழக்குகள், விழுப்புரம்	Special Judicial Magistrate, Special Court for Exclusive Trial of Land Grabbing Cases	சிறப்பு நீதிபதி, நில அபகரிப்பு வழக்குகள்	விழுப்புரம்	Villupuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP0B
VP4604	Special District Court For The Cases Under Ndps Act , Villupuram	போதைப் பொருள் மற்றும் உளச்சார்புள்ள சட்ட வழக்குகள் நீதிமன்றம், விழுப்புரம்	Special Judge, Special Court for trial of Narcotic Drugs and Psychotrophic Substances Act Cases	சிறப்பு நீதிபதி, போதைப்பொருள் தடுப்பு வழக்குகள்.	விழுப்புரம்	Villupuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP29
VP4607	Special Court For Exclusive Trial Of Cases Under POCSO Act, Villupuram	சிறப்பு நீதிமன்றம், பாலியல் குற்றங்களிலிருந்து குழந்தைகளை பாதுகாக்கும் சட்டம் 2012, விழுப்புரம்	Sessions Judge, Special Court for exclusive trial of cases under POCSO Act	அமர்வு நீதிபதி, போக்சோ	விழுப்புரம்	Villupuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP2F
VP4608	Additional Mahila Court (in the Cadre Of Judicial Magistrate), Villupuram	கூடுதல் மகளிர் நீதிமன்றம், விழுப்புரம்	Judicial Magistrate, Additional Mahila Court	குற்றவியல் நீதிபதி, கூடுதல் மகளிர் நீதிமன்றம்	விழுப்புரம்	Villupuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP30
VP4606	District Munsif -cum- Judicial Magistrate Court, Vikravandi	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், விக்கிரவாண்டி	District Munsif Cum Judicial Magistrate,Vikravandi	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர்,விக்கிரவாண்டி	விக்கிரவாண்டி	Vikravandi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC05	7	TNVP2E
VP4576	District Munsif -cum- Judicial magistrate Court, Vanur	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், வானூர்	District Munsif Cum Judicial Magistrate,Vanur	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர், வானூர்	வானூர்	Vanur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC04	7	TNVP12
VP4568	I Additional District Court, Tindivanam	முதலாவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம், திண்டிவனம்	I Additional District Judge, Tindivanam	கூடுதல் மாவட்ட நீதிபதி எண் - 1, திண்டிவனம்	திண்டிவனம்	Tindivanam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC02	7	TNVP0C
ED1880	Judicial Magistrate No.1, Bhavani	நீதித்துறை நடுவர் நீதிமன்றம் எண்.1 , பவானி	Judicial Magistrate No.1	நீதித்துறை நடுவர் எண்.1	பவானி	Bhavani	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC05	10	TNED14
VP4570	Principal Sub Court, Tindivanam	முதன்மை சார்பு நீதிமன்றம், திண்டிவனம்	Principal Sub Judge, Tindivanam	முதன்மை சார்பு நீதிபதி, திண்டிவனம்	திண்டிவனம்	Tindivanam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC02	7	TNVP0E
VP4571	Additional Sub Court, Tindivanam	கூடுதல் சார்பு நீதிமன்றம், திண்டிவனம்	\tAdditional Sub Judge, Tindivanam	கூடுதல் சார்பு நீதிபதி, திண்டிவனம்	திண்டிவனம்	Tindivanam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC02	7	TNVP0E
VP4572	Principal District Munsif Court, Tindivanam	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், திண்டிவனம்	Principal District Munsif, Tindivanam	முதன்மை மாவட்ட உரிமையியல் நீதிபதி, திண்டிவனம்	திண்டிவனம்	Tindivanam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC02	7	TNVP0F
VP4573	Additional District Munsif Court , Tindivanam	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், திண்டிவனம்	Additional District Munsif, Tindivanam	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி, திண்டிவனம்	திண்டிவனம்	Tindivanam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC02	7	TNVP0F
VP4574	Judicial Magistrate Court No I, Tindivanam	குற்றவியல் நீதிமன்றம்.I,  திண்டிவனம்	Judicial Magistrate I, Tindivanam	குற்றவியல் நீதிபதி எண் - 1, திண்டிவனம்	திண்டிவனம்	Tindivanam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC02	7	TNVP10
VP4575	Judicial Magistrate Court No II, Tindivanam	குற்றவியல் நீதிமன்றம்.II , திண்டிவனம்	\tJudicial Magistrate II, Tindivanam	குற்றவியல் நீதிபதி எண் - 2, திண்டிவனம்	திண்டிவனம்	Tindivanam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC02	7	TNVP11
VP4605	Motor Accident Claims Tribunal, Tindivanam	மோட்டார் வாகன விபத்து தீர்ப்பாயம், திண்டிவனம்	Presiding Officer, Motor Accident Claims Tribunal	முதன்மை அலுவலர், மோட்டார் வாகன விபத்து தீர்ப்பாயம்	திண்டிவனம்	Tindivanam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC02	7	TNVP2A
VP4613	District Munsif -Cum- Judicial magistrate court, Thiruvennainallur	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், திருவெண்ணெய்நல்லூர்	District Munsif Cum Judicial Magistrate,Thiruvennainallur	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் ,திருவெண்ணெய்நல்லூர்	திருவெண்ணெய்நல்லூர்	Thiruvennainallur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC06	7	TNVP34
VP4586	Judicial Magistrate Court, Gingee	குற்றவியல் நடுவர் நீதிமன்றம், செஞ்சி	Judicial Magistrate,Gingee	குற்றவியல் நீதிபதி , செஞ்சி	செஞ்சி	Gingee	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC03	7	TNVP18
VP4588	Principal District Munsif Court, Gingee	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், செஞ்சி	Principal District Munsif, Gingee	முதன்மை மாவட்ட உரிமையியல் நீதிபதி,செஞ்சி	செஞ்சி	Gingee	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC03	7	TNVP1A
VP4589	Additional District Munsif Court, Gingee	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், செஞ்சி	Additional District Munsif, Gingee	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி, செஞ்சி	செஞ்சி	Gingee	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC03	7	TNVP1A
VP4587	Sub Court, Gingee	சார்பு நீதிமன்றம், செஞ்சி	Subordinate Judge, Gingee	அமர்வு நீதிபதி, செஞ்சி	செஞ்சி	Gingee	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC03	7	TNVP19
VP4564	Additional District Munsif Court , Villupuram	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், விழுப்புரம்	Additional District Munsif	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	விழுப்புரம்	Villupuram	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNVPC01	7	TNVP0A
SA3051	Principal District Court	முதன்மை மாவட்ட நீதிமன்றம்	Principal District Judge	முதன்மை மாவட்ட நீதிபதி	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA01
SA3052	1st Additional District Court	முதலாவது கூடுதல் மாவட்ட நீதிமன்றம்	I Additiona District Judge	முதலாவது கூடுதல் மாவட்ட நீதிபதி	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA01
SA3054	Special Court for EC Act Cases	தனி நீதிமன்றம்,  அத்தியாவசியப்பண்டங்கள் மற்றும் வசிய பொருட்கள் தடுப்புச் சட்டம், சேலம்.	Special Judge for EC and NDPS Act Cases	சிறப்பு நீதிபதி, தனி நீதிமன்றம்  அத்தியாவசியப்பண்டங்கள் மற்றும் வசிய பொருட்கள் தடுப்புச் சட்டம், சேலம்.	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA1C
SA3056	Mahila Court	மகளிர் நீதிமன்றம்	Session Judge, Mahila Court	அமர்வு நீதிபதி, மகளிர் நீதிமன்றம்	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA1D
SA3057	2nd Additional District Court	இரண்டாவது கூடுதல் மாவட்ட நீதிமன்றம்	II Additional District Judge	இரண்டாவது கூடுதல் மாவட்ட நீதிபதி	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA01
SA3058	3rd Additional District Court	மூன்றாவது கூடுதல் மாவட்ட நீதிமன்றம்	III Additional District Judge	மூன்றாவது கூடுதல் மாவட்ட நீதிபதி	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA01
SA3102	POCSO Court	 போக்சோ நீதிமன்றம்	Session Judge, Special Court for Exclusive Trial of Cases under POCSO ACT	அமர்வு நீதிபதி, போக்சோ நீதிமன்றம்	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA1F
SA3105	Commercial Court in District Judge Level	வணிகவியல் மாவட்ட நீதிமன்றம்	Commercial Court in District Judge Level	வணிகவில் மாவட்ட நீதிபதி	சேலம்	Salem	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA23
SA3108	Special Court for Trial of Cases under SC/ST(POA) Act	சிறப்பு மாவட்ட நீதிமன்றம், ஆதி திராவிடர் மற்றும் பழங்குடியினர் வன்கொடுமை தடுப்புச் சட்டம்	Special District Judge for SC/ST (POA) Act	சிறப்பு மாவட்ட நீதிபதி, ஆதி திராவிடர் மற்றும் பழங்குடியினர் வன்கொடுமை தடுப்புச் சட்டம்	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA25
SA3106	Commercial Court in Senior Civil Judge Level	வணிகவியல் சார்பு நீதிமன்றம்	Commercial Court in Senior Civil Judge Level	வணிகவில் சார்பு நீதிபதி	சேலம்	Salem	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA24
SA3059	Chief Judicial Magistrate Court	தலைமை குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்.	Chief Judicial Magistrate	தலைமை குற்றவியல் நீதித்துறை நடுவர்	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA04
SA3066	Judicial Magistrate No. 01 Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 1	Judicial Magistrate No. 01  	குற்றவியல் நீதித்துறை நடுவர் எண். 1	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA04
SA3067	Judicial Magistrate No. 02 Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 2	Judicial Magistrate No. 02  	குற்றவியல் நீதித்துறை நடுவர்  எண். 2	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA04
SA3068	Judicial Magistrate No. 03 Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 3	Judicial Magistrate No. 03  	குற்றவியல் நீதித்துறை நடுவர்  எண். 3	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA04
SA3069	Judicial Magistrate No. 04 Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 4	Judicial Magistrate No. 04  	குற்றவியல் நீதித்துறை நடுவர்  எண். 4	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA04
SA3070	Judicial Magistrate No. 05 Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 5	Judicial Magistrate No. 05  	குற்றவியல் நீதித்துறை நடுவர்  எண். 5	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA04
SA3071	Judicial Magistrate No. 06 Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 6	Judicial Magistrate No. 06  	குற்றவியல் நீதித்துறை நடுவர்  எண். 6	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA04
SA3060	Principal Sub Court	முதன்மை சார்பு நீதிமன்றம்	Principal Sub Judge	முதன்மை சார்பு நீதிபதி	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA05
SA3061	1st Additional Sub Court	முதலாவது கூடுதல் சார்பு நீதிமன்றம்	I Additional Sub Judge	முதலாவது கூடுதல் சார்பு நீதிபதி	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA05
SA3062	2nd Additional Sub Court	இரண்டாவது கூடுதல் சார்பு நீதிமன்றம்	II Additional Sub Judge	இரண்டாவது கூடுதல் சார்பு நீதிபதி	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA05
SA3063	Principal District Munsif Court	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம்	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	சேலம்	Salem	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA06
SA3064	1st Additional District Munsif Court	முதலாவது கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம்	I Additional District Munsif	முதலாவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	சேலம்	Salem	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA06
SA3065	2nd Additional District Munsif Court	இரண்டாவது கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம்	II Additional District Munsif	இரண்டாவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	சேலம்	Salem	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA06
SA3098	3rd Additional District Munsif Court	மூன்றாவது கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம்	III Additional District Munsif	மூன்றாவது  கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	சேலம்	Salem	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA06
SA3099	4th Additional District Munsif Court	நான்காவது கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம்	IV Additional District Munsif	நான்காவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	சேலம்	Salem	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA06
SA3096	Sub Court	சார்பு நீதிமன்றம்	Subordinate Judge	சார்பு நீதிபதி	ஓமலூர்	Omalur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC06	8	TNSA19
SA3092	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	ஓமலூர்	Omalur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC06	8	TNSA0F
SA3076	Spl. District MCOP Cases	சிறப்பு மாவட்ட மோட்டார் விபத்து உரிமைகோரல் தீர்ப்பாயம் நீதிமன்றம்	Special District Judge for MCOP Case	சிறப்பு மாவட்ட நீதிபதி (மோட்டார் விபத்து உரிமைகோரல் தீர்ப்பாயம்)	சேலம்	Salem	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA0A
SA3077	Spl. Sub Court for MCOP -01	சிறப்பு சார்பு நீதிமன்றம் (மோட்டார் விபத்து உரிமைகோரல் தீர்ப்பாயம்), எண்.1	Spl. Sub Judge for MCOP Case No.1	சிறப்பு சார்பு நீதிபதி (மோட்டார் விபத்து உரிமைகோரல் தீர்ப்பாயம்), எண்.1	சேலம்	Salem	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA0B
SA3078	Spl. Sub Court for MCOP -02	சிறப்பு சார்பு நீதிமன்றம் (மோட்டார் விபத்து உரிமைகோரல் தீர்ப்பாயம்), எண்.2	Spl. Sub Judge for MCOP Case No.2	சிறப்பு சார்பு நீதிபதி (மோட்டார் விபத்து உரிமைகோரல் தீர்ப்பாயம்), எண்.2	சேலம்	Salem	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA0C
SA3080	Additional Mahila Court	கூடுதல் மகளிர் நீதிமன்றம்	Additional Mahila Judge	கூடுதல் மகளிர் நீதிபதி	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA04
SA3079	Special Court for Prevention of Corruption Act Cases	ஊழல் தடுப்புச் சட்ட விசாரணைக்கான சிறப்பு நீதிமன்றம்	Special Judge, Special Court for Trial of cases under Prevention of Corruption Act cases	சிறப்பு நீதிபதி, ஊழல் தடுப்புச் சட்ட விசாரணைக்கான சிறப்பு நீதிமன்றம்	சேலம்	Salem	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC01	8	TNSA0D
SA3095	FTC, Additional District Court	கூடுதல் மாவட்ட நீதிமன்றம் (விரைவு நீதிமன்றம்)	Additional District Judge, FTC Mettur	கூடுதல் மாவட்ட நீதிபதி, விரைவு நீதிமன்றம், மேட்டுர்	மேட்டூர்	Mettur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC02	8	TNSA1A
SA3088	Sub Court	சார்பு நீதிமன்றம்	Subordinate Judge	சார்பு நீதிபதி	மேட்டூர்	Mettur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC02	8	TNSA16
SA3089	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	மேட்டூர்	Mettur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC02	8	TNSA17
SA3090	Judicial Magistrate  No. 01 Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 1	Judicial Magistrate  No. 01	குற்றவியல் நீதித்துறை நடுவர் எண். 2	மேட்டூர்	Mettur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC02	8	TNSA18
SA3091	Judicial Magistrate No. 02 Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 2	Judicial Magistrate No. 02	குற்றவியல் நீதித்துறை நடுவர் எண். 2	மேட்டூர்	Mettur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC02	8	TNSA18
SA3109	Additional District Court	கூடுதல் மாவட்ட நீதிமன்றம்	Additional District Judge,	கூடுதல் மாவட்ட நீதிபதி	ஆத்தூர்	Attur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC03	8	TNSA26
SA3083	Sub Court	சார்பு நீதிமன்றம்	Subordinate Judge	சார்பு நீதிபதி	ஆத்தூர்	Attur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC03	8	TNSA12
SA3084	Principal District Munsif Court	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம்	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	ஆத்தூர்	Attur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC03	8	TNSA13
SA3100	Addl. District Munsif Court	கூடுதல் மாமவட்ட உரிமையியல் நீதிமன்றம்	Addl. District Munsif	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	ஆத்தூர்	Attur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC03	8	TNSA13
SA3085	Judicial Magistrate No. 01 Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 1	Judicial Magistrate No. 01  	குற்றவியல் நீதித்துறை நடுவர் எண். 1	ஆத்தூர்	Attur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC03	8	TNSA14
SA3086	Judicial Magistrate No. 02 Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 2	Judicial Magistrate No. 02	குற்றவியல் நீதித்துறை நடுவர் எண். 2	ஆத்தூர்	Attur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC03	8	TNSA14
SA3087	FTC Level, Judicial Magistrate	விரைவு நீதிமன்றம், நீதித்துறை நடுவர் நிலை	\N	நீதித்துறை நடுவர், விரைவு நீதிமன்றம்	ஆத்தூர்	Attur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC04	8	TNSA15
SA3072	Sub Court	சார்பு நீதிமன்றம்	\N	சார்பு நீதிபதி	சங்ககிரி	Sankari	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC05	8	TNSA07
SA3073	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	சங்ககிரி	Sankari	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC05	8	TNSA08
SA3074	Judicial Magistrate No. 01 Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 1	Judicial Magistrate No. 01  	குற்றவியல் நீதித்துறை நடுவர் எண். 1	சங்ககிரி	Sankari	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC05	8	TNSA09
SA3075	Judicial Magistrate No. 02 Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 2	Judicial Magistrate No. 02	குற்றவியல் நீதித்துறை நடுவர் எண். 2	சங்ககிரி	Sankari	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC05	8	TNSA09
SA3094	Judicial Magistrate Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate	குற்றவியல் நீதித்துறை நடுவர்	ஓமலூர்	Omalur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC06	8	TNSA10
SA3093	FTC Level, Judicial Magistrate	விரைவு நீதிமன்றம், நீதித்துறை நடுவர் நிலை	Judicial Magistrate (Fast Track Court)	நீதித்துறை நடுவர், விரைவு நீதிமன்றம்	ஓமலூர்	Omalur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC06	8	TNSA11
SA3097	District Munsif cum Judicial Magistrate Court	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்,	District Munsif cum Judicial Magistrate	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர்	வாழப்பாடி	Vazhapadi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC07	8	TNSA1B
SA3101	District Munsif cum Judicial Magistrate Court	மாவட்ட உரிமையியல்  மற்றும் குற்றவியல் நீதித்துறை  நடுவர் நீதிமன்றம்,	District Munsif cum Judicial Magistrate	மாவட்ட உரிமையியல் நீதிமன்றம் மற்றும் குற்றவியல் நீதித்துறை நடுவர்  	எடப்பாடி	Edapaddi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC08	8	TNSA1E
SA3103	District Munsif cum Judicial Magistrate Court	மாவட்ட உரிமையியல்  மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்,	District Munsif cum Judicial Magistrate	மாவட்ட உரிமையியல் நீதிமன்றம் மற்றும் குற்றவியல் நீதித்துறை  நடுவர்  	ஏற்காடு	Yercaud	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSAC09	8	TNSA21
ED1851	Principal District Court and Sessions Court, Erode	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிமன்றம், ஈரோடு	Principal District and Sessions Judge	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிபதி	 ஈரோடு	Erode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC01	10	TNED01
ED1852	1 Additional District and Sessions Court, Erode	முதலாவது  மாவட்ட மற்றும் அமர்வு நீதிமன்றம், ஈரோடு	1 Additional District and sessions Judge	முதலாவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிபதி	 ஈரோடு	Erode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC01	10	TNED01
ED1853	2 Additional District and Sessions Court, Erode	இரண்டாவது  மாவட்ட மற்றும் அமர்வு நீதிமன்றம், ஈரோடு	2 Additional District and Sessions Judge	இரண்டாவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிபதி	 ஈரோடு	Erode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC01	10	TNED01
ED1854	Principal Subordinate Court, Erode	முதன்மை சார்பு நீதிமன்றம், ஈரோடு	Principal Subordinate Judge	முதன்மை சார்பு நீதிமன்றம்	 ஈரோடு	Erode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC01	10	TNED02
ED1855	1 Additional Subordinate Court, Erode	முதலாவது சார்பு நீதிமன்றம், ஈரோடு	1 Additional Subordinate Judge	முதலாவது கூடுதல் சார்பு நீதிபதி	 ஈரோடு	Erode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC01	10	TNED02
ED1856	2 Additional Subordinate Court, Erode	இரண்டாவது சார்பு நீதிமன்றம், ஈரோடு	2 Additional Subordinate Judge	இரண்டாவது கூடுதல் சார்பு நீதிபதி	 ஈரோடு	Erode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC01	10	TNED02
ED1857	Principal District Munsif, Erode	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், ஈரோடு	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	 ஈரோடு	Erode	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC01	10	TNED03
ED1858	1 Additional District Munsif, Erode	முதலாவது மாவட்ட உரிமையியல் நீதிமன்றம், ஈரோடு	1 Additional District Munsif	முதலாவது உரிமையியல் சார்பு நீதிபதி	 ஈரோடு	Erode	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC01	10	TNED03
ED1859	2 Additional District Munsif, Erode	இரண்டாவது மாவட்ட உரிமையியல் நீதிமன்றம், ஈரோடு	2 Additional District Munsif	இரண்டாவது உரிமையியல் சார்பு நீதிபதி	 ஈரோடு	Erode	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC01	10	TNED03
ED1883	Fast Track Mahila Court, Erode	மகளிர் விரைவு நீதிமன்றம், ஈரோடு	Sessions Judge	அமர்வு நீதிபதி	 ஈரோடு	Erode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC01	10	TNED1B
ED1888	Family Court, Erode	குடும்பநல நீதிமன்றம், ஈரோடு	Judge	நீதிபதி	 ஈரோடு	Erode	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC01	10	TNED1D
ED1874	District Munsif, Bhavani	முதன்மை மாவட்ட உரிமையியல்நீதிமன்றம், பவானி	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	பவானி	Bhavani	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC05	10	TNED0F
ED1884	Special District Court (To deal with MCOP Cases), Erode	சிறப்பு மாவட்ட நீதிமன்றம், மோட்டார் வாகன வழக்குகளை விசாரிக்க சிறப்பு மாவட்ட நீதிமன்றம், ஈரோடு	Special District Judge (To deal with MCOP Cases)	சிறப்பு மாவட்ட நீதிபதி, மோட்டார் வாகன வழக்குகளை விசாரிக்க சிறப்பு மாவட்ட நீதிமன்றம்	 ஈரோடு	Erode	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC01	10	TNED17
ED1894	Additional Mahila Court, Erode	கூடுதல் மகளிர் நீதிமன்றம், ஈரோடு	Judicial Magistrate, Additional Mahila Court, Erode	நீதித்துறை நடுவர், கூடுதல் மகளிர் நீதிமன்றம்	 ஈரோடு	Erode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC01	10	TNED04
ED1860	Chief Judicial Magistrate, Erode	தலைமை குற்றவியல் நீதிமன்றம், ஈரோடு	Chief Judicial Magistrate	தலைமை குற்றவியல் நீதித்துறை நடுவர்	 ஈரோடு	Erode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC02	10	TNED04
ED1861	Judicial Magistrate Court No.1, Erode	நீதித்துறை நடுவர் நீதிமன்றம் எண்.1, ஈரோடு	Judicial Magistrate No.1	நீதித்துறை நடுவர் எண்.1	 ஈரோடு	Erode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC02	10	TNED04
ED1862	Judicial Magistrate Court No.2, Erode	நீதித்துறை நடுவர் நீதிமன்றம் எண்.2, ஈரோடு	Judicial Magistrate No.2	நீதித்துறை நடுவர் எண்.2	 ஈரோடு	Erode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC02	10	TNED04
ED1863	Judicial Magistrate Court No.3, Erode	நீதித்துறை நடுவர் நீதிமன்றம் எண்.3, ஈரோடு	Judicial Magistrate No.3	நீதித்துறை நடுவர் எண்.3	 ஈரோடு	Erode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC02	10	TNED04
ED1881	Judicial Magistrate Fast Track Court No.1, Erode	நீதித்துறை நடுவர் விரைவு நீதிமன்றம் எண்.1, ஈரோடு	Judicial Magistrate Fast Track Court No.1	நீதித்துறை நடுவர் விரைவு நீதிமன்றம் எண்.1	 ஈரோடு	Erode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC02	10	TNED15
ED1882	Judicial Magistrate Fast Track Court No.2, Erode	நீதித்துறை நடுவர் விரைவு நீதிமன்றம் எண்.2, ஈரோடு	Judicial Magistrate Fast Track Court No.2	நீதித்துறை நடுவர் விரைவு நீதிமன்றம் எண்.2	 ஈரோடு	Erode	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC02	10	TNED16
ED1885	Special Sub Court (To deal with MCOP Cases), Erode	சிறப்பு சார்பு நீதிமன்றம், மோட்டார் வாகன வழக்குகளை விசாரிக்க சிறப்பு சார்பு நீதிமன்றம், ஈரோடு	Special Subordinate Judge (To deal with MCOP Cases)	சிறப்பு சார்பு நீதிபதி, மோட்டார் வாகன வழக்குகளை விசாரிக்க சிறப்பு சார்பு நீதிமன்றம்	 ஈரோடு	Erode	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC02	10	TNED18
ED1887	Mobile Court, Erode	நடமாடும் நீதிமன்றம், ஈரோடு	Judicial Magistrate	நீதித்துறை நடுவர்	 ஈரோடு	Erode	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC02	10	\N
ED1864	Sub Court, Sathyamangalam	சார்பு நீதிமன்றம், சத்தியமங்கலம்	Subordinate Judge	சார்பு நீதிபதி	சத்தியமங்கலம்	Sathyamangalam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC03	10	TNED05
ED1865	District Munsif, Sathyamangalam	மாவட்ட உரிமையியல் நீதிமன்றம், சத்தியமங்கலம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	சத்தியமங்கலம்	Sathyamangalam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC03	10	TNED06
ED1866	Judicial Magistrate, Sathyamangalam	நீதித்துறை நடுவர் நீதிமன்றம், சத்தியமங்கலம்	Judicial Magistrate	நீதித்துறை நடுவர்	சத்தியமங்கலம்	Sathyamangalam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC03	10	TNED07
ED1867	3 Additional District and Sessions Court, Gobichettipalayam	மூன்றாவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம், கோபிசெட்டிபாளையம்	3 Additional District and Sessions Judge	மூன்றாவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிபதி	கோபிசெட்டிபாளையம்	Gobichettipalayam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC04	10	TNED08
ED1868	Sub Court, Gobichettipalayam	சார்பு நீதிமன்றம், கோபிசெட்டிபாளையம்	Subordinate Judge	சார்பு நீதிபதி	கோபிசெட்டிபாளையம்	Gobichettipalayam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC04	10	TNED09
ED1869	District Munsif, Gobichettipalayam	உரிமையியல் நீதிமன்றம், கோபிசெட்டிபாளையம்	District Munsif	உரிமையியல் நீதிபதி	கோபிசெட்டிபாளையம்	Gobichettipalayam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC04	10	TNED0A
ED1870	Judicial Magistrate No.1, Gobichettipalayam	நீதித்துறை நடுவர் நீதிமன்றம் எண்.I, கோபிசெட்டிபாளையம்	Judicial Magistrate No.1	நீதித்துறை நடுவர் எண்.I	கோபிசெட்டிபாளையம்	Gobichettipalayam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC04	10	TNED0B
ED1871	Judicial Magistrate No.2, Gobichettipalayam	நீதித்துறை நடுவர் நீதிமன்றம் எண்.2, கோபிசெட்டிபாளையம்	Judicial Magistrate No.2	நீதித்துறை நடுவர் எண்.2	கோபிசெட்டிபாளையம்	Gobichettipalayam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC04	10	TNED0C
ED1872	4 Additional District and Sessions Court, Bhavani	நான்காவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம், பவானி	4 Additional District and Sessions Judge	நான்காவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிபதி	பவானி	Bhavani	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC05	10	TNED0D
ED1891	Judicial Magistrate No.2, Bhavani	நீதித்துறை நடுவர் நீதிமன்றம் எண்.2, பவானி	Judicial Magistrate No.2	நீதித்துறை நடுவர் எண்.2	பவானி	Bhavani	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC05	10	TNED1C
ED1877	Sub Court, Perundurai	சார்பு நீதிமன்றம், பெருந்துறை	Subordinate Judge	சார்பு நீதிபதி	பெருந்துறை	Perundurai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC06	10	TNED11
ED1893	District Munsif, Perundurai	மாவட்ட உரிமையியல் நீதிமன்றம், பெருந்துறை	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	பெருந்துறை	Perundurai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC06	10	TNED1F
CH1112	IV Assistant Court 	4வது உதவி நீதிமன்றம்	IV Assistant Judge	4வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
ED1878	Judicial Magistrate, Perundurai	நீதித்துறை நடுவர் நீதிமன்றம், பெருந்துறை	Judicial Magistrate	நீதித்துறை நடுவர்	பெருந்துறை	Perundurai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC06	10	TNED20
ED1879	District Munsif - Cum -Judicial Magistrate, Kodumudi	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதிமன்றம், கொடுமுடி	District Munsif - Cum -Judicial Magistrate	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதிமன்ற நீதிபதி	கொடுமுடி	Kodumudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC07	10	TNED13
ED1892	District Munsif, Anthiyur	மாவட்ட உரிமையியல் நீதிமன்றம், அந்தியூர்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	அந்தியூர்	Anthiyur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNEDC08	10	TNED1E
TNNS01	District Court, Udhagamandalam	மாவட்ட நீதிமன்றம், உதகமண்டலம்	District Judge	மாவட்ட நீதிபதி	உதகமண்டலம்	Udhagamandalam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC01	11	TNNS01
TNNS02	Subordinate Court, Udhagamandalam	சார்பு நீதிமன்றம், உதகமண்டலம்	Sub Judge	சார்பு நீதிபதி	உதகமண்டலம்	Udhagamandalam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC01	11	TNNS02
TNNS03	District Munsif Court, Udhagamandalam	உரிமையியல் நீதிமன்றம், உதகமண்டலம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	உதகமண்டலம்	Udhagamandalam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC01	11	TNNS03
TNNS04	Judicial Magistrate Court, Udhagamandalam	குற்றவியல் நீதிமன்றம், உதகமண்டலம்	Judicial Magistrate	குற்றவியல் நடுவர்	உதகமண்டலம்	Udhagamandalam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC01	11	TNNS04
TNNS05	Fast Track Mahila Neethimandram, Udhagamandalam	மகளீர் விரைவு நீதிமன்றம், உதகமண்டலம்	Sessions Judge	அமர்வு நீதிபதி	உதகமண்டலம்	Udhagamandalam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC01	11	TNNS09
TNNS06	Family Court, Udhagamandalam	குடும்பநல நீதிமன்றம், உதகமண்டலம்	The Judge	நீதிபதி	உதகமண்டலம்	Udhagamandalam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC01	11	TNNS0A
TNNS17	Additional Mahila Court, Udhagamandalam	கூடுதல் மகிளா நீதிமன்றம், உதகமண்டலம்	Judicial Magistrate	குற்றவியல் நடுவர்	உதகமண்டலம்	Udhagamandalam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC01	11	TNNS11
TNNS21	Chief Judicial Magistrate Court, Udhagamandalam	தலைமை குற்றவியல் நீதிமன்றம், உதகமண்டலம்	Chief Judicial magistrate	முதன்மை குற்றவியல் நீதிபதி	உதகமண்டலம்	Udhagamandalam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC01	11	TNNS14
TNNS18	Labour Court, Udhagamandalam	தொழிலாளர் நல நீதிமன்றம், உதகமண்டலம்	Presiding Officer	தலைமை அதிகாரி	உதகமண்டலம்	Udhagamandalam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC02	11	TNNS12
TNNS14	Special Court for Land Grabbing Cases, Udhagamandalam	நில அபகரிப்பு நீதிமன்றம், உதகமண்டலம்	Judicial Magistrate	குற்றவியல் நடுவர்	உதகமண்டலம்	Udhagamandalam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC02	11	TNNS10
TNNS15	Subordinate Court, Coonoor	சார்பு நீதிமன்றம், குன்னூர்	Sub Judge	சார்பு நீதிபதி	குன்னூர்	Coonoor	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC03	11	TNNS0E
TNNS07	District Munsif Court, Coonoor	உரிமையியல் நீதிமன்றம், குன்னூர்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	குன்னூர்	Coonoor	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC03	11	TNNS0B
TNNS09	Fast Track Court, Coonoor	விரைவு நீதிமன்றம், குன்னூர்	Judicial Magistrate	குற்றவியல் நடுவர்	குன்னூர்	Coonoor	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC03	11	TNNS0C
TNNS08	Judicial Magistrate Court, Coonoor	குற்றவியல் நீதிமன்றம், குன்னூர்	Judicial Magistrate	குற்றவியல் நடுவர்	குன்னூர்	Coonoor	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC04	11	TNNS05
TNNS10	District Munsif-cum-Judicial Magistrate Court, Kotagiri	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், கோத்தகிரி	District Munsif-cum-Judicial Magistrate	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர்	கோத்தகிரி	Kotagiri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC05	11	TNNS06
TNNS11	Principal District Munsif-cum-Judicial Magistrate Court  Complex,Gudalur	முதன்மை மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம்,கூடலூர்	Principal District Munsif-cum-Judicial Magistrate 	முதன்மை மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர்	கூடலூர்	Gudalur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC06	11	TNNS07
TNNS16	Subordinate Court, Gudalur	சார்பு நீதிமன்றம், கூடலூர்	Sub Judge	சார்பு நீதிபதி	கூடலூர்	Gudalur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC06	11	TNNS0F
TNNS12	Additional Munsif Court, Gudalur	கூடுதல் உரிமையியல் நீதிமன்றம், கூடலூர்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	கூடலூர்	Gudalur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC06	11	TNNS07
TNNS13	Judicial Magistrate Court  Complex,Pandalur	குற்றவியல் நடுவர் நீதிமன்ற வளாகம்,பந்தலூர்	Judicial Magistrate	குற்றவியல் நடுவர்	பந்தலூர்	Pandalur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNSC07	11	TNNS0D
CB1301	Principal District Court, Coimbatore	முதன்மை மாவட்ட நீதிமன்றம். கோயம்புத்தூர்.	Principal District Judge	முதன்மை மாவட்ட நீதிபதி,  கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB01
CB1302	I Additional District Court, Coimbatore	முதலாவது கூடுதல் மாவட்ட நீதிமன்றம், கோயம்புத்தூர்.	I Additional District Judge	முதலாவது கூடுதல் மாவட்ட நீதிபதி, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB01
CB1303	II Additional District Court (CBI), Coimbatore	இரண்டாவது கூடுதல் மாவட்ட நீதிமன்றம் (சிபிஐ வழக்குகள்), கோயம்புத்தூர்.	II Additional District Judge (CBI)	இரண்டாவது கூடுதல் மாவட்ட நீதிபதி (சிபிஐ வழக்குகள்), கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB02
CB1309	III - Additional District Court, Coimbatore	மூன்றாவது கூடுதல் மாவட்ட நீதிமன்றம், கோயம்புத்தூர்.	III - Additional District Judge	மூன்றாவது கூடுதல் மாவட்ட நீதிபதி, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB01
CB1310	IV - Additional District Court, Coimbatore	நான்காவது கூடுதல் மாவட்ட நீதிமன்றம், கோயம்புத்தூர்.	IV - Additional District Judge	நான்காவது கூடுதல் மாவட்ட நீதிபதி, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB01
CB1311	V - Additional District Court, Coimbatore	ஐந்தாவது கூடுதல் மாவட்ட நீதிமன்றம்.	V - Additional District Judge	ஐந்தாவது கூடுதல் மாவட்ட நீதிபதி, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB01
CB1305	Principal Labour Court, Coimbatore	முதன்மை தொழிலாளர் நீதிமன்றம், கோயம்புத்தூர்.	Presiding Officer, Principal Labour Court	கூடுதல் மாவட்ட நீதிபதி, முதன்மை தொழிலாளர் நீதிமன்றம், கோயம்புத்தூர்.	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB04
CB1350	Additional Labour Court, Coimbatore	கூடுதல் தொழிலாளர் நீதிமன்றம், கோயம்புத்தூர்.	Presiding Officer, Additional Labour Court	கூடுதல் மாவட்ட நீதிபதி, கூடுதல் தொழிலாளர் நீதிமன்றம், கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB04
CB1306	Principal Family Court, Coimbatore	முதன்மை குடும்ப நல நீதிமன்றம், கோயம்புத்தூர்	Principal Judge (Principal Family Court)	முதன்மை குடும்ப நல நீதிபதி, முதன்மை குடும்ப நல நீதிமன்றம், கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB05
CB1337	Additional Principal Family Court, Coimbatore	கூடுதல் முதன்மை குடும்ப நல நீதிமன்றம், கோயம்புத்தூர்	Additional Principal Family Judge	கூடுதல் முதன்மை குடும்ப நல நீதிபதி ,கூடுதல் முதன்மை குடும்ப நல நீதிமன்றம், கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB05
CB1304	Additional District and Special Court for trial of cases under the EC Act, Coimbatore	கூடுதல் மாவட்ட நீதிமன்றம் மற்றும் இன்றியமையா பண்டங்கள் சட்ட வழக்குகளுக்கான தனி நீதிமன்றம், கோயம்புத்தூர்.	Presiding Officer, Additional District and Special Court for trial of cases under the EC Act, Coimbatore	கூடுதல் மாவட்ட நீதிபதி, கூடுதல் மாவட்ட நீதிமன்றம் மற்றும் இன்றியமையா பண்டங்கள் சட்ட வழக்குகளுக்கான தனி நீதிமன்றம், கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB03
CB1308	Special Sessions Court for trial of cases under the TNPID Act, Coimbatore	சிறப்பு நீதிமன்றம், தமிழ்நாடு முதலீட்டாளர் நலன் பாதுகாப்பு சட்ட வழக்குகள், கோயம்புத்தூர்.	Special  Judge, Special Sessions Court for trial of cases under the TNPID Act, Coimbatore	சிறப்பு நீதிபதி, சிறப்பு நீதிமன்றம், தமிழ்நாடு முதலீட்டாளர் நலன் பாதுகாப்பு சட்ட வழக்குகள், கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB06
PB2710	JUDICIAL MAGISTRATE COURT NO. II,	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண்.2	JUDICIAL MAGISTRATE	நீதித்துறை நடுவர் 	பெரம்பலூர்	PERAMBALUR	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNPBC01	16	TNPB02
CB1332	Sessions Court for trial of Bomb Blast Cases, Coimbatore	குண்டு வெடிப்புகளுக்கான சிறப்பு நீதிமன்றம், கோயமுத்துார்.	Sessions Judge, Sessions Court for trial of Bomb Blast Cases, Coimbatore	சிறப்பு நீதிபதி, குண்டு வெடிப்புகளுக்கான சிறப்பு நீதிமன்றம், கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC02	12	TNCB0E
CB1346	IV Additional District Munsif, Coimbatore	நான்காவது கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், கோயம்புத்தூர்.	IV Additional District Munsif, Coimbatore	நான்காவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB09
CB1307	Mahila Court / Additional Special Court for Trial Of Cases Under POCSO ACT, Coimbatore	மகிளா நீதிமன்றம் / போக்சோ சட்டத்தின் கீழ் வழக்குகளின் பிரத்தியேக விசாரணைக்கான கூடுதல் சிறப்பு நீதிமன்றம், கோயம்புத்தூர்.	Sessions Judge, Mahila Court / Additional Special Court for Trial Of Cases Under POCSO ACT, Coimbatore	சிறப்பு நீதிபதி, மகிளா நீதிமன்றம் / போக்சோ சட்டத்தின் கீழ் வழக்குகளின் பிரத்தியேக விசாரணைக்கான கூடுதல் சிறப்பு நீதிமன்றம், கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB01
CB1356	SESSIONS Court, PRINCIPAL SPECIAL COURT FOR EXCLUSIVE TRIAL OF CASES UNDER POCSO ACT, COIMBATORE	சிறார் பாலியல் வன்கொடுமை தடுப்பு சட்டம்(போக்சோ) முதன்மை சிறப்பு நீதிமன்றம், கோயம்புத்தூர்.	SESSIONS JUDGE,PRINCIPAL SPECIAL COURT FOR EXCLUSIVE TRIAL OF CASES UNDER POCSO ACT, Coimbatore	சிறப்பு நீதிபதி, சிறார் பாலியல் வன்கொடுமை தடுப்பு சட்டம்(போக்சோ) முதன்மை சிறப்பு நீதிமன்றம்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB1D
CB1312	Principal Subordinate Court, Coimbatore	முதன்மை சார்பு நீதிமன்றம், கோயம்புத்தூர்	Principal Subordinate Judge, Coimbatore	முதன்மை சார்பு நீதிபதி, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB08
CB1313	I Additional Subordinate Court, Coimbatore	முதலாவது கூடுதல் சார்பு நீதிமன்றம்	I Additional Subordinate Judge, Coimbatore	முதலாவது கூடுதல் சார்பு நீதிபதி, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB08
CB1314	II Additional Subordinate Court, Coimbatore	இரண்டாவது கூடுதல் சார்பு நீதிமன்றம்	II Additional Subordinate Judge, Coimbatore	இரண்டாவது கூடுதல் சார்பு நீதிபதி, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB08
CB1315	III Additional Subordinate Court, Coimbatore	மூன்றாவது கூடுதல் சார்பு நீதிமன்றம்	III Additional Subordinate Judge, Coimbatore	மூன்றாவது கூடுதல் சார்பு நீதிபதி, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB08
CB1355	IV Additional Subordinate Court, Coimbatore	நான்காவது கூடுதல் சார்பு நீதிமன்றம்	IV Additional Subordinate Judge, Coimbatore	நான்காவது கூடுதல் சார்பு நீதிபதி, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB08
CB1331	Special Court for cases under the Prevention of Corruption Act, Coimbatore	ஊழல் தடுப்பு சட்ட வழக்குகளுக்கான சிறப்பு நீதிமன்றம், கோயம்புத்தூர்	Special Judge, Special Court for cases under the Prevention of Corruption Act, Coimbatore	சிறப்பு நீதிபதி, ஊழல் தடுப்பு சட்ட வழக்குகளுக்கான சிறப்பு நீதிமன்றம், கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB0D
CB1333	Special Sub-Court for MCOP Cases, Coimbatore	சிறப்பு சார்பு நீதிமன்றம், மோட்டார் வாகன விபத்துகளுக்கான வழக்குகள், கோயம்புத்தூர்.	Sub Judge, Special Sub-Court for MCOP Cases, Coimbatore	சிறப்பு நீதிபதி, சிறப்பு சார்பு நீதிமன்றம், மோட்டார் வாகன விபத்துகளுக்கான வழக்குகள், கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB0F
CB1316	Principal District Munsif, Coimbatore	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், கோயம்புத்தூர்.	Principal District Munsif, Coimbatore	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB09
CB1317	I Additional District Munsif, Coimbatore	முதலாவது கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், கோயம்புத்தூர்.	I Additional District Munsif, Coimbatore	முதலாவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB09
CB1318	II Additional District Munsif, Coimbatore	இரண்டாவது கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், கோயம்புத்தூர்.	II Additional District Munsif, Coimbatore	இரண்டாவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB09
TH3453	Subordinate Court	சார்பு நீதிமன்றம்	Subordinate Judge	சார்பு நீதிபதி	தேனி	Theni	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC01	25	TNTH03
CB1319	III Additional District Munsif, Coimbatore	மூன்றாவது கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், கோயம்புத்தூர்.	III Additional District Munsif, Coimbatore	மூன்றாவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB09
CB1347	V Additional District Munsif, Coimbatore	ஐந்தாவது கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், கோயம்புத்தூர்.	V Additional District Munsif, Coimbatore	ஐந்தாவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி, கோயம்புத்தூர்.	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB09
CB1320	Chief Judicial Magistrate Court, Coimbatore	தலைமை குற்றவியல் நடுவர் நீதிமன்றம், கோயம்புத்தூர்.	Chief Judicial Magistrate, Coimbatore	தலைமை குற்றவியல் நடுவர், கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB0A
CB1321	Judicial Magistrate Court - I, Coimbatore	குற்றவியல் நடுவர் நீதிமன்றம் எண். I, கோயம்புத்தூர்.	Judicial Magistrate - I, Coimbatore	குற்றவியல் நடுவர் எண். I, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB0A
CB1322	Judicial Magistrate Court - II, Coimbatore	குற்றவியல் நடுவர் நீதிமன்றம் எண். II, கோயம்புத்தூர்.	Judicial Magistrate - II, Coimbatore	குற்றவியல் நடுவர் எண். II, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB0A
CB1323	Judicial Magistrate Court - III, Coimbatore	குற்றவியல் நடுவர் நீதிமன்றம் எண். III, கோயம்புத்தூர்.	Judicial Magistrate - III, Coimbatore	குற்றவியல் நடுவர் எண். III, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB0A
CB1324	Judicial Magistrate Court - IV, Coimbatore	குற்றவியல் நடுவர் நீதிமன்றம் எண். IV, கோயம்புத்தூர்.	Judicial Magistrate-IV, Coimbatore	குற்றவியல் நடுவர் எண். IV, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB0A
CB1325	Judicial Magistrate Court - V, Coimbatore	குற்றவியல் நடுவர் நீதிமன்றம் எண். V, கோயம்புத்தூர்.	Judicial Magistrate - V, Coimbatore	குற்றவியல் நடுவர் எண். V, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB0A
CB1326	Judicial Magistrate Court - VI, Coimbatore	குற்றவியல் நடுவர் நீதிமன்றம் எண். VI, கோயம்புத்தூர்.	Judicial Magistrate - VI, Coimbatore	குற்றவியல் நடுவர் எண். VI, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB0A
CB1327	Judicial Magistrate Court - VII, Coimbatore	குற்றவியல் நடுவர் நீதிமன்றம் எண். VII, கோயம்புத்தூர்.	Judicial Magistrate - VII, Coimbatore	குற்றவியல் நடுவர் எண். VII, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB0A
CB1328	Judicial Magistrate Court - VIII, Coimbatore	குற்றவியல் நடுவர் நீதிமன்றம்  எண். VIII, கோயம்புத்தூர்.	Judicial Magistrate - VIII, Coimbatore	குற்றவியல் நடுவர்  எண். VIII, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB0A
CB1329	Judicial Magistrate, Fast Track Court at Magisterial Level - I, Coimbatore	விரைவு நீதிமன்றம் நடுவர் நிலை எண். I, கோயம்புத்தூர்.	Judicial Magistrate, Fast Track Court at Magisterial Level - I, Coimbatore	விரைவு நீதிமன்றம் நடுவர் நிலை எண். I, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB0B
CB1330	Judicial Magistrate, Fast Track Court at Magisterial Level - II, Coimbatore	விரைவு நீதிமன்றம் நடுவர் நிலை எண். II, கோயம்புத்தூர்.	Judicial Magistrate, Fast Track Court at Magisterial Level - II, Coimbatore	விரைவு நீதிமன்றம் நடுவர் நிலை எண். II, கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB0C
CB1334	Judicial Magistrate, Additional Mahila Court, Coimbatore	குற்றவியல் நடுவர்,கூடுதல் மகிளா நீதிமன்றம், கோயம்புத்தூர்.	Judicial Magistrate, Additional Mahila Court, Coimbatore	குற்றவியல் நடுவர்,கூடுதல் மகிளா நீதிமன்றம், கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB0A
TP3679	District Munsif Court, Musiri	மாவட்ட உரிமையியல் நீதிமன்றம், முசிறி	Principal District Munsif, Musiri.	முதன்மை மாவட்ட உரிமையியல் நீதிபதி,\nமுதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், முசிறி\n	முசிறி	Musiri	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC04	15	TNTP0D
TP3665	Special Court for Prevention of Corruption Act, Tiruchirappalli	ஊழல் தடுப்பு மற்றும் கண்காணிப்பு நீதிமன்றம், திருச்சிராப்பள்ளி	Special Judge, Special Court for Prevention of Corruption Act,  Tiruchirappalli	சிறப்பு நீதிபதி, ஊழல் தடுப்பு மற்றும் கண்காணிப்பு நீதிமன்றம், திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP08
TP3680	Judicial Magistrate Court, Musiri	குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், முசிறி	Judicial Magistrate, Musiri.	குற்றவியல் நீதித்துறை  நடுவா், குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், முசிறி	முசிறி	Musiri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC04	15	TNTP0E
CB1353	SPL COURT TO TRY CASES FILED UNDER PROTECTION OF WOMEN FROM DOMESTIC VIOLENCE ACT, COIMBATORE	குடும்ப வன்முறைச் சட்டத்திலிருந்து பெண்களின் பாதுகாப்பின் கீழ் தாக்கல் செய்யப்பட்ட வழக்குகளை விசாரிக்க சிறப்பு நீதிமன்றம், கோயம்புத்தூர்	Judicial Magistrate, SPL COURT TO TRY CASES FILED UNDER PROTECTION OF WOMEN FROM DOMESTIC VIOLENCE ACT, Coimbatore	குற்றவியல் நடுவர்,குடும்ப வன்முறைச் சட்டத்திலிருந்து பெண்களின் பாதுகாப்பின் கீழ் தாக்கல் செய்யப்பட்ட வழக்குகளை விசாரிக்க சிறப்பு நீதிமன்றம்	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB0A
CB1336	Subordinate Court, Pollachi	சார்பு நீதிமன்றம், பொள்ளாச்சி	Subordinate Judge, Pollachi	சார்பு நீதிபதி, பொள்ளாச்சி	பொள்ளாச்சி	Pollachi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC05	12	TNCB11
CB1338	Principal District Munsif Court, Pollachi	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், பொள்ளாச்சி	Principal District Munsif Court, Pollachi	முதன்மை மாவட்ட உரிமையியல் நீதிபதி, பொள்ளாச்சி	பொள்ளாச்சி	Pollachi	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC06	12	TNCB13
CB1359	Additional District Munsif Court, Pollachi	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், பொள்ளாச்சி	Additional District Munsif, Pollachi	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி, பொள்ளாச்சி	பொள்ளாச்சி	Pollachi	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC06	12	TNCB13
CB1339	Judicial Magistrate Court  No. 1, Pollachi	 குற்றவியல் நடுவர் நீதிமன்றம் எண் 1, பொள்ளாச்சி.	Judicial Magistrate No. 1, Pollachi	 குற்றவியல் நடுவர் எண் 1, பொள்ளாச்சி.	பொள்ளாச்சி	Pollachi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC07	12	TNCB12
CB1340	Judicial Magistrate Court  No. 2, Pollachi	 குற்றவியல் நடுவர் நீதிமன்றம் எண் 2, பொள்ளாச்சி.	Judicial Magistrate No. 2, Pollachi	 குற்றவியல் நடுவர் எண் 2, பொள்ளாச்சி.	பொள்ளாச்சி	Pollachi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC07	12	TNCB12
CB1342	District Munsif cum Judicial Magistrate Court, Valparai	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், வால்பாறை	District Munsif cum Judicial Magistrate, Valparai	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர், வால்பாறை	வால்பாறை	Valparai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC09	12	TNCB15
CB1348	Judicial Magistrate Court, Sulur	குற்றவியல் நடுவர் நீதிமன்றம், சூலுார்	Judicial Magistrate, Sulur	குற்றவியல் நடுவர், சூலுார்	சூலுார்	Sulur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC08	12	TNCB1A
CB1349	District Munsif Court, Sulur	மாவட்ட உரிமையியல் நீதிமன்றம், சூலுார்	District Munsif, Sulur	மாவட்ட உரிமையியல் நீதிபதி, சூலுார்	சூலுார்	Sulur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC08	12	TNCB1B
CB1351	Subordinate Court, Mettupalayam	சார்பு நீதிமன்றம், மேட்டுப்பாளையம்	Subordinate Judge, Mettupalayam	சார்பு நீதிபதி, மேட்டுப்பாளையம்	மேட்டுப்பாளையம்	Mettupalayam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC04	12	TNCB19
CB1357	District Munsif Court, Mettupalayam	மாவட்ட உரிமையியல் நீதிமன்றம், மேட்டுப்பாளையம்.	DIstrict Munsif, Mettupalayam	மாவட்ட உரிமையியல் நீதிபதி, மேட்டுப்பாளையம்.	மேட்டுப்பாளையம்	Mettupalayam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC04	12	TNCB1E
CB1358	Judicial Magistrate, Mettupalayam	குற்றவியல் நடுவர் நீதிமன்றம், மேட்டுப்பாளையம்	Judicial Magistrate, Mettupalayam	குற்றவியல் நடுவர், மேட்டுப்பாளையம்	மேட்டுப்பாளையம்	Mettupalayam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC04	12	TNCB1F
CB1354	District Munsif cum Judicial Magistrate Court, Madukkarai	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், மதுக்கரை	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE,MADUKKARAI	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர், மதுக்கரை	மதுக்கரை	Madukkarai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC10	12	TNCB1C
CB1363	Commercial Court in the Cadre of District Judge, Coimbatore	மாவட்ட நீதிபதி பதவியில் வணிக நீதிமன்றம், கோயம்புத்தூர்	The Judge, COMMERCIAL COURT IN THE CADRE OF DISTRICT JUDGE	மாவட்ட நீதிபதி , மாவட்ட நீதிபதி பதவியில் வணிக நீதிமன்றம், கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC03	12	TNCB22
CB1364	Commercial Court in the Cadre of Senior Civil Judge, Coimbatore	சார்பு நீதிபதி பதவியில் வணிக நீதிமன்றம், கோயம்புத்தூர்	The Judge, COMMERCIAL COURT IN THE CADRE OF SENIOR CIVIL JUDGE	சார்பு நீதிபதி ,சார்பு நீதிபதி பதவியில் வணிக நீதிமன்றம், கோயம்புத்தூர்	கோயம்புத்தூர்	Coimbatore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC03	12	TNCB23
PB2709	ADDITIONAL DISTRICT MUNSIF COURT	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம்	ADDITIONAL DISTRICT MUNSIF	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி 	பெரம்பலூர்	PERAMBALUR	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNPBC01	16	TNPB04
CB1365	Special Court for trial of cases under SC and ST (POA) Act, Coimbatore	பட்டியல் சாதியினர் மற்றும் பட்டியல் பழங்குடியினர் மீதான வன்கொடுமைகள் தடுப்புச் சட்டம், 1989, கோயம்புத்தூர்.	SPECIAL JUDGE FOR TRIAL OF CASES UNDER SC AND ST (POA)ACT, COIMBATORE	சிறப்பு நீதிபதி, சிறப்பு நீதிமன்றம், பட்டியல் சாதியினர் மற்றும் பட்டியல் பழங்குடியினர் மீதான வன்கொடுமைகள் தடுப்புச் சட்டம், 1989	கோயம்புத்தூர்	Coimbatore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC01	12	TNCB25
CB1362	District Munsif cum Judicial Magistrate Court, Annur	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், அன்னூர்	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர், அன்னூர்	அன்னூர்	Annur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCBC11	12	TNCB24
TP3651	Principal District & Sessions Court, Tiruchirappalli  	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிமன்றம், திருச்சிராப்பள்ளி  	Principal District & Sessions Judge, Tiruchirappalli  	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிபதி, திருச்சிராப்பள்ளி  	திருச்சிராப்பள்ளி  	Tiruchirappalli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP01
TP3652	I Additional District Court (PCR), Tiruchirappalli  	கூடுதல் மாவட்ட நீதிமன்றம் (PCR) எண்-1, திருச்சிராப்பள்ளி	I Additional District Judge (PCR), Tiruchirappalli	கூடுதல் மாவட்ட நீதிபதி (PCR) எண்-1, திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP01
TP3656	II Additional District & Session Court,Tiruchirappalli  	கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம் எண்-2, திருச்சிராப்பள்ளி	II Additional District  Judge, Tiruchirappalli	II கூடுதல் மாவட்ட நீதிபதி, கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம் எண்-2, திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP01
TP3657	III Additional District & Session Court,Tiruchirappalli  	கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம் எண்-3, திருச்சிராப்பள்ளி	 III Additional District  Judge, Tiruchirappalli 	III கூடுதல் மாவட்ட நீதிபதி, கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம் எண்-3, திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP01
TP3653	Labour Court, Tiruchirappalli  	தொழிலாளர் நீதிமன்றம், திருச்சிராப்பள்ளி	Presiding Officer, Labour  Court, Tiruchirappalli	தலைமை அதிகாரி, தொழிலாளர் நீதிமன்றம், திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP02
TP3654	Mahila Court,Tiruchirappalli  	மகிளா நீதிமன்றம், திருச்சிராப்பள்ளி  	Sessions Judge, Mahaleer Neethimandram., Tiruchirappalli	அமர்வு நீதிபதி, மகிளா நீதிமன்றம், திருச்சிராப்பள்ளி  	திருச்சிராப்பள்ளி  	Tiruchirappalli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP1B
TP3655	Special District Court to deal with MCOP Cases No.I,  Tiruchirappalli  	சிறப்பு மாவட்ட நீதிமன்றம்( மோட்டார் வாகன விபத்து வழக்குகள்) எண்-1 , திருச்சிராப்பள்ளி\n	Special District Judge No.I, Special District Court to deal with MCOP Cases No.I, Tiruchirappalli	சிறப்பு மாவட்ட நீதிபதி, சிறப்பு மாவட்ட நீதிமன்றம் (மோட்டார் வாகன விபத்து வழக்குகள்) எண்-1 , திருச்சிராப்பள்ளி\n	திருச்சிராப்பள்ளி  	Tiruchirappalli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP0C
TP3700	Special District Court to deal with MCOP Cases No.II,  Tiruchirappalli  	சிறப்பு மாவட்ட நீதிமன்றம்( மோட்டார் வாகன விபத்து வழக்குகள்) எண்-2 , திருச்சிராப்பள்ளி\n	Special District Judge No.II,  Special District Court to deal with MCOP Cases No.II, Tiruchirappalli	சிறப்பு மாவட்ட நீதிபதி, சிறப்பு மாவட்ட நீதிமன்றம் (மோட்டார் வாகன விபத்து வழக்குகள்) எண்-2 , திருச்சிராப்பள்ளி\n	திருச்சிராப்பள்ளி  	Tiruchirappalli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP0C
TP3658	Family Court, Tiruchirappalli  	குடும்பநல நீதிமன்றம், திருச்சிராப்பள்ளி  	Judge, Family Court, Tiruchirappalli	நீதிபதி, குடும்பநல நீதிமன்றம், திருச்சிராப்பள்ளி  	திருச்சிராப்பள்ளி  	Tiruchirappalli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP14
TP3659	Chief Judicial Magistrate Court. Tiruchirappalli  	தலைமை குற்றவியல் நீதித்துறை நடுவா் நீதிமன்றம், திருச்சிராப்பள்ளி	Chief Judicial Magistrate, Tiruchirappalli 	தலைமை குற்றவியல் நீதித்துறை நடுவா், தலைமை குற்றவியல் நீதித்துறை நடுவா் நீதிமன்றம், திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP03
TH3464	Subordinate Court, Periyakulam	சார்பு நீதிமன்றம், பெரியகுளம்	Subordinate Judge	சார்பு நீதிபதி	பெரியகுளம்	Periyakulam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC02	25	TNTH0A
TP3660	Principal Subordinate Court, Tiruchirappalli  	முதன்மை  சார்பு நீதிமன்றம், திருச்சிராப்பள்ளி	Principal Sub Judge, Tiruchirappalli	முதன்மை சார்பு நீதிபதி, முதன்மை  சார்பு நீதிமன்றம், திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP04
TP3661	I Additional Subordinate  Court, Tiruchirappalli  	கூடுதல் சார்பு நீதிமன்றம் எண்-1, திருச்சிராப்பள்ளி	 I Additional Sub Judge, Tiruchirappalli	I-கூடுதல் சார்பு நீதிபதி, கூடுதல் சார்பு நீதிமன்றம் எண்-1, திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP04
TP3662	II Additional Subordinate  Court, Tiruchirappalli  	கூடுதல் சார்பு நீதிமன்றம் எண்-2, திருச்சிராப்பள்ளி	II Additional Sub Judge, Tiruchirappalli .	கூடுதல் சார்பு நீதிமன்றம் எண்-2, திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP04
TP3663	III Additional Subordinate  Court, Tiruchirappalli  	கூடுதல் சார்பு நீதிமன்றம் எண்-3, திருச்சிராப்பள்ளி	 III Additional Sub Judge, Tiruchirappalli .	III- கூடுதல் சார்பு நீதிபதி, கூடுதல் சார்பு நீதிமன்றம் எண்-3, திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP04
TP3694	IV Additional Subordinate  Court, Tiruchirappalli  	கூடுதல் சார்பு நீதிமன்றம் எண்-4, திருச்சிராப்பள்ளி	 IV Additional Sub Judge, Tiruchirappalli	IV- கூடுதல் சார்பு நீதிபதி, கூடுதல் சார்பு நீதிமன்றம் எண்-4, திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP04
TP3664	Special Sub Court to deal with MCOP cases,Tiruchirappalli  	சிறப்பு சார்பு நீதிமன்றம்( மோட்டார் வாகன விபத்து வழக்குகள்) , திருச்சிராப்பள்ளி\n	Special Sub Judge, Special Sub Court to deal with MCOP Cases, Tiruchirappalli	சார்பு நீதிபதி, சிறப்பு சார்பு நீதிமன்றம் (மோட்டார் வாகன விபத்து வழக்குகள்) , திருச்சிராப்பள்ளி\n	திருச்சிராப்பள்ளி  	Tiruchirappalli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP07
TP3666	Principal District Munsif Court, Tiruchirappalli  	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், திருச்சிராப்பள்ளி	Principal District Munsif, Tiruchirappalli 	முதன்மை மாவட்ட உரிமையியல் நீதிபதி, முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP05
TP3667	I Additional District Munsif Court, Tiruchirappalli  	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம் எண்-1 , திருச்சிராப்பள்ளி	I Additional District Munsif, Tiruchirappalli	I-கூடுதல் மாவட்ட உரிமையியல்  நீதிபதி, கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம் எண்-1 , திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP05
TP3668	II Additional District Munsif Court, Tiruchirappalli  	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம் எண்-2 , திருச்சிராப்பள்ளி	II Additional District Munsif, Tiruchirappalli  	II-கூடுதல் மாவட்ட உரிமையியல்  நீதிபதி, கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம் எண்-2 , திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP05
TP3669	III Additional District Munsif Court, Tiruchirappalli  	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம் எண்-3 , திருச்சிராப்பள்ளி	III Additional District Munsif, Tiruchirappalli 	III-கூடுதல் மாவட்ட உரிமையியல்  நீதிபதி, கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம் எண்-3 , திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP05
TP3670	Judicial Magistrate Court No.I, Tiruchirappalli  	குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம் எண்-1, திருச்சிராப்பள்ளி	Judicial Magistrate No. I, Tiruchirappalli  	குற்றவியல் நீதித்துறை  நடுவா்-1, குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம் எண்-1, திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP03
TP3671	Judicial Magistrate Court No.II, Tiruchirappalli  	குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம் எண்-2, திருச்சிராப்பள்ளி	Judicial Magistrate No.II, Tiruchirappalli	குற்றவியல் நீதித்துறை  நடுவா்-2, குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம் எண்-2, திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP03
PB2712	FAMILY COURT	குடும்ப நல நீதிமன்றம்	JUDGE, FAMILY COURT	நீதிபதி, குடும்ப நல நீதிமன்றம்	பெரம்பலூர்	PERAMBALUR	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNPBC01	16	TNPB07
TP3672	Judicial Magistrate Court No.III, Tiruchirappalli  	குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம் எண்-3, திருச்சிராப்பள்ளி	Judicial Magistrate No.III, Tiruchirappalli	குற்றவியல் நீதித்துறை  நடுவா்-3, குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம் எண்-3, திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP03
TP3673	Judicial Magistrate Court No.IV, Tiruchirappalli  	குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம் எண்-4, திருச்சிராப்பள்ளி	Judicial Magistrate No.IV,  Tiruchirappalli 	குற்றவியல் நீதித்துறை  நடுவா்-4, குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம் எண்-4, திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP03
TP3674	Judicial Magistrate Court No.V, Tiruchirappalli  	குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம் எண்- 5, திருச்சிராப்பள்ளி	 Judicial Magistrate No.V, Tiruchirappalli 	குற்றவியல் நீதித்துறை  நடுவா்-5, குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம் எண்- 5, திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP03
TP3675	Judicial Magistrate Court No.VI, Tiruchirappalli  	குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம் எண்-6, திருச்சிராப்பள்ளி	 Judicial Magistrate No.VI, Tiruchirappalli 	குற்றவியல் நீதித்துறை  நடுவா்-6, குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம் எண்-6, திருச்சிராப்பள்ளி	திருச்சிராப்பள்ளி  	Tiruchirappalli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP03
TP3677	Additional Mahilla Court, Tiruchirappalli  	கூடுதல் மகிளா நீதிமன்றம், திருச்சிராப்பள்ளி  	Judicial Magistrate,  Additional Mahila Court, Tiruchirappalli	குற்றவியல் நீதித்துறை  நடுவா், கூடுதல் மகிளா நீதிமன்றம், திருச்சிராப்பள்ளி  	திருச்சிராப்பள்ளி  	Tiruchirappalli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	TNTP03
TP3678	Mobile Court, Tiruchirappalli	நடமாடும் நீதிமன்றம், திருச்சிராப்பள்ளி  	Judicial Magistrate, Mobile Court, Tiruchirappalli	குற்றவியல் நீதித்துறை  நடுவா், நடமாடும் நீதிமன்றம், திருச்சிராப்பள்ளி  	திருச்சிராப்பள்ளி  	Tiruchirappalli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC01	15	\N
TP3690	Sub Court, Lalgudi	சார்பு  நீதிமன்றம், லால்குடி	Sub Judge, Lalgudi 	சார்பு நீதிபதி, சார்பு நீதிமன்றம், லால்குடி	 லால்குடி	Lalgudi	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC02	15	TNTP18
TP3683	Principal District Munsif Court, Lalgudi	மாவட்ட உரிமையியல் நீதிமன்றம், லால்குடி	Principal District Munsif, Lalgudi	முதன்மை மாவட்ட உரிமையியல் நீதிபதி,\nமுதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், லால்குடி\n	 லால்குடி	Lalgudi	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC02	15	TNTP17
TP3684	Additional District Munsif Court, Lalgudi	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், லால்குடி	Additional District Munsif, Lalgudi	கூடுதல் மாவட்ட உரிமையியல்  நீதிபதி, \nகூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், லால்குடி\n	 லால்குடி	Lalgudi	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC02	15	TNTP17
TP3689	Judicial Magistrate Court, Lalgudi	குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், லால்குடி	Judicial Magistrate , Lalgudi	குற்றவியல் நீதித்துறை  நடுவா், குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், லால்குடி	 லால்குடி	Lalgudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC02	15	TNTP16
TP3687	Sub Court, Thuraiyur	சார்பு  நீதிமன்றம், துறையூர்	Sub Judge, Thuraiyur	சார்பு நீதிபதி, சார்பு நீதிமன்றம், துறையூர்	துறையூர்	Thuraiyur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC03	15	TNTP15
TP3685	District Munsif Court, Thuraiyur	மாவட்ட உரிமையியல் நீதிமன்றம், துறையூர்	District Munsif, Thuraiyur.	மாவட்ட உரிமையியல் நீதிபதி,\nமாவட்ட உரிமையியல் நீதிமன்றம், துறையூர்	துறையூர்	Thuraiyur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC03	15	TNTP12
TP3686	Judicial Magistrate Court, Thuraiyur	குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், துறையூர்	Judicial Magistrate, Thuraiyur	குற்றவியல் நீதித்துறை  நடுவா், குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், துறையூர்	துறையூர்	Thuraiyur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC03	15	TNTP13
TP3696	Additional District Munsif Court, Musiri	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், முசிறி	Additional District Munsif, Musiri	கூடுதல் மாவட்ட உரிமையியல்  நீதிபதி, \nகூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், முசிறி\n	முசிறி	Musiri	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC04	15	TNTP0D
TP3699	Sub Court, Musiri	சார்பு  நீதிமன்றம், முசிறி	Sub Judge, Musiri	சார்பு நீதிபதி, சார்பு நீதிமன்றம், முசிறி	முசிறி	Musiri	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC08	15	TNTP1E
TP3693	Sub Court, Manapparai	சார்பு  நீதிமன்றம், மணப்பாறை	 Sub  Judge, Manapparai	சார்பு நீதிபதி,  சார்பு நீதிமன்றம், மணப்பாறை	 மணப்பாறை	Manapparai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC05	15	TNTP1A
TP3681	District Munsif Court, Manapparai	மாவட்ட உரிமையியல் நீதிமன்றம், மணப்பாறை.	Principal District Munsif, Manapparai.	முதன்மை மாவட்ட உரிமையியல் நீதிபதி,\nமுதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், மணப்பாறை\n	 மணப்பாறை	Manapparai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC05	15	TNTP0F
TP3688	Additional District Munsif Court, Manapparai	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், மணப்பாறை	Additional District Munsif, Manapparai.	கூடுதல் மாவட்ட உரிமையியல்  நீதிபதி, \nகூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், மணப்பாறை\n	 மணப்பாறை	Manapparai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC05	15	TNTP0F
TP3682	Judicial Magistrate Court, Manapparai	குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், மணப்பாறை	Judicial Magistrate, Manapparai. 	குற்றவியல் நீதித்துறை  நடுவா், குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், மணப்பாறை	 மணப்பாறை	Manapparai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC05	15	TNTP10
TP3692	District Munsif cum Judicial Magistrate Court, Srirangam	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், திருவரங்கம்	District Munsif-cum-Judicial Magistrate, Srirangam	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை  நடுவா், மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், திருவரங்கம்	திருவரங்கம்	Srirangam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC06	15	TNTP19
TP3695	District Munsif cum Judicial Magistrate Court, Thottiyam	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், தொட்டியம்	District Munsif-cum-Judicial Magistrate, Thottiam	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை  நடுவா், மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், தொட்டியம்	தொட்டியம்	Thottiyam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTPC07	15	TNTP1C
PB2701	PRINCIPAL DISTRICT COURT	முதன்மை மாவட்ட நீதிமன்றம்	PRINCIPAL DISTRICT JUDGE	முதன்மை மாவட்ட நீதிபதி	பெரம்பலூர்	PERAMBALUR	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNPBC01	16	TNPB01
PB2702	CHIEF JUDICIAL MAGISTRATE COURT	தலைமைக் குற்றவியல் நீதிமன்றம்	CHIEF JUDICIAL MAGISTRATE	தலைமை குற்றவியல் நீதிபதி	பெரம்பலூர்	PERAMBALUR	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNPBC01	16	TNPB02
PB2703	MAHILA COURT	மகிளா நீதிமன்றம்	SESSIONS JUDGE	அமர்வு நீதிபதி, மகிளா நீதிமன்றம்.	பெரம்பலூர்	PERAMBALUR	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNPBC01	16	TNPB01
PB2704	SUBORDINATE COURT	சார்பு நீதிமன்றம்	SUBORDINATE JUDGE	சார்பு நீதிபதி	பெரம்பலூர்	PERAMBALUR	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNPBC01	16	TNPB03
PB2705	PRINCIPAL DISTRICT MUNSIF COURT	முதன்மை மாவட்ட உரிமையில் நீதிமன்றம்	PRINCIPAL DISTRICT MUNSIF	முதன்மை மாவட்ட உரிமையில் நீதிபதி	பெரம்பலூர்	PERAMBALUR	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNPBC01	16	TNPB04
PB2706	JUDICIAL MAGISTRATE COURT NO. I	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண்.1	JUDICIAL MAGISTRATE	நீதித்துறை நடுவர் 	பெரம்பலூர்	PERAMBALUR	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNPBC01	16	TNPB02
PB2707	ADDITIONAL MAHILA COURT (JM)	கூடுதல் மகளிர் நீதிமன்றம்	JUDICIAL MAGISTRATE	நீதித்துறை நடுவர் (கூடுதல் மளிர் நீதிமன்றம்-நடுவர் நிலை) 	பெரம்பலூர்	PERAMBALUR	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNPBC01	16	TNPB02
PB2708	SPECIAL COURT FOR LAND GRABBING CASES (JM)	நில அபகரிப்பு வழக்குகள் சிறப்பு நீதிமன்றம்	SPECIAL JUDICIAL MAGISTRATE	சிறப்பு நீதித்துறை நடுவர் 	பெரம்பலூர்	PERAMBALUR	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNPBC01	16	TNPB05
TH3454	\nDistrict Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	தேனி	Theni	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC01	25	TNTH04
PB2711	DISTRICT MUNSIF-CUM-JUDICIAL MAGISTRATE COURT, 	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதிமன்றம்	DISTRICT MUNSIF-CUM-JUDICIAL MAGISTRATE	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர்	வேப்பந்தட்டை	VEPPANTHATTAI	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNPBC02	16	TNPB06
PB2713	SPECIAL COURT FOR TRIAL OF CASES UNDER SC/ST (POA ACT 1989)	சிறப்பு குற்றவியல் எஸ்.சி/எஸ்.டி நீதிமன்றம் 	SESSIONS JUDGE, SPECIAL COURT FOR SC/ST ACT 	அமர்வு நீதிபதி, சிறப்பு குற்றவியல் எஸ்.சி/எஸ்.டி நீதிமன்றம்.	பெரம்பலூர்	PERAMBALUR	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNPBC01	16	TNPB08
PB2714	DISTRICT MUNSIF-CUM-JUDICIAL MAGISTRATE COURT	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதிமன்றம்	DISTRICT MUNSIF-CUM-JUDICIAL MAGISTRATE	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர்	குன்னம்	KUNNAM	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNPBC03	16	TNPB09
CD1501	PRINCIPAL DISTRICT  AND SESSIONS  COURT,CUDDALORE	முதன்மை  மாவட்ட மற்றும் அமர்வு நீதிமன்றம், கடலூர் 	Principal District and Sessions Judge, Cuddalore	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிபதி, கடலூர் 	கடலூர்	Cuddalore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC01	18	TNCD01
CD1502	IST ADDITIONAL DISTRICT AND SESSIONS COURT,CUDDALORE	கூடுதல்  மாவட்ட அமர்வு நீதிமன்றம், கடலூர்	Ist Additional District And Sessions and Sessions Judge, Cuddalore	கூடுதல் மாவட்ட அமர்வு நீதிபதி, கடலூர்	கடலூர்	Cuddalore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD01
CD1503	LABOUR COURT,CUDDALORE	தொழிலாளர் நீதிமன்றம், கடலூர்	Presiding Officer,Cuddalore	தலைமை தாங்கும் நீதிபதி, கடலூர்	கடலூர்	Cuddalore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD02
CD1504	PRINCIPAL SUB COURT,CUDDALORE	முதன்மை சார்பு  நீதிமன்றம், கடலூர் 	Principal Sub Judge, Cuddalore	முதன்மை சார்பு நீதிபதி, கடலூர் 	கடலூர்	Cuddalore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD03
CD1505	IST ADDITIONAL SUB COURT,CUDDALORE	முதலாவது கூடுதல் சார்பு  நீதிமன்றம், கடலூர் 	Ist Additional Sub Judge, Cuddalore	முதலாவது கூடுதல் சார்பு நீதிபதி, கடலூர். 	கடலூர்	Cuddalore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD03
CD1506	IIND ADDITIONAL SUB COURT,CUDDALORE	இரண்டாவது  கூடுதல் சார்பு  நீதிமன்றம், கடலூர் 	IInd Additional Sub  Judge, Cuddalore	இரண்டாவது கூடுதல் சார்பு நீதிபதி, கடலூர்	கடலூர்	Cuddalore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD03
CD1507	PRINCIPAL DISTRICT MUNSIF COURT,CUDDALORE	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், கடலூர்	Principal District Munsif  Cuddalore	முதன்மை மாவட்ட உரிமையியல் நீதிபதி, கடலூர் 	கடலூர்	Cuddalore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC01	18	TNCD04
CD1508	ADDITIONAL DISTRICT MUNSIF COURT,CUDDALORE	 கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், கடலூர்	Additional District Munsif Cuddalore	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி, கடலூர்	கடலூர்	Cuddalore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC01	18	TNCD04
CD1509	MAHILA COURT,CUDDALORE	மகிளா நீதிமன்றம், கடலூர் 	Sessions Judge,Cuddalore	அமர்வு நீதிபதி, கடலூர்	கடலூர்	Cuddalore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD05
CD1510	CHIEF JUDICIAL MAGISTRATE COURT,CUDDALORE	தலைமை நீதித்துறை நடுவர் நீதிமன்றம், கடலூர்.	Chief Judicial Magistrate  Cuddalore	தலைமை நீதித்துறை நடுவர், கடலூர்	கடலூர்	Cuddalore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD06
CD1511	JUDICIAL MAGISTRATE COURT No.I, CUDDALORE	நீதித்துறை நடுவர்   நீதிமன்றம் எண்.I ,   கடலூர். 	Judicial Magistrate No.I,Cuddalore	நீதித்துறை நடுவர்  எண்-I, கடலூர்	கடலூர்	Cuddalore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD06
CD1512	JUDICIAL MAGISTRATE COURT No.II, CUDDALORE	நீதித்துறை நடுவர்  நீதிமன்றம் எண்.II,  கடலூர். 	Judicial Magistrate  No.II,Cuddalore	நீதித்துறை நடுவர்  எண்-II, கடலூர்	கடலூர்	Cuddalore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD06
CD1513	JUDICIAL MAGISTRATE COURT No.III, CUDDALORE	நீதித்துறை நடுவர்  நீதிமன்றம் எண்.III,   கடலூர். 	Judicial Magistrate No.III,  Cuddalore	நீதித்துறை நடுவர்  எண்-III, கடலூர்	கடலூர்	Cuddalore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD06
CD1539	ADDITIONAL MAHILA COURT,CUDDALORE	நீதித்துறை நடுவர் கூடுதல்  மகிளா நீதிமன்றம், கடலூர்.	Judicial Magistrate, Additional Mahila, Cuddalore	நீதித்துறை நடுவர், கடலூர்	கடலூர்	Cuddalore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC01	18	TNCD06
CD1537	SPECIAL SUB COURT FOR DEALING WITH MCOP,CUDDALORE	சிறப்பு சார்பு நீதிமன்றம்,  மோட்டார் வாகன விபத்து கோருரிமை தீர்ப்பாயம்,  கடலூர் 	Special Sub Judge for MCOP cases, Cuddalore	சிறப்பு சார்பு நீதிபதி,  மோட்டார் வாகன விபத்துக்கள் கோரிக்கைத்  தீர்ப்பாயர், கடலூர்.	கடலூர்	Cuddalore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD17
CD1538	SPECIAL SUB COURT FOR DEALING WITH LAOP,CUDDALORE	சிறப்பு சார்பு நீதிமன்றம், நில எடுப்பு வழக்குகள், கடலூர். 	Special Sub Judge for LAOP cases, Cuddalore	சிறப்பு  சார்பு நீதிபதி, நில எடுப்பு வழக்குகள், கடலூர்	கடலூர்	Cuddalore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD18
CD1543	FAMILY COURT,CUDDALORE,CUDDALORE	குடும்பநல நீதிமன்றம், கடலூர் 	Judge,Family Court,Cuddalore	நீதிபதி, குடும்பநல நீதிமன்றம்,  கடலூர்.	கடலூர்	Cuddalore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD1E
CD1546	SPECIAL COURT FOR TRIAL OF CASES UNDER SC/ST(POA) ACT,CUDDALORE	சிறப்பு நீதிமன்றம், பட்டியல் இனத்தவர் மற்றும் பழங்குடியினர் (வன்கொடுமைகள்  தடுப்பு) சட்டம், கடலூர். 	 Sessions Judge, Cuddalore	அமர்வு நீதிபதி, பட்டியல் இனத்தவர் மற்றும் பழங்குடியினர் (வன்கொடுமைகள்  தடுப்பு) சட்டம்,கடலூர்	கடலூர்	Cuddalore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC01	18	TNCD21
NG2504	District Munsif Court	மாவட்ட உாிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உாிமையியல்  நீதிபதி	நாகப்பட்டினம்	Nagapattinam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNGC01	19	TNNG04
CD1547	SPECIAL COURT FOR EXCLUSIVE TRIAL OF CASES UNDER POCSO ACT,CUDDALORE	சிறப்பு  நீதிமன்றம்,போக்சோ வழக்குகள்,  கடலூர்	 Sessions Judge, Cuddalore	அமர்வு   நீதிபதி, சிறப்பு நீதிமன்றம்,   போக்சோ வழக்குகள், கடலூர்	கடலூர்	Cuddalore	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD22
CD1550	SPECIAL DISTRICT COURT TO DEAL WITH MCOP CASES NO.I,CUDDALORE	சிறப்பு மாவட்ட நீதிமன்றம் எண்.I,மோட்டார்  வாகன விபத்து  கோரிக்கைத்  தீர்ப்பாயம்,  கடலூர்	Special District Judge to deal With Mcop Cases No.I, Cuddalore	சிறப்பு  மாவட்ட நீதிபதி  எண்.I. மோட்டார் வாகன விபத்துக்கள் கோரிக்கைத்  தீர்ப்பாயர், கடலூர்	கடலூர்	Cuddalore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD27
CD1551	SPECIAL DISTRICT COURT TO DEAL WITH MCOP CASES NO.II,CUDDALORE	சிறப்பு மாவட்ட நீதிமன்றம் எண் II,,மோட்டார்  வாகன விபத்து  கோரிக்கைத்  தீர்ப்பாயம், கடலூர்	Special District Judge to deal With Mcop Cases No.II, Cuddalore	சிறப்பு  மாவட்ட நீதிபதி எண்.II, மோட்டார் வாகன விபத்துக்கள் கோரிக்கைத்  தீர்ப்பாயர், கடலூர்	கடலூர்	Cuddalore	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC02	18	TNCD27
CD1514	SUB COURT,PANRUTI	சார்பு நீதிமன்றம், பண்ருட்டி	Sub Judge,Panruti	சார்பு நீதிபதி, பண்ருட்டி	 பண்ருட்டி	Panruti	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC05	18	TNCD07
CD1515	DISTRICT MUNSIF COURT,PANRUTI	மாவட்ட உரிமையியல் நீதிமன்றம், பண்ருட்டி	District Munsif , Panruti	மாவட்ட உரிமையியல் நீதிபதி, பண்ருட்டி	 பண்ருட்டி	Panruti	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC05	18	TNCD08
CD1516	JUDICIAL MAGISTRATE COURT NO:I,PANRUTI	நீதித்துறை நடுவர்   நீதிமன்றம் எண்.I,  பண்ருட்டி	Judicial Magistrate No.I, Panruti	நீதித்துறை நடுவர்  எண்-I,  பண்ருட்டி	 பண்ருட்டி	Panruti	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC05	18	TNCD09
CD1517	JUDICIAL MAGISTRATE COURT NO:II,PANRUTI	நீதித்துறை நடுவர்   நீதிமன்றம்  எண்.II,  பண்ருட்டி  	Judicial Magistrate No.II, Panruti	நீதித்துறை நடுவர் எண்-II,  பண்ருட்டி	 பண்ருட்டி	Panruti	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC05	18	TNCD09
CD1534	SUB COURT,NEYVELI	சார்பு நீதிமன்றம், நெய்வேலி 	Sub Judge,Neyveli	சார்பு நீதிபதி, நெய்வேலி 	Neyveli	Neyveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC07	18	TNCD14
CD1535	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT,NEYVELI	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், நெய்வேலி.	District Munsif Cum Judicial Magistrate , Neyveli	மாவட்ட உரிமையில்  மற்றும் நீதித்துறை நடுவர்,  நெய்வேலி 	Neyveli	Neyveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC07	18	TNCD15
CD1545	JUDICIAL MAGISTRATE COURT ,THITTAKUDI	நீதித்துறை நடுவர் நீதிமன்றம், திட்டக்குடி.	Judicial Magistrate, Tittakudi	நீதித்துறை நடுவர், திட்டக்குடி	திட்டக்குடி	Tittakudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC06	18	TNCD23
CD1533	ADDITIONAL DISTRICT MUNSIF COURT,THITTAKUDI	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், திட்டக்குடி,	Additional District Munsif, Tittakudi	மாவட்ட  உரிமையியல்  மற்றும் நீதித்துறை நடுவர் திட்டக்குடி.	திட்டக்குடி	Tittakudi	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC06	18	TNCD24
CD1532	PRINCIPAL DISTRICT MUNSIF COURT,THITTAKUDI	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், திட்டக்குடி.	Principal District Munsif , Tittakudi	முதன்மை மாவட்ட உரிமையியல் நீதிபதி, கடலூர் 	திட்டக்குடி	Tittakudi	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC06	18	TNCD24
CD1542	SUB COURT,TITTAGUDI,THITTAKUDI	சார்பு நீதிமன்றம்,  திட்டக்குடி	Sub Judge, Tittakudi	சார்பு நீதிபதி, திட்டக்குடி	திட்டக்குடி	Tittakudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC06	18	TNCD1A
TH3455	Judicial Magistrate Court	நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate	நீதித்துறை நடுவா்	தேனி	Theni	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC01	25	TNTH02
CD1544	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT,KURINJIPADI	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், குறிஞ்சிப்பாடி.	District Munsif Cum Judicial Magistrate, Kurinjipadi	மாவட்ட உரிமையில்  மற்றும் நீதித்துறை நடுவர்,  குறிஞ்சிப்பாடி	குறிஞ்சிப்பாடி	Kurinjipadi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC10	18	TNCD1F
NG2501	Principal District and  Sessions Court 	முதன்மை மாவட்ட  மற்றும் அமர்வு நீதிமன்றம்	Principal District\nJudge	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிமன்றம்  நீதிபதி	நாகப்பட்டினம்	Nagapattinam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNGC01	19	TNNG01
CD1536	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT,PORTONOVO	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், பரங்கிப்பேட்டை	District Munsif Cum Judicial Magistrate, Portonova	மாவட்ட உரிமையில்  மற்றும் நீதித்துறை நடுவர்,  பரங்கிப்பேட்டை.	பரங்கிப்பேட்டை	Portonova	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC08	18	TNCD16
CD1518	IIIRD ADDITIONAL DISTRICT AND SESSIONS COURT,VIRUDHACHALAM	மூன்றாவது கூடுதல் மற்றும் அமர்வு நீதிமன்றம், விருத்தாசலம்	IIIrd Additional District and Sessions Judge, Virudhachalam	மூன்றாவது கூடுதல் மற்றும் அமர்வு நீதிபதி, விருத்தாசலம் 	விருத்தாசலம்	Virudhachalam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC03	18	TNCD0A
CD1519	PRINCIPAL SUB COURT,VIRUDHACHALAM	முதன்மை சார்பு  நீதிமன்றம், விருத்தாசலம்	Principal Sub  Judge, Virudhachalam	முதன்மை சார்பு  நீதிபதி, விருத்தாசலம் 	விருத்தாசலம்	Virudhachalam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC03	18	TNCD0B
CD1520	ADDITIONAL SUB COURT,VIRUDHACHALAM	முதலாவது கூடுதல் சார்பு நீதிமன்றம், விருத்தாசலம்	Additional Sub Judge, Virudhachalam	முதலாவது கூடுதல் சார்பு  நீதிபதி, விருத்தாசலம் 	விருத்தாசலம்	Virudhachalam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC03	18	TNCD0B
CD1521	PRINCIPAL DISTRICT MUNSIF COURT,VIRUDHACHALAM	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், விருத்தாசலம்	Principal District Munsif, Virudhachalam	முதன்மை மாவட்ட உரிமையியல் நீதிபதி, விருத்தாசலம்  	விருத்தாசலம்	Virudhachalam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC03	18	TNCD0C
CD1522	IST ADDITIONAL DISTRICT MUNSIF COURT,VIRUDHACHALAM	முதலாவது கூடுதல்  மாவட்ட உரிமையியல் நீதிமன்றம், விருத்தாசலம்	Ist Additional District Munsif , Virudhachalam	முதலாவது கூடுதல் உரிமையியல் நீதிபதி, விருத்தாசலம் 	விருத்தாசலம்	Virudhachalam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC03	18	TNCD0C
CD1523	IIND ADDITIONAL MUNSIF COURT,VIRUDHACHALAM	இரண்டாவது  கூடுதல்  மாவட்ட உரிமையியல் நீதிமன்றம், விருத்தாசலம்	IInd Additional Munsif , Virudhachalam	இரண்டாவது  கூடுதல்  மாவட்ட உரிமையியல் நீதிபதி, விருத்தாசலம்	விருத்தாசலம்	Virudhachalam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC03	18	TNCD0C
CD1524	JUDICIAL MAGISTRATE COURT NO:I,VIRUDHACHALAM	நீதித்துறை நடுவர்  நீதிமன்றம் எண்.I  விருத்தாசலம்	Judicial Magistrate Court No.I,Virudhachalam	நீதித்துறை நடுவர் எண்.I,  விருத்தாசலம்	விருத்தாசலம்	Virudhachalam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC03	18	TNCD0D
CD1525	JUDICIAL MAGISTRATE COURT NO:II,VIRUDHACHALAM	நீதித்துறை நடுவர் நீதிமன்றம்  எண்.II,  விருத்தாசலம்	Judicial Magistrate No.II, Virudhachalam	நீதித்துறை நடுவர்  எண்.II,  விருத்தாசலம்	விருத்தாசலம்	Virudhachalam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC03	18	TNCD0D
CD1526	IIND ADDITIONAL  DISTRICT AND SESSIONS,CHIDAMBARAM	இரண்டாவது கூடுதல் மற்றும் அமர்வு நீதிமன்றம், சிதம்பரம்	IInd Additional  District  and Sessions Judge, Chidambaram	இரண்டாவது கூடுதல் மற்றும் அமர்வு நீதிமன்றம், சிதம்பரம்	சிதம்பரம்	Chidambaram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC04	18	TNCD0E
CD1527	SUB COURT,CHIDAMBARAM	சார்பு நீதிமன்றம், சிதம்பரம்	Sub Judge ,Chidambaram	சார்பு  நீதிபதி, சிதம்பரம் 	சிதம்பரம்	Chidambaram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC04	18	TNCD0F
CD1528	PRINCIPAL DISTRICT MUNSIF COURT,CHIDAMBARAM	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், சிதம்பரம்	Principal District Munsif, Chidambaram	முதன்மை மாவட்ட உரிமையியல் நீதிபதி, சிதம்பரம் 	சிதம்பரம்	Chidambaram	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC04	18	TNCD10
CD1529	ADDITIONAL DISTRICT MUNSIF COURT,CHIDAMBARAM	கூடுதல்  மாவட்ட உரிமையியல்  நீதிமன்றம், கடலூர்	Additional District Munsif, Chidambaram	கூடுதல்  மாவட்ட உரிமையியல்  நீதிபதி, சிதம்பரம்	சிதம்பரம்	Chidambaram	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC04	18	TNCD10
CD1530	JUDICIAL MAGISTRATE COURT NO:II,CHIDAMBARAM	நீதித்துறை நடுவர் நீதிமன்றம் எண்.II,  சிதம்பரம்	Judicial Magistrate No.II, Chidambaram	நீதித்துறை நடுவர்  எண்-II,  சிதம்பரம்	சிதம்பரம்	Chidambaram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC04	18	TNCD11
CD1531	JUDICIAL MAGISTRATE COURT NO:I,CHIDAMBARAM	நீதித்துறை நடுவர் நீதிமன்றம் எண்.I,  சிதம்பரம்	Judicial Magistrate Court No.I,Chidambaram	நீதித்துறை நடுவர் எண்-I,  சிதம்பரம்	சிதம்பரம்	Chidambaram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC04	18	TNCD12
CD1541	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT,KATTUMANARKOIL	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், காட்டுமன்னார்கோயில்	District Munsif Cum Judicial Magistrate, Kattumannarkoil	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர், காட்டுமன்னார்கோயில்	காட்டுமன்னார்கோயில்	Kattumannarkoil	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCDC10	18	TNCD19
NG2502	Chief Judicial Magistrate Court	தலைமை குற்றவியல் நீதிமன்றம் 	Chief Judicial Magistrate	தலைமை நீதித்துறை நடுவர்	நாகப்பட்டினம்	Nagapattinam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNGC01	19	TNNG02
NG2503	Sub Court	சாா்பு நீதிமன்றம் 	Sub Judge	சார்பு  நீதிபதி	நாகப்பட்டினம்	Nagapattinam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNGC01	19	TNNG03
CH1106	V Additional   Court (TADA)	5வது கூடுதல் நீதிமன்றம்	V Additional  Judge	5வது கூடுதல் நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
NG2505	Judicial Magistrate No I	குற்றவியல் நடுவர் நீதிமன்றம் எண் I 	Judicial Magistrate	குற்றவியல் நடுவர்	நாகப்பட்டினம்	Nagapattinam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNGC01	19	TNNG02
NG2506	Judicial Magistrate No II	குற்றவியல் நடுவர்  நீதிமன்றம் எண் I I	Judicial Magistrate	குற்றவியல் நடுவர் 	நாகப்பட்டினம்	Nagapattinam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNGC01	19	TNNG02
NG2508	Judicial Magistrate-Fast Track Court	குற்றவியல் நடுவர் விரைவு நீதிமன்றம்	Judicial Magistrate	குற்றவியல் நடுவர் 	நாகப்பட்டினம்	Nagapattinam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNGC01	19	TNNG08
NG2507	Fast Track Mahila Court	விரைவு மகளிர் நீதிமன்றம்	Sessions Judge	அமர்வு நீதிபதி	நாகப்பட்டினம்	Nagapattinam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNGC01	19	TNNG09
NG2520	Family Court	குடும்பநல நீதிமன்றம்	Family Court judge	குடும்ப நீதிமன்ற நீதிபதி	நாகப்பட்டினம்	Nagapattinam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNGC01	19	TNNG11
NG2521	Judicial Magistrate (Additional Mahila Court)	குற்றவியல் நடுவர் (கூடுதல் மகளிர் நீதிமன்றம்)	Judicial Magistrate	குற்றவியல் நடுவர்	நாகப்பட்டினம்	Nagapattinam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNGC01	19	TNNG12
NG2523	Special Court under POCSO Act	போக்சோ சட்டத்தின் கீழ் சிறப்பு நீதிமன்றம்	Sessions Judge	அமர்வு நீதிபதி	நாகப்பட்டினம்	Nagapattinam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNGC01	19	TNNG14
NG2527	District Munsif cum Judicial Magistrate Court	மாவட்ட உாிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம்	District Munsif cum Judicial Magistrate	மாவட்ட உாிமையியல் மற்றும் நீதித்துறை நடுவர்	கீழ்வேளூர்	Kilvelur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNGC03	19	TNNG16
NG2530	District Munsif cum Judicial Magistrate Court	மாவட்ட உாிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம்	District Munsif cum Judicial Magistrate	மாவட்ட உாிமையியல் மற்றும் நீதித்துறை நடுவர்	திருக்குவளை	Thirukkuvalai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNGC01	19	TNNG18
NG2509	District Munsif cum Judicial Magistrate Court	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம்	District Munsif cum Judicial Magistrate	மாவட்ட உாிமையியல் மற்றும் நீதித்துறை நடுவர்	வேதாரண்யம்	Vedaranyam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNNGC02	19	TNNG05
TH3451	Principal District Court	முதன்மை மாவட்ட நீதிமன்றம்	Principal District Judge	முதன்மை மாவட்ட நீதிபதி	தேனி	Theni	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC01	25	TNTH01
TH3475	Special Court for SC/ST (POA) Act	தாழ்த்தப்பட்ட பட்டியல் மற்றும் பழங்குடியினர் வன்கொடுமை தடுப்பு சிறப்பு நீதிமன்றம்,தேனி	 Sessions Judge	 அமர்வு நீதிபதி	தேனி	Theni	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC01	25	TNTH17
TH3474	Family Court	குடும்பநல நீதிமன்றம்	 Judge	நீதிபதி	தேனி	Theni	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC01	25	TNTH16
TH3456	Magalir Neethi Mandram	மகளிர் நீதி மன்றம்	Sessions Judge	அமர்வு நீதிபதி	தேனி	Theni	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC01	25	TNTH0F
TH3469	Additional District Court (Fast Track Court)	கூடுதல் மாவட்ட நீதிமன்றம் (விரைவு நீதிமன்றம்)	Additional District Judge	கூடுதல் மாவட்ட நீதிபதி	தேனி	Theni	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC01	25	TNTH01
TH3479	Special Court for Exclusive Trial of cases under POCSO Act	போக்சோ சட்டத்திற்கான சிறப்பு நீதிமன்றம்	Sessions Judge	அமர்வு நீதிபதி	தேனி	Theni	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC01	25	TNTH19
TH3452	Chief Judicial Magistrate Court	தலைமை நீதித்துறை நடுவர் நீதிமன்றம், தேனி	 Chief Judicial Magistrate	தலைமை நீதித்துறை நடுவா்	தேனி	Theni	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC01	25	TNTH02
TH3457	Fast Track Court (Magisterial Level)	\nவிரைவு நீதிமன்றம் (நீதித்துறை நடுவர் நிலை)	Judicial Magistrate	நீதித்துறை நடுவா்	தேனி	Theni	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC01	25	TNTH11
TH3476	Additional Mahila Court (Judicial Magistrate Level)	கூடுதல் மகிளா நீதிமன்றம் (நீதித்துறை நடுவர் நிலை)	Judicial Magistrate	நீதித்துறை நடுவா்	தேனி	Theni	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC01	25	TNTH02
TH3463	Additional District Court, Periyakulam	கூடுதல் மாவட்ட அமா்வு நீதி மன்றம், பெரியகுளம்\n	Additional District & Sessions Judge	கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிபதி	பெரியகுளம்	Periyakulam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC02	25	TNTH09
TH3465	District Munsif Court, Periyakulam	மாவட்ட உரிமையியல் நீதிமன்றம், பெரியகுளம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	பெரியகுளம்	Periyakulam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC02	25	TNTH0B
TH3466	Judicial Magistrate Court, Periyakulam	நீதித்துறை நடுவா் நீதிமன்றம், பெரியகுளம்\n	Judicial Magistrate	நீதித்துறை நடுவா்	பெரியகுளம்	Periyakulam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC02	25	TNTH0C
TH3459	Subordinate Court, Uthamapalayam	சார்பு நீதிமன்றம் ,உத்தமபாளையம்	Subordinate Judge	சார்பு நீதிபதி	உத்தமபாளையம்	Uthamapalayam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC03	25	TNTH05
TH3460	District Munsif Court, Uthamapalayam	மாவட்ட உரிமையியல் நீதிமன்றம், உத்தமபாளையம்\n	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	உத்தமபாளையம்	Uthamapalayam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC03	25	TNTH06
TH3461	Judicial Magistrate Court, Uthamapalayam	நீதித்துறை நடுவர் நீதிமன்றம், உத்தமபாளையம்\n	Judicial Magistrate	நீதித்துறை நடுவா்	உத்தமபாளையம்	Uthamapalayam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC03	25	TNTH07
TH3462	Fast Track Court (Magisterial Level), Uthamapalayam	விரைவு நீதிமன்றம் (நீதித்துறை நடுவர் நிலை), உத்தமபாளையம்\n	Judicial Magistrate	நீதித்துறை நடுவா்	உத்தமபாளையம்	Uthamapalayam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC03	25	TNTH08
TH3470	District Munsif Court, Bodinayakkanur	மாவட்ட உரிமையியல் நீதிமன்றம், போடிநாயக்கனூர்.	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	போடிநாயக்கனூர்	Bodinayakkanur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC04	25	TNTH12
TH3471	Judicial Magistrate Court, Bodinayakkanur	நீதித்துறை நடுவர் நீதிமன்றம், போடிநாயக்கனூர்\n	Judicial Magistrate	நீதித்துறை நடுவா்	போடிநாயக்கனூர்	Bodinayakkanur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC04	25	TNTH13
TH3472	District Munsif Court, Andipatti	மாவட்ட உரிமையியல் நீதிமன்றம், ஆண்டிபட்டி	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	ஆண்டிபட்டி	Aundipatti	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC05	25	TNTH14
TH3473	Judicial Magistrate Court, Andipatti	நீதித்துறை நடுவர் நீதிமன்றம், ஆண்டிபட்டி\n	Judicial Magistrate	நீதித்துறை நடுவா்	ஆண்டிபட்டி	Aundipatti	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTHC05	25	TNTH15
TT3551	Principal District Court	முதன்மை மாவட்ட நீதிமன்றம்	PRINCIPAL DISTRICT JUDGE	முதன்மை மாவட்ட  நீதிபதி	தூத்துக்குடி	Thoothukudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT01
TT3552	Additional District Court No- I	கூடுதல் மாவட்ட நீதிமன்றம் எண் - I  	ADDITIONAL DISTRICT JUDGE – I	கூடுதல் மாவட்ட நீதிபதி  எண் - I 	தூத்துக்குடி	Thoothukudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT01
TT3553	Additional District Court No- II	கூடுதல் மாவட்ட நீதிமன்றம் எண் - II	ADDITIONAL DISTRICT JUDGE – II	கூடுதல் மாவட்ட நீதிபதி  எண் - II	தூத்துக்குடி	Thoothukudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT01
TT3560	Sessions Court( Mahila)	அமர்வு நீதிமன்றம் ( மகிளா நீதிமன்றம் )	Seesions Judge (Mahila Court )	அமர்வு நீதிபதி ( மகிளா நீதிமன்றம் )	தூத்துக்குடி	Thoothukudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT01
TT3578	Judge ( Family Court)	நீதிபதி ( குடும்பநல நீதிமன்றம் )	Judge, Family Court	நீதிபதி ( குடும்பநல நீதிமன்றம் )	தூத்துக்குடி	Thoothukudi	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT13
TT3579	Sessions Court(POCSO Act)	அமர்வு நீதிமன்றம்( போக்ஸோ சட்டம் )	Sessions Judge, (POCSO Act )	அமர்வு நீதிபதி ( போக்ஸோ சட்டம் )	தூத்துக்குடி	Thoothukudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT14
TT3580	Sessions Court ( SC & St Act )	அமர்வு நீதிமன்றம் ( எஸ்சி & எஸ்டி  சட்டம்)	Sessions Judge, (SC & ST Act )	அமர்வு நீதிபதி ( எஸ்சி & எஸ்டி  சட்டம்)	தூத்துக்குடி	Thoothukudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT15
TT3556	Principal District Munsif Court	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம்	Principal District Munsif 	முதன்மை மாவட்ட உாிமையியல் நீதிபதி  	தூத்துக்குடி	Thoothukudi	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT04
TT3557	Additional District Munsif Court	கூடுதல் மாவட்ட உாிமையியல்  நீதிமன்றம்	Additional District Munsif	கூடுதல் மாவட்ட உாிமையியல் நீதிபதி 	தூத்துக்குடி	Thoothukudi	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT04
TT3555	Subordinate Court	 சாா்பு நீதிமன்றம்	Subordinate Judge, 	 சாா்பு நீதிபதி	தூத்துக்குடி	Thoothukudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT03
TT3554	Cheif Judicial Magistrate Court	 தலைமை குற்றவியல் நீதிமன்றம்	Cheif Judicial Magistrate	தலைமை குற்றவியல் நீதிபதி 	தூத்துக்குடி	Thoothukudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT02
TT3558	Judicial Magistrate No – I 	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்  எண் - I	Judicial Magistrate No- I	குற்றவியல் நீதித்துறை நடுவர்  எண் - I	தூத்துக்குடி	Thoothukudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT02
TT3559	Judicial Magistrate No – II 	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண் - II	Judicial Magistrate No- II	குற்றவியல் நீதித்துறை நடுவர்  எண் - II	தூத்துக்குடி	Thoothukudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT02
TT3576	Judicial Magistrate No – III 	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண் - III	Judicial Magistrate No- III	குற்றவியல் நீதித்துறை நடுவர்  எண் - III	தூத்துக்குடி	Thoothukudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT02
TT3577	Judicial Magistrate No – IV 	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண் - IV	Judicial Magistrate No- IV	குற்றவியல் நீதித்துறை நடுவர்  எண் - IV	தூத்துக்குடி	Thoothukudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT02
TT3573	Judiical Magistrate Court ( Fast Track )	குற்றவியல் நீதித்துறை நடுவர்  ( விரைவு நீதிமன்றம் )	Judicial Magistrate (FTC)	குற்றவியல் நீதித்துறை நடுவர் ( விரைவு நீதிமன்றம் )	தூத்துக்குடி	Thoothukudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT0B
TT3572	Judical Magistrate Court ( Land Grabing )	குற்றவியல் நீதித்துறை நடுவர் (நில அபகரிப்பு) 	Judicial Magistrate (Land Grabing)	குற்றவியல் நீதித்துறை நடுவர்(நில அபகரிப்பு) 	தூத்துக்குடி	Thoothukudi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC01	28	TNTT0C
TT3561	Subordinate Court	 சாா்பு நீதிமன்றம்	Subordinate Judge	 சாா்பு நீதிபதி	கோவில்பட்டி	Kovilpatti	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC02	28	TNTT05
TT3562	District Munsif Court	மாவட்ட உாிமையியல்  நீதிமன்றம்	Distict Munsif	மாவட்ட உாிமையியல்  நீதிபதி	கோவில்பட்டி	Kovilpatti	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC02	28	TNTT06
TT3563	Judicial Magistrate No – I 	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண் - I	Judicial Magistrate No- I	குற்றவியல் நீதித்துறை நடுவர்  எண் - I	கோவில்பட்டி	Kovilpatti	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC02	28	TNTT07
TT3564	Judicial Magistrate No – II 	குற்றவியல் நீதித்துறை நடுவர்  எண் - II	Judicial Magistrate No- II	குற்றவியல் நீதித்துறை நடுவர்  எண் - II	கோவில்பட்டி	Kovilpatti	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC02	28	TNTT07
TT3574	Judiical Magistrate Court ( Fast Track )	குற்றவியல் நீதித்துறை நடுவர் ( விரைவு நீதிமன்றம் )	Judicial Magistrate (FTC)	குற்றவியல் நீதித்துறை நடுவர் ( விரைவு நீதிமன்றம் )	கோவில்பட்டி	Kovilpatti	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC02	28	TNTT12
TT3575	Subordinate Court	 சாா்பு நீதிமன்றம்	Subordinate Judge	 சாா்பு நீதிபதி	திருச்செந்தூர்	Tiruchendur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC04	28	TNTT0D
TT3568	District Munsif Court	மாவட்ட உாிமையியல்  நீதிமன்றம்	Distict Munsif	மாவட்ட உாிமையியல்  நீதிபதி	திருச்செந்தூர்	Tiruchendur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC04	28	TNTT0E
TT3569	Judicial Magistrate Court	குற்றவியல் நீதித்துறை நடுவர்  நீதிமன்றம்	Judicial Magistrate 	குற்றவியல் நீதித்துறை நடுவர்  	திருச்செந்தூர்	Tiruchendur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC04	28	TNTT0F
TT3565	District Munsif Court	மாவட்ட உாிமையியல்  நீதிமன்றம்	Distict Munsif	மாவட்ட உாிமையியல்  நீதிபதி	ஸ்ரீவைகுண்டம்	Srivaikundam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC03	28	TNTT08
TT3566	Judicial Magistrate Court No- I	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண் - I	Judicial Magistrate No- I	குற்றவியல் நீதித்துறை நடுவர்  எண் - I	ஸ்ரீவைகுண்டம்	Srivaikundam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC03	28	TNTT09
TT3581	Judicial Magistrate Court No- II	குற்றவியல் நீதித்துறை நடுவர்  எண் - II	Judicial Magistrate No- II	குற்றவியல் நீதித்துறை நடுவர்  எண் - II	ஸ்ரீவைகுண்டம்	Srivaikundam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC03	28	TNTT09
TT3570	District Munsif Court	மாவட்ட உாிமையியல்  நீதிமன்றம்	Distict Munsif	மாவட்ட உாிமையியல்  நீதிபதி	சாத்தான்குளம்	Sathankulam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC05	28	TNTT10
TT3571	Judicial Magistrate Court 	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் 	Judicial Magistrate 	குற்றவியல் நீதித்துறை நடுவர்	சாத்தான்குளம்	Sathankulam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC05	28	TNTT11
TT3567	District Munsif cum Judicial Magistrate Court	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம் 	District Munsif cum Judicial Magistrate 	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிபதி	விளாத்திகுளம்	Vilathikulam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC06	28	TNTT0A
TT3583	District Munsif cum Judicial Magistrate Court	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம்  	District Munsif cum Judicial Magistrate Court	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிபதி	ஓட்டப்பிடாரம்	Ottapidaram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTTC07	28	TNTT18
TL3801	Principal District Court, Tirunelveli 	முதன்மை மாவட்ட நீதிமன்றம், திருநெல்வேலி	Principal District Judge	முதன்மை மாவட்ட நீதிபதி	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL01
TL3802	I Additional District Court, Tirunelveli	ஒன்றாவது கூடுதல் மாவட்ட நீதிமன்றம், திருநெல்வேலி	I-Additional District Judge	ஒன்றாவது கூடுதல் மாவட்ட நீதிபதி	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL01
TL3803	II Additional District Court, Tirunelveli	இரண்டாவது கூடுதல் மாவட்ட நீதிமன்றம், திருநெல்வேலி	II-Additional District Judge	இரண்டாவது கூடுதல் மாவட்ட நீதிபதி	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL02
CH1107	VI Additional   Court	6வது கூடுதல் நீதிமன்றம்	VI Additional Judge	6வது கூடுதல் நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
TL3804	III Additional District Court, Tirunelveli	மூன்றாவது கூடுதல் மாவட்ட நீதிமன்றம், திருநெல்வேலி	III-Additional District Judge	மூன்றாவது கூடுதல் மாவட்ட நீதிபதி	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL01
TL3805	IV Additional District Court, Tirunelveli	நான்காவது கூடுதல் மாவட்ட நீதிமன்றம், திருநெல்வேலி	IV-Additional District Judge	நான்காவது கூடுதல் மாவட்ட நீதிபதி	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL01
TL3806	Mahila Court, Tirunelveli	அமர்வு நீதிமன்றம், மகளிர் நீதிமன்றம், திருநெல்வேலி	Sessions Judge , Mahila Court	அமர்வு நீதிபதி, மகளிர் நீதிமன்றம்	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC02	29	TNTL01
TL3807	Labour Court, Tirunelveli	தொழிலாளர் நீதிமன்றம், திருநெல்வேலி	Presiding Officer, Labour Court	தொழிலாளர் நீதிபதி	திருநெல்வேலி	Tirunelveli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL03
TL3819	Family Court, Tirunelveli	குடும்பநீதிமன்றம், திருநெல்வேலி	Judge, Family Court	நீதிபதி, குடும்பநீதிமன்றம்	திருநெல்வேலி	Tirunelveli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL16
TL3855	Special Court for POCSO Cases, Tirunelveli	சிறார் பாலியல் வன்கொடுமை பாதுகாப்பு தடுப்பு சட்ட சிறப்பு நீதிமன்றம், திருநெல்வேலி	Special Judge for POCSO Act Cases	போக்சோ சட்ட வழக்குகளுக்கான சிறப்பு நீதிபதி	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL25
TL3809	Principal Sub Court, Tirunelveli	முதன்மை சார்பு நீதிமன்றம், திருநெல்வேலி	Principal Sub Judge	முதன்மை சார்பு நீதிபதி	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL05
TL3810	Additional Sub Court, Tirunelveli	கூடுதல் சார்பு நீதிமன்றம், திருநெல்வேலி	Additional Sub Judge	கூடுதல் சார்பு நீதிபதி	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL05
TL3820	Special Court for MCOP Cases, Tirunelveli	மோட்டார் வாகன விபத்து வழக்குகளுக்கான சிறப்பு சார்பு நீதிமன்றம், திருநெல்வேலி	Special Sub Judge	சிறப்பு சார்பு நீதிபதி	திருநெல்வேலி	Tirunelveli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL17
TL3821	Special Court for Trail of Cases under the Prevention Corruption Act, Tirunelveli	ஊழல் தடுப்பு சட்டப்படி வழக்குகளை விசாரிக்கும் சிறப்பு நீதிமன்றம், திருநெல்வேலி	Special Judge	சிறப்பு நீதிபதி	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL18
TL3811	Principal District Munsif Court, Tirunelveli	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், திருநெல்வேலி	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	திருநெல்வேலி	Tirunelveli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL06
TL3812	I Additional District Munsif Court, Tirunelveli	ஒன்றாவது கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், திருநெல்வேலி	I Additional District Munsif	ஒன்றாவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	திருநெல்வேலி	Tirunelveli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL06
TL3813	II Additional District Munsif Court, Tirunelveli	இரண்டாவது கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், திருநெல்வேலி	II Additional District Munsif 	இரண்டாவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	திருநெல்வேலி	Tirunelveli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL06
TL3808	Chief Judicial Magistrate Court, Tirunelveli	தலைமை குற்றவியல் நீதித்துறை நடுவர், திருநெல்வேலி	Chief Judicial Magistrate	தலைமை குற்றவியல் நீதித்துறை நடுவர்	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL04
TL3814	Judicial Magistrate Court No.1, Tirunelveli	நீதித்துறை நடுவர் நீதிமன்றம் எண் 1, திருநெல்வேலி	Judicial Magistrate No I	நீதித்துறை நடுவர் எண் 1	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL04
TL3815	Judicial Magistrate Court No.2, Tirunelveli	நீதித்துறை நடுவர் நீதிமன்றம் எண் 2, திருநெல்வேலி	Judicial Magistrate No II	நீதித்துறை நடுவர் எண் 2	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL04
TL3816	Judicial Magistrate Court No.3, Tirunelveli	நீதித்துறை நடுவர் நீதிமன்றம் எண் 3, திருநெல்வேலி	Judicial Magistrate No III	நீதித்துறை நடுவர் எண் 3	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL04
TL3817	Judicial Magistrate Court No.4, Tirunelveli	நீதித்துறை நடுவர் நீதிமன்றம் எண் 4, திருநெல்வேலி	Judicial Magistrate No IV	நீதித்துறை நடுவர் எண் 4	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL04
TL3818	Judicial Magistrate Court No.5, Tirunelveli	நீதித்துறை நடுவர் நீதிமன்றம் எண் 5	Judicial Magistrate No V	நீதித்துறை நடுவர் எண் 5	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL04
TL3822	Additional Mahila Court, Tirunelveli	சிறப்பு நீதித்துறை நடுவர் நீதிமன்றம், திருநெல்வேலி	Special Judicial Magistrate	சிறப்பு நீதித்துறை நடுவர்	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL04
TL3854	Special Court NI Act Cases, Tirunelveli	சிறப்பு விசாரணை மாற்றுமுறையாவணச் சட்டத்தின் கீழான வழக்குகள் நீதிமன்றம், திருநெல்வேலி	Judicial Magistrate	நீதித்துறை நடுவர்	திருநெல்வேலி	Tirunelveli	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	TNTL23
TL3824	Mobile Court, Tirunelveli	நடமாடும் நீதிமன்றம், திருநெல்வேலி	Judicial Magistrate	நீதித்துறை நடுவர்	திருநெல்வேலி	Tirunelveli	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC01	29	\N
TL3825	Sub Court, Valliyoor	சார்பு நீதிமன்றம், வள்ளியூர் 	Sub Judge	சார்பு நீதிபதி	வள்ளியூர் 	Valliyoor	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC03	29	TNTL07
TL3826	Principal District Munsif Court, Valliyoor	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், வள்ளியூர் 	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	வள்ளியூர் 	Valliyoor	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC03	29	TNTL08
TL3827	Additional District Munsif Court, Valliyoor	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், வள்ளியூர் 	Additional District Munsif	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	வள்ளியூர் 	Valliyoor	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC03	29	TNTL08
TL3828	Judicial Magistrate Court, Valliyoor	நீதித்துறை நடுவர் நீதிமன்றம், வள்ளியூர் 	Judicial Magistrate	நீதித்துறை நடுவர்	வள்ளியூர் 	Valliyoor	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC03	29	TNTL09
TL3832	Sub Court, Ambasamudram	சார்பு நீதிமன்றம், அம்பாசமுத்திரம்	Sub Judge	சார்பு நீதிபதி	அம்பாசமுத்திரம்	Ambasamudram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC04	29	TNTL0C
TL3833	Principal District Munsif Court, Ambasamudram	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், அம்பாசமுத்திரம்	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	அம்பாசமுத்திரம்	Ambasamudram	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC04	29	TNTL0D
TL3834	Additional District Munsif Court, Ambasamudram	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், அம்பாசமுத்திரம்	Additional District Munsif	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	அம்பாசமுத்திரம்	Ambasamudram	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC04	29	TNTL0D
TL3835	Judicial Magistrate Court, Ambasamudram	நீதித்துறை நடுவர் நீதிமன்றம், அம்பாசமுத்திரம்	Judicial Magistrate	நீதித்துறை நடுவர்	அம்பாசமுத்திரம்	Ambasamudram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC04	29	TNTL0E
TL3856	Sub Court Nanguneri	சார்பு நீதிமன்றம், நாங்குநேரி	Sub Judge	சார்பு நீதிபதி	நாங்குநேரி	Nanguneri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC05	29	TNTL27
TL3852	District Munsif Court, Nanguneri	மாவட்ட உரிமையியல் நீதிமன்றம், நாங்குநேரி	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	நாங்குநேரி	Nanguneri	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC05	29	TNTL21
TL3851	Judicial Magistrate Court, Nanguneri	நீதித்துறை நடுவர் நீதிமன்றம், நாங்குநேரி	Judicial Magistrate	நீதித்துறை நடுவர்	நாங்குநேரி	Nanguneri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC05	29	TNTL20
TL3831	District Munsif cum Judicial Magistrate Court, Cheranmahadevi	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், சேரன்மகாதேவி	District Munsif cum Judicial Magistrate	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர்	சேரன்மகாதேவி	Cheranmahadevi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC06	29	TNTL0B
TL3853	District Munsif cum Judicial Magistrate Court, Radhapuram	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், ராதாபுரம்	District Munsif cum Judicial Magistrate	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர்	ராதாபுரம்	Radhapuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTLC07	29	TNTL26
MY4901	District and Sessions Court, Mayiladuthurai	 மாவட்ட மற்றும் அமா்வு நீதிமன்றம்,மயிலாடுதுறை.	PRINCIPAL DISTRICT JUDGE	முதன்மை மாவட்ட  நீதிபதி	மயிலாடுதுறை.	MAYILADUTHURAI	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNMYC01	33	TNMY01
MY4902	Chief Judicial Magistrate Court, Mayiladuthurai	 தலைமை குற்றவியல் நீதிமன்றம்,மயிலாடுதுறை.	CHIEF JUDICIAL MAGISTRATE	தலைமை குற்றவியல் நீதிபதி 	மயிலாடுதுறை.	MAYILADUTHURAI	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNMYC01	33	TNMY02
MY4903	Principal Sub Court, Mayiladuthurai	முதன்மை சாா்பு நீதிமன்றம்,மயிலாடுதுறை.	PRINCIPAL SUBORDINATE JUDGE	முதன்மை சாா்பு நீதிபதி, 	மயிலாடுதுறை.	MAYILADUTHURAI	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNMYC01	33	TNMY03
MY4904	Additional Sub Court, Mayiladuthurai	கூடுதல் சாா்பு நீதிமன்றம்,மயிலாடுதுறை.	ADDIT SUBORDINATE JUDGE	கூடுதல் சாா்பு நீதிபதி, 	மயிலாடுதுறை.	MAYILADUTHURAI	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNMYC01	33	TNMY03
CH1108	VII Additional   Court	7வது கூடுதல் நீதிமன்றம்	VII Additional Judge	7வது கூடுதல் நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
MY4905	Principal District Munsif Court, Mayiladuthurai	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம்,மயிலாடுதுறை.	 Principal District Munsif,	முதன்மை மாவட்ட உாிமையியல் நீதிபதி	மயிலாடுதுறை.	MAYILADUTHURAI	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNMYC01	33	TNMY04
MY4906	Additional  District Munsif Court, Mayiladuthurai	கூடுதல் மாவட்ட உாிமையியல் நீதிமன்றம்,மயிலாடுதுறை.	Additional District Munsif,	கூடுதல் மாவட்ட உாிமையியல் நீதிபதி	மயிலாடுதுறை.	MAYILADUTHURAI	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNMYC01	33	TNMY04
MY4907	Judicial Magistrate No.I, Mayiladuthurai	நீதித்துறை நடுவா் நீதிமன்றம் எண். 1, மயிலாடுதுறை.	Judicial Magistrate No.1	நீதித்துறை நடுவா் எண்.1	மயிலாடுதுறை.	MAYILADUTHURAI	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNMYC01	33	TNMY02
MY4908	Judicial Magistrate No.II, Mayiladuthurai	நீதித்துறை நடுவா் நீதிமன்றம் எண். 2, மயிலாடுதுறை.	Judicial Magistrate No.2	நீதித்துறை நடுவா் நீதிபதி  எண். 2	மயிலாடுதுறை.	MAYILADUTHURAI	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNMYC01	33	TNMY02
MY4909	 Fast Track Judicial Magistrate , Mayiladuthurai	விரைவு நீதித்துறை நடுவர் நீதிமன்றம் மயிலாதுறை.	 Fast Track Judicial Magistrate 	விரைவு நீதித்துறை நடுவர் 	மயிலாடுதுறை.	MAYILADUTHURAI	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNMYC01	33	TNMY05
MY4910	 Sub Court,Sirkali	சார்பு நீதிமன்றம், சீா்காழி	SUBORDINATE JUDGE	சார்பு நீதிபதி, சீா்காழி	சீா்காழி	Sirkali	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNMYC02	33	TNMY06
MY4911	District Munsif Court, Sirkali	மாவட்ட உாிமையியல் நீதிமன்றம், சீா்காழி	District Munsif,	மாவட்ட உாிமையியல் நீதிபதி	சீா்காழி	Sirkali	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNMYC02	33	TNMY07
MY4912	Judicial Magistrate Court, Sirkali	நீதித்துறை நடுவா் நீதிமன்றம் சீா்காழி	Judicial Magistrate 	நீதித்துறை நடுவா்	சீா்காழி	Sirkali	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNMYC02	33	TNMY08
MY4913	District cum Judicial Magistrate Court, Tharangambadi	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், தரங்கம்பாடி.	District munsif cum Judicial Magistrate 	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் 	தரங்கம்பாடி.	Thrarangambadi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNMYC03	33	TNMY09
TS5001	Principal District Court	முதன்மை மாவட்ட நீதிமன்றம் 	Principal District Judge	முதன்மை மாவட்ட  நீதிபதி	தென்காசி 	Tenkasi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC01	34	TNTS01
TS5002	Additional District Court	கூடுதல் மாவட்ட நீதிமன்றம் 	Additional District Judge	கூடுதல் மாவட்ட நீதிபதி	தென்காசி 	Tenkasi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC01	34	TNTS01
TS5003	Chief Judicial Magistrate Court	தலைமை குற்றவியல் நடுவர் நீதிமன்றம்	Chief Judicial Magistrate	தலைமை குற்றவியல் நீதிபதி	தென்காசி	Tenkasi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC01	34	TNTS02
TS5004	Principal Sub Court	முதன்மை சார்பு நீதிமன்றம் 	Principal Sub Judge	முதன்மை சார்பு நீதிபதி	தென்காசி 	Tenkasi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC01	34	TNTS03
TS5005	Additonal Sub Court	கூடுதல் சார்பு நீதிமன்றம் 	Additonal Sub Judge	கூடுதல் சார்பு நீதிபதி 	தென்காசி	Tenkasi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC02	34	TNTS04
TS5006	Principal District Munsif Court	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம் 	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி 	தென்காசி	Tenkasi	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC01	34	TNTS05
TS5007	Additonal District Munsif Court	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம் 	Additonal District Munsif	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி 	தென்காசி	Tenkasi	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC02	34	TNTS06
TS5008	Judicial Magistrate Court	குற்றவியல் நடுவர் நீதிமன்றம்	Judicial Magistrate	குற்றவியல் நடுவர் நீதிபதி	தென்காசி	Tenkasi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC01	34	TNTS02
TS5009	Sub Court	சார்பு நீதிமன்றம்	Sub Judge	சார்பு நீதிபதி	சங்கரன்கோவில்	Sankarankovil	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC03	34	TNTS07
TS5010	Principal District Munsif Court	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம் 	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி 	சங்கரன்கோவில் 	Sankarankovil	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC03	34	TNTS08
TS5011	Additonal District Munsif Court	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம் 	Additonal District Munsif	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி 	சங்கரன்கோவில்	Sankarankovil	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC03	34	TNTS08
TS5012	Judicial Magistrate Court	குற்றவியல் நடுவர் நீதிமன்றம் 	Judicial Magistrate	குற்றவியல் நடுவர் நீதிபதி 	சங்கரன்கோவில் 	Sankarankovil	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC03	34	TNTS09
TS5013	Principal District Munsif Court	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம்	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	சிவகிரி	Sivagiri	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC04	34	TNTS0A
TS5014	Additional District Munsif cum Judicial Magistrate Court	கூடுதல் மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம்	Additional District Munsif cum Judicial Magistrate	கூடுதல் மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிபதி	சிவகிரி	Sivagiri	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC04	34	TNTS0B
TS5015	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	ஆலங்குளம்	Alangulam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC05	34	TNTS0C
TS5016	Judicial Magistrate Court	குற்றவியல் நடுவர் நீதிமன்றம்	Judicial Magistrate	குற்றவியல் நடுவர் நீதிபதி	ஆலங்குளம்	Alangulam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC06	34	TNTS0D
TS5017	District Munsif cum Judicial Magistrate Court	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம்	District Munsif cum Judicial Magistrate	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிபதி	செங்கோட்டை	Shencottah	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTSC07	34	TNTS0E
KA5201 	PRINCIPAL DISTRICT COURT	முதன்மை மாவட்ட நீதிமன்றம்	PRINCIPAL DISTRICT JUDGE	முதன்மை மாவட்ட  நீதிபதி	கள்ளக்குறிச்சி	Kallakurichi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC01	35	TNKA01
KA5202	CHIEF JUDICIAL MAGISTRATE COURT	தலைமை குற்றவியல் நீதிமன்றம்	CHIEF JUDICIAL MAGISTRATE	தலைமை குற்றவியல் நீதிபதி 	கள்ளக்குறிச்சி	Kallakurichi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC01	35	TNKA02
KA5203	ADDITIONAL DISTRICT COURT	கூடுதல் மாவட்ட நீதிமன்றம்	ADDITIONAL DISTRICT JUDGE	கூடுதல் மாவட்ட நீதிபதி	கள்ளக்குறிச்சி	Kallakurichi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC01	35	TNKA03
KA5204	PRINCIPAL SUB COURT	முதன்மை சார்பு நீதிமன்றம்	PRINCIPAL SUB JUDGE	முதன்மை சார்பு நீதிபதி	கள்ளக்குறிச்சி	Kallakurichi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC01	35	TNKA04
KA5205	Additional Sub Court	கூடுதல் சார்பு நீதிமன்றம்	Additional Sub Judge	கூடுதல் சார்பு நீதிபதி	கள்ளக்குறிச்சி	Kallakurichi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC01	35	TNKA04
KA5206	Principal District Munsif Court	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம்	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	கள்ளக்குறிச்சி	Kallakurichi	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC01	35	TNKA05
KA5207	I-Additional District Munsif Court	முதலவாது கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம்	I-Additional District Munsif	முதலவாது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	கள்ளக்குறிச்சி	\N	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC01	35	TNKA05
KA5208	II-Additional District Munsif Court	இரண்டாவது கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம்	II-Additional District Munsif	இரண்டாவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	கள்ளக்குறிச்சி	\N	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC01	35	TNKA05
KA5209	Judicial Magistrate Court (FTC)	குற்றவியல் நீதித்துறை நடுவர்(விரைவு நீதிமன்றம்)	Judicial Magistrate	குற்றவியல் நீதித்துறை நடுவர்	கள்ளக்குறிச்சி	Kallakurichi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC01	35	TNKA06
KA5210	Judicial Magistrate Court No. I	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்.எண் 1	Judicial Magistrate .No.1	குற்றவியல் நீதித்துறை நடுவர்.எண் 1	கள்ளக்குறிச்சி	Kallakurichi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC01	35	TNKA07
KA5211	Judicial Magistrate No. II	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்.எண் 2	Judicial Magistrate.No.2	குற்றவியல் நீதித்துறை நடுவர்.எண் 2	கள்ளக்குறிச்சி	Kallakurichi	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC01	35	TNKA08
KA5212	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif 	மாவட்ட உரிமையியல் நீதிபதி	சங்கராபுரம்	Sankarapuram	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC02	35	TNKA09
KA5213	Judicial Magistrate Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate	குற்றவியல் நீதித்துறை நடுவர்	சங்கராபுரம்	Sankarapuram	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC02	35	TNKA0A
KA5214	Sub Court	 சார்பு நீதிமன்றம்	Sub Judge	 சார்பு நீதிபதி	திருக்கோவிலூர்	Thirukovilur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC03	35	TNKA0B
KA5215	Principal District Munsif Court	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம்	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	திருக்கோவிலூர்	Thirukovilur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC03	35	TNKA0C
KA5216	I-Additional District Munsif Court	முதலவாது கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம்	I-Additional District Munsif	முதலவாது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	திருக்கோவிலூர்	Thirukovilur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC03	35	TNKA0C
KA5217	II-Additional District Munsif Court	இரண்டாவது கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம்	II-Additional District Munsif	இரண்டாவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	திருக்கோவிலூர்	Thirukovilur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC03	35	TNKA0C
KA5218	Judicial Magistrate Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate	குற்றவியல் நீதித்துறை நடுவர்	திருக்கோவிலூர்	Thirukovilur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC03	35	TNKA0D
KA5219	Sub Court	 சார்பு நீதிமன்றம்	Sub Judge	 சார்பு நீதிபதி	உளுந்தூர்பேட்டை	Ulundurpet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC04	35	TNKA0E
KA5220	Principal District Munsif Court	 முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம்	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	உளுந்தூர்பேட்டை	Ulundurpet	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC04	35	TNKA0F
KA5221 	Additional District Munsif Court	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம்	Additional District Munsif	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	உளுந்தூர்பேட்டை	Ulundurpet	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC04	35	TNKA0F
KA5222	Judicial Magistrate Court No. I	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்.எண் 1	Judicial Magistrate .No.1	குற்றவியல் நீதித்துறை நடுவர்.எண் 1	உளுந்தூர்பேட்டை	Ulundurpet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC04	35	TNKA10
KA5223	Judicial Magistrate No. II	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்.எண் 2	Judicial Magistrate.No.2	குற்றவியல் நீதித்துறை நடுவர்.எண் 2	உளுந்தூர்பேட்டை	Ulundurpet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKAC04	35	TNKA10
RP5701	Principal District Court, Ranipet	முதன்மை மாவட்ட நீதிமன்றம், இராணிப்பேட்டை	Principal District Judge, Ranipet	முதன்மை மாவட்ட நீதிபதி, இராணிப்பேட்டை	இராணிப்பேட்டை	Ranipet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC01	36	TNRP01
RP5702	I Additional District Court, Ranipet	முதலாவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம், இராணிப்பேட்டை	I Additional District Judge, Ranipet	முதலாவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிபதி, இராணிப்பேட்டை	இராணிப்பேட்டை	Ranipet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC01	36	TNRP01
RP5703	Chief Judicial Magistrate Court, Ranipet	தலைமை குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், இராணிப்பேட்டை	Chief Judicial Magistrate, Ranipet	தலைமை குற்றவியல்  நீதித்துறை நடுவர், இராணிப்பேட்டை	இராணிப்பேட்டை	Ranipet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC01	36	TNRP02
RP5704	Sub Court, Ranipet	சார்பு நீதிமன்றம், இராணிப்பேட்டை	Sub Judge, Ranipet	சார்பு நீதிபதி, இராணிப்பேட்டை	இராணிப்பேட்டை	Ranipet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC01	36	TNRP03
KL4856	Principal District Munsif Court, Karaikal	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம்,காரைக்கால்.	Principal District Munsif	முதன்மை மாவட்ட உாிமையியல் நீதிபதி,காரைக்கால்.	காரைக்கால்.	Karaikal	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYKLC01	40	PYKL06
RP5705	District Munsif-cum-Judicial Magistrate, Ranipet	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், இராணிப்பேட்டை	District Munsif-cum-Judicial Magistrate, Ranipet	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர், இராணிப்பேட்டை	இராணிப்பேட்டை	Ranipet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC01	36	TNRP04
RP5706	II Additional District Court, Arakkonam	இரண்டாவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம், அரக்கோணம்	II Additional District Judge, Arakkonam	இரண்டாவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிபதி, அரக்கோணம்.	அரக்கோணம்	Arakkonam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC02	36	TNRP05
RP5707	Sub Court, Arakkonam	சார்பு நீதிமன்றம், அரக்கோணம்	Sub Judge, Arakkonam	சார்பு நீதிபதி, அரக்கோணம்	அரக்கோணம்	Arakkonam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC02	36	TNRP06
RP5708	Spl.Sub Court (LAOP Cases), Arakkonam	சிறப்பு சார்பு நீதிமன்றம் ( நில ஆர்ஜித வழக்குகளுக்கான சிறப்பு நீதிமன்றம்), அரக்கோணம்.	Spl.Sub Juge (LAOP Cases), Arakkonam	சிறப்பு சார்பு நீதிபதி, அரக்கோணம்.	அரக்கோணம்	Arakkonam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC02	36	TNRP07
RP5709	District Munsif Court,  Arakkonam	மாவட்ட உரிமையியல் நீதிமன்றம், அரக்கோணம்	District Munsif,  Arakkonam	மாவட்ட உரிமையியல் நீதிபதி, அரக்கோணம்	அரக்கோணம்	Arakkonam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC02	36	TNRP08
RP5710	Judicial Magistrate Court, No.I. Arakkonam	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், எண்.1, அரக்கோணம்.	Judicial Magistrate No- I, Arakkonam	நீதித்துறை நடுவர்,  எண்.1, அரக்கோணம்.	அரக்கோணம்	Arakkonam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC02	36	TNRP09
RP5711	Judicial Magistrate Court,  No.II. Arakkonam	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், எண்.2, அரக்கோணம்.	Judicial Magistrate No.II. Arakkonam	நீதித்துறை நடுவர், எண்.2, அரக்கோணம்.	அரக்கோணம்	Arakkonam	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC02	36	TNRP0F
CH1109	I Assistant Court 	1வது உதவி நீதிமன்றம்	I Assistant Judge	1வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
RP5712	District Munsif-cum-Judicial Magistrate Court,  Arcot	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், ஆற்காடு	District Munsif-cum-Judicial Magistrate,  Arcot	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர், ஆற்காடு	ஆற்காடு	Arcot	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC03	36	TNRP0A
RP5713	District Munsif Court, Sholinghur	மாவட்ட உரிமையியல்  நீதிமன்றம், சோளிங்கர்	District Munsif, Sholinghur	மாவட்ட உரிமையியல் நீதிபதி, சோளிங்கர்	சோளிங்கர்	Sholinghur	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC04	36	TNRP0B
RP5714	Judicial Magistrate Court. Sholinghur	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், சோளிங்கர்	Judicial Magistrate. Sholinghur	நீதித்துறை நடுவர், சோளிங்கர்	சோளிங்கர்	Sholinghur	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC04	36	TNRP0C
RP5715	District Munsif -cum-Judicial Magistrate No.I Court,  Walajah	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண்.1, வாலாஜா.	District Munsif -cum-Judicial Magistrate No.I,  Walajah	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை  நடுவர், எண்.1, வாலாஜாப்பேட்டை	வாலாஜாப்பேட்டை	Walajapet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC05	36	TNRP0D
RP5716	Judicial Magistrate Court, No. II.Walaja	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், எண்.2, வாலாஜா	Judicial Magistrate, No.II, Walaja	குற்றவியல் நீதித்துறை நடுவர் எண்.2, வாலாஜாப்பேட்டை	வாலாஜாப்பேட்டை	Walajapet	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNRPC05	36	TNRP0E
PY2751	Principal District Court, Puducherry	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிமன்றம், புதுச்சேரி	Principal District Judge	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிபதி, புதுச்சேரி	புதுச்சேரி	Puducherry	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY01
PY2752	II Additional District Court, Puducherry	இரண்டாவது கூடுதல் மாவட்ட நீதிமன்றம்,புதுச்சேரி	II Additional District Judge	இரண்டாவது கூடுதல் மாவட்ட நீதிபதி,புதுச்சேரி	புதுச்சேரி	Puducherry	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY01
PY2753	III Additional District Court, Puducherry	மூன்றாவது கூடுதல் மாவட்ட நீதிமன்றம்,புதுச்சேரி	III Additional District Judge	மூன்றாவது கூடுதல் மாவட்ட நீதிபதி,புதுச்சேரி	புதுச்சேரி	Puducherry	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY01
PY2754	Family Court, Puducherry	குடும்பநல நீதிமன்றம்,புதுச்சேரி	Judge,Family Court	குடும்பநல நீதிபதி,புதுச்சேரி	புதுச்சேரி	Puducherry	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY02
PY2775	Industrial Tribunal -cum- Labour Court, Puducherry	தொழில்துறை தீர்ப்பாயம் மற்றும் தொழிலாளர் நீதிமன்றம்,புதுச்சேரி	Presiding Officer,IT -cum- LC	தொழில்துறை தீர்ப்பாயம் மற்றும் தொழிலாளர் நீதிபதி,புதுச்சேரி	புதுச்சேரி	Puducherry	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY06
PY2777	Fast Track Court exclusively to deal with the offences under the POCSO Act, Puducherry	அமர்வு நீதிபதி,விரைவு நீதிமன்றம் போக்சோ சட்டம்,புதுச்சேரி	Sessions Judge,Fast Track Court exclusively to deal with offences under the POCSO Act	அமர்வு நீதிபதி,விரைவு நீதிபதி போக்சோ சட்டம்,புதுச்சேரி	புதுச்சேரி	Puducherry	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY12
PY2756	Principal Sub Court, Puducherry	முதன்மை சாா்பு நீதிமன்றம்,புதுச்சேரி	Principal Sub Judge	முதன்மை சாா்பு நீதிபதி,புதுச்சேரி	புதுச்சேரி	Puducherry	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY04
PY2757	Additional Sub Court, Puducherry	முதலாவது கூடுதல் சாா்பு நீதிமன்றம்,புதுச்சேரி	Additional Sub Judge	முதலாவது கூடுதல் சாா்பு நீதிபதி,புதுச்சேரி	புதுச்சேரி	Puducherry	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY04
PY2765	Special Officer-cum-Additional Sub  Court, Puducherry	தலைமை அதிகாரி  மற்றும் கூடுதல் சாா்பு நீதிமன்றம்,புதுச்சேரி	Additional Sub Judge	தலைமை அதிகாரி  மற்றும் கூடுதல் சாா்பு நீதிபதி,புதுச்சேரி	புதுச்சேரி	Puducherry	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY04
PY2766	Additional Motor Accident Claims Tribunal, Puducherry	 கூடுதல் மோட்டார் விபத்து தீர்ப்பாயம்,புதுச்சேரி	Presiding Officer Additional MCOP	 கூடுதல் மோட்டார் விபத்து தீர்ப்பாயம்,புதுச்சேரி	புதுச்சேரி	Puducherry	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY04
PY2755	Chief Judicial Magistrate Court, Puducherry	தலைமை குற்றவியல் நீதிமன்றம்,புதுச்சேரி	Chief Judicial Magistrate	தலைமை குற்றவியல் நடுவா்,புதுச்சேரி	புதுச்சேரி	Puducherry	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY03
PY2758	Principal District Munsif Court, Puducherry	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம்,புதுச்சேரி	Principal District Munsif	முதன்மை மாவட்ட உாிமையியல் நீதிபதி,புதுச்சேரி	புதுச்சேரி	Puducherry	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY05
PY2759	I Additonal District Munsif Court, Puducherry	முதலாவது கூடுதல் மாவட்ட உாிமையியல் நீதிமன்றம்,புதுச்சேரி	I Additional District Munsif	முதலாவது கூடுதல் மாவட்ட உாிமையியல் நீதிபதி,புதுச்சேரி	புதுச்சேரி	Puducherry	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY05
PY2760	II Additonal District Munsif Court, Puducherry	இரண்டாவது கூடுதல் மாவட்ட உாிமையியல் நீதிமன்றம்,புதுச்சேரி	II Additional District Munsif	இரண்டாவது கூடுதல் மாவட்ட உாிமையியல் நீதிபதி,புதுச்சேரி	புதுச்சேரி	Puducherry	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY05
PY2761	Judicial Magistrate No.I Court, Puducherry	குற்றவியல் நடுவா், குற்றவியல் நடுவா் நீதிமன்றம் எண் 1,புதுச்சேரி	Judicial Magistrate No I	குற்றவியல் நடுவா், குற்றவியல் நடுவா் எண் 1,புதுச்சேரி	புதுச்சேரி	Puducherry	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY03
PY2762	Judicial Magistrate No.II Court, Puducherry	குற்றவியல் நடுவா், குற்றவியல் நடுவா் நீதிமன்றம் எண் 2,புதுச்சேரி	Judicial Magistrate No II	குற்றவியல் நடுவா், குற்றவியல் நடுவா் எண் 2,புதுச்சேரி	புதுச்சேரி	Puducherry	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY03
PY2763	Judicial Magistrate No.III Court, Puducherry	குற்றவியல் நடுவா், குற்றவியல் நடுவா் நீதிமன்றம் எண் 3,புதுச்சேரி	Judicial Magistrate No III	குற்றவியல் நடுவா், குற்றவியல் நடுவா் எண் 3,புதுச்சேரி	புதுச்சேரி	Puducherry	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY03
PY2764	Judicial Magistrate No.IV Court, Puducherry	குற்றவியல் நடுவா், குற்றவியல் நடுவா் நீதிமன்றம் எண் 4,புதுச்சேரி	Judicial Magistrate No IV	குற்றவியல் நடுவா், குற்றவியல் நடுவா் எண் 4,புதுச்சேரி	புதுச்சேரி	Puducherry	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYPYC01	39	PYPY03
KL4851	District Court, Karaikal	மாவட்ட நீதிமன்றம்,காரைக்கால்.	District Judge	மாவட்ட நீதிபதி,காரைக்கால்.	காரைக்கால்.	Karaikal	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYKLC01	40	PYKL01
KL4854	Family Court, Karaikal	குடும்பநல நீதிமன்றம்,காரைக்கால்.	Judge, Family Court	குடும்பநல நீதிபதி,காரைக்கால்.	காரைக்கால்.	Karaikal	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYKLC01	40	PYKL04
KL4555	Sub Court, Karaikal	சாா்பு நீதிமன்றம்,காரைக்கால்.	Sub Judge	சாா்பு நீதிபதி,காரைக்கால்.	காரைக்கால்.	Karaikal	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYKLC01	40	PYKL05
KL4857	Additional District Munsif Court,  Karaikal	முதலாவது கூடுதல் மாவட்ட உாிமையியல் நீதிமன்றம்,காரைக்கால்.	Additional District Munsif	முதலாவது கூடுதல் மாவட்ட உாிமையியல் நீதிபதி,காரைக்கால்.	காரைக்கால்.	Karaikal	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYKLC01	40	PYKL06
KL4858	Judicial Magistrate No.I Court, Karaikal	குற்றவியல் நடுவா், குற்றவியல் நடுவா் நீதிமன்றம் எண் 1,காரைக்கால்.	Judicial Magistrate No I	குற்றவியல் நடுவா், குற்றவியல் நடுவா்  எண் 1,காரைக்கால்.	காரைக்கால்.	Karaikal	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYKLC01	40	PYKL07
KL4859	Judicial Magistrate No.II Court, Karaikal	குற்றவியல் நடுவா், குற்றவியல் நடுவா் நீதிமன்றம் எண் 2,காரைக்கால்.	Judicial Magistrate No II	குற்றவியல் நடுவா், குற்றவியல் நடுவா் எண் 2,காரைக்கால்.	காரைக்கால்.	Karaikal	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	PYKLC01	40	PYKL07
YM2774	Sub Judge - cum- Judicial Magistrate Court, Yanam.	சாா்பு நீதிமன்றம் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம்,ஏனாம்.	Sub Judge	சாா்பு நீதிபதி மற்றும் குற்றவியல் நடுவா் ,ஏனாம்.	ஏனாம்.	Yanam	t	t	2024-05-14 11:23:52.981125+05:30	2024-08-27 10:53:33.356902+05:30	PYYMC04	42	PYYM01
CH1102	I Additional   Court (TADA)	1வது கூடுதல் நீதிமன்றம்	I Additional Judge	1வது கூடுதல் நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1103	II Additional   Court (TADA)	2வது கூடுதல் நீதிமன்றம்	II Additional Judge	2வது கூடுதல் நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1104	III Additional   Court 	3வது கூடுதல் நீதிமன்றம்	III Additional  Judge	3வது கூடுதல் நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1105	IV Additional   Court 	4வது கூடுதல் நீதிமன்றம்	IV Additional  Judge	4வது கூடுதல் நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1101	Principal  Court	முதன்மை நீதிமன்றம்	Principal Judge	முதன்மை நீதிபதி	சென்னை	Chennai	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1113	V Assistant Court	5வது உதவி நீதிமன்றம்	V Assistant Judge	5வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1114	VI Assistant Court 	6வது உதவி நீதிமன்றம்	VI Assistant Judge	6வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1115	VII Assistant Court	7வது உதவி நீதிமன்றம்	VII Assistant Judge	7வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1116	VIII Assistant Court 	8வது உதவி நீதிமன்றம்	VIII Assistant Judge	8வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1117	IX Assistant Court 	9வது உதவி நீதிமன்றம்	IX Assistant Judge	9வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1118	X Assistant Court	10வது உதவி நீதிமன்றம்	X Assistant Judge	10வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1119	XI Assistant Court 	10வது உதவி நீதிமன்றம்	XI Assistant Judge	10வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1120	XII Assistant Court 	12வது உதவி நீதிமன்றம்	XII Assistant Judge	12வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1121	XIII Assistant Court 	13வது உதவி நீதிமன்றம்	XIII Assistant Judge	13வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1122	XIV Assistant Court 	14வது உதவி நீதிமன்றம்	XIV Assistant Judge	14வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1123	XV Assistant Court 	15வது உதவி நீதிமன்றம்	XV Assistant Judge	15வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1124	XVI Assistant Court 	16வது உதவி நீதிமன்றம்	XVI Assistant Judge	16வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1125	XVII Assistant Court	17வது உதவி நீதிமன்றம்	XVII Assistant Judge	17வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1126	XVIII Assistant Court 	18வது உதவி நீதிமன்றம்	XVIII Assistant Judge	18வது உதவி நீதிபதி	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC01	2	TNCH01
CH1135	XV Additional   Court (FTC I)	15வது கூடுதல் நீதிமன்றம்	XV Additional  Judge 	15வது கூடுதல் நீதிபதி	சிங்காரவேலர் மாளிகை	Singaravelar\nMaligai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC04	2	TNCH01
CH1136	XVI Additional   Court  (FTC II)	16வது கூடுதல் நீதிமன்றம்	XVI Additional Judge	16வது கூடுதல் நீதிபதி	சிங்காரவேலர் மாளிகை	Singaravelar\nMaligai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC04	2	TNCH01
CH1137	XVII Additional   Court  (FTC III)	17வது கூடுதல் நீதிமன்றம்	XVII Additional Judge	17வது கூடுதல் நீதிபதி	சிங்காரவேலர் மாளிகை	Singaravelar\nMaligai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC04	2	TNCH01
CH1138	XVIII Additional   Court (FTC IV)	18வது கூடுதல் நீதிமன்றம்	XVIII Additional Judge	18வது கூடுதல் நீதிபதி	சிங்காரவேலர் மாளிகை	Singaravelar\nMaligai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC04	2	TNCH01
CH1139	XIX Additional   Court (FTC V)	19வது கூடுதல் நீதிமன்றம்	XIX Additional Judge	19வது கூடுதல் நீதிபதி	சிங்காரவேலர் மாளிகை	Singaravelar\nMaligai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC04	2	TNCH01
CH1228	XX Additional City Civil Court	20வது கூடுதல் நீதிமன்றம்	XX Additional Judge	20வது கூடுதல் நீதிபதி	எழும்பூர்	Egmore@Alllikuam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH01
CH1229	XXI Additional City Civil Court	21வது கூடுதல் நீதிமன்றம்	XXI Additional Judge	21வது கூடுதல் நீதிபதி	எழும்பூர்	Egmore@Alllikuam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH01
CH1230	XXII Additional City Civil Court	22வது கூடுதல் நீதிமன்றம்	XXII Additional Judge	22வது கூடுதல் நீதிபதி	எழும்பூர்	Egmore@Alllikuam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH01
CH1231	XXIII Additional City Civil Court	23வது கூடுதல் நீதிமன்றம்	XXIII Additional Judge	23வது கூடுதல் நீதிபதி	எழும்பூர்	Egmore@Alllikuam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH01
CH1232	XIX Assistant City Civil Court	19வது உதவி நீதிமன்றம்	XIX Assistant Judge	19வது உதவி நீதிபதி	எழும்பூர்	Egmore@Alllikuam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH01
CH1233	XX Assistant City Civil Court	20வது உதவி நீதிமன்றம்	XX Assistant Judge	20வது உதவி நீதிபதி	எழும்பூர்	Egmore@Alllikuam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH01
CH1234	XXI Assistant City Civil Court	21வது உதவி நீதிமன்றம்	XXI Assistant Judge	21வது உதவி நீதிபதி	எழும்பூர்	Egmore@Alllikuam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH01
CH1235	XXII Assistant City Civil Court	22வது உதவி நீதிமன்றம்	XXII Assistant Judge	22வது உதவி நீதிபதி	எழும்பூர்	Egmore@Alllikuam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH01
CH1236	XXIII Assistant City Civil Court	23வது உதவி நீதிமன்றம்	XXIII Assistant Judge	23வது உதவி நீதிபதி	எழும்பூர்	Egmore@Alllikuam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH01
CH1237	XXIV Assistant City Civil Court	24வது உதவி நீதிமன்றம்	XXIV Assistant Judge	24வது உதவி நீதிபதி	எழும்பூர்	Egmore@Alllikuam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH01
CH1238	XXV Assistant City Civil Court (EP cases)	25வது உதவி நீதிமன்றம்	XXV Assistant Judge	25வது உதவி நீதிபதி	எழும்பூர்	Egmore@Alllikuam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH01
CH1239	XXVI Assistant City Civil Court (EP cases)	26வது உதவி நீதிமன்றம்	XXVI Assistant Judge	26வது உதவி நீதிபதி	எழும்பூர்	Egmore@Alllikuam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH01
CH1240	XXVII Assistant City Civil Court (EP cases)	27வது உதவி நீதிமன்றம்	XXVII Assistant Judge	27வது உதவி நீதிபதி	எழும்பூர்	Egmore@Alllikuam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH01
CH1241	XXVIII Assistant City Civil Court (EP cases)	28வது உதவி நீதிமன்றம்	XXVIII Assistant Judge	28வது உதவி நீதிபதி	எழும்பூர்	Egmore@Alllikuam	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH01
CH1220	Special Court for Trail of Cases related to Members of Parliament and Members of Legislative Assembly of Tamil Nadu Chennai	தமிழகத்தின் நாடாளுமன்ற உறுப்பினர்கள் மற்றும் சட்டமன்ற உறுப்பினர்கள் தொடர்பான வழக்குகளின் விசாரணை சிறப்பு நீதிமன்றம் எண்.1	Sessions Judge, Special Court No.I for Trial of Cases related to Members of Parliament and Members of Legislative Assembly of Tamil Nadu	அமர்வு நீதிபதி, தமிழகத்தின் நாடாளுமன்ற உறுப்பினர்கள் மற்றும் சட்டமன்ற உறுப்பினர்கள் தொடர்பான வழக்குகளின் விசாரணை சிறப்பு நீதிமன்றம் எண்.1	சிங்காரவேலர் மாளிகை	Singaravelar\nMaligai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC04	2	TNCH01
CH1223	Special Court No.II for Trail of Cases related to Members of Parliament and Members of Legislative Assembly of Tamil Nadu Chennai	தமிழகத்தின் நாடாளுமன்ற உறுப்பினர்கள் மற்றும் சட்டமன்ற உறுப்பினர்கள் தொடர்பான வழக்குகளின் விசாரணைக்கான சிறப்பு நீதிமன்றம் எண்.2	Sessions Judge, Special Court No.II for Trial of Cases related to Members of Parliament and Members of Legislative Assembly of Tamil Nadu	செஷன்ஸ் நீதிபதி, தமிழகத்தின் நாடாளுமன்ற உறுப்பினர்கள் மற்றும் சட்டமன்ற உறுப்பினர்கள் தொடர்பான வழக்குகளின் விசாரணைக்கான சிறப்பு நீதிமன்றம் எண்.2	சிங்காரவேலர் மாளிகை	Singaravelar\nMaligai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC04	2	TNCH01
CH1224	Additional Special Court for Trail of Cases related to Members of Parliament and Members of Legislative Assembly of Tamil Nadu Chennai 	உதவி தமிழக நாடாளுமன்ற உறுப்பினர்கள் மற்றும் சட்டமன்ற உறுப்பினர்கள் தொடர்பான வழக்குகளின் விசாரணை கூடுதல் சிறப்பு நீதிமன்றம்	Assistant Sessions Judge, Additional Special Court for Trial of Cases related to Members of Parliament and Members of Legislative Assembly of Tamil Nadu	உதவி அமர்வு நீதிபதி, தமிழக நாடாளுமன்ற உறுப்பினர்கள் மற்றும் சட்டமன்ற உறுப்பினர்கள் தொடர்பான வழக்குகளின் விசாரணை கூடுதல் சிறப்பு நீதிமன்றம்	சிங்காரவேலர் மாளிகை	Singaravelar\nMaligai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC04	2	TNCH01
CH1127	Mahila Court , Chennai	 மகிளா நீதிமன்றம்	Sessions Judge (Mahalir Neethimandram / Mahila Court)	அமர்வு நீதிபதி (மகளிர்  / மகிளா நீதிமன்றம்)	சென்னை	Chennai	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCHC03	2	TNCH01
TM4151	PRINCIPAL DISTRICT COURT	முதன்மை மாவட்ட நீதிமன்றம்	PRINCIPAL DISTRICT JUDGE	முதன்மை மாவட்ட நீதிபதி, திருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM01
TM4176	ADDITIONAL DISTRICT COURT	கூடுதல் மாவட்ட நீதிமன்றம்	ADDITIONAL DISTRICT JUDGE	கூடுதல் மாவட்ட நீதிபதி, திருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM01
TM4179	Special Court for Exclusive trial of cases under Pocso Act, Tiruvannamalai	போக்சோ சட்டத்தின் கீழ் வழக்குகளை விசாரிக்கும் சிறப்பு நீதிமன்றம், திருவண்ணாமலை	Sessions Judge, Special Court for Exclusive trial of cases under Pocso Act, Tiruvannamalai	அமர்வு நீதிபதி,போக்சோ சட்டத்தின் கீழ் வழக்குகளை விசாரிக்கும் சிறப்பு நீதிமன்றம், திருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM1B
TM4177	Special Court for Exclusive trial of cases under SC/ST Act, Tiruvannamalai	,எஸ்சி/எஸ்டி சட்டத்தின் கீழ் வழக்குகளின் பிரத்தியேக விசாரணைக்கான சிறப்பு நீதிமன்றம், திருவண்ணாமலை	Sessions Judge, Special Court for Exclusive trial of cases under Pocso Act, Tiruvannamalai	அமர்வு நீதிபதி,எஸ்சி/எஸ்டி சட்டத்தின் கீழ் வழக்குகளின் பிரத்தியேக விசாரணைக்கான சிறப்பு நீதிமன்றம், திருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM18
TM4152	Magalir Neethi Mandram(Fast Track Mahila Court),Tiruvannamalai	மகளிர் நீதி மன்றம் (விரைவு மகிளா நீதிமன்றம்), திருவண்ணாமலை	Sessions Judge,Magaliar Neethi Mandram(Fast Track Mahila Court),Tiruvannamalai	அமர்வு நீதிபதி, மகளிர் நீதி மன்றம் (விரைவு மகிளா நீதிமன்றம்), திருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM12
TM4181	Family Court,Tiruvannamalai	குடும்ப நல நீதிமன்றம், திருவண்ணாமலை	Judge,Family Court,Tiruvannamalai	நீதிபதி, குடும்ப நல நீதிபதி, திருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM1D
TI3986	Family Court	குடும்ப நல நீதிமன்றம்	Family Court Judge	குடும்ப நல நீதிபதி	TIRUPPUR	திருப்பூர்	f	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI24
TM4168	Chief Judicial Magistrate Court,Tiruvannamalai	 தலைமை குற்றவியல் நீதிமன்றம், திருவண்ணாமலை	Chief Judicial Magistrate, Tiruvannamalai	தலைமை குற்றவியல் நீதிபதி, \nதிருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM0C
TM4153	Special Sub Court( to deal with MCOP Cases),Tiruvannamalai	சிறப்பு சார்பு நீதிமன்றம்,( எம் ஓ  திருவண்ணாமலை	Special Sub Judge,(to deal with MCOP Cases),Tiruvannamalai	சிறப்பு சார்பு நீதிபதி( எம் ஓ	Tiruvannamalai	திருவண்ணாமலை	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM11
TM4154	Principal Sub Court, Tiruvannamalai	முதன்மை சாா்பு நீதிமன்றம், திருவண்ணாமலை	Principal Sub Judge, Tiruvannamalai	முதன்மை சார்பு நீதிபதி, திருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM02
TM4155	Additional Sub Court, Tiruvannamalai	கூடுதல் சாா்பு நீதிமன்றம், திருவண்ணாமலை	Additional Sub Judge, Tiruvannamalai	கூடுதல் சாா்பு நீதிபதி, திருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM02
TM4158	Principal District Munisf Court,Tiruvannamalai	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம்,\nதிருவண்ணாமலை	Principal District Munsif, Tiruvannamalai	முதன்மை மாவட்ட உாிமையியல் நீதிபதி, திருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM05
TM4159	Additional District Munisf Court,Tiruvannamalai	கூடுதல் முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம், திருவண்ணாமலை	Additional District Munsif, Tiruvannamalai	கூடுதல் மாவட்ட உாிமையியல் நீதிபதி, திருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM05
TM4169	Judicial Magistrate No.I Court,Tiruvannamalai	நீதித்துறை நடுவர் எண்.1 நீதிமன்றம், திருவண்ணாமலை	Judicial Magistrate No.I, Tiruvannamalai	நீதித்துறை நடுவர் எண்.1\n நீதிபதி,திருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM0C
TM4170	Judicial Magistrate No.II Court,Tiruvannamalai	நீதித்துறை நடுவர் எண்.2 நீதிமன்றம், திருவண்ணாமலை	Judicial Magistrate No.II, Tiruvannamalai	நீதித்துறை நடுவர் எண்.2\n நீதிபதி,திருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM0C
TM4171	Judicial Magistrate, Additional Mahila Court,Tiruvannamalai	கூடுதல் மகிளா நீதிமன்றம்( நீதித்துறை நடுவர்), திருவண்ணாமலை	Judicial Magistrate,Additional Mahila Court, Tiruvannamalai	கூடுதல் மகிளா நீதிமன்றம்( நீதித்துறை நடுவர்), திருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM1C
TM4180	Judicial Magistrate(Fast Track) Court,Tiruvannamalai	நீதித்துறை நடுவர்(விரைவு நீதிமன்றம்),திருவண்ணாமலை	Judicial Magistrate(Fast Track) Court,Tiruvannamalai	நீதித்துறை நடுவர்(விரைவு நீதிமன்றம்),திருவண்ணாமலை	Tiruvannamalai	திருவண்ணாமலை	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC01	6	TNTM13
TM4175	Additional District Court(FTC),Arani	கூடுதல் மாவட்ட நீதிமன்றம்(விரைவு நீதிமன்றம்),ஆரணி	Additional District Judge,Arani	கூடுதல் மாவட்ட நீதிபதி, கூடுதல் மாவட்ட நீதிமன்றம் (விரைவு நீதிமன்றம்),ஆரணி	Arani	ஆரணி	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC02	6	TNTM10
TM4156	Sub Court, Arani	சார்பு நீதிமன்றம், ஆரணி	Sub Judge,Arani	சார்பு நீதிபதி, ஆரணி	Arani	ஆரணி	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC02	6	TNTM03
TM4161	District Munsif Court,Arani	மாவட்ட உாிமையியல் நீதிமன்றம்,ஆரணி	District Munsif,Arani	மாவட்ட உாிமையியல் நீதிபதி,ஆரணி	Arani	ஆரணி	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC02	6	TNTM07
TM4173	Judicial Magistrate Court,Arani	நீதித்துறை நடுவர் நீதிமன்றம்,ஆரணி	Judicial Magistrate, Arani	நீதித்துறை நடுவர் நீதிபதி,ஆரணி	Arani	ஆரணி	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC02	6	TNTM0E
TM4183	Sub Court,Chengam	சார்பு நீதிமன்றம், செங்கம்	Sub Judge,Chengam	சார்பு நீதிபதி, செங்கம்	Chengam	செங்கம்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC03	6	TNTM1F
TM4167	District Munsif Court, Chengam	மாவட்ட உாிமையியல் நீதிமன்றம்,செங்கம்	District Munsif,Chengam	மாவட்ட உாிமையியல் நீதிபதி,செங்கம்	Chengam	செங்கம்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC03	6	TNTM0B
TM4166	Judicial Magistrate Court,Chengam	நீதித்துறை நடுவர் நீதிமன்றம்,செங்கம்	Judicial Magistrate, Chengam	நீதித்துறை நடுவர் நீதிபதி,செங்கம்	Chengam	செங்கம்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC03	6	TNTM0A
TM4157	Sub Court,Cheyyar	சார்பு நீதிமன்றம், செய்யார்	Sub Judge,Cheyyar	சார்பு நீதிபதி, செய்யார்	Cheyyar	செய்யார்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC04	6	TNTM04
TM4162	Principal District Munsif Court,Cheyyar	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம்,செய்யார்	Principal District Munsif Court, Cheyyar	முதன்மை மாவட்ட உாிமையியல் நீதிபதி,செய்யார்	Cheyyar	செய்யார்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC04	6	TNTM08
TM4163	Additional District Munsif Court,Cheyyar	கூடுதல் மாவட்ட உாிமையியல் நீதிமன்றம்,செய்யார்	Additional District Munsif Court, Cheyyar	கூடுதல் மாவட்ட உாிமையியல் நீதிபதி,செய்யார்	Cheyyar	செய்யார்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC04	6	TNTM08
TM4174	Judicial Magistrate Court,Cheyyar	நீதித்துறை நடுவர் நீதிமன்றம்,செய்யார்	Judicial Magistrate, Chengam	நீதித்துறை நடுவர் நீதிபதி,செய்யார்	Cheyyar	செய்யார்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC04	6	TNTM0F
TM4178	District Munsif cum Judicial Magistrate Court,Kalasapakkam	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், கலசப்பாக்கம்	District Munsif cum Judicial Magistrate, Kalasapakkam	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா், கலசப்பாக்கம்	Kalasapakkam	கலசப்பாக்கம்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC05	6	TNTM1A
TM4186	Sub Court,Polur	சார்பு நீதிமன்றம், போளூர்	Sub Judge, Polur	சார்பு நீதிபதி, போளூர்	Polur	போளூர்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC06	6	TNTM22
TM4160	District Munsif Court,Polur	மாவட்ட உாிமையியல் நீதிமன்றம்,போளூர்	District Munsif, Polur	மாவட்ட உாிமையியல் நீதிபதி,போளூர்	Polur	போளூர்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC06	6	TNTM06
TM4172	Judicial Magistrate Court,Polur	நீதித்துறை நடுவர் நீதிமன்றம்,போளூர்	Judicial Magistrate, Polur	நீதித்துறை நடுவர் நீதிபதி,போளூர்	Polur	போளூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC06	6	TNTM0D
TM4182	District Munsif cum Judicial Magistrate Court,Thandrampattu	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், தண்டராம்பட்டு	District Munsif cum Judicial Magistrate, Thandrampattu	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா், தண்டராம்பட்டு	Thandrampattu	தண்டராம்பட்டு	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC07	6	TNTM1E
TM4187	Sub Court,Vandavasi	சார்பு நீதிமன்றம், வந்தவாசி	Sub Judge, Vandavasi	சார்பு நீதிபதி, வந்தவாசி	Vandavasi	வந்தவாசி	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC08	6	TNTM23
TM4165	District Munsif Court,Vandavasi	மாவட்ட உாிமையியல் நீதிமன்றம்,வந்தவாசி	District Munsif, Vandavasi	மாவட்ட உாிமையியல் நீதிபதி,வந்தவாசி	Vandavasi	வந்தவாசி	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC09	6	TNTM16
TM4164	Judicial Magistrate Court,Vandavasi	நீதித்துறை நடுவர் நீதிமன்றம், வந்தவாசி	Judicial Magistrate, Vandavasi	நீதித்துறை நடுவர் நீதிபதி, வந்தவாசி	Vandavasi	வந்தவாசி	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNTMC09	6	TNTM15
KR2201	District Court, Karur	முதன்மை மாவட்ட நீதிமன்றம், கரூர்	District Judge	மாவட்ட நீதிபதி	Karur	கரூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC01	14	TNKR01
KR2216	Family Court, Karur	குடும்ப நல நீதிமன்றம், கரூர்	Judge, Family Court	நீதிபதி, குடும்ப நல நீதிமன்றம்	Karur	கரூர்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC01	14	TNKR0C
KR2202	Fast Track Mahila Court, Karur	விரைவு மகளிர் நீதிமன்றம், கரூர்	Additional District Judge	சார்பு அமர்வு நீதிபதி	Karur	கரூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC01	14	TNKR05
KR2203	Chief Judicial Magistrate Court, Karur.	தலைமை குற்றவியல் நீதிமன்றம், கரூர்	Chief Judicial Magistrate	தலைமை குற்றவியல் நீதிபதி	Karur	கரூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC01	14	TNKR02
KR2204	Principal Sub Court, Karur	முதன்மை சார்பு நீதிமன்றம், கரூர்	Principal Subordinate Judge	முதன்மை சார்பு நீதிபதி	Karur	கரூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC01	14	TNKR03
KR2205	Additional Sub Court, Karur	கூடுதல் சார்பு நீதிமன்றம், கரூர்	Additional Subordinate Judge	கூடுதல் சார்பு நீதிபதி	Karur	கரூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC01	14	TNKR03
KR2206	Principal District Munsif Court, Karur	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், கரூர்	Principal District Munsif, Karur	 மாவட்ட உரிமையியல் நீதிபதி	Karur	கரூர்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC01	14	TNKR04
KR2207	Additional District Munsif Court, Karur	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், கரூர்	Additional District Munsif, Karur	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	Karur	கரூர்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC01	14	TNKR04
KR2208	Judicial Magistrate No.I Court, Karur	குற்றவியல் நடுவர் நீதிமன்றம் எண் 1, கரூர்	Judicial Magistrate No.1, Karur	குற்றவியல் நடுவர் - 1	Karur	கரூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC01	14	TNKR02
KR2209	Judicial Magistrate No.II Court, Karur	குற்றவியல் நடுவர் நீதிமன்றம் எண் 2, கரூர்	Judicial Magistrate No.2, Karur	குற்றவியல் நடுவர் - 2	Karur	கரூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC01	14	TNKR02
KR2210	Fast track Court@Magistrate Level Court, Karur	குற்றவியல் நடுவர் விரைவு நீதிமன்றம், கரூர்	Judicial Magistrate, FTC Court, Karur	குற்றவியல் நடுவர், விரைவு நீதிமன்றம்	Karur	கரூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC01	14	TNKR06
SV3223	Sub Court , Manamadurai	சார்பு நீதிபதி, மானாமதுரை	Manamadurai	மானாமதுரை	Sub Judge,Manamadurai	சாா்பு நீதிபதி, மானாமதுரை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC10	23	TNSV14
KR2211	Special Court for Exclusive trial for Land Grabbing Cases, Karur	நில அபகரிப்பு சிறப்பு நீதிமன்றம், கரூர்	Special Court for Exclusive trial for Land Grabbing Court, Karur	நில அபகரிப்பு சிறப்பு நீதிமன்றம், கரூர்	Karur	கரூர்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC01	14	TNKR07
KR2218	Additional Mahila@JM Level Court, Karur	குற்றவியல் நடுவா், கூடுதல் மகளிா் நீதிமன்றம், கரூர்.	Judicial Magistrate, Additional Mahila Court	குற்றவியல் நடுவர், கூடுதல் மகளிர் நீதிமன்றம்	Karur	கரூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC04	14	TNKR10
KR2212	Sub Court, Kulithalai	சாா்பு நீதிமன்றம், குளித்தலை.	Subordinate Judge, Kulithalai	சார்பு நீதிபதி	Kulithalai	குளித்தலை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC02	14	TNKR08
KR2213	Principal District Munsif Court, Kulithalai	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், குளித்தலை	Principal District Munsif, Kulithalai	 மாவட்ட உரிமையியல் நீதிபதி, குளித்தலை	Kulithalai	குளித்தலை	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC02	14	TNKR09
KR2221	Additional District Munsif Court,Kulithalai	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், குளித்தலை	Additional District Munsif, Kulithalai	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி, குளித்தலை	Kulithalai	குளித்தலை	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC02	14	TNKR09
KR2214	Judicial Magistrate No.I Court, Kulithalai	குற்றவியல் நடுவர் நீதிமன்றம் எண் 1, குளித்தலை	Judicial Magistrate No.1, Kulithalai	குற்றவியல் நடுவர் - 1, குளித்தலை	Kulithalai	குளித்தலை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC02	14	TNKR0A
KR2215	Judicial Magistrate No.II Court, Kulithalai	குற்றவியல் நடுவர் நீதிமன்றம் எண் 2, குளித்தலை	Judicial Magistrate No.2, Kulithalai	குற்றவியல் நடுவர் - 2, குளித்தலை	Kulithalai	குளித்தலை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC02	14	TNKR0B
KR2217	District Munsif-cum-Judicial Magistrate Court, Aravakurichi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், அரவக்குறிச்சி	District Munsif cum Judicial Magistrate, Aravakurichi	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர், அரவக்குறிச்சி	Aravakurichi	அரவக்குறிச்சி	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC03	14	TNKR0D
KR2219	District Munsif-cum-Judicial Magistrate Court, Krishnarayapuram.	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், கிருஷ்ணராயபுரம்.	District Munsif cum Judicial Magistrate, Krishnarayapuram	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர், கிருஷ்ணராயபுரம்	Krishnarayapuram	கிருஷ்ணராயபுரம்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNKRC05	14	TNKR11
SV3232	District Munsif Court, Karaikudi	மாவட்ட உரிமையியல் நீதிபதி, காரைக்குடி 	Karaikudi	காரைக்குடி	District Munsif, Karaikudi	மாவட்ட உரிமையியல் நீதிபதி, காரைக்குடி	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC08	23	TNSV1A
SV3201	Principal District And Sessions Court, Sivagangai	முதன்மை மாவட்ட மற்றம் அமர்வு நிதிமன்றம், சிவகங்கை	Sivagangai	சிவகங்கை	PRINCIPAL DISTRICT JUDGE	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிபதி	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC01	23	TNSV01
SV3222	Additional District Court, Sivagangai	கூடுதல் மாவட்ட நீதிபதி, சிவகங்கை	Sivagangai	சிவகங்கை	ADDITIONAL DISTRICT JUDGE	கூடுதல் மாவட்ட நீதிபதி	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC01	23	TNSV01
SV3202	Chief Judicial Magistrate Court, Sivagangai	தலைமை குற்றவியல் நீதித்துறை நடுவர் நீதிபதி, சிவகங்கை	Sivagangai	சிவகங்கை	CHIEF JUDICIAL MAGISTRATE	தலைமை குற்றவியல் நடுவர், சிவகங்கை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC01	23	TNSV02
SV3203	Sub Court, Sivagangai	சார்பு நீதிபதி, சிவகங்கை	Sivagangai	சிவகங்கை	SUB JUDGE, SIVAGANGAI	சாா்பு நீதிபதி, சிவகங்கை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC01	23	TNSV03
SV3204	District Munsif Court, Sivagangai	மாவட்ட உரிமையியல் நீதிபதி, சிவகங்கை	Sivagangai	சிவகங்கை	DISTRICT MUNSIF,SIVAGANGAI	மாவட்ட உரிமையியல் நீதிபதி, சிவகங்கை	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC01	23	TNSV04
SV3205	Judicial Magistrate No.I Court, Sivagangai	நீதித்துறை நடுவர் நீதிபதி எண்.I, சிவகங்கை	Sivagangai	சிவகங்கை	JUDICIAL MAGISTRATE No-I, SIVAGANGAI	குற்றவியல் நடுவா் நீதிபதி எண் 1, சிவகங்கை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC01	23	TNSV02
SV3206	Judicial Magistrate No.II Court, Sivagangai	நீதித்துறை நடுவர் நீதிபதி எண்.II, சிவகங்கை	Sivagangai	சிவகங்கை	JUDICIAL MAGISTRATE No-II,  SIVAGANGAI	குற்றவியல் நடுவா் நீதிபதி எண் 2, சிவகங்கை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC01	23	TNSV02
SV3207	Fast Track Mahila-Magalir Neethi Mandram, Sivagangai	 மகளீர் விரைவு நீதிபதி	Sivagangai	சிவகங்கை	SESSIONS JUDGE, FAST TRACK MAHILA COURT, SIVAGANGAI	அமர்வு நீதிபதி,மகளிர் விரைவு நீதிபதி	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC01	23	TNSV0D
SV3233	Judicial Magistrate Court , Manamadurai	நீதித்துறை நடுவர் நீதிபதி, மானாமதுரை	Manamadurai	மானாமதுரை	Judicial Magistrate,Manamadurai	குற்றவியல் நடுவா்,மானாமதுரை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC09	23	TNSV1C
SV3208	Special Sessions Court For Sc/St (POA) Act Cases, Sivagangai	பட்டியலிட்ட வகுப்பினர் மற்றும் தாழ்த்தப்பட்ட பழங்குடியினருக்கு எதிரான வன்கொடுமை தடுப்பு சிறப்பு நீதிபதி, சிவகங்கை	Sivagangai	சிவகங்கை	SESSIONS JUDGE, SPECIAL COURT FOR EXCLUSIVE TRIAL OF CASES UNDER SC/ST (POA) ACT, SIVAGANGAI	பட்டியலிட்ட வகுப்பினர் மற்றும் தாழ்த்தப்பட்ட பழங்குடியினர்கான வன்கொடுமை தடுப்பு சிறப்பு நீதிபதி	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC01	23	TNSV0E
SV3209	Family Court, Sivagangai	குடும்ப நல நீதிபதி, சிவகங்கை	Sivagangai	சிவகங்கை	JUDGE, FAMILY COURT	நீதிபதி, குடும்பநல நீதிபதி	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC01	23	TNSV0F
SV3210	Special Court For Trial Of Cases Under Prevention Of Corruption Act	ஊழல் தடுப்பு சிறப்பு நீதிபதி, சிவகங்கை	Sivagangai	சிவகங்கை	SPECIAL JUDGE, SPECIAL COURT FOR TRIAL OF  CASES UNDER PREVENTION OF CORRUPTION ACT	சிறப்பு நீதிபதி, ஊழல் தடுப்பு சட்ட வழக்குகளுக்கான சிறப்பு நீதிபதி	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC01	23	TNSV10
SV3227	Additional Mahila Court( Judicial Magistrate Level), Sivagangai	கூடுதல் மகளீர் நீதிபதி (நீதித்துறை நடுவர் நிலை), சிவகங்கை	Sivagangai	சிவகங்கை	Judicial magistrate,additional mahila court,sivagangai	குற்றவியல் நடுவா், கூடுதல் மகளிா் நீதிபதி, சிவகங்கை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC01	23	TNSV18
SV3226	Special Court For Exclusive Trial Of Cases Under The Pocso Act, 2012, Sivagangai	பாலியல் குற்றங்களிலிருந்து குழந்தைகளை பாதுகாக்கும் வழக்கு விசாரனை முதன்னை சிறப்பு நீதிபதி, சிவகங்கை	Sivagangai	சிவகங்கை	SESSION JUDGE, SPECIAL COURT for Exclusive Trial of Cases Under POCSO Act	அமர்வு நீதிபதி,சிறார் பாலியல் வன்கொடுமை தடுப்பு சட்டம்(போக்சோ) சிறப்பு நீதிபதி	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC02	23	TNSV17
SV3211	Sub Court, Devakottai	சார்பு நீதிபதி தேவகோட்டை 	Devakottai	தேவகோட்டை	Sub Judge,Devakottai	சாா்பு நீதிபதி, தேவகோட்டை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC03	23	TNSV05
SV3212	District Munsif Court, Devakottai	மாவட்ட உரிமையியல் நீதிபதி, தேவகோட்டை 	Devakottai	தேவகோட்டை	District Munsif,Devakottai	மாவட்ட உரிமையியல் நீதிபதி, தேவகோட்டை	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC03	23	TNSV13
SV3213	Judicial Magistrate Court, Devakottai	நீதித்துறை நடுவர் நீதிபதி, தேவகோட்டை 	Devakottai	தேவகோட்டை	Judicial Magistrate,Devakottai	குற்றவியல் நடுவா், தேவகோட்டை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC03	23	TNSV07
SV3217	Principal District Munsif Cum Judicial Magistrate Court, Thiruppathur 	முதன்மை மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிபதி, திருப்பத்துார் 	Thiruppathur	திருப்பத்துார்	Principal District Munsif cum Judicial Magistrate, Thiruppathur	முதன்மை மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதிபதி திருப்பத்துாா்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC04	23	TNSV0A
SV3236	Additional District Munsif Court, Thiruppathur 	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி, திருப்பத்துார் 	Thiruppathur	திருப்பத்துார்	Additional District Munsif, Thiruppathur	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி, திருப்பத்துாா்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC04	23	TNSV0A
SV3221	District Munsif Cum Judicial Magistrate Court, Ilaiyangudi	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிபதி, இளையான்குடி 	Ilayangudi	இளையான்குடி	District Munsif Cum Judicial Magistrate,Ilayankudi	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிபதி, இளையாங்குடி	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC05	23	TNSV0C
SV3224	District Munsif Cum Judicial Magistrate Court, Thiruppuvanam 	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிபதி, திருப்புவனம் 	Thiruppuvanam	திருப்புவனம்	District Munsif Cum Judicial Magistrate, Thiruppuvanam	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிபதி, திருப்புவனம்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC06	23	TNSV15
SV3225	District Munsif Cum Judicial Magistrate Court, Singampunari 	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிபதி, சிங்கம்புணரி 	Singampunari	சிங்கம்புணரி	District Munsif Cum Judicial Magistrate,Singampunari	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிபதி, சிங்கம்புணரி	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC07	23	TNSV16
SV3220	Judicial Magistrate, Fast Track Court, Karaikudi	நீதித்துறை நடுவர், விரைவு நீதிபதி, காரைக்குடி 	Karaikudi	காரைக்குடி	Judicial Magistrate Fast Track Court, Karaikudi	குற்றவியல் நடுவர், விரைவு நீதிபதி, காரைக்குடி	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC08	23	TNSV12
SV3231	Judicial Magistrate Court, Karaikudi	நீதித்துறை நடுவர் நீதிபதி, காரைக்குடி 	Karaikudi	காரைக்குடி	Judicial Magistrate, Karaikudi	குற்றவியல் நடுவா், காரைக்குடி	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC08	23	TNSV19
SV3234	District Munsif Court , Manamadurai	மாவட்ட உரிமையியல் நீதிபதி, மானாமதுரை	Manamadurai	மானாமதுரை	Distict Munsif,Manamadurai	மாவட்ட உரிமையியல் நீதிபதி, மானாமதுரை	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNSVC09	23	TNSV08
CG5501	Principal District Court	முதன்மை மாவட்ட நீதிமன்றம்	Chengalpattu	செங்கல்பட்டு 	Principal District Judge 	முதன்மை மாவட்ட நீதிபதி 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC01	38	TNCG01
CG5502	Additional District Court	கூடுதல் மாவட்ட நீதிமன்றம்	Chengalpattu	செங்கல்பட்டு 	Additional District Judge	கூடுதல் மாவட்ட நீதிபதி 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC01	38	TNCG01
CG5503	Mahila Court	மகிளா நீதிமன்றம்	Chengalpattu	செங்கல்பட்டு 	Session Judge, Mahila Court 	அமர்வு நீதிபதி, மகிளா நீதிமன்றம் 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC01	38	TNCG02
CG5504	Family Court	குடும்ப நீதிமன்றம்	Chengalpattu	செங்கல்பட்டு 	Judge, Family Court	குடும்ப நல நீதிபதி 	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC01	38	TNCG03
CG5505	POCSO Court	போக்சோ நீதிமன்றம்	Chengalpattu	செங்கல்பட்டு 	Sessions Judge, POCSO Court 	அமர்வு நீதிபதி, போக்சோ நீதிமன்றம் 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC01	38	TNCG04
CG5506	Principal Sub Court	முதன்மை சார்பு நீதிமன்றம்	Chengalpattu	செங்கல்பட்டு 	Principal Sub Judge 	முதன்மை சார்பு நீதிபதி 	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC01	38	TNCG05
CG5507	Additional Sub Court	கூடுதல்  சார்பு நீதிமன்றம்	Chengalpattu	செங்கல்பட்டு 	Additional Sub Judge 	கூடுதல் சார்பு நீதிபதி 	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC01	38	TNCG05
CG5508	Chief Judicial Magistrate Court	தலைமை குற்றவியல் நடுவர் நீதிமன்றம்	Chengalpattu	செங்கல்பட்டு 	Chief Judicial Magistrate 	தலைமை குற்றவியல் நடுவர் நீதிபதி 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC01	38	TNCG06
CG5509	Judicial Magistrate Court No. I	நீதித்துறை நடுவர் நீதிமன்றம் எண். I	Chengalpattu	செங்கல்பட்டு 	Judicial Magistrate No.I	குற்றவியல் நடுவர் எண் I 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC01	38	TNCG06
CG5510	Judicial Magistrate Court No. II	நீதித்துறை நடுவர் நீதிமன்றம் எண். II	Chengalpattu	செங்கல்பட்டு 	Judicial Magistrate No.II 	குற்றவியல் நடுவர் எண் II 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC01	38	TNCG06
CG5511	Additional Mahila Court(Magistrate Level)	கூடுதல் மகளிர் நீதிமன்றம்(நடுவர் நிலை)	Chengalpattu	செங்கல்பட்டு 	Judicial Magistrate, Magisterial Level 	குற்றவியல் நடுவர், நடுவர் நீதிபதி நிலை 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC01	38	TNCG06
CG5512	District Munsif Court	மாவட்ட உாிமையியல் நீதிமன்றம்	Chengalpattu	செங்கல்பட்டு 	District Munsif 	மாவட்ட உரிமையியல் நீதிபதி 	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC01	38	TNCG07
CG5514	Sub Court	சார்பு நீதிமன்றம்	 Alandur	ஆலந்தூர் 	Sub Judge 	சார்பு நீதிபதி 	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC02	38	TNCG09 
CG5515	Principal District Munsif Court	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம்	 Alandur	ஆலந்தூர் 	Principal District Munsif 	முதன்மை மாவட்ட உரிமையியல் நீதிபதி 	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC02	38	TNCG0A 
CG5516	Additional District Munsif Court	கூடுதல் மாவட்ட உாிமையியல் நீதிமன்றம்	 Alandur	ஆலந்தூர் 	Additional District Munsif 	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி 	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC02	38	TNCG0A 
CG5517	Judicial Magistrate Court No. I	நீதித்துறை நடுவர் நீதிமன்றம் எண். I	 Alandur	ஆலந்தூர் 	Judicial Magistrate No. I 	குற்றவியல் நடுவர் எண் I 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC02	38	TNCG0B 
CG5518	Judicial Magistrate Court No. II	நீதித்துறை நடுவர் நீதிமன்றம் எண். II	 Alandur	ஆலந்தூர் 	Judicial Magistrate No.II 	குற்றவியல் நடுவர் எண் II 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC02	38	TNCG0B 
CG5520	Additional Mahila Court(Magistrate Level)	கூடுதல் மகளிர் நீதிமன்றம்(நடுவர் நிலை)	 Alandur	ஆலந்தூர் 	Judicial Magistrate, Additional Mahila Court 	குற்றவியல் நடுவர், கூடுதல் மகளிர் நீதிமன்றம் 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC02	38	TNCG0B 
CG5521	CUSTOMS Court	சுங்க நீதிமன்றம்	 Alandur	ஆலந்தூர் 	Judicial Magistrate, Customs Court 	குற்றவியல் நடுவர், சுங்க நீதிமன்றம் 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC02	38	TNCG0B 
CG5519	Fast Track Court(Magistrate Level)	விரைவு நீதிமன்றம்(நடுவர் நிலை)	 Alandur	ஆலந்தூர் 	Judicial Magistrate, Fast Track Court 	குற்றவியல் நடுவர், விரைவு நீதிமன்றம் 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC02	38	TNCG0C 
CG5522	Sub Court	சார்பு நீதிமன்றம்	Tamabaram	தாம்பரம் 	Sub Judge 	சார்பு நீதிபதி 	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC03	38	TNCG0D 
CG5523	District Munsif Court	மாவட்ட உாிமையியல் நீதிமன்றம்	Tamabaram	தாம்பரம் 	District Munsif 	மாவட்ட உரிமையியல் நீதிபதி 	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC03	38	TNCG0E 
CG5524	Judicial Magistrate Court No. I	நீதித்துறை நடுவர் நீதிமன்றம் எண். I	Tamabaram	தாம்பரம் 	Judicial Magistrate No. I 	குற்றவியல் நடுவர் எண் I 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC03	38	TNCG0F 
CG5525	Judicial Magistrate Court No. II	நீதித்துறை நடுவர் நீதிமன்றம் எண். II	Tamabaram	தாம்பரம் 	Judicial Magistrate No. II 	குற்றவியல் நடுவர் எண் II 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC03	38	TNCG0F 
CG5529	Sub Court	சார்பு நீதிமன்றம்	Madhurantakam	மதுராந்தகம் 	Sub Judge 	சார்பு நீதிபதி 	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC04	38	TNCG13 
CG5530	District Munsif Court	மாவட்ட உாிமையியல் நீதிமன்றம்	Madhurantakam	மதுராந்தகம் 	District Munsif 	மாவட்ட உரிமையியல் நீதிபதி 	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC04	38	TNCG14 
CG5531	Judicial Magistrate Court No. I	நீதித்துறை நடுவர் நீதிமன்றம் எண். I	Madhurantakam	மதுராந்தகம் 	Judicial Magistrate No. I 	குற்றவியல் நடுவர் எண் I 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC04	38	TNCG15 
CG5532	Judicial Magistrate Court No. II	நீதித்துறை நடுவர் நீதிமன்றம் எண். II	Madhurantakam	மதுராந்தகம் 	Judicial Magistrate No. II 	குற்றவியல் நடுவர் எண் II 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC04	38	TNCG15 
CG5528 	District Munsif cum Judicial Magistrate, Thirukalukundram	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், திருக்கழுக்குன்றம் 	Thirukalukundram	திருக்கழுக்குன்றம் 	District Munsif cum Judicial Magistrate	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC05	38	TNCG12 
CG5533 	District Munsif cum Judicial Magistrate, Cheyyur	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், செய்யூர் 	Cheyyur	செய்யூர் 	District Munsif cum Judicial Magistrate	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC06	38	TNCG16
CG5527 	District Munsif cum Judicial Magistrate, Thiruporur	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், திருப்போரூர் 	Thiruporur	திருப்போரூர் 	District Munsif cum Judicial Magistrate	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC07	38	TNCG11 
CG5526 	District Munsif cum Judicial Magistrate, Pallavaram	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், பல்லாவரம் 	Pallavaram	பல்லாவரம் 	District Munsif cum Judicial Magistrate	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC08	38	TNCG10 
CG5513 	District Munsif cum Judicial Magistrate, Sholinganallur	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், சோழிங்கநல்லூர் 	Sholinganallur	சோழிங்கநல்லூர்  	District Munsif cum Judicial Magistrate	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் 	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNCGC09	38	TNCG08 
VR4712	Additional District Court 	கூடுதல் மாவட்ட நீதிமன்றம்	Additional District Judge	கூடுதல் மாவட்ட நீதிபதி	Virudhunagar	விருதுநகர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC02	26	TNVR08
AL1001	Principal District Court	முதன்மை மாவட்ட நீதிமன்றம், 	Principal District Judge	முதன்மை மாவட்ட நீதிபதி	Ariyalur	அரியலூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC01	17	TNAL01
AL1002	Additional District Court 	கூடுதல் மாவட்ட நீதிமன்றம்	Additional District Judge	கூடுதல் மாவட்ட நீதிபதி	Ariyalur	அரியலூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC01	17	TNAL01
AL1008	Chief judicial Magistrate Court 	தலைமை குற்றவியல் நீதிமன்றம்	Chief judicial Magistrate	தலைமை குற்றவியல் நீதிமன்ற நீதிபதி	Ariyalur	அரியலூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC03	17	TNAL04
AL1003	Fast Tack Mahila Court	விரைவு மகிளா நீதிமன்றம்	Sessions Judge, (Fast Tack Mahila Court)	செஷன்ஸ் நீதிபதி, (விரைவு மகிளா நீதிமன்றம்)	Ariyalur	அரியலூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC02	17	TNAL01
AL1014	Family Court Court	குடும்பநல நீதிமன்றம்	Family Court Judge	குடும்பநல நீதிமன்ற நீதிபதி	Ariyalur	அரியலூர்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC04	17	TNAL08
AL1004	Principal Subordinate Court	முதன்மை சார்பு நீதிமன்றம்	Principal Subordinate Judge	முதன்மை சார்பு நீதிமன்ற நீதிபதி	Ariyalur	அரியலூர்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC01	17	TNAL02
AL1017	Additional Subordinate Court	கூடுதல் சார்பு நீதிமன்றம்	Additional Subordinate Judge	கூடுதல் சார்பு நீதிமன்ற நீதிபதி	Ariyalur	அரியலூர்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC02	17	TNAL02
AL1005	Principal District Munsif Court,	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம், 	Principal District Munsif Judge	முதன்மை மாவட்ட  உாிமையியல் நீதிமன்ற நீதிபதி	Ariyalur	அரியலூர்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC01	17	TNAL03
AL1006	Additional District Munsif Court	கூடுதல் மாவட்ட உாிமையியல் நீதிமன்றம், 	Additional District Munsif	கூடுதல் மாவட்ட உாிமையியல் நீதிமன்ற நீதிபதி	Ariyalur	அரியலூர்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC01	17	TNAL03
AL1007	Judicial Magistrate No.1 Court	குற்றவியல் நீதிமன்றம்,  எண் 1	Judicial Magistrate No.1 Judge	குற்றவியல் நீதிமன்றம்,  எண் 1  நீதிபதி	Ariyalur	அரியலூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC01	17	TNAL04
AL1013	Judicial Magistrate No.2 Court	குற்றவியல் நீதிமன்றம்,  எண் 2	Judicial Magistrate No.2 Judge	குற்றவியல் நீதிமன்றம்,  எண் 2 நீதிபதி	Ariyalur	அரியலூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC01	17	TNAL04
AL1019	Additional Mahila Court (JM)	கூடுதல் மகிளா நீதிமன்றம்	Additional Mahila Judge(JM)	கூடுதல் மகிளா நீதிமன்றம் நீதிபதி	Ariyalur	அரியலூர்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC01	17	TNAL04
AL1010	Special Court No.1(LAOP)	சிறப்பு நீதிமன்றம் எண்1	Special Subordinate Judge No.I	சிறப்பு நீதிமன்றம் எண்1 நீதிபதி	Jayankondam	ஜெயங்கொண்டம்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC05	17	TNAL06
AL1011	Special Court No.2(LOAP)	சிறப்பு நீதிமன்றம் எண்2	Special Subordinate Judge No.2	சிறப்பு நீதிமன்றம் எண்2 நீதிபதி	Jayankondam	ஜெயங்கொண்டம்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC05	17	TNAL06
AL1015	District Subordinate Court	மாவட்ட சார்பு நீதிமன்றம்	Subordinate Judge	மாவட்ட சார்பு நீதிமன்ற நீதிபதி	Jayankondam	ஜெயங்கொண்டம்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC05	17	TNAL0A
AL1009	Principal District Munsif Court	மாவட்ட உாிமையியல் நீதிமன்றம்	Principal  District Munsif	மாவட்ட உாிமையியல் நீதிமன்ற நீதிபதி	Jayankondam	ஜெயங்கொண்டம்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC05	17	TNAL05
AL1020	Additional District Munsif Court 	கூடுதல் மாவட்ட உாிமையியல் நீதிமன்றம்	Additional District Munsif	கூடுதல் மாவட்ட உாிமையியல் நீதிமன்ற நீதிபதி	Jayankondam	ஜெயங்கொண்டம்	f	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC05	17	TNAL05
AL1012	Judicial Magistrate No.1 Court	குற்றவியல் நீதிமன்றம்,  எண் 1	Judicial Magistrate No I	குற்றவியல் நீதிமன்றம்,  எண் 1 நீதிபதி	Jayankondam	ஜெயங்கொண்டம்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC05	17	TNAL07
AL1016	Judicial Magistrate No.2 Court	குற்றவியல் நீதிமன்றம்,  எண் 2	Judicial Magistrate No 2	குற்றவியல் நீதிமன்றம்,  எண் 2 நீதிபதி	Jayankondam	ஜெயங்கொண்டம்	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC05	17	TNAL0B
AL1018	District Munsif Cum Judicial Magistrate Court	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம்	DM-cum-Munsif Judge	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்ற நீதிபதி	Sendurai	செந்துறை	t	t	2024-05-14 11:23:52.981125+05:30	2024-05-14 11:23:52.981125+05:30	TNALC06	17	TNAL0E
DG1751	Principal District Court 	முதன்மை மாவட்ட நீதிமன்றம்	Principal District Judge	முதன்மை மாவட்ட நீதிபதி 	Dindigul	திண்டுக்கல்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG01
DG1752	Additional District Court	கூடுதல்  மாவட்ட நீதிமன்றம்	Additional District Judge	கூடுதல் மாவட்ட நீதிபதி 	Dindigul	திண்டுக்கல்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG01
DG1753	Family Court 	குடும்பநல நீதிமன்றம்	Family Judge	குடும்பநல நீதிபதி	Dindigul	திண்டுக்கல்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG02
DG1775	Fast Track Mahila Court	விரைவு மகளிர் நீதிமன்றம், 	Fast Track Mahila Judge	விரைவு மகளிர் நீதிபதி	Dindigul	திண்டுக்கல்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG14
DG1780	Special Sessions Court For Sc/St (POA) Act Cases	பட்டியலிட்ட வகுப்பினர் மற்றும் தாழ்த்தப்பட்ட பழங்குடியினருக்கு எதிரான வன்கொடுமை தடுப்பு சிறப்பு நீதிமன்றம்	Special Sessions Judge For Sc/St (POA) Act Cases	சிறப்பு அமர்வு நீதிபதி எஸ்சி/எஸ்டி (பிஓஏ) சட்டத்தின் கீழ் பதிவு செய்யப்பட்ட வழக்குகளுக்கான சிறப்பு நீதிமன்றம் திண்டுக்கல்	Dindigul	திண்டுக்கல்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG17
DG1787	Special Court For Exclusive Trail Of Cases Under Pocso Act	பாலியல் குற்றங்களிலிருந்து குழந்தைகளை பாதுகாக்கும் வழக்கு விசாரனை முதன்மை சிறப்பு நீதிமன்றம்	Sessions Judge, Pocso Court	செஷன்ஸ் நீதிபதி போக்சோ நீதிமன்றம்	Dindigul	திண்டுக்கல்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG1C
DG1754	Chief Judicial Magistrate Court 	தலைமை குற்றவியல்  நடுவர் நீதிமன்றம், திண்டுக்கல்	Chief Judicial Magistrate  	தலைமை குற்றவியல் நீதித்துறை நடுவர் 	Dindigul	திண்டுக்கல்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG03
DG1755	Principal Sub Court	முதன்மை சார்பு நீதிமன்றம்	Principal Subordinate Judge	முதன்மை சார்பு நீதிபதி	Dindigul	திண்டுக்கல்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG04
DG1756	Additional Sub Court	கூடுதல் சார்பு நீதிமன்றம்	Additional Subordinate Judge	கூடுதல் சார்பு நீதிபதி	Dindigul	திண்டுக்கல்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG04
DG1757	Special sub court for Mcop cases	மோட்டார் விபத்து வழக்குகளுக்கான சிறப்பு சார்பு நீதிமன்றம்	Special Sub Judge	சிறப்பு சார்பு நீதிபதி	Dindigul	திண்டுக்கல்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG05
DG1758	Principal District Munsif Court	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம்	Principal District Munsif  	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	Dindigul	திண்டுக்கல்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG06
DG1759	Additional District Munsif Court	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம்	Additional District Munsif	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	Dindigul	திண்டுக்கல்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG06
DG1760	Judicial Magistrate Court No – 1	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 1 	Judicial Magistrate No.1	குற்றவியல் நீதித்துறை நடுவர் எண். 1 	Dindigul	திண்டுக்கல்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG03
DG1761	Judicial Magistrate Court No – 2	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 2	Judicial Magistrate No.2	குற்றவியல் நீதித்துறை நடுவர் எண். 2	Dindigul	திண்டுக்கல்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG03
DG1762	Judicial Magistrate Court No – 3	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 3	Judicial Magistrate No.3	குற்றவியல் நீதித்துறை நடுவர் எண். 3	Dindigul	திண்டுக்கல்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG03
DG1781	Additional Mahila Court(JM level)	கூடுதல் மகளிர் நீதிமன்றம் (குற்றவியல் நீதித்துறை நடுவர்)	Judicial Magistrate, Additional Mahila Court ( JM) level	குற்றவியல் நீதித்துறை நடுவர் கூடுதல் மகளிர் நீதிமன்றம் (குற்றவியல்)	Dindigul	திண்டுக்கல்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13	TNDG03
DG1776	Additional District Court ( FTC)	கூடுதல்  மாவட்ட நீதிமன்றம் (விரைவு)	Additional District Judge (FTC)	கூடுதல் மாவட்ட நீதிபதி (விரைவு)	Palani	பழனி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC02	13	TNDG12
DG1763	Principal Sub Court	முதன்மை சார்பு நீதிமன்றம்	Principal Subordinate Judge	முதன்மை சார்பு நீதிபதி	Palani	பழனி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC02	13	TNDG07
DG1782	Additional Sub Court	கூடுதல் சார்பு நீதிமன்றம்	Additional Subordinate Judge	கூடுதல் சார்பு நீதிபதி	Palani	பழனி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC02	13	TNDG07
DG1764	District Munsif Court 	மாவட்ட உரிமையியல் நீதிமன்றம் 	District Munsif 	மாவட்ட உரிமையியல் நீதிபதி	Palani	பழனி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC02	13	TNDG08
DG1765	Judicial Magistrate Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் 	Judicial Magistrate	குற்றவியல் நீதித்துறை நடுவர்	Palani	பழனி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC02	13	TNDG09
DG1766	Fast Track Court (Magisterial Level)	விரைவு குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate, Fast Track Court ( JM) level	குற்றவியல் நீதித்துறை நடுவர்	Palani	பழனி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC02	13	TNDG0A
DG1783	Subordinate Court 	சார்பு நீதிமன்றம்	Subordinate Judge	சார்பு நீதிபதி	Oddanchathiram	ஒட்டன்சத்திரம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC03	13	TNDG19
DG1774	Judicial Magistrate Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate  	குற்றவியல் நீதித்துறை நடுவர் 	Oddanchathiram	ஒட்டன்சத்திரம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC03	13	TNDG13
DG1771	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif 	மாவட்ட உரிமையியல் நீதிபதி 	Oddanchathiram	ஒட்டன்சத்திரம்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC03	13	TNDG0F
DG1767	Subordinate Court	சார்பு நீதிமன்றம்	Subordinate Judge	சார்பு நீதிபதி	Vedasandur	வேடசந்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC04	13	TNDG0B
DG1778	Principal District Munsif Court, Vedasandur	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம்	Principal District Munsif  	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	Vedasandur	வேடசந்தூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC04	13	TNDG16
DG1768	Additional District Munsif Cum Judicial Magistrate Court, Vedasandur	கூடுதல் மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்	Additional District Munsif Cum Judicial Magistrate	கூடுதல் மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் 	Vedasandur	வேடசந்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC04	13	TNDG0C
DG1773	District Munsif – Cum – Judicial Magistrate Court, No – I	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண் - 1	District Munsif Cum Judicial Magistrate No – 1	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் எண். 1 	Kodaikanal	கொடைக்கானல்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC05	13	TNDG11
DG1784	Judicial Magistrate Court No – II, Kodaikanal	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண் - 2	Judicial Magistrate No.2	குற்றவியல் நீதித்துறை நடுவர் எண். 2	Kodaikanal	கொடைக்கானல்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC05	13	TNDG1A
DG1772	District Munsif – Cum – Judicial Magistrate Court 	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் 	District Munsif – Cum – Judicial Magistrate  	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் 	Natham	நத்தம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC06	13	TNDG10
DG1779	District Munsif – Cum – Judicial Magistrate Court	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் 	District Munsif – Cum – Judicial Magistrate	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் 	Athoor	ஆத்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC07	13	TNDG18
DG1769	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif  	மாவட்ட உரிமையியல் நீதிபதி	Nilakottai	நிலக்கோட்டை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC08	13	TNDG0D
DG1770	Judicial Magistrate Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate  	 குற்றவியல் நீதித்துறை நடுவர் 	Nilakottai	நிலக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC09	13	TNDG0E
VR4713	Principal Sub Court	முதன்மை சாா்பு நீதிமன்றம்	Sub Judge	சாா்பு  நீதிபதி	Virudhunagar	விருதுநகர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC02	26	TNVR09
VR4714	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம் 	District Munsif 	மாவட்ட உரிமையியல் நீதிபதி 	Virudhunagar	விருதுநகர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC02	26	TNVR0A
VR4715	Judicial Magistrate No-I	குற்றவியல் நீதித்துறை நடுவர் எண்-I	Judicial Magistrate No- I 	குற்றவியல் நீதித்துறை நடுவர் எண்-I	Virudhunagar	விருதுநகர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC02	26	TNVR0B
KI2252	ADDITIONAL DISTRICT COURT	கூடுதல் மாவட்ட நீதிமன்றம்	Additional District Judge	கூடுதல் மாவட்ட நீதிபதி, கிருஷ்ணகிரி	Krishnagiri	கிருஷ்ணகிரி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31	TNKI01
KI2253	CHIEF JUDICIAL MAGISTRATE	 தலைமை குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்	Chief Judicial Magistrate	தலைமை குற்றவியல் நீதித்துறை நடுவர், கிருஷ்ணகிரி	Krishnagiri	கிருஷ்ணகிரி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31	TNKI02
KI2269	JUDICIAL MAGISTRATE NO.I	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண்.I	Judicial Magistrate No. 1	குற்றவியல் நீதித்துறை நடுவர் எண்.I, கிருஷ்ணகிரி	Krishnagiri	கிருஷ்ணகிரி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31	TNKI02
KI2270	JUDICIAL MAGISTRATE NO.II	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண்.II	Judicial Magistrate No. 2	குற்றவியல் நீதித்துறை நடுவர் எண்.II, கிருஷ்ணகிரி	Krishnagiri	கிருஷ்ணகிரி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31	TNKI02
KI2277	JUDICIAL MAGISTRATE(ADDITIONAL MAHILA COURT)	குற்றவியல் நீதித்துறை நடுவர்(கூடுதல் மகளிர் நீதிபதி நீதிமன்றம்)	Judicial Magistrate (Additional Mahila Court)	குற்றவியல் நீதித்துறை நடுவர்(கூடுதல் மகளிர் நீதிபதி நீதிமன்றம்), கிருஷ்ணகிரி	Krishnagiri	கிருஷ்ணகிரி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31	TNKI02
KI2258	PRINCIPAL SUBORDINATE COURT	முதன்மை சார்பு நீதிமன்றம்	Principal Subordinate Judge	முதன்மை சார்பு நீதிபதி, கிருஷ்ணகிரி	Krishnagiri	கிருஷ்ணகிரி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31	TNKI03
KI2259	ADDITIONAL SUBORDINATE COURT	கூடுதல் சார்பு நீதிமன்றம்	Additional Subordinate Judge	கூடுதல் சார்பு நீதிபதி, கிருஷ்ணகிரி	Krishnagiri	கிருஷ்ணகிரி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31	TNKI03
KI2264	DISTRICT MUNSIF	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி, கிருஷ்ணகிரி	Krishnagiri	கிருஷ்ணகிரி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31	TNKI04
KI2256	FAST TRACK MAHILA COURT,MAHALIR NEETHI MANDRAM	விரைவு மகளிா் நீதிமன்றம்	Sessions Judge, Fast Track Mahila Court	விரைவு மகளிா் நீதிபதி, கிருஷ்ணகிரி	Krishnagiri	கிருஷ்ணகிரி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31	TNKI09
VR4716	Judicial Magistrate Court No-II	குற்றவியல் நீதித்துறை நடுவர் எண்-II	Judicial Magistrate No- II 	குற்றவியல் நீதித்துறை நடுவர் எண்-II	Virudhunagar	விருதுநகர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC02	26	TNVR0B
VR4718	Sub Court	சாா்பு நீதிமன்றம், 	Sub Judge	சாா்பு  நீதிபதி	Sivaksi	சிவகாசி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC03	26	TNVR0C
KI2251	PRINCIPAL DISTRICT COURT	முதன்மை மாவட்ட நீதிமன்றம்	Principal District Judge	முதன்மை மாவட்ட நீதிபதி, கிருஷ்ணகிரி	Krishnagiri	கிருஷ்ணகிரி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31	TNKI01
KI2254	SPECIAL DISTRICT COURT(MACT)	சிறப்பு மாவட்ட நீதிமன்றம் (மோட்டார் வாகன கோருரிமை தீர்ப்பாயம்)	Special District Judge(MACT)	சிறப்பு மாவட்ட நீதிபதி(மோட்டார் வாகன கோருரிமை தீர்ப்பாயம்), கிருஷ்ணகிரி	Krishnagiri	கிருஷ்ணகிரி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31	TNKI0A
KI2255	SPECIAL SUBORDINATE COURT(MACT)	சிறப்பு சார்பு நீதிமன்றம்(மோட்டார் வாகன கோருரிமை தீர்ப்பாயம்)	Special Subordinate Judge(MACT)	சிறப்பு சார்பு நீதிபதி(மோட்டார் வாகன கோருரிமை தீர்ப்பாயம்),கிருஷ்ணகிரி	Krishnagiri	கிருஷ்ணகிரி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31	TNKI0B
KI2275	FAMILY COURT	குடும்ப நல நீதிமன்றம்	Judge, Family Court	நீதிபதி, குடும்ப நல நீதிமன்றம், கிருஷ்ணகிரி	Krishnagiri	கிருஷ்ணகிரி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31	TNKI14
KI2260	PRINCIPAL SUBORDINATE COURT	முதன்மை சார்பு நீதிமன்றம்	 Principal Subordinate Judge	முதன்மை சார்பு நீதிபதி, ஓசூர்	Hosur	ஓசூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC02	31	TNKI05
KI2276	ADDITIONAL SUB COURT	கூடுதல் சார்பு நீதிமன்றம்	Additional Subordinate Judge	கூடுதல் சார்பு நீதிபதி, ஓசூர்	Hosur	ஓசூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC02	31	TNKI05
KI2262	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE NO.I	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண்.1	District Munsif cum Judicial Magistrate No.I	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் எண்.1, ஓசூர்	Hosur	ஓசூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC02	31	TNKI06
KI2257	ADDITIONAL DISTRICT COURT	கூடுதல் மாவட்ட நீதிமன்றம்	Additional District Judge	கூடுதல் மாவட்ட நீதிபதி, ஓசூர்	Hosur	ஓசூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC02	31	TNKI0E
KI2268	JUDICIAL MAGISTRATE,FAST TRACK COURT	குற்றவியல் நீதித்துறை நடுவர் (விரைவு நீதிமன்றம்)	Judicial Magistrate(Fast Track Court)	குற்றவியல் நீதித்துறை நடுவர் (விரைவு நீதிமன்றம்), ஓசூர்	Hosur	ஓசூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC02	31	TNKI10
KI2278	LABOUR COURT	தொழிலாளர் நல நீதிமன்றம்	Presiding Officer, Labour Court	தலைமை நீதிபதி,தொழிலாளர் நல நீதிமன்றம் , ஓசூர்	Hosur	ஓசூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC02	31	TNKI15
KI2271	JUDICIAL MAGISTRATE NO.II	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண்.2	Judicial Magistrate No. 2	குற்றவியல் நீதித்துறை நடுவர் எண்.2, ஓசூர்	Hosur	ஓசூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC03	31	TNKI0F
KI2263	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்ற	District Munsif cum Judicial Magistrate	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர், தேன்கனிகோட்டை	Denkanikottai	தேன்கனிகோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC04	31	TNKI0D
KI2274	ADDITIONAL DISTRICT MUNSIF COURT	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம்	Additional district Munsif	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி, தேன்கனிகோட்டை	Denkanikottai	தேன்கனிகோட்டை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC04	31	TNKI0D
KI2279	SUBORDINATE COURT	சார்பு நீதிமன்றம்	Subordinate Judge	சார்பு நீதிபதி, தேன்கனிகோட்டை	Denkanikottai	தேன்கனிகோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC04	31	TNKI16
KI2261	SUBORDINATE COURT	சார்பு நீதிமன்றம்	Subordinate Judge	சார்பு நீதிபதி, உத்தங்கரை	Uthangarai	ஊத்தங்கரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC05	31	TNKI11
KI2272	JUDICIAL MAGISTRATE COURT	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate	குற்றவியல் நீதித்துறை நடுவர், உத்தங்கரை	Uthangarai	ஊத்தங்கரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC05	31	TNKI12
KI2273	DISTRICT MUNSIF COURT	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி, உத்தங்கரை	Uthangarai	ஊத்தங்கரை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC05	31	TNKI13
KI2265	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம்	District Munsif cum Judicial Magistrate	கூடுதல் மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துரை நடுவர், போச்சம்பள்ளி	Pochampalli	போச்சம்பள்ளி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC06	31	TNKI07
TR4051	PRINCIPAL DISTRICT AND SESSIONS COURT	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிமன்றம்	PRINCIPAL DISTRICT AND SESSIONS JUDGE	முதன்மை மாவட்ட மற்றும் அமா்வு நீதிபதி	TIRUVALLUR	திருவள்ளூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR01
TR4054	I ADDITIONAL DISTRICT AND SESSIONS COURT	முதல் கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம்	I ADDITIONAL DISTRICT AND SESSIONS JUDGE	முதல் கூடுதல் மாவட்ட மற்றும் அமா்வு நீதிபதி	TIRUVALLUR	திருவள்ளூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR01
TR4075	JUDICIAL MAGISTRATE COURT NO.I 	குற்றவியல் நீதித்துறை நடுவா் நீதிமன்றம் எண்.1	JUDICIAL MAGISTRATE NO.I	குற்றவியல் நீதித்துறை நடுவா் எண்.1	TIRUVALLUR	திருவள்ளூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR1B
TR4076	JUDICIAL MAGISTRATE COURT NO.II	குற்றவியல் நீதித்துறை நடுவா் நீதிமன்றம் எண்.2	JUDICIAL MAGISTRATE NO.II	குற்றவியல் நீதித்துறை நடுவா் எண்.2	TIRUVALLUR	திருவள்ளூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR1B
TR4059	CHIEF JUDICIAL MAGISTRATE COURT	தலைமை குற்றவியல் நீதிமன்றம்	CHIEF JUDICIAL MAGISTRATE	தலைமை குற்றவியல் நடுவா்	TIRUVALLUR	திருவள்ளூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR1B
TR4093	ADDITIONAL MAHILA COURT	குற்றவியல் நடுவர், கூடுதல் மகளிர் நீதிமன்றம்	JUDICIAL MAGISTRATE, ADDITIONAL MAHILA COURT	குற்றவியல் நீதித்துறை நடுவா், கூடுதல் மகிளா நீதிமன்றம்	TIRUVALLUR	திருவள்ளூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR1B
TR4066	PRINCIPAL DISTRICT MUNSIF COURT	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம்	PRINCIPAL DISTRICT MUNSIF	முதன்மை மாவட்ட உாிமையியல் நீதிபதி	TIRUVALLUR	திருவள்ளூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR1E
TR4089	ADDITIONAL DISTRICT MUNSIF COURT	கூடுதல் மாவட்ட உாிமையியல் நீதிமன்றம்	ADDITIONAL DISTRICT MUNSIF	கூடுதல் மாவட்ட உாிமையியல் நீதிபதி	TIRUVALLUR	திருவள்ளூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR1E
TR4053	FAMILY COURT	குடும்பநல நீதிமன்றம்	JUDGE, FAMILY COURT	நீதிபதி, குடும்பநல நீதிமன்றம்	TIRUVALLUR	திருவள்ளூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR2D
TR4084	FAST TRACK COURT AT MAGISTERIAL LEVEL	குற்றவியல் நடுவர், விரைவு நீதிமன்றம்	JUDICIAL MAGISTRATE, FAST TRACK COURT	குற்றவியல் நடுவர், விரைவு நீதிமன்றம்	TIRUVALLUR	திருவள்ளூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR32
TR4087	SPECIAL COURT FOR LAND GRABBING CASES	சிறப்பு குற்றவியல் நடுவர் (நில அபகரிப்பு)	JUDICIAL MAGISTRATE, SPECIAL LAND GRABBING	சிறப்பு குற்றவியல் நடுவர் (நில அபகரிப்பு)	TIRUVALLUR	திருவள்ளூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR33
TR4052	MAHILA COURT	மகளிர் நீதிமன்றம்	SESSIONS JUDGE, MAGALIR NEETHI MANDRAM(FAST TRACK MAHILA COURT)	அமா்வு நீதிபதி, மகிளிர் நீதிமன்றம் (விரைவு மகிளா நீதிமன்றம்)	TIRUVALLUR	திருவள்ளூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR2C
TR4058	SPECIAL DISTRICT COURT FOR MCOP CASES	சிறப்பு மாவட்ட நீதிமன்றம், மோட்டர் வாகன தீர்ப்பாயம்	DISTRICT JUDGE, SPECIAL COURT FOR MCOP	சிறப்பு மாவட்ட நீதிபதி, மோட்டர் வாகன தீர்ப்பாயம்	TIRUVALLUR	திருவள்ளூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR2E
TR4060	SUB COURT	சாா்பு நீதிமன்றம்	SUB JUDGE	சாா்பு நீதிபதி	TIRUVALLUR	திருவள்ளூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR1C
TR4065	SPECIAL SUB COURT FOR LAOP CASES	சிறப்பு சார்பு நீதிமன்றம்,  சார்பு தீர்ப்பாயம் (நில கையகப்படுத்துதல்)	SUB JUDGE, SPECIAL COURT FOR LAOP CASES	சிறப்பு சார்பு நீதிபதி, சார்பு தீர்ப்பாயம் (நில கையகப்படுத்துதல்)	TIRUVALLUR	திருவள்ளூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR30
TR4064	SPECIAL SUB COURT FOR MCOP CASES	சிறப்பு சார்பு நீதிமன்றம். மோட்டர் வாகன உரிமை சார்பு தீர்ப்பாயம்	SUB JUDGE, SPECIAL COURT FOR MCOP CASES	சிறப்புசார்பு நீதிபதி, மோட்டர் வாகன உரிமை சார்பு தீர்ப்பாயம்	TIRUVALLUR	திருவள்ளூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1	TNTR2F
TR4055	ADDITIONAL DISTRICT AND SESSIONS COURT-II	இரண்டாம் கூடுதல் மாவட்ட மற்றும் அமா்வு நீதிமன்றம்	ADDITIONAL DISTRICT AND SESSIONS JUDGE - II	இரண்டாம் கூடுதல் மாவட்ட மற்றும் அமா்வு நீதிபதி	POONAMALLEE	பூவிருந்தவல்லி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC02	1	TNTR08
TR4056	ADDITIONAL DISTRICT AND SESSIONS COURT-III	மூன்றாம் கூடுதல் மாவட்ட மற்றும் அமா்வு நீதிமன்றம்	ADDITIONAL DISTRICT AND SESSIONS JUDGE - III	மூன்றாம் கூடுதல் மாவட்ட மற்றும் அமா்வு நீதிபதி	POONAMALLEE	பூவிருந்தவல்லி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC02	1	TNTR09
TR4061	SUB COURT	சாா்பு நீதிமன்றம்	SUBORDINATE JUDGE	சாா்பு நீதிபதி	POONAMALLEE	பூவிருந்தவல்லி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC02	1	TNTR1D
TR4077	JUDICIAL MAGISTRATE COURT NO.I	குற்றவியல்  நடுவா் நீதிமன்றம் எண்.1	JUDICIAL MAGISTRATE NO.I	குற்றவியல் நீதித்துறை நடுவா் எண்.1	POONAMALLEE	பூவிருந்தவல்லி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC02	1	TNTR25
TR4078	JUDICIAL MAGISTRATE COURT NO.II	குற்றவியல் நடுவா் நீதிமன்றம் எண்.2	JUDICIAL MAGISTRATE NO. II	குற்றவியல் நீதித்துறை நடுவா் எண்.2	POONAMALLEE	பூவிருந்தவல்லி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC02	1	TNTR26
TR4067	PRINCIPAL DISTRICT MUNSIF COURT	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம்	PRINCIPAL DISTRICT MUNSIF	முதன்மை மாவட்ட உாிமையியல் நீதிபதி	POONAMALLEE	பூவிருந்தவல்லி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC02	1	TNTR1F
TR4068	ADDITTIONAL DISTRICT MUNSIF COURT	கூடுதல் மாவட்ட உாிமையியல் நீதிமன்றம்	ADDITIONAL DISTRICT MUNSIF	கூடுதல் மாவட்ட உாிமையியல் நீதிபதி	POONAMALLEE	பூவிருந்தவல்லி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC02	1	TNTR1F
TR4085	FAST TRACK COURT AT MAGISTERIAL LEVEL	குற்றவியல் நடுவர், விரைவு நீதிமன்றம்	FAST TRACK COURT	குற்றவியல் நடுவர், விரைவு நீதிமன்றம்	POONAMALLEE	பூவிருந்தவல்லி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC03	1	TNTR34
TR4057	ADDITIONAL DISTRICT AND SESSIONS COURT IV	நான்காம் கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம்	ADDITIONAL DISTRICT AND SESSIONS JUDGE  IV	நான்காம் கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிபதி	PONNERI	பொன்னேரி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC04	1	TNTR0F
TR4062	PRINCIPAL SUB COURT	முதன்மை சாா்பு நீதிமன்றம்	PRINCIPAL SUB JUDGE	முதன்மை சார்பு நீதிபதி	PONNERI	பொன்னேரி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC04	1	TNTR10
TR4091	ADDITIONAL SUB COURT	கூடுதல் சாா்பு நீதிமன்றம்	ADDITIONAL SUB JUDGE	கூடுதல் சார்பு நீதிபதி	PONNERI	பொன்னேரி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC04	1	TNTR10
TR4069	DISTRICT MUNSIF COURT	மாவட்ட உாிமையியல் நீதிமன்றம்	DISTRICT MUNSIF	மாவட்ட உாிமையியல் நீதிபதி	PONNERI	பொன்னேரி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC05	1	TNTR20
TR4079	JUDICIAL MAGISTRATE COURT NO. I	குற்றவியல் நடுவர் நீதிமன்றம் எண்.1 	JUDICIAL MAGISTRATE NO.I	குற்றவியல் நடுவர் எண்.1	 PONNERI	பொன்னேரி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC06	1	TNTR31
TR4080	JUDICIAL MAGISTRATE COURT II	குற்றவியல்  நடுவா் நீதிமன்றம் எண்.2 	JUDICIAL MAGISTRATE NO.II	குற்றவியல் நடுவா் எண்.2	PONNERI	பொன்னேரி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC07	1	TNTR27
TR4073	DISTRICT MUNSIF COURT	மாவட்ட உாிமையியல் நீதிமன்றம்	DISTRICT MUNSIF	மாவட்ட உாிமையியல் நீதிபதி	AMBATTUR	அம்பத்தூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC08	1	TNTR22
TR4083	JUDICIAL MAGISTRATE	குற்றவியல் நடுவர் நீதிமன்றம்	JUDICIAL MAGISTRATE	குற்றவியல் நடுவர்	AMBATTUR	அம்பத்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC08	1	TNTR29
TR4086	FAST TRACK COURT AT MAGISTERIAL LEVEL	குற்றவியல் நடுவர், விரைவு நீதிமன்றம்	JUDICIAL MAGISTRATE, FAST TRACK COURT	குற்றவியல் நடுவர், விரைவு நீதிமன்றம்	AMBATTUR	அம்பத்தூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC08	1	TNTR35
TR4095	SUBORDINATE COURT	சார்பு நீதிமன்றம்	SUBORDINATE JUDGE	சார்பு நீதிபதி	AMBATTUR	அம்பத்தூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC08	1	TNTR3A
TR4070	DISTRICT MUNSIF COURT	மாவட்ட உாிமையியல் நீதிமன்றம்	DISTRICT MUNSIF	மாவட்ட உாிமையியல் நீதிபதி	TIRUTTANI	திருத்தணி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC09	1	TNTR21
TR4081	JUDICIAL MAGISTRATE COURT	குற்றவியல் நடுவர் நீதிமன்றம்	JUDICIAL MAGISTRATE	குற்றவியல் நடுவர்	TIRUTTANI	திருத்தணி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC09	1	TNTR2B
TR4063	SUB COURT	சாா்பு நீதிமன்றம்	SUB JUDGE	சார்பு நீதிபதி	TIRUTTANI	திருத்தணி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC09	1	TNTR2A
TR4090	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம்	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE,MADHAVARAM	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர்	MADHAVARAM	மாதாவரம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC10	1	TNTR37
TR4072	DISTRICT MUNSIF COURT	மாவட்ட உாிமையியல் நீதிமன்றம்	DISTRICT MUNSIF	மாவட்ட உரிமையியல் நீதிபதி	TIRUVOTTIYUR	திருவொற்றியூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC11	1	TNTR16
TR4082	JUDICIAL MAGISTRATE COURT	குற்றவியல் நடுவா் நீதிமன்றம்	JUDICIAL MAGISTRATE	குற்றவியல் நீதித்துறை நடுவா்	TIRUVOTTIYUR	திருவொற்றியூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC11	1	TNTR28
TR4092	SUBORDINATE COURT	சார்பு நீதிமன்றம்	SUBORDINATE JUDGE	சார்பு நீதிபதி	TIRUVOTTIYUR	திருவொற்றியூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC11	1	TNTR38
TR4088	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம்	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர்	GUMMIDIPOONDI	கும்மிடிப்பூண்டி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC12	1	TNTR36
TR4071	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம்	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர்	PALLIPET	பள்ளிப்பட்டு	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC13	1	TNTR18
TR4074	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம்	DISTRICT MUNSIF  CUM  JUDICIAL MAGISTRATE	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர்	UTHUKOTTAI	ஊத்துக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC14	1	TNTR19
VR4719	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம் 	District Munsif 	மாவட்ட உரிமையியல் நீதிபதி 	Sivaksi	சிவகாசி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC03	26	TNVR0D
TV4251	Principal District Court 	முதன்மை மாவட்ட நீதிமன்றம்	Principal District Judge	முதன்மை மாவட்ட நீதிபதி 	Tiruvarur	திருவாரூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC01	20	TNTV01
TV4252	Fast Track Mahila Court	விரைவு மகளிர் நீதிமன்றம், 	Additional District Judge	மாவட்ட கூடுதல் நீதிபதி	Tiruvarur	திருவாரூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC01	20	TNTV0C
TV4253	Chief Judicial Magistrate Court 	தலைமை குற்றவியல் நடுவர் நீதிமன்றம்	Chief Judicial Magistrate  	தலைமை குற்றவியல் நீதித்துறை நடுவர் 	Tiruvarur	திருவாரூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC01	20	TNTV02
TV4254	Subordinate Court 	சார்பு நீதிமன்றம்	Subordinate Judge	சார்பு நீதிபதி	Tiruvarur	திருவாரூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC01	20	TNTV03
TV4255	District Munsif Court 	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif  	மாவட்ட உரிமையியல் நீதிபதி	Tiruvarur	திருவாரூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC01	20	TNTV04
TV4256	Judicial Magistrate Court 	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate  	குற்றவியல் நீதித்துறை நடுவர் 	Tiruvarur	திருவாரூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC01	20	TNTV02
TV4268	Additional Mahila Court(JM level)	கூடுதல் மகளிர் நீதிமன்றம் (குற்றவியல் நீதித்துறை நடுவர்), திருவாரூர்	Judicial Magistrate 	குற்றவியல் நீதித்துறை நடுவர் 	Tiruvarur	திருவாரூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC02	20	TNTV13
TV4267	Family Court 	குடும்பநல நீதிமன்றம் 	 The Judge	நீதிபதி 	Mannargudi	மன்னார்குடி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC03	20	TNTV10
TV4257	Subordinate Court 	சார்பு நீதிமன்றம் 	Subordinate Judge, 	சார்பு நீதிபதி, 	Mannargudi	மன்னார்குடி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC03	20	TNTV05
TV4258	District Munsif Court 	மாவட்ட உரிமையியல் நீதிமன்றம் 	District Munsif	மாவட்ட உரிமையியல் நீதிபதி, 	Mannargudi	மன்னார்குடி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC04	20	TNTV06
TV4259	Judicial Magistrate No. I Court 	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 1 	Judicial Magistrate No. I 	குற்றவியல் நீதித்துறை நடுவர் எண். 1, 	Mannargudi	மன்னார்குடி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC05	20	TNTV07
TV4260	Judicial Magistrate No. II Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 2 	Judicial Magistrate No. II	குற்றவியல் நீதித்துறை நடுவர்  எண். 2, 	Mannargudi	மன்னார்குடி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC05	20	TNTV07
TV4271	Subordinate Court 	சார்பு நீதிமன்றம் 	Subordinate Judge	சார்பு நீதிபதி, 	Thiruthuraipoondi	திருத்துறைப்பூண்டி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC06	20	TNTV14
TV4265	District Munsif Court 	மாவட்ட உரிமையியல் நீதிமன்றம் 	District Munsif 	மாவட்ட உரிமையியல் நீதிபதி, 	Thiruthuraipoondi	திருத்துறைப்பூண்டி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC06	20	TNTV0A
TV4264	Fast Track Court(Judicial Magistrate Level) 	விரைவு நீதிமன்றம் 	Judicial Magistrate  	குற்றவியல் நீதித்துறை நடுவர் 	Thiruthuraipoondi	திருத்துறைப்பூண்டி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC06	20	TNTV0D
TV4266	Judicial Magistrate Court 	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate  	குற்றவியல் நீதித்துறை நடுவர் 	Thiruthuraipoondi	திருத்துறைப்பூண்டி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC06	20	TNTV0B
TV4262	District Munsif – Cum – Judicial Magistrate Court 	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் 	District Munsif – Cum – Judicial Magistrate  	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் 	Needamangalam	நீடாமங்கலம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC07	20	TNTV0F
TV4261	District Munsif – Cum – Judicial Magistrate Court	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் 	District Munsif – Cum – Judicial Magistrate	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் 	Nannilam	நன்னிலம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC08	20	TNTV08
TV4263	District Munsif – Cum – Judicial Magistrate Court 	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்	District Munsif – Cum – Judicial Magistrate  	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் 	Valangaiman	 வலங்கைமான்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC09	20	TNTV09
TV4272	District Munsif – Cum – Judicial Magistrate Court 	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் 	District Munsif – Cum – Judicial Magistrate  	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் 	Kodavasal	குடவாசல்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC10	20	TNTV15
VR4720	Judicial Magistrate No-I	குற்றவியல் நீதித்துறை நடுவர் எண்-I	Judicial Magistrate No- I 	குற்றவியல் நீதித்துறை நடுவர் எண்-I	Sivaksi	சிவகாசி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC03	26	TNVR0E
TJ3301	PRINCIPAL DISTRICT COURT, THANJAVUR	முதன்மை மாவட்ட நீதிமன்றம், தஞ்சாவூர்	Principal District Judge	முதன்மை மாவட்ட நீதிபதி	Thanjavur	தஞ்சாவூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ01
PD2868	Additional Sub Court, Pudukkottai	கூடுதல்  சாா்பு நீதிமன்றம், புதுக்கோட்டை	Additional Sub Judge	கூடுதல்  சாா்பு நீதிபதி	Pudukkottai 	புதுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22	TNPD0G
TJ3302	SPECIAL COURT UNDER EC CASES, THANJAVUR	இன்றியமயா பண்டங்கள் சட்டதிற்கான சிறப்பு நீதிமன்றம், தஞ்சாவூர்	Additional District Judge 	கூடுதல் மாவட்ட நீதிபதி	Thanjavur	தஞ்சாவூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ01
TJ3303	II ADDITIONAL DISTRICT COURT, THANJAVUR	இரண்டாவது கூடுதல் மாவட்ட நீதிமன்றம்(விரைவு நீதிமன்றம்), தஞ்சாவூர்	II Additional District Judge	இரண்டாவது கூடுதல் மாவட்ட நீதிபதி	Thanjavur	தஞ்சாவூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ01
TJ3310	FAST TRACK MAHILA COURT, THANJAVUR	மகளீர் நீதிமன்றம்(மகளீர் விரைவு நீதிமன்றம்), தஞ்சாவூர்	Sessions Judge	மகிளா நீதிபதி	Thanjavur	தஞ்சாவூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ01
TJ3304	PRINCIPAL SUB COURT, THANJAVUR	முதன்மை சார்பு நீதிமன்றம் தஞ்சாவூர்	Principal Sub Judge	முதன்மை சார்பு நீதிபதி	Thanjavur	தஞ்சாவூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ03
TJ3305	ADDITIONAL SUB COURT, THANJAVUR	கூடுதல் சார்பு நீதிமன்றம் தஞ்சாவூர்	Additional Sub Judge	கூடுதல் சார்பு நீதிபதி	Thanjavur	தஞ்சாவூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ03
TJ3306	PRINCIPAL DISTRICT MUNSIF COURT, THANJAVUR	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், தஞ்சாவூர்	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	Thanjavur	தஞ்சாவூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ21
TJ3339	ADDITIONAL DISTRICT MUNSIF COURT, THANJAVUR	கூடுதல் முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், தஞ்சாவூர்	Additional District Munsif	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	Thanjavur	தஞ்சாவூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ21
TJ3307	JUDICIAL MAGISTRATE COURT NO.1, THANJAVUR	குற்றவியல் நடுவர் நீதிமன்றம் எண் 1, தஞ்சாவூர்	Judicial Magistrate No. I	குற்றவியல் நீதித்துறை நடுவர் நெ.1	Thanjavur	தஞ்சாவூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ05
TJ3308	JUDICIAL MAGISTRATE COURT NO.2, THANJAVUR	குற்றவியல் நடுவர் நீதிமன்றம் எண் 2, தஞ்சாவூர்	Judicial Magistrate No.II	குற்றவியல் நீதித்துறை நடுவர் நெ.2	Thanjavur	தஞ்சாவூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ05
TJ3309	FAST TRACK COURT JUDICIAL MAGISTRATE LEVEL, THANJAVUR	விரைவு நீதிமன்றம்	Fast Track Judicial Magistrate 	விரைவு நீதிமன்ற நீதிபதி	Thanjavur	தஞ்சாவூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ22
TJ3311	SPL DISTRICT COURT MCOP TRIPUNAL ,THANJAVUR	சிறப்பு மாவட்ட நீதிமன்றம் மோட்டார் வாகன விபத்து கோருரிமை தீர்ப்பாயம். தஞ்சாவூர்	Special District Judge, To deal with MCOP cases	சிறப்பு மாவட்ட நீதிபதி மோட்டார் வாகன விபத்து கோருரிமை தீர்ப்பாயம்	Thanjavur	தஞ்சாவூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ07
TJ3312	SPECIAL SUB COURT MCOP TRIPUNAL COURT,THANJAVUR	சிறப்பு சார்பு நீதிமன்ற்ம் (மோட்டார் வாகன விபத்து இழப்பீடு கோருரிமை தீர்ப்பாயம், தஞ்சாவூர்	Special Sub Judge, To deal with MCOP cases	சிறப்பு மாவட்ட நீதிபதி மோட்டார் வாகன விபத்து கோருரிமை தீர்ப்பாயம்	Thanjavur	தஞ்சாவூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ08
TJ3313	I ADD DISTRICT COURT PCR, THANJAVUR	முதலாவது கூடுதல் மாவட்ட நீதிமன்றம்(கு உ பா), தஞ்சாவூர்	I Additional District Judge (PCR)	முதலாவது கூடுதல் மாவட்ட நீதிபதி	Thanjavur	தஞ்சாவூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ09
TJ3314	JUDICIAL MAGISTRATE COURT NO.3, THANJAVUR	நீதித்துறை நடுவர் நீதிமன்றம் எண் 3, தஞ்சாவூர்.	Judicial Magistrate No. III	குற்றவியல் நீதித்துறை நடுவர் நெ.3	Thanjavur	தஞ்சாவூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ0A
TJ3337	POCSO COURT, THANJAVUR	போக்ஸோ சட்டத்தின் கீழ் உள்ள வழக்குகளின் பிரத்தியேக விசாரணை சிறப்பு நீதிமன்றம், தஞ்சாவூர்	Special Courts in the cadre of District Judge for exclusive trial of cases under POCSO Act	சிறப்பு போக்சோ நீதிபதி	Thanjavur	தஞ்சாவூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ29
TJ3336	FAMILY COURT, THANJAVUR	குடும்ப நல நீதிமன்றம், தஞ்சாவூர்	Family Judge	குடும்ப நல  நீதிபதி	Thanjavur	தஞ்சாவூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ2A
TJ3338	ADDITIONAL MAHILA COURT, JUDICIAL MAGISTRATE LEVEL, THANJAVUR	கூடுதல் மகிளா நீதித்துறை நடுவர் நீதிமன்றம், தஞ்சாவூர்	Additional Mahila Judge FTC	கூடுதல் மகிளா நீதிபதி	Thanjavur	தஞ்சாவூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	21	TNTJ2B
TJ3334	LABOUR COURT, KUMBAKONAM	தொழிலாளர் நீதிமன்றம், கும்பகோணம்	Additional District Judge	கூடுதல் மாவட்ட நீதிபதி	Kumbakonam	கும்பகோணம்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	21	TNTJ20
TJ3324	ADDITIONAL DISTRICT COURT, FTC, KUMBAKONAM	கூடுதல் மாவட்ட நீதிமன்றம் (விரைவு நீதிமன்றம்), கும்பகோணம்	Additional District Fast Track Judge	கூடுதல் மாவட்ட விரைவு நீதிபதி 	Kumbakonam	கும்பகோணம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	21	TNTJ17
TJ3325	CHIEF JUDICIAL MAGISTRATE COURT, KUMBAKONAM	தலைமை குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் தஞ்சாவூர் இருப்பு கும்பகோணம்	Chief Judicial Magistrate	தலைமை குற்றவியல் நீதிபதி	Kumbakonam	கும்பகோணம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	21	TNTJ18
TJ3331	JUDICIAL MAGISTRATE COURT NO.1, KUMBAKONAM	குற்றவியல் நடுவர் நீதிமன்றம் எண் 1, கும்பகோணம்	Judicial Magistrate No. I	குற்றவியல் நீதித்துறை நடுவர் நெ.1	Kumbakonam	கும்பகோணம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	21	TNTJ18
TJ3332	JUDICIAL MAGISTRATE COURT NO.2, KUMBAKONAM	குற்றவியல் நடுவர் நீதிமன்றம் எண் 2, கும்பகோணம்	Judicial Magistrate No.II	குற்றவியல் நீதித்துறை நடுவர் நெ.2	Kumbakonam	கும்பகோணம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	21	TNTJ18
TJ3326	ADD CHIEF JUDICIAL MAGISTRATE COURT, KUMBAKONAM	கூடுதல் தலைமை குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் கும்பகோணம்	Additional Chief Judicial Magistrate	கூடுதல் மாவட்ட குற்றவியல் நீதிபதி	Kumbakonam	கும்பகோணம்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	21	TNTJ19
TJ3327	PRINCIPAL SUB COURT, KUMBAKONAM	\N	Principal Sub Judge	முதன்மை சார்பு நீதிபதி	Kumbakonam	கும்பகோணம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	21	TNTJ1A
TJ3333	ADDITIONAL SUB COURT, KUMBAKONAM	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், கும்பகோணம்	Additional Sub Judge	கூடுதல் சார்பு நீதிபதி	Kumbakonam	கும்பகோணம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	21	TNTJ1A
TJ3328	PRINCIPAL DISTRICT MUNSIF COURT, KUMBAKONAM	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், கும்பகோணம்	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல்  நீதிபதி	Kumbakonam	கும்பகோணம்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	21	TNTJ1B
TJ3330	ADDITIONAL DISTRICT MUNSIF COURT, KUMBAKONAM	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், கும்பகோணம்	Additional District Munsif	கூடுதல் மாவட்ட உரிமையியல் முதன்மை நீதிபதி	Kumbakonam	கும்பகோணம்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	21	TNTJ1B
TJ3317	III ADDITIONAL DISTRICT COURT, PATTUKOTTAI	மூன்றாவது கூடுதல் மாவட்ட நீதிமன்றம், பட்டுக்கோட்டை	III Additional District Judge	மூன்றாவது கூடுதல் மாவட்ட நீதிபதி	Pattukottai	பட்டுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC03	21	TNTJ0E
TJ3318	SUB COURT, PATTUKOTTAI	சார்பு நீதிமன்றம் பட்டுக்கோட்டை	Sub Judge	சார்பு நீதிபதி	Pattukottai	பட்டுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC03	21	TNTJ23
TJ3319	DISTRICT MUNSIF COURT, PATTUKOTTAI	முதன்மை சார்பு நீதிமன்றம் பட்டுக்கோட்டை	District Munsif 	மாவட்ட உரிமையியல் நீதிபதி	Pattukottai	பட்டுக்கோட்டை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC03	21	TNTJ10
TJ3320	JUDICIAL MAGISTRATE COURT, PATTUKOTTAI	நீதித்துறை நடுவர் நீதிமன்றம், பட்டுக்கோட்டை.	Judicial Magistrate  	குற்றவியல் நீதித்துறை நடுவர் 	Pattukottai	பட்டுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC03	21	TNTJ11
TJ3321	JUDICIAL MAGISTRATE FAST TRACK COURT, PATTUKOTTAI	விரைவு நீதிமன்றம்	Judicial Magistrate Fast Track	குற்றவியல் நீதித்துறை நடுவர் விரைவு நீதிபதி	Pattukottai	பட்டுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC03	21	TNTJ12
TJ3322	DISTRICT MUNSIF COURT, THIRUVAIYARU	மாவட்ட உரிமையியல் நீதிமன்றம் திருவையாறு	District Munsif 	முதன்மை மாவட்ட உரிமையியல்  நீதிபதி	Thiruvaiyaru	திருவையாறு	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC04	21	TNTJ15
TJ3323	JUDICIAL MAGISTRATE COURT, THIRUVAIYARU	குற்றவியல் நடுவர் நீதிமன்றம், திருவையாறு	Judicial Magistrate  	குற்றவியல் நீதித்துறை நடுவர் 	Thiruvaiyaru	திருவையாறு	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC04	21	TNTJ16
TJ3315	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT, PAPANASAM	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம்,  பாபநாசம்	District Munsif cum Judicial Magistrate  	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர்	Papanasam	பாபநாசம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC05	21	TNTJ26
TJ3316	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT, ORATHANADU	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், ஒரத்தநாடு	District Munsif cum Judicial Magistrate  	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர்	Orathanadu	ஒரத்தநாடு	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC06	21	TNTJ24
TJ3335	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT, THIRUVIDAIMARUTHUR	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம்,  திருவிடைமருதூர்	District Munsif cum Judicial Magistrate  	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர்	Thiruvidaimaruthur	திருவிடைமருதூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC07	21	TNTJ27
PD2867	Judicial Magistrate – 2,  Pudukottai	குற்றவியல் நடுவா் நீதிமன்றம் எண் - 2, புதுக்கோட்டை	Judicial Magistrate 2	குற்றவியல் நடுவா் நீதிபதி- 1	Pudukkottai 	புதுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22	TNPD0F
TJ3340	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT, PERAVURANI	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், பேராவூரணி	District Munsif cum Judicial Magistrate  	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர்	Peravurani	பேராவூரணி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC08	21	TNTJ2C
VR4726	Judicial Magistrate Court No-II	குற்றவியல் நீதித்துறை நடுவர் எண்-II	Judicial Magistrate No- II 	குற்றவியல் நீதித்துறை நடுவர் எண்-II	Sivaksi	சிவகாசி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC03	26	TNVR17
VR4722	Sub Court 	சாா்பு நீதிமன்றம், 	Sub Judge	சாா்பு  நீதிபதி	Aruppukottai	அருப்புக்கோட்டை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC04	26	TNVR13
VR4723	Principal District Munsif Court	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம் 	Principal District Munsif 	முதன்மை  மாவட்ட உரிமையியல் நீதிபதி 	Aruppukottai	அருப்புக்கோட்டை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC04	26	TNVR14
VR4724	Additional District Munsif Court	கூடுதல் முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம் 	Additional District Munsif 	கூடுதல் முதன்மை  மாவட்ட உரிமையியல் நீதிபதி 	Aruppukottai	அருப்புக்கோட்டை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC04	26	TNVR14
VR4725	Judicial Magistrate Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் 	Judicial Magistrate	குற்றவியல் நீதித்துறை நடுவர் 	Aruppukottai	அருப்புக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC04	26	TNVR15
VR4733	Sub Court	சாா்பு நீதிமன்றம்	Sub Judge	சாா்பு  நீதிபதி	Sattur	சாத்தூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC05	26	TNVR1E
VR4707	District Munsif Cum Judicial Magistrate No-I Court	மாவட்ட உரிமையியல்  மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண்-1	District Munsif Cum Judicial Magistrate No-I	மாவட்ட உரிமையியல் நீதிபதி மற்றும் குற்றவியல் நீதித்துறை நடுவர் எண்-1	Sattur	சாத்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC05	26	TNVR07
VR4708	Judicial Magistrate Court No-II	குற்றவியல் நீதித்துறை நடுவர் எண்-II	Judicial Magistrate No- II 	குற்றவியல் நீதித்துறை நடுவர் எண்-II	Sattur	சாத்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC05	26	TNVR06
VR4721	District Munsif Court 	மாவட்ட உரிமையியல் நீதிமன்றம், 	District Munsif 	மாவட்ட உரிமையியல் நீதிபதி 	Rajapalayam	ராஜபாளையம்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC06	26	TNVR1B
VR4730	Judicial Magistrate Court	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் 	Judicial Magistrate	குற்றவியல் நீதித்துறை நடுவர் 	Rajapalayam	ராஜபாளையம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC06	26	TNVR0F
VR4734	District Munsif Cum Judicial Magistrate Court, 	மாவட்ட உரிமையியல்  மற்றும் குற்றவியல் நீதித்துறை நடுவர்  நீதிமன்றம்	Judicial Magistrate	குற்றவியல் நீதித்துறை நடுவர் 	Thiruchuli	திருச்சுழி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC07	26	TNVR20
PD2851	Principal and session District court, Pudukkottai 	முதன்மை மற்றும் அமர்வு மாவட்ட நீதிமன்றம், புதுக்கோட்டை	Principal and session District Judge	முதன்மை மற்றும் அமர்வு மாவட்ட நீதிபதி	Pudukkottai 	புதுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22	TNPD01
PD2853	Additional District and Sessions Court, Pudukottai	கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம், புதுக்கோட்டை	Additional District and Sessions Judge	கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிபதி	Pudukkottai 	புதுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22	TNPD01
PD2852	Additional District Court, Special Court for Essential Commodities and Narcotics Prevention Court, Pudukottai	கூடுதல் மாவட்டநீதிமன்றம், அத்தியாவசிய பண்டங்கள் மற்றும் போதை பொருள் தடுப்பு சிறப்பு நீதிமன்றம், புதுக்கோட்டை	Additional District Judge, Special Court for Essential Commodities and Narcotics Prevention Judge	கூடுதல் மாவட்ட நீதிபதி  அத்தியாவசிய பண்டங்கள் மற்றும் போதை பொருள் தடுப்பு சிறப்பு நீதிபதி	Pudukkottai 	புதுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22	TNPD01
PD2855	Chief Judicial Magistrate Court, Pudukottai	தலைமை குற்றவியல் நீதிமன்றம், புதுக்கோட்டை	Chief Judicial Magistrate Judge	தலைமை குற்றவியல் நீதிபதி	Pudukkottai 	புதுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22	TNPD02
PD2858	Judicial Magistrate – 1,  Pudukottai	குற்றவியல் நடுவா் நீதிமன்றம் எண் - 1, புதுக்கோட்டை	Judicial Magistrate – 1	குற்றவியல் நடுவா் நீதிபதி- 1	Pudukkottai 	புதுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22	TNPD02
PD2856	Principal Sub Court, Pudukkottai	முதன்மை சாா்பு நீதிமன்றம், புதுக்கோட்டை	Principal Sub Judge	முதன்மை சாா்பு நீதிபதி	Pudukkottai 	புதுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22	TNPD03
PD2857	District Munsif Court, Pudukkottai	மாவட்ட உாிமையியல்  நீதிமன்றம்,	District Munsif	மாவட்ட உாிமையியல்  நீதிபதி	Pudukkottai 	புதுக்கோட்டை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22	TNPD04
PD2871	Special Sessions Court, Adi Dravidian and Tribal Atrocities Prevention Special Court,  Pudukkottai	சிறப்பு அமர்வு நீதிமன்றம்,  ஆதிதிராவிடர் மற்றும் பழங்குடியினர் வன்கொடுமை தடுப்பு சிறப்பு நீதிமன்றம், புதுக்கோட்டை	Special Sessions Judge, Adi Dravidian and Tribal Atrocities Prevention Special Judge	சிறப்பு அமர்வு நீதிபதி,  ஆதி திராவிடர் மற்றும் பழங்குடியினர் வன்கொடுமை தடுப்பு சிறப்பு நீதிபதி	Pudukkottai 	புதுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22	TNPD13
PD2872	Additional Mahila Court, Pudukkottai	கூடுதல் மகிளா நீதிமன்றம், புதுக்கோட்டை	Additional Mahila Judge	கூடுதல் மகிளா நீதிபதி	Pudukkottai 	புதுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22	TNPD14
PD2873	Family Court, Pudukkottai	குடும்பநல நீதிமன்றம், புதுக்கோட்டை	Family Judge	குடும்பநல நீதிபதி	Pudukkottai 	புதுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22	TNPD16
PD2854	Mahila Court, Pudukkottai	மகளிர் நீதிமன்றம்,  புதுக்கோட்டை	Mahila Judge	 மகிளா நீதிபதி	Pudukkottai 	புதுக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC02	22	TNPD07
PD2862	District Munsif Court, Aranthangi	மாவட்ட உாிமையியல் நீதிமன்றம், அறந்தாங்கி	District Munsif	மாவட்ட உாிமையியல் நீதிபதி	Aranthangi	 அறந்தாங்கி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC03	22	TNPD08
PD2863	Judicial Magistrate Court,  Aranthangi	குற்றவியல் நடுவா் நீதிமன்றம், அறந்தாங்கி	Judicial Magistrate 	குற்றவியல் நீதிபதி	Aranthangi	 அறந்தாங்கி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC03	22	TNPD09
PD2866	Sub Court,  Aranthangi	சாா்பு நீதிமன்றம், அறந்தாங்கி	Sub Judge	சாா்பு நீதிபதி	Aranthangi	 அறந்தாங்கி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC03	22	TNPD0D
PD2864	District Munsif Court, Keeranur 	மாவட்ட உாிமையியல் நீதிமன்றம், கீரனூர்	District Munsif 	மாவட்ட உாிமையியல் நீதிபதி	 Keeranur 	 கீரனூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC04	22	TNPD0B
PD2874	Sub Court, Keeranur 	சாா்பு நீதிமன்றம், கீரனூர்	Sub Court, Keeranur 	சாா்பு நீதிபதி	 Keeranur 	 கீரனூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC04	22	TNPD17
MD2363	CHIEF JUDICIAL MAGISTRATE	தலைமை குற்றவியல் நீதிமன்றம் 	CHIEF JUDICIAL MAGISTRATE	தலைமை குற்றவியல்  நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD07
PD2865	Judicial Magistrate Court,  Keeranur 	குற்றவியல் நடுவா் நீதிமன்றம், கீரனூர்	Judicial Magistrate 	குற்றவியல் நீதிபதி	 Keeranur 	 கீரனூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC05	22	TNPD0C
PD2861	District Munsif cum Judicial Magistrate \nCourt, Thirumayam	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், திருமயம்	District Munsif cum Judicial \nMagistrate 	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நீதிபதி	Thirumayam	திருமயம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC06	22	TNPD0A
PD2880	Sub Court, Thirumayam	சாா்பு நீதிமன்றம், திருமயம்	Sub Judge	சாா்பு நீதிபதி	Thirumayam	திருமயம்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC06	22	TNPD19
PD2870	District Munsif cum Judicial Magistrate \nCourt, Illuppur	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், இலுப்பூர்	District Munsif cum Judicial \nMagistrate 	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நீதிபதி	Illuppur	இலுப்பூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC07	22	TNPD12
PD2860	District Munsif cum Judicial Magistrate \nCourt, Alangudi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், ஆலங்குடி	District Munsif cum Judicial \nMagistrate 	மாவட்ட உாிமையியல் மற்றும் குற்றவியல்  நீதிபதி	Alangudi	ஆலங்குடி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC08	22	TNPD06
PD2869	District Munsif cum Judicial Magistrate \nCourt, Gandharvakottai	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், கந்தர்வக்கோட்டை	District Munsif cum Judicial \nMagistrate 	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நீதிபதி	Gandharvakottai	கந்தர்வக்கோட்டை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC09	22	TNPD11
PD2878	District Munsif cum Judicial Magistrate \nCourt, Ponnamaravathy	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், பொன்னமராவதி	District Munsif cum Judicial\n Magistrate 	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நீதிபதி	Ponnamaravathy	பொன்னமராவதி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC10	22	TNPD1A
PD2879	District Munsif cum Judicial Magistrate \nCourt, Karambakudim	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், கறம்பக்குடி	District Munsif cum Judicial \nMagistrate 	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நீதிபதி	Karambakudi	கறம்பக்குடி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC11	22	TNPD1B
PD2881	District Munsif cum Judicial Magistrate \nCourt, Manamelkudi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், மணமேல்குடி	District Munsif cum Judicial \nMagistrate 	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நீதிபதி	Manamelkudi	மணமேல்குடி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC12	22	TNPD1C
PD2883	District Munsif cum Judicial Magistrate \nCourt, Viralimalai	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், விராலிமலை	District Munsif cum Judicial\n Magistrate 	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நீதிபதி	Viralimalai	விராலிமலை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC13	22	TNPD1E
PD2882	District Munsif cum Judicial Magistrate \nCourt, Aavudaiyarkovil	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், ஆவுடையார்கோவில்	District Munsif cum Judicial \nMagistrate 	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நீதிபதி	Aavudaiyarkovil	ஆவுடையார்கோவில்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC14	22	TNPD1D
MD2351	PRINCIPAL DISTRICT COURT	முதன்மை மாவட்ட நீதிமன்றம்	PRINCIPAL DISTRICT JUDGE 	முதன்மை மாவட்ட அமர்வு நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD01
MD2352	I ADDITIONAL DISTRICT COURT	முதலாவது கூடுதல் மாவட்ட நீதிமன்றம் நீதிமன்றம்	I ADDITIONAL DISTRICT JUDGE	முதலாவது கூடுதல் மாவட்ட அமர்வு நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD01
MD2364	ADDITIONAL CHIEF JUDICIAL MAGISTRATE	கூடுதல் தலைமை குற்றவியல் நீதிமன்றம்	ADDITIONAL CHIEF JUDICIAL MAGISTRATE	கூடுதல் தலைமை குற்றவியல் நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD07
MD2357	SPECIAL JUDGE FOR COMMUNUAL CLASH CASES	மாவட்ட மற்றும் அமர்வு நீதிபதி, வகுப்புவாத மோதல்கள் தொடர்பான வழக்குகளின் விசாரணைக்கு சிறப்பு மாவட்ட நீதிமன்றம், மதுரை	SPECIAL JUDGE FOR COMMUNUAL CLASH JUDGE	மாவட்ட மற்றும் அமர்வு நீதிபதி, வகுப்புவாத மோதல்கள் தொடர்பான வழக்குகளின் விசாரணைக்கு சிறப்பு மாவட்ட நீதிமன்ற நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD01
MD2359	SESSIONS JUDGE, MAHILA COURT	அமர்வு நீதிபதி, மகளிர் நீதிமன்றம்	SESSIONS JUDGE, MAHILA COURT	அமர்வு நீதிபதி, மகளிர் நீதிமன்றம்	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD01
MD2360	IV ADDITIONAL DISTRICT COURT 	\nநான்காவது கூடுதல் மாவட்ட நீதிமன்றம்\n	IV ADDITIONAL DISTRICT JUDGE	நான்காவது கூடுதல் மாவட்ட அமர்வு  நீதிபதி 	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD01
MD2361	V ADDITIONAL DISTRICT COURT	ஐந்தாவது கூடுதல் மாவட்ட நீதிமன்றம்	V ADDITIONAL DISTRICT JUDGE	ஐந்தாவது கூடுதல் மாவட்ட அமர்வு நீதிபதி 	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD01
MD2362	VI ADDITIONAL DISTRICT COURT 	ஆறாவது கூடுதல் மாவட்ட நீதிமன்றம்	VI ADDITIONAL DISTRICT JUDGE	ஆறாவது கூடுதல் மாவட்ட அமர்வு நீதிபதி 	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD01
MD2354	III ADDITIONAL DISTRICT COURT FOR PCR	மூன்றாவது கூடுதல் மாவட்ட நீதிமன்றம்	III ADDITIONAL DISTRICT COURT FOR JUDGE	மூன்றாவது கூடுதல் மாவட்ட அமர்வு நீதிபதி 	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD03
MD2355	PRESIDING OFFICER, LABOUR COURT	தலைமை அதிகாரி,தொழிலாளர் நீதிமன்றம்	PRESIDING OFFICER, LABOUR JUDGE	தலைமை அதிகாரி,தொழிலாளர்  நீதிமன்ற நீதிபதி 	MADURAI	மதுரை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD04
MD2380	I ADDITIONAL NDPS COURT	1 வது என்டிபிஎஸ் சட்ட வழக்குகளுக்கான கூடுதல் சிறப்பு  நீதிமன்றம்	I ADDITIONAL NDPS JUDGE	1 வது என்டிபிஎஸ் சட்ட வழக்குகளுக்கான கூடுதல் சிறப்பு நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD05
MD2381	II ADDITIONAL NDPS COURT	2 வது என்டிபிஎஸ் சட்ட வழக்குகளுக்கான கூடுதல் சிறப்பு நீதிமன்றம் 	II ADDITIONAL NDPS JUDGE	2 வது என்டிபிஎஸ் சட்ட வழக்குகளுக்கான கூடுதல் சிறப்பு நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD05
MD2406	SPECIAL COURT FOR EXCLUSIVE TRAIL OF CASES UNDER POCSO ACT, MADURAI	போக்சோ சட்டத்தின் கீழான வழக்குகளுக்கான சிறப்பு நீதிமன்றம்	SPECIAL COURT FOR EXCLUSIVE TRAIL OF CASES UNDER POCSO ACT, JUDGE	போக்சோ சட்டத்தின் கீழான வழக்குகளுக்கான சிறப்பு நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD25
MD2382	SPECIAL DISTRICT COURT FOR MCOP CASES	சிறப்பு மாவட்ட நீதிமன்றம், மோட்டார் வாகன விபத்து காப்பீட்டு வழக்குகள் 	SPECIAL DISTRICT COURT FOR MCOP JUDGE	சிறப்பு மாவட்ட நீதிமன்றம், மோட்டார் வாகன விபத்து காப்பீட்டு வழக்குகளுக்கான நீதிபதி	MADURAI	மதுரை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD0D
MD2365	PRINCIPAL SUB COURT	முதன்மை சார்பு நீதிமன்றம்	PRINCIPAL SUB JUDGE	முதன்மை சார்பு நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD08
MD2366	I ADDITIONAL SUB COURT	முதலாவது கூடுதல் சார்பு நீதிமன்றம்	I ADDITIONAL SUB JUDGE	முதலாவது கூடுதல் சார்பு  நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD08
MD2367	II ADDITIONAL SUB COURT	இரண்டாவது கூடுதல் சார்பு நீதிமன்றம்	II ADDITIONAL SUB JUDGE	இரண்டாவது கூடுதல் சார்பு நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD08
MD2368	III ADDITIONAL SUB COURT	 மூன்றாவது கூடுதல் சார்பு நீதிமன்றம்	III ADDITIONAL SUB JUDGE	மூன்றாவது கூடுதல் சார்பு நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD08
MD2369	IV ADDITIONAL SUB COURT 	நான்காவது  கூடுதல் சார்பு நீதிமன்றம்	IV ADDITIONAL SUB JUDGE	நான்காவது  கூடுதல் சார்பு நீதிபதி	MADURAI	மதுரை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD08
MD2353	II ADDITIONAL DISTRICT COURT FOR CBI CASES	இரண்டாவது கூடுதல் மாவட்ட  நீதிமன்றம்	II ADDITIONAL DISTRICT COURT FOR CBI JUDGE	இரண்டாவது கூடுதல் மாவட்ட  நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD02
MD2397	SPECIAL COURT FOR TNPID ACT CASES	சிறப்பு சார்பு நீதிமன்றம், மோட்டார் வாகன விபத்து காப்பீட்டு வழக்குகள் 	SPECIAL COURT FOR TNPID ACT JUDGE	சிறப்பு நீதிபதி, டிஎன்பிஐடி வழக்குகளுக்கான நீதிமன்றம்	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD0E
VR4701	Principal District Court	முதன்மை மாவட்ட நீதிமன்றம்	Principal District Judge	முதன்மை மாவட்ட நீதிபதி	Srivilliputtur	ஸ்ரீவில்லிபுத்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26	TNVR01
MD2373	JUDICIAL MAGISTRATE NO 1	நீதித்துறை நடுவர் நீதிமன்றம் எண் 1	JUDICIAL MAGISTRATE NO 1 JUDGE	நீதித்துறை நடுவர் நீதிமன்றம் எண் 1  நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD07
MD2374	JUDICIAL MAGISTRATE NO 2	நீதித்துறை நடுவர் நீதிமன்றம் எண் 2	JUDICIAL MAGISTRATE NO 2 JUDGE	நீதித்துறை நடுவர் நீதிமன்றம் எண் 2  நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD07
MD2375	JUDICIAL MAGISTRATE NO 3	நீதித்துறை நடுவர் நீதிமன்றம் எண் 3	JUDICIAL MAGISTRATE NO 3 JUDGE	நீதித்துறை நடுவர் நீதிமன்றம் எண் 3 நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD07
MD2376	JUDICIAL MAGISTRATE NO 4	நீதித்துறை நடுவர் நீதிமன்றம் எண் 4	JUDICIAL MAGISTRATE NO 4 JUDGE	நீதித்துறை நடுவர் நீதிமன்றம் எண் 4 நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD07
MD2377	JUDICIAL MAGISTRATE NO 5	நீதித்துறை நடுவர் நீதிமன்றம் எண் 5	JUDICIAL MAGISTRATE NO 5 JUDGE	நீதித்துறை நடுவர் நீதிமன்றம் எண் 5 நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD07
MD2378	JUDICIAL MAGISTRATE NO 6	நீதித்துறை நடுவர் நீதிமன்றம் எண் 6	JUDICIAL MAGISTRATE NO 6 JUDGE	நீதித்துறை நடுவர் நீதிமன்றம் எண் 6 நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD07
MD2387	JUDICIAL MAGISTRATE ADDITIONAL MAHILA	கூடுதல் நீதித்துறை நடுவர் மகளிர் நீதிமன்றம்	JUDICIAL MAGISTRATE ADDITIONAL MAHILA COURT 	கூடுதல் மகளிர் நீதித்துறை நடுவர்   நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD07
MD2384	SPECIAL JUDGE FOR TRIAL OF PREVENTION CORRUPTION	ஊழல் தடுப்புச் சட்டத்தின் கீழ் வழக்குகளின் விசாரணை சிறப்பு  நீதிமன்றம்	SPECIAL JUDGE FOR TRIAL OF PREVENTION JUDGE	ஊழல் தடுப்புச் சட்டத்தின் கீழ் வழக்குகளின் விசாரணை சிறப்பு    நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD0F
MD2370	PRINCIPAL DISTRICT MUNSIF, MADURAI	மாவட்ட உரிமையியல் நீதிமன்றம்	PRINCIPAL DISTRICT MUNSIF, JUDGE	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	MADURAI	மதுரை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD0A
MD2371	I ADDITIONAL DISTRICT MUNSIF	முதலாவது கூடுதல் மாவட்ட உரிமையியல்  நீதிமன்றம்	I ADDITIONAL DISTRICT MUNSIF 	முதலாவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	MADURAI	மதுரை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD0A
MD2410	II ADDITIONAL DISTRICT MUNSIF	இரண்டாவது கூடுதல் மாவட்ட உரிமையியல்  நீதிமன்றம்	II ADDITIONAL DISTRICT MUNSIF	இரண்டாவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	MADURAI	மதுரை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD0A
MD2411	III ADDITIONAL DISTRICT MUNSIF	 மூன்றாவது கூடுதல் மாவட்ட உரிமையியல்  நீதிமன்றம்	III ADDITIONAL DISTRICT MUNSIF	மூன்றாவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	MADURAI	மதுரை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD0A
MD2412	IV ADDITIONAL DISTRICT MUNSIF	நான்காவது கூடுதல் மாவட்ட உரிமையியல்  நீதிமன்றம்	IV ADDITIONAL DISTRICT MUNSIF	நான்காவது கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	MADURAI	மதுரை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD0A
MD2372	DISTRICT MUNSIF TALUK	மாவட்ட உரிமையியல் நீதிமன்றம், தாலுக்கா	DISTRICT MUNSIF, TALUK	மாவட்ட உரிமையியல் நீதிபதி, தாலுக்கா நீதிமன்றம்	MADURAI	மதுரை	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD0B
MD2385	FAST TRACT COURT JM LEVEL 1	விரைவு நீதித்துறை நடுவர் நீதிமன்றம் எண் 1	FAST TRACT COURT JM LEVEL 	விரைவு நீதித்துறை நடுவர் நீதிமன்றம் எண் 1 	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD20
MD2386	FAST TRACT COURT JM LEVEL 2	விரைவு நீதித்துறை நடுவர் நீதிமன்றம் எண் 2	FAST TRACT COURT JM LEVEL 	விரைவு நீதித்துறை நடுவர் நீதிமன்றம் எண் 1 	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD20
MD2407	SPECIAL DISTRICT COURT TO DEAL WITH THE CASES OF OFFENCES IN THE MINES AND MINERALS (D AND R) ACT, MADURAI	சுரங்கங்கள் மற்றும் தாதுப்பொருட்களின் விதிகளுக்கு முரணான குற்ற வழக்குகளை கையாள்வதற்காக 2015)சிறப்பு நீதிமன்றம்	SPECIAL DISTRICT COURT TO DEAL WITH THE CASES OF OFFENCES IN THE MINES AND MINERALS (D AND R) ACT, JUDGE	சுரங்கங்கள் மற்றும் தாதுப்பொருட்களின் விதிகளுக்கு முரணான குற்ற வழக்குகளை கையாள்வதற்காக 2015)சிறப்பு   நீதிபதி	MADURAI	மதுரை	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24	TNMD26
MD2402	SUB COURT	சார்பு நீதிமன்றம்	SUB JUDGE	சார்பு நீதிபதி	TIRUMANGLAM	திருமங்கலம் 	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC02	24	TNMD1D
MD2389	PRINCIPAL DISTRICT MUNSIF COURT	மாவட்ட உரிமையியல் நீதிமன்றம்	PRINCIPAL DISTRICT MUNSIF 	மாவட்ட உரிமையியல் நீதிபதி	TIRUMANGLAM	திருமங்கலம் 	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC03	24	TNMD13
MD2401	ADDITIONAL DISTRICT MUNSIF	 கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம்	ADDITIONAL DISTRICT MUNSIF  	கூடுதல் மாவட்ட உரிமையியல்   நீதிபதி	TIRUMANGLAM	திருமங்கலம் 	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC03	24	TNMD13
MD2390	JUDICIAL MAGISTRATE	நீதித்துறை நடுவர் நீதிமன்றம்	JUDICIAL MAGISTRATE	நீதித்துறை நடுவர் நீதிபதி	TIRUMANGLAM	திருமங்கலம் 	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC04	24	TNMD14
MD2404	SUB COURT	சார்பு நீதிமன்றம்	SUB JUDGE	சார்பு நீதிபதி	MELUR	மேலூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC05	24	TNMD23
MD2391	DISTRICT MUNSIF COURT	மாவட்ட உரிமையியல் நீதிமன்றம்	DISTRICT MUNSIF 	மாவட்ட உரிமையியல் நீதிபதி	MELUR	மேலூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC05	24	TNMD15
MD2392	JUDICIAL MAGISTRATE	நீதித்துறை நடுவர் நீதிமன்றம்	JUDICIAL MAGISTRATE	நீதித்துறை நடுவர் நீதிபதி	MELUR	மேலூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC06	24	TNMD16
MD2405	SUB COURT	சார்பு நீதிமன்றம்	SUB JUDGE	சார்பு நீதிபதி	USILAMPATTI	உசிலம்பட்டி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC07	24	TNMD24
MD2393	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE	உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம்	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிபதி	USILAMPATTI	உசிலம்பட்டி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC07	24	TNMD17
MD2394	JUDICIAL MAGISTRATE NO 2	நீதித்துறை நடுவர் நீதிமன்றம் எண் 2	JUDICIAL MAGISTRATE NO 2	நீதித்துறை நடுவர் நீதிமன்றம் எண் 2  நீதிபதி	USILAMPATTI	உசிலம்பட்டி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC07	24	TNMD18
MD2395	DISTRICT MUNSIF	மாவட்ட உரிமையியல் நீதிமன்றம்	DISTRICT MUNSIF	மாவட்ட உரிமையியல் நீதிபதி	 VADIPATTI	வாடிப்பட்டி	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC08	24	TNMD1F
MD2403	JUDICIAL MAGISTRATE	நீதித்துறை நடுவர் நீதிமன்றம்	JUDICIAL MAGISTRATE	நீதித்துறை நடுவர் நீதிபதி	VADIPATTI	வாடிப்பட்டி	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC08	24	TNMD1E
MD2396	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE	உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம்	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிபதி	 PERAIYUR	பேரையூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC09	24	TNMD22
VR4728	Additional District Court 	கூடுதல் மாவட்ட நீதிமன்றம்	Additional District Judge	கூடுதல் மாவட்ட நீதிபதி	Srivilliputtur	ஸ்ரீவில்லிபுத்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26	TNVR01
VR4702	Chief Judicial Magistrate Court	தலைமை குற்றவியல் நீதிமன்றம்	Chief Judicial Magistrate	தலைமை குற்றவியல் நீதிபதி	Srivilliputtur	ஸ்ரீவில்லிபுத்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26	TNVR02
VR4706	Judicial Magistrate Court No-II	குற்றவியல் நீதித்துறை நடுவர் எண்-II	Judicial Magistrate No- II 	குற்றவியல் நீதித்துறை நடுவர் எண்-II	Srivilliputtur	ஸ்ரீவில்லிபுத்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26	TNVR02
VR4711	Fast Track Judicial Magistrate Court	விரைவு குற்றவியல் நீதிமன்றம் 	Judicial Magistrate	குற்றவியல் நீதித்துறை  நடுவர்	Srivilliputtur	ஸ்ரீவில்லிபுத்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26	TNVR02
VR4703	Principal Sub Court	முதன்மை சாா்பு நீதிமன்றம்	Principal Sub Judge	முதன்மை சாா்பு  நீதிபதி	Srivilliputtur	ஸ்ரீவில்லிபுத்தூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26	TNVR03
VR4727	Additional Sub Court	கூடுதல் சாா்பு நீதிமன்றம்	Principal Sub Judge	கூடுதல் சாா்பு  நீதிபதி	Srivilliputtur	ஸ்ரீவில்லிபுத்தூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26	TNVR03
VR4704	Principal District Munsif Cum Judicial Magistrate No-I Court	முதன்மை  மாவட்ட உரிமையியல்  மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண்-1	Principal District Munsif Cum Judicial Magistrate No-I	முதன்மை மாவட்ட உரிமையியல் நீதிபதி மற்றும் குற்றவியல் நீதித்துறை நடுவர் எண்-1	Srivilliputtur	ஸ்ரீவில்லிபுத்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26	TNVR04
VR4710	Family Court	குடும்ப நீதிமன்றம்	The Family Judge	குடும்ப  நீதிபதி	Srivilliputtur	ஸ்ரீவில்லிபுத்தூர்	f	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26	TNVR11
VR4709	Fast Track Mahila Court	விரைவு மகிளா நீதிமன்றம்	The Sessions Judge	அமர்வு நீதிபதி	Srivilliputtur	ஸ்ரீவில்லிபுத்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26	TNVR18
VR4729	Special Court for trial of cases registered under SC/ST(POA) Act	gl;oay; rhjpapdu; kw;Wk; gl;oay; gH';Foapdu; td;bfhLik jLg;g[ rpwg;g[ ePjpkd;wk;.	The Sessions Judge	அமர்வு நீதிபதி	Srivilliputtur	ஸ்ரீவில்லிபுத்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26	TNVR1A
VR4731	Special Court for POCSO Cases	போக்சோ நீதிமன்றம்	The Sessions Judge	அமர்வு நீதிபதி	Srivilliputtur	ஸ்ரீவில்லிபுத்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26	TNVR1C
VR4732	Additional Mahila Court	கூடுதல் மகிளா நீதிமன்றம்;	Judicial Magistrate	குற்றவியல் நீதித்துறை  நடுவர்	Srivilliputtur	ஸ்ரீவில்லிபுத்தூர்	t	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26	TNVR1F
TI3951	PRINCIPAL DISTRICT COURT	முதன்மை மாவட்ட நீதிமன்றம்	PRINCIPAL DISTRICT JUDGE	முதன்மை மாவட்ட  நீதிபதி	TIRUPPUR	திருப்பூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI18
TI3952	I ADDITIONAL DISTRICT COURT	1 – ம் கூடுதல் மாவட்ட நீதிமன்றம்	I ADDITIONAL DISTRICT JUDGE	முதலாவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிபதி	TIRUPPUR	திருப்பூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI18
TI3953	II ADDITIONAL DISTRICT COURT	2 வது கூடுதல் மாவட்ட நீதிமன்றம்	II ADDITIONAL DISTRICT JUDGE	இரண்டாவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிபதி	TIRUPPUR	திருப்பூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI18
TI3955	Fast Track Mahila Court	விரைவு மகிளா நீதிமன்றம்	Fast Track Mahila Judge	விரைவு மகிளா நீதிமன்றம்	TIRUPPUR	திருப்பூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI19
TI3956	Chief Judicial magistrate Court	தலைமை குற்றவியல் நடுவா்நீதிமன்றம்	Chief Judicial Magistrate	தலைமை குற்றவியல் நடுவா் நீதிபதி	TIRUPPUR	திருப்பூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI1A
TI3957	Principal Subordinate Court	முதன்மை சார்பு நீதிமன்றம்	Principal Subordinate Judge	முதன்மை சார்பு நீதிபதி	TIRUPPUR	திருப்பூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI04
TI3958	Addtional Subordinate Court	கூடுதல் சார்பு நீதிமன்றம்	Additional Subordinate Judge	கூடுதல் சார்பு நீதிபதி	TIRUPPUR	திருப்பூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI04
TI3959	Principal District Munsif Court	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம்	Principal District Munsif	முதன்மை மாவட்ட உரிமையியல் நீதிபதி	TIRUPPUR	திருப்பூர்	f	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI07
TI3987	Additional District Munsif Court	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம்	Additional District Munsif	கூடுதல் மாவட்ட உரிமையியல் நீதிபதி	TIRUPPUR	திருப்பூர்	f	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI07
TI3960	Judicial Magistrate Court No-I	நீதித்துறை நடுவர் நீதிமன்றம் எண் - 1	Judicial Magistrate No.I	நீதித்துறை நடுவர் எண்.1	TIRUPPUR	திருப்பூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI1A
TI3961	Judicial Magistrate Court No-II	நீதித்துறை நடுவர் நீதிமன்றம் எண் - 2	Judicial Magistrate No.II	நீதித்துறை நடுவர் எண்.2	TIRUPPUR	திருப்பூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI1A
TI3979	Judicial Magistrate Court No.III	நீதித்துறை நடுவர் நீதிமன்றம் எண் - 3	Judicial Magistrate No.III	நீதித்துறை நடுவர் எண்.3	TIRUPPUR	திருப்பூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI1A
TI3980	Judicial Magistrate Court No.IV	நீதித்துறை நடுவர் நீதிமன்றம் எண் - 4	Judicial Magistrate No.IV	நீதித்துறை நடுவர் எண்.4	TIRUPPUR	திருப்பூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI1A
TI3976	Fast Track Court at Magistraterial Level	விரைவு நீதித்துறை நடுவர்நீதிமன்றம்	Fast Track Judicial Magistrate	விரைவு நீதித்துறை நடுவர்	TIRUPPUR	திருப்பூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI1A
TI3988	Additional Mahila Court	கூடுதல் மகிளா நீதிமன்றம்	Judicial Magistrate	கூடுதல் மகிளாநீதித்துறை நடுவர்	TIRUPPUR	திருப்பூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI1A
TI3983	Exclusive Motor Accident Claims Tribunal Court	சிறப்பு மோட்டார் வாகன விபத்து இழப்பீட்டுத் தீர்ப்பாயம்	Presiding Officer	தலைமை அதிகாரி	TIRUPPUR	திருப்பூர்	f	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI20
TI3992	Special District Court to deal \nwith MCOP cases	Special District Court to deal \nwith MCOP cases	Special District Judge	சிறப்பு மாவட்ட நீதிபதி	TIRUPPUR	திருப்பூர்	f	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI20
TI3993	Special Court for Trial of Cases \nunder Scheduled Castes and \nScheduled Tribes (PoA) Act,1989 	சாதிகள் மற்றும் பட்டியலிடப்பட்ட பழங்குடியினர் சிறப்பு நீதிமன்றம்	Sessions Judge	அமர்வு நீதிபதி	TIRUPPUR	திருப்பூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC01	32	TNTI28
TI3962	Subordinate Court	சார்பு நீதிமன்றம்	Subordinate Judge	சார்பு நீதிபதி	Dharapuram	தாராபுரம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC04	32	TNTI0A
TI3963	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	Dharapuram	தாராபுரம்	f	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC04	32	TNTI0B
TI3954	III-Additional District Court	3 வது கூடுதல் மாவட்ட நீதிமன்றம்	III Additional District and Sessions Judge	மூன்றாவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிபதி	Dharapuram	தாராபுரம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC04	32	TNTI03
TI3964	Judicial Magistrate Court	நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate	நீதித்துறை நடுவர்	Dharapuram	தாராபுரம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC05	32	TNTI0C
TI3965	Subordinate Court	சார்பு நீதிமன்றம்	Subordinate Judge	சார்பு நீதிபதி	Udumalpet	உடுமலைப்பேட்டை	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC02	32	TNTI0D
TI3966	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	Udumalpet	உடுமலைப்பேட்டை	f	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC02	32	TNTI0E
TI3967	Judicial Magistrate Court No-II	நீதித்துறை நடுவர் நீதிமன்றம் எண் - 2	Judicial Magistrate No.II	நீதித்துறை நடுவர் எண்.2	Udumalpet	உடுமலைப்பேட்டை	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC02	32	TNTI0F
TI3989	IV Additional District Court	4 வது கூடுதல் மாவட்ட நீதிமன்றம்	IV Additional District and Sessions Judge	4ம் கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிபதி	Udumalpet	உடுமலைப்பேட்டை	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC02	32	TNTI25
TI3982	Subordinate Court	சார்பு நீதிமன்றம்	Subordinate Judge	சார்பு நீதிபதி	Palladam	பல்லடம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC06	32	TNTI21
TI3969	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	Palladam	பல்லடம்	f	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC06	32	TNTI10
TI3970	Judicial Magistrate Court	நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate	நீதித்துறை நடுவர்	Palladam	பல்லடம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC06	32	TNTI11
TI3981	Subordinate Court	சார்பு நீதிமன்றம்	Subordinate Judge	சார்பு நீதிபதி	Kangayam	காங்கயம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC07	32	TNTI1F
TI3974	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	Kangayam	காங்கயம்	f	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC07	32	TNTI14
TI3975	Judicial Magistrate Court	நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate	நீதித்துறை நடுவர்	Kangayam	காங்கயம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC07	32	TNTI15
TI3968	Judicial Magistrate Court No.I	நீதித்துறை நடுவர் நீதிமன்றம் எண் - 1	Judicial Magistrate No.I	நீதித்துறை நடுவர் எண்.1	Udumalpet	உடுமலைப்பேட்டை	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC03	32	TNTI17
TI3971	District Munsif Court	மாவட்ட உரிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உரிமையியல் நீதிபதி	Avinashi	அவினாசி	f	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC08	32	TNTI12
TI3972	Judicial Magistrate Court	நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate	நீதித்துறை நடுவர்	Avinashi	அவினாசி	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC08	32	TNTI13
TI3984	District Munsif Cum Judicial Magistrate Court	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம்	District Munsif Cum Judicial Magistrate	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர்	Madathukulam	மடத்துக்குளம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC10	32	TNTI22
TI3985	District Munsif Cum Judicial Magistrate Court	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம்	District Munsif Cum Judicial Magistrate	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர்	Uthukuli	ஊத்துக்குளி	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNTIC11	32	TNTI23
RM2955	Sub court, Ramanathapuram	சாா்பு நீதிமன்றம்	Sub Judge	சாா்பு நீதிபதி	Ramanathapuram	ராமநாதபுரம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC01	27	TNRM04
RM2957	Judicial Magistrate Court No.II, Ramanathapuram	நீதித்துறை நடுவர் நீதிமன்றம் எண் 2	Judicial Magistrate No II	நீதித்துறை நடுவர்	Ramanathapuram	ராமநாதபுரம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC01	27	TNRM02
RM2962	Judicial Magistrate Court, Mudhukulathur	நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate 	நீதித்துறை நடுவர்	Mudhukulathur	முதுகுளத்தூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC04	27	TNRM08
RM2953	Chief Judicial Magistrate Court, Ramanathapuram	தலைமை குற்றவியல் நீதிமன்றம்	Chief Judicial Magistrate 	தலைமை குற்றவியல் நீதிபதி 	Ramanathapuram	ராமநாதபுரம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC01	27	TNRM02
RM2956	Judicial Magistrate Court No.I, Ramanathapuram	நீதித்துறை நடுவர் நீதிமன்றம் எண் 1	Judicial Magistrate No I	நீதித்துறை நடுவர்	Ramanathapuram	ராமநாதபுரம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC01	27	TNRM02
RM2958	Fast Track Mahila Court , Ramanathapuram	விரைவு மகிளா நீதிமன்றம்	Sessions Judge	அமர்வு நீதிபதி	Ramanathapuram	ராமநாதபுரம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC01	27	TNRM14
RM2951	Principal District Court, Ramanathapuram	முதன்மை மாவட்ட நீதிமன்றம்	Principal District Judge	முதன்மை மாவட்ட  நீதிபதி	Ramanathapuram	ராமநாதபுரம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC01	27	TNRM01
RM2952	Additional District Court, Ramanathapuram	கூடுதல் மாவட்ட நீதிமன்றம்	Additional District Judge	கூடுதல் மாவட்ட நீதிபதி	Ramanathapuram	ராமநாதபுரம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC01	27	TNRM01
RM2973	Family Court, Ramanathapuram	குடும்பநல நீதிமன்றம்	The Judge	நீதிபதி	Ramanathapuram	ராமநாதபுரம்	f	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC01	27	TNRM13
RM2954	District Munsif Court, Ramanathapuram	மாவட்ட உாிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உாிமையியல் நீதிபதி	Ramanathapuram	ராமநாதபுரம்	f	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC01	27	TNRM03
RM2972	Additional Mahila Court, Ramanathapuram	கூடுதல் மகிளா நீதிமன்றம்	Judicial Magistrate	நீதித்துறை நடுவர்	Ramanathapuram	ராமநாதபுரம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC02	27	TNRM12
RM2968	Additional District Court (Fast Track Court in the cadre of District Judge), Paramakudi	கூடுதல் மாவட்ட நீதிமன்றம்	Additional District Judge	கூடுதல் மாவட்ட நீதிபதி	Paramakudi	 பரமக்குடி	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC03	27	TNRM0E
RM2966	District Munsif court, Paramakudi	மாவட்ட உாிமையியல் நீதிமன்றம்	District Munsif 	மாவட்ட உாிமையியல் நீதிபதி	Paramakudi	 பரமக்குடி	f	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC03	27	TNRM0C
RM2965	Judicial Magistrate Court, Paramakudi	நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate 	நீதித்துறை நடுவர்	Paramakudi	 பரமக்குடி	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC03	27	TNRM0B
RM2969	Sub Court, Mudhukulathur	சாா்பு நீதிமன்றம்	Sub Judge	சாா்பு நீதிபதி	Mudhukulathur	முதுகுளத்தூர்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC04	27	TNRM0F
RM2975	District Munsif Court, Thiruvadanai	மாவட்ட உாிமையியல் நீதிமன்றம்	District Munsif	மாவட்ட உாிமையியல் நீதிபதி	Thiruvadanai	திருவாடானை	f	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC05	27	TNRM16
RM2976	Judicial Magistrate Court, Thiruvadanai	நீதித்துறை நடுவர் நீதிமன்றம்	Judicial Magistrate 	நீதித்துறை நடுவர்	Thiruvadanai	திருவாடானை	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC05	27	TNRM17
RM2963	District Munsif court, Mudhukulathur	மாவட்ட உாிமையியல் நீதிமன்றம்	District Munsif 	மாவட்ட உாிமையியல் நீதிபதி	Mudhukulathur	முதுகுளத்தூர்	f	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC04	27	TNRM09
RM2970	District Munsif Cum Judicial Magistrate Court, Kadaladi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம்	District Munsif Cum Judicial Magistrate	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர்	Kadaladi	கடலாடி	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC08	27	TNRM10
RM2971	Special Court for exclusively trial of cases under SC/ST Act, Ramanathapuram	சிறப்பு அமர்வு நீதிமன்றம்,(எஸ்சி மற்றும் எஸ்டி வழக்குகள்)	The Special Judge	சிறப்பு நீதிபதி	Ramanathapuram	ராமநாதபுரம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC02	27	TNRM11
RM2959	District Munsif Cum Judicial Magistrate Court, Rameswaram	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம்	District Munsif Cum Judicial Magistrate	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர்	Rameswaram	ராமேஸ்வரம்	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC07	27	TNRM05
RM2961	District Munsif Cum Judicial Magistrate Court, Kamudhi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம்	District Munsif Cum Judicial Magistrate 	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர்	Kamuthi	கமுதி	t	t	2024-04-16 15:59:34.202622+05:30	2024-04-16 15:59:34.202622+05:30	TNRMC06	27	TNRM07
\.


--
-- Data for Name: mst_district; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mst_district (district_code, district_name, district_lname, district_sname, display, created_at, last_modified, state_code_id) FROM stdin;
38	Chengalpattu	செங்கல்பட்டு	CG	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
2	Chennai	சென்னை	CH	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
3	Kancheepuram	காஞ்சிபுரம்	KP	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
13	Dindigul	திண்டுக்கல்	DG	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
5	Dharmapuri	தருமபுரி	DP	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
31	Krishnagiri	கிருஷ்ணகிரி	KI	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
24	Madurai	மதுரை	MD	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
8	Salem	சேலம்	SA	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
9	Namakkal 	நாமக்கல் 	NM	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
1	Thiruvallur	திருவள்ளூர்	TR	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
20	Thiruvarur	திருவாரூர்	TV	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
14	Karur 	கரூர் 	KR	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
32	Tiruppur	திருப்பூர்	TI	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
19	Nagapattinam 	நாகப்பட்டினம் 	NG	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
21	Thanjavur	தஞ்சாவூர்	TJ	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
26	Virudhunagar	விருதுநகர்	VR	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
27	Ramanathapuram	ராமநாதபுரம்	RA	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
30	Kanniyakumari	கன்னியாகுமரி	KK	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
33	Mayiladuthurai	மயிலாடுதுறை	MY	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
34	Tenkasi	தென்காசி	TS	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
37	Tirupattur	திருப்பத்தூர்	TU	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
39	Puducherry	புதுச்சேரி	PY	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	34
41	Mahe	மாகே	MH	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	34
42	Yanam	யானம் 	YA	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	34
12	Coimbatore	கோயம்பத்தூர்	CB	t	2023-08-30 13:16:06.468244+05:30	2024-08-27 10:54:50.882752+05:30	33
22	Pudukkottai	புதுக்கோட்டை	PD	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
17	Ariyalur 	அரியலூர் 	AL	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
18	Cuddalore	கடலூர்	CD	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
4	Vellore	வேலூர்	VL	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
7	Viluppuram	விழுப்புரம்	VP	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
10	Erode	ஈரோடு	ED	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
11	The Nilgiris	நீலகிரி	NS	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
15	Tiruchirappalli	திருச்சிராப்பள்ளி	TP	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
16	Perambalur 	பெரம்பலூர் 	PB	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
25	Theni 	தேனி 	TH	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
28	Thoothukkudi	தூத்துக்குடி	TT	t	2023-08-30 13:16:06.468244+05:30	2024-08-27 10:54:33.315468+05:30	33
29	Tirunelveli	திருநெல்வேலி	TL	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
35	Kallakuruchi	கள்ளக்குறிச்சி	KA	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
36	Ranipet	ராணிப்பேட்டை	RP	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
6	Tiruvannamalai	திருவண்ணாமலை	TM	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
23	Sivagangai	சிவகங்கை	SV	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	33
40	Karaikal	காரைக்கால் 	KIK	t	2023-08-30 13:16:06.468244+05:30	2023-08-30 13:16:06.468244+05:30	34
\.


--
-- Data for Name: mst_establishment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mst_establishment (establishment_code, establishment_name, establishment_lname, bail_filing, cri_fil_num, display, created_at, last_modified, complex, district) FROM stdin;
TNKP06	Principal District Court, Kancheepuram	முதன்மை மாவட்ட நீதிமன்றம், காஞ்சிபுரம்	t	1	t	2024-04-16 16:00:34.202622+05:30	2025-06-09 11:44:40.470184+05:30	TNKPC01	3
TNCH0F	Chief Metropolitan Magistrate Court, Egmore	தலைமை பெருநகர மாஜிஸ்திரேட்,எழும்பூர்	t	17	t	2024-04-16 16:00:34.202622+05:30	2025-06-18 16:26:14.503661+05:30	TNCHC05	2
TNPD17	Sub Court, Keeranur 	சாா்பு நீதிமன்றம், கீரனூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC04	22
TNTR19	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT, UTHUKOTTAI	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், ஊத்துக்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC14	1
TNTR30	SUB JUDGE, SPECIAL COURT LAOP CASES, TIRUVALLUR	சிறப்பு சார்பு நீதிமன்றம்,  சார்பு தீர்ப்பாயம் (நில கையகப்படுத்துதல்), திருவள்ளூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1
TNTR32	JUDICIAL MAGISTRATE,  FAST TRACK COURT, TIRUVALLUR	குற்றவியல் நடுவர், விரைவு நீதிமன்றம், திருவள்ளூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1
TNTR33	SPECIAL COURT FOR LAND GRABBING CASES, TIRUVALLUR	சிறப்பு குற்றவியல் நடுவர் (நில அபகரிப்பு), திருவள்ளூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1
TNTR1E	PRINCIPAL DISTRICT MUNSIF COURT, TIRUVALLUR	மாவட்ட உாிமையியல் நீதிமன்றம், திருவள்ளூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1
TNTR08	II ADDITIONAL DISTRICT & SESSIONS COURT, POONAMALLEE	இரண்டாம் கூடுதல் மாவட்ட மற்றும் அமா்வு நீதிமன்றம், பூவிருந்தவல்லி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC02	1
TNTR09	III ADDITIONAL DISTRICT & SESSIONS COURT, POONAMALLEE	மூன்றாம் கூடுதல் மாவட்ட மற்றும் அமா்வு நீதிமன்றம், பூவிருந்தவல்லி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC02	1
TNTR1D	SUB COURT, POONAMALLEE	சாா்பு நீதிமன்றம், பூவிருந்தவல்லி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC02	1
TNTR1F	PRINCIPAL DISTRICT MUNSIF COURT, POONAMALLEE	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம், பூவிருந்தவல்லி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC02	1
TNTR25	JUDICIAL MAGISTRATE COURT NO.1, POONAMALLEE	குற்றவியல் நீதித்துறை நடுவா் நீதிமன்றம் எண்.1, பூவிருந்தவல்லி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC02	1
TNTR26	JUDICIAL MAGISTRATE COURT NO.2, POONAMALLEE	குற்றவியல் நீதித்துறை நடுவா் நீதிமன்றம் எண்.2, பூவிருந்தவல்லி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC02	1
TNTR34	JUDICIAL MAGISTRATE,  FAST TRACK COURT, POONAMALLEE	குற்றவியல் நடுவர், விரைவு நீதிமன்றம், பூவிருந்தவல்லி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC03	1
TNTR0F	IV ADDITIONAL DISTRICT & SESSIONS COURT, PONNERI	நான்காம் கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம், பொன்னேரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC04	1
TNTR10	PRINCIPAL SUB COURT, PONNERI	முதன்மை சாா்பு நீதிமன்றம், பொன்னேரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC04	1
TNTR20	DISTRICT MUNSIF COURT, PONNERI	மாவட்ட உாிமையியல் நீதிமன்றம், பொன்னேரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC05	1
TNTR31	JUDICIAL MAGISTRATE NO. 1, PONNERI	குற்றவியல் நடுவர் எண்.1  நீதிமன்றம், பொன்னேரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC06	1
TNTR27	JUDICIAL MAGISTRATE NO. 2, PONNERI	குற்றவியல் நடுவர் எண்.2  நீதிமன்றம், பொன்னேரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC07	1
TNTR22	DISTRICT MUNSIF COURT, AMBATTUR	மாவட்ட உாிமையியல் நீதிமன்றம், அம்பத்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC08	1
TNTR29	JUDICIAL MAGISTRATE COURT, AMBATTUR	குற்றவியல் நடுவர் நீதிமன்றம், அம்பத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC08	1
TNTR35	JUDICIAL MAGISTRATE,  FAST TRACK COURT,  AMBATTUR	குற்றவியல் நடுவர், விரைவு நீதிமன்றம், அம்பத்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC08	1
TNTR3A	SUB COURT, AMBATTUR	சார்பு நீதிமன்றம், அம்பத்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC08	1
TNTR21	DISTRICT MUNSIF COURT, TIRUTTANI	மாவட்ட உாிமையியல் நீதிமன்றம், திருத்தணி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC09	1
TNTR2B	JUDICIAL MAGISTRATE COURT, TIRUTTANI	குற்றவியல் நடுவர் நீதிமன்றம், திருத்தணி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC09	1
TNTR37	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT, MADHAVARAM	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், மாதாவரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC10	1
TNTR16	DISTRICT MUNSIF COURT, THIRUVOTTIYUR	மாவட்ட உாிமையியல் நீதிமன்றம், திருவொற்றியூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC11	1
TNTR28	JUDICIAL MAGISTRATE COURT, THIRUVOTTIYUR	குற்றவியல் நடுவர் நீதிமன்றம், திருவொற்றியூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC11	1
TNTR38	SUB COURT, THIRUVOTTIYUR	சார்பு நீதிமன்றம், திருவொற்றியூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC11	1
TNTR36	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT, GUMMDIPOONDI	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், கும்மிடிப்பூண்டி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC12	1
TNDP11	District Munsif Court, Harur	மாவட்ட உரிமையியல் நீதிமன்றம், அரூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC03	5
TNTR18	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT, PALLIPATTU	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், பள்ளிப்பட்டு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC13	1
TNTR2A	SUBCOURT, TIRUTTANI	சார்பு நீதிமன்றம், திருத்தணி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC09	1
TNTR01	PRINCIPAL DISTRICT & SEESSIONS COURT, TIRUVALLUR	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிமன்றம், திருவள்ளூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1
TNTR2C	MAHALIR NEETHI MANDRAM, TIRUVALLUR	மகளிர் நீதிமன்றம், திருவள்ளூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1
TNTR2D	FAMILY COURT, TIRUVALLUR	குடும்பநல நீதிமன்றம், திருவள்ளூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1
TNTR2E	DISTRICT JUDGE, SPECIAL COURT MCOP CASES, TIRUVALLUR	சிறப்பு மாவட்ட நீதிமன்றம், மோட்டர் வாகன தீர்ப்பாயம், திருவள்ளூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1
TNTR1B	CHIEF JUDICIAL MAGISTRATE COURT, TIRUVALLUR	தலைமை குற்றவியல் நீதிமன்றம், திருவள்ளூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1
TNTR1C	SUB COURT, TIRUVALLUR	சாா்பு நீதிமன்றம், திருவள்ளூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1
TNTR2F	SUB JUDGE, SPECIAL COURT MCOP CASES, TIRUVALLUR	சிறப்பு சார்பு நீதிமன்றம் மோட்டர் வாகன உரிமை சார்பு தீர்ப்பாயம், திருவள்ளூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTRLC01	1
TNCH06	SESSIONS COURT FOR EXCLUSIVE TRIAL OF BOMB BLAST CASES,Ponnamallee	குண்டுவெடிப்பு நீதிமன்றம்,பூந்தமல்லி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC08	2
TNCH11	XII METROPOLITAN MAGISTRATE COURT, JJB	மெட்ரோபாலிட்டன் மாஜிஸ்திரேட் நீதிமன்றம், புரசைவாக்கம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC08	2
TNCH03	X Additional Special Courts for under PC Act,Singaravelar Maligai	10 வது பிசி சட்டத்தின் கீழ் சிறப்பு நீதிமன்றங்கள்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC01	2
TNCH04	XI ADDL. SPECIAL COURT FOR CBI CASES, CHENNAI	11 வது சிபிஐ வழக்குகளுக்கான கூடுதல் சிறப்பு நீதிமன்றம், சென்னை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC01	2
TNCH09	Court Of Small Causes,Chennai	சிறிய காரணங்களின் நீதிமன்றம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC02	2
TNCH0C	METROPOLITAN MAGISTRATE COURTS, SAIDAPET	மெட்ரோபாலிட்டன் மாஜிஸ்திரேட் நீதிமன்றங்கள், சைதாப்பேட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2025-04-30 12:03:16.062483+05:30	TNCHC07	2
TNCH02	Special Court for CBI Cases,Chennai	சிபிஐ வழக்குகளுக்கான சிறப்பு நீதிமன்றங்கள், சென்னை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC01	2
TNCH1B	Commercial Court,Egmore	வணிக நீதிமன்றம், எழும்பூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC05	2
TNCH18	SPECIAL COURT FOR EXCLUSIVE TRIAL OF CASES UNDER POCSO ACT,Chennai	போக்சோ சட்டத்தின் கீழ் வழக்குகளின் பிரத்தியேக விசாரணைக்கான சிறப்பு நீதிமன்றம், சென்னை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC01	2
TNCH15	Corporation Courts, Chennai	மாநகராட்சி நீதிமன்றங்கள், சென்னை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC03	2
TNCH13	Economic Offences Court	பொருளாதார குற்றங்கள் நீதிமன்றம்\n	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC05	2
TNCH12	Metropolitan Magistrate Additional Mahila Court,Egmore	பெருநகர மாஜிஸ்திரேட் கூடுதல் மகிளா நீதிமன்றம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC05	2
TNCH10	Industrial Tribunal, MH campus, Chennai	தொழில்துறை தீர்ப்பாயம், மெட்ராஸ் உயர்நீதிமன்றம்வளாகம், சென்னை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC01	2
TNCH0E	LABOUR COURT, Chennai	தொழிலாளர் நீதிமன்றம், சென்னை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC01	2
TNCH0D	Family Courts,Chennai	குடும்பநல நீதிமன்றங்கள், சென்னை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC01	2
TNCH0B	Metropolitan Magistrate Courts, George Town	ஜார்ஜ்டவுண் பெருநகர குற்றவியல் நடுவர் நீதிமன்றங்கள்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC06	2
TNCH0A	Special Court for EC and NDPS Act, Chennai	இசி மற்றும் என்.டி.பி.எஸ் சட்டத்திற்கான சிறப்பு நீதிமன்றம், சென்னை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC01	2
TNCH08	Special Court for the cases under PC Act,Chennai	பிசி சட்டத்தின் கீழ் வழக்குகளுக்கான சிறப்பு நீதிமன்றம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC01	2
TNCH07	Special Court Under TNPID Act, Chennai	தமிழ்நாடு வைப்புத்தொகையாளர்களின் நலன்களைப் பாதுகாக்கும் (நிதி நிறுவனங்களில்) சட்டத்தின் கீழ் வழக்குகளுக்கான சிறப்பு நீதிமன்றம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCHC01	2
TNKP0A	Judicial Magistrate No.II, Kancheepuram	குற்றவியல் நடுவர் நீதிமன்றம் எண் 2, காஞ்சிபுரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKPC03	3
TNCH01	City Civil Court , Chennai	சிட்டி சிவில் மற்றும் அமர்வு நீதிமன்றம், சென்னை	t	5	t	2024-04-16 16:00:34.202622+05:30	2025-07-02 16:17:10.736362+05:30	TNCHC01	2
TNKP09	Judicial Magistrate No.I, Kancheepuram	குற்றவியல் நடுவர் நீதிமன்றம் எண் 1, காஞ்சிபுரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2025-04-24 14:57:32.510157+05:30	TNKPC02	3
TNKP07	Sub Judges, Kancheepuram	சார்பு நீதிமன்றங்கள், காஞ்சிபுரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKPC01	3
TNED1D	Family Court, Erode	குடும்பநல நீதிமன்றம், ஈரோடு	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC01	10
TNKP23	Chief Judicial Magistrate Court, Kanchipuram	தலைமை குற்றவியல் நடுவர் நீதிமன்றம், காஞ்சிபுரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKPC01	3
TNKP18	Presiding Officer, Labour Court, Kancheepuram	தொழிலாளர் நீதிமன்றம், காஞ்சிபுரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKPC04	3
TNKP08	Principal District Munsif, Kancheepuram	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், காஞ்சிபுரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKPC01	3
TNKP10	District Munsif cum Judicial Magistrate, Uthiramerur	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், உத்திரமேரூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKPC06	3
TNKP1C	Judicial Magistrate, Sriperumbudur	குற்றவியல் நடுவர் நீதின்றம், ஸ்ரீபெரும்புதூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKPC05	3
TNKP1E	District Munsif, Sriperumbudur	மாவட்ட உரிமையியல் நீதின்றம், ஸ்ரீபெரும்புதூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKPC05	3
TNVL01	Principal District Court, Vellore	முதன்மை மாவட்ட நீதிமன்றம், வேலுாா்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC01	4
TNVL11	Judicial Magistrate Court, Gudiytam	நீதித்துறை நடுவா் நீதிமன்றம்,  குடியாத்தம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC03	4
TNVL10	District Munsif, Gudiytam	மாவட்ட உாிமையியல் நீதிமன்றம், குடியாத்தம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC03	4
TNVL02	Principal Labour Court, Vellore	முதன்மை தொழிலாளர் நீதிமன்றம், வேலூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC01	4
TNVL09	Fast track Mahila Court, Vellore	விரைவு மகளிா் நீதிமன்றம், வேலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC01	4
TNVL28	Special Court for POCSO Act Cases, Vellore	 சிறப்பு நீதிமன்றம்(போக்ஸ்கோ வழக்குகள்), வேலுாா்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC01	4
TNVL29	Special Court For SC/ST Cases, Vellore	சிறப்பு நீதிமன்றம் எஸ்.சி/எஸ்.டி  வழக்குகள், வேலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC01	4
TNVL08	Family Court, Vellore	குடும்பநல நீதிமன்றம், வேலுாா்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC01	4
TNVL03	Chief Judicial Magistrate, Vellore	தலைமை குற்றவியல்  நீதிமன்றம், வேலுாா்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC01	4
TNVL04	Principal Sub Court, Vellore	முதன்மை சாா்பு நீதிமன்றம், வேலுாா்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC01	4
TNVL06	Special Sub Court(LAOP), Vellore	சிறப்பு சாா்பு நீதிமன்றம், வேலுாா்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC01	4
TNVL05	Principal District Munsif Court, Vellore	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம், வேலுாா்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC01	4
TNVL07	Judicial Magistrate Court (FTC), Vellore	விரைவு குற்றவியல் நீதிமன்றம், வேலுாா்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC01	4
TNVL2C	Subordinate Court,Katpadi	சார்பு நீதிமன்றம், காட்பாடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC02	4
TNVL24	Judicial Magistrate ,Katpadi	நீதித்துறை நடுவா் நீதிமன்றம், காட்பாடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC02	4
TNVL0F	Sub Court, Gudiyatam	சாா்பு நீதிமன்றம், குடியாத்தம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC03	4
TNVL23	District Munsif,Katpadi	மாவட்ட உாிமையியல் நீதிமன்றம், காட்பாடி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVLC02	4
TNDP0A	Special District Court to Deal with MCOP Cases,Dharmapuri	சிறப்பு மாவட்ட நீதிமன்றம் மோட்டார் வாகனதீர்ப்பாயம், தருமபுரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC01	5
TNDP1C	District Munsif cum Judicial Magistrate Court, Karimangalam	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம்,காரிமங்கலம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC08	5
TNDP1D	Sub Court, Pappireddipatty	சார்பு நீதிமன்றம், பாப்பிரெட்டிப்பட்டி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC07	5
TNDP13	Judicial Magistrate Court, Pappireddipatti	குற்றவியல் நடுவர் நீதிமன்றம், பாப்பிரெட்டிப்பட்டி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC06	5
TNDP08	District Munsif Court, Pappireddipatti	மாவட்ட உரிமையியல் நீதிமன்றம், பாப்பிரெட்டிப்பட்டி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC06	5
TNDP06	District Munsif cum Judicial Magistrate Court, Pennagaram	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், பென்னாகரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC05	5
TNDP07	Judicial Magistrate Court,Harur	குற்றவியல் நடுவர் நீதிமன்றம், அரூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC04	5
TNSA19	Sub Court, Omalur	சார்பு நீதிமன்றம், ஓமலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC06	8
TNDP10	Subordinate Judge Court, Harur	சாா்பு நீதிமன்றம், அரூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC03	5
TNDP0F	Subordinate Judge Court, Palacode	சார்பு நீதிமன்றம், பாலக்கோடு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC02	5
TNDP0E	District Munsif Court, Palacode	மாவட்ட உரிமையில் நீதிமன்றம், பாலக்கோடு	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC02	5
TNED1B	Mahila Court, Erode	மகளிர் நீதிமன்றம், ஈரோடு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC01	10
TNDP05	Judicial Magistrate Court, Palacode	குற்றவியல் நடுவர் நீதிமன்றம், பாலக்கோடு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC02	5
TNDP1E	Special Court for Exclusive trial of cases under POCSO Act, Dharmapuri	சிறப்பு நீதிமன்றம் போக்ஸோ சட்ட வழக்குகள், தருமபுரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC01	5
TNDP12	Fast Track Mahila Court, Dharmapuri	மகளிர் விரைவு நீதிமன்றம் , தருமபுரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC01	5
TNDP0D	Special Court for Exclusive Trial of Land Grabbing Cases, Dharmapuri	சிறப்பு நீதிமன்றம் நில அபகரிப்பு வழக்குகள், தருமபுரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC01	5
TNDP0C	Special Sub Court to Deal with MCOP, Dharmapuri	சிறப்பு சார்பு நீதிமன்றம் மோட்டார் வாகனதீர்ப்பாயம், தருமபுரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC01	5
TNDP0B	Family Court, Dharmapuri	குடும்பநல நீதிமன்றம், தருமபுரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC01	5
TNDP09	Judicial Magistrate Court FTC, Magisterial Level	குற்றவியல் நீதித்துறை நடுவர் விரைவு நீதிமன்றம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC01	5
TNDP04	Chief Judicial Magistrate Court,Dharmapuri	தலைமை குற்றவியல் நடுவர் நீதிமன்றம், தருமபுரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC01	5
TNDP03	District Munsif Court,Dharmapuri	மாவட்ட உரிமையியல் நீதிமன்றம், தருமபுரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC01	5
TNDP02	Principal Sub Court,Dharmapuri	முதன்மை சார்பு நீதிமன்றம், தருமபுரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC01	5
TNDP01	Principal District and Sessions Court,Dharmapuri	முதன்மை மாவட்ட அமர்வு நீதிமன்றம், தருமபுரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDPC01	5
TNTM04	Sub Court,Cheyyar	சார்பு நீதிமன்றம், செய்யார்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC04	6
TNTM0A	Judicial Magistrate Court,Chengam	நீதித்துறை நடுவர் நீதிமன்றம்,செங்கம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC03	6
TNTM0B	District Munsif Court, Chengam	மாவட்ட உாிமையியல் நீதிமன்றம்,செங்கம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC03	6
TNTM1F	Sub Court,Chengam	சார்பு நீதிமன்றம், செங்கம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC03	6
TNTM0E	Judicial Magistrate Court,Arani	நீதித்துறை நடுவர் நீதிமன்றம்,ஆரணி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC02	6
TNTM07	District Munsif Court,Arani	மாவட்ட உாிமையியல் நீதிமன்றம்,ஆரணி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC02	6
TNTM03	Sub Court, Arani	சார்பு நீதிமன்றம், ஆரணி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC02	6
TNTM10	Additional District Court(FTC),Arani	கூடுதல் மாவட்ட அமர்வு நீதிமன்றம்(விரைவு நீதிமன்றம்), ஆரணி 	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC02	6
TNTM13	Judicial Magistrate(Fast Track) Court,Tiruvannamalai	விரைவு நீதிமன்றம் (நீதித்தறை நடுவர்), திருவண்ணாமலை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC01	6
TNTM1C	Additional Mahila Court(JM),Tiruvannamalai	குற்றவியல் நீதிதுறை,கூடுதல் மகளிர் நீதிமன்றம், திருவண்ணாமலை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC01	6
TNTM05	Principal District Munisf Court,Tiruvannamalai	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம், திருவண்ணாமலை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC01	6
TNTM02	Principal Sub Court,Tiruvannamalai	முதன்மை சாா்பு நீதிமன்றம், திருவண்ணாமலை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC01	6
TNTM11	Special Sub Court(MCOP Court), Tiruvannamalai	சிறப்பு சார்பு நீதிமன்றம் (மோட்டாா் வாகன விபத்து சிறப்பு சார்பு நீதிமன்றம்), திருவண்ணாமலை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC01	6
TNTM0C	Chief Judicial Magistrate Court,Tiruvannamalai	தலைமை குற்றவியல் நீதிமன்றம், திருவண்ணாமலை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC01	6
TNTM01	Principal District Court,Tiruvannamalai	முதன்மை மாவட்ட நீதிமன்றம், திருவண்ணாமலை\n	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC01	6
TNTM1B	Special Court for Exclusive trial of cases under Pocso Act, Tiruvannamalai	போக்சோ சட்டத்தின் கீழ் வழக்குகளை விசாரிக்கும் சிறப்பு நீதிமன்றம், திருவண்ணாமலை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC01	6
TNTM1D	Family Court,Tiruvannamalai	குடும்பநல நீதிமன்றம், திருவண்ணாமலை\n	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC01	6
TNTM18	Special Court for trial cases under SC/ST(POA) Act, Tiruvannamalai	எஸ்சி/எஸ்டி சட்டத்தின் கீழ் விசாரணை வழக்குகளுக்கான சிறப்பு நீதிமன்றம், திருவண்ணாமலை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC01	6
TNTM12	Magalir Neethi Mandram(Fast Track Mahila Court),Tiruvannamalai	மகளிர் நீதி மன்றம் (விரைவு மகிளா நீதிமன்றம்), திருவண்ணாமலை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC01	6
TNTM15	Judicial Magistrate Court,Vandavasi	நீதித்துறை நடுவர் நீதிமன்றம், வந்தவாசி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC09	6
TNTM16	District Munsif Court,Vandavasi	மாவட்ட உாிமையியல் நீதிமன்றம்,வந்தவாசி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC09	6
TNTM23	Sub Court,Vandavasi	சார்பு நீதிமன்றம், வந்தவாசி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC08	6
TNTM1E	District Munsif cum Judicial Magistrate Court,Thandrampattu	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், தண்டராம்பட்டு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC07	6
TNTM0D	Judicial Magistrate Court,Polur	நீதித்துறை நடுவர் நீதிமன்றம்,போளூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC06	6
TNTM06	District Munsif Court,Polur	மாவட்ட உாிமையியல் நீதிமன்றம்,போளூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC06	6
TNTM22	Sub Court,Polur	சார்பு நீதிமன்றம், போளூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC06	6
TNTM1A	District Munsif cum Judicial Magistrate Court,Kalasapakkam	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், கலசப்பாக்கம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC05	6
TNTM0F	Judicial Magistrate Court,Cheyyar	நீதித்துறை நடுவர் நீதிமன்றம்,செய்யார்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC04	6
TNTM08	Principal District Munsif Court,Cheyyar	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம்,செய்யார்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTMC04	6
TNVP07	Special Sub Court I (MCOP Cases), Villupuram	சிறப்பு சார்பு நீதிமன்றம் எண் 1 (மோட்டார் வாகன வழக்குகள்), விழுப்புரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC01	7
TNVP01	Principal District Court, Villupuram	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிமன்றம், விழுப்புரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC01	7
TNVP02	Principal Sub Court, Villupuram	முதன்மை சார்பு நீதிமன்றம், விழுப்புரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC01	7
TNVP03	Special District Court (MCOP Cases), Villupuram	சிறப்பு மாவட்ட நீதிமன்றம் (மோட்டார் வாகன வழக்குகள்), விழுப்புரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC01	7
TNVP04	Family Court, Villupuram	குடும்பநல நீதிமன்றம், விழுப்புரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC01	7
TNVP05	Special Court Deal with SC/ST CASES, Villupuram	சிறப்பு அமர்வு நீதிமன்றம், எஸ்சி எஸ்டி வழக்குகள், விழுப்புரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC01	7
TNVP06	Chief Judicial Magistrate, Villupuram	தலைமை குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், விழுப்புரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC01	7
TNVP08	Special Sub Court II (MCOP Cases), Villupuram	சிறப்பு சார்பு நீதிமன்றம் எண் 2 (மோட்டார் வாகன வழக்குகள்), விழுப்புரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC01	7
TNVP09	Special Court for for the cases under Prevention of Corruption Act, Villupuram	ஊழல் தடுப்பு வழக்குகள் நீதிமன்றம், விழுப்புரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC01	7
TNVP0A	Principal District Munsif, Villupuram	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், விழுப்புரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC01	7
TNVP0B	Special Court Deal With Land Grabbing  Cases, Villupuram	சிறப்பு நீதிமன்றம் நில அபகரிப்பு வழக்குகள், விழுப்புரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC01	7
TNVP29	Special District Court for the cases under NDPS Act, Villupuram	போதைப் பொருள் மற்றும் உளச்சார்புள்ள சட்ட வழக்குகள் நீதிமன்றம், விழுப்புரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC01	7
TNVP2F	Special Court for Exclusive Trial of Cases Under POCSO Act, Villupuram	சிறப்பு நீதிமன்றம், பாலியல் குற்றங்களிலிருந்து குழந்தைகளை பாதுகாக்கும் சட்டம் 2012, விழுப்புரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC01	7
TNVP30	Additional Mahila Court in the Cadre of Judicial Magistrate, Villupuram	கூடுதல் மகளிர் நீதிமன்றம், விழுப்புரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC01	7
TNVP0C	I Additional District and Sessions Court, Tindivanam	முதலாவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம், திண்டிவனம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC02	7
TNVP0D	II Additional District and Sessions Court, Tindivanam	இரண்டாவது  கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம், திண்டிவனம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC02	7
TNVP0E	Principal Sub Court, Tindivanam	முதன்மை சார்பு நீதிமன்றம், திண்டிவனம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC02	7
TNVP0F	Principal District Munsif Court, Tindivanam	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், திண்டிவனம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC02	7
TNVP10	Judicial Magistrate No. I Court, Tindivanam	குற்றவியல் நீதிமன்றம்.I,  திண்டிவனம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC02	7
TNVP11	Judicial Magistrate No.II Court, Tindivanam	குற்றவியல் நீதிமன்றம்.II , திண்டிவனம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC02	7
PYKL01	District Court, Karaikal	மாவட்ட நீதிமன்றம்,காரைக்கால்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	PYKLC01	40
TNVP2A	Motor Accident Claims Tribunal, Tindivanam	மோட்டார் வாகன விபத்து தீர்ப்பாயம், திண்டிவனம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC02	7
TNVP18	Judicial Magistrate Court, Gingee	குற்றவியல் நடுவர் நீதிமன்றம், செஞ்சி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC03	7
TNVP19	Sub Court, Gingee	சார்பு நீதிமன்றம், செஞ்சி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC03	7
TNED02	Principal Sub Court, Erode	முதன்மை சார்பு நீதிமன்றம்,  ஈரோடு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC01	10
TNVP1A	Principal District Munsif Court, Ginjee	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், செஞ்சி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC03	7
TNVP12	District Munsiff Cum Judicial Magistrate Court Complex, Vanur	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், வானூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC04	7
TNVP2E	District Munsif cum Judicial Magistrate Court, Vikravandi	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், விக்கிரவாண்டி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC05	7
TNVP34	District Munsif cum Judicial Magistrate Court, Thiruvennainallur	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், திருவெண்ணெய்நல்லூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVPC06	7
TNSA14	Judicial Magistrate Court, Attur	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், ஆத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC03	8
TNSA15	Judicial Magistrate (FTC Level), Attur	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் (விரைவு நீதிமன்றம்), ஆத்துர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC04	8
TNSA07	Sub Court, Sankari	சார்பு நீதிமன்றம், சங்ககிரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC05	8
TNSA0F	District Munsif Court, Omalur	மாவட்ட உரிமையியல் நீதிமன்றம், ஓமலூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC06	8
TNSA10	Judicial Magistrate Court, Omalur	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், ஓமலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC06	8
TNSA08	District Munsif Court, Sankari	மாவட்ட உரிமையியல் நீதிமன்றம், சங்ககிரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC05	8
TNSA09	Judicial Magistrate Court, Sankari	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், சங்ககிரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC05	8
TNSA01	Principal District Court, Salem	முதன்மை மாவட்ட நீதிமன்றம், சேலம்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNSA02	Labour Court, Salem	தொழிலாளர் நீதிமன்றம்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNSA03	Family Court, Salem	குடும்பநல நீதிமன்றம்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNSA1F	POCSO COURT, Salem	போக்சோ நீதிமன்றம்,	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNSA1D	Sessions Mahila, Salem	அமர்வு மகளிர் நீதிமன்றம், சேலம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNSA1C	Special Court for Trial of EC Act Cases, Salem	தனி நீதிமன்றம், அத்தியாவசியப்பண்டங்கள் மற்றும் வசியப்பொருட்கள் தடுப்புச்  சட்டம், சேலம்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNSA04	Chief Judicial Magistrate	தலைமை குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNSA05	Principal Sub Court, Salem	முதன்மை சார்பு நீதிமன்றம்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNSA06	Principal District Munsif, Salem	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், சேலம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNSA0A	Special District Court for MCOP Cases, Salem	சிறப்பு மாவட்ட நீதிமன்றம் மோட்டார் விபத்து உரிமைகோரல் தீர்ப்பாயம், சேலம்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNSA23	Commercial Court in District Judge Level, Salem	வணிகவியல் மாவட்ட நீதிமன்றம், சேலம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNSA24	Commercial Court in Senior Civil Judge Level, Salem	வணிகவில் சார்பு நீதிமன்றம், சேலம்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNSA0D	Special Court for Trial of Prevention of corruption Act cases, Salem	ஊழல் தடுப்புச் சட்ட விசாரணைக்கான சிறப்பு நீதிமன்றம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNSA0B	Special Sub Court for MCOP-I, Salem	சிறப்பு சார்பு நீதிமன்றம் எண், 1 (மோட்டார் விபத்து உரிமை கோரல் தீர்ப்பாயம்), சேலம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNSA0C	Special Sub Court for MCOP-II, Salem	சிறப்பு சார்பு நீதிமன்றம் எண், 2 (மோட்டார் விபத்து உரிமை கோரல் தீர்ப்பாயம்), சேலம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNSA21	District Munsif cum Judicial Magistrate, Yercaud	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், ஏற்காடு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC09	8
TNSA11	Judicial Magistrate (FTC Level), Omalur	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் (விரைவு நீதிமன்றம்), ஓமலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC06	8
TNSA25	Special Court for trial of cases under SC/ST (PoA) Act, Salem	சிறப்பு மாவட்ட நீதிமன்றம், ஆதி திராவிடர் மற்றும் பழங்குடியினர் வன்கொடுமை தடுப்புச் சட்டம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC01	8
TNED03	Principal District Munsif, Erode	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம்,  ஈரோடு	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC01	10
TNSA1B	District Munsif cum Judicial Magistrate, Vazhapadi	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், வாழப்பாடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC07	8
TNSA1E	District Munsif cum Judicial Magistrate, Edappadi	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், எடப்பாடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC08	8
TNSA16	Sub Court, Mettur	சார்பு நீதிமன்றம், மேட்டுர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC02	8
TNSA17	District Munsif, Mettur	மாவட்ட உரிமையியல் நீதிமன்றம், மேட்டுர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC02	8
TNSA18	Judicial Magistrate, Mettur	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், மேட்டுர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC02	8
TNSA1A	Additional District Court (FTC), Mettur	கூடுதல் மாவட்ட நீதிமன்றம் (விரைவு நீதிமன்றம்), மேட்டுர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC02	8
TNSA26	Additional District Court, Attur	கூடுதல் மாவட்ட நீதிமன்றம், ஆத்துர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC03	8
TNSA12	Sub Court, Attur	சார்பு நீதிமன்றம், ஆத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC03	8
TNSA13	Principal District Munsif Court, Attur	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், ஆத்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSAC03	8
TNED1E	District Munsif, Anthiyur	மாவட்ட உரிமையியல் நீதிமன்றம், அந்தியூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC08	10
TNED13	District Munsif-CUM-Judicial Magistrate Court, Kodumudi	மாவட்ட உரிமையியல் மற்றும் குற்றவியல்  நீதிமன்றம், கொடுமுடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC07	10
TNED01	Principal District Court, Erode	முதன்மை மாவட்ட நீதிமன்றம்,  ஈரோடு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC01	10
TNED20	Judicial Magistrate, Perundurai	நீதித்துறை நடுவர் நீதிமன்றம், பெருந்துறை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC06	10
TNED1F	District Munsif, Perundurai	மாவட்ட உரிமையியல் நீதிமன்றம், பெருந்துறை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC06	10
TNED11	Sub Court, Perundurai	சார்பு நீதிமன்றம், பெருந்துறை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC06	10
TNED1C	Judicial Magistrate No.2, Bhavani	நீதித்துறை நடுவர் நீதிமன்றம் எண்.2, பவானி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC05	10
TNED14	Judicial Magistrate No.1, Bhavani	நீதித்துறை நடுவர் நீதிமன்றம் எண்.1, பவானி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC05	10
TNED0F	Principal District Munsif, Bhavani	மாவட்ட உரிமையியல் நீதிமன்றம், பவானி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC05	10
TNED0E	Sub Court, Bhavani	சார்பு நீதிமன்றம், பவானி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC05	10
TNED0D	IV Additional District Court, Bhavani	நான்காவது கூடுதல் மாவட்ட நீதிமன்றம்,  பவானி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC05	10
TNED0C	Judicial Magistrate No.2, Gobichettipalayam	நீதித்துறை நடுவர் நீதிமன்றம் எண்.2, கோபிசெட்டிபாளையம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC04	10
TNED0B	Judicial Magistrate No.1, Gobichettipalayam	நீதித்துறை நடுவர் நீதிமன்றம் எண்.1, கோபிசெட்டிபாளையம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC04	10
TNED0A	District Munsif, Gobichettipalayam	மாவட்ட உரிமையியல் நீதிமன்றம், கோபிசெட்டிபாளையம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC04	10
TNED09	Sub Court, Gobichettipalayam	சார்பு நீதிமன்றம், கோபிசெட்டிபாளையம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC04	10
TNED08	III Additional District Court, Gobichettipalayam	மூன்றாவது கூடுதல் மாவட்ட நீதிமன்றம், கோபிசெட்டிபாளையம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC04	10
TNED07	Judicial Magistrate, Sathyamangalam	நீதித்துறை நடுவர், சத்தியமங்கலம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC03	10
TNED06	District Munsif, Sathyamangalam	மாவட்ட உரிமையியல் நீதிமன்றம்,  சத்தியமங்கலம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC03	10
TNED05	Sub Court, Sathyamangalam	 சார்பு நீதிமன்றம், சத்தியமங்கலம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC03	10
TNED16	Judicial Magistrate Fast Track Court No.2, Erode	நீதித்துறை நடுவர் விரைவு நீதிமன்றம் எண்.2, ஈரோடு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC02	10
TNED15	Judicial Magistrate Fast Track Court No.1, Erode	நீதித்துறை நடுவர் விரைவு நீதிமன்றம் எண்.1, ஈரோடு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC02	10
TNED04	Chief Judicial Magistrate, Erode	தலைமை குற்றவியல் நீதிமன்றம்,  ஈரோடு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC02	10
TNTH02	Chief Judicial Magistrate Court, Theni	தலைமை நீதித்துறை நடுவர் நீதிமன்றம், தேனி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC01	25
TNED18	Special SubCourt ( To Deal with MCOP Cases), Erode	சிறப்பு சார்பு நீதிபதி, மோட்டார் வாகன வழக்குகளை விசாரிக்க சிறப்பு சார்பு நீதிமன்றம், ஈரோடு	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC02	10
TNED17	Special District Court ( To Deal with MCOP Cases), Erode	சிறப்பு மாவட்ட நீதிபதி, மோட்டார் வாகன வழக்குகளை விசாரிக்க சிறப்பு மாவட்ட நீதிமன்றம், ஈரோடு	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNEDC01	10
TNNS0F	Subordinate Court, Gudalur	சார்பு நீதிமன்றம், கூடலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC06	11
TNNS01	District Court, Udhagamandalam	மாவட்ட நீதிமன்றம், உதகமண்டலம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC01	11
TNNS02	Subordinate Court, Udhagamandalam	சார்பு நீதிமன்றம், உதகமண்டலம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC01	11
TNNS03	District Munsif Court, Udhagamandalam	உரிமையியல் நீதிமன்றம், உதகமண்டலம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC01	11
TNNS04	Judicial Magistrate Court, Udhagamandalam	குற்றவியல் நீதிமன்றம், உதகமண்டலம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC01	11
TNNS09	Fast Track Mahila Neethimandram, Udhagamandalam	மகளீர் விரைவு நீதிமன்றம், உதகமண்டலம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC01	11
TNNS0A	Family Court, Udhagamandalam	குடும்பநல நீதிமன்றம், உதகமண்டலம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC01	11
TNNS11	Additional Mahila Court, Udhagamandalam	கூடுதல் மகிளா நீதிமன்றம், உதகமண்டலம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC01	11
TNNS14	Chief Judicial Magistrate Court, Udhagamandalam	தலைமை குற்றவியல் நீதிமன்றம், உதகமண்டலம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC01	11
TNNS12	Labour Court, Udhagamandalam	தொழிலாளர் நல நீதிமன்றம், உதகமண்டலம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC02	11
TNNS10	Special Court for Land Grabbing Cases, Udhagamandalam	நில அபகரிப்பு நீதிமன்றம், உதகமண்டலம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC02	11
TNNS0E	Subordinate Court, Udhagamandalam	சார்பு நீதிமன்றம், குன்னூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC03	11
TNNS0B	District Munsif Court, Coonoor	உரிமையியல் நீதிமன்றம், குன்னூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC03	11
TNNS0C	Fast Track Court, Coonoor	விரைவு நீதிமன்றம், குன்னூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC03	11
TNNS05	Judicial Magistrate Court, Coonoor	குற்றவியல் நீதிமன்றம், குன்னூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC04	11
TNNS06	District Munsif-cum-Judicial Magistrate Court, Kotagiri	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், கோத்தகிரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC05	11
TNNS07	Principal District Munsif-cum-Judicial Magistrate Court  Complex,Gudalur	முதன்மை மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம்,கூடலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC06	11
TNNS08	Additional Munsif Court, Gudalur	கூடுதல் உரிமையியல் நீதிமன்றம், கூடலூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC06	11
TNNS0D	Judicial Magistrate Court  Complex,Pandalur	குற்றவியல் நடுவர் நீதிமன்ற வளாகம்,பந்தலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNSC07	11
TNCB0B	Fast Track Court at Magistrate Level - I, Coimbatore	விரைவு நீதிமன்றம் நடுவர் நிலை எண். I, கோயமுத்துார்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC01	12
TNCB0D	Prevention of Corruption Act Court, Coimbatore	ஊழல் தடுப்பு சட்ட வழக்குகளுக்கான சிறப்பு நீதிமன்றம், கோயமுத்துார்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC01	12
TNCB0A	Chief Judicial Magistrate, Coimbatore	தலைமை குற்றவியல் நடுவர் நீதிமன்றம், கோயமுத்துார்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC01	12
TNCB0F	Special Court to deal with MCOP, Coimbatore	சிறப்பு சார்பு நீதிமன்றம், மோட்டார் வாகன விபத்துகளுக்கான வழக்குகள், கோயமுத்துார்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC01	12
TNCB08	Principal Sub Court, Coimbatore	முதன்மை சார்பு நீதிமன்றம், கோயமுத்துார்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC01	12
TNCB25	Special Court in the cadre of District Judge for trial of cases under SC and ST (POA) Act Court, Coimbatore	பட்டியல் சாதியினர் மற்றும் பட்டியல் பழங்குடியினர் மீதான வன்கொடுமைகள் தடுப்புச் சட்டம், 1989, கோயமுத்துார்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC01	12
TNCB06	Special Sessions Court for trial of cases under the TNPID Act, Coimbatore	சிறப்பு நீதிமன்றம், தமிழ்நாடு முதலீட்டாளர் நலன் பாதுகாப்பு சட்ட வழக்குகள்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC01	12
TNCB02	CBI Court, Coimbatore	இரண்டாவது கூடுதல் மாவட்ட நீதிமன்றம் (சிபிஐ வழக்குகள்), கோயமுத்துார்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC01	12
TNCB13	Principal District Munsif Court,  Pollachi	 முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், பொள்ளாச்சி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC06	12
TNCB12	Judicial Magistrate Court - I, Pollachi	குற்றவியல் நடுவர் நீதிமன்றம் எண். 1, பொள்ளாச்சி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC06	12
TNCB24	District Munsif and Judicial Magistrate Court, Annur	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், அன்னூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC11	12
TNCB1C	District Munsif and Judicial Magistrate Court, Madukkarai	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், மதுக்கரை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC10	12
TNCD11	Judicial Magistrate Court No.II, Chidamabaram	நீதித்துறை நடுவர் நீதிமன்றம் எண்.II, சிதம்பரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC04	18
TNCB15	District Munsif cum Judicial Magistrate Court, Valparai	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், வால்பாறை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC09	12
TNCB1D	PRINCIPAL SPECIAL COURT FOR EXCLUSIVE TRIAL OF CASES UNDER POCSO ACT, COIMBATORE	சிறார் பாலியல் வன்கொடுமை தடுப்பு சட்டம்(போக்சோ) முதன்மை சிறப்பு நீதிமன்றம், கோயமுத்துார்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC01	12
TNCB1A	Judicial Magistrate Court, Sulur	குற்றவியல் நடுவர் நீதிமன்றம், சூலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC08	12
TNCB1B	District Munsif, Sulur	மாவட்ட உரிமையியல் நீதிமன்றம், சூலூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC08	12
TNCB05	Family Court, Coimbatore	குடும்ப நல நீதிமன்றம், கோயம்புத்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC01	12
TNCB04	Labour Court, Coimbatore	தொழிலாளர் நீதிமன்றம், கோயம்புத்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC01	12
TNCB03	Additional District and Special Court for trial of cases under the EC Act, Coimbatore	கூடுதல் மாவட்ட நீதிமன்றம் மற்றும் இன்றியமையா பண்டங்கள் சட்ட வழக்குகளுக்கான தனி நீதிமன்றம், கோயம்புத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC01	12
TNCB01	Principal District Court, Coimbatore	முதன்மை மாவட்ட நீதிமன்றம், கோயம்புத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC01	12
TNCB1F	Judicial Magistrate, Mettupalayam	குற்றவியல் நடுவர் நீதிமன்றம், மேட்டுப்பாளையம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC04	12
TNCB1E	District Munsif,Mettupalayam	மாவட்ட உரிமையியல் நீதிமன்றம், மேட்டுப்பாளையம்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC04	12
TNCB11	Sub Court Pollachi	சார்பு நீதிமன்றம், பொள்ளாச்சி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC05	12
TNCB19	Sub Court, Mettupalayam	சார்பு நீதிமன்றம், மேட்டுப்பாளையம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC04	12
TNCB23	Commercial Court in the cadre of Senior Civil Judge, Coimbatore	சார்பு நீதிபதி பதவியில் வணிக நீதிமன்றம், கோயம்புத்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC03	12
TNCB22	Commercial Court in the cadre of District Judge, Coimbatore	மாவட்ட நீதிபதி பதவியில் வணிக நீதிமன்றம், கோயம்புத்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC03	12
TNCB0E	Sessions Court for trial of Bomb Blast Cases, Coimbatore	குண்டு வெடிப்புகளுக்கான சிறப்பு நீதிமன்றம், கோயமுத்துார்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC02	12
TNCB09	Principal District Munsif, Coimbatore	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், கோயமுத்துார்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC01	12
TNCB0C	Fast Track Court at Magistrate Level - II, Coimbatore	விரைவு நீதிமன்றம் நடுவர் நிலை எண். II, கோயமுத்துார்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCBC01	12
TNDG0F	District Munsif Court, Oddanchathiram	மாவட்ட உரிமையியல் நீதிமன்றம், ஒட்டன்சத்திரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC03	13
TNDG13	Judicial Magistrate Court, Oddanchathiram	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், ஒட்டன்சத்திரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC03	13
TNDG19	Subordinate Court, Oddanchathiram	சார்பு நீதிமன்றம், ஒட்டன்சத்திரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC03	13
TNDG0A	Fast Track Court (Magisterial Level), Palani	விரைவு குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்,பழனி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC02	13
TNDG09	Judicial Magistrate Court, Palani	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்,பழனி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC02	13
TNDG08	District Munsif Court, Palani	மாவட்ட உரிமையியல் நீதிமன்றம்,பழனி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC02	13
TNDG07	Principal Sub Court, Palani	முதன்மை சார்பு நீதிமன்றம், பழனி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC02	13
TNDG12	Additional District Court(FTC),Palani	கூடுதல் மாவட்ட நீதிமன்றம் (விரைவு), பழனி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC02	13
TNDG06	Principal District Munsif Court, Dindigul	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், திண்டுக்கல்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13
TNDG05	Special sub court for Mcop cases, Dindigul	மோட்டார் விபத்து வழக்குகளுக்கான சிறப்பு சார்பு நீதிமன்றம், திண்டுக்கல்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13
TNDG04	Principal Sub Court, Dindigul	முதன்மை சார்பு நீதிமன்றம், திண்டுக்கல்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13
TNDG03	Chief Judicial Magistrate Court, Dindigul	தலைமை குற்றவியல்  நடுவர் நீதிமன்றம், திண்டுக்கல்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13
TNDG1C	Special Court For Exclusive Trail Of Cases Under Pocso Act, Dindigul	பாலியல் குற்றங்களிலிருந்து குழந்தைகளை பாதுகாக்கும் வழக்கு விசாரனை முதன்மை சிறப்பு நீதிமன்றம், திண்டுக்கல்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13
TNPD14	Additional Mahila Court, Pudukkottai	கூடுதல் மகிளா நீதிமன்றம், புதுக்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22
TNDG17	Special Sessions Court For Sc/St (POA) Act Cases, Dindigul	பட்டியலிட்ட வகுப்பினர் மற்றும் தாழ்த்தப்பட்ட பழங்குடியினருக்கு எதிரான வன்கொடுமை தடுப்பு சிறப்பு நீதிமன்றம், திண்டுக்கல்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13
TNDG14	Fast Track Mahila Court, Dindigul	விரைவு மகளிர் நீதிமன்றம், திண்டுக்கல்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13
TNDG02	Family Court,Dindigul	குடும்பநல நீதிமன்றம், திண்டுக்கல்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13
TNDG0E	Judicial Magistrate Court, Nilakottai	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், நிலக்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC09	13
TNDG01	Principal District Court, Dindigul	முதன்மை மாவட்ட நீதிமன்றம், திண்டுக்கல்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC01	13
TNDG0D	District Munsif Court, Nilakottai	மாவட்ட உரிமையியல் நீதிமன்றம்,நிலக்கோட்டை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC08	13
TNDG18	District Munsif – Cum – Judicial Magistrate Court, Athoor	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், ஆத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC07	13
TNDG10	District Munsif – Cum – Judicial Magistrate Court, Natham	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், நத்தம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC06	13
TNDG1A	Judicial Magistrate Court No – II, Kodaikanal	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண் - 2, கொடைக்கானல்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC05	13
TNDG11	District Munsif – Cum – Judicial Magistrate Court, No – I, Kodaikanal	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண் - 1, கொடைக்கானல்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC05	13
TNDG0C	Additional District Munsif Cum Judicial Magistrate Court, Vedasandur	கூடுதல் மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், வேடசந்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC04	13
TNDG16	Principal District Munsif Court, Vedasandur	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், வேடசந்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC04	13
TNDG0B	Subordinate Court, Vedasandur	சார்பு நீதிமன்றம், வேடசந்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNDGC04	13
TNKR0B	Judicial Magistrate No.II Court, Kulithalai	குற்றவியல் நடுவர் நீதிமன்றம் எண் 2, குளித்தலை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKRC02	14
TNKR11	District Munsif-cum-Judicial Magistrate Court, Krishnarayapuram.	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், கிருஷ்ணராயபுரம்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKRC05	14
TNKR0D	District Munsif-cum-Judicial Magistrate Court, Aravakurichi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், அரவக்குறிச்சி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKRC03	14
TNKR01	District Court, Karur	முதன்மை மாவட்ட நீதிமன்றம், கரூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKRC01	14
TNKR0C	Family Court, Karur	குடும்ப நல நீதிமன்றம், கரூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKRC01	14
TNKR05	Fast Track Mahila Court, Karur	விரைவு மகளிர் நீதிமன்றம், கரூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKRC01	14
TNKR02	Chief Judicial Magistrate Court, Karur.	தலைமை குற்றவியல் நீதிமன்றம், கரூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKRC01	14
TNKR03	Principal Sub Court, Karur	முதன்மை சார்பு நீதிமன்றம், கரூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKRC01	14
TNKR04	Principal District Munsif Court, Karur	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், கரூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKRC01	14
TNKR06	Fast track Court@Magistrate Level Court, Karur	குற்றவியல் நடுவர் விரைவு நீதிமன்றம், கரூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKRC01	14
TNKR07	Special Court for Exclusive trial for Land Grabbing Cases, Karur	நில அபகரிப்பு சிறப்பு நீதிமன்றம், கரூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKRC01	14
TNKR10	Additional Mahila@Judicial Magistrate No.I Court, Karur	குற்றவியல் நடுவா், கூடுதல் மகளிா் நீதிமன்றம், கரூர்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKRC04	14
TNKR08	Sub Court, Kulithalai	சாா்பு நீதிமன்றம், குளித்தலை.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKRC02	14
TNKR09	Principal District Munsif Court, Kulithalai	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், குளித்தலை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKRC02	14
TNKR0A	Judicial Magistrate No.I Court, Kulithalai	குற்றவியல் நடுவர் நீதிமன்றம் எண் 1, குளித்தலை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKRC02	14
TNTP1A	Sub Court, Manapparai	சார்பு  நீதிமன்றம், மணப்பாறை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC05	15
TNTP07	Special Sub Court MCOP cases, Tiruchirappalli 	சிறப்பு சார்பு  நீதிமன்றம்( மோட்டார் வாகன விபத்து வழக்குகள்), திருச்சிராப்பள்ளி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC01	15
TNTH0F	Mahalir Neethi Mandram, Theni	மகளிர் நீதி மன்றம், தேனி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC01	25
TNTP08	Prevention of Corruption Court Establishment, Tiruchirappalli	ஊழல் தடுப்பு மற்றும் கண்காணிப்பு நீதிமன்றம், திருச்சிராப்பள்ளி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC01	15
TNTP0C	Special District Court MCOP cases, Tiruchirappalli	சிறப்பு மாவட்ட நீதிமன்றம்( மோட்டார் வாகன விபத்து வழக்குகள்), திருச்சிராப்பள்ளி\n	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC01	15
TNTP14	Family Court, Tiruchirappalli	குடும்பநல நீதிமன்றம், திருச்சிராப்பள்ளி\n	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC01	15
TNTP1B	Mahila Court Establishment, Tiruchirappalli	மகிளிர் நீதிமன்றம், திருச்சிராப்பள்ளி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC01	15
TNTP18	Sub Court, Lalgudi	சார்பு  நீதிமன்றம், லால்குடி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC02	15
TNTP17	Principal District Munsif Court Lalgudi	மாவட்ட உரிமையியல் நீதிமன்றம், லால்குடி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC02	15
TNTP16	Judicial Magistrate Court, Lalgudi	குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், லால்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC02	15
TNTP15	Sub Court, Thuraiyur	சார்பு  நீதிமன்றம், துறையூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC03	15
TNTP12	District Munsif Court, Thuraiyur	மாவட்ட உரிமையியல் நீதிமன்றம், துறையூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC03	15
TNTP13	Judicial Magistrate Court, Thuraiyur	குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், துறையூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC03	15
TNTP0D	District Munsif Court, Musiri	மாவட்ட உரிமையியல் நீதிமன்றம், முசிறி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC04	15
TNTP0E	Judicial Magistrate Court, Musiri	குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், முசிறி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC04	15
TNTP0F	District Munsif Court, Manapparai	மாவட்ட உரிமையியல் நீதிமன்றம், மணப்பாறை.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC05	15
TNTP10	Judicial Magistrate Court, Manapparai	குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், மணப்பாறை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC05	15
TNTP19	District Munsif cum Judicial Magistrate Court, Srirangam	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், திருவரங்கம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC06	15
TNTP1C	District Munsif cum Judicial Magistrate Court, Thottiyam	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை  நடுவா் நீதிமன்றம், தொட்டியம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC07	15
TNTP1E	Sub Court, Musiri	சார்பு  நீதிமன்றம், முசிறி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC08	15
TNTP09	SPECIAL COURT TO TRY LAND GRABBING CASES, Tiruchirappalli	நில அபகரிப்பு வழக்குகளை விசாரிக்க சிறப்பு நீதிமன்றம், திருச்சிராப்பள்ளி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC01	15
TNTP01	Principal District and Session Court, Tiruchirappalli	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிமன்றம், திருச்சிராப்பள்ளி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC01	15
TNTP02	Labour Court, Tiruchirappalli 	தொழிலாளர் நீதிமன்றம், திருச்சிராப்பள்ளி 	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC01	15
TNTP03	Chief Judicial Magistrate Court, Tiruchirappalli 	தலைமை குற்றவியல் நீதித்துறை நடுவா் நீதிமன்றம், திருச்சிராப்பள்ளி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC01	15
TNTP04	Principal Sub Court, Tiruchirappalli 	முதன்மை  சார்பு நீதிமன்றம், திருச்சிராப்பள்ளி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC01	15
TNTP05	District Munsif Courts, Tiruchirappalli	மாவட்ட உரிமையியல் நீதிமன்றம், திருச்சிராப்பள்ளி\n	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTPC01	15
TNPB07	FAMILY COURT, PERAMBALUR.	குடும்ப நலநீதிமன்றம், பெரம்பலூர்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPBC01	16
TNPB08	SPECIAL COURT FOR SC/ST COURT, PERAMBALUR	சிறப்பு குற்றவியல் எஸ்.சி/எஸ்.டி நீதிமன்றம், பெரம்பலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPBC01	16
TNPB09	DISTRICT MUNSIF cum JUDICIAL MAGISTRATE COURT - KUNNAM	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதிமன்றம் - குன்னம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPBC03	16
TNCD0B	Principal Sub Court, Virudhachalam	முதன்மை சார்பு நீதிமன்றம்,  விருத்தாசலம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC03	18
TNPB01	Prl. DISTRICT AND SESSIONS COURT AND MAHILA COURT.	முதன்மை மாவட்ட அமர்வு மற்றும் மகிளா நீதிமன்றம்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPBC01	16
TNPB02	CJM, JM, AMC JM COURTS, PERAMBALUR	தலைமைக் குற்றவியல், நீதித்துறை நடுவர் நீதிமன்றங்கள்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPBC01	16
TNPB03	SUBORDINATE COURT, PERAMBALUR.	சார்பு நீதிமன்றம், பெரம்பலூர்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPBC01	16
TNPB04	PDM & ADM COURTS, PERAMBALUR.	முதன்மை (ம) கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், பெரம்பலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPBC01	16
TNPB05	LAND GRABBING CASES COURT, PERAMBALUR	நில அபகரிப்பு வழக்குகள் நீதிமன்றம், பெரம்பலூர்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPBC01	16
PYME01	Sub Court,Mahe	சாா்பு நீதிமன்றம்,மாஹே.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	PYMEC03	41
TNPB06	DISTRICT MUNSIF cum JUDICIAL MAGISTRATE - VEPPANTHATTAI	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதிமன்றம் - வேப்பந்தட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPBC02	16
TNAL07	Judicial Magistrate No.1 Court, Jayankondam	குற்றவியல் நீதிமன்றம்-1, ஜெயங்கொண்டம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNALC05	17
TNAL02	Principal Sub Court, Ariyalur	முதன்மை சாா்பு நீதிமன்றம்,  அரியலூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNALC01	17
TNAL0A	Sub court, Jayankondam	சாா்பு நீதிமன்றம், ஜெயங்கொண்டம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNALC05	17
TNAL04	Chief Judicial Magistrate Court, Ariyalur	தலைமை குற்றவியல் நீதிமன்றம்,  அரியலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNALC03	17
TNAL03	Principal District Munsif Court, Ariyalur	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம், அரியலூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNALC01	17
TNAL06	Special Court, Jayankondam	சிறப்பு நீதிமன்றம்,ஜெயங்கொண்டம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNALC05	17
TNAL08	Family Court, Ariyalur	குடும்பநல நீதிமன்றம்,  அரியலூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNALC04	17
TNAL05	Additional District Munsif Court 	கூடுதல் மாவட்ட உாிமையியல் நீதிமன்றம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNALC05	17
TNAL0E	DM Cum JM Court, Sendurai	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், செந்துறை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNALC06	17
TNAL01	Principal District Court, Ariyalur	முதன்மை மாவட்ட நீதிமன்றம், அரியலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2025-04-15 15:50:58.58206+05:30	TNALC01	17
TNAL0B	Judicial Magistrate No.2 Court, Jayankondam	குற்றவியல் நீதிமன்றம்-2, ஜெயங்கொண்டம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNALC05	17
TNCD16	District Musif cum Judicial Magistrate Court, Parangipettai	மாவட்ட உரிமையியல் மற்றும்  நீதித்துறை நடுவர்  நீதிமன்றம், பரங்கிப்பேட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC08	18
TNCD01	Principal District Court, Cuddalore	முதன்மை மாவட்ட நீதிமன்றம், கடலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-12-30 13:05:52.395077+05:30	TNCDC01	18
TNCD1E	Family Court, Cuddalore	குடும்பநல நீதிமன்றம், கடலூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC02	18
TNCD04	Principal District Munsif Court, Cuddalore	முதன்மை மாவட்ட  உரிமையியல்  நீதிமன்றம், கடலூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC01	18
TNCD21	Special District Court for SC/ST(POA) Act, Cases, Cuddalore	சிறப்பு மாவட்ட நீதிமன்றம், பட்டியல் இனத்தவர் மற்றும் பழங்குடியினர் (வன்கொடுமைகள்  தடுப்பு) சட்டம், கடலூர். 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC01	18
TNCD02	Labour Court, Cuddalore	தொழிலாளர் நீதிமன்றம், கடலூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC02	18
TNCD05	Mahila Court, Cuddalore	மகிளா நீதிமன்றம், கடலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC02	18
TNCD22	Special District Court for Pocso Act, Cases, Cuddalore	சிறப்பு  நீதிமன்றம்,போக்சோ வழக்குகள்,  கடலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC02	18
TNCD27	Special District Court to deal with MCOP Cases,Cuddalore	சிறப்பு மாவட்ட நீதிமன்றம், மோட்டார்  வாகன விபத்து  கோரிக்கைத்  தீர்ப்பாயம்,  கடலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC02	18
TNCD06	Chief Judicial Magistrate Court, Cuddalore	தலைமை நீதித்துறை நடுவர் நீதிமன்றம், கடலூர்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC02	18
TNCD03	Principal Sub Court,Cuddalore	முதன்மை  சார்பு நீதிமன்றம், கடலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC02	18
TNCD17	Special Sub Court to deal with MCOP Cases,Cuddalore	சிறப்பு சார்பு நீதிமன்றம்,  மோட்டார் வாகன விபத்து கோருரிமை தீர்ப்பாயம்,  கடலூர் 	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC02	18
TNCD18	Special Sub Court to deal with LAOP Cases,Cuddalore	சிறப்பு சார்பு நீதிமன்றம், நில எடுப்பு வழக்குகள், கடலூர். 	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC02	18
TNCD0A	III Additional District and Sessions Court, Virudhacahalam	மூன்றாவது  கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம், விருத்தாசலம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC03	18
TNTV10	Family Court, Mannargudi	குடும்பநல நீதிமன்றம், மன்னார்குடி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC03	20
TNCD0C	Principal District Munsif Court, Virudhachalam	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், விருத்தாசலம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC03	18
TNCD0D	Judicial Magistrate Court, Virudhachalam	நீதித்துறை நடுவர் நீதிமன்றம்,  விருத்தாசலம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC03	18
TNCD0E	II Additional District and Sessions Court, Chidambaram	 இரண்டாவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம், சிதம்பரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC04	18
TNCD0F	Sub Court, Chidambaram	 சார்பு நீதிமன்றம்,  சிதம்பரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC04	18
TNCD10	Principal District Munsif Court, Chidamabaram	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், சிதம்பரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC04	18
TNCD12	Judicial Magistrate Court No.I, Chidamabaram	நீதித்துறை நடுவர் நீதிமன்றம் எண்.I, சிதம்பரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC04	18
TNCD07	Sub Court, Panruti	சார்பு நீதிமன்றம்,  பண்ருட்டி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC05	18
TNCD08	District Munsif Court, Panruti	மாவட்ட உரிமையியல்  நீதிமன்றம், பண்ருட்டி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC05	18
TNCD09	Judicial Magistrate Court, Panruti	நீதித்துறை நடுவர் நீதிமன்றம், பண்ருட்டி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC05	18
TNCD1A	Sub Court, Tittakudi	சார்பு நீதிமன்றம்,  திட்டக்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC06	18
TNCD23	Judicial Magistrate Court, Tittakudi	நீதித்துறை நடுவர் நீதிமன்றம்,  திட்டக்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC06	18
TNCD24	Principal District Munsif Court, Tittakudi	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், திட்டக்குடி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC06	18
TNCD14	Sub Court, Neyveli	சார்பு நீதிமன்றம், நெய்வேலி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC07	18
TNCD15	District Musif cum Judicial Magistrate Court, Neyveli	மாவட்ட உரிமையியல் மற்றும்  நீதித்துறை நடுவர்  நீதிமன்றம், நெய்வேலி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC07	18
TNCD19	District Musif cum Judicial Magistrate Court, Kattumannarkoil	மாவட்ட உரிமையியல் மற்றும்  நீதித்துறை நடுவர்  நீதிமன்றம், காட்டுமன்னார்கோயில்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC09	18
TNCD1F	District Musif cum Judicial Magistrate Court, Kurinjipadi	மாவட்ட உரிமையியல் மற்றும்  நீதித்துறை நடுவர்  நீதிமன்றம், குறிஞ்சிப்பாடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCDC10	18
TNNG18	District Munsif cum Judicial Magistrate Court, Thirukkuvalai	மாவட்ட உாிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், திருக்குவளை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNGC01	19
TNNG14	Special Court under POCSO Act, Nagapattinam	போக்சோ சட்டத்தின் கீழ் சிறப்பு நீதிமன்றம், நாகப்பட்டினம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNGC01	19
TNNG12	Judicial Magistrate (Additional Mahila Court), Nagapattinam	குற்றவியல் நடுவர் (கூடுதல் மகளிர் நீதிமன்றம்), நாகப்பட்டினம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNGC01	19
TNNG11	Family Court,Nagapattinam	குடும்பநல நீதிமன்றம், நாகப்பட்டினம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNGC01	19
TNNG01	Principal District Court, Nagapattinam	முதன்மை மாவட்ட நீதிமன்றம், நாகப்பட்டினம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNGC01	19
TNNG09	Fast Track Mahila Court, Nagapattinam	விரைவு மகளிர் நீதிமன்றம், நாகப்பட்டினம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNGC01	19
TNNG08	Judicial Magistrate-Fast Track Court,Nagapattinam	குற்றவியல் நடுவர் விரைவு நீதிமன்றம், நாகப்பட்டினம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNGC01	19
TNNG16	District Munsif cum Judicial Magistrate Court, Kilvelur	மாவட்ட உாிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், கீழ்வேளூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNGC03	19
TNNG05	District Munsif cum Judicial Magistrate Court, Vedaranyam	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், வேதாரண்யம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNGC02	19
TNNG04	District Munsif Court,Nagapattinam	மாவட்ட உாிமையியல் நீதிமன்றம், நாகப்பட்டினம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNGC01	19
TNNG03	Sub Court,Nagapattinam	சாா்பு நீதிமன்றம், நாகப்பட்டினம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNGC01	19
TNNG02	Chief Judicial Magistrate Court,Nagapattinam	தலைமை குற்றவியல் நீதிமன்றம், நாகப்பட்டினம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNNGC01	19
TNTV14	Subordinate Court, Thiruthuraipoondi	சார்பு நீதிமன்றம், திருத்துறைப்பூண்டி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC06	20
TNTV07	Judicial Magistrate No. I Court, Mannargudi	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண். 1, மன்னார்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC05	20
TNTV06	District Munsif Court, Mannargudi	மாவட்ட உரிமையியல் நீதிமன்றம், மன்னார்குடி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC04	20
TNTV05	Subordinate Court, Mannargudi	சார்பு நீதிமன்றம், மன்னார்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC03	20
TNTV01	Principal District Court, Tiruvarur	முதன்மை மாவட்ட நீதிமன்றம், திருவாரூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC01	20
TNTV15	District Munsif – Cum – Judicial Magistrate Court, Kodavasal	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், குடவாசல்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC10	20
TNTV09	District Munsif – Cum – Judicial Magistrate Court, Valangaiman	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், வலங்கைமான்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC09	20
TNTV08	District Munsif – Cum – Judicial Magistrate Court, Nannilam	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், நன்னிலம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC08	20
TNTV0F	District Munsif – Cum – Judicial Magistrate Court, Needamangalam	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், நீடாமங்கலம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC07	20
TNTV0B	Judicial Magistrate Court, Thiruthuraipoondi	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்,திருத்துறைப்பூண்டி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC06	20
TNTV0D	Fast Track Court(Judicial Magistrate Level), Thiruthuraipoondi	விரைவு நீதிமன்றம், திருத்துறைப்பூண்டி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC06	20
TNTV0A	District Munsif Court, Thiruthuraipoondi	மாவட்ட உரிமையியல் நீதிமன்றம், திருத்துறைப்பூண்டி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC06	20
TNTV13	Additional Mahila Court(JM level), Tiruvarur	கூடுதல் மகளிர் நீதிமன்றம்(குற்றவியல் நீதித்துறை நடுவர்), திருவாரூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC02	20
TNTV04	District Munsif Court, Tiruvarur	மாவட்ட உரிமையியல் நீதிமன்றம், திருவாரூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC01	20
TNTV03	Subordinate Court, Tiruvarur	சார்பு நீதிமன்றம், திருவாரூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC01	20
TNTV02	Chief Judicial Magistrate Court, Tiruvarur	தலைமை குற்றவியல்  நடுவர் நீதிமன்றம், திருவாரூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC01	20
TNTV0C	Fast Track Mahila Court, Tiruvarur	விரைவு மகளிர் நீதிமன்றம், திருவாரூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTVC01	20
TNPD0A	District Munsif cum Judicial Magistrate Court, Thirumayam	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், திருமயம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC06	22
TNPD19	Sub Court, Thirumayam	சாா்பு நீதிமன்றம், திருமயம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC06	22
TNPD1E	District Munsif cum Judicial Magistrate Court, Viralimalai	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், விராலிமலை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC13	22
TNPD1C	District Munsif cum Judicial Magistrate Court, Manamelkudi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், மணமேல்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC12	22
TNPD1B	District Munsif cum Judicial Magistrate Court, Karambakudi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், கறம்பக்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC11	22
TNPD1A	District Munsif cum Judicial Magistrate Court, Ponnamaravathy	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், பொன்னமராவதி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC10	22
TNPD11	District Munsif cum Judicial Magistrate Court, Gandharvakottai	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், கந்தர்வக்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC09	22
TNPD06	District Munsif cum Judicial Magistrate Court, Alangudi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், ஆலங்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC08	22
TNPD12	District Munsif cum Judicial Magistrate Court, Illuppur	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், இலுப்பூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC07	22
TNPD1D	District Munsif cum Judicial Magistrate Court, Aavudaiyarkovil	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம், ஆவுடையார்கோவில்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC14	22
TNPD01	Principal and session District court, Pudukkottai 	முதன்மை மற்றும் அமர்வு மாவட்ட நீதிமன்றம், புதுக்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22
TNPD02	Chief Judicial Magistrate Court, Pudukottai	தலைமை குற்றவியல் நீதிமன்றம், புதுக்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22
TNPD03	Principal Sub Court, Pudukkottai	முதன்மை சாா்பு நீதிமன்றம், புதுக்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22
TNPD04	District Munsif Court, Pudukkottai	மாவட்ட உாிமையியல்  நீதிமன்றம்,	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22
TNPD0F	Judicial Magistrate – 2,  Pudukottai	குற்றவியல் நடுவா் நீதிமன்றம் எண் - 2, புதுக்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22
TNPD0G	Additional Sub Court, Pudukkottai	கூடுதல்  சாா்பு நீதிமன்றம், புதுக்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22
TNPD13	Special Sessions Court, Adi Dravidian and Tribal Atrocities Prevention Special Court,  Pudukkottai	சிறப்பு அமர்வு நீதிமன்றம்,  ஆதிதிராவிடர் மற்றும் பழங்குடியினர் வன்கொடுமை தடுப்பு சிறப்பு நீதிமன்றம், புதுக்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22
TNPD16	Family Court, Pudukkottai	குடும்பநல நீதிமன்றம், புதுக்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC01	22
TNPD07	Mahila Court, Pudukkottai	மகளிர் நீதிமன்றம்,  புதுக்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC02	22
TNPD08	District Munsif Court, Aranthangi	மாவட்ட உாிமையியல் நீதிமன்றம், அறந்தாங்கி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC03	22
TNPD09	Judicial Magistrate Court,  Aranthangi	குற்றவியல் நடுவா் நீதிமன்றம், அறந்தாங்கி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC03	22
TNPD0D	Sub Court,  Aranthangi	சாா்பு நீதிமன்றம், அறந்தாங்கி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC03	22
TNPD0B	District Munsif Court, Keeranur 	மாவட்ட உாிமையியல் நீதிமன்றம், கீரனூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC04	22
TNPD0C	Judicial Magistrate Court,  Keeranur 	குற்றவியல் நடுவா் நீதிமன்றம், கீரனூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNPDC05	22
TNSV04	District Munsif Court, Sivagangai	மாவட்ட உரிமையியல் நீதிமன்றம், சிவகங்கை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC01	23
TNSV0D	Fast Track Mahila-Magalir Neethi Mandram, Sivagangai	 மகளீர் விரைவு நீதிமன்றம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC01	23
TNSV03	Sub Court, Sivagangai	சார்பு நீதிமன்றம், சிவகங்கை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC01	23
TNSV0E	Special Sessions Court For Sc/St (POA) Act Cases, Sivagangai	பட்டியலிட்ட வகுப்பினர் மற்றும் தாழ்த்தப்பட்ட பழங்குடியினருக்கு எதிரான வன்கொடுமை தடுப்பு சிறப்பு நீதிமன்றம், சிவகங்கை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC01	23
TNSV0F	Family Court, Sivagangai	குடும்ப நல நீதிமன்றம், சிவகங்கை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC01	23
TNSV10	Special Court For Trial Of Cases Under Prevention Of Corruption Act	ஊழல் தடுப்பு சிறப்பு நீதிமன்றம், சிவகங்கை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC01	23
TNSV18	Additional Mahila Court( Judicial Magistrate Level), Sivagangai	கூடுதல் மகளீர் நீதிமன்றம் (நீதித்துறை நடுவர் நிலை), சிவகங்கை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC01	23
TNSV17	Special Court For Exclusive Trial Of Cases Under The Pocso Act, 2012, Sivagangai	பாலியல் குற்றங்களிலிருந்து குழந்தைகளை பாதுகாக்கும் வழக்கு விசாரனை முதன்மை சிறப்பு நீதிமன்றம், சிவகங்கை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC02	23
TNSV05	Sub Court, Devakottai	சார்பு நீதிமன்றம் தேவகோட்டை 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC03	23
TNSV13	District Munsif Court, Devakottai	மாவட்ட உரிமையியல் நீதிமன்றம், தேவகோட்டை 	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC03	23
TNSV07	Judicial Magistrate Court, Devakottai	நீதித்துறை நடுவர் நீதிமன்றம், தேவகோட்டை 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC03	23
TNSV0A	Principal District Munsif Cum Judicial Magistrate Court,  Thiruppathur 	முதன்மை மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், திருப்பத்துார் 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC04	23
TNSV1C	Judicial Magistrate Court , Manamadurai	நீதித்துறை நடுவர் நீதிமன்றம், மானாமதுரை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC09	23
TNSV14	Sub Court , Manamadurai	சார்பு நீதிமன்றம், மானாமதுரை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC10	23
TNSV08	District Munsif Court , Manamadurai	மாவட்ட உரிமையியல் நீதிமன்றம், மானாமதுரை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC09	23
TNSV0C	District Munsif Cum Judicial Magistrate Court, Ilayangudi	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், இளையான்குடி 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC05	23
TNSV19	Judicial Magistrate Court, Karaikudi	நீதித்துறை நடுவர் நீதிமன்றம், காரைக்குடி 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC08	23
TNSV02	Chief Judicial Magistrate Court, Sivagangai	தலைமை குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், சிவகங்கை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC01	23
TNSV1A	District Munsif Court, Karaikudi	மாவட்ட உரிமையியல் நீதிமன்றம், காரைக்குடி 	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC08	23
TNSV01	Principal District And Sessions Court, Sivagangai	முதன்மை மாவட்ட மற்றம் அமர்வு நிதிமன்றம், சிவகங்கை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC01	23
TNSV15	District Munsif Cum Judicial Magistrate Court, Thiruppuvanam 	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், திருப்புவனம் 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC06	23
TNSV16	District Munsif Cum Judicial Magistrate Court, Singampunari 	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், சிங்கம்புணரி 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC07	23
TNTH03	Subordinate Court, Theni	சார்பு நீதிமன்றம், தேனி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC01	25
TNSV12	Judicial Magistrate, Fast Track Court, Karaikudi	நீதித்துறை நடுவர், விரைவு நீதிமன்றம், காரைக்குடி 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNSVC08	23
TNMD08	PRINCIPAL SUB COURT, MADURAI	முதன்மை சார்பு நீதிமன்றம், மதுரை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD0C	ADDITIONAL SUB COURT, MADURAI	கூடுதல் சார்பு நீதிமன்றம், மதுரை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD0E	SPECIAL SUB COURT FOR MCOP CASES, MADURAI	சிறப்பு சார்பு நீதிமன்றம், மோட்டார் வாகன விபத்து காப்பீட்டு வழக்குகள் மதுரை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD02	II ADDITIONAL DISTRICT JUDGE FOR CBI CASES, MADURAI	இரண்டாவது கூடுதல் மாவட்ட அமர்வு நீதிமன்றம்,மதுரை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD07	CHIEF JUDICIAL MAGISTRATE, MADURAI	தலைமை குற்றவியல் நீதிமன்றம், மதுரை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD0F	SPECIAL JUDGE FOR TRIAL OF PREVENTION CORRUPTION, MADURAI	ஊழல் தடுப்புச் சட்டத்தின் கீழ் வழக்குகளின் விசாரணை சிறப்பு  நீதிமன்றம் மதுரை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD25	SPECIAL COURT FOR EXCLUSIVE TRAIL OF CASES UNDER POCSO ACT, MADURAI	போக்சோ சட்டத்தின் கீழான வழக்குகளுக்கான சிறப்பு நீதிமன்றம், மதுரை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD0A	PRINCIPAL DISTRICT MUNSIF, MADURAI	மாவட்ட உரிமையியல் நீதிமன்றம், மதுரை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD0B	DISTRICT MUNSIF TALUK, MADURAI	மாவட்ட உரிமையியல் நீதிமன்றம், தாலுக்கா மதுரை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD20	FAST TRACK JM LEVEL 1, MADURAI	விரைவு நீதித்துறை நடுவர் நீதிமன்றம் எண் 1, மதுரை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD26	SPECIAL DISTRICT COURT TO DEAL WITH THE CASES OF OFFENCES IN THE MINES AND MINERALS (D AND R) ACT, MADURAI	சுரங்கங்கள் மற்றும் தாதுப்பொருட்களின் விதிகளுக்கு முரணான குற்ற வழக்குகளை கையாள்வதற்காக 2015)சிறப்பு நீதிமன்றம்,மதுரை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD1D	SUB COURT, TIRUMANGALAM	சார்பு நீதிமன்றம், திருமங்கலம் 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC02	24
TNMD13	DISTRICT MUNSIF, TIRUMANGALAM	மாவட்ட உரிமையியல் நீதிமன்றம், திருமங்கலம் 	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC03	24
TNMD14	JUDICIAL MAGISTRATE, TIRUMANGALAM	குற்றவியல் நீதிமன்றம், திருமங்கலம் 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC04	24
TNMD23	SUB COURT, MELUR	சார்பு நீதிமன்றம், மேலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC05	24
TNMD15	DISTRICT MUNSIF COURT, MELUR	மாவட்ட உரிமையியல் நீதிமன்றம், மேலூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC05	24
TNMD16	JUDICIAL MAGISTRATE, MELUR	நீதித்துறை நடுவர் நீதிமன்றம், மேலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC06	24
TNMD24	SUB COURT, USILAMPATTI	சார்பு நீதிமன்றம்,  உசிலம்பட்டி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC07	24
TNMD17	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE 1, USILAMPATTI	உரிமையியல் மற்றும்நீதித்துறை நடுவர் நீதிமன்றம், உசிலம்பட்டி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC07	24
TNMD18	JUDICIAL MAGISTRATE NO 2, USILAMPATTI	நீதித்துறை நடுவர் நீதிமன்றம்,  உசிலம்பட்டி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC07	24
TNMD1F	DISTRICT MUNSIF, VADIPATTI	மாவட்ட உரிமையியல் நீதிமன்றம்,\nவாடிப்பட்டி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC08	24
TNMD1E	JUDICIAL MAGISTRATE, VADIPATTI	நீதித்துறை நடுவர் நீதிமன்றம், \nவாடிப்பட்டி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC08	24
TNMD22	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE, PERAIYUR	உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், பேரையூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC09	24
TNMD01	PRINCIPAL DISTRICT COURT, MADURAI	முதன்மை மாவட்ட நீதிமன்றம், மதுரை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD03	III ADDITIONAL DISTRICT COURT FOR PCR, MADURAI	மூன்றாவது கூடுதல் மாவட்ட அமர்வு நீதிமன்றம், மதுரை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD04	PRESIDING OFFICIER, LABOUR COURT, MADURAI	தலைமை அதிகாரி,தொழிலாளர் நீதிமன்றம், மதுரை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD05	PRINCIPAL EC AND NDPS, MADURAI	என்டிபிஎஸ் நீதிமன்றம், மதுரை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD06	SPECIAL JUDGE FOR FAMILY COURT, MADURAI	குடும்ப நல நீதிமன்றம், மதுரை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNMD0D	SPECIAL DISTRICT COURT FOR MCOP CASES, MADURAI	சிறப்பு மாவட்ட நீதிமன்றம், மோட்டார் வாகன விபத்து காப்பீட்டு வழக்குகள்   மதுரை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMDC01	24
TNTH08	Fast Track Court (Magisterial Level), Uthamapalayam	விரைவு நீதிமன்றம் (நீதித்துறை நடுவர் நிலை), உத்தமபாளையம்\n	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC03	25
TNTH01	Principal District Court, Theni	முதன்மை மாவட்ட நீதிமன்றம், தேனி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC01	25
TNTH04	District Munsif Court, Theni	மாவட்ட உரிமையியல் நீதிமன்றம், தேனி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC01	25
TNTH11	Fast Track Court (Magisterial Level), Theni	விரைவு நீதிமன்றம் (நீதித்துறை நடுவர் நிலை) தேனி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC01	25
TNTH16	Family Court, Theni	குடும்பநல நீதிமன்றம், தேனி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC01	25
TNTH17	Special Court for SC/ST (POA) Act, Theni	தாழ்த்தப்பட்ட பட்டியல் மற்றும் பழங்குடியினர் வன்கொடுமை தடுப்பு சிறப்பு நீதிமன்றம்,தேனி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC01	25
TNTH19	Special Court for Exclusive Trial of cases under POCSO Act. Theni	போக்சோ சட்டத்திற்கான சிறப்பு நீதிமன்றம், தேனி\n	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC01	25
TNTH09	Additional District Court, Periyakulam	கூடுதல் மாவட்ட அமா்வு நீதி மன்றம், பெரியகுளம்\n	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC02	25
TNTH0A	Subordinate Court, Periyakulam	சார்பு நீதிமன்றம், பெரியகுளம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC02	25
TNTH0B	District Munsif Court, Periyakulam	மாவட்ட உரிமையியல் நீதிமன்றம், பெரியகுளம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC02	25
TNTH0C	Judicial Magistrate Court, Periyakulam	நீதித்துறை நடுவா் நீதிமன்றம், பெரியகுளம்\n	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC02	25
TNTH05	Subordinate Court, Uthamapalayam	சார்பு நீதிமன்றம் ,உத்தமபாளையம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC03	25
TNTH06	District Munsif Court, Uthamapalayam	மாவட்ட உரிமையியல் நீதிமன்றம், உத்தமபாளையம்\n	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC03	25
TNTH07	Judicial Magistrate Court, Uthamapalayam	நீதித்துறை நடுவர் நீதிமன்றம், உத்தமபாளையம்\n	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC03	25
TNTH12	District Munsif Court, Bodinayakkanur	மாவட்ட உரிமையியல் நீதிமன்றம், போடிநாயக்கனூர்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC04	25
TNTH13	Judicial Magistrate Court, Bodinayakkanur	நீதித்துறை நடுவர் நீதிமன்றம், போடிநாயக்கனூர்\n	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC04	25
TNTH14	District Munsif Court, Andipatti	மாவட்ட உரிமையியல் நீதிமன்றம், ஆண்டிபட்டி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC05	25
TNTH15	Judicial Magistrate Court, Andipatti	நீதித்துறை நடுவர் நீதிமன்றம், ஆண்டிபட்டி\n	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTHC05	25
TNVR1A	Special Court for trial of cases registered under SC/ST(POA) Act	ஸ்ரீவில்லிபுத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26
TNVR18	Fast Track Mahila Court, Srivilliputtur	விரைவு மகிளா நீதிமன்றம், ஸ்ரீவில்லிபுத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26
TNVR11	Family Court, Srivilliputtur	குடும்ப நீதிமன்றம், ஸ்ரீவில்லிபுத்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26
TNVR04	Principal District Munsif Cum Judicial Magistrate No-I Court, Srivilliputtur	மாவட்ட உரிமையியல் நீதிமன்றம் மற்றும் குற்றவியல் நீதித்துறை நடுவர் எண்-1, ஸ்ரீவில்லிபுத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26
TNVR03	Principal Sub Court, Srivilliputtur	முதன்மை சாா்பு நீதிமன்றம், ஸ்ரீவில்லிபுத்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26
TNVR17	Judicial Magistrate No- II Court, Sivakasi	குற்றவியல் நீதிமன்றம் எண்-II , சிவகாசி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC03	26
TNVR0D	District Munsif, Sivakasi	மாவட்ட உரிமையியல் நீதிமன்றம், சிவகாசி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC03	26
TNVR02	Chief Judicial Magistrate Court, Srivilliputtur	தலைமை குற்றவியல் நீதிமன்றம், ஸ்ரீவில்லிபுத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26
TNVR01	Principal District Court, Srivilliputtur	முதன்மை மாவட்ட நீதிமன்றம், ஸ்ரீவில்லிபுத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26
TNVR13	Sub Court, Aruppukottai	சாா்பு நீதிமன்றம், அருப்புக்கோட்டை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC04	26
TNVR14	Principal District Munsif, Aruppukottai	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், அருப்புக்கோட்டை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC04	26
TNVR15	Judicial Magistrate Court, Aruppukottai	குற்றவியல் நீதிமன்றம், அருப்புக்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC04	26
TNVR1E	Sub Court, Sattur	சாா்பு நீதிமன்றம், சாத்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC05	26
TNVR07	District Munsif Cum Judicial Magistrate No-I Court, Sattur	மாவட்ட உரிமையியல் நீதிமன்றம் மற்றும் குற்றவியல் நீதித்துறை நடுவர் எண்-1, சாத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC05	26
TNVR06	Judicial Magistrate No- II Court, Sattur	குற்றவியல் நீதிமன்றம் எண்-II , சாத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC05	26
TNVR0F	District Munsif Court, Rajapalayam	மாவட்ட உரிமையியல் நீதிமன்றம், ராஜபாளையம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC06	26
TNVR1B	Judicial Magistrate Court, Rajapalayam	குற்றவியல் நீதிமன்றம், ராஜபாளையம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC06	26
TNVR20	District Munsif Cum Judicial Magistrate Court, Thiruchuli	மாவட்ட உரிமையியல் நீதிமன்றம் மற்றும் குற்றவியல் நீதித்துறை நடுவர், திருச்சுழி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC07	26
TNVR0C	Sub Court, Sivaksi	சாா்பு நீதிமன்றம், சிவகாசி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC03	26
TNVR21	Juvenile Justice Board, Virudhunagar	சிறார் நீதி வாரியம், விருதுநகர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC02	26
TNVR0B	Judicial Magistrate Court, Virudhunagar	குற்றவியல் நீதிமன்றம், விருதுநகர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC02	26
TNVR0A	District Munsif, Virudhunagar	மாவட்ட உரிமையியல் நீதிமன்றம், விருதுநகர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC02	26
TNVR09	Sub Court, Virudhunagar	சாா்பு நீதிமன்றம், விருதுநகர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC02	26
TNVR08	Additional District Court, Virudhunagar	கூடுதல் மாவட்ட நீதிமன்றம், விருதுநகர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC02	26
TNVR0E	Judicial Magistrate No- I Court, Sivakasi	குற்றவியல் நீதிமன்றம் எண்-I , சிவகாசி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC03	26
TNVR1F	Additional Mahila Court	கூடுதல் மகிளா நீதிமன்றம்;/ ஸ்ரீவில்லிபுத்தூர்;	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26
TNVR1C	Special Court for POCSO Cases, Srivilliputtur	போக்சோ நீதிமன்றம், ஸ்ரீவில்லிபுத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNVRC01	26
TNRM0A	Sub Court,Paramakudi	சாா்பு நீதிமன்றம்,பரமக்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC03	27
TNRM07	District Munsif Cum Judicial Magistrate Court, Kamudhi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், கமுதி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC06	27
TNRM17	Judicial Magistrate Court, Thiruvadanai	நீதித்துறை நடுவர் நீதிமன்றம், திருவாடானை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC05	27
TNRM16	District Munsif Court, Thiruvadanai	மாவட்ட உாிமையியல் நீதிமன்றம், திருவாடானை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC05	27
TNRM08	Judicial Magistrate Court, Mudhukulathur	நீதித்துறை நடுவர் நீதிமன்றம், முதுகுளத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC04	27
TNRM09	District Munsif Court, Mudhukulathur	மாவட்ட உாிமையியல் நீதிமன்றம், முதுகுளத்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC04	27
TNRM0F	Sub Court, Mudhukulathur	சாா்பு நீதிமன்றம், முதுகுளத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC04	27
TNRM0B	Judicial Magistrate Court,Paramakudi	நீதித்துறை நடுவர் நீதிமன்றம், பரமக்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC03	27
TNRM0C	District Munsif Court,Paramakudi	மாவட்ட உாிமையியல் நீதிமன்றம், பரமக்குடி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC03	27
TNRM0E	Additional District Court, Paramakudi	கூடுதல் மாவட்ட நீதிமன்றம், பரமக்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC03	27
TNRM12	Additional Mahila Court(Magisterial Level), Ramanathapuram	கூடுதல் மகிளா நீதிமன்றம் (நீதித்துறை நடுவர்), ராமநாதபுரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC02	27
TNRM11	Special court for SC/ST (POA) Act Cases,Ramanathapuram	சிறப்பு அமர்வு நீதிமன்றம்,(எஸ்சி மற்றும் எஸ்டி வழக்குகள்), ராமநாதபுரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC02	27
TNRM03	District Munsif Court, Ramanathapuram	மாவட்ட உாிமையியல் நீதிமன்றம், ராமநாதபுரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC01	27
TNRM04	Sub Court, Ramanathapuram	சாா்பு நீதிமன்றம்,ராமநாதபுரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC01	27
TNRM02	Chief Judicial Magistrate Court, Ramanathapuram	தலைமை குற்றவியல் நீதிமன்றம், ராமநாதபுரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC01	27
TNRM13	Family Court, Ramanathapuram	குடும்பநல நீதிமன்றம், ராமநாதபுரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC01	27
TNRM14	Fast Mahila Court, Ramanathapuram	விரைவு மகிளா நீதிமன்றம், ராமநாதபுரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC01	27
TNRM01	Principal District Court, Ramanathapuram	முதன்மை மாவட்ட நீதிமன்றம், ராமநாதபுரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC01	27
TNRM10	District Munsif Cum Judicial Magistrate court, Kadaladi	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், கடலாடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC08	27
TNRM05	District Munsif Cum Judicial Magistrate court, Rameswaram	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், ராமேஸ்வரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRMC07	27
TNTT01	Principal District Court, Thoothukudi	முதன்மை மாவட்ட நீதிமன்றம்,தூத்துக்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC01	28
TNTT15	Special Court( SC & ST Act) Thoothukudi	சிறப்பு நீதிமன்றம் (எஸ்சி & எஸ்டி  சட்டம் ), தூத்துக்குடி 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC01	28
TNTT0E	Distict Munsif Court,Tiruchendur	மாவட்ட உாிமையியல் நீதிமன்றம்,திருச்செந்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC04	28
TNTT0F	Judicial Magistrate Court, Tiruchendur	குற்றவியல் நடுவா்நீதிமன்றம் ,திருச்செந்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC04	28
TNTT10	Distict Munsif Court,Sathankulam	மாவட்ட உாிமையியல் நீதிமன்றம்,சாத்தான்குளம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC05	28
TNTT11	Judicial Magistrate Court, Sathankulam	குற்றவியல் நடுவா்நீதிமன்றம் ,சாத்தான்குளம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC05	28
TNTT0A	District Munsif cum Judicial Magistrate Court, Vilathikulam	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம்  வளாகம், விளாத்திகுளம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC06	28
TNTT18	District Munsif cum Judicial Magistrate Court, Ottapidaram	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம்  வளாகம், ஓட்டப்பிடாரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC06	28
TNTT19	Subordinate Court, Srivaikuntam	சாா்பு நீதிமன்றம்,ஸ்ரீவைகுண்டம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC03	28
TNTT08	Distict Munsif Court,Srivaikuntam	மாவட்ட உாிமையியல் நீதிமன்றம்,ஸ்ரீவைகுண்டம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC03	28
TNTT12	Fast track(Judicial Magistrate ) Kovilpatti	விரைவு நீதிமன்றம் (குற்றவியல் நீதிமன்றம் ) தூத்துக்குடி  	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC02	28
TNTT09	Judicial Magistrate Court, Srivaikundam	குற்றவியல் நடுவா்நீதிமன்றம் ,ஸ்ரீவைகுண்டம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC03	28
TNTT0D	SubordinateCourt, Tiruchendur	சாா்பு நீதிமன்றம்,திருச்செந்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC04	28
TNTT05	Subordinate Court,Kovilpatti	சாா்பு நீதிமன்றம்,கோவில்பட்டி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC02	28
TNTT06	Distict Munsif Court,Kovilpatti	மாவட்ட உாிமையியல் நீதிமன்றம்,கோவில்பட்டி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC02	28
TNTT14	Special Court, (POCSO Act), Thoothukudi	சிறப்பு நீதிமன்றம் (போக்ஸோ சட்டம் ), தூத்துக்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC01	28
TNTT07	Judicial Magistrate Court, Kovilpatti	குற்றவியல் நடுவா்நீதிமன்றம் ,கோவில்பட்டி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC02	28
TNTT13	Family Court, Thoothukudi	குடும்பநல நீதிமன்றம் ,தூத்துக்குடி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC01	28
TNTT0C	Fast track Land Grabing (Judicial Magistrate ) Thoothukudi	விரைவு நீதிமன்றம் நில அபகரிப்பு (குற்றவியல் நீதிமன்றம் ) தூத்துக்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC01	28
TNTT0B	Fast track(Judicial Magistrate ) Thoothukudi	விரைவு நீதிமன்றம் (குற்றவியல் நீதிமன்றம் ) தூத்துக்குடி  	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC01	28
TNTT04	Principal District Munsif Court, Thoothukudi	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம்,தூத்துக்குடி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC01	28
TNTT03	Sub Court, Thoothukudi	 சாா்பு நீதிமன்றம்,தூத்துக்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC01	28
TNTT02	Cheif Judiical Magistrate Court, Thoothukudi	 தலைமை குற்றவியல் நீதிமன்றம்,தூத்துக்குடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTTC01	28
TNTL21	District Munsif Court, Nanguneri	மாவட்ட உரிமையியல் நீதிமன்றம், நாங்குநேரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC05	29
TNTL01	Principal District Court, Tirunelveli 	முதன்மை மாவட்ட நீதிமன்றம், திருநெல்வேலி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC01	29
TNTL02	II Additional District Court, Tirunelveli	இரண்டாவது கூடுதல் மாவட்ட நீதிமன்றம், திருநெல்வேலி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC01	29
TNTL03	Labour Court, Tirunelveli	தொழிலாளர் நீதிமன்றம், திருநெல்வேலி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC01	29
TNTL16	Family Court, Tirunelveli	குடும்பநீதிமன்றம், திருநெல்வேலி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC01	29
TNTL09	Judicial Magistrate Court, Valliyoor	நீதித்துறை நடுவர் நீதிமன்றம், வள்ளியூர் 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC03	29
TNTL08	Principal District Munsif Court, Valliyoor	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், வள்ளியூர் 	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC03	29
TNTL25	Special Court for POCSO Cases, Tirunelveli	சிறார் பாலியல் வன்கொடுமை பாதுகாப்பு தடுப்பு சட்ட சிறப்பு நீதிமன்றம், திருநெல்வேலி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC01	29
TNTL05	Principal Sub Court, Tirunelveli	முதன்மை சார்பு நீதிமன்றம், திருநெல்வேலி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC01	29
TNTL17	Special Court for MCOP Cases, Tirunelveli	மோட்டார் வாகன விபத்து வழக்குகளுக்கான சிறப்பு சார்பு நீதிமன்றம், திருநெல்வேலி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC01	29
TNTL18	Special Court for Trail of Cases under the Prevention Corruption Act, Tirunelveli	ஊழல் தடுப்பு சட்டப்படி வழக்குகளை விசாரிக்கும் சிறப்பு நீதிமன்றம், திருநெல்வேலி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC01	29
TNTL06	Principal District Munsif Court, Tirunelveli	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், திருநெல்வேலி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC01	29
TNTL04	Chief Judicial Magistrate Court, Tirunelveli	தலைமை குற்றவியல் நீதித்துறை நடுவர், திருநெல்வேலி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC01	29
TNTL23	Special Court NI Act Cases, Tirunelveli	சிறப்பு விசாரணை மாற்றுமுறையாவணச் சட்டத்தின் கீழான வழக்குகள் நீதிமன்றம், திருநெல்வேலி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC01	29
TNTL07	Sub Court, Valliyoor	சார்பு நீதிமன்றம், வள்ளியூர் 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC03	29
TNTL26	District Munsif cum Judicial Magistrate Court, Radhapuram	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், ராதாபுரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC07	29
TNTL0B	District Munsif cum Judicial Magistrate Court, Cheranmahadevi	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், சேரன்மகாதேவி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC06	29
TNTL20	Judicial Magistrate Court, Nanguneri	நீதித்துறை நடுவர் நீதிமன்றம், நாங்குநேரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC05	29
TNTL27	Sub Court Nanguneri	சார்பு நீதிமன்றம், நாங்குநேரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC05	29
TNTL0E	Judicial Magistrate Court, Ambasamudram	நீதித்துறை நடுவர் நீதிமன்றம், அம்பாசமுத்திரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC04	29
TNTL0D	Principal District Munsif Court, Ambasamudram	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், அம்பாசமுத்திரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC04	29
TNTL0C	Sub Court, Ambasamudram	சார்பு நீதிமன்றம், அம்பாசமுத்திரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTLC04	29
TNKI05	Principal Subordinate Court, Hosur	முதன்மை சார்பு நீதிமன்றம், ஓசூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC02	31
TNKI06	District Munsif cum Judicial Magistrate No.I Court, Hosur	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண்.1,ஓசூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC02	31
TNKI0E	Additional District Court, Hosur	கூடுதல் மாவட்ட நீதிமன்றம்,ஓசூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC02	31
TNKI10	Judicial Magistrate(Fast Track Court), Hosur	குற்றவியல் நீதித்துறை நடுவர் (விரைவு நீதிமன்றம்), ஓசூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC02	31
TNKI15	Labour Court, Hosur	தொழிலாளர் நல நீதிமன்றம், ஓசூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC02	31
TNKI0F	Judicial Magistrate No.II Court, Hosur	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண்.2,ஓசூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC03	31
TNKI0D	District Munsif cum Judicial Magistrate,Denkanikottai	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம் ,தேன்கனிகோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC04	31
TNKI16	Subordinate Court,Denkanikottai	 சார்பு நீதிமன்றம், தேன்கனிகோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC04	31
TNKI11	Subordinate Court,Uthangarai	 சார்பு நீதிமன்றம், ஊத்தங்கரை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC05	31
TNKI12	Judicial Magistrate, Uthangarai	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், ஊத்தங்கரை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC05	31
TNKI13	District Munsif, Uthangarai	மாவட்ட உரிமையியல் நீதிமன்றம் , ஊத்தங்கரை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC05	31
TNKI07	District Munsif cum Judicial Magistrate,Pochampalli	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம் , போச்சம்பள்ளி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC06	31
TNKI01	Principal District Court, Krishnagiri	முதன்மை மாவட்ட நீதிமன்றம், கிருஷ்ணகிரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31
TNKI02	Chief Judicial Magistrate,Krishnagiri	தலைமை குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், கிருஷ்ணகிரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31
TNKI03	Principal Subordinate Court, Krishnagiri	முதன்மை சார்பு நீதிமன்றம், கிருஷ்ணகிரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31
TNKI04	District Munsif,Krishnagiri	மாவட்ட உரிமையியல் நீதிமன்றம் ,கிருஷ்ணகிரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31
TNKI09	Sessions Judge,Fast Track Mahila Court,Krishnagiri	விரைவு மகளிா் நீதிமன்றம், கிருஷ்ணகிரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31
TNKI0A	Special District Court(MACT),Krishnagiri	சிறப்பு மாவட்ட நீதிமன்றம் (மோட்டார் வாகன கோருரிமை தீர்ப்பாயம்), கிருஷ்ணகிரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31
TNKI0B	Special Subordinate Court for MCOP, Krishnagiri	சிறப்பு சார்பு நீதிமன்றம்(மோட்டார் வாகன கோருரிமை தீர்ப்பாயம்),கிருஷ்ணகிரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31
TNKI14	Family Court,Krishnagiri	குடும்ப நல நீதிமன்றம், கிருஷ்ணகிரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31
TNKI00	Special Court(During Vacation), Krishnagiri	சிறப்பு நீதிமன்றம்(கோடை கால விடுமுறையில்), கிருஷ்ணகிரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKIC01	31
TNTI23	District Munsif Cum Judicial Magistrate Court, Uthukuli	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், ஊத்துக்குளி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC11	32
TNTI24	Family Court,Tiruppur	குடும்ப நல நீதிமன்றம், திருப்பூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC01	32
TNMY03	Principal Sub Court, Mayiladuthurai	முதன்மை சாா்பு நீதிமன்றம்,மயிலாடுதுறை.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMYC01	33
TNTI22	District Munsif Cum Judicial Magistrate Court, Madathukulam	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், மடத்துக்குளம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC10	32
TNTI16	Sub Court,Avinashi	சார்பு நீதிமன்றம் , அவினாசி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC09	32
TNTI12	District Munsif Court,Avinashi	மாவட்ட உரிமையியல் நீதிமன்றம், அவினாசி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC08	32
TNTI13	Judicial Magistrate Court,Avinashi	நீதித்துறை நடுவர் நீதிமன்றம், அவினாசி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC08	32
TNTI1F	Subordinate Court, Kangayam	சார்பு நீதிமன்றம், காங்கயம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC07	32
TNTI15	Judicial Magistrate Court, Kangayam	நீதித்துறை நடுவர் நீதிமன்றம், காங்கயம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC07	32
TNTI14	District Munsif Court, Kangayam	மாவட்ட உரிமையியல் நீதிமன்றம், காங்கயம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC07	32
TNTI10	District Munsif Court, Palladam	மாவட்ட உரிமையியல் நீதிமன்றம், பல்லடம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC06	32
TNTI11	Judicial Magistrate Court, Palladam	நீதித்துறை நடுவர் நீதிமன்றம், பல்லடம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC06	32
TNTI21	Subordinate Court, Palladam	சார்பு நீதிமன்றம், பல்லடம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC06	32
TNTI0C	Judicial Magistrate Court, Dharapuram	நீதித்துறை நடுவர் நீதிமன்றம், தாராபுரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC05	32
TNTI0B	District Munsif Court, Dharapuram	மாவட்ட உரிமையியல் நீதிமன்றம், தாராபுரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC04	32
TNTI0A	Sub Court, Dharapuram	சார்பு நீதிமன்றம், தாராபுரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC04	32
TNTI18	Principal District court, Tiruppur	முதன்மை மாவட்ட நீதிமன்றம், திருப்பூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC01	32
TNTI04	Principal Sub Court, Tiruppur	முதன்மை சார்பு நீதிமன்றம், திருப்பூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC01	32
TNTI07	Principal District Munsif Court, Tiruppur	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், திருப்பூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC01	32
TNTI19	Fast Track Mahila Court, Tiruppur	மகளிர் நீதிமன்றம், திருப்பூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC01	32
TNTI1A	Chief Judicial Magistrate Court, Tiruppur	நீதித்துறை நடுவர் நீதிமன்றம், திருப்பூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC01	32
TNTI20	Exclusive Motor Accident Claims Tribunal, Tiruppur	சிறப்பு மோட்டார் வாகன விபத்து இழப்பீட்டுத் தீர்ப்பாயம், திருப்பூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC01	32
TNTI28	Special Court for Trial of Cases under Scheduled Castes and Scheduled Tribes (PoA) Act,1989, Tiruppur	சாதிகள் மற்றும் பட்டியலிடப்பட்ட பழங்குடியினர் சிறப்பு நீதிமன்றம், திருப்பூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC01	32
TNTI25	IV Additional District Court, Udumalpet	4 வது கூடுதல் மாவட்ட நீதிமன்றம்,உடுமலைப்பேட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC02	32
TNTI0E	District Munsif Court, Udumalpet	மாவட்ட உரிமையியல் நீதிமன்றம், உடுமலைப்பேட்டை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC02	32
TNTI0F	Judicial Magistrate No.II, Udumalpet	நீதித்துறை நடுவர் நீதிமன்றம் எண் - 2, உடுமலைப்பேட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC02	32
TNTI0D	Sub Court, Udumalpet	சார்பு நீதிமன்றம், உடுமலைப்பேட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC02	32
TNTI17	Judicial Magistrate Court No.I, Udumalpet	நீதித்துறை நடுவர் நீதிமன்றம் எண் - 1, உடுமலைப்பேட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC03	32
TNTI03	III Additional District Judge, Dharapuram	3 - ம் கூடுதல் மாவட்ட நீதிமன்றம், தாராபுரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTIC04	32
TNTJ22	FAST TRACK COURT JUDICIAL MAGISTRATE LEVEL, THANJAVUR	நீதித்துறை நடுவர் நீதிமன்றம்(விரைவு), தஞ்சாவூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	33
TNTJ05	JUDICIAL MAGISTRATE COURT NO.1, THANJAVUR	குற்றவியல் நடுவர் நீதிமன்றம் எண் 1, தஞ்சாவூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	33
TNTJ21	PRINCIPAL DISTRICT MUNSIF COURT, THANJAVUR	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், தஞ்சாவூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	33
TNMY13	Additional  District Munsif Court, Mayiladuthurai	கூடுதல் மாவட்ட உாிமையியல் நீதிமன்றம்,மயிலாடுதுறை.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMYC01	33
TNTJ01	PRINCIPAL DISTRICT COURT, THANJAVUR	முதன்மை மாவட்ட நீதிமன்றம், தஞ்சாவூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	33
TNTJ03	PRINCIPAL SUB COURT, THANJAVUR	முதன்மை சார்பு நீதிமன்றம் தஞ்சாவூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	33
TNMY04	Principal District Munsif Court, Mayiladuthurai	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம்,மயிலாடுதுறை.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMYC01	33
TNMY12	Additional Sub Court, Mayiladuthurai	கூடுதல் சா்பு நீதிமன்றம்,மயிலாடுதுறை.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMYC01	33
TNMY02	Chief Judicial Magistrate Court, Mayiladuthurai	 தலைமை குற்றவியல் நீதிமன்றம்,மயிலாடுதுறை.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMYC01	33
TNMY01	District and Sessions Court, Mayiladuthurai	 மாவட்ட மற்றும் அமா்வு நீதிமன்றம்,மயிலாடுதுறை.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMYC01	33
TNTJ24	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT, ORATHANADU	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், ஒரத்தநாடு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC06	33
TNTJ26	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT, PAPANASAM	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம்,  பாபநாசம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC05	33
TNTJ16	JUDICIAL MAGISTRATE COURT, THIRUVAIYARU	குற்றவியல் நடுவர் நீதிமன்றம், திருவையாறு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC04	33
TNTJ15	DISTRICT MUNSIF COURT, THIRUVAIYARU	மாவட்ட உரிமையியல் நீதிமன்றம் திருவையாறு	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC04	33
TNTJ12	JUDICIAL MAGISTRATE FAST TRACK COURT, PATTUKOTTAI	நீதித்துறை நடுவர் விரைவு நீதிமன்றம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC03	33
TNTJ11	JUDICIAL MAGISTRATE COURT, PATTUKOTTAI	நீதித்துறை நடுவர் நீதிமன்றம், பட்டுக்கோட்டை.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC03	33
TNTJ10	DISTRICT MUNSIF COURT, PATTUKOTTAI	முதன்மை சார்பு நீதிமன்றம் பட்டுக்கோட்டை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC03	33
TNTJ23	SUB COURT, PATTUKOTTAI	சார்பு நீதிமன்றம் பட்டுக்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC03	33
TNTJ0E	III ADDITIONAL DISTRICT COURT, PATTUKOTTAI	மூன்றாவது கூடுதல் மாவட்ட நீதிமன்றம், பட்டுக்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC03	33
TNTJ1B	PRINCIPAL DISTRICT MUNSIF COURT, KUMBAKONAM	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், கும்பகோணம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	33
TNTJ1A	PRINCIPAL SUB COURT, KUMBAKONAM	மாவட்ட உரிமையியல் நீதிமன்றம் கும்பகோணம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	33
TNTJ19	ADD CHIEF JUDICIAL MAGISTRATE COURT, KUMBAKONAM	கூடுதல் தலைமை குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் கும்பகோணம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	33
TNTJ18	CHIEF JUDICIAL MAGISTRATE COURT, KUMBAKONAM	தலைமை குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் தஞ்சாவூர் இருப்பு கும்பகோணம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	33
TNTJ17	ADDITIONAL DISTRICT COURT, FTC, KUMBAKONAM	கூடுதல் மாவட்ட நீதிமன்றம் (விரைவு நீதிமன்றம்), கும்பகோணம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	33
TNTJ20	LABOUR COURT, KUMBAKONAM	தொழிலாளர் நீதிமன்றம், கும்பகோணம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC02	33
TNTJ2B	ADDITIONAL MAHILA COURT, JUDICIAL MAGISTRATE LEVEL, THANJAVUR	கூடுதல் மகிளா நீதித்துறை நடுவர் நீதிமன்றம், தஞ்சாவூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	33
TNTJ2A	FAMILY COURT, THANJAVUR	குடும்ப நல நீதிமன்றம், தஞ்சாவூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	33
TNTJ29	POCSO COURT, THANJAVUR	போக்ஸோ சட்டத்தின் கீழ் உள்ள வழக்குகளின் பிரத்தியேக விசாரணை சிறப்பு நீதிமன்றம், தஞ்சாவூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	33
TNTJ0A	JUDICIAL MAGISTRATE COURT NO.3, THANJAVUR	நீதித்துறை நடுவர் நீதிமன்றம் எண் 3, தஞ்சாவூர்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	33
TNTJ09	I ADD DISTRICT COURT PCR, THANJAVUR	முதலாவது கூடுதல் மாவட்ட நீதிமன்றம்(கு உ பா), தஞ்சாவூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	33
TNTJ08	SPECIAL SUB COURT MCOP TRIPUNAL COURT,THANJAVUR	சிறப்பு சார்பு நீதிமன்ற்ம் (மோட்டார் வாகன விபத்து இழப்பீடு கோருரிமை தீர்ப்பாயம், தஞ்சாவூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	33
TNTJ07	SPL DISTRICT COURT MCOP TRIPUNAL ,THANJAVUR	சிறப்பு மாவட்ட நீதிமன்றம் மோட்டார் வாகன விபத்து கோருரிமை தீர்ப்பாயம். தஞ்சாவூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC01	33
TNTJ27	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT, THIRUVIDAIMARUTHUR	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம்,  திருவிடைமருதூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC07	33
TNTJ2C	DISTRICT MUNSIF CUM JUDICIAL MAGISTRATE COURT, PERAVURANI	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், பேராவூரணி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTJC08	33
TNKA10	Judicial Magistrate Court, Ulundurpet	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்,  உளுந்தூர்பேட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC04	35
TNMY09	District cum Judicial Magistrate Court, Tharangambadi	மாவட்ட உரிமையியல் மற்றும் நீதித்துறை நடுவர் நீதிமன்றம், தரங்கம்பாடி.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMYC03	33
TNMY08	Judicial Magistrate Court, Sirkali	நீதித்துறை நடுவா் நீதிமன்றம் சீா்காழி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMYC02	33
TNMY07	District Munsif Court, Sirkali	மாவட்ட உாிமையியல் நீதிமன்றம், சீா்காழி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMYC02	33
TNMY06	 Sub Court,Sirkali	சார்பு நீதிமன்றம், சீா்காழி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMYC02	33
TNMY05	 Fast Track Judicial Magistrate , Mayiladuthurai	விரைவு நீதித்துறை நடுவர் நீதிமன்றம் மயிலாதுறை.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMYC01	33
TNMY11	Judicial Magistrate No.II, Mayiladuthurai	நீதித்துறை நடுவா் நீதிமன்றம் எண். 2, மயிலாடுதுறை.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMYC01	33
TNMY10	Judicial Magistrate No.I, Mayiladuthurai	நீதித்துறை நடுவா் நீதிமன்றம் எண். 1, மயிலாடுதுறை.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNMYC01	33
TNTS05	Principal District Munsif Court, Tenkasi	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், தென்காசி 	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTSC01	34
TNTS04	Additional Sub Court, Tenkasi	கூடுதல் சார்பு நீதிமன்றம், தென்காசி 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTSC02	34
TNTS03	Principal Sub Court, Tenkasi	முதன்மை சார்பு நீதிமன்றம், தென்காசி 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTSC01	34
TNTS02	Chief Judicial Magistrate Court, Tenkasi	தலைமை குற்றவியல் நடுவர் நீதிமன்றம், தென்காசி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTSC01	34
TNTS01	Principal District Court, Tenkasi	முதன்மை மாவட்ட நீதிமன்றம், தென்காசி 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTSC01	34
TNTS0E	District Munsif cum Judicial Magistrate Court, Shencottah	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், செங்கோட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTSC07	34
TNTS0D	Judicial Magistrate Court, Alangulam	குற்றவியல் நடுவர் நீதிமன்றம், ஆலங்குளம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTSC06	34
TNTS0C	District Munsif Court, Alangulam	மாவட்ட உரிமையியல் நீதிமன்றம், ஆலங்குளம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTSC05	34
TNTS0B	Additional District Munsif cum Judicial Magistrate Court, Sivagiri	கூடுதல் மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், சிவகிரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTSC04	34
TNTS0A	Principal District Munsif Court, Sivagiri	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், சிவகிரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTSC04	34
TNTS09	Judicial Magistrate Court, Sankarankovil	குற்றவியல் நடுவர் நீதிமன்றம், சங்கரன்கோவில் 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTSC03	34
TNTS08	Principal District Munsif Court, Sankarankovil	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், சங்கரன்கோவில் 	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTSC03	34
TNTS07	Sub Court, Sankarankovil	சார்பு நீதிமன்றம், சங்கரன்கோவில்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTSC03	34
TNTS06	Additional District Munsif Court, Tenkasi	கூடுதல் மாவட்ட உரிமையியல் நீதிமன்றம், தென்காசி 	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTSC02	34
TNKA05	Principal District Munsif Court, Kallakurichi	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், கள்ளக்குறிச்சி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC01	35
TNKA06	Judicial Magistrate Court(FTC), Kallakurichi	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்(விரைவு நீதிமன்றம்), கள்ளக்குறிச்சி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC01	35
TNKA07	Judicial Magistrate Court 1, Kallakurichi	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண்.1, கள்ளக்குறிச்சி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC01	35
TNKA08	Judicial Magistrate Court 2, Kallakurichi	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண்.2, கள்ளக்குறிச்சி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC01	35
TNKA09	District Munsif Court, Sankarapuram	மாவட்ட உரிமையியல் நீதிமன்றம், சங்கராபுரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC02	35
TNKA0A	Judicial Magistrate Court ,Sankarapuram	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்,  சங்கராபுரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC02	35
TNKA0B	Sub Court, Thirukovilur	 சார்பு நீதிமன்றம், திருக்கோவிலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC03	35
TNKA0C	Principal District Munsif Court,  Thirukovilur	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம், திருக்கோவிலூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC03	35
TNKA0D	Judicial Magistrate Court ,Thirukovilur	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம்,  திருக்கோவிலூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC03	35
TNKA0E	Sub Court, Ulundurpet	 சார்பு  நீதிமன்றம்,  உளுந்தூர்பேட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC04	35
TNKA0F	Principal District Munsif Court, Ulundupet	முதன்மை மாவட்ட உரிமையியல் நீதிமன்றம்.  உளுந்தூர்பேட்டை	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC04	35
TNKA04	Principal Sub Court, Kallakurichi	முதன்மை சார்பு  நீதிமன்றம், கள்ளக்குறிச்சி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC01	35
TNKA03	Additional District Court, Kallakurichi	கூடுதல் மாவட்ட நீதிமன்றம், கள்ளக்குறிச்சி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC01	35
TNKA02	Chief Judicial Magistrate Court, Kallakurichi	தலைமை குற்றவியல் நீதிமன்றம், கள்ளக்குறிச்சி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC01	35
TNKA01	Principal District Court, Kallakurichi	முதன்மை மாவட்ட நீதிமன்றம், கள்ளக்குறிச்சி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNKAC01	35
TNRP08	District Munsif Court,  Arakkonam	மாவட்ட உரிமையியல் நீதிமன்றம், அரக்கோணம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRPC02	36
TNRP01	Principal District Court, Ranipet	முதன்மை மாவட்ட நீதிமன்றம், இராணிப்பேட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRPC01	36
TNRP0E	Judicial Magistrate Court, No. II, Walajapet	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், எண்.2, வாலாஜாப்பேட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRPC05	36
TNRP0D	District Munsif -cum-Judicial Magistrate No.I Court,  Walajapet	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம் எண்.1, வாலாஜாப்பேட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRPC04	36
TNRP0C	Judicial Magistrate Court, Sholinghur	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், சோளிங்கர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRPC05	36
TNRP0B	District Munsif Court, Sholinghur	மாவட்ட உரிமையியல்  நீதிமன்றம், சோளிங்கர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRPC04	36
TNRP0A	District Munsif-cum-Judicial Magistrate Court,  Arcot	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், ஆற்காடு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRPC03	36
TNRP0F	Judicial Magistrate Court, No.II. Arakkonam	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், எண்.2, அரக்கோணம்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRPC02	36
TNRP09	Judicial Magistrate Court, No.I. Arakkonam	குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், எண்.1, அரக்கோணம்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRPC02	36
TNRP07	Spl.Sub Court (LAOP Cases), Arakkonam	சிறப்பு சார்பு நீதிமன்றம் ( நில ஆர்ஜித வழக்குகளுக்கான சிறப்பு நீதிமன்றம்), அரக்கோணம்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRPC02	36
TNRP06	Sub Court, Arakkonam	சார்பு நீதிமன்றம், அரக்கோணம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRPC02	36
TNRP05	II Additional District Court, Arakkonam	இரண்டாவது கூடுதல் மாவட்ட மற்றும் அமர்வு நீதிமன்றம், அரக்கோணம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRPC02	36
TNRP04	District Munsif-cum-Judicial Magistrate, Ranipet	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவர் நீதிமன்றம், இராணிப்பேட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRPC01	36
TNRP03	Sub Court, Ranipet	சார்பு நீதிமன்றம், இராணிப்பேட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRPC01	36
TNRP02	Chief Judicial Magistrate Court, Ranipet	தலைமை குற்றவியல் நீதித்துறை நடுவர் நீதிமன்றம், இராணிப்பேட்டை	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNRPC01	36
TNVL1C	Judicial Magistrate's Court, Tirupathur	குற்றவியல் நீதித்துரை நடுவர்கள், திருப்பத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTUC01	37
TNVL2B	Judicial Magistrate, Vaniyambadi	குற்றவியல் நீதித்துரை நடுவர், வாணியம்பாடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTUC05	37
TNTU08	District Munsif, Vaniyambadi	மாவட்ட உாிமையியல் நீதிமன்றம்,  வாணியம்பாடி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTUC04	37
TNTU07	Subordinate Court,Vaniyambadi	சாா்பு நீதிமன்றம்,  வாணியம்பாடி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTUC03	37
TNTU0C	Additional District Munsif cum Judicial Magistrate Court, Ambur	கூடுதல் மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நீதித்துரை நடுவர், ஆம்பூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTUC02	37
TNTU0B	Principal District Munsif, Ambur	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம், ஆம்பூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTUC02	37
TNTU0A	Subordinate Court, Ambur	சாா்பு நீதிமன்றம், ஆம்பூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTUC02	37
TNTU00	Special Court during the Vacation,Tirupathur	சிறப்பு நீதிமன்றம்(விடுமுறை காலம்), திருப்பத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTUC01	37
TNTU06	Special Judicial Magistrate(Sandal wood Cases), Tirupathur.	சிறப்பு குற்றவியல் நீதித்துரை நடுவர் (சந்தன மர வழக்குகள்), திருப்பத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTUC01	37
TNTU05	Principal District Munsif Court, TIrupathur	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம், திருப்பத்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTUC01	37
TNTU04	Special Sub Court(Dealing with MCOP Cases), Tirupathur	சிறப்பு சார்பு நீதிமன்றம்(மோ. வா. கோருரிமை), திருப்பத்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTUC01	37
TNTU03	Subordinate Court, Tirupathur	சாா்பு நீதிமன்றம்,திருப்பத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTUC01	37
TNTU02	Chief Judicial Magistrate, Tirupathur	தலைமை குற்றவியல் நீதிமன்றம்,திருப்பத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTUC01	37
TNTU01	District and Sessions Court, Tirupathur	மாவட்ட மற்றும் அமர்வு நீதிமன்றம், திருப்பத்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNTUC01	37
TNCG01	Principal District Court, Chengalpattu 	முதன்மை மாவட்ட நீதிமன்றம், செங்கல்பட்டு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC01	38
TNCG02	Mahila Court, Chengalpattu 	மகளிர் நீதிமன்றம், செங்கல்பட்டு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC01	38
TNCG09 	Sub Court, Alandur 	சார்பு நீதிமன்றம், ஆலந்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC02	38
TNCG03	Family Court, Chengalpattu 	குடும்பநல நீதிமன்றம், செங்கல்பட்டு	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC01	38
TNCG04	POCSO Court, Chengalpattu 	போக்சோ நீதிமன்றம், செங்கல்பட்டு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC01	38
TNCG05	Principal Sub Court, Chengalpattu 	முதன்மை சார்பு நீதிமன்றம், செங்கல்பட்டு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC01	38
TNCG06	Chief Judicial Magistrate Court, Chengalpattu 	தலைமை குற்றவியல் நடுவர் நீதிமன்றம், செங்கல்பட்டு	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC01	38
TNCG07	District Munsif Court, Chengalpattu 	மாவட்ட உாிமையியல் நீதிமன்றம், செங்கல்பட்டு	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC01	38
TNCG0A 	Principal District Munsif, Alandur 	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம், ஆலந்தூர்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC02	38
TNCG12 	District Munsif cum Judicial Magistrate, Thirukalukundram	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், திருக்கழுக்குன்றம் 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC05	38
TNCG16	District Munsif cum Judicial Magistrate, Cheyyur	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், செய்யூர் 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC06	38
TNCG15 	Judicial Magistrate Court, Madurantakam 	குற்றவியல் நடுவர் நீதிமன்றம், மதுராந்தகம் 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC04	38
TNCG08 	District Munsif cum Judicial Magistrate, Sholinganallur	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், சோழிங்கநல்லூர் 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC09	38
TNCG10 	District Munsif cum Judicial Magistrate, Pallavaram	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், பல்லாவரம் 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC08	38
TNCG11 	District Munsif cum Judicial Magistrate, Thiruporur	மாவட்ட உாிமையியல் மற்றும் குற்றவியல் நடுவா்நீதிமன்றம், திருப்போரூர் 	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC07	38
TNCG14 	District Munsif Court, Maduranthakam 	மாவட்ட உாிமையியல் நீதிமன்றம்,  மதுராந்தகம் 	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC04	38
TNCG0F 	Judicial Magistrates, Tambaram 	குற்றவியல் நடுவர் நீதிமன்றம், தாம்பரம்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC03	38
TNCG0E 	District Munsif, Tambaram 	மாவட்ட உாிமையியல் நீதிமன்றம்,  தாம்பரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC03	38
TNCG0D 	Sub Court, Tambaram 	சார்பு நீதிமன்றம், தாம்பரம்	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC03	38
TNCG0C 	Fast Track Court, Alandur 	குற்றவியல் நடுவர் நீதிமன்றம்,விரைவு நீதிமன்றம்,ஆலந்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC02	38
TNCG0B 	Judicial Magistrates, Alandur 	குற்றவியல் நடுவர் நீதிமன்றம்,ஆலந்தூர்	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC02	38
TNCG13 	Sub Court, Maduranthakam 	சார்பு நீதிமன்றம், மதுராந்தகம் 	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	TNCGC04	38
PYPY01	Principal District Court Establishment,Puducherry	முதன்மை மாவட்ட மற்றும் அமர்வு நீதிமன்றம்,புதுச்சேரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	PYPYC01	39
PYPY04	Sub Courts Puducherry,Puducherry	சாா்பு நீதிமன்றம்,புதுச்சேரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	PYPYC01	39
PYPY02	Family Court Establishment,Puducherry	குடும்பநல நீதிமன்றம்,புதுச்சேரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	PYPYC01	39
PYPY03	Chief Judicial Magistrate,Puducherry	தலைமை குற்றவியல் நீதிமன்றம்,புதுச்சேரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	PYPYC01	39
PYPY05	Principal District Munsif,Puducherry	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம்,புதுச்சேரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	PYPYC01	39
PYPY06	INDUSTRIAL TRIBUNAL-cum-LABOUR COURT,Puducherry	தொழில்துறை தீர்ப்பாயம் மற்றும் தொழிலாளர்நீதிமன்றம் , புதுச்சேரி	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	PYPYC01	39
PYPY12	Fast Track Court exclusively to deal with offences under the POCSO Act.	அமர்வு நீதிபதி,விரைவு நீதிமன்றம் போக்சோ சட்டம்,புதுச்சேரி	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	PYPYC01	39
PYKL06	Principal District Munsif Court, Karaikal	முதன்மை மாவட்ட உாிமையியல் நீதிமன்றம்,காரைக்கால்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	PYKLC01	40
PYKL04	Family Court, Karaikal	குடும்பநல நீதிமன்றம்,காரைக்கால்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	PYKLC01	40
PYKL07	Judicial Magistrate Court, Karaikal	குற்றவியல் நடுவா், குற்றவியல் நடுவா் நீதிமன்றம்,காரைக்கால்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	PYKLC01	40
PYKL05	Sub Court, Karaikal	சாா்பு நீதிமன்றம்,காரைக்கால்.	f	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	PYKLC01	40
PYME02	District Munsif -cum-Judicial Magistrate Court,Mahe	மாவட்ட உரிமையியல் மற்றும் குற்றவியல் நடுவா் நீதிமன்றம்,மாஹே.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	PYMEC03	41
PYYM01	Sub Court-cum-Judicial Magistrate Court,Yanam	சாா்பு நீதிபதி மற்றும் குற்றவியல் நடுவா் ,ஏனாம்.	t	0	t	2024-04-16 16:00:34.202622+05:30	2024-04-16 16:00:34.202622+05:30	PYYMC04	42
\.


--
-- Data for Name: mst_section; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mst_section (id, section_name, district, establishment, court) FROM stdin;
1	Establishment Section	CH	TNCH01	CH1101
\.


--
-- Data for Name: mst_state; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mst_state (state_code, state_name, state_lname, state_sname, display, created_at, last_modified) FROM stdin;
33	Tamil Nadu	தமிழ்நாடு	TN	t	2024-04-18 12:14:24.467476+05:30	2024-04-18 12:14:24.467476+05:30
34	Puducherry	புதுச்சேரி	PY	t	2024-04-18 12:14:24.467476+05:30	2024-04-18 12:14:24.467476+05:30
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, username, password, first_name, last_name, email, mobile, district, establishment, court, last_login, is_active, created_at, updated_at, role) FROM stdin;
1	deena	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
\.


--
-- Name: departments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.departments_id_seq', 1, true);


--
-- Name: document_access_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.document_access_logs_id_seq', 8, true);


--
-- Name: document_categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.document_categories_id_seq', 47, true);


--
-- Name: document_versions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.document_versions_id_seq', 1, false);


--
-- Name: document_workflows_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.document_workflows_id_seq', 1, false);


--
-- Name: documents_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.documents_id_seq', 7, true);


--
-- Name: mst_section_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.mst_section_id_seq', 2, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 1, true);


--
-- Name: departments departments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_pkey PRIMARY KEY (id);


--
-- Name: document_access_logs document_access_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_access_logs
    ADD CONSTRAINT document_access_logs_pkey PRIMARY KEY (id);


--
-- Name: document_categories document_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_categories
    ADD CONSTRAINT document_categories_pkey PRIMARY KEY (id);


--
-- Name: document_categories document_categories_slug_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_categories
    ADD CONSTRAINT document_categories_slug_key UNIQUE (slug);


--
-- Name: document_versions document_versions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_versions
    ADD CONSTRAINT document_versions_pkey PRIMARY KEY (id);


--
-- Name: document_workflows document_workflows_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_workflows
    ADD CONSTRAINT document_workflows_pkey PRIMARY KEY (id);


--
-- Name: documents documents_document_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_document_number_key UNIQUE (document_number);


--
-- Name: documents documents_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (id);


--
-- Name: mst_court mst_court_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_court
    ADD CONSTRAINT mst_court_pkey PRIMARY KEY (court_code);


--
-- Name: mst_district mst_district_district_sname; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_district
    ADD CONSTRAINT mst_district_district_sname UNIQUE (district_sname);


--
-- Name: mst_district mst_district_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_district
    ADD CONSTRAINT mst_district_pkey PRIMARY KEY (district_code);


--
-- Name: mst_establishment mst_establishment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_establishment
    ADD CONSTRAINT mst_establishment_pkey PRIMARY KEY (establishment_code);


--
-- Name: mst_section mst_section_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_section
    ADD CONSTRAINT mst_section_pkey PRIMARY KEY (id);


--
-- Name: mst_state mst_state_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_state
    ADD CONSTRAINT mst_state_pkey PRIMARY KEY (state_code);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: mst_court_complex_8afbac27; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_court_complex_8afbac27 ON public.mst_court USING btree (complex);


--
-- Name: mst_court_complex_8afbac27_like; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_court_complex_8afbac27_like ON public.mst_court USING btree (complex);


--
-- Name: mst_court_court_code_db4b2f81_like; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_court_court_code_db4b2f81_like ON public.mst_court USING btree (court_code);


--
-- Name: mst_court_district_9ef13332; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_court_district_9ef13332 ON public.mst_court USING btree (district);


--
-- Name: mst_court_district_9ef13332_like; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_court_district_9ef13332_like ON public.mst_court USING btree (district);


--
-- Name: mst_court_establishment_f13d0d7c; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_court_establishment_f13d0d7c ON public.mst_court USING btree (establishment);


--
-- Name: mst_court_establishment_f13d0d7c_like; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_court_establishment_f13d0d7c_like ON public.mst_court USING btree (establishment);


--
-- Name: mst_district_district_code_74d444bc_like; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_district_district_code_74d444bc_like ON public.mst_district USING btree (district_code);


--
-- Name: mst_district_state_code_id_789bea66; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_district_state_code_id_789bea66 ON public.mst_district USING btree (state_code_id);


--
-- Name: mst_district_state_code_id_789bea66_like; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_district_state_code_id_789bea66_like ON public.mst_district USING btree (state_code_id);


--
-- Name: mst_establishment_complex_2eb0ab53; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_establishment_complex_2eb0ab53 ON public.mst_establishment USING btree (complex);


--
-- Name: mst_establishment_complex_2eb0ab53_like; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_establishment_complex_2eb0ab53_like ON public.mst_establishment USING btree (complex);


--
-- Name: mst_establishment_district_c899d3ee; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_establishment_district_c899d3ee ON public.mst_establishment USING btree (district);


--
-- Name: mst_establishment_district_c899d3ee_like; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_establishment_district_c899d3ee_like ON public.mst_establishment USING btree (district);


--
-- Name: mst_establishment_establishment_code_16332132_like; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_establishment_establishment_code_16332132_like ON public.mst_establishment USING btree (establishment_code);


--
-- Name: mst_state_state_code_72a3300f_like; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX mst_state_state_code_72a3300f_like ON public.mst_state USING btree (state_code);


--
-- Name: document_access_logs fk_access_document; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_access_logs
    ADD CONSTRAINT fk_access_document FOREIGN KEY (document_id) REFERENCES public.documents(id);


--
-- Name: document_access_logs fk_access_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_access_logs
    ADD CONSTRAINT fk_access_user FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: document_categories fk_category_parent; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_categories
    ADD CONSTRAINT fk_category_parent FOREIGN KEY (parent_id) REFERENCES public.document_categories(id);


--
-- Name: documents fk_doc_category; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT fk_doc_category FOREIGN KEY (category_id) REFERENCES public.document_categories(id);


--
-- Name: documents fk_doc_department; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT fk_doc_department FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- Name: documents fk_doc_uploaded_by; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT fk_doc_uploaded_by FOREIGN KEY (uploaded_by) REFERENCES public.users(id);


--
-- Name: documents fk_parent_document; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT fk_parent_document FOREIGN KEY (parent_document_id) REFERENCES public.documents(id);


--
-- Name: document_versions fk_version_document; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_versions
    ADD CONSTRAINT fk_version_document FOREIGN KEY (document_id) REFERENCES public.documents(id);


--
-- Name: document_versions fk_version_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_versions
    ADD CONSTRAINT fk_version_user FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: document_workflows fk_workflow_document; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_workflows
    ADD CONSTRAINT fk_workflow_document FOREIGN KEY (document_id) REFERENCES public.documents(id);


--
-- Name: document_workflows fk_workflow_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.document_workflows
    ADD CONSTRAINT fk_workflow_user FOREIGN KEY (assigned_to) REFERENCES public.users(id);


--
-- Name: mst_district mst_district_state_code_id_789bea66_fk_mst_state_state_code; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_district
    ADD CONSTRAINT mst_district_state_code_id_789bea66_fk_mst_state_state_code FOREIGN KEY (state_code_id) REFERENCES public.mst_state(state_code) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: mst_section mst_section_court_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_section
    ADD CONSTRAINT mst_section_court_fkey FOREIGN KEY (court) REFERENCES public.mst_court(court_code);


--
-- Name: mst_section mst_section_district_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_section
    ADD CONSTRAINT mst_section_district_fkey FOREIGN KEY (district) REFERENCES public.mst_district(district_sname);


--
-- Name: mst_section mst_section_establishment_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mst_section
    ADD CONSTRAINT mst_section_establishment_fkey FOREIGN KEY (establishment) REFERENCES public.mst_establishment(establishment_code);


--
-- PostgreSQL database dump complete
--

\unrestrict y15eMtft2E5g943nXZRlSEpV7vpbWZXEcu0FHo296ewhwBAQdBtLQjkAAWfOMZ0

