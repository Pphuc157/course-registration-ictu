--
-- PostgreSQL database dump
--

\restrict NtyOK24wdmexJEguoMbpdEyPZeGbSjLP6K4XysB5vLlmrdI0lAb5s7sAMwdrz4F

-- Dumped from database version 16.16
-- Dumped by pg_dump version 16.16

-- Started on 2026-12-01 03:15:14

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 225 (class 1259 OID 16459)
-- Name: academic_classes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.academic_classes (
    id bigint NOT NULL,
    class_code character varying(30) NOT NULL,
    major_id bigint NOT NULL,
    cohort_year integer NOT NULL
);


ALTER TABLE public.academic_classes OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 16458)
-- Name: academic_classes_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.academic_classes ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.academic_classes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 239 (class 1259 OID 16574)
-- Name: class_schedules; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.class_schedules (
    id bigint NOT NULL,
    section_id bigint NOT NULL,
    room_id bigint NOT NULL,
    day_of_week integer NOT NULL,
    start_period integer NOT NULL,
    end_period integer NOT NULL,
    CONSTRAINT class_schedules_check CHECK (((end_period >= start_period) AND (end_period <= 15))),
    CONSTRAINT class_schedules_day_of_week_check CHECK (((day_of_week >= 2) AND (day_of_week <= 8))),
    CONSTRAINT class_schedules_start_period_check CHECK (((start_period >= 1) AND (start_period <= 15)))
);


ALTER TABLE public.class_schedules OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 16573)
-- Name: class_schedules_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.class_schedules ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.class_schedules_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 237 (class 1259 OID 16547)
-- Name: course_sections; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.course_sections (
    id bigint NOT NULL,
    section_code character varying(30) NOT NULL,
    course_id bigint NOT NULL,
    semester_id bigint NOT NULL,
    lecturer_id bigint,
    max_seats integer NOT NULL,
    current_seats integer DEFAULT 0 NOT NULL,
    status character varying(20) DEFAULT 'OPEN'::character varying NOT NULL,
    CONSTRAINT course_sections_check CHECK (((current_seats >= 0) AND (current_seats <= max_seats))),
    CONSTRAINT course_sections_max_seats_check CHECK ((max_seats > 0))
);


ALTER TABLE public.course_sections OWNER TO postgres;

--
-- TOC entry 236 (class 1259 OID 16546)
-- Name: course_sections_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.course_sections ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.course_sections_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 231 (class 1259 OID 16513)
-- Name: courses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.courses (
    id bigint NOT NULL,
    code character varying(20) NOT NULL,
    name character varying(150) NOT NULL,
    credits integer NOT NULL,
    theory_credits integer DEFAULT 0 NOT NULL,
    lab_credits integer DEFAULT 0 NOT NULL,
    prerequisite_course_id bigint,
    CONSTRAINT courses_credits_check CHECK ((credits > 0))
);


ALTER TABLE public.courses OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 16512)
-- Name: courses_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.courses ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.courses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 241 (class 1259 OID 16593)
-- Name: enrollments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.enrollments (
    id bigint NOT NULL,
    student_id bigint NOT NULL,
    section_id bigint NOT NULL,
    registered_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    status character varying(20) DEFAULT 'REGISTERED'::character varying NOT NULL
);


ALTER TABLE public.enrollments OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 16592)
-- Name: enrollments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.enrollments ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.enrollments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 221 (class 1259 OID 16438)
-- Name: faculties; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.faculties (
    id bigint NOT NULL,
    code character varying(20) NOT NULL,
    name character varying(150) NOT NULL
);


ALTER TABLE public.faculties OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 16437)
-- Name: faculties_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.faculties ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.faculties_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 243 (class 1259 OID 16613)
-- Name: grades; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.grades (
    id bigint NOT NULL,
    enrollment_id bigint NOT NULL,
    attendance_score numeric(4,2),
    lms_quiz_score numeric(4,2),
    skill_test_score numeric(4,2),
    final_exam_score numeric(4,2),
    total_score_10 numeric(4,2),
    letter_grade character varying(5),
    gpa_point numeric(3,2),
    is_locked boolean DEFAULT false NOT NULL,
    CONSTRAINT grades_attendance_score_check CHECK (((attendance_score >= (0)::numeric) AND (attendance_score <= (10)::numeric))),
    CONSTRAINT grades_final_exam_score_check CHECK (((final_exam_score >= (0)::numeric) AND (final_exam_score <= (10)::numeric))),
    CONSTRAINT grades_lms_quiz_score_check CHECK (((lms_quiz_score >= (0)::numeric) AND (lms_quiz_score <= (10)::numeric))),
    CONSTRAINT grades_skill_test_score_check CHECK (((skill_test_score >= (0)::numeric) AND (skill_test_score <= (10)::numeric)))
);


ALTER TABLE public.grades OWNER TO postgres;

--
-- TOC entry 242 (class 1259 OID 16612)
-- Name: grades_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.grades ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.grades_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 229 (class 1259 OID 16493)
-- Name: lecturers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.lecturers (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    lecturer_code character varying(20) NOT NULL,
    faculty_id bigint NOT NULL,
    degree character varying(50)
);


ALTER TABLE public.lecturers OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 16492)
-- Name: lecturers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.lecturers ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.lecturers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 223 (class 1259 OID 16446)
-- Name: majors; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.majors (
    id bigint NOT NULL,
    code character varying(20) NOT NULL,
    name character varying(150) NOT NULL,
    faculty_id bigint NOT NULL
);


ALTER TABLE public.majors OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 16445)
-- Name: majors_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.majors ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.majors_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 216 (class 1259 OID 16401)
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.roles (
    id bigint NOT NULL,
    name character varying(50) NOT NULL,
    description character varying(255)
);


ALTER TABLE public.roles OWNER TO postgres;

--
-- TOC entry 215 (class 1259 OID 16400)
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.roles ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.roles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 235 (class 1259 OID 16538)
-- Name: rooms; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.rooms (
    id bigint NOT NULL,
    room_code character varying(30) NOT NULL,
    building character varying(50) NOT NULL,
    capacity integer NOT NULL,
    room_type character varying(30) NOT NULL,
    CONSTRAINT rooms_capacity_check CHECK ((capacity > 0))
);


ALTER TABLE public.rooms OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 16537)
-- Name: rooms_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.rooms ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.rooms_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 233 (class 1259 OID 16529)
-- Name: semesters; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.semesters (
    id bigint NOT NULL,
    academic_year character varying(20) NOT NULL,
    term integer NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    registration_open boolean DEFAULT false NOT NULL,
    is_current boolean DEFAULT false NOT NULL,
    CONSTRAINT semesters_term_check CHECK ((term = ANY (ARRAY[1, 2, 3])))
);


ALTER TABLE public.semesters OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 16528)
-- Name: semesters_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.semesters ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.semesters_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 227 (class 1259 OID 16472)
-- Name: students; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.students (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    student_code character varying(20) NOT NULL,
    class_id bigint NOT NULL,
    date_of_birth date,
    gender character varying(10),
    gpa numeric(4,2) DEFAULT 0.00
);


ALTER TABLE public.students OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 16471)
-- Name: students_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.students ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.students_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 245 (class 1259 OID 16631)
-- Name: tuition_invoices; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tuition_invoices (
    id bigint NOT NULL,
    student_id bigint NOT NULL,
    semester_id bigint NOT NULL,
    total_credits integer DEFAULT 0 NOT NULL,
    total_amount numeric(12,2) DEFAULT 0 NOT NULL,
    paid_amount numeric(12,2) DEFAULT 0 NOT NULL,
    status character varying(20) DEFAULT 'UNPAID'::character varying NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.tuition_invoices OWNER TO postgres;

--
-- TOC entry 244 (class 1259 OID 16630)
-- Name: tuition_invoices_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.tuition_invoices ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tuition_invoices_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 219 (class 1259 OID 16422)
-- Name: user_roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_roles (
    user_id bigint NOT NULL,
    role_id bigint NOT NULL
);


ALTER TABLE public.user_roles OWNER TO postgres;

--
-- TOC entry 218 (class 1259 OID 16409)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    username character varying(50) NOT NULL,
    password_hash character varying(255) NOT NULL,
    full_name character varying(100) NOT NULL,
    email character varying(100) NOT NULL,
    phone character varying(20),
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 217 (class 1259 OID 16408)
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.users ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 5074 (class 0 OID 16459)
-- Dependencies: 225
-- Data for Name: academic_classes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.academic_classes (id, class_code, major_id, cohort_year) FROM stdin;
1	CNTTK22A	1	2023
\.


--
-- TOC entry 5088 (class 0 OID 16574)
-- Dependencies: 239
-- Data for Name: class_schedules; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.class_schedules (id, section_id, room_id, day_of_week, start_period, end_period) FROM stdin;
1	1	1	2	1	3
2	2	1	4	7	9
4	5	1	2	2	4
5	7	1	2	6	8
6	8	1	3	1	2
7	9	1	4	1	3
8	10	1	5	6	8
9	11	1	6	1	3
\.


--
-- TOC entry 5086 (class 0 OID 16547)
-- Dependencies: 237
-- Data for Name: course_sections; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.course_sections (id, section_code, course_id, semester_id, lecturer_id, max_seats, current_seats, status) FROM stdin;
6	INT1399_RACE_TEST	1	1	1	30	29	OPEN
1	INT1340_K22A_01	1	1	1	60	6	OPEN
2	INT1341_K22A_01	2	1	4	50	7	OPEN
5	INT1341_K22A_02	2	1	4	40	6	OPEN
11	INT1405_K22A_D1	7	1	9	55	6	OPEN
10	INT1404_K22A_D1	6	1	8	55	6	OPEN
9	INT1403_K22A_D1	5	1	7	60	6	OPEN
8	INT1402_K22A_D1	4	1	6	65	7	OPEN
7	INT1401_K22A_D1	3	1	5	60	7	OPEN
\.


--
-- TOC entry 5080 (class 0 OID 16513)
-- Dependencies: 231
-- Data for Name: courses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.courses (id, code, name, credits, theory_credits, lab_credits, prerequisite_course_id) FROM stdin;
1	INT1340	Lập trình hướng đối tượng Java	3	2	1	\N
2	INT1341	Cơ sở dữ liệu phân tán	3	2	1	\N
3	INT1401	Lập trình cho thiết bị di động	3	0	0	\N
4	INT1402	Chuyển đổi số	2	0	0	\N
5	INT1403	Điện toán đám mây	3	0	0	\N
6	INT1404	Xử lý ảnh	3	0	0	\N
7	INT1405	Học máy	3	0	0	\N
\.


--
-- TOC entry 5090 (class 0 OID 16593)
-- Dependencies: 241
-- Data for Name: enrollments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.enrollments (id, student_id, section_id, registered_at, status) FROM stdin;
73	2	2	2026-11-30 10:56:56.855319	REGISTERED
74	3	5	2026-11-30 10:55:56.855319	REGISTERED
75	4	7	2026-11-30 10:54:56.855319	REGISTERED
76	5	8	2026-11-30 10:53:56.855319	REGISTERED
77	6	9	2026-11-30 10:52:56.855319	REGISTERED
78	7	10	2026-11-30 10:51:56.855319	REGISTERED
79	8	11	2026-11-30 10:50:56.855319	REGISTERED
80	9	1	2026-11-30 10:49:56.855319	REGISTERED
81	10	2	2026-11-30 10:48:56.855319	REGISTERED
82	20	5	2026-11-30 10:47:56.855319	REGISTERED
83	21	7	2026-11-30 10:46:56.855319	REGISTERED
84	22	8	2026-11-30 10:45:56.855319	REGISTERED
85	23	9	2026-11-30 10:44:56.855319	REGISTERED
86	24	10	2026-11-30 10:43:56.855319	REGISTERED
87	25	11	2026-11-30 10:42:56.855319	REGISTERED
88	26	1	2026-11-30 10:41:56.855319	REGISTERED
89	27	2	2026-11-30 10:40:56.855319	REGISTERED
90	28	5	2026-11-30 10:39:56.855319	REGISTERED
91	29	7	2026-11-30 10:38:56.855319	REGISTERED
92	30	8	2026-11-30 10:37:56.855319	REGISTERED
93	31	9	2026-11-30 10:36:56.855319	REGISTERED
94	32	10	2026-11-30 10:35:56.855319	REGISTERED
95	33	11	2026-11-30 10:34:56.855319	REGISTERED
96	34	1	2026-11-30 10:33:56.855319	REGISTERED
97	35	2	2026-11-30 10:32:56.855319	REGISTERED
98	36	5	2026-11-30 10:31:56.855319	REGISTERED
99	37	7	2026-11-30 10:30:56.855319	REGISTERED
100	38	8	2026-11-30 10:29:56.855319	REGISTERED
101	39	9	2026-11-30 10:28:56.855319	REGISTERED
102	40	10	2026-11-30 10:27:56.855319	REGISTERED
103	41	11	2026-11-30 10:26:56.855319	REGISTERED
1	1	1	2026-11-15 17:48:58.648849	REGISTERED
2	1	2	2026-11-15 17:48:59.603948	REGISTERED
25	1	11	2026-11-30 10:14:53.072589	REGISTERED
26	1	10	2026-11-30 10:14:54.78206	REGISTERED
27	1	9	2026-11-30 10:14:58.367142	REGISTERED
28	1	8	2026-11-30 10:15:00.111238	REGISTERED
104	42	1	2026-11-30 10:25:56.855319	REGISTERED
105	43	2	2026-11-30 10:24:56.855319	REGISTERED
106	44	5	2026-11-30 10:23:56.855319	REGISTERED
107	45	7	2026-11-30 10:22:56.855319	REGISTERED
108	46	8	2026-11-30 10:21:56.855319	REGISTERED
109	47	9	2026-11-30 10:20:56.855319	REGISTERED
110	48	10	2026-11-30 10:19:56.855319	REGISTERED
111	49	11	2026-11-30 10:18:56.855319	REGISTERED
112	50	1	2026-11-30 10:17:56.855319	REGISTERED
113	51	2	2026-11-30 10:16:56.855319	REGISTERED
114	52	5	2026-11-30 10:15:56.855319	REGISTERED
115	53	7	2026-11-30 10:14:56.855319	REGISTERED
116	54	8	2026-11-30 10:13:56.855319	REGISTERED
24	1	7	2026-11-30 10:14:48.225566	REGISTERED
\.


--
-- TOC entry 5070 (class 0 OID 16438)
-- Dependencies: 221
-- Data for Name: faculties; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.faculties (id, code, name) FROM stdin;
1	CNTT	Khoa Công nghệ thông tin
\.


--
-- TOC entry 5092 (class 0 OID 16613)
-- Dependencies: 243
-- Data for Name: grades; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.grades (id, enrollment_id, attendance_score, lms_quiz_score, skill_test_score, final_exam_score, total_score_10, letter_grade, gpa_point, is_locked) FROM stdin;
1	1	8.00	8.00	7.00	9.00	8.20	B+	3.50	f
2	2	9.00	8.50	8.00	7.50	7.90	B	3.00	f
3	24	10.00	7.50	8.50	6.50	7.40	B	3.00	f
4	25	8.00	8.00	9.00	7.00	7.80	B	3.00	f
5	26	8.50	8.50	9.50	7.50	8.30	B+	3.50	f
6	27	9.00	9.00	10.00	8.00	8.80	A	4.00	f
7	28	9.50	9.50	7.00	8.50	8.30	B+	3.50	f
8	73	9.50	8.00	8.50	7.00	7.70	B	3.00	f
9	74	10.00	8.50	9.00	7.50	8.20	B+	3.50	f
10	75	8.00	9.00	9.50	8.00	8.60	A	4.00	f
11	76	8.50	9.50	10.00	8.50	9.10	A	4.00	f
12	77	9.00	10.00	7.00	9.00	8.60	A	4.00	f
13	78	9.50	7.50	7.50	9.50	8.60	A	4.00	f
14	79	10.00	8.00	8.00	10.00	9.10	A	4.00	f
15	80	8.00	8.50	8.50	6.50	7.50	B	3.00	f
16	81	8.50	9.00	9.00	7.00	8.00	B+	3.50	f
17	82	9.00	9.50	9.50	7.50	8.50	A	4.00	f
18	83	9.50	10.00	10.00	8.00	9.00	A	4.00	f
19	84	10.00	7.50	7.00	8.50	8.00	B+	3.50	f
20	85	8.00	8.00	7.50	9.00	8.40	B+	3.50	f
21	86	8.50	8.50	8.00	9.50	8.90	A	4.00	f
22	87	9.00	9.00	8.50	10.00	9.40	A	4.00	f
23	88	9.50	9.50	9.00	6.50	7.90	B	3.00	f
24	89	10.00	10.00	9.50	7.00	8.40	B+	3.50	f
25	90	8.00	7.50	10.00	7.50	8.30	B+	3.50	f
26	91	8.50	8.00	7.00	8.00	7.70	B	3.00	f
27	92	9.00	8.50	7.50	8.50	8.20	B+	3.50	f
28	93	9.50	9.00	8.00	9.00	8.70	A	4.00	f
29	94	10.00	9.50	8.50	9.50	9.20	A	4.00	f
30	95	8.00	10.00	9.00	10.00	9.60	A	4.00	f
31	96	8.50	7.50	9.50	6.50	7.70	B	3.00	f
32	97	9.00	8.00	10.00	7.00	8.20	B+	3.50	f
33	98	9.50	8.50	7.00	7.50	7.60	B	3.00	f
34	99	10.00	9.00	7.50	8.00	8.10	B+	3.50	f
35	100	8.00	9.50	8.00	8.50	8.50	A	4.00	f
36	101	8.50	10.00	8.50	9.00	9.00	A	4.00	f
37	102	9.00	7.50	9.00	9.50	9.00	A	4.00	f
38	103	9.50	8.00	9.50	10.00	9.50	A	4.00	f
39	104	10.00	8.50	10.00	6.50	8.00	B+	3.50	f
40	105	8.00	9.00	7.00	7.00	7.40	B	3.00	f
41	106	8.50	9.50	7.50	7.50	7.90	B	3.00	f
42	107	9.00	10.00	8.00	8.00	8.40	B+	3.50	f
43	108	9.50	7.50	8.50	8.50	8.40	B+	3.50	f
44	109	10.00	8.00	9.00	9.00	8.90	A	4.00	f
45	110	8.00	8.50	9.50	9.50	9.30	A	4.00	f
46	111	8.50	9.00	10.00	10.00	9.80	A	4.00	f
\.


--
-- TOC entry 5078 (class 0 OID 16493)
-- Dependencies: 229
-- Data for Name: lecturers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.lecturers (id, user_id, lecturer_code, faculty_id, degree) FROM stdin;
1	2	GV001	1	Tiến sĩ
4	129	GV002	1	\N
5	130	GV003	1	\N
6	131	GV004	1	\N
7	132	GV005	1	\N
8	133	GV006	1	\N
9	134	GV007	1	\N
\.


--
-- TOC entry 5072 (class 0 OID 16446)
-- Dependencies: 223
-- Data for Name: majors; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.majors (id, code, name, faculty_id) FROM stdin;
1	7480201	Công nghệ thông tin	1
\.


--
-- TOC entry 5065 (class 0 OID 16401)
-- Dependencies: 216
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.roles (id, name, description) FROM stdin;
1	ROLE_STUDENT	Sinh viên
2	ROLE_LECTURER	Giảng viên
3	ROLE_ACADEMIC	Phòng Đào tạo
\.


--
-- TOC entry 5084 (class 0 OID 16538)
-- Dependencies: 235
-- Data for Name: rooms; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.rooms (id, room_code, building, capacity, room_type) FROM stdin;
1	C1-302	Nhà C1	65	LT
2	C2-405	Nhà C2	40	PM
\.


--
-- TOC entry 5082 (class 0 OID 16529)
-- Dependencies: 233
-- Data for Name: semesters; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.semesters (id, academic_year, term, start_date, end_date, registration_open, is_current) FROM stdin;
1	2026-2027	1	2026-09-01	2027-01-15	t	t
\.


--
-- TOC entry 5076 (class 0 OID 16472)
-- Dependencies: 227
-- Data for Name: students; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.students (id, user_id, student_code, class_id, date_of_birth, gender, gpa) FROM stdin;
1	1	DTC235200592	1	2005-08-13	MALE	3.45
2	14	DTC235200601	1	2005-01-01	MALE	0.00
3	15	DTC235200602	1	2005-01-01	MALE	0.00
4	16	DTC235200603	1	2005-01-01	MALE	0.00
5	17	DTC235200604	1	2005-01-01	MALE	0.00
6	18	DTC235200605	1	2005-01-01	MALE	0.00
7	19	DTC235200606	1	2005-01-01	MALE	0.00
8	20	DTC235200607	1	2005-01-01	MALE	0.00
9	21	DTC235200608	1	2005-01-01	MALE	0.00
10	22	DTC235200609	1	2005-01-01	MALE	0.00
20	35	DTC235200610	1	2005-02-05	MALE	0.00
21	36	DTC235200611	1	2005-02-06	FEMALE	0.00
22	37	DTC235200612	1	2005-02-07	MALE	0.00
23	38	DTC235200613	1	2005-02-08	FEMALE	0.00
24	39	DTC235200614	1	2005-02-09	MALE	0.00
25	40	DTC235200615	1	2005-02-10	FEMALE	0.00
26	41	DTC235200616	1	2005-02-11	MALE	0.00
27	42	DTC235200617	1	2005-02-12	FEMALE	0.00
28	43	DTC235200618	1	2005-02-13	MALE	0.00
29	44	DTC235200619	1	2005-02-14	FEMALE	0.00
30	45	DTC235200620	1	2005-02-15	MALE	0.00
31	46	DTC235200621	1	2005-02-16	FEMALE	0.00
32	47	DTC235200622	1	2005-02-17	MALE	0.00
33	48	DTC235200623	1	2005-02-18	FEMALE	0.00
34	49	DTC235200624	1	2005-02-19	MALE	0.00
35	50	DTC235200625	1	2005-02-20	FEMALE	0.00
36	51	DTC235200626	1	2005-02-21	MALE	0.00
37	52	DTC235200627	1	2005-02-22	FEMALE	0.00
38	53	DTC235200628	1	2005-02-23	MALE	0.00
39	54	DTC235200629	1	2005-02-24	FEMALE	0.00
40	55	DTC235200630	1	2005-02-25	MALE	0.00
41	56	DTC235200631	1	2005-02-26	FEMALE	0.00
42	57	DTC235200632	1	2005-02-27	MALE	0.00
43	58	DTC235200633	1	2005-02-28	FEMALE	0.00
44	59	DTC235200634	1	2005-03-01	MALE	0.00
45	60	DTC235200635	1	2005-03-02	FEMALE	0.00
46	61	DTC235200636	1	2005-03-03	MALE	0.00
47	62	DTC235200637	1	2005-03-04	FEMALE	0.00
48	63	DTC235200638	1	2005-03-05	MALE	0.00
49	64	DTC235200639	1	2005-03-06	FEMALE	0.00
50	65	DTC235200640	1	2005-03-07	MALE	0.00
51	66	DTC235200641	1	2005-03-08	FEMALE	0.00
52	67	DTC235200642	1	2005-03-09	MALE	0.00
53	68	DTC235200643	1	2005-03-10	FEMALE	0.00
54	69	DTC235200644	1	2005-03-11	MALE	0.00
\.


--
-- TOC entry 5094 (class 0 OID 16631)
-- Dependencies: 245
-- Data for Name: tuition_invoices; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tuition_invoices (id, student_id, semester_id, total_credits, total_amount, paid_amount, status, updated_at) FROM stdin;
1	1	1	20	9000000.00	0.00	UNPAID	2026-11-30 10:15:00.12842
\.


--
-- TOC entry 5068 (class 0 OID 16422)
-- Dependencies: 219
-- Data for Name: user_roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_roles (user_id, role_id) FROM stdin;
1	1
2	2
14	1
15	1
16	1
17	1
18	1
19	1
20	1
21	1
22	1
35	1
36	1
37	1
38	1
39	1
40	1
41	1
42	1
43	1
44	1
45	1
46	1
47	1
48	1
49	1
50	1
51	1
52	1
53	1
54	1
55	1
56	1
57	1
58	1
59	1
60	1
61	1
62	1
63	1
64	1
65	1
66	1
67	1
68	1
69	1
129	2
130	2
131	2
132	2
133	2
134	2
\.


--
-- TOC entry 5067 (class 0 OID 16409)
-- Dependencies: 218
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, username, password_hash, full_name, email, phone, is_active, created_at) FROM stdin;
14	DTC235200601	$2a$10$dummyhash	Nguyễn Minh Anh	dtc235200601@ictu.edu.vn	\N	t	2026-11-30 08:39:09.059286
15	DTC235200602	$2a$10$dummyhash	Trần Quốc Bảo	dtc235200602@ictu.edu.vn	\N	t	2026-11-30 08:39:09.059286
16	DTC235200603	$2a$10$dummyhash	Lê Thị Thu Hà	dtc235200603@ictu.edu.vn	\N	t	2026-11-30 08:39:09.059286
17	DTC235200604	$2a$10$dummyhash	Hoàng Văn Nam	dtc235200604@ictu.edu.vn	\N	t	2026-11-30 08:39:09.059286
18	DTC235200605	$2a$10$dummyhash	Phạm Thị Lan Chi	dtc235200605@ictu.edu.vn	\N	t	2026-11-30 08:39:09.059286
19	DTC235200606	$2a$10$dummyhash	Vũ Đức Mạnh	dtc235200606@ictu.edu.vn	\N	t	2026-11-30 08:39:09.059286
20	DTC235200607	$2a$10$dummyhash	Đặng Thị Mai	dtc235200607@ictu.edu.vn	\N	t	2026-11-30 08:39:09.059286
1	DTC235200592	$2a$10$LgCqXQY8h8A/1ndhtgZMmep6ITKpEPsjj9jcPgLWYmVCXfw2B3asa	Phạm Công Phúc	dtc235200592@ictu.edu.vn	\N	t	2026-11-15 15:33:27.157818
2	GV001	$2a$10$Ly/kAVPA7B/Qf3twn4Ebm.g1HeNlLZK/3FjX1erk3Hdp76FFf9Qye	TS. Nguyễn Văn An	annv@ictu.edu.vn	\N	t	2026-11-15 15:33:27.157818
21	DTC235200608	$2a$10$dummyhash	Bùi Quang Huy	dtc235200608@ictu.edu.vn	\N	t	2026-11-30 08:39:09.059286
22	DTC235200609	$2a$10$dummyhash	Đỗ Thùy Linh	dtc235200609@ictu.edu.vn	\N	t	2026-11-30 08:39:09.059286
35	DTC235200610	$2a$10$dummyhash	Ngô Tuấn Kiệt	dtc235200610@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
36	DTC235200611	$2a$10$dummyhash	Dương Thị Hương	dtc235200611@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
37	DTC235200612	$2a$10$dummyhash	Lý Văn Hùng	dtc235200612@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
38	DTC235200613	$2a$10$dummyhash	Trịnh Ngọc Ánh	dtc235200613@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
39	DTC235200614	$2a$10$dummyhash	Đinh Công Thành	dtc235200614@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
40	DTC235200615	$2a$10$dummyhash	Lương Thị Thảo	dtc235200615@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
41	DTC235200616	$2a$10$dummyhash	Phan Anh Tuấn	dtc235200616@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
42	DTC235200617	$2a$10$dummyhash	Võ Thị Ngọc Bích	dtc235200617@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
43	DTC235200618	$2a$10$dummyhash	Trương Minh Đức	dtc235200618@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
44	DTC235200619	$2a$10$dummyhash	Nguyễn Thị Kim Ngân	dtc235200619@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
45	DTC235200620	$2a$10$dummyhash	Lê Hoàng Long	dtc235200620@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
46	DTC235200621	$2a$10$dummyhash	Phạm Văn Dũng	dtc235200621@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
13	admin	$2a$10$/zMfVtDgCq7X/ZWrkQnufeZnh15RK1QuN2HomMuz6NkWea0ObMO7K	Cán bộ Phòng Đào tạo ICTU	daotao@ictu.edu.vn	\N	t	2026-11-30 08:39:09.059286
47	DTC235200622	$2a$10$dummyhash	Trần Thị Thanh Tâm	dtc235200622@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
48	DTC235200623	$2a$10$dummyhash	Hoàng Gia Khánh	dtc235200623@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
49	DTC235200624	$2a$10$dummyhash	Vũ Thị Yến Nhi	dtc235200624@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
50	DTC235200625	$2a$10$dummyhash	Đặng Quốc Đạt	dtc235200625@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
51	DTC235200626	$2a$10$dummyhash	Bùi Thị Phương Uyên	dtc235200626@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
52	DTC235200627	$2a$10$dummyhash	Đỗ Minh Quân	dtc235200627@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
53	DTC235200628	$2a$10$dummyhash	Ngô Thị Hồng Nhung	dtc235200628@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
54	DTC235200629	$2a$10$dummyhash	Dương Văn Toàn	dtc235200629@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
55	DTC235200630	$2a$10$dummyhash	Lê Thị Cẩm Tú	dtc235200630@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
56	DTC235200631	$2a$10$dummyhash	Nguyễn Đức Thịnh	dtc235200631@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
57	DTC235200632	$2a$10$dummyhash	Trần Hải Yến	dtc235200632@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
58	DTC235200633	$2a$10$dummyhash	Phạm Minh Hiếu	dtc235200633@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
59	DTC235200634	$2a$10$dummyhash	Hoàng Thị Khánh Ly	dtc235200634@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
60	DTC235200635	$2a$10$dummyhash	Vũ Tiến Đạt	dtc235200635@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
61	DTC235200636	$2a$10$dummyhash	Đặng Thanh Trúc	dtc235200636@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
62	DTC235200637	$2a$10$dummyhash	Bùi Văn Khoa	dtc235200637@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
63	DTC235200638	$2a$10$dummyhash	Đỗ Thị Quỳnh Như	dtc235200638@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
64	DTC235200639	$2a$10$dummyhash	Ngô Xuân Trường	dtc235200639@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
65	DTC235200640	$2a$10$dummyhash	Dương Minh Khang	dtc235200640@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
66	DTC235200641	$2a$10$dummyhash	Lê Văn Sơn	dtc235200641@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
67	DTC235200642	$2a$10$dummyhash	Nguyễn Thị Bảo Trâm	dtc235200642@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
68	DTC235200643	$2a$10$dummyhash	Trần Nhật Minh	dtc235200643@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
69	DTC235200644	$2a$10$dummyhash	Phạm Thùy Dương	dtc235200644@ictu.edu.vn	\N	t	2026-11-30 10:57:32.596295
130	GV003	$2a$10$dummyhash	TS. Lê Hoàng Cường	gv003@ictu.edu.vn	\N	t	2026-12-01 02:05:37.180756
131	GV004	$2a$10$dummyhash	ThS. Phạm Minh Dũng	gv004@ictu.edu.vn	\N	t	2026-12-01 02:05:37.180756
132	GV005	$2a$10$dummyhash	TS. Vũ Thị Lan Hương	gv005@ictu.edu.vn	\N	t	2026-12-01 02:05:37.180756
133	GV006	$2a$10$dummyhash	ThS. Đặng Quốc Khánh	gv006@ictu.edu.vn	\N	t	2026-12-01 02:05:37.180756
134	GV007	$2a$10$dummyhash	TS. Bùi Thanh Tùng	gv007@ictu.edu.vn	\N	t	2026-12-01 02:05:37.180756
129	GV002	$2a$10$r9hxGO11O.tmV6z/lrADGOiQQzOSWgo4G1/ZPI/9GwI1nuzQA9y8G	ThS. Trần Thị Bình	gv002@ictu.edu.vn	\N	t	2026-12-01 02:05:37.180756
\.


--
-- TOC entry 5100 (class 0 OID 0)
-- Dependencies: 224
-- Name: academic_classes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.academic_classes_id_seq', 1, true);


--
-- TOC entry 5101 (class 0 OID 0)
-- Dependencies: 238
-- Name: class_schedules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.class_schedules_id_seq', 9, true);


--
-- TOC entry 5102 (class 0 OID 0)
-- Dependencies: 236
-- Name: course_sections_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.course_sections_id_seq', 11, true);


--
-- TOC entry 5103 (class 0 OID 0)
-- Dependencies: 230
-- Name: courses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.courses_id_seq', 7, true);


--
-- TOC entry 5104 (class 0 OID 0)
-- Dependencies: 240
-- Name: enrollments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.enrollments_id_seq', 116, true);


--
-- TOC entry 5105 (class 0 OID 0)
-- Dependencies: 220
-- Name: faculties_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.faculties_id_seq', 1, true);


--
-- TOC entry 5106 (class 0 OID 0)
-- Dependencies: 242
-- Name: grades_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.grades_id_seq', 46, true);


--
-- TOC entry 5107 (class 0 OID 0)
-- Dependencies: 228
-- Name: lecturers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.lecturers_id_seq', 9, true);


--
-- TOC entry 5108 (class 0 OID 0)
-- Dependencies: 222
-- Name: majors_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.majors_id_seq', 1, true);


--
-- TOC entry 5109 (class 0 OID 0)
-- Dependencies: 215
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_id_seq', 3, true);


--
-- TOC entry 5110 (class 0 OID 0)
-- Dependencies: 234
-- Name: rooms_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.rooms_id_seq', 2, true);


--
-- TOC entry 5111 (class 0 OID 0)
-- Dependencies: 232
-- Name: semesters_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.semesters_id_seq', 1, true);


--
-- TOC entry 5112 (class 0 OID 0)
-- Dependencies: 226
-- Name: students_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.students_id_seq', 98, true);


--
-- TOC entry 5113 (class 0 OID 0)
-- Dependencies: 244
-- Name: tuition_invoices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tuition_invoices_id_seq', 1, true);


--
-- TOC entry 5114 (class 0 OID 0)
-- Dependencies: 217
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 134, true);


--
-- TOC entry 4859 (class 2606 OID 16465)
-- Name: academic_classes academic_classes_class_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.academic_classes
    ADD CONSTRAINT academic_classes_class_code_key UNIQUE (class_code);


--
-- TOC entry 4861 (class 2606 OID 16463)
-- Name: academic_classes academic_classes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.academic_classes
    ADD CONSTRAINT academic_classes_pkey PRIMARY KEY (id);


--
-- TOC entry 4889 (class 2606 OID 16581)
-- Name: class_schedules class_schedules_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.class_schedules
    ADD CONSTRAINT class_schedules_pkey PRIMARY KEY (id);


--
-- TOC entry 4885 (class 2606 OID 16555)
-- Name: course_sections course_sections_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.course_sections
    ADD CONSTRAINT course_sections_pkey PRIMARY KEY (id);


--
-- TOC entry 4887 (class 2606 OID 16557)
-- Name: course_sections course_sections_section_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.course_sections
    ADD CONSTRAINT course_sections_section_code_key UNIQUE (section_code);


--
-- TOC entry 4875 (class 2606 OID 16522)
-- Name: courses courses_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.courses
    ADD CONSTRAINT courses_code_key UNIQUE (code);


--
-- TOC entry 4877 (class 2606 OID 16520)
-- Name: courses courses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.courses
    ADD CONSTRAINT courses_pkey PRIMARY KEY (id);


--
-- TOC entry 4891 (class 2606 OID 16599)
-- Name: enrollments enrollments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.enrollments
    ADD CONSTRAINT enrollments_pkey PRIMARY KEY (id);


--
-- TOC entry 4893 (class 2606 OID 16601)
-- Name: enrollments enrollments_student_id_section_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.enrollments
    ADD CONSTRAINT enrollments_student_id_section_id_key UNIQUE (student_id, section_id);


--
-- TOC entry 4851 (class 2606 OID 16444)
-- Name: faculties faculties_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.faculties
    ADD CONSTRAINT faculties_code_key UNIQUE (code);


--
-- TOC entry 4853 (class 2606 OID 16442)
-- Name: faculties faculties_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.faculties
    ADD CONSTRAINT faculties_pkey PRIMARY KEY (id);


--
-- TOC entry 4895 (class 2606 OID 16624)
-- Name: grades grades_enrollment_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.grades
    ADD CONSTRAINT grades_enrollment_id_key UNIQUE (enrollment_id);


--
-- TOC entry 4897 (class 2606 OID 16622)
-- Name: grades grades_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.grades
    ADD CONSTRAINT grades_pkey PRIMARY KEY (id);


--
-- TOC entry 4869 (class 2606 OID 16501)
-- Name: lecturers lecturers_lecturer_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lecturers
    ADD CONSTRAINT lecturers_lecturer_code_key UNIQUE (lecturer_code);


--
-- TOC entry 4871 (class 2606 OID 16497)
-- Name: lecturers lecturers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lecturers
    ADD CONSTRAINT lecturers_pkey PRIMARY KEY (id);


--
-- TOC entry 4873 (class 2606 OID 16499)
-- Name: lecturers lecturers_user_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lecturers
    ADD CONSTRAINT lecturers_user_id_key UNIQUE (user_id);


--
-- TOC entry 4855 (class 2606 OID 16452)
-- Name: majors majors_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.majors
    ADD CONSTRAINT majors_code_key UNIQUE (code);


--
-- TOC entry 4857 (class 2606 OID 16450)
-- Name: majors majors_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.majors
    ADD CONSTRAINT majors_pkey PRIMARY KEY (id);


--
-- TOC entry 4839 (class 2606 OID 16407)
-- Name: roles roles_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_name_key UNIQUE (name);


--
-- TOC entry 4841 (class 2606 OID 16405)
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- TOC entry 4881 (class 2606 OID 16543)
-- Name: rooms rooms_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rooms
    ADD CONSTRAINT rooms_pkey PRIMARY KEY (id);


--
-- TOC entry 4883 (class 2606 OID 16545)
-- Name: rooms rooms_room_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rooms
    ADD CONSTRAINT rooms_room_code_key UNIQUE (room_code);


--
-- TOC entry 4879 (class 2606 OID 16536)
-- Name: semesters semesters_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.semesters
    ADD CONSTRAINT semesters_pkey PRIMARY KEY (id);


--
-- TOC entry 4863 (class 2606 OID 16477)
-- Name: students students_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_pkey PRIMARY KEY (id);


--
-- TOC entry 4865 (class 2606 OID 16481)
-- Name: students students_student_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_student_code_key UNIQUE (student_code);


--
-- TOC entry 4867 (class 2606 OID 16479)
-- Name: students students_user_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_user_id_key UNIQUE (user_id);


--
-- TOC entry 4899 (class 2606 OID 16640)
-- Name: tuition_invoices tuition_invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tuition_invoices
    ADD CONSTRAINT tuition_invoices_pkey PRIMARY KEY (id);


--
-- TOC entry 4901 (class 2606 OID 16642)
-- Name: tuition_invoices tuition_invoices_student_id_semester_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tuition_invoices
    ADD CONSTRAINT tuition_invoices_student_id_semester_id_key UNIQUE (student_id, semester_id);


--
-- TOC entry 4849 (class 2606 OID 16426)
-- Name: user_roles user_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_pkey PRIMARY KEY (user_id, role_id);


--
-- TOC entry 4843 (class 2606 OID 16421)
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- TOC entry 4845 (class 2606 OID 16417)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 4847 (class 2606 OID 16419)
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- TOC entry 4905 (class 2606 OID 16466)
-- Name: academic_classes academic_classes_major_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.academic_classes
    ADD CONSTRAINT academic_classes_major_id_fkey FOREIGN KEY (major_id) REFERENCES public.majors(id);


--
-- TOC entry 4914 (class 2606 OID 16587)
-- Name: class_schedules class_schedules_room_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.class_schedules
    ADD CONSTRAINT class_schedules_room_id_fkey FOREIGN KEY (room_id) REFERENCES public.rooms(id);


--
-- TOC entry 4915 (class 2606 OID 16582)
-- Name: class_schedules class_schedules_section_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.class_schedules
    ADD CONSTRAINT class_schedules_section_id_fkey FOREIGN KEY (section_id) REFERENCES public.course_sections(id) ON DELETE CASCADE;


--
-- TOC entry 4911 (class 2606 OID 16558)
-- Name: course_sections course_sections_course_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.course_sections
    ADD CONSTRAINT course_sections_course_id_fkey FOREIGN KEY (course_id) REFERENCES public.courses(id);


--
-- TOC entry 4912 (class 2606 OID 16568)
-- Name: course_sections course_sections_lecturer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.course_sections
    ADD CONSTRAINT course_sections_lecturer_id_fkey FOREIGN KEY (lecturer_id) REFERENCES public.lecturers(id);


--
-- TOC entry 4913 (class 2606 OID 16563)
-- Name: course_sections course_sections_semester_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.course_sections
    ADD CONSTRAINT course_sections_semester_id_fkey FOREIGN KEY (semester_id) REFERENCES public.semesters(id);


--
-- TOC entry 4910 (class 2606 OID 16523)
-- Name: courses courses_prerequisite_course_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.courses
    ADD CONSTRAINT courses_prerequisite_course_id_fkey FOREIGN KEY (prerequisite_course_id) REFERENCES public.courses(id);


--
-- TOC entry 4916 (class 2606 OID 16607)
-- Name: enrollments enrollments_section_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.enrollments
    ADD CONSTRAINT enrollments_section_id_fkey FOREIGN KEY (section_id) REFERENCES public.course_sections(id);


--
-- TOC entry 4917 (class 2606 OID 16602)
-- Name: enrollments enrollments_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.enrollments
    ADD CONSTRAINT enrollments_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id);


--
-- TOC entry 4918 (class 2606 OID 16625)
-- Name: grades grades_enrollment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.grades
    ADD CONSTRAINT grades_enrollment_id_fkey FOREIGN KEY (enrollment_id) REFERENCES public.enrollments(id) ON DELETE CASCADE;


--
-- TOC entry 4908 (class 2606 OID 16507)
-- Name: lecturers lecturers_faculty_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lecturers
    ADD CONSTRAINT lecturers_faculty_id_fkey FOREIGN KEY (faculty_id) REFERENCES public.faculties(id);


--
-- TOC entry 4909 (class 2606 OID 16502)
-- Name: lecturers lecturers_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lecturers
    ADD CONSTRAINT lecturers_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 4904 (class 2606 OID 16453)
-- Name: majors majors_faculty_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.majors
    ADD CONSTRAINT majors_faculty_id_fkey FOREIGN KEY (faculty_id) REFERENCES public.faculties(id);


--
-- TOC entry 4906 (class 2606 OID 16487)
-- Name: students students_class_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_class_id_fkey FOREIGN KEY (class_id) REFERENCES public.academic_classes(id);


--
-- TOC entry 4907 (class 2606 OID 16482)
-- Name: students students_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 4919 (class 2606 OID 16648)
-- Name: tuition_invoices tuition_invoices_semester_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tuition_invoices
    ADD CONSTRAINT tuition_invoices_semester_id_fkey FOREIGN KEY (semester_id) REFERENCES public.semesters(id);


--
-- TOC entry 4920 (class 2606 OID 16643)
-- Name: tuition_invoices tuition_invoices_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tuition_invoices
    ADD CONSTRAINT tuition_invoices_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id);


--
-- TOC entry 4902 (class 2606 OID 16432)
-- Name: user_roles user_roles_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- TOC entry 4903 (class 2606 OID 16427)
-- Name: user_roles user_roles_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


-- Completed on 2026-12-01 03:15:14

--
-- PostgreSQL database dump complete
--

\unrestrict NtyOK24wdmexJEguoMbpdEyPZeGbSjLP6K4XysB5vLlmrdI0lAb5s7sAMwdrz4F

