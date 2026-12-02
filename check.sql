--
-- PostgreSQL database dump
--

\restrict BNMCZwfd1b78HRjQbEaKbFLDxZb9kHeTfuN6lfv1ERoeUTnTVGvbHZX45WocYhg

-- Dumped from database version 18.6 (Ubuntu 18.6-0ubuntu0.26.04.1)
-- Dumped by pg_dump version 18.6 (Ubuntu 18.6-0ubuntu0.26.04.1)

-- Started on 2026-11-30 23:22:53 -04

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
-- TOC entry 9 (class 2615 OID 33286)
-- Name: compliance; Type: SCHEMA; Schema: -; Owner: ivancho
--

CREATE SCHEMA compliance;


ALTER SCHEMA compliance OWNER TO ivancho;

--
-- TOC entry 6 (class 2615 OID 33283)
-- Name: core; Type: SCHEMA; Schema: -; Owner: ivancho
--

CREATE SCHEMA core;


ALTER SCHEMA core OWNER TO ivancho;

--
-- TOC entry 10 (class 2615 OID 33287)
-- Name: feedback; Type: SCHEMA; Schema: -; Owner: ivancho
--

CREATE SCHEMA feedback;


ALTER SCHEMA feedback OWNER TO ivancho;

--
-- TOC entry 7 (class 2615 OID 33284)
-- Name: offer; Type: SCHEMA; Schema: -; Owner: ivancho
--

CREATE SCHEMA offer;


ALTER SCHEMA offer OWNER TO ivancho;

--
-- TOC entry 8 (class 2615 OID 33285)
-- Name: sales; Type: SCHEMA; Schema: -; Owner: ivancho
--

CREATE SCHEMA sales;


ALTER SCHEMA sales OWNER TO ivancho;

--
-- TOC entry 2281 (class 3456 OID 33288)
-- Name: ci_ai; Type: COLLATION; Schema: core; Owner: ivancho
--

CREATE COLLATION core.ci_ai (provider = icu, deterministic = false, locale = 'und-u-ks-level1');


ALTER COLLATION core.ci_ai OWNER TO ivancho;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 292 (class 1259 OID 34214)
-- Name: identity_readings; Type: TABLE; Schema: compliance; Owner: ivancho
--

CREATE TABLE compliance.identity_readings (
    id uuid DEFAULT uuidv7() NOT NULL,
    person_id uuid,
    contract_id uuid,
    provider text DEFAULT 'LlamitAI'::text NOT NULL COLLATE core.ci_ai,
    front_image_path text NOT NULL,
    back_image_path text NOT NULL,
    status text DEFAULT 'Pendiente'::text NOT NULL COLLATE core.ci_ai,
    extracted_fields bytea,
    failure_reason text COLLATE core.ci_ai,
    client_ip inet,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    provider_document_id text,
    CONSTRAINT identity_readings_failure_ck CHECK (((status <> 'Fallido'::text) OR (failure_reason IS NOT NULL))),
    CONSTRAINT identity_readings_result_ck CHECK (((status <> 'Completado'::text) OR (extracted_fields IS NOT NULL))),
    CONSTRAINT identity_readings_status_check CHECK ((status = ANY (ARRAY['Pendiente'::text, 'Completado'::text, 'Fallido'::text])))
);


ALTER TABLE compliance.identity_readings OWNER TO ivancho;

--
-- TOC entry 268 (class 1259 OID 33756)
-- Name: pep_declarations; Type: TABLE; Schema: compliance; Owner: ivancho
--

CREATE TABLE compliance.pep_declarations (
    id bigint NOT NULL,
    person_id uuid NOT NULL,
    exercise_country_id smallint,
    is_pep boolean NOT NULL,
    has_pep_partners boolean NOT NULL,
    source_funds text COLLATE core.ci_ai,
    "position" text COLLATE core.ci_ai,
    institution text COLLATE core.ci_ai,
    period_start date,
    period_end date,
    superseded_at timestamp with time zone,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT pep_declarations_data_ck CHECK (((NOT is_pep) OR (("position" IS NOT NULL) AND (institution IS NOT NULL) AND (source_funds IS NOT NULL)))),
    CONSTRAINT pep_declarations_period_ck CHECK (((period_end IS NULL) OR (period_end >= period_start)))
);


ALTER TABLE compliance.pep_declarations OWNER TO ivancho;

--
-- TOC entry 267 (class 1259 OID 33755)
-- Name: pep_declarations_id_seq; Type: SEQUENCE; Schema: compliance; Owner: ivancho
--

ALTER TABLE compliance.pep_declarations ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME compliance.pep_declarations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 272 (class 1259 OID 33818)
-- Name: pep_partners; Type: TABLE; Schema: compliance; Owner: ivancho
--

CREATE TABLE compliance.pep_partners (
    id bigint NOT NULL,
    pep_declaration_id bigint NOT NULL,
    relationship_id bigint NOT NULL,
    names bytea NOT NULL,
    paternal_lastname bytea,
    maternal_lastname bytea,
    "position" text NOT NULL COLLATE core.ci_ai,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone
);


ALTER TABLE compliance.pep_partners OWNER TO ivancho;

--
-- TOC entry 271 (class 1259 OID 33817)
-- Name: pep_partners_id_seq; Type: SEQUENCE; Schema: compliance; Owner: ivancho
--

ALTER TABLE compliance.pep_partners ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME compliance.pep_partners_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 270 (class 1259 OID 33784)
-- Name: pep_relatives; Type: TABLE; Schema: compliance; Owner: ivancho
--

CREATE TABLE compliance.pep_relatives (
    id bigint NOT NULL,
    pep_declaration_id bigint NOT NULL,
    relationship_id bigint NOT NULL,
    names bytea NOT NULL,
    paternal_lastname bytea,
    maternal_lastname bytea,
    document_number bytea,
    nationality_id smallint NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone
);


ALTER TABLE compliance.pep_relatives OWNER TO ivancho;

--
-- TOC entry 269 (class 1259 OID 33783)
-- Name: pep_relatives_id_seq; Type: SEQUENCE; Schema: compliance; Owner: ivancho
--

ALTER TABLE compliance.pep_relatives ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME compliance.pep_relatives_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 291 (class 1259 OID 34195)
-- Name: screening_items; Type: TABLE; Schema: compliance; Owner: ivancho
--

CREATE TABLE compliance.screening_items (
    id bigint NOT NULL,
    screening_id bigint NOT NULL,
    found_in text NOT NULL COLLATE core.ci_ai,
    code text COLLATE core.ci_ai,
    "position" text COLLATE core.ci_ai,
    entity text COLLATE core.ci_ai,
    year text COLLATE core.ci_ai,
    observation text COLLATE core.ci_ai,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE compliance.screening_items OWNER TO ivancho;

--
-- TOC entry 290 (class 1259 OID 34194)
-- Name: screening_items_id_seq; Type: SEQUENCE; Schema: compliance; Owner: ivancho
--

ALTER TABLE compliance.screening_items ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME compliance.screening_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 289 (class 1259 OID 34158)
-- Name: screenings; Type: TABLE; Schema: compliance; Owner: ivancho
--

CREATE TABLE compliance.screenings (
    id bigint NOT NULL,
    person_id uuid NOT NULL,
    contract_id uuid NOT NULL,
    provider text NOT NULL COLLATE core.ci_ai,
    status text NOT NULL COLLATE core.ci_ai,
    result bytea,
    exception_id bigint,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT screenings_provider_check CHECK ((provider = ANY (ARRAY['SEGIP'::text, 'AMLC'::text, 'ArchivoNegativo'::text]))),
    CONSTRAINT screenings_result_ck CHECK (((status = 'Error'::text) OR (result IS NOT NULL))),
    CONSTRAINT screenings_status_check CHECK ((status = ANY (ARRAY['Aprobado'::text, 'Observado'::text, 'Error'::text])))
);


ALTER TABLE compliance.screenings OWNER TO ivancho;

--
-- TOC entry 288 (class 1259 OID 34157)
-- Name: screenings_id_seq; Type: SEQUENCE; Schema: compliance; Owner: ivancho
--

ALTER TABLE compliance.screenings ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME compliance.screenings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 245 (class 1259 OID 33442)
-- Name: agencies; Type: TABLE; Schema: core; Owner: ivancho
--

CREATE TABLE core.agencies (
    id uuid DEFAULT uuidv7() NOT NULL,
    code text NOT NULL COLLATE core.ci_ai,
    name text NOT NULL COLLATE core.ci_ai,
    license_number text COLLATE core.ci_ai,
    email text COLLATE core.ci_ai,
    phone text COLLATE core.ci_ai,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone
);


ALTER TABLE core.agencies OWNER TO ivancho;

--
-- TOC entry 246 (class 1259 OID 33460)
-- Name: agents; Type: TABLE; Schema: core; Owner: ivancho
--

CREATE TABLE core.agents (
    id uuid DEFAULT uuidv7() NOT NULL,
    agency_id uuid NOT NULL,
    person_id uuid NOT NULL,
    code text NOT NULL COLLATE core.ci_ai,
    license_number text COLLATE core.ci_ai,
    valid_from date NOT NULL,
    valid_to date,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT agents_period_ck CHECK (((valid_to IS NULL) OR (valid_to >= valid_from)))
);


ALTER TABLE core.agents OWNER TO ivancho;

--
-- TOC entry 241 (class 1259 OID 33362)
-- Name: catalogs; Type: TABLE; Schema: core; Owner: ivancho
--

CREATE TABLE core.catalogs (
    id bigint NOT NULL,
    topic text NOT NULL COLLATE core.ci_ai,
    code text NOT NULL COLLATE core.ci_ai,
    value text NOT NULL COLLATE core.ci_ai,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone
);


ALTER TABLE core.catalogs OWNER TO ivancho;

--
-- TOC entry 240 (class 1259 OID 33361)
-- Name: catalogs_id_seq; Type: SEQUENCE; Schema: core; Owner: ivancho
--

ALTER TABLE core.catalogs ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME core.catalogs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 239 (class 1259 OID 33339)
-- Name: cities; Type: TABLE; Schema: core; Owner: ivancho
--

CREATE TABLE core.cities (
    id smallint NOT NULL,
    name text NOT NULL COLLATE core.ci_ai,
    province text NOT NULL COLLATE core.ci_ai,
    department text NOT NULL COLLATE core.ci_ai,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT cities_department_check CHECK ((department = ANY (ARRAY['Chuquisaca'::text, 'La Paz'::text, 'Cochabamba'::text, 'Oruro'::text, 'Potosí'::text, 'Tarija'::text, 'Santa Cruz'::text, 'Beni'::text, 'Pando'::text])))
);


ALTER TABLE core.cities OWNER TO ivancho;

--
-- TOC entry 238 (class 1259 OID 33338)
-- Name: cities_id_seq; Type: SEQUENCE; Schema: core; Owner: ivancho
--

ALTER TABLE core.cities ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME core.cities_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 235 (class 1259 OID 33290)
-- Name: nationalities; Type: TABLE; Schema: core; Owner: ivancho
--

CREATE TABLE core.nationalities (
    id smallint NOT NULL,
    iso character(2) NOT NULL,
    name text NOT NULL COLLATE core.ci_ai,
    country text NOT NULL COLLATE core.ci_ai,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT nationalities_iso_check CHECK ((iso ~ '^[A-Z]{2}$'::text))
);


ALTER TABLE core.nationalities OWNER TO ivancho;

--
-- TOC entry 234 (class 1259 OID 33289)
-- Name: nationalities_id_seq; Type: SEQUENCE; Schema: core; Owner: ivancho
--

ALTER TABLE core.nationalities ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME core.nationalities_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 237 (class 1259 OID 33316)
-- Name: occupations; Type: TABLE; Schema: core; Owner: ivancho
--

CREATE TABLE core.occupations (
    id smallint NOT NULL,
    code text NOT NULL,
    type text NOT NULL COLLATE core.ci_ai,
    name text NOT NULL COLLATE core.ci_ai,
    profession text COLLATE core.ci_ai,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT occupations_profession_ck CHECK (((type = 'Ocupacion'::text) = (profession IS NOT NULL))),
    CONSTRAINT occupations_type_check CHECK ((type = ANY (ARRAY['Ocupacion'::text, 'Condicion Laboral'::text])))
);


ALTER TABLE core.occupations OWNER TO ivancho;

--
-- TOC entry 236 (class 1259 OID 33315)
-- Name: occupations_id_seq; Type: SEQUENCE; Schema: core; Owner: ivancho
--

ALTER TABLE core.occupations ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME core.occupations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 244 (class 1259 OID 33401)
-- Name: people; Type: TABLE; Schema: core; Owner: ivancho
--

CREATE TABLE core.people (
    id uuid DEFAULT uuidv7() NOT NULL,
    document_type text NOT NULL COLLATE core.ci_ai,
    document_number bytea NOT NULL,
    document_complement bytea,
    document_extension text COLLATE core.ci_ai,
    document_hash bytea NOT NULL,
    names bytea NOT NULL,
    paternal_lastname bytea,
    maternal_lastname bytea,
    birthdate bytea NOT NULL,
    gender text NOT NULL COLLATE core.ci_ai,
    nationality_id smallint NOT NULL,
    address bytea,
    cellphone bytea,
    email bytea,
    city_id smallint,
    marital_status text COLLATE core.ci_ai,
    occupation_id smallint,
    economic_activity text COLLATE core.ci_ai,
    monthly_income_range text COLLATE core.ci_ai,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    birth_place bytea,
    CONSTRAINT people_document_type_check CHECK ((document_type = ANY (ARRAY['CI'::text, 'CE'::text]))),
    CONSTRAINT people_gender_check CHECK ((gender = ANY (ARRAY['Masculino'::text, 'Femenino'::text]))),
    CONSTRAINT people_lastname_required CHECK (((paternal_lastname IS NOT NULL) OR (maternal_lastname IS NOT NULL)))
);


ALTER TABLE core.people OWNER TO ivancho;

--
-- TOC entry 243 (class 1259 OID 33383)
-- Name: relationships; Type: TABLE; Schema: core; Owner: ivancho
--

CREATE TABLE core.relationships (
    id bigint NOT NULL,
    code text NOT NULL COLLATE core.ci_ai,
    name text NOT NULL COLLATE core.ci_ai,
    is_unique boolean NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone
);


ALTER TABLE core.relationships OWNER TO ivancho;

--
-- TOC entry 242 (class 1259 OID 33382)
-- Name: relationships_id_seq; Type: SEQUENCE; Schema: core; Owner: ivancho
--

ALTER TABLE core.relationships ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME core.relationships_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 248 (class 1259 OID 33493)
-- Name: screening_exceptions; Type: TABLE; Schema: core; Owner: ivancho
--

CREATE TABLE core.screening_exceptions (
    id bigint NOT NULL,
    person_id uuid NOT NULL,
    provider text NOT NULL COLLATE core.ci_ai,
    reason text NOT NULL COLLATE core.ci_ai,
    approved_by text NOT NULL COLLATE core.ci_ai,
    valid_from date NOT NULL,
    valid_until date NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT screening_exceptions_period_ck CHECK ((valid_until >= valid_from)),
    CONSTRAINT screening_exceptions_provider_check CHECK ((provider = ANY (ARRAY['AMLC'::text, 'Archivo Negativo'::text])))
);


ALTER TABLE core.screening_exceptions OWNER TO ivancho;

--
-- TOC entry 247 (class 1259 OID 33492)
-- Name: screening_exceptions_id_seq; Type: SEQUENCE; Schema: core; Owner: ivancho
--

ALTER TABLE core.screening_exceptions ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME core.screening_exceptions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 294 (class 1259 OID 34250)
-- Name: survey_responses; Type: TABLE; Schema: feedback; Owner: ivancho
--

CREATE TABLE feedback.survey_responses (
    id bigint NOT NULL,
    contract_id uuid NOT NULL,
    type text NOT NULL COLLATE core.ci_ai,
    score smallint NOT NULL,
    comment text COLLATE core.ci_ai,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT survey_responses_score_ck CHECK ((((type = 'ComprensionCondiciones'::text) AND ((score >= 1) AND (score <= 5))) OR ((type = 'FacilidadCompra'::text) AND ((score >= 1) AND (score <= 10)))))
);


ALTER TABLE feedback.survey_responses OWNER TO ivancho;

--
-- TOC entry 293 (class 1259 OID 34249)
-- Name: survey_responses_id_seq; Type: SEQUENCE; Schema: feedback; Owner: ivancho
--

ALTER TABLE feedback.survey_responses ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME feedback.survey_responses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 262 (class 1259 OID 33679)
-- Name: assistances; Type: TABLE; Schema: offer; Owner: ivancho
--

CREATE TABLE offer.assistances (
    id bigint NOT NULL,
    plan_id bigint NOT NULL,
    name text NOT NULL COLLATE core.ci_ai,
    service text NOT NULL COLLATE core.ci_ai,
    description text NOT NULL COLLATE core.ci_ai,
    waiting_period integer DEFAULT 0 NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone
);


ALTER TABLE offer.assistances OWNER TO ivancho;

--
-- TOC entry 261 (class 1259 OID 33678)
-- Name: assistances_id_seq; Type: SEQUENCE; Schema: offer; Owner: ivancho
--

ALTER TABLE offer.assistances ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME offer.assistances_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 258 (class 1259 OID 33619)
-- Name: contract_field_definitions; Type: TABLE; Schema: offer; Owner: ivancho
--

CREATE TABLE offer.contract_field_definitions (
    id bigint NOT NULL,
    product_id bigint NOT NULL,
    code text NOT NULL COLLATE core.ci_ai,
    data_type text NOT NULL COLLATE core.ci_ai,
    is_required boolean DEFAULT true NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT contract_field_definitions_data_type_check CHECK ((data_type = ANY (ARRAY['Text'::text, 'Integer'::text, 'Decimal'::text, 'Boolean'::text, 'Date'::text])))
);


ALTER TABLE offer.contract_field_definitions OWNER TO ivancho;

--
-- TOC entry 257 (class 1259 OID 33618)
-- Name: contract_field_definitions_id_seq; Type: SEQUENCE; Schema: offer; Owner: ivancho
--

ALTER TABLE offer.contract_field_definitions ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME offer.contract_field_definitions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 260 (class 1259 OID 33648)
-- Name: coverages; Type: TABLE; Schema: offer; Owner: ivancho
--

CREATE TABLE offer.coverages (
    id bigint NOT NULL,
    plan_id bigint NOT NULL,
    name text NOT NULL COLLATE core.ci_ai,
    type text NOT NULL COLLATE core.ci_ai,
    insured_amount numeric(12,2),
    currency text COLLATE core.ci_ai,
    description text NOT NULL COLLATE core.ci_ai,
    waiting_period integer DEFAULT 0 NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT coverages_amount_currency_ck CHECK (((insured_amount IS NULL) = (currency IS NULL))),
    CONSTRAINT coverages_currency_check CHECK ((currency = ANY (ARRAY['BOB'::text, 'USD'::text]))),
    CONSTRAINT coverages_type_check CHECK ((type = ANY (ARRAY['Principal'::text, 'Adicional'::text])))
);


ALTER TABLE offer.coverages OWNER TO ivancho;

--
-- TOC entry 259 (class 1259 OID 33647)
-- Name: coverages_id_seq; Type: SEQUENCE; Schema: offer; Owner: ivancho
--

ALTER TABLE offer.coverages ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME offer.coverages_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 264 (class 1259 OID 33707)
-- Name: exclusions; Type: TABLE; Schema: offer; Owner: ivancho
--

CREATE TABLE offer.exclusions (
    id bigint NOT NULL,
    plan_id bigint NOT NULL,
    description text NOT NULL COLLATE core.ci_ai,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone
);


ALTER TABLE offer.exclusions OWNER TO ivancho;

--
-- TOC entry 263 (class 1259 OID 33706)
-- Name: exclusions_id_seq; Type: SEQUENCE; Schema: offer; Owner: ivancho
--

ALTER TABLE offer.exclusions ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME offer.exclusions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 266 (class 1259 OID 33731)
-- Name: faqs; Type: TABLE; Schema: offer; Owner: ivancho
--

CREATE TABLE offer.faqs (
    id bigint NOT NULL,
    product_id bigint,
    question text NOT NULL COLLATE core.ci_ai,
    answer text NOT NULL COLLATE core.ci_ai,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone
);


ALTER TABLE offer.faqs OWNER TO ivancho;

--
-- TOC entry 265 (class 1259 OID 33730)
-- Name: faqs_id_seq; Type: SEQUENCE; Schema: offer; Owner: ivancho
--

ALTER TABLE offer.faqs ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME offer.faqs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 252 (class 1259 OID 33540)
-- Name: plans; Type: TABLE; Schema: offer; Owner: ivancho
--

CREATE TABLE offer.plans (
    id bigint NOT NULL,
    product_id bigint NOT NULL,
    code text NOT NULL COLLATE core.ci_ai,
    name text NOT NULL COLLATE core.ci_ai,
    description text COLLATE core.ci_ai,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT plans_code_check CHECK ((length(code) <= 20))
);


ALTER TABLE offer.plans OWNER TO ivancho;

--
-- TOC entry 251 (class 1259 OID 33539)
-- Name: plans_id_seq; Type: SEQUENCE; Schema: offer; Owner: ivancho
--

ALTER TABLE offer.plans ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME offer.plans_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 250 (class 1259 OID 33521)
-- Name: products; Type: TABLE; Schema: offer; Owner: ivancho
--

CREATE TABLE offer.products (
    id bigint NOT NULL,
    code text NOT NULL COLLATE core.ci_ai,
    name text NOT NULL COLLATE core.ci_ai,
    description text COLLATE core.ci_ai,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT products_code_check CHECK ((length(code) <= 10))
);


ALTER TABLE offer.products OWNER TO ivancho;

--
-- TOC entry 249 (class 1259 OID 33520)
-- Name: products_id_seq; Type: SEQUENCE; Schema: offer; Owner: ivancho
--

ALTER TABLE offer.products ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME offer.products_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 254 (class 1259 OID 33566)
-- Name: rule_definitions; Type: TABLE; Schema: offer; Owner: ivancho
--

CREATE TABLE offer.rule_definitions (
    id bigint NOT NULL,
    code text NOT NULL COLLATE core.ci_ai,
    name text NOT NULL COLLATE core.ci_ai,
    description text COLLATE core.ci_ai,
    data_type text NOT NULL COLLATE core.ci_ai,
    is_required boolean DEFAULT false NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT rule_definitions_data_type_check CHECK ((data_type = ANY (ARRAY['Text'::text, 'Integer'::text, 'Decimal'::text, 'Boolean'::text, 'Date'::text])))
);


ALTER TABLE offer.rule_definitions OWNER TO ivancho;

--
-- TOC entry 253 (class 1259 OID 33565)
-- Name: rule_definitions_id_seq; Type: SEQUENCE; Schema: offer; Owner: ivancho
--

ALTER TABLE offer.rule_definitions ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME offer.rule_definitions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 256 (class 1259 OID 33588)
-- Name: subscription_rules; Type: TABLE; Schema: offer; Owner: ivancho
--

CREATE TABLE offer.subscription_rules (
    id bigint NOT NULL,
    plan_id bigint NOT NULL,
    definition_id bigint NOT NULL,
    value text NOT NULL COLLATE core.ci_ai,
    valid_from date NOT NULL,
    valid_to date,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT subscription_rules_period_ck CHECK (((valid_to IS NULL) OR (valid_to >= valid_from)))
);


ALTER TABLE offer.subscription_rules OWNER TO ivancho;

--
-- TOC entry 255 (class 1259 OID 33587)
-- Name: subscription_rules_id_seq; Type: SEQUENCE; Schema: offer; Owner: ivancho
--

ALTER TABLE offer.subscription_rules ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME offer.subscription_rules_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 279 (class 1259 OID 33970)
-- Name: beneficiaries; Type: TABLE; Schema: sales; Owner: ivancho
--

CREATE TABLE sales.beneficiaries (
    id bigint NOT NULL,
    contract_id uuid NOT NULL,
    relationship_id bigint NOT NULL,
    document_number bytea,
    names bytea NOT NULL,
    paternal_lastname bytea,
    maternal_lastname bytea,
    percentage numeric(5,2) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT beneficiaries_percentage_check CHECK (((percentage > (0)::numeric) AND (percentage <= (100)::numeric)))
);


ALTER TABLE sales.beneficiaries OWNER TO ivancho;

--
-- TOC entry 278 (class 1259 OID 33969)
-- Name: beneficiaries_id_seq; Type: SEQUENCE; Schema: sales; Owner: ivancho
--

ALTER TABLE sales.beneficiaries ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME sales.beneficiaries_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 283 (class 1259 OID 34032)
-- Name: consents; Type: TABLE; Schema: sales; Owner: ivancho
--

CREATE TABLE sales.consents (
    id bigint NOT NULL,
    contract_id uuid NOT NULL,
    contract_party_id bigint NOT NULL,
    otp_challenge_id bigint,
    document_type text NOT NULL COLLATE core.ci_ai,
    document_code text NOT NULL COLLATE core.ci_ai,
    document_version text NOT NULL COLLATE core.ci_ai,
    ip_address inet NOT NULL,
    user_agent text,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT consents_document_type_check CHECK ((document_type = ANY (ARRAY['CondicionesGenerales'::text, 'CondicionesParticulares'::text, 'PrivacidadDatos'::text, 'DeclaracionPep'::text, 'DeclaracionBeneficiarios'::text])))
);


ALTER TABLE sales.consents OWNER TO ivancho;

--
-- TOC entry 282 (class 1259 OID 34031)
-- Name: consents_id_seq; Type: SEQUENCE; Schema: sales; Owner: ivancho
--

ALTER TABLE sales.consents ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME sales.consents_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 277 (class 1259 OID 33940)
-- Name: contract_details; Type: TABLE; Schema: sales; Owner: ivancho
--

CREATE TABLE sales.contract_details (
    id bigint NOT NULL,
    contract_id uuid NOT NULL,
    field_definition_id bigint NOT NULL,
    value text NOT NULL COLLATE core.ci_ai,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone
);


ALTER TABLE sales.contract_details OWNER TO ivancho;

--
-- TOC entry 276 (class 1259 OID 33939)
-- Name: contract_details_id_seq; Type: SEQUENCE; Schema: sales; Owner: ivancho
--

ALTER TABLE sales.contract_details ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME sales.contract_details_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 287 (class 1259 OID 34125)
-- Name: contract_events; Type: TABLE; Schema: sales; Owner: ivancho
--

CREATE TABLE sales.contract_events (
    id uuid DEFAULT uuidv7() NOT NULL,
    contract_id uuid NOT NULL,
    type text NOT NULL COLLATE core.ci_ai,
    queue text,
    payload jsonb DEFAULT '{}'::jsonb NOT NULL,
    status text NOT NULL COLLATE core.ci_ai,
    attempts smallint DEFAULT 0 NOT NULL,
    next_attempt_at timestamp with time zone,
    published_at timestamp with time zone,
    completed_at timestamp with time zone,
    last_error text,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT contract_events_queue_check CHECK ((queue = ANY (ARRAY['policy-welcome-email'::text, 'client-folder'::text]))),
    CONSTRAINT contract_events_queue_ck CHECK (((queue IS NULL) = (status = 'Registrado'::text))),
    CONSTRAINT contract_events_status_check CHECK ((status = ANY (ARRAY['Registrado'::text, 'Pendiente'::text, 'Publicado'::text, 'Completado'::text, 'Fallido'::text]))),
    CONSTRAINT contract_events_type_check CHECK ((type = ANY (ARRAY['ContratoIniciado'::text, 'ValidacionCompletada'::text, 'ContratoRechazado'::text, 'OtpVerificado'::text, 'QrGenerado'::text, 'PagoConfirmado'::text, 'CorreoBienvenida'::text, 'CarpetaCliente'::text, 'ContratoVencido'::text])))
);


ALTER TABLE sales.contract_events OWNER TO ivancho;

--
-- TOC entry 275 (class 1259 OID 33883)
-- Name: contract_parties; Type: TABLE; Schema: sales; Owner: ivancho
--

CREATE TABLE sales.contract_parties (
    id bigint NOT NULL,
    contract_id uuid NOT NULL,
    person_id uuid NOT NULL,
    role text NOT NULL COLLATE core.ci_ai,
    agent_id uuid,
    pep_declaration_id bigint,
    document_number bytea NOT NULL,
    document_complement bytea,
    document_extension text COLLATE core.ci_ai,
    names bytea NOT NULL,
    paternal_lastname bytea,
    maternal_lastname bytea,
    birthdate bytea,
    address bytea,
    cellphone bytea,
    email bytea,
    gender text COLLATE core.ci_ai,
    nationality_id smallint,
    city text COLLATE core.ci_ai,
    marital_status text COLLATE core.ci_ai,
    occupation text COLLATE core.ci_ai,
    economic_activity text COLLATE core.ci_ai,
    monthly_income_range text COLLATE core.ci_ai,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    birth_place bytea,
    relationship_id bigint,
    CONSTRAINT contract_parties_agent_ck CHECK (((role = 'Agente'::text) = (agent_id IS NOT NULL))),
    CONSTRAINT contract_parties_customer_ck CHECK (((role = 'Agente'::text) OR ((birthdate IS NOT NULL) AND (gender IS NOT NULL) AND (nationality_id IS NOT NULL)))),
    CONSTRAINT contract_parties_gender_check CHECK ((gender = ANY (ARRAY['Masculino'::text, 'Femenino'::text]))),
    CONSTRAINT contract_parties_pep_ck CHECK (((role <> 'Agente'::text) OR (pep_declaration_id IS NULL))),
    CONSTRAINT contract_parties_relationship_ck CHECK (((role = 'Contratante'::text) OR (relationship_id IS NULL))),
    CONSTRAINT contract_parties_role_check CHECK ((role = ANY (ARRAY['Contratante'::text, 'Asegurado'::text, 'Agente'::text])))
);


ALTER TABLE sales.contract_parties OWNER TO ivancho;

--
-- TOC entry 274 (class 1259 OID 33882)
-- Name: contract_parties_id_seq; Type: SEQUENCE; Schema: sales; Owner: ivancho
--

ALTER TABLE sales.contract_parties ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME sales.contract_parties_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 273 (class 1259 OID 33846)
-- Name: contracts; Type: TABLE; Schema: sales; Owner: ivancho
--

CREATE TABLE sales.contracts (
    id uuid DEFAULT uuidv7() NOT NULL,
    number text COLLATE core.ci_ai,
    plan_id bigint NOT NULL,
    status text DEFAULT 'Iniciado'::text NOT NULL COLLATE core.ci_ai,
    rejection_reason text COLLATE core.ci_ai,
    premium_amount numeric(12,2) NOT NULL,
    currency text NOT NULL COLLATE core.ci_ai,
    coverage_from timestamp with time zone,
    coverage_to timestamp with time zone,
    channel text DEFAULT 'Web'::text NOT NULL COLLATE core.ci_ai,
    client_ip inet,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT contracts_channel_check CHECK ((channel = ANY (ARRAY['Web'::text, 'Corredor'::text]))),
    CONSTRAINT contracts_currency_check CHECK ((currency = ANY (ARRAY['BOB'::text, 'USD'::text]))),
    CONSTRAINT contracts_issued_ck CHECK (((status <> ALL (ARRAY['Activo'::text, 'Vencido'::text, 'Cancelado'::text])) OR ((number IS NOT NULL) AND (coverage_from IS NOT NULL) AND (coverage_to IS NOT NULL)))),
    CONSTRAINT contracts_period_ck CHECK (((coverage_to IS NULL) OR (coverage_to > coverage_from))),
    CONSTRAINT contracts_rejection_ck CHECK (((status <> 'Rechazado'::text) OR (rejection_reason IS NOT NULL))),
    CONSTRAINT contracts_status_check CHECK ((status = ANY (ARRAY['Iniciado'::text, 'Validado'::text, 'Rechazado'::text, 'Declarado'::text, 'Verificado'::text, 'PendientePago'::text, 'Activo'::text, 'Vencido'::text, 'Cancelado'::text, 'Abandonado'::text])))
);


ALTER TABLE sales.contracts OWNER TO ivancho;

--
-- TOC entry 281 (class 1259 OID 34000)
-- Name: otp_challenges; Type: TABLE; Schema: sales; Owner: ivancho
--

CREATE TABLE sales.otp_challenges (
    id bigint NOT NULL,
    contract_id uuid NOT NULL,
    channel text NOT NULL COLLATE core.ci_ai,
    destination bytea NOT NULL,
    code_hash bytea,
    expires_at timestamp with time zone NOT NULL,
    attempts smallint DEFAULT 0 NOT NULL,
    max_attempts smallint DEFAULT 3 NOT NULL,
    verified_at timestamp with time zone,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    provider_hash text,
    CONSTRAINT otp_challenges_channel_check CHECK ((channel = ANY (ARRAY['Sms'::text, 'WhatsApp'::text, 'Correo'::text, 'Multicanal'::text]))),
    CONSTRAINT otp_challenges_verified_ck CHECK (((verified_at IS NULL) OR (code_hash IS NOT NULL)))
);


ALTER TABLE sales.otp_challenges OWNER TO ivancho;

--
-- TOC entry 280 (class 1259 OID 33999)
-- Name: otp_challenges_id_seq; Type: SEQUENCE; Schema: sales; Owner: ivancho
--

ALTER TABLE sales.otp_challenges ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME sales.otp_challenges_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 286 (class 1259 OID 34101)
-- Name: payment_notifications; Type: TABLE; Schema: sales; Owner: ivancho
--

CREATE TABLE sales.payment_notifications (
    id bigint NOT NULL,
    qr_payment_id uuid,
    bank_transaction_id text NOT NULL,
    raw_payload jsonb NOT NULL,
    received_at timestamp with time zone DEFAULT now() NOT NULL,
    result text NOT NULL COLLATE core.ci_ai,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT payment_notifications_result_check CHECK ((result = ANY (ARRAY['Aplicado'::text, 'Duplicado'::text, 'Vencido'::text, 'Monto Diferente'::text, 'Desconocido'::text])))
);


ALTER TABLE sales.payment_notifications OWNER TO ivancho;

--
-- TOC entry 285 (class 1259 OID 34100)
-- Name: payment_notifications_id_seq; Type: SEQUENCE; Schema: sales; Owner: ivancho
--

ALTER TABLE sales.payment_notifications ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME sales.payment_notifications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 284 (class 1259 OID 34069)
-- Name: qr_payments; Type: TABLE; Schema: sales; Owner: ivancho
--

CREATE TABLE sales.qr_payments (
    id uuid DEFAULT uuidv7() NOT NULL,
    contract_id uuid NOT NULL,
    amount numeric(12,2) NOT NULL,
    currency text NOT NULL COLLATE core.ci_ai,
    bank_transaction_id text,
    expires_at timestamp with time zone NOT NULL,
    status text DEFAULT 'Pendiente'::text NOT NULL COLLATE core.ci_ai,
    paid_at timestamp with time zone,
    is_active boolean DEFAULT true NOT NULL,
    created_by text NOT NULL COLLATE core.ci_ai,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by text COLLATE core.ci_ai,
    updated_at timestamp with time zone,
    CONSTRAINT qr_payments_currency_check CHECK ((currency = ANY (ARRAY['BOB'::text, 'USD'::text]))),
    CONSTRAINT qr_payments_status_check CHECK ((status = ANY (ARRAY['Pendiente'::text, 'Pagado'::text, 'Vencido'::text, 'Reemplazado'::text])))
);


ALTER TABLE sales.qr_payments OWNER TO ivancho;

--
-- TOC entry 4077 (class 0 OID 34214)
-- Dependencies: 292
-- Data for Name: identity_readings; Type: TABLE DATA; Schema: compliance; Owner: ivancho
--

COPY compliance.identity_readings (id, person_id, contract_id, provider, front_image_path, back_image_path, status, extracted_fields, failure_reason, client_ip, is_active, created_by, created_at, updated_by, updated_at, provider_document_id) FROM stdin;
01a2106e-19db-78f3-982f-e1e61d50aa83	01a2106f-0c25-7651-b181-3723b1057552	01a2106f-0c1f-7416-b234-a46063d2d6dd	LlamitAI	2026/11/01a2106e19db78f3982fe1e61d50aa83_front.jpg	2026/11/01a2106e19db78f3982fe1e61d50aa83_back.jpg	Completado	\\x5576a33acf3de61ba566f0f998ade45456365e9c6a8d9ad622560c16013a0c6289ebf2d9ee5a194fbaafeca8d4ef2e900a62c241b8319c176cb76eac954ead63bd0ebd33ef136b425c5bfb40e5becc78469b5425eaeac9850fc33fc9a259d926f50dcde1e3a8bbf587d34b7d2673bd3477f914bafc1773eb45a461aee7ca4704ce809a6a5479977ba2d84ef4de18112dee17f61eb08afbc5f1d2d2e9d4e9f80f9782f1b48412aa0d9db792400e69120b0ea8f4163d75f7ce156d3b612aad9447613530d0d8e42585b090dee726d8f9c40e3a053953eb2499d71008983e02e0045f071a123c1855d7cbb05524606bd3fcc2a946d01ea05354fba2531604329eec6a0a89ed76f85223356ee6f4915866abf2f4c5ce95d9a4e5b111e24bf5a6ed4283c4c09e7f43eea2f76dcda4a43d45c87ff33513b70e27b2b8b3667688ac82e97727b610e156a4f17196e8f39b1f9795d89d0da0163f78c35f3fbdff5b6d6b9b67960592fca2433b76751dd8136169a0fccb0e84aa8ab16458914c32c6ff49867ad5792ecae3934ed7e29d683ea23b9643cf1e09a480bd24a3a0a4f96eb8fc3fef0d3531aede9dc00ec5a2a669bdf5e08a869867f1079277	\N	127.0.0.1	t	check-web	2026-11-24 21:59:42.869913-04	check-web	2026-11-24 22:00:42.820221-04	5f1e397d-d71f-41a5-a3e9-263ab38c5953
01a20d16-1f8c-7f58-a5ac-03fb9c2cda81	\N	\N	LlamitAI	2026/11/01a20d161f8c7f58a5ac03fb9c2cda81_front.png	2026/11/01a20d161f8c7f58a5ac03fb9c2cda81_back.png	Fallido	\N	No se pudo enviar a Llamita.	::1	t	check-web	2026-11-24 06:24:45.83564-04	\N	\N	\N
01a20d16-81d3-7dbc-b136-8d80a1ff2401	\N	\N	LlamitAI	2026/11/01a20d1681d37dbcb1368d80a1ff2401_front.png	2026/11/01a20d1681d37dbcb1368d80a1ff2401_back.png	Fallido	\N	No se pudo enviar a Llamita.	::1	t	check-web	2026-11-24 06:25:09.361649-04	\N	\N	\N
01a20d25-1447-7e73-96e7-94e51be24bfe	\N	\N	LlamitAI	2026/11/01a20d2514477e7396e794e51be24bfe_front.png	2026/11/01a20d2514477e7396e794e51be24bfe_back.png	Fallido	\N	No se pudo enviar a Llamita.	::1	t	check-web	2026-11-24 06:41:05.633772-04	\N	\N	\N
01a20d25-e002-74a8-a18b-4eed1555dc62	\N	\N	LlamitAI	2026/11/01a20d25e00274a8a18b4eed1555dc62_front.png	2026/11/01a20d25e00274a8a18b4eed1555dc62_back.png	Completado	\\xd8b64f78a16de7bf7ae0c03843601223679706fa146921b7fe02ced97e651e0ef4a2a666aff47032b8247ba9bb272bbd503453852c5c64426c294a1efec9b473f49ac7f5dd0238d501c6e9fb17deee54833967807a43d9c8dcca57f9139adb9b621c48a4eab4b587d21cc148a1a6e25235f911dc00ae8b524fc45a4eb0d1e53cd568a62a1039d71d65b5f5539addeb464b6913b8cf4968a9dc08b2a82e81c2721285a7ced72ec70eefd520e54a46bbe42b7f118589df071c2e4299fe0294dbb4358e4dcfe92bd9820b17d059f85dd962d4ed91388e36b9793b19477f771939a62fdd3243fa3816a7f8b135348c06017d630a56d4f5e0a40c5ca3eacbe1b3d4fa117ad41bb4dcfacb8a72eb47b834162727deba3382b708c471e81bede50a22f2c58b91b82e200ad9a3a828bea145c36932b76695b2ad16bcdde9131dba2faf1dcf1d0ca38fd7a12cf3910e42235522e94c47f086be9d7389a8431afe387048d853a8364536d6a1bb21bf63dfd37b2d56cf3a39397636a511e3f5ba06a79733d78f5ce0b469a0dd3694a362f7686e2b908524f8fd6aa86f	\N	::1	t	check-web	2026-11-24 06:42:00.050908-04	check-web	2026-11-24 06:42:19.25185-04	579df4ab-3717-47c0-a7e2-9b9993c011a2
01a20d37-414f-7371-9a54-4c735cb84c73	\N	\N	LlamitAI	2026/11/01a20d37414f73719a544c735cb84c73_front.png	2026/11/01a20d37414f73719a544c735cb84c73_back.png	Fallido	\N	No se pudo enviar a Llamita.	::1	t	check-web	2026-11-24 07:00:56.695833-04	\N	\N	\N
01a20d46-73ff-7889-a387-dbab16ec147a	\N	\N	LlamitAI	2026/11/01a20d4673ff7889a387dbab16ec147a_front.png	2026/11/01a20d4673ff7889a387dbab16ec147a_back.png	Completado	\\xf0141e9032b917abe495bc81174e873d98f40f344aae7af52bb6a4bc54ac831a90922936df8b403b60948d655536dffec5e2743023d5b84e1b5d8b402c0f4c75a5badc242ecad51d530cbbb73d25c7e35a1ec3838d984d1164255c6db41c3e7f1fb5469d32b60e846bbeee8e5b49077987f3c9368c903ac8d9988bd833a58331c2bb282a6bb861120fd4da5894f9d14336a92d8468f14360ac9caa0d7c7308220c42d48af60684d16728331a5ede70dcb30bf8b6c76aec8d027c7dcc6a4dabfb79242da5d9751c561e70de35458a9ee272e6aee466f9222f1712e7ab4f4c9afacb9ee279512bb6a85e276bbb5528656cca520392a94dc8a6981582a84d9090865b55253c0095ed7b27109a0a900edb049b0fb11c64684dd0d4d112e333d3a6a6581be8b8dc7b92ced9888a45badcb42fa514557b54e62004b86b12efe16e87b92244061465bbe70b944a65f32c4343d7ef3dc0ce138efc41172cb5b9a180ceed3db4cfc14618ad25f67432e2472c6176c1371b311477315cf2655a13	\N	::1	t	check-web	2026-11-24 07:17:34.155366-04	check-web	2026-11-24 07:17:53.996136-04	898ba06a-52f9-41e6-8a0c-b0d85889a032
01a20e21-0d1d-717e-bf8e-4d580a374996	\N	\N	LlamitAI	2026/11/01a20e210d1d717ebf8e4d580a374996_front.png	2026/11/01a20e210d1d717ebf8e4d580a374996_back.png	Fallido	\N	El archivo no es una cédula de identidad boliviana. No se ejecutó la extracción de datos.	::1	t	check-web	2026-11-24 11:16:18.701859-04	check-web	2026-11-24 11:16:38.952982-04	bb0de323-439d-43f5-94d4-f85012657a35
01a21af3-58dd-7469-8e09-43d5c82209bb	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21af5-5326-7569-a910-44dcf06043dd	LlamitAI	2026/11/01a21af358dd74698e0943d5c82209bb_front.jpg	2026/11/01a21af358dd74698e0943d5c82209bb_back.jpg	Completado	\\x87285241af52e2adbbd3d20084fd5fa9da60ce0e1c403b914b346e8bd979e87e03c12f074d4d496890c753de5e57269b6979db1025617da2dab3c4e3d7844539e5371ec5dd05cdfa9ca2d209230b0c8073d1851ea79199709931e194fb0a5e61044c38b51529f94d06ccde34208f0a990ea6f021304a937356e8478cc2e28721729b8785b0cc12c81b609d9e802c5b6a5e18d40199480203e39a48c0814a71724b6bd5e897bd5b0425400377ee8ce984b58b494d7739d5a84b144ff8d9f4f1649c2d50aef97eebd7de95f4cbf3dfa13db2d6a5d55082c2ce1dbd1977c2793ae88ca8c838b33f9f1cf0d66640c8da6e48ae8c0189360e3e995b648bed07a778af2628aa89dffd6036eaf77665fe79202e2c6d3cf0e3059c38340ae59dd184d72261eb7868f67efcd57844da0333ed319f2fbf6c05ae7dd63c5b78c16f49da078f156a8e06ddcad30e76412cdc68ee747bdec486e77bb1e0b7d881fe9e40e1ef4072c5d80c9c875d0b560a6385ab5b32c18dc6269668010e0cb297621f90b9e077197f59677ff4699899225cd2fb810d95ac696b0f34bc6608a324fa05d372bb7df18615c9e57624c7b4170272f0d4a30d160fd219d23f707828e7d56153d7a7311ffd1874473a	\N	127.0.0.1	t	check-web	2026-11-26 23:01:28.06093-04	check-web	2026-11-26 23:03:34.985657-04	ede5d710-f19c-4a5f-96b2-854734aa3154
01a2221b-8c58-7c43-92cb-549c797a3e0f	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a2221c-48f8-7ad4-b3b9-447d147b0bc9	LlamitAI	2026/11/01a2221b8c587c4392cb549c797a3e0f_front.jpg	2026/11/01a2221b8c587c4392cb549c797a3e0f_back.jpg	Completado	\\x5b79f8e6809c1af46a903c6dac8c545d19177714f04e7c56462a42a04dccebf2b8080e03fff9d2ad2be68669ecf6bf3dd960a6bb8ff9de6f50d06df2059e6d98c1e7992cdcd66e1008c38b987c10d328abd3c04fb47b5022cc063ad3d3791428ddac4fd259a24660e6304fcee9045bc69f7d21f9b26f89aa8fcb16e652c33bbea8006c5b0215c12f33cfa7a29c18b0a71a3a50e0570c7331d395036dcb9db1befd36ffd0d9dacc51d1dd1a1440a64ecda8dacf550aae8025440ab4829c2f811aba3d5720598412d380a31df74272f29ab20b0c4c8cf85686db72f5b6edbea1bafa512723fb27d2c287abc55382ad9e2717f0a104d06cd696afb7e76baa1609d7fecfd2bd7c6373f37d412b3d709fe6224658009a6367e6be44d1cfd38efec2ef0bf9647a1054f11f3704927135d70eeb3ebcaebae776433287d9c5ad4d640d6b6e8a28c349774fca4ec91d9e7db23310d92ec7060d3e54fbaacd555af0cca57f86d90ae112f61d2d9158788c3c8ff0dbb05a0d310c1291c46188dc05e06efe1d83f3e5b98e90765ca31172875f6a167ae7a3bf53867a9ae23717b7768cd93c403738cbee27c186e8c48f053c406583ce16803e087f85e99ec8b2a295ccd0a19700c63c42cd4b	\N	127.0.0.1	t	check-web	2026-11-28 08:22:43.339065-04	check-web	2026-11-28 08:23:29.028054-04	c1bbccd9-6dcd-40c8-be6a-e8811731d6a7
\.


--
-- TOC entry 4053 (class 0 OID 33756)
-- Dependencies: 268
-- Data for Name: pep_declarations; Type: TABLE DATA; Schema: compliance; Owner: ivancho
--

COPY compliance.pep_declarations (id, person_id, exercise_country_id, is_pep, has_pep_partners, source_funds, "position", institution, period_start, period_end, superseded_at, created_by, created_at, updated_by, updated_at) FROM stdin;
9	01a20e20-3e01-71d6-a8dd-301bb81d639b	\N	f	f	\N	\N	\N	\N	\N	2026-11-24 21:47:23.660766-04	check-web	2026-11-24 11:15:41.861995-04	check-web	2026-11-24 21:47:23.660766-04
10	01a20e20-3e01-71d6-a8dd-301bb81d639b	3	t	t	Salario	Concejal	GAMLP	2020-01-01	2022-01-01	2026-11-24 21:47:41.269108-04	check-web	2026-11-24 21:47:23.667311-04	check-web	2026-11-24 21:47:41.269108-04
11	01a20e20-3e01-71d6-a8dd-301bb81d639b	3	t	t	Salario	Concejal	GAMLP	2020-01-01	2022-01-01	2026-11-24 21:54:50.312151-04	check-web	2026-11-24 21:47:41.2727-04	check-web	2026-11-24 21:54:50.312151-04
12	01a20e20-3e01-71d6-a8dd-301bb81d639b	\N	f	f	\N	\N	\N	\N	\N	2026-11-24 21:55:52.450759-04	check-web	2026-11-24 21:54:50.314888-04	check-web	2026-11-24 21:55:52.450759-04
13	01a20e20-3e01-71d6-a8dd-301bb81d639b	3	t	t	Salario	Concejal	GAMLP	2020-01-01	2022-01-01	2026-11-24 21:55:53.04281-04	check-web	2026-11-24 21:55:52.453424-04	check-web	2026-11-24 21:55:53.04281-04
15	01a2106f-0c25-7651-b181-3723b1057552	\N	f	f	\N	\N	\N	\N	\N	\N	check-web	2026-11-24 22:01:24.762129-04	\N	\N
14	01a20e20-3e01-71d6-a8dd-301bb81d639b	3	t	t	Salario	Concejal	GAMLP	2020-01-01	2022-01-01	2026-11-26 22:38:52.039787-04	check-web	2026-11-24 21:55:53.045767-04	check-web	2026-11-26 22:38:52.039787-04
16	01a20e20-3e01-71d6-a8dd-301bb81d639b	\N	f	f	\N	\N	\N	\N	\N	2026-11-26 22:38:52.817107-04	check-web	2026-11-26 22:38:52.134876-04	check-web	2026-11-26 22:38:52.817107-04
17	01a20e20-3e01-71d6-a8dd-301bb81d639b	\N	f	f	\N	\N	\N	\N	\N	2026-11-26 22:38:53.383208-04	check-web	2026-11-26 22:38:52.825358-04	check-web	2026-11-26 22:38:53.383208-04
18	01a20e20-3e01-71d6-a8dd-301bb81d639b	\N	f	f	\N	\N	\N	\N	\N	2026-11-26 22:38:53.555046-04	check-web	2026-11-26 22:38:53.387012-04	check-web	2026-11-26 22:38:53.555046-04
19	01a20e20-3e01-71d6-a8dd-301bb81d639b	\N	f	f	\N	\N	\N	\N	\N	2026-11-26 22:39:41.328124-04	check-web	2026-11-26 22:38:53.558009-04	check-web	2026-11-26 22:39:41.328124-04
20	01a20e20-3e01-71d6-a8dd-301bb81d639b	\N	f	f	\N	\N	\N	\N	\N	2026-11-26 22:39:41.71617-04	check-web	2026-11-26 22:39:41.331456-04	check-web	2026-11-26 22:39:41.71617-04
21	01a20e20-3e01-71d6-a8dd-301bb81d639b	\N	f	f	\N	\N	\N	\N	\N	2026-11-26 22:39:42.258373-04	check-web	2026-11-26 22:39:41.7189-04	check-web	2026-11-26 22:39:42.258373-04
22	01a20e20-3e01-71d6-a8dd-301bb81d639b	\N	f	f	\N	\N	\N	\N	\N	2026-11-26 22:39:42.44245-04	check-web	2026-11-26 22:39:42.261083-04	check-web	2026-11-26 22:39:42.44245-04
23	01a20e20-3e01-71d6-a8dd-301bb81d639b	\N	f	f	\N	\N	\N	\N	\N	2026-11-26 22:40:00.785627-04	check-web	2026-11-26 22:39:42.445288-04	check-web	2026-11-26 22:40:00.785627-04
24	01a20e20-3e01-71d6-a8dd-301bb81d639b	\N	f	f	\N	\N	\N	\N	\N	2026-11-26 22:40:01.232053-04	check-web	2026-11-26 22:40:00.788687-04	check-web	2026-11-26 22:40:01.232053-04
25	01a20e20-3e01-71d6-a8dd-301bb81d639b	\N	f	f	\N	\N	\N	\N	\N	2026-11-28 08:23:45.050717-04	check-web	2026-11-26 22:40:01.234778-04	check-web	2026-11-28 08:23:45.050717-04
26	01a20e20-3e01-71d6-a8dd-301bb81d639b	\N	f	f	\N	\N	\N	\N	\N	2026-11-30 20:41:36.205796-04	check-web	2026-11-28 08:23:45.110518-04	check-web	2026-11-30 20:41:36.205796-04
28	01a20e20-3e01-71d6-a8dd-301bb81d639b	\N	f	f	\N	\N	\N	\N	\N	\N	check-web	2026-11-30 20:41:36.297976-04	\N	\N
27	01a22a4e-b2e7-78ab-9445-5a548cc19566	\N	f	f	\N	\N	\N	\N	\N	2026-11-30 22:49:40.050527-04	check-web	2026-11-29 22:35:55.821128-04	check-web	2026-11-30 22:49:40.050527-04
29	01a22a4e-b2e7-78ab-9445-5a548cc19566	\N	f	f	\N	\N	\N	\N	\N	\N	check-web	2026-11-30 22:49:40.05654-04	\N	\N
\.


--
-- TOC entry 4057 (class 0 OID 33818)
-- Dependencies: 272
-- Data for Name: pep_partners; Type: TABLE DATA; Schema: compliance; Owner: ivancho
--

COPY compliance.pep_partners (id, pep_declaration_id, relationship_id, names, paternal_lastname, maternal_lastname, "position", is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
2	10	30	\\x222083530e1b41c6cea4caa8edbc6964054171dee37016ce1a96f0a3d3665dd9	\\x0b7970ce664650d276029e26af720ec82226b39e793d1da8123cbfcc86	\\x088059854b2825f4a4bc2697cd6e9c9a1af56980467b6aee5645de4077	Ministro	t	check-web	2026-11-24 21:47:23.667311-04	\N	\N
3	11	30	\\x7ca51c6ff475b5eb734db9795eb78752b2e6474af55cfb5a049a27154333fd5c	\\x4c6a3307d3b8e11ba060b377fc8d187515e70a19c72d8c4edbd63c52e1	\\xda03f6a1bd377bc70484abe5cfc3417dd7f5f704dbf18328d8bd8a2037	Ministro	t	check-web	2026-11-24 21:47:41.2727-04	\N	\N
4	13	30	\\x454be6bbd7b20ae68a236760654bc39c4603c9271267483f2641cb60876325bc	\\x2ba8212a28ef482e42b09b50ef82d4add7bc53eaffd413b493a5cad02c	\\x20a2fb781616c5f3bd2d5811a6909989d04ceec3732b1d1689c8f31b8a	Ministro	t	check-web	2026-11-24 21:55:52.453424-04	\N	\N
5	14	30	\\x5e841882c3e0c461001a67dfad56241bda8706ac456a3e5ab5b78afa96444ac6	\\x3fe5d1391bcaa1ee5457c89f5a83a828ca22c052dab2dced2f926707b1	\\xaa5f2440a2025b0b26deba3c45e6a77e330621e629b2c5580d25937241	Ministro	t	check-web	2026-11-24 21:55:53.045767-04	\N	\N
\.


--
-- TOC entry 4055 (class 0 OID 33784)
-- Dependencies: 270
-- Data for Name: pep_relatives; Type: TABLE DATA; Schema: compliance; Owner: ivancho
--

COPY compliance.pep_relatives (id, pep_declaration_id, relationship_id, names, paternal_lastname, maternal_lastname, document_number, nationality_id, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
2	10	19	\\xedf2a4911809a58bb1b3f16b925772ac61863b9154899239dcfa50c5d1752b78	\\x507b809218cded5d418521b1d872c7ca59942346e0eae75f9e04be08307c38842c	\\xd93cc34c0c1f978b655bad4d129ab0e22d023f5b5f4447cb1413dc2111	\N	1	t	check-web	2026-11-24 21:47:23.667311-04	\N	\N
3	11	19	\\x63faaf890e51c6b7f6658d22c434965aa252e61ad4616c8caa28056c7a495c9b	\\x74a3d422687f10968ebdb8e7b2a6b598d4bbd8746368bf41c824f44520ef667442	\\x20e55ffc7d20c3c4d31c14409ac4366cd52701b1d32d87c85d6298cb76	\N	1	t	check-web	2026-11-24 21:47:41.2727-04	\N	\N
4	13	19	\\x3cd7428eac7600c0c1e6c21229b9361ea3ff2c9db1bcbb37cabb55465fa8f0c4	\\x1863ebd2c4671cc51eef851041ed9414e88977827a1d4ec188d05c91d1109cb32f	\\x9cf15605013571c0c6365442b80388ab0e8d3899b149d12261f3030779	\N	1	t	check-web	2026-11-24 21:55:52.453424-04	\N	\N
5	14	19	\\xa4d77ba286daee3028d1581cb731c3b51748ec99a8f03e53cbaf1aad1c5743fe	\\x31493eab76b133444c50dd7adc2304e8f61f2020a9c0e11e4e2f66d897faa83472	\\xd02bb74b4ef68de7706b8902db311ae7dda9c8b3d8bdbc9a27c88706a5	\N	1	t	check-web	2026-11-24 21:55:53.045767-04	\N	\N
\.


--
-- TOC entry 4076 (class 0 OID 34195)
-- Dependencies: 291
-- Data for Name: screening_items; Type: TABLE DATA; Schema: compliance; Owner: ivancho
--

COPY compliance.screening_items (id, screening_id, found_in, code, "position", entity, year, observation, created_by, created_at) FROM stdin;
\.


--
-- TOC entry 4074 (class 0 OID 34158)
-- Dependencies: 289
-- Data for Name: screenings; Type: TABLE DATA; Schema: compliance; Owner: ivancho
--

COPY compliance.screenings (id, person_id, contract_id, provider, status, result, exception_id, created_by, created_at) FROM stdin;
50	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a20e20-3df3-7c74-bb04-b3b7db22d0d1	SEGIP	Aprobado	\\x466c03d5d5aa7e6e26a1b1391ec75e22d2676ec9844589f38fc35acb49aa5314140ebc2619388886a7f171907566bf3ae9cbf46d91d2317295a415e9aeee1ef5a0c0ec9e47bab65d6a9c718ddadfe8ca56a7d0e4b74b98c198c05ba83ca7aa323acf471acf213d0d4da97e202b89dc72d938c046c81f038f683267f9cb1eb2a896f92dce5ea696feb02877e032d6bd3350799a95da97238f1fdeca63f4571d548698d5b6fa21cac228d16f1e6e54d80bd1463a9de19be943f392f7ea3e53bf6761eaedf5171344825a1c8383fbd3e959a150330ae4b24dcd423a4dcaf182484d5019fca0a5484588f14c4031f587a6e766bf7b424cf621a173f615b24b803db70b0554f7b5690acf77793392fee89f77dde5b4a8e8f2e26fd925323da6c5d93ab2a88043ef84b706b59b307d23bc5f790e50b57025a9f03db41d69381fdb9be32935ad82e764cf0c4d44f2c4a80e3287a43199aaea10d738	\N	check-web	2026-11-24 11:15:24.715817-04
51	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21062-da02-7c8b-88b9-29c5600d65f0	SEGIP	Aprobado	\\xf44e0f48d8841c442d999260ccb4d96ca27e1a6a4da34b71d4131c732465bc221ae4ec2196c39288ddebc76a1a6fc47bf46b57c8a72215cc21794eef75f16c71ff4badae949aab25cab3860bb6a7f7083210e85d78642e511bde994705631dcb913a682df776a1b001bbfb2b1499b46b43023f5f257a06154b28ab0f81b95d8bea547b63bcfe805712b2dd80e3c2a44f926126e4255a1a60f38386e7683ce5f8fb6b87eafafc230f5c148cab0b5671f6c68c8709e0a7417ce34aed32ac3502173397332fb1badcea4235efe59a14273ebbd13160c5e497bf2e0992869aeba5a165834c4a26402460869d5d0539524d9ce91f97e6d1132cd253f4b253097f63d1572e1d8925c46018abd65ec4e63de20eaf79b402ec0f6a1806db7ee4d29e7ce3942aa3f32a3ed94d5afcf6413e3155b2d0caa540ed5637c0d1e3efeb57cd6b0fcb3aca4684d2a3de6f12073349c373284ea11e36142652b4	\N	check-web	2026-11-24 21:47:23.559429-04
52	01a21062-dcb8-7a47-a1bd-ab3203aec653	01a21062-dcb7-7f84-ba64-ff5636de426d	SEGIP	Aprobado	\\xf4de6874a2179f7c01491f3ae5722f17370a9917b467b97b0c6ae746b36f3e35b2b98b99d48a51c9ed839098feea6d0d58d163d714b63baa12ff7c7f2f8bdcd4e4b4d44be2dd19ee6564b468481f2f9f1bc9163256ac57658abfd9a898d4c60634d23ea16a91fe102cb75c7e382228c0688df0b19fc987ff318dc4b9f03fd92c7d46526980268cd34a017cddf519156f00c072c6f1f503f99b754e06ac3105e2b3e786e137852c8e80d8a09577a4aa9c3d3544fc70b553493dc57febe57f030c77f7e7b6363a3983d24ffea1a89949a8bc42adf78a544bca6fd7ae2a9ae85561b124cef91bb68a989b2257f675fb1beaa18b79b9af5385351ee4d73a2986e01e77ed25bef9eedc55046b9d2721133348e7075e061bc321ac943f34ba9873641503bf4cb9dc8d3679ec7327691866958c42a1d907daa6c4ef9cab7eaddd872920cef41280596e8c61864c655690070c87cb8e10cc2377840e	\N	check-web	2026-11-24 21:47:24.267476-04
53	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21062-dcb7-7f84-ba64-ff5636de426d	SEGIP	Aprobado	\\x68574791ee1771acbf7c78c52a099b63992cfa15c80eb9ed2fa6a97e199f936254f372f1bce7368194bf1590268ef8676aa786103b9a1e8b7d39f78178bf18d0f0db02ea6f49dba51883fa5f9de65b387a1cf05ceeb3d8a27fc54fa20e154b4075e1142c558dd7a06336b6004f31a48cf55ec1ddabe3154caa198f924bf01b8b90fece86cf795c72b1d6eb46b43460463bea66bb965194cd1686851126ae9201c8aaf5d20734de19c3fc48c712b40c15c9bd66b5a0e43ad7793f739d7a5dd9b4814140c2b462b34e65431e2f9cd0993d58a5b63f1daec9e38692f34ae9831d9a1ed1a9166969e58a3f44418c0f3c6a6cc943a7884a8b80b3bcc93b88c72b45619a4708e7f6372b50608a0b15eb6b6faad17281443969ed89550fd33c264319ed0b5df04a8f04fdaa1daba3f8845130824f217bad48f3058860c631b10eab15c075aa38733b66956cb9921e884d77e7fdc00ad73f54d6bdb5	\N	check-web	2026-11-24 21:47:24.267476-04
54	01a21062-dcb8-7a47-a1bd-ab3203aec653	01a21063-1eeb-7e27-b96b-7b4627ca7b14	SEGIP	Aprobado	\\xb4aa2fa69b5d704e3a3b758664ffa8f7f698eaacc60c6420a6a35229ca75c5d7ca15569bf3e76f74be5a9532460d3b4dae875e960848248d6cea5fbbb5d3f140a7db2d5550ab7843a5347f8d568aaac45a694621de4200658349d82fda70eac1821fe7c412ff8340cd60ea986bc481dbf142288310b2e7c6c11b7d217fdf5ea805bbfb7f0c3453673da4cfbb98e5da1cf8a338e31ca0d03ff042f0da16d8b9b3e4730b45a9ec7419da76df1c3c2e728999d5b9f03543fa0a3395f6627d96b9dfbe995670d56641a83b02fe5c7dbe1abba11c89d8f79a05c0bd7c4f81e9c4181727560ce116b6a23e0e460107c0788a31365ca2d96165480380b40d7e175c4c1f16560d540086562c816887d6b4789b47a7040fa6d244ff29a4a3ae8158b9c1a0f593349c30abf058be18c2b163874eeff4d8b12110d42a2ef219df77a30481246bfd4cae738d0f014af199c36c77626cd71c054fe658ff0a	\N	check-web	2026-11-24 21:47:41.198968-04
55	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21063-1eeb-7e27-b96b-7b4627ca7b14	SEGIP	Aprobado	\\x8381b5e6cbc123cc3c788b22f2e4ff320f12831d577bc2720fe928694ecc137e5c5dba23e54d5a4d1e540bc28141fe39de63cdbf9659bf82f4a572bb752079186c0e7b65fc3a9e1288d811cfe8c5f82f6062edced97a01215ca52ccf119d66e6043959cb4d3db00d0e55afafb9407a2b96725f5ef1ad1c7c18ee8fc526a5ca96714f812a1aac094b03e93c776329fb5c9c7adb94f84ee8e05e39046f27c344c61bc874eb9ebe44033e7ca438b25556678d105b5397d18d8df527b451319c0f3de2a3256a48380c6d8c62122d243e53d38b229668d278b00bf7d17dca1848b987d130dfcc464e72d073cbd93b87bca52be6838dd69f517938eb6aad55fec11f4d12d556d9a0e45190f0af31a274af2974714474dad93c10300c87a9d9840d30a260fe92a7492b2f34fcfe150452403b7637829a078bdb255efc1bd7b3b1fc6868a0d6f89373347b39ea285563017c1754b90a8a880a9a1603	\N	check-web	2026-11-24 21:47:41.198968-04
56	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21069-ab05-7709-9cf8-51e0b74387ed	SEGIP	Aprobado	\\x4214d72137b8397e9876e9d4c38ff43e5d6809c8c12cbafee7e7d7ee6b792fdc2e691336d4c5a936eff91faff5b444d2dec3a7ce9381b40b213b576a0c076eeabb42718c4e5f3f7b740be5ec4d840a68e5b0d91f0f09886a1504adb35cea193b9c226b0d6470a8fdca112ed49b981aae3386294f4343bfd2c6841a78b237a7cd639d23c05303c2c689a78141acd89fd13e3616339f73d967da028e49963f2c983ef652a363fe5e9a9a6e4c1b68e94412f2706fd4fd57835fa485538a32a4cf2c917a1c689972fd27d69bed79f0327b4c167bc75e5706ee92eb8bb4d82b109b5f35b4bfdd3fef9aaeefdb2cb1f63e25ab809654719f7e294d6afb6e326bea039957b0759fb288dec4faef18121e2cff9e5e541c261a0f04bdbc5b5a80e9503ec715f364bb544f090d1be4c4ba3aafc4a6e9970a70e39794cc56d61cd0889076015084b56c9024e44a44e7e3c75f4d36dd52637a71435f3db0	\N	check-web	2026-11-24 21:54:50.272648-04
57	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a2106a-9d9c-7d87-9f9c-0a47aa1db24d	SEGIP	Aprobado	\\x594afec9b996198a2b1540db03a82b9c2522de5614bc2dd8e572a1ee487884ef5abae62c065b65cafa5a179c1fccaa3f24fdceeb1670dcf1c27c779298bfeee5a14b873f26a7b5b18ef3056596e6f5e2883bdd60d3b608937519a90637cb1fb8a1974d563084a335bd623154480915f25260f70f0147149316e203ef5b98c89f62714825069bcb0ab995352e5a05004ced752f46b9cdda8cc4c07e5f7b9ae63b64928558d6b2215f47e55ffa9c0da9a8631b3d59c72de24fc4c12f68170577a83d076fd8481f0dc83e3d6a313b934a91df557365f7c56ea426295da683ebb3c5e3d8d81196456e0149f43284d3aff2349a78080a1ec03af422895ff969be085b83ef2f22c105f0c58f43fdb58bbccbf2d3fa42c905351b86bfe1941689ce2db9146f57d7da488b8c37bf7b8fe6998aab56055da787770c9143cb7e1854a2b7b5f8516552d2d9b63ec6ff7f69a4125e80a584c5976b9f5fce	\N	check-web	2026-11-24 21:55:52.371621-04
58	01a21062-dcb8-7a47-a1bd-ab3203aec653	01a2106a-9ff1-727f-99a8-cd96b402b8be	SEGIP	Aprobado	\\xf100b20a3c4ddffae49dc3d26bc71c232ae3552a02fcde08e76a1f24671d1f92adec58b780297cd4150234ac7a28a5e9769a500ce6db0fdf00b31b822968561bb7d964ea01fac3ddf927176262c0dfa09b07ec080c97d065d907aaec28bd3f9daea9e6dbc7f26661d4ad0e2a0cdf10b66928b5d7a3c64f2c536f4f851353fb57248889c76f9c91269acef0eb907caa2dd1f2b53bd06ed3e1f5491b3b244fa80db5fc5559229383bbbd10a6df0829dea0a932c0206d4099682d11b2ea0dd39d94a83c60138b15bc8fba2fc7aef021b2662786410f8c593fcf119e8e92aec46e99eed7641f140d61503c8c10fb379e3a69148a3a11aeb8d32c8f529c45531e7474cd638efb60aa4ef6f9e3738f3877d0b5b30909f7e5b2026e4d49b9ff3a726c74325b78c33a07f8d21b1f4df3c4d2b85b4a0a24fbf3ab4987f4e8d281c61ff2f5397b39e7ff4f3a0c947800ccd6644776773c49e2aa6a1f4b	\N	check-web	2026-11-24 21:55:52.975053-04
59	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a2106a-9ff1-727f-99a8-cd96b402b8be	SEGIP	Aprobado	\\x12a4f3a80cc08fed6cef1536c841bd856c8a34c0876ac82647cd7db738870bd5996d22735f9e70675bb9b5db89da5d24281ad7482e919dc1f4e6d8654ad91fcc4ff6d15cab0a60e4c38166d2ab92825a73e85d058b152354175e1af34d2f41424dc3fc3182c6dcbfb36eb98931cc615a45db3745729b4a6d4a89d4ccafb20e0e2fbb5f89ca9a022177c049689404d5f13a597aa761265f6cd602d2069e3afc01fc6e279c3ebe62630c99240e283d6372d80b87e43553a8639257be7f93e64f7f12db0b73dc9593d186752d0f678eed1ccee21c1349f0438b7cd28c9644f5ebea71cac38d82798d7523dd5dde6bff407d4b070990edbb03ec8a7293528e4cdbe6e6b3aa159792f6b92e419885f2e8a915e948f9cb032ef3c04bb370376653adfbeeb160528ac82670e06e69976442e169ec405b87842357fcce116650ee6a904dfa4c16789f248c29a081d826d6da5b50c7d505e22c764f8b	\N	check-web	2026-11-24 21:55:52.975053-04
60	01a2106f-0c25-7651-b181-3723b1057552	01a2106f-0c1f-7416-b234-a46063d2d6dd	SEGIP	Aprobado	\\x6dbccc4ba8030a1eae44f1908c2e2fbd55ef73cd6b50c6e58287d52b7e5dd43641cde92dfc71820f9224bbe6f17016b4379428ae51b5b858468179f4e2397245d4a308f0564634a452f6903fae1b778e76281c2ea199e19eb07995b7da6fc555b1e73640cd0374a8f526a59e261a28c4d3fa275e7b623e8e34cf4c3fc31182524c7bdca11303f56f46d6f62070a4f8d00e194e6f98dc36610a6ee4efd8abecbd37f0500bcf9c64cd6957857db7f844720e4d146fcf002624068ac647db3d553bbbae9a47c22b27306f81100e9218f13fbdea294c6c444e659cec1c96e35737fd81670bef7cd754e486a34e8408d40b680d2db45dba815c2a2c644af10aaa42419f5d48d8735971c393d3351c4b9c4a79b60773fb98311d95c11f953a8ec58372337e706cac62fa2c8f64ded5d7793c9e5ec978a8a3db5a148f2fd2bbefd05760050b6a2658db8eb8a6fadaba4d2e911e30b68d2449b8383b	\N	check-web	2026-11-24 22:00:42.846974-04
61	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21ade-ae1f-7a2f-8e6e-3413fc3ee933	SEGIP	Aprobado	\\x4efb211ece60084a864bf5fbcbf57a2df8e69122ccbde0370e28547f1cb1da40b75ec25e3ab87d9e6979fdb65f0ccb0b9edeb4dd6ee033a0ecacffc9d1486dd68d037015080626c2d41d494802d9cee69e35eded5f9916b39eaf477d9231a7e4c89f57a799bf3d99c09079a2ec1af647715080f2465d1945f12ad6c6e4b5789c8b583ef7eb99ef9a712b5d6367da514dd64e858b97ca883ca90728aa94bcde9d8137c9fe9a1d7c4ac91f867395d323273216c7d944dc0aa589c8e7a78122019d2a38ab1edaa76994b9c46d5dbddd20a3b4a3a67aeed90decc12a5eb00a352b7848f1f864b88ece77f92d9b2f423cf762e67ea264499e351f05173902461f7e8cde0761eeeab60751f30c871e6dd1a6298e1d771ea71e08f24fa7f6f6b317de0e7c975bdbab0a4ec38ff25bd20ebe2dcba6194ffdb780de57a462a22c4a0f69f852817f8cfae4a7d48800fe313559e093b2e29c7772254a14	\N	check-web	2026-11-26 22:38:51.793977-04
62	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21ade-b560-7de8-b793-f4b0fe43e32e	SEGIP	Aprobado	\\xf9a3c67c633e8b36bb180ac625bdb7011a55f8bdc6a2f71a611de2ac8467175e4a007b412b0b4b235d9090df12bbcffeba8ea8fe13a6a9d65400cdd528fdabdad159a7ac2ec30d1f493a0497c29eb874c4f853783069baa28c2e7c9f774d8fdda09b975b3a16b49ae3c1daa1edd77cdcad5aef0307f11b99356b62e5ec005be575c2faac04346602c2dcd7756d3561a367a218f1528d6630a93f2dbac449fe527af28763c3db870fec71c27611325289804e701d61988700fa6d3063f5764f048bff4f150f9a6542eff3fac570a9d82b86dd4dc67853f977ba394e7ee7edf7b60aaa92b7c04d92a39b2ad1d02ec44b66d75690c54902c3cf48afdede5f69e0d686e76147df08682e43181e47ea1798010ccfc48449d2fe01208d2415eaa4c6d5564e1cb91c0f83ccaf0d9009ef007764841b94169a8639b02bb81a0b1f369820efea4bea917d9820bcf5904f43406b0f05f5790ec9380b55	\N	check-web	2026-11-26 22:38:52.787579-04
63	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21ade-b789-7444-b0fa-8119e2c2b075	SEGIP	Aprobado	\\xa87fd33d5300a329f904e7404e655bcf24a8e86dd50116cb57d54dae8f93508b6e249ff4e9b1ba8728ff9d3dfff60efcffcdcf2e1539ca6f9d8b982341340baa70febff3a888843471e0b7c1668790566ed771fa19307b5cef852c87cae49e5d3784e61141ef6bb5a28c4ba369e42cf9c1b2fac70c5442d504eae155b3f97763c020af4cfc7cb81198767e4366f144848d2a0834f7edd492a6cce26821617e5997e1445cddb1257ac718111a10b4825bb6171c9d975078db41b27451f9d365e5f00ac6004476278466c3b85f4473acd6e15f45579c902c4d878058813de17565cec1408a09726e3e3a56fc3ce62e2e2f1ca6e860e6ff2aadc51841df11bfed493fb730eec2ab5664e301394c52349e76882a6385f20113784666a2106778ab51bc6ecef9fc6c681724c24dd493e4579f8d19647fce14674c1da5b532799fa2f93d63edb71c8f6123c4185f0d84ca2737477af57cc88292fa	\N	check-web	2026-11-26 22:38:53.341472-04
64	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21ade-b842-7182-bbc0-406bc46a732e	SEGIP	Aprobado	\\x36dcbe514d5d0436cf5fdeb37a9cafd4ce5772d35ce39e3b09bc231a4fa8ee05a44fa146491f979d381e1b0c85c31cbfa0e50c281ab7b35003360609c09b9dcdf748a56096333f3c6acad4624970804c276aa25a29508bf0fa3578683a71671195a55631e3581cfda8747a6a0e6f555568cb73902b788d84e05d687b5820c04c8e7e51d2951b3f67ab377ba356292da6b79177be47a73f74b40dfff9201157373346ae83f1808ce7f21e377c3e0e106c5c8b0cd1fcd5b6fd1a506ca414e7172358fb08e2a87b4b82cc799299c445b3eac0b35e4107ca493e7b0297d5a6a187e169ad59c65656586f6f2facf99af68f0a3f0714acdc7bdd192eedd50cd0fdd2f6639f70f754357d467440103b5a2e8ac0a3ada83168b8b83d136640c88c09bc6cedff5b761f285910faca8acb5b7a7bc48bf60114f7e62db0e4f16d06a9b5cc3b3877c56da7cbdddc6a137fc7f16e607b24b35a03013ce08b	\N	check-web	2026-11-26 22:38:53.524593-04
65	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21adf-72c0-78aa-aa2a-49705ed6622e	SEGIP	Aprobado	\\x28b1cd9c22dbc827dd3fb10cd79778d9c0a9650894b354f3a3967aa39404a62f5c25eeb50c6bdc3ddfd191fde45b8840cf72126191f14e77601075479f4ad372cb8fee320213d400761e84866ad95436636f3b2246c2c783698389b7de4fcaf512c7b9909b5f4f5e4a3e1cab18679cc8449e18ea2d126264acf7161b11f0072c6115dfaea04918c6d9ed4f5ac02bfdfa868043f71e8372c912b5fcdce36a6c5d1b013d10ebe940e2fd17e800a05535767a86aca5ab91f98d3752bd458c68f57b7b1d01ea3c0b793ac6a0de5db8f72bebd57595ac7cc31e2532ba8862a716bd1153fa2cd197d3e42805845221c3f9542f5f499e423ce75877b1817ccbaac8ab54b5c99bbe0cb35b91d3a22e0e5b56ce6620060cfe2edce482077e286eb3372840251d33146e7e7603119c1666f9062a74bb2f39d3cee3cfd6542688438366ceddd222a3b023ee532d1ccc62b3095f46a917c05e63f1f5b040	\N	check-web	2026-11-26 22:39:41.27353-04
66	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21adf-745c-71fc-8b96-1f7bf5c04144	SEGIP	Aprobado	\\x881288718e9bcbe40b78d894dd7998b9cd94aa9294ce319b6b55238fac15e4ec6415e30665c8cd888d9f24aaadf03cbf86dd5e54dbe8ace86b0e90ef01e543e0d5a9837fd0dc18dc6c693646917b71190af73bee8c9b05e9bed20bd468d00019d1ecd9d289f92979219713cc816abb9299c4ff415be1bb452eaffd1d0d3112313a9d5cd9105ab0176171ed44a61da1c92315d2125d805e42cec967a369e225374c1cd6f625d35cbd551f6c6ec2bf8c3be48b891be741ced8797e11739de5c6457d8e366221cb3ad785e9983fcf9ae396659e8af2372e320694e16b656bf726ab378802aaecbc39fbf65022a000d5ea81540edb797a32039eddc203f3d3e98605ef340d88845dedfa3b6af90bc74112f6c32db80e1a4855c4b409f888d5da55355ab44098c93446aaec67d817a12eb2da6c5ab1bcb595dbec90411412673cfb04f1a192db8500f9ec61dc7eb5e4a9d732836055a1f80e81d0	\N	check-web	2026-11-26 22:39:41.68281-04
67	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21adf-7684-7648-a670-64d5b813cd05	SEGIP	Aprobado	\\x7f3677ab80841108f34046316b920dfc6f492cfedf65a5fcca22c2ab501fd716dbfa084533473a12d9eec98ea6e60e177f0eb10528ed01ac7ecb86b048a307239c299a7ab62f1e5586ccc011a2b0d735e57ba2afb8961a2ca6c2f8e3e99fc46db7a6392faa615519d98502efe965b79cb2ca9cb2b841cf9b23e36c712ff9ba81a89a5bebf75dbf3bc00b0d2aca4e7aab7c532499f574f0f7ca89a382df5d6b09ca2182e5d1abccffbcc7044e8be6d18543a6edb373d76b75dad45f2a42b3aa7b9d6058ef79f509b9f13964df0a1c73aaad353cee0a4895d58b254f924c54f12d739b6e4dfa8459c65b7e9303f73b4b4f65267ea8223ef6306c3ce783cddcd427203a27d5ec9dc6f5cd69616133415e85a150adb1778ccd48da7c5e6ef4ccda27421f082c12faf4b30b07a37c4c6fdaaf20cef7d28ba09ab80fbef59c6888d1d2ab4ba7863970fb987e7c854c44d9e81743515ee6c21f70e0	\N	check-web	2026-11-26 22:39:42.228734-04
68	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21adf-7732-7aec-85e3-200704037977	SEGIP	Aprobado	\\xe99987096498a3023e86d08af8e9d318ccb2ae0200e4e4baeb838c508228dbe2322236c5e6f496f343877f44a9a7cea36f43f3d785c74bf40fa66d5462a9bc7721a717b01be935c8e66753f6022a4cf9d90efc65d639c57815378c7d11dbd0f89966968e773976d0d9ac12b7ddc483ad90a6ea327b37a3065757f5bd5dce3af228d3913f277640fb89e978e57bf4d2bf8c3ebf6c4728751e99d41dec6172acd2e6aaa13a4dc92dc96877a8d69081d464a19a51acf12a708835c498fa2114158377a26cf1ae5393c4e1a3875b2f9cb58b9e8d5fe7fd1e10978ec54fdcabbcf9a05ebcd28403426926f8f85b2c289af87d1798f4e753fb42d96f756731d589890e3d7a55b67aeb79061465bf767123ce0c2e2436e01772c659f12d02a7a4a2ab67f5e5195ed2c982f2a135b154b9a1c2777d84135a517054554e5e75b28e766b43d3f4558d092d32b3168aaa1e9989c0ab6d65db2cfcc7d73f	\N	check-web	2026-11-26 22:39:42.412887-04
69	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21adf-bec2-761f-be0a-003098b81181	SEGIP	Aprobado	\\x9b07c8a3e2353c1569f10437b445d3a7f43751b1091d840a9e75a209a6c4a2dfb8563ccdc6c76c5c6c7743b8572643badd437ca823e5133120fa408b4d2ce870f61e27765ab10e322b4715de276dbc3aa9b4e8731d045eb5d66f105ca4878b324ac9f2b86494f6414c2f8c65ecdf5758ae4204875fe0775e5d601fddde46b512b5df8c8fd78e0ced44207cbac91f9704581fa6f33ed0b916059428d4b4a3dce327b7c1fd8a8da9acec45eea9af301f8097c679386f9abd261dac0e6676965a868cffd42805751afd5bb95f8613ddde1d8a519328941105803b3340ddae174ba2207055a4adf591b93fb9fb189dd266c4c3fbc85d737675b95b8f7b1f1b7ba5f0743bcf9111b8d92730ec76edf5a9d20436078e62e681bb5111c83e12bc15c585c34b246cdea55621c759f936e028ccbcb39006b32d21f7a3c02d6523ebf4ea3985a54c7d14cf5ef4295221f2b976f3bd384f560125e45e3f	\N	check-web	2026-11-26 22:40:00.730162-04
70	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21adf-c099-7e02-9db0-42313e01b062	SEGIP	Aprobado	\\x53f2f7d7395b704e97f25287388ec7e9e797b05742a5eb4a5dd254f219a4e0a01dbf31f861ee1973d57221fd262e775f871f178f61d677f1520c90529517db2c2746abb8a41a4e63f3473bc867a4aec0b12346f9ca36e15fd286ec81153f138be4cfda7413dbcdca64b9fbc6fadcae6e3e7391d02d6837590eecf63e55f6619b51178ba8b23376acc3b2372e1077dea7fde4baea0eb2ae49a441791db05f1fdb6152575f8a65c3a01a8cd31bf3ebed620ab880f23327cb16d813e381d453bab58d8491b7bd2214b614913b4273e20afa7251f9b55cdc37cfffcbf4461f7c07fe4e3d90e3e50f07268821972ac12a3e34f6de1022dbcb34173b6ed9b0e75ea458c18779fd879d78fb8d900f247e27696cfbab670000a7603d7d9bf71542b42a74d809cb6fbaefff06dfb8424e86b79822979e75e25ce7c87ae044dc79f72efcd2e5b07d0c4d3a6ccc45e7168c944987c83b6043feac2aa6d4	\N	check-web	2026-11-26 22:40:01.201629-04
71	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a21af5-5326-7569-a910-44dcf06043dd	SEGIP	Aprobado	\\xb1d8a60cb177f9a5f6f05624f25509bb44a929a6fbae8ceb7c385023b49cda22353a67af8a9cca0fee530e99bcd584a97099417a970f29f0b6f09940147654680b6fe858340ae6c48e5407aa9d721b978e534a62417316909761db1973b2db82fbc73855ddeaf5a593d6f97c4db273b842cb050c1310d6cd91237df3afbc618a516c913f098041d2ecfb9bd92f06c9dde53339d49eae22be8f0c1d74d774f172cf93dd3a42e090f94df8bb3d681665e77d328bd1ce9d719aa70ce824569f482b6893005c53a968b32c868b8e044f35e29fb20cb84bfe2941649a61031b15064ace9f37179da0248c85f3fb453ad769a925e0957df3dd19488e2578f6b9deab9b803d968ca6d8b758364ab61b7af80730b624377e38ec66d4a3494c646702a62d5ea7a15ff9427fb67d4835887a2a5578901ebf42f8b88e3f26034270fcbda7681b98d2bb1ac205adabe5b59f1833e5249d8ef54c900796d5	\N	check-web	2026-11-26 23:03:35.020445-04
72	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a2221c-48f8-7ad4-b3b9-447d147b0bc9	SEGIP	Aprobado	\\x9e9d2eec06f4a9d40c13a4798f7340c86af35be2a43362988118dbf15cf74272dfd55c44f216cb67ceb3966ef9501504820b62e8764a90adc400ad8a8908f62ba70efac17ced523c5d247d193300d679600a04f3d84e05bb71a6ecc7df9bceaf372024fb5c09cc7ee30cfcaac36e29997595342471fbbb70e6d02b13caa1b714be89e31478c4f846424e72ce281ed6f9b6b7b8bbf48a3855721785a5e59784576d33adb9813bdb8158df0811a0adbaf1e622a90986462d112d91a8132077a54d407f70d8dafc327d8ae691f8482da4b3f74be3a7c18f08be8a41a52a395926cffb9fbfa042303ac9034c07416fc09564714decaed8bb95f2ebfc52ef44e6c8a0dd8d6f8fdde78e34b2cfe23309fe9c5eb15e1bb17a2b76f501456638115fbb72c0fa19c95b16f9cb83165fb37bf71c05285c1d89b124fc8d9a2859a540517c97ff97f0fd75f6dd73a9259eaa77c6c08ec16d3bce1e0df25f	\N	check-web	2026-11-28 08:23:29.362285-04
73	01a22a4e-b2e7-78ab-9445-5a548cc19566	01a22a4e-b2d4-78d5-9bfe-cc12f65724f7	SEGIP	Aprobado	\\x19056af628c611912ea1ef0f897feb817a5c30aab3f7630bb272369143476d1cf2fbf415ac32cae13810255676037556c57cb6a0b447e8a8967bf48ec312e8c2bd2039317e051e6eddebe760b8a6aa3c8b30512ebc355547e020177659d2aac15e6b77ca1b3e7ad8da46a80750bdcda1585224ac5f6fbf4047303a24f11972bd113cb0972b8bca3aee5154da546c67f0181dc2ec4c10de488396c847efc9d7702bd27db59842ca7d5a84a5f4dab07ff815cfda7035e8c27b709db03b7cef4638bb0a75aeb3cbc096041cd6587aea9067b5d42d3732a39ac321c6bcffa6b59d787f79b10b80e306f42fb31923b32614e527e94d47c94a521f2f596cd5e067add91e389aeddd3790031adcc787f053d29d1647ae2882b0e4103e23fb222dbcd66f1a9050a812599b05b44603269dd32862cddf9f463e9936a2fa514d548f5fb63b3d3177cfb4a47f2343eba5f4761ab6b66c056aa28628be01	\N	check-web	2026-11-29 22:35:31.247186-04
74	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a22f0c-9137-7cd2-aa9b-4b64000a2c00	SEGIP	Aprobado	\\x43309ff1b9a16549d55f45fac4b0a72ebe811b0c4a88d1df0577763b6410090f41f8d19f9f4980a21e40b6eff73c6c7ac0e29ac6552b0255badc6c9f11a66a98295c8632065bee4e148fdc50fa4fcb6cfebcc9c49d793744e0d4c42a84c4be19f5f369708d31d921584d8ea9bff880507520ca51f7db4605d8242275eaf4fb91a3c742ba3c2646459382db5979560a813892f05d887e652bd508adf236ead07019cea6d113d47d6beeecfefaadf1b202b77ee597f61b797156350984874c2937f7aa7dff7bd0862d017480aae0df34342ee3b707b1dd107ca6bae54ad09e2f207227e94234548771d2daef43b44de94d493dcc903f76f54ace176f3533b000b5cd582d4a1f905852298bdd710722c3dcf67f4e71d806b34824801bef86e2d9cb3fa623fd68321159b502d47ee59234901604460fced5c2faf6e128c9fd24ae0c1a2cbcd17c30da63585dd011685834622c1f0cb38bc01742	\N	check-web	2026-11-30 20:41:23.323619-04
75	01a20e20-3e01-71d6-a8dd-301bb81d639b	01a22f6f-1452-7182-9938-42cde7b357e7	SEGIP	Aprobado	\\x485d0adaf348f8f7dbd2364e689b350e773b3628b68b9179b3e46ff5b237cb185901f09659e71945783ca81a1c0be24d0bae5786ab7ddbb79ebfdc4579f38ba488d9baf38deb4f5160ea1cdc4ec2dc2c53c225f12a84876b478da58fc713483933f5e787cce9836bbf3c99b70a493e319afee4d541fdb2c49ed848fb73ab81b4879f55b35a919617e965ad05bd52a551b613f3d9e53314c346deb9f3f274da02f5b5cd326322112e454cebc101a3bb57e851284b9c56a9ea6699d32ab48719d4f03f65f6881690d4e706b2ec1227797dbf7b7109a0765d45a9e965f3248afcdc6c7998dbad9614726faa2bd0a3b07ac6959b48fddbd8b6d4fd595c100f26fb087d7cd0b9dab5bf6e8a490cad25ce637f7b54182ec54ac19791507420788c2e4fffc3f57cac06d9008ac85fea98e4d36c7dc084fe5f301b9112dfd9696a01462f36012d1b344eb83ffe838e212ff71b0a1fed5b6bd1a79304	\N	check-web	2026-11-30 22:28:58.63026-04
76	01a22a4e-b2e7-78ab-9445-5a548cc19566	01a22f81-e2dd-70d7-958f-fd4466b9f6bd	SEGIP	Aprobado	\\x8f09ecc139004be75b7382d1ce0eec2965bf345171d50b6767d7d3eaecc06e083f1fda5f83671cca9773e98a7670c1866d41e5cb78329ac38ad13b0e252bedbd3d5b8d04fe12119fbe2858d2ed3ec82cbd865420a823ee747f34c3f7d1cc7be87f297bef239d232f3c3a088d3abc5d40558e8d5c5eae9ed4509d4af0446d66d7494bcf3159611149185d9b464733502e407079ba95a4e84f0dcd72ea5b01483da414ecc18fdf2ee4727f648febdf82dce0e0636e93fd9af30a2307698e585af05494c8b86d05b4e57c515a19fb61f8f80021affb11585314d74e72622c8f39f97bdf7dd46549523e7eb93c2ad30ef7c391db6a41ae3b7bef47d072b4f6d9582387c5208245c8812474fad5c8f4c03a6e82f313478911af9401587a6fd0b1c2237ff3aff6ebcf361c09bab6007320cd30f4332dc9a9016f3084efc5c734303420fadda1affd3092d4ca5af3f1148802b384991961755719dd	\N	check-web	2026-11-30 22:49:31.13403-04
\.


--
-- TOC entry 4030 (class 0 OID 33442)
-- Dependencies: 245
-- Data for Name: agencies; Type: TABLE DATA; Schema: core; Owner: ivancho
--

COPY core.agencies (id, code, name, license_number, email, phone, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
\.


--
-- TOC entry 4031 (class 0 OID 33460)
-- Dependencies: 246
-- Data for Name: agents; Type: TABLE DATA; Schema: core; Owner: ivancho
--

COPY core.agents (id, agency_id, person_id, code, license_number, valid_from, valid_to, created_by, created_at, updated_by, updated_at) FROM stdin;
\.


--
-- TOC entry 4026 (class 0 OID 33362)
-- Dependencies: 241
-- Data for Name: catalogs; Type: TABLE DATA; Schema: core; Owner: ivancho
--

COPY core.catalogs (id, topic, code, value, sort_order, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
4	Departamento	LP	La Paz	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
5	Departamento	CB	Cochabamba	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
6	Departamento	SC	Santa Cruz	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
7	Departamento	OR	Oruro	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
8	Departamento	CH	Chuquisaca	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
9	Departamento	BE	Beni	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
10	Departamento	PO	Potosí	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
11	Departamento	TA	Tarija	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
12	Departamento	PA	Pando	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
13	Estado-Civil	S	Soltero(a)	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
14	Estado-Civil	C	Casado(a)	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
15	Estado-Civil	V	Viudo(a)	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
16	Estado-Civil	D	Divorciado(a)	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
17	Parentesco-Contratante	P	Padre	1	t	B04889	2026-11-24 08:28:40.514429-04	\N	\N
18	Parentesco-Contratante	M	Madre	1	t	B04889	2026-11-24 08:28:40.514429-04	\N	\N
1	Tipo-Documento-Identidad	CI	Carnet de identidad	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
2	Tipo-Documento-Identidad	CE	Carnet de extranjero	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
3	Tipo-Documento-Identidad	PA	Pasaporte	1	t	B04889	2026-11-24 06:19:58.165468-04	\N	\N
19	Parentesco-PEP	CO	Cónyuge	1	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
20	Parentesco-PEP	CV	Conviviente	2	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
21	Parentesco-PEP	PA	Padre	3	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
22	Parentesco-PEP	MA	Madre	4	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
23	Parentesco-PEP	HI	Hijo(a)	5	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
24	Parentesco-PEP	HE	Hermano(a)	6	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
25	Parentesco-PEP	AB	Abuelo(a)	7	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
26	Parentesco-PEP	NI	Nieto(a)	8	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
27	Parentesco-PEP	SG	Suegro(a)	9	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
28	Parentesco-PEP	YN	Yerno o Nuera	10	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
29	Parentesco-PEP	CU	Cuñado(a)	11	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
30	Vinculo-Socio-PEP	SO	Socio(a) en sociedad o empresa	1	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
31	Vinculo-Socio-PEP	AC	Accionista en común	2	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
32	Vinculo-Socio-PEP	RL	Representante legal o apoderado	3	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
33	Vinculo-Socio-PEP	CN	Contrato o negocio en común	4	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
34	Vinculo-Socio-PEP	CE	Colaborador(a) cercano(a)	5	t	B04889	2026-11-24 10:19:54.202066-04	\N	\N
\.


--
-- TOC entry 4024 (class 0 OID 33339)
-- Dependencies: 239
-- Data for Name: cities; Type: TABLE DATA; Schema: core; Owner: ivancho
--

COPY core.cities (id, name, province, department, sort_order, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	Sucre	Samuel Oropeza	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
2	Yotala	Samuel Oropeza	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
3	Poroma	Samuel Oropeza	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
4	Azurduy	Juana Azurduy de Padilla	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
5	Tarvita	Juana Azurduy de Padilla	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
6	Villa Zudáñez	Jaime Zudáñez	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
7	Presto	Jaime Zudáñez	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
8	Villa Mojocoya	Jaime Zudáñez	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
9	Icla	Jaime Zudáñez	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
10	Padilla	Tomina	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
11	Tomina	Tomina	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
12	Sopachuy	Tomina	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
13	Villa Alcalá	Tomina	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
14	El Villar	Tomina	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
15	Monteagudo	Hernando Siles	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
16	Huacareta	Hernando Siles	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
17	Tarabuco	Yamparáez	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
18	Yamparáez	Yamparáez	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
19	Camargo	Nor Cinti	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
20	San Lucas	Nor Cinti	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
21	Incahuasi	Nor Cinti	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
22	Villa Charcas	Nor Cinti	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
23	Villa Serrano	Belisario Boeto	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
24	Villa Abecia	Sud Cinti	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
25	Culpina	Sud Cinti	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
26	Las Carreras	Sud Cinti	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
27	Villa Vaca Guzmán (Muyupampa)	Luis Calvo	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
28	Huacaya	Luis Calvo	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
29	Macharetí	Luis Calvo	Chuquisaca	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
30	La Paz	Pedro Domingo Murillo	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
31	Palca	Pedro Domingo Murillo	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
32	Mecapaca	Pedro Domingo Murillo	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
33	Achocalla	Pedro Domingo Murillo	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
34	El Alto	Pedro Domingo Murillo	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
35	Achacachi	Omasuyos	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
36	Ancoraimes	Omasuyos	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
37	Chua Cocani	Omasuyos	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
38	Huarina	Omasuyos	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
39	Santiago de Huata	Omasuyos	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
40	Huatajata	Omasuyos	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
41	Coro Coro	Pacajes	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
42	Caquiaviri	Pacajes	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
43	Calacoto	Pacajes	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
44	Comanche	Pacajes	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
45	Charaña	Pacajes	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
46	Waldo Ballivián	Pacajes	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
47	Nazacara de Pacajes	Pacajes	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
48	Callapa	Pacajes	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
49	Puerto Acosta	Eliodoro Camacho	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
50	Mocomoco	Eliodoro Camacho	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
51	Puerto Carabuco	Eliodoro Camacho	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
52	Humanata	Eliodoro Camacho	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
53	Escoma	Eliodoro Camacho	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
54	Chuma	Muñecas	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
55	Ayata	Muñecas	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
56	Aucapata	Muñecas	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
57	Sorata	Larecaja	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
58	Guanay	Larecaja	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
59	Tacacoma	Larecaja	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
60	Quiabaya	Larecaja	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
61	Combaya	Larecaja	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
62	Tipuani	Larecaja	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
63	Mapiri	Larecaja	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
64	Teoponte	Larecaja	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
65	Apolo	Franz Tamayo	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
66	Pelechuco	Franz Tamayo	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
67	Viacha	Ingavi	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
68	Guaqui	Ingavi	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
69	Tiahuanaco	Ingavi	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
70	Desaguadero	Ingavi	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
71	San Andrés de Machaca	Ingavi	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
72	Jesús de Machaca	Ingavi	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
73	Taraco	Ingavi	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
74	Luribay	José Ramón Loayza	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
75	Sapahaqui	José Ramón Loayza	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
76	Yaco	José Ramón Loayza	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
77	Malla	José Ramón Loayza	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
78	Cairoma	José Ramón Loayza	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
79	Inquisivi	Inquisivi	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
80	Quime	Inquisivi	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
81	Cajuata	Inquisivi	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
82	Colquiri	Inquisivi	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
83	Ichoca	Inquisivi	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
84	Licoma Pampa	Inquisivi	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
85	Chulumani	Sud Yungas	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
86	Irupana	Sud Yungas	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
87	Yanacachi	Sud Yungas	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
88	Palos Blancos	Sud Yungas	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
89	La Asunta	Sud Yungas	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
90	Pucarani	Los Andes	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
91	Laja	Los Andes	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
92	Batallas	Los Andes	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
93	Puerto Pérez	Los Andes	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
94	Sica Sica	Aroma	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
95	Umala	Aroma	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
96	Ayo Ayo	Aroma	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
97	Calamarca	Aroma	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
98	Patacamaya	Aroma	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
99	Colquencha	Aroma	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
100	Collana	Aroma	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
101	Coroico	Nor Yungas	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
102	Coripata	Nor Yungas	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
103	Ixiamas	Abel Iturralde	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
104	San Buenaventura	Abel Iturralde	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
105	Charazani	Bautista Saavedra	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
106	Curva	Bautista Saavedra	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
107	Copacabana	Manco Kapac	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
108	San Pedro de Tiquina	Manco Kapac	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
109	Tito Yupanqui	Manco Kapac	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
110	San Pedro de Curahuara	Gualberto Villarroel	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
111	Papel Pampa	Gualberto Villarroel	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
112	Chacarilla	Gualberto Villarroel	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
113	Santiago de Machaca	General José Manuel Pando	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
114	Catacora	General José Manuel Pando	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
115	Caranavi	Caranavi	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
116	Alto Beni	Caranavi	La Paz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
117	Cochabamba	Cercado	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
118	Aiquile	Campero	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
119	Pasorapa	Campero	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
120	Omereque	Campero	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
121	Independencia	Ayopaya	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
122	Morochata	Ayopaya	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
123	Cocapata	Ayopaya	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
124	Tarata	Esteban Arze	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
125	Anzaldo	Esteban Arze	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
126	Arbieto	Esteban Arze	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
127	Sacabamba	Esteban Arze	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
128	Arani	Arani	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
129	Vacas	Arani	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
130	Arque	Arque	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
131	Tacopaya	Arque	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
132	Capinota	Capinota	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
133	Santiváñez	Capinota	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
134	Sicaya	Capinota	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
135	Cliza	Germán Jordán	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
136	Toco	Germán Jordán	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
137	Tolata	Germán Jordán	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
138	Quillacollo	Quillacollo	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
139	Sipe Sipe	Quillacollo	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
140	Tiquipaya	Quillacollo	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
141	Vinto	Quillacollo	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
142	Colcapirhua	Quillacollo	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
143	Sacaba	Chapare	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
144	Colomi	Chapare	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
145	Villa Tunari	Chapare	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
146	Tapacarí	Tapacarí	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
147	Totora	José Carrasco	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
148	Pojo	José Carrasco	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
149	Pocona	José Carrasco	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
150	Chimoré	José Carrasco	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
151	Puerto Villarroel	José Carrasco	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
152	Entre Ríos	José Carrasco	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
153	Mizque	Mizque	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
154	Vila Vila	Mizque	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
155	Alalay	Mizque	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
156	Punata	Punata	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
157	Villa Rivero	Punata	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
158	San Benito	Punata	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
159	Tacachi	Punata	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
160	Cuchumuela	Punata	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
161	Bolívar	Bolívar	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
162	Tiraque	Tiraque	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
163	Shinahota	Tiraque	Cochabamba	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
164	Oruro	Cercado	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
165	Caracollo	Cercado	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
166	El Choro	Cercado	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
167	Paria	Cercado	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
168	Challapata	Eduardo Abaroa	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
169	Quillacas	Eduardo Abaroa	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
170	Corque	Carangas	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
171	Choquecota	Carangas	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
172	Curahuara de Carangas	Sajama	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
173	Turco	Sajama	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
174	Huachacalla	Litoral de Atacama	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
175	Escara	Litoral de Atacama	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
176	Cruz de Machacamarca	Litoral de Atacama	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
177	Yunguyo de Litoral	Litoral de Atacama	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
178	Esmeralda	Litoral de Atacama	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
179	Poopó	Poopó	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
180	Pazña	Poopó	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
181	Antequera	Poopó	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
182	Huanuni	Pantaleón Dalence	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
183	Machacamarca	Pantaleón Dalence	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
184	Salinas de Garci Mendoza	Ladislao Cabrera	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
185	Pampa Aullagas	Ladislao Cabrera	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
186	Sabaya	Sabaya	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
187	Coipasa	Sabaya	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
188	Chipaya	Sabaya	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
189	Toledo	Saucarí	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
190	Eucaliptus	Tomás Barrón	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
191	Santiago de Andamarca	Sud Carangas	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
192	Belén de Andamarca	Sud Carangas	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
193	Totora	San Pedro de Totora	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
194	Santiago de Huari	Sebastián Pagador	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
195	La Rivera	Mejillones	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
196	Todos Santos	Mejillones	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
197	Carangas	Mejillones	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
198	Huayllamarca	Nor Carangas	Oruro	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
199	Potosí	Tomás Frías	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
200	Tinguipaya	Tomás Frías	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
201	Yocalla	Tomás Frías	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
202	Urmiri	Tomás Frías	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
203	Uncía	Rafael Bustillo	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
204	Chayanta	Rafael Bustillo	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
205	Llallagua	Rafael Bustillo	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
206	Chuquihuta	Rafael Bustillo	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
207	Betanzos	Cornelio Saavedra	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
208	Chaquí	Cornelio Saavedra	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
209	Tacobamba	Cornelio Saavedra	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
210	Colquechaca	Chayanta	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
211	Ravelo	Chayanta	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
212	Pocoata	Chayanta	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
213	Ocurí	Chayanta	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
214	San Pedro de Macha	Chayanta	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
215	San Pedro de Buena Vista	Charcas	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
216	Toro Toro	Charcas	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
217	Cotagaita	Nor Chichas	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
218	Vitichi	Nor Chichas	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
219	Sacaca	Alonso de Ibáñez	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
220	Caripuyo	Alonso de Ibáñez	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
221	Tupiza	Sud Chichas	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
222	Atocha	Sud Chichas	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
223	Colcha K	Nor Lípez	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
224	San Pedro de Quemes	Nor Lípez	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
225	San Pablo de Lípez	Sud Lípez	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
226	Mojinete	Sud Lípez	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
227	San Antonio de Esmoruco	Sud Lípez	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
228	Puna	José María Linares	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
229	Caiza D	José María Linares	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
230	Ckochas	José María Linares	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
231	Uyuni	Antonio Quijarro	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
232	Tomave	Antonio Quijarro	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
233	Porco	Antonio Quijarro	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
234	Arampampa	Bernardino Bilbao	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
235	Acasio	Bernardino Bilbao	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
236	Llica	Daniel Campos	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
237	Tahua	Daniel Campos	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
238	Villazón	Modesto Omiste	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
239	San Agustín	Enrique Baldivieso	Potosí	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
240	Tarija	Cercado	Tarija	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
241	Padcaya	Aniceto Arce	Tarija	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
242	Bermejo	Aniceto Arce	Tarija	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
243	Yacuiba	Gran Chaco	Tarija	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
244	Caraparí	Gran Chaco	Tarija	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
245	Villa Montes	Gran Chaco	Tarija	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
246	Uriondo	José María Avilés	Tarija	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
247	Yunchará	José María Avilés	Tarija	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
248	San Lorenzo	Eustaquio Méndez	Tarija	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
249	El Puente	Eustaquio Méndez	Tarija	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
250	Entre Ríos	Burnet O'Connor	Tarija	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
251	Santa Cruz de la Sierra	Andrés Ibáñez	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
252	Cotoca	Andrés Ibáñez	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
253	Porongo	Andrés Ibáñez	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
254	La Guardia	Andrés Ibáñez	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
255	El Torno	Andrés Ibáñez	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
256	Warnes	Warnes	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
257	Okinawa Uno	Warnes	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
258	San Ignacio de Velasco	Velasco	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
259	San Miguel de Velasco	Velasco	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
260	San Rafael de Velasco	Velasco	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
261	Buena Vista	Ichilo	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
262	San Carlos	Ichilo	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
263	Villa Yapacaní	Ichilo	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
264	San Juan de Yapacaní	Ichilo	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
265	San José de Chiquitos	Chiquitos	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
266	Pailón	Chiquitos	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
267	Roboré	Chiquitos	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
268	Portachuelo	Sara	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
269	Santa Rosa del Sara	Sara	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
270	Colpa Bélgica	Sara	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
271	Lagunillas	Cordillera	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
272	Charagua	Cordillera	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
273	Cabezas	Cordillera	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
274	Cuevo	Cordillera	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
275	Gutiérrez	Cordillera	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
276	Camiri	Cordillera	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
277	Boyuibe	Cordillera	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
278	Vallegrande	Vallegrande	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
279	El Trigal	Vallegrande	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
280	Moro Moro	Vallegrande	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
281	Postrervalle	Vallegrande	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
282	Pucará	Vallegrande	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
283	Samaipata	Florida	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
284	Pampagrande	Florida	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
285	Mairana	Florida	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
286	Quirusillas	Florida	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
287	Montero	Obispo Santistevan	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
288	General Saavedra	Obispo Santistevan	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
289	Mineros	Obispo Santistevan	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
290	Fernández Alonso	Obispo Santistevan	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
291	San Pedro	Obispo Santistevan	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
292	Concepción	Ñuflo de Chaves	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
293	San Javier	Ñuflo de Chaves	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
294	San Julián	Ñuflo de Chaves	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
295	San Ramón	Ñuflo de Chaves	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
296	San Antonio de Lomerío	Ñuflo de Chaves	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
297	Cuatro Cañadas	Ñuflo de Chaves	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
298	San Matías	Ángel Sandóval	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
299	Comarapa	Manuel María Caballero	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
300	Saipina	Manuel María Caballero	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
301	Puerto Suárez	Germán Busch	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
302	Puerto Quijarro	Germán Busch	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
303	El Carmen Rivero Tórrez	Germán Busch	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
304	Ascensión de Guarayos	Guarayos	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
305	Urubichá	Guarayos	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
306	El Puente	Guarayos	Santa Cruz	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
307	Trinidad	Cercado	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
308	San Javier	Cercado	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
309	Riberalta	Vaca Díez	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
310	Guayaramerín	Vaca Díez	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
311	Reyes	General José Ballivián Segurola	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
312	San Borja	General José Ballivián Segurola	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
313	Santa Rosa	General José Ballivián Segurola	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
314	Rurrenabaque	General José Ballivián Segurola	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
315	Santa Ana del Yacuma	Yacuma	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
316	Exaltación	Yacuma	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
317	San Ignacio de Moxos	Moxos	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
318	Loreto	Marbán	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
319	San Andrés	Marbán	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
320	San Joaquín	Mamoré	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
321	San Ramón	Mamoré	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
322	Puerto Siles	Mamoré	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
323	Magdalena	Iténez	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
324	Baures	Iténez	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
325	Huacaraje	Iténez	Beni	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
326	Cobija	Nicolás Suárez	Pando	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
327	Porvenir	Nicolás Suárez	Pando	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
328	Bolpebra	Nicolás Suárez	Pando	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
329	Bella Flor	Nicolás Suárez	Pando	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
330	Puerto Rico	Manuripi	Pando	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
331	San Pedro	Manuripi	Pando	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
332	Filadelfia	Manuripi	Pando	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
333	Puerto Gonzalo Moreno	Madre de Dios	Pando	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
334	San Lorenzo	Madre de Dios	Pando	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
335	Sena	Madre de Dios	Pando	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
336	Santa Rosa del Abuná	Abuná	Pando	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
337	Ingavi	Abuná	Pando	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
338	Nueva Esperanza	General Federico Román	Pando	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
339	Villa Nueva	General Federico Román	Pando	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
340	Santos Mercado	General Federico Román	Pando	0	t	B04889	2026-11-22 17:43:51.88444-04	\N	\N
\.


--
-- TOC entry 4020 (class 0 OID 33290)
-- Dependencies: 235
-- Data for Name: nationalities; Type: TABLE DATA; Schema: core; Owner: ivancho
--

COPY core.nationalities (id, iso, name, country, sort_order, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	BO	Boliviano(a)	Bolivia	1	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
2	PE	Peruano(a)	Perú	2	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
3	AF	Afgano(a)	Afganistán	3	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
4	AL	Albanés(a)	Albania	4	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
5	DE	Alemán(a)	Alemania	5	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
6	AD	Andorrano(a)	Andorra	6	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
7	AO	Angoleño(a)	Angola	7	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
8	AG	Antiguano(a)	Antigua y Barbuda	8	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
9	SA	Saudí	Arabia Saudita	9	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
10	DZ	Argelino(a)	Argelia	10	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
11	AR	Argentino(a)	Argentina	11	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
12	AM	Armenio(a)	Armenia	12	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
13	AU	Australiano(a)	Australia	13	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
14	AT	Austriaco(a)	Austria	14	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
15	AZ	Azerbaiyano(a)	Azerbaiyán	15	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
16	BS	Bahameño(a)	Bahamas	16	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
17	BD	Bangladesí	Bangladés	17	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
18	BB	Barbadense	Barbados	18	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
19	BH	Bareiní	Baréin	19	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
20	BE	Belga	Bélgica	20	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
21	BZ	Beliceño(a)	Belice	21	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
22	BJ	Beninés(a)	Benín	22	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
23	BY	Bielorruso(a)	Bielorrusia	23	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
24	MM	Birmano(a)	Birmania (Myanmar)	24	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
25	BA	Bosnio(a)	Bosnia y Herzegovina	25	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
26	BW	Botsuano(a)	Botsuana	26	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
27	BR	Brasileño(a)	Brasil	27	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
28	BN	Bruneano(a)	Brunéi	28	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
29	BG	Búlgaro(a)	Bulgaria	29	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
30	BF	Burkinés(a)	Burkina Faso	30	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
31	BI	Burundés(a)	Burundi	31	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
32	BT	Butanés(a)	Bután	32	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
33	CV	Caboverdiano(a)	Cabo Verde	33	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
34	KH	Camboyano(a)	Camboya	34	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
35	CM	Camerunés(a)	Camerún	35	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
36	CA	Canadiense	Canadá	36	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
37	QA	Catarí	Catar	37	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
38	TD	Chadiano(a)	Chad	38	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
39	CL	Chileno(a)	Chile	39	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
40	CN	Chino(a)	China	40	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
41	CY	Chipriota	Chipre	41	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
42	CO	Colombiano(a)	Colombia	42	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
43	KM	Comorense	Comoras	43	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
44	CG	Congoleño(a)	Congo	44	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
45	CD	Congoleño(a) (RD Congo)	República Democrática del Congo	45	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
46	KP	Norcoreano(a)	Corea del Norte	46	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
47	KR	Surcoreano(a)	Corea del Sur	47	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
48	CI	Marfileño(a)	Costa de Marfil	48	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
49	CR	Costarricense	Costa Rica	49	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
50	HR	Croata	Croacia	50	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
51	CU	Cubano(a)	Cuba	51	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
52	DK	Danés(a)	Dinamarca	52	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
53	DM	Dominiqués(a)	Dominica	53	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
54	EC	Ecuatoriano(a)	Ecuador	54	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
55	EG	Egipcio(a)	Egipto	55	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
56	SV	Salvadoreño(a)	El Salvador	56	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
57	AE	Emiratí	Emiratos Árabes Unidos	57	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
58	ER	Eritreo(a)	Eritrea	58	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
59	SK	Eslovaco(a)	Eslovaquia	59	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
60	SI	Esloveno(a)	Eslovenia	60	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
61	ES	Español(a)	España	61	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
62	US	Estadounidense	Estados Unidos	62	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
63	EE	Estonio(a)	Estonia	63	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
64	SZ	Suazi	Esuatini	64	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
65	ET	Etíope	Etiopía	65	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
66	PH	Filipino(a)	Filipinas	66	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
67	FI	Finlandés(a)	Finlandia	67	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
68	FJ	Fiyiano(a)	Fiyi	68	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
69	FR	Francés(a)	Francia	69	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
70	GA	Gabonés(a)	Gabón	70	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
71	GM	Gambiano(a)	Gambia	71	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
72	GE	Georgiano(a)	Georgia	72	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
73	GH	Ghanés(a)	Ghana	73	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
74	GD	Granadino(a)	Granada	74	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
75	GR	Griego(a)	Grecia	75	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
76	GT	Guatemalteco(a)	Guatemala	76	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
77	GN	Guineano(a)	Guinea	77	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
78	GW	Bisauguineano(a)	Guinea-Bisáu	78	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
79	GQ	Ecuatoguineano(a)	Guinea Ecuatorial	79	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
80	GY	Guyanés(a)	Guyana	80	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
81	HT	Haitiano(a)	Haití	81	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
82	HN	Hondureño(a)	Honduras	82	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
83	HU	Húngaro(a)	Hungría	83	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
84	IN	Indio(a)	India	84	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
85	ID	Indonesio(a)	Indonesia	85	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
86	IQ	Iraquí	Irak	86	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
87	IR	Iraní	Irán	87	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
88	IE	Irlandés(a)	Irlanda	88	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
89	IS	Islandés(a)	Islandia	89	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
90	MH	Marshalés(a)	Islas Marshall	90	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
91	SB	Salomonense	Islas Salomón	91	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
92	IL	Israelí	Israel	92	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
93	IT	Italiano(a)	Italia	93	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
94	JM	Jamaiquino(a)	Jamaica	94	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
95	JP	Japonés(a)	Japón	95	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
96	JO	Jordano(a)	Jordania	96	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
97	KZ	Kazajo(a)	Kazajistán	97	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
98	KE	Keniano(a)	Kenia	98	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
99	KG	Kirguís	Kirguistán	99	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
100	KI	Kiribatiano(a)	Kiribati	100	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
101	KW	Kuwaití	Kuwait	101	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
102	LA	Laosiano(a)	Laos	102	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
103	LS	Lesotense	Lesoto	103	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
104	LV	Letón(a)	Letonia	104	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
105	LB	Libanés(a)	Líbano	105	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
106	LR	Liberiano(a)	Liberia	106	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
107	LY	Libio(a)	Libia	107	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
108	LI	Liechtensteiniano(a)	Liechtenstein	108	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
109	LT	Lituano(a)	Lituania	109	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
110	LU	Luxemburgués(a)	Luxemburgo	110	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
111	MK	Macedonio(a)	Macedonia del Norte	111	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
112	MG	Malgache	Madagascar	112	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
113	MY	Malasio(a)	Malasia	113	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
114	MW	Malauí	Malaui	114	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
115	MV	Maldivo(a)	Maldivas	115	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
116	ML	Maliense	Malí	116	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
117	MT	Maltés(a)	Malta	117	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
118	MA	Marroquí	Marruecos	118	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
119	MU	Mauriciano(a)	Mauricio	119	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
120	MR	Mauritano(a)	Mauritania	120	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
121	MX	Mexicano(a)	México	121	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
122	FM	Micronesio(a)	Micronesia	122	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
123	MD	Moldavo(a)	Moldavia	123	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
124	MC	Monegasco(a)	Mónaco	124	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
125	MN	Mongol(a)	Mongolia	125	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
126	ME	Montenegrino(a)	Montenegro	126	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
127	MZ	Mozambiqueño(a)	Mozambique	127	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
128	NA	Namibio(a)	Namibia	128	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
129	NR	Nauruano(a)	Nauru	129	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
130	NP	Nepalí	Nepal	130	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
131	NI	Nicaragüense	Nicaragua	131	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
132	NE	Nigerino(a)	Níger	132	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
133	NG	Nigeriano(a)	Nigeria	133	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
134	NO	Noruego(a)	Noruega	134	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
135	NZ	Neozelandés(a)	Nueva Zelanda	135	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
136	OM	Omaní	Omán	136	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
137	NL	Neerlandés(a)	Países Bajos	137	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
138	PK	Pakistaní	Pakistán	138	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
139	PW	Palauano(a)	Palaos	139	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
140	PS	Palestino(a)	Palestina	140	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
141	PA	Panameño(a)	Panamá	141	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
142	PG	Papú	Papúa Nueva Guinea	142	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
143	PY	Paraguayo(a)	Paraguay	143	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
144	PL	Polaco(a)	Polonia	144	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
145	PT	Portugués(a)	Portugal	145	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
146	PR	Puertorriqueño(a)	Puerto Rico	146	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
147	GB	Británico(a)	Reino Unido	147	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
148	CF	Centroafricano(a)	República Centroafricana	148	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
149	CZ	Checo(a)	República Checa	149	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
150	DO	Dominicano(a)	República Dominicana	150	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
151	RW	Ruandés(a)	Ruanda	151	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
152	RO	Rumano(a)	Rumania	152	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
153	RU	Ruso(a)	Rusia	153	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
154	WS	Samoano(a)	Samoa	154	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
155	KN	Sancristobaleño(a)	San Cristóbal y Nieves	155	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
156	SM	Sanmarinense	San Marino	156	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
157	VC	Sanvicentino(a)	San Vicente y las Granadinas	157	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
158	LC	Santalucense	Santa Lucía	158	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
159	VA	Vaticano(a)	Santa Sede (Vaticano)	159	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
160	ST	Santotomense	Santo Tomé y Príncipe	160	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
161	SN	Senegalés(a)	Senegal	161	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
162	RS	Serbio(a)	Serbia	162	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
163	SC	Seychellense	Seychelles	163	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
164	SL	Sierraleonés(a)	Sierra Leona	164	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
165	SG	Singapurense	Singapur	165	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
166	SY	Sirio(a)	Siria	166	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
167	SO	Somalí	Somalia	167	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
168	LK	Ceilanés(a)	Sri Lanka	168	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
169	ZA	Sudafricano(a)	Sudáfrica	169	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
170	SD	Sudanés(a)	Sudán	170	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
171	SS	Sursudanés(a)	Sudán del Sur	171	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
172	SE	Sueco(a)	Suecia	172	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
173	CH	Suizo(a)	Suiza	173	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
174	SR	Surinamés(a)	Surinam	174	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
175	TH	Tailandés(a)	Tailandia	175	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
176	TW	Taiwanés(a)	Taiwán	176	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
177	TZ	Tanzano(a)	Tanzania	177	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
178	TJ	Tayiko(a)	Tayikistán	178	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
179	TL	Timorense	Timor Oriental	179	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
180	TG	Togolés(a)	Togo	180	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
181	TO	Tongano(a)	Tonga	181	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
182	TT	Trinitense	Trinidad y Tobago	182	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
183	TN	Tunecino(a)	Túnez	183	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
184	TM	Turcomano(a)	Turkmenistán	184	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
185	TR	Turco(a)	Turquía	185	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
186	TV	Tuvaluano(a)	Tuvalu	186	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
187	UA	Ucraniano(a)	Ucrania	187	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
188	UG	Ugandés(a)	Uganda	188	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
189	UY	Uruguayo(a)	Uruguay	189	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
190	UZ	Uzbeko(a)	Uzbekistán	190	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
191	VU	Vanuatuense	Vanuatu	191	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
192	VE	Venezolano(a)	Venezuela	192	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
193	VN	Vietnamita	Vietnam	193	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
194	YE	Yemení	Yemen	194	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
195	DJ	Yibutiano(a)	Yibuti	195	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
196	ZM	Zambiano(a)	Zambia	196	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
197	ZW	Zimbabuense	Zimbabue	197	t	B04889	2026-11-22 17:42:06.245312-04	\N	\N
\.


--
-- TOC entry 4022 (class 0 OID 33316)
-- Dependencies: 237
-- Data for Name: occupations; Type: TABLE DATA; Schema: core; Owner: ivancho
--

COPY core.occupations (id, code, type, name, profession, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	MIL	Ocupación	Militar	Ciencias Militares	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
2	POL	Ocupación	Policía	Ciencias Policiales	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
3	GER	Ocupación	Gerente(a)	Administración de Empresas	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
4	EMP	Ocupación	Empresario(a)	Administración de Empresas	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
5	SPU	Ocupación	Servidor(a) Público(a) Jerárquico(a)	Gestión Pública	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
6	ABG	Ocupación	Abogado(a)	Derecho	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
7	NOT	Ocupación	Notario(a) de Fe Pública	Derecho	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
8	MED	Ocupación	Médico(a) Cirujano(a)	Medicina	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
9	ODO	Ocupación	Odontólogo(a)	Odontología	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
10	ENF	Ocupación	Licenciado(a) en Enfermería	Enfermería	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
11	BQF	Ocupación	Bioquímico(a) Farmacéutico(a)	Bioquímica y Farmacia	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
12	NUT	Ocupación	Nutricionista	Nutrición y Dietética	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
13	FIS	Ocupación	Fisioterapeuta	Fisioterapia y Kinesiología	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
14	PSI	Ocupación	Psicólogo(a)	Psicología	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
15	VET	Ocupación	Médico(a) Veterinario(a)	Medicina Veterinaria y Zootecnia	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
16	ARQ	Ocupación	Arquitecto(a)	Arquitectura	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
17	ICV	Ocupación	Ingeniero(a) Civil	Ingeniería Civil	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
18	ICO	Ocupación	Ingeniero(a) Comercial	Ingeniería Comercial	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
19	ISI	Ocupación	Ingeniero(a) de Sistemas	Ingeniería de Sistemas	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
20	IIN	Ocupación	Ingeniero(a) Industrial	Ingeniería Industrial	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
21	IEL	Ocupación	Ingeniero(a) Eléctrico(a)	Ingeniería Eléctrica	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
22	IET	Ocupación	Ingeniero(a) Electrónico(a)	Ingeniería Electrónica	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
23	IME	Ocupación	Ingeniero(a) Mecánico(a)	Ingeniería Mecánica	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
24	IPE	Ocupación	Ingeniero(a) Petrolero(a)	Ingeniería Petrolera	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
25	IQU	Ocupación	Ingeniero(a) Químico(a)	Ingeniería Química	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
26	IAG	Ocupación	Ingeniero(a) Agrónomo(a)	Ingeniería Agronómica	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
27	IAM	Ocupación	Ingeniero(a) Ambiental	Ingeniería Ambiental	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
28	IMI	Ocupación	Ingeniero(a) de Minas	Ingeniería de Minas	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
29	IFI	Ocupación	Ingeniero(a) Financiero(a)	Ingeniería Financiera	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
30	ITE	Ocupación	Ingeniero(a) en Telecomunicaciones	Ingeniería en Telecomunicaciones	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
31	GEO	Ocupación	Geólogo(a)	Geología	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
32	AUD	Ocupación	Auditor(a)	Auditoría y Contaduría Pública	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
33	ECO	Ocupación	Economista	Economía	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
34	ADE	Ocupación	Administrador(a) de Empresas	Administración de Empresas	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
35	LCI	Ocupación	Licenciado(a) en Comercio Internacional	Comercio Internacional	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
36	MKT	Ocupación	Profesional en Marketing	Marketing y Publicidad	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
37	MAE	Ocupación	Maestro(a)	Ciencias de la Educación	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
38	DOC	Ocupación	Docente Universitario(a)	Educación Superior	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
39	CSL	Ocupación	Comunicador(a) Social	Comunicación Social	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
40	PER	Ocupación	Periodista	Periodismo	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
41	SCL	Ocupación	Sociólogo(a)	Sociología	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
42	TSO	Ocupación	Trabajador(a) Social	Trabajo Social	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
43	ANT	Ocupación	Antropólogo(a)	Antropología	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
44	BIO	Ocupación	Biólogo(a)	Biología	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
45	QUI	Ocupación	Químico(a)	Ciencias Químicas	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
46	FSC	Ocupación	Físico(a)	Física	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
47	MAT	Ocupación	Matemático(a)	Matemática	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
48	ESD	Ocupación	Estadístico(a)	Estadística	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
49	DES	Ocupación	Desarrollador(a) de Software	Ingeniería Informática	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
50	INF	Ocupación	Informático(a)	Informática	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
51	DGR	Ocupación	Diseñador(a) Gráfico(a)	Diseño Gráfico	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
52	DIN	Ocupación	Diseñador(a) de Interiores	Diseño de Interiores	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
53	TUR	Ocupación	Licenciado(a) en Turismo	Turismo	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
54	TRA	Ocupación	Traductor(a)	Lingüística e Idiomas	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
55	MUS	Ocupación	Músico(a)	Música	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
56	ART	Ocupación	Artista Plástico(a)	Artes Plásticas	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
57	ACT	Ocupación	Actor o Actriz	Artes Escénicas	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
58	REL	Ocupación	Religioso(a)	Teología	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
59	AEN	Ocupación	Auxiliar de Enfermería	Enfermería (nivel técnico)	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
60	TLB	Ocupación	Técnico(a) de Laboratorio	Laboratorio Clínico	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
61	TRX	Ocupación	Técnico(a) en Radiología	Radiología	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
62	CGE	Ocupación	Contador(a) General	Contaduría General	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
63	TSI	Ocupación	Técnico(a) en Sistemas	Sistemas Informáticos	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
64	TMA	Ocupación	Técnico(a) Mecánico(a) Automotriz	Mecánica Automotriz	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
65	TEL	Ocupación	Técnico(a) Electricista	Electricidad Industrial	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
66	TAG	Ocupación	Técnico(a) Agropecuario(a)	Agropecuaria	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
67	TOP	Ocupación	Topógrafo(a)	Topografía	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
68	DTE	Ocupación	Dibujante Técnico(a)	Dibujo Técnico	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
69	SEC	Ocupación	Secretario(a) Ejecutivo(a)	Secretariado Ejecutivo	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
70	ASE	Ocupación	Agente de Seguros	Seguros	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
71	CBR	Ocupación	Corredor(a) de Bienes Raíces	Negocios Inmobiliarios	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
72	VME	Ocupación	Visitador(a) Médico(a)	Ventas Farmacéuticas	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
73	CHF	Ocupación	Chef	Gastronomía	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
74	ENT	Ocupación	Entrenador(a) Deportivo(a)	Educación Física y Deportes	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
75	DPR	Ocupación	Deportista Profesional	Deporte	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
76	AAD	Ocupación	Auxiliar Administrativo(a)	Administración	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
77	CAJ	Ocupación	Cajero(a)	Operaciones de Caja	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
78	RCP	Ocupación	Recepcionista	Atención al Cliente	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
79	ACO	Ocupación	Asistente Contable	Contabilidad	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
80	OCC	Ocupación	Operador(a) de Call Center	Atención al Cliente	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
81	EBA	Ocupación	Empleado(a) Bancario(a)	Banca y Finanzas	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
82	CMR	Ocupación	Comerciante	Comercio	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
83	VEN	Ocupación	Vendedor(a)	Ventas	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
84	PEL	Ocupación	Peluquero(a) o Estilista	Peluquería y Estética	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
85	COS	Ocupación	Cosmetólogo(a)	Cosmetología	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
86	COC	Ocupación	Cocinero(a)	Cocina	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
87	MES	Ocupación	Mesero(a)	Atención en Restaurantes	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
88	GSE	Ocupación	Guardia de Seguridad	Seguridad Privada	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
89	CUI	Ocupación	Cuidador(a) de Personas	Cuidado de Personas	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
90	THO	Ocupación	Trabajador(a) del Hogar	Trabajo del Hogar	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
91	GTU	Ocupación	Guía de Turismo	Guiaje Turístico	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
92	BOM	Ocupación	Bombero(a)	Prevención y Rescate	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
93	AGR	Ocupación	Agricultor(a)	Agricultura	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
94	GAN	Ocupación	Ganadero(a)	Ganadería	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
95	AVI	Ocupación	Avicultor(a)	Avicultura	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
96	PES	Ocupación	Pescador(a)	Pesca	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
97	ALB	Ocupación	Albañil	Albañilería	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
98	CAR	Ocupación	Carpintero(a)	Carpintería	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
99	ELE	Ocupación	Electricista	Electricidad	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
100	PLO	Ocupación	Plomero(a)	Plomería	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
101	MEC	Ocupación	Mecánico(a)	Mecánica	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
102	SOL	Ocupación	Soldador(a)	Soldadura	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
103	PIN	Ocupación	Pintor(a) de Obra	Pintura de Construcción	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
104	CST	Ocupación	Costurero(a) o Sastre	Confección Textil	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
105	PAN	Ocupación	Panadero(a)	Panadería	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
106	JOY	Ocupación	Joyero(a)	Joyería	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
107	ARS	Ocupación	Artesano(a)	Artesanía	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
108	ZAP	Ocupación	Zapatero(a)	Zapatería	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
109	TEJ	Ocupación	Tejedor(a)	Tejido	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
110	MIN	Ocupación	Minero(a)	Minería	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
111	CHO	Ocupación	Chofer o Conductor(a)	Conducción de Vehículos	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
112	TRP	Ocupación	Transportista	Transporte	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
113	OMP	Ocupación	Operador(a) de Maquinaria Pesada	Operación de Maquinaria Pesada	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
114	OFA	Ocupación	Operario(a) de Fábrica	Producción Industrial	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
115	LIM	Ocupación	Trabajador(a) de Limpieza	Limpieza	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
116	JOR	Ocupación	Jornalero(a)	Trabajo Agrícola Eventual	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
117	AYC	Ocupación	Ayudante de Construcción	Construcción	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
118	CRG	Ocupación	Cargador(a)	Carga y Descarga	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
119	REP	Ocupación	Repartidor(a)	Reparto	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
120	VAM	Ocupación	Vendedor(a) Ambulante	Comercio Ambulante	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
121	CON	Ocupación	Portero(a) o Conserje	Conserjería	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
122	AMC	Condición Laboral	Ama(o) de Casa	\N	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
123	EST	Condición Laboral	Estudiante	\N	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
124	JUB	Condición Laboral	Jubilado(a)	\N	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
125	REN	Condición Laboral	Rentista	\N	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
126	DSP	Condición Laboral	Desempleado(a)	\N	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
127	SNO	Condición Laboral	Sin Ocupación (menor de edad)	\N	t	B04889	2026-11-22 17:34:26.749542-04	\N	\N
\.


--
-- TOC entry 4029 (class 0 OID 33401)
-- Dependencies: 244
-- Data for Name: people; Type: TABLE DATA; Schema: core; Owner: ivancho
--

COPY core.people (id, document_type, document_number, document_complement, document_extension, document_hash, names, paternal_lastname, maternal_lastname, birthdate, gender, nationality_id, address, cellphone, email, city_id, marital_status, occupation_id, economic_activity, monthly_income_range, is_active, created_by, created_at, updated_by, updated_at, birth_place) FROM stdin;
01a20da5-de54-74f8-ba98-b8e45a84e8db	CI	\\xe34abd311425e405be1530036cf1859b26a8f75737070f45504277a0bf2d392d72d126	\N	LP	\\x8da8cca80327958322b9eab61654a2694e23a590b8bec298ae4c4f7ca2866259	\\x8eebc0c56bbf86df5e1a5dff7eb112539362d376cbd491738addfe745bd0b07ce78c07ac97c5e5dc48	\\x5f2d3702956c65d331e669e0a0fe9819dc74c14e7354bdea3529ae97a420b3964e52	\\xe0527988b41acfa8b196e49af51f2e2a8073ce87123e761dfda48c1743aa077788	\\xe556743fa671bc688ae4dc48bd7ef6b657ca916c5494422e41645f71d665f72546bb60bce5d8	Masculino	1	\\x9c5a67fa581e00bd05fab6a47866bae7e5576dac20502be767dab1161dd2b3b70fce94a302c347b3f90e6b0090478f7e8fb331	\\xb34b1db6e332e4d69104f0474e70d3d4a271e6318c65325516bba70d3918fb83525821c7	\\x16e9578819de0ff8a19215346e3be4e2cb6f25a02807b5d46aa1f405842c737349d176d9ffdbeff6373ee83390a45f565d2606bea13a395599f7	30	S	6	\N	\N	t	check-web	2026-11-24 09:01:44.53679-04	\N	\N	\\x236d4c1d95f682cf5ff10c376db0dec3085153113c511d687a35cfc751b0139f254184ab93ba1f41574824
01a20e20-3e01-71d6-a8dd-301bb81d639b	CI	\\xc4eef4dde706073bdf087c32d9715e2ed0e70bfba053402b4efd61296a3f0a786608f9	\N	\N	\\x3754c8274b6d1baab04e042c2f501165a122bbeeb83a08e62c360340f1247252	\\x5385653eaf591fdc455927bd88bca84778f9d36d313a8e84968350c37a768fce4f5a062a5fd4bbb58a	\\x507daa3b18c591cbd6e9f704eadef44445548e189173d95d36d07a50a97ddabb9766	\\x36f1dad40be213adf3a3f3a4a1a2a44e9d36bf90768b3baabfa50df63cdea9cfa1	\\x962998d38c344228062749c4b3a37359a479b6d4f3d621f3b655edbe71d22b3b9d5b3ec8a62b	Femenino	2	\\x75b79187359ac2e8eaaaf8732e4e6e055e2ec44db0fce643293ccfce3832c942d7877e2fc2abea0687e93dbb14ff59063e7c298a5950307c510fe2dbf1c0b165	\\xb1d9aa6d890fc9ee7419c1eb21467e0958d5fd439540f80e677a0a4da62c7250e1b0d329	\\xd93e1b0bae49ed95f79fd06553419a705ecc16a10131767549a5046705e4fad1b4785e2c96df3bdfeb4ea14d82e448458d8aa8dc3505bacfa5c84ec2	35	S	6	\N	\N	t	check-web	2026-11-24 11:15:24.376697-04	check-web	2026-11-30 22:28:58.58015-04	\\x2521ca4e272cc77cb5a1091f8d87e182a3256b0887bb3dc0f9acfd3ae4e74d133d4d5f1615c73e83ea28f1dbdbeac4fc5b5b8c3e38a7d6202dccef55da3226ef25442fc4466ca91f34490248
01a22a4e-b2e7-78ab-9445-5a548cc19566	CE	\\xf630a6c03177051e4c0609fb754bc7f3201a67e9615b24f6dec81e54e45b26b7b71869	\N	\N	\\xc74d86481711a619f2b5ae6b84b0f6280b9b6a50fd64ba7a76aeb0f75dd511b8	\\x935c25c90c8ce30cacb0bf4aa1492dbae7ef10146c3eab7b2568db73ddd66cee76a0b23dceabad42	\\xf1583764caa3c19f2c650570b45c71610bdf6d396db8c4a5651abaabe4d66735cfded10f7b	\\x0a27a0fb497eca0e6fc4f714f208ff90f5e23287c408f1cdb2e973d8587ba78a552d02d3	\\xb0e6e2ccccfbc314f5694b8a37a4b0cd82b4c9b16d1b097eba014762f1f06f72009984d76ded	Femenino	1	\\xa29174133eb4b8518ea093f3a490ed3b28344c4a837bdf273cf0952f1d62aa9915d1aae77ddcc6b80f4575db4712c084006f50ff9572b6f7677695805717aeff	\\xcc245fc5c11f986901c64c61911f6d8d38bba523c1b5c2a5496e8092454947a194bc4ddf	\\x02e5f3f63783ae3ae1c43ff363b2abb2e4297dd126105d45be1dccbc7c7370ab8e674d6d66dec8ea66001169e4ac128e516662b3855689e1ab2afa5a	235	C	6	\N	\N	t	check-web	2026-11-29 22:35:30.995134-04	check-web	2026-11-30 22:49:31.102804-04	\\x6d980d8d8f0fbd2108902a571fee4027189c3b21b9f11f63b6aacc70da33a227cbd6be5b6da0dd9c82fab3b7cc96ca0542b6fa654ba185249d48f88c740bc1a739a34cbc5d5108c0713f487d
01a21062-dcb8-7a47-a1bd-ab3203aec653	CI	\\x7c80e39f7f214079761cd1ff57ca295fa3a9b52d64db83658d892856d805db565a4173	\N	\N	\\x21ed9c91807e9aa722937f6fc9c391611c4edc72f6ce670d8ebb2f15c9a4d0fc	\\x4de707a898432378d2f9564824781da59c18914bae4ded9a8a54d92543b4e74e0d	\\x2b652b330e1e718e3134730df0b5d8fe979b96e9197cd3e498c815745463029ab5	\\x72dd74eb010fd34bdbef90d820d652071992859f50b43e53a83bbd55e208301586	\\x5de156110d98639cae9af7073e18acd0ce8ae4cf00ebefd4b25abc8abd44c96f30ffccee65c8	Femenino	1	\\x9835d6afb0e3ba16c942c9830c409387cdfe0e1f3c2c1d9ad383564d4dddd74819af1d	\\x07b6b5e3416ef6f9eb1e6e04c7ce97763a42bbe8610be63f2dd7160688de0108d3879a64	\\xfcd1dd0d7f965fa11e5d54643d41ba9e6295ad4489ef66bb5bdcc8c1846f6d8c0684696e1b5d5a27c4139ee1	235	C	6	\N	\N	t	check-web	2026-11-24 21:47:24.250486-04	check-web	2026-11-24 21:55:52.946176-04	\\x2eb6bb4d79484596763997499bbc9bc8b30001c4b0ac6bd82b137b67aa7cb525bbd7
01a2106f-0c25-7651-b181-3723b1057552	CI	\\xd2688323b04294b49ec5aaeb4f777815cef47def02952c4741acdae56cbf33e7936b94	\N	\N	\\x0a0cd6ed936aeed23cd269843699694faad73559331c75fabfc4d4eac4ab6724	\\x12a441f2c1011f5a6692a1a9e827be1924f471a14d6c812aad071bd39b80f8bfd6cbfe5b49779a	\\xa6cb7043020b6f7bed786cc3eb5896a295f80dec7dd9e7b2d6944838b0c659ff58742e	\\x942e99dda15901b337fb7c22192bba12d39df7ce00ac4dddff7f5a4e7b5acb4e7c4e5e88	\\x4354fc9e461e6e5cf068c2cb42de81c1b650aa88855d52f7bfa9bc66b027ef71d8aa1251e566	Masculino	1	\\x88eb540c4f34d2b85eb647728e6b4f9c0ce0f3f1514ef63b1a556cda0a559251685ef8ef8bbbdfb26a985226e3e808115446cacb2d9a66dcfed9d0347740a66269	\\x76e29bbea98430b313f030fe4f6e66ec4f1b16943aea411e6d6ffc36d91e1721a6923586	\\xe122afb948d60e2d81fbbb1a41b6241f643a6bdda56455e3f1dc365f9f41e54829de889baa4e1b5b69336591afb1585fd749592b2c7431809422	35	S	57	\N	\N	t	check-web	2026-11-24 22:00:42.830274-04	\N	\N	\\x189fe8d1b0f2cd70b956bc08d9b947fbc0db006abbf4a256aa7d2e5eb08a57b99ab536a5130fc9370c35ca8f0925be554275dd82090a6ca7b9e040da53908d7f9cd1e19bcb277c91
\.


--
-- TOC entry 4028 (class 0 OID 33383)
-- Dependencies: 243
-- Data for Name: relationships; Type: TABLE DATA; Schema: core; Owner: ivancho
--

COPY core.relationships (id, code, name, is_unique, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	PA	Padre	t	t	B04889	2026-11-24 08:28:43.909053-04	\N	\N
2	MA	Madre	t	t	B04889	2026-11-24 08:28:43.909053-04	\N	\N
3	HI	Hijo(a)	f	t	B04889	2026-11-24 08:28:43.909053-04	\N	\N
4	HE	Hermano(a)	f	t	B04889	2026-11-24 08:28:43.909053-04	\N	\N
5	TI	Tío(a)	f	t	B04889	2026-11-24 08:28:43.909053-04	\N	\N
6	SO	Sobrino(a)	f	t	B04889	2026-11-24 08:28:43.909053-04	\N	\N
7	CO	Cónyuge	t	t	B04889	2026-11-24 08:39:45.294406-04	\N	\N
\.


--
-- TOC entry 4033 (class 0 OID 33493)
-- Dependencies: 248
-- Data for Name: screening_exceptions; Type: TABLE DATA; Schema: core; Owner: ivancho
--

COPY core.screening_exceptions (id, person_id, provider, reason, approved_by, valid_from, valid_until, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
\.


--
-- TOC entry 4079 (class 0 OID 34250)
-- Dependencies: 294
-- Data for Name: survey_responses; Type: TABLE DATA; Schema: feedback; Owner: ivancho
--

COPY feedback.survey_responses (id, contract_id, type, score, comment, created_by, created_at) FROM stdin;
2	01a21069-ab05-7709-9cf8-51e0b74387ed	FacilidadCompra	10	\N	check-web	2026-11-24 21:54:50.528399-04
3	01a2106a-9d9c-7d87-9f9c-0a47aa1db24d	FacilidadCompra	10	\N	check-web	2026-11-24 21:55:52.520273-04
4	01a2106a-9ff1-727f-99a8-cd96b402b8be	FacilidadCompra	10	\N	check-web	2026-11-24 21:55:53.112404-04
5	01a2106f-0c1f-7416-b234-a46063d2d6dd	FacilidadCompra	10	\N	check-web	2026-11-24 22:01:33.393479-04
\.


--
-- TOC entry 4047 (class 0 OID 33679)
-- Dependencies: 262
-- Data for Name: assistances; Type: TABLE DATA; Schema: offer; Owner: ivancho
--

COPY offer.assistances (id, plan_id, name, service, description, waiting_period, sort_order, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
\.


--
-- TOC entry 4043 (class 0 OID 33619)
-- Dependencies: 258
-- Data for Name: contract_field_definitions; Type: TABLE DATA; Schema: offer; Owner: ivancho
--

COPY offer.contract_field_definitions (id, product_id, code, data_type, is_required, sort_order, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
\.


--
-- TOC entry 4045 (class 0 OID 33648)
-- Dependencies: 260
-- Data for Name: coverages; Type: TABLE DATA; Schema: offer; Owner: ivancho
--

COPY offer.coverages (id, plan_id, name, type, insured_amount, currency, description, waiting_period, sort_order, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	3	Gastos médicos por accidente	Principal	1400.00	BOB	Cobertura en caso de gastos hospitalarios por accidente bajo el seguro suscrito.	0	0	t	B04889	2026-11-22 20:02:53.661963-04	\N	\N
2	3	Muerte accidental	Principal	7000.00	BOB	Cobertura en caso de muerte por accidente bajo el seguro suscrito.	0	0	t	B04889	2026-11-22 20:02:53.661963-04	\N	\N
3	4	Gastos médicos por accidente	Principal	1800.00	BOB	Cobertura en caso de gastos hospitalarios por accidente bajo el seguro suscrito.	0	0	t	B04889	2026-11-22 20:02:53.661963-04	\N	\N
4	4	Muerte accidental	Principal	9000.00	BOB	Cobertura en caso de muerte por accidente bajo el seguro suscrito.	0	0	t	B04889	2026-11-22 20:02:53.661963-04	\N	\N
5	5	Gastos médicos por accidente	Principal	7000.00	BOB	Cobertura en caso de gastos hospitalarios por accidente bajo el seguro suscrito.	0	0	t	B04889	2026-11-22 20:02:53.661963-04	\N	\N
6	5	Muerte accidental	Principal	35000.00	BOB	Cobertura en caso de muerte por accidente bajo el seguro suscrito.	0	0	t	B04889	2026-11-22 20:02:53.661963-04	\N	\N
7	6	Gastos médicos por accidente	Principal	14000.00	BOB	Cobertura en caso de gastos hospitalarios por accidente bajo el seguro suscrito.	0	0	t	B04889	2026-11-22 20:02:53.661963-04	\N	\N
8	6	Muerte accidental	Principal	70000.00	BOB	Cobertura en caso de muerte por accidente bajo el seguro suscrito.	0	0	t	B04889	2026-11-22 20:02:53.661963-04	\N	\N
9	7	Gastos médicos por accidente	Principal	1000.00	BOB	Cobertura en caso de gastos hospitalarios por accidente bajo el seguro suscrito.	0	1	t	B04889	2026-11-29 23:15:31.694226-04	\N	\N
10	7	Muerte accidental	Principal	1000.00	BOB	Cobertura en caso de gastos hospitalarios por accidente bajo el seguro suscrito.	0	1	t	B04889	2026-11-29 23:15:31.694226-04	\N	\N
11	7	Gastos por sepelio	Principal	1000.00	BOB	Cobertura en caso de gastos hospitalarios por accidente bajo el seguro suscrito.	0	1	t	B04889	2026-11-29 23:15:31.694226-04	\N	\N
12	8	Gastos médicos por accidente	Principal	1000.00	BOB	Cobertura en caso de gastos hospitalarios por accidente bajo el seguro suscrito.	0	1	t	B04889	2026-11-29 23:15:48.910169-04	\N	\N
13	8	Muerte accidental	Principal	1000.00	BOB	Cobertura en caso de gastos hospitalarios por accidente bajo el seguro suscrito.	0	1	t	B04889	2026-11-29 23:15:48.910169-04	\N	\N
14	8	Gastos por sepelio	Principal	1000.00	BOB	Cobertura en caso de gastos hospitalarios por accidente bajo el seguro suscrito.	0	1	t	B04889	2026-11-29 23:15:48.910169-04	\N	\N
15	9	Muerte accidental	Principal	70000.00	BOB	Cobertura en caso de gastos hospitalarios por accidente bajo el seguro suscrito.	0	1	t	B04889	2026-11-29 23:16:28.942299-04	\N	\N
\.


--
-- TOC entry 4049 (class 0 OID 33707)
-- Dependencies: 264
-- Data for Name: exclusions; Type: TABLE DATA; Schema: offer; Owner: ivancho
--

COPY offer.exclusions (id, plan_id, description, sort_order, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
\.


--
-- TOC entry 4051 (class 0 OID 33731)
-- Dependencies: 266
-- Data for Name: faqs; Type: TABLE DATA; Schema: offer; Owner: ivancho
--

COPY offer.faqs (id, product_id, question, answer, sort_order, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	\N	¿Dónde puedo revisar las coberturas y condiciones de mi seguro?	En los términos y condiciones que aparecen en tu proceso de compra en la página web. Adicionalmente, una vez compres tu seguro, todos los documentos, incluyendo los términos y condiciones, se te enviarán inmediatamente al correo electrónico que nos proporciones.	1	t	B04889	2026-11-22 18:30:37.839772-04	\N	\N
2	\N	¿Compré mi seguro pero no me llegó ningún documento, ¿Con quién me puedo comunicar?	En caso de tener algún problema con tu documentación puedes comunicarte directamente con nosotros a través del número +591 7888909.	2	t	B04889	2026-11-22 18:30:37.839772-04	\N	\N
3	\N	¿Quién respalda que la compañía va a cumplir con la indemnización a mis beneficiarios?	Check forma parte de Crediseguro S.A., por esta razón contamos con el respaldo del grupo Credicorp y Pacífico Seguros Perú. Crediseguro está regulado por la Autoridad de Fiscalización y Control de Pensiones y seguros (APS).	3	t	B04889	2026-11-22 18:30:37.839772-04	\N	\N
4	1	¿Cuáles son las coberturas y exclusiones?	Las coberturas y exclusiones están disponibles en Términos y Condiciones, al cual puedes acceder presionando el enlace correspondiente.	1	t	B04889	2026-11-22 20:12:39.007812-04	\N	\N
5	1	Si tengo un accidente o emergencia, ¿Qué tengo que hacer?	Dirígete a la clínica de tu preferencia y solicita la emisión de las facturas a nombre de Crediseguro S.A. Seguros Personales NIT 191310020.|Reporta el accidente contactándote con el número +591 7888909 indicando que quieres reportar un siniestro.|Una vez recibas la respuesta, debes brindar tus datos y adjuntar tus documentos.	2	t	B04889	2026-11-22 20:12:39.007812-04	\N	\N
6	1	Si voy a una clínica de preferencia, ¿El seguro me reembolsa?	Tu seguro es de sistema abierto, por lo que puedes ir a cualquier clínica, farmacia, laboratorio de preferencia y recibes un reembolso de tus gastos médicos por accidente, siempre y cuando esté bajo las condiciones del condicionado de tu póliza.	3	t	B04889	2026-11-22 20:12:39.007812-04	\N	\N
7	1	¿Cuántas sesiones de fisioterapia cubre mi seguro?	Tu seguro cubre un límite de 10 sesiones de fisioterapia anuales, excluyendo los tratamientos con ondas de choque.	4	t	B04889	2026-11-22 20:12:39.007812-04	\N	\N
8	1	¿Qué déportes me cubre?	Tu deporte seguro te cubre los gastos médicos y fallecimiento a consecuencia de accidentes en la práctica de forma amateur de los siguientes deportes: Fútbol, fútbol de salón, raquet, frontón, natación, gimnasia, bicicleta en la ciudad, tenis, tenis de mesa,trekking/caminata, wally, volleyball, básquet, maratón como amateur, baseball, golf, baile/zumba, gimnasio, artes marciales, triatlón, tiro, tiro con arco, atletismo, patinaje, escalada deportiva, pilates, yoga, hipismo, padel y pelota quemada.	5	t	B04889	2026-11-22 20:12:39.007812-04	\N	\N
\.


--
-- TOC entry 4037 (class 0 OID 33540)
-- Dependencies: 252
-- Data for Name: plans; Type: TABLE DATA; Schema: offer; Owner: ivancho
--

COPY offer.plans (id, product_id, code, name, description, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
3	1	DIA	Diario	Seguro para deportes contra accidentes  diario.	t	B04889	2026-11-22 18:36:28.584643-04	\N	\N
4	1	MEN	Mensual	Seguro para deportes contra accidentes mensual.	t	B04889	2026-11-22 18:36:28.584643-04	\N	\N
5	1	SEM	Semestral	Seguro para deportes contra accidentes semestral.	t	B04889	2026-11-22 18:36:28.584643-04	\N	\N
6	1	ANU	Anual	Seguro para deportes contra accidentes anual.	t	B04889	2026-11-22 18:36:28.584643-04	\N	\N
7	2	LAT	Latino	Seguro contra accidentes para viajes al exterior	t	B04889	2026-11-29 22:58:56.897882-04	\N	\N
8	2	MUN	Mundial	Seguro contra accidentes para viajes al exterior	t	B04889	2026-11-29 22:58:56.897882-04	\N	\N
9	3	A	Standard	Seguro contra accidentes para visitas a fábricas/plantas industriales	t	B04889	2026-11-29 23:00:15.312423-04	\N	\N
\.


--
-- TOC entry 4035 (class 0 OID 33521)
-- Dependencies: 250
-- Data for Name: products; Type: TABLE DATA; Schema: offer; Owner: ivancho
--

COPY offer.products (id, code, name, description, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	DEP-SEG	Tu Deporte Seguro	Seguro de accidentes para deportes.	t	B04889	2026-11-22 17:46:38.218619-04	\N	\N
2	DES-SEG	Tu Destino Seguro	Seguro de accidentes en tus viajes fuera del país.	t	B04889	2026-11-22 17:46:38.218619-04	\N	\N
3	VIS-SEG	Tu Visita Segura	Seguro de accidentes para vistas a fábricas/industrias.	t	B04889	2026-11-22 17:46:38.218619-04	\N	\N
\.


--
-- TOC entry 4039 (class 0 OID 33566)
-- Dependencies: 254
-- Data for Name: rule_definitions; Type: TABLE DATA; Schema: offer; Owner: ivancho
--

COPY offer.rule_definitions (id, code, name, description, data_type, is_required, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
1	DIAS_VIGENCIA	Días de vigencia	Número de días desde el pago hasta el fin de la cobertura	Integer	t	t	B04889	2026-11-22 17:53:56.984431-04	\N	\N
2	MONTO_PRIMA	Prima	Costo del seguro	Decimal	t	t	B04889	2026-11-22 17:53:56.984431-04	\N	\N
3	MONEDA_PRIMA	Moneda	BOB o USD	Text	t	t	B04889	2026-11-22 17:53:56.984431-04	\N	\N
4	EDAD_MINIMA_INGRESO	Edad mínima permitida para adquirir el seguro	Años cumplidos al adquirir el seguro	Integer	t	t	B04889	2026-11-22 17:53:56.984431-04	\N	\N
5	EDAD_MAXIMA_INGRESO	Edad máxima permitida para adquirir el seguro	Años cumplidos al adquirir el seguro	Integer	t	t	B04889	2026-11-22 17:53:56.984431-04	\N	\N
6	MAXIMO_BENEFICIARIOS	Máximo de beneficiarios	0 = solo herederos legales	Integer	t	t	B04889	2026-11-22 17:53:56.984431-04	\N	\N
7	VIGENCIA_MINIMA_DIAS	Vigencia mínima en días	Mínimo número de días que el seguro puede cubrir el seguro	Integer	t	t	B04889	2026-11-30 21:49:54.194326-04	\N	\N
8	VIGENCIA_MAXIMA_DIAS	Vigencia máxima en días	Máximo número de días que el seguro puede cubrir el seguro	Integer	t	t	B04889	2026-11-30 21:49:54.194326-04	\N	\N
9	VENTANA_MAXIMA_RESERVA	Ventana máxima de reserva	Máximo número de días, desde mañana, para reservar el inicio de vigencia del seguro.	Integer	t	t	B04889	2026-11-30 21:49:54.194326-04	\N	\N
\.


--
-- TOC entry 4041 (class 0 OID 33588)
-- Dependencies: 256
-- Data for Name: subscription_rules; Type: TABLE DATA; Schema: offer; Owner: ivancho
--

COPY offer.subscription_rules (id, plan_id, definition_id, value, valid_from, valid_to, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
13	3	1	1	2025-01-01	\N	t	B04889	2026-11-22 19:50:51.019794-04	\N	\N
14	3	2	5	2025-01-01	\N	t	B04889	2026-11-22 19:50:51.019794-04	\N	\N
15	3	3	BOB	2025-01-01	\N	t	B04889	2026-11-22 19:50:51.019794-04	\N	\N
16	3	4	3	2025-01-01	\N	t	B04889	2026-11-22 19:50:51.019794-04	\N	\N
17	3	5	64	2025-01-01	\N	t	B04889	2026-11-22 19:50:51.019794-04	\N	\N
18	3	6	5	2025-01-01	\N	t	B04889	2026-11-22 19:50:51.019794-04	\N	\N
21	4	1	30	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
22	4	2	20	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
23	4	3	BOB	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
24	4	4	3	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
25	4	5	64	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
26	4	6	5	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
27	5	1	180	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
28	5	2	120	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
29	5	3	BOB	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
30	5	4	3	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
31	5	5	64	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
32	6	6	5	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
33	6	1	365	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
34	6	2	270	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
35	6	3	BOB	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
36	6	4	3	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
37	6	5	64	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
38	6	6	5	2025-01-01	\N	t	B04889	2026-11-29 22:56:38.786303-04	\N	\N
39	7	1	1	2025-01-01	\N	t	B04889	2026-11-29 23:02:55.656812-04	\N	\N
40	7	2	15.60	2025-01-01	\N	t	B04889	2026-11-29 23:02:55.656812-04	\N	\N
41	7	3	BOB	2025-01-01	\N	t	B04889	2026-11-29 23:02:55.656812-04	\N	\N
42	7	4	3	2025-01-01	\N	t	B04889	2026-11-29 23:02:55.656812-04	\N	\N
43	7	5	64	2025-01-01	\N	t	B04889	2026-11-29 23:02:55.656812-04	\N	\N
44	7	6	5	2025-01-01	\N	t	B04889	2026-11-29 23:02:55.656812-04	\N	\N
45	8	1	1	2025-01-01	\N	t	B04889	2026-11-29 23:02:55.656812-04	\N	\N
46	8	2	23.20	2025-01-01	\N	t	B04889	2026-11-29 23:02:55.656812-04	\N	\N
47	8	3	BOB	2025-01-01	\N	t	B04889	2026-11-29 23:02:55.656812-04	\N	\N
48	8	4	3	2025-01-01	\N	t	B04889	2026-11-29 23:02:55.656812-04	\N	\N
49	8	5	64	2025-01-01	\N	t	B04889	2026-11-29 23:02:55.656812-04	\N	\N
50	8	6	5	2025-01-01	\N	t	B04889	2026-11-29 23:02:55.656812-04	\N	\N
51	9	1	1	2025-01-01	\N	t	B04889	2026-11-29 23:04:34.9623-04	\N	\N
52	9	2	10	2025-01-01	\N	t	B04889	2026-11-29 23:04:34.9623-04	\N	\N
53	9	3	BOB	2025-01-01	\N	t	B04889	2026-11-29 23:04:34.9623-04	\N	\N
54	9	4	14	2025-01-01	\N	t	B04889	2026-11-29 23:04:34.9623-04	\N	\N
55	9	5	64	2025-01-01	\N	t	B04889	2026-11-29 23:04:34.9623-04	\N	\N
56	9	6	5	2025-01-01	\N	t	B04889	2026-11-29 23:04:34.9623-04	\N	\N
57	7	7	3	2025-01-01	\N	t	B04889	2026-11-30 21:54:11.265024-04	\N	\N
58	7	8	30	2025-01-01	\N	t	B04889	2026-11-30 21:54:11.265024-04	\N	\N
59	7	9	30	2025-01-01	\N	t	B04889	2026-11-30 21:54:11.265024-04	\N	\N
60	8	7	1	2025-01-01	\N	t	B04889	2026-11-30 21:54:11.265024-04	\N	\N
61	8	8	30	2025-01-01	\N	t	B04889	2026-11-30 21:54:11.265024-04	\N	\N
62	8	9	30	2025-01-01	\N	t	B04889	2026-11-30 21:54:11.265024-04	\N	\N
63	9	7	1	2025-01-01	\N	t	B04889	2026-11-30 21:54:11.265024-04	\N	\N
64	9	8	4	2025-01-01	\N	t	B04889	2026-11-30 21:54:11.265024-04	\N	\N
65	9	9	4	2025-01-01	\N	t	B04889	2026-11-30 21:54:11.265024-04	\N	\N
\.


--
-- TOC entry 4064 (class 0 OID 33970)
-- Dependencies: 279
-- Data for Name: beneficiaries; Type: TABLE DATA; Schema: sales; Owner: ivancho
--

COPY sales.beneficiaries (id, contract_id, relationship_id, document_number, names, paternal_lastname, maternal_lastname, percentage, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
3	01a20e20-3df3-7c74-bb04-b3b7db22d0d1	2	\N	\\x820bb2233d1a70eba8dcdfa4dd60badc5909bbe3cf0862983968218adb4b0d	\\x83ac5324e0257cd9e5ee23222efc9114b0133e902f06b26765c0ba67792dd9dbab	\N	100.00	t	check-web	2026-11-24 11:15:41.861995-04	\N	\N
4	01a21062-da02-7c8b-88b9-29c5600d65f0	7	\N	\\x7f9572ced4d91bd185a025579a1c105e993cef2bcea73a82bdd228d8024acf	\\x9acffa0d5b0e63604e011bd70c37d21169952cb9bc79c83370dfe06f738579b652	\\xbd993140cdd5be58806ab047ec446da7c1bdcc81648e097c1f20bc8977e5b24a56	100.00	t	check-web	2026-11-24 21:47:23.667311-04	\N	\N
5	01a2106a-9d9c-7d87-9f9c-0a47aa1db24d	7	\N	\\x67cc3668de2194cf64f1563a83a4ae0a151f404c8614dbc979f3b0117d834f	\\xb8cbc6bb6706391052801131ab23d683dd041ceca5778739032b2e1f92d8bee48d	\\x34da9b6c1cb7ef6a76580ccdf1b39fde6eee174e245f6585ccda9526ffa766a6c3	100.00	t	check-web	2026-11-24 21:55:52.453424-04	\N	\N
6	01a2106f-0c1f-7416-b234-a46063d2d6dd	6	\N	\\x370ec04ad44b0361e7cd4692b95409e7af7723f133594c974d793350f28bc2a84f8a6275	\\x6d887a407e932f8f875502b04f6a3c1cdf7867092ad95053cdf0d5378d4e5ff7d861	\\x78fb4a80e9a38e01a3ddfff2573dabd315776bc7838b24381c7d9a1e14f4403a36c4e4	100.00	t	check-web	2026-11-24 22:01:24.762129-04	\N	\N
7	01a22a4e-b2d4-78d5-9bfe-cc12f65724f7	4	\N	\\x9d8d67d4262b17d695301c5764ce68f26436550fc946fe5c3543c1c685c46ce66007957f	\\xfecd259c58b8d0a8a73e9229b0b7fed2e88cfd3dc59a32ab5ae5dca199691910e6d6	\\x7dfe5c2d3e1162e89a91a04b5b36eac3d77c4134afc12dfc211a736907e32c141ef8c2	100.00	t	check-web	2026-11-29 22:35:55.821128-04	\N	\N
\.


--
-- TOC entry 4068 (class 0 OID 34032)
-- Dependencies: 283
-- Data for Name: consents; Type: TABLE DATA; Schema: sales; Owner: ivancho
--

COPY sales.consents (id, contract_id, contract_party_id, otp_challenge_id, document_type, document_code, document_version, ip_address, user_agent, created_by, created_at) FROM stdin;
\.


--
-- TOC entry 4062 (class 0 OID 33940)
-- Dependencies: 277
-- Data for Name: contract_details; Type: TABLE DATA; Schema: sales; Owner: ivancho
--

COPY sales.contract_details (id, contract_id, field_definition_id, value, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
\.


--
-- TOC entry 4072 (class 0 OID 34125)
-- Dependencies: 287
-- Data for Name: contract_events; Type: TABLE DATA; Schema: sales; Owner: ivancho
--

COPY sales.contract_events (id, contract_id, type, queue, payload, status, attempts, next_attempt_at, published_at, completed_at, last_error, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
01a21069-abaf-7494-a65c-c3911c03a420	01a21069-ab05-7709-9cf8-51e0b74387ed	CorreoBienvenida	policy-welcome-email	{"amount": 5.00, "paidAt": "2026-11-25T01:54:50.3744142+00:00", "planId": 3, "currency": "BOB", "contractId": "01a21069-ab05-7709-9cf8-51e0b74387ed", "coverageTo": "2026-11-26T01:54:50.3744142+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-25T01:54:50.3744142+00:00", "contractNumber": "DEP-SEG-2026-11SW5BR0"}	Pendiente	0	2026-11-24 21:54:50.393066-04	\N	\N	\N	t	check-web	2026-11-24 21:54:50.396624-04	\N	\N
01a21069-abaf-7f49-9253-a2f877478a80	01a21069-ab05-7709-9cf8-51e0b74387ed	CarpetaCliente	client-folder	{"amount": 5.00, "paidAt": "2026-11-25T01:54:50.3744142+00:00", "planId": 3, "currency": "BOB", "contractId": "01a21069-ab05-7709-9cf8-51e0b74387ed", "coverageTo": "2026-11-26T01:54:50.3744142+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-25T01:54:50.3744142+00:00", "contractNumber": "DEP-SEG-2026-11SW5BR0"}	Pendiente	0	2026-11-24 21:54:50.393066-04	\N	\N	\N	t	check-web	2026-11-24 21:54:50.396624-04	\N	\N
01a21069-abaf-7fa7-9238-7a3eaf2e6dee	01a21069-ab05-7709-9cf8-51e0b74387ed	PagoConfirmado	\N	{"amount": 5.00, "paidAt": "2026-11-25T01:54:50.3744142+00:00", "planId": 3, "currency": "BOB", "contractId": "01a21069-ab05-7709-9cf8-51e0b74387ed", "coverageTo": "2026-11-26T01:54:50.3744142+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-25T01:54:50.3744142+00:00", "contractNumber": "DEP-SEG-2026-11SW5BR0"}	Registrado	0	\N	\N	\N	\N	t	check-web	2026-11-24 21:54:50.396624-04	\N	\N
01a2106a-9e39-76fa-96d3-29c741f46346	01a2106a-9d9c-7d87-9f9c-0a47aa1db24d	CarpetaCliente	client-folder	{"amount": 5.00, "paidAt": "2026-11-25T01:55:52.5004375+00:00", "planId": 3, "currency": "BOB", "contractId": "01a2106a-9d9c-7d87-9f9c-0a47aa1db24d", "coverageTo": "2026-11-26T01:55:52.5004375+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-25T01:55:52.5004375+00:00", "contractNumber": "DEP-SEG-2026-C7B7HVZ2"}	Pendiente	0	2026-11-24 21:55:52.503494-04	\N	\N	\N	t	check-web	2026-11-24 21:55:52.504283-04	\N	\N
01a2106a-9e39-77e2-bb6b-b72db1283799	01a2106a-9d9c-7d87-9f9c-0a47aa1db24d	CorreoBienvenida	policy-welcome-email	{"amount": 5.00, "paidAt": "2026-11-25T01:55:52.5004375+00:00", "planId": 3, "currency": "BOB", "contractId": "01a2106a-9d9c-7d87-9f9c-0a47aa1db24d", "coverageTo": "2026-11-26T01:55:52.5004375+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-25T01:55:52.5004375+00:00", "contractNumber": "DEP-SEG-2026-C7B7HVZ2"}	Pendiente	0	2026-11-24 21:55:52.503494-04	\N	\N	\N	t	check-web	2026-11-24 21:55:52.504283-04	\N	\N
01a2106a-9e39-7978-8f52-c79c041f6679	01a2106a-9d9c-7d87-9f9c-0a47aa1db24d	PagoConfirmado	\N	{"amount": 5.00, "paidAt": "2026-11-25T01:55:52.5004375+00:00", "planId": 3, "currency": "BOB", "contractId": "01a2106a-9d9c-7d87-9f9c-0a47aa1db24d", "coverageTo": "2026-11-26T01:55:52.5004375+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-25T01:55:52.5004375+00:00", "contractNumber": "DEP-SEG-2026-C7B7HVZ2"}	Registrado	0	\N	\N	\N	\N	t	check-web	2026-11-24 21:55:52.504283-04	\N	\N
01a2106a-a089-71f2-ac98-b71e69e43f92	01a2106a-9ff1-727f-99a8-cd96b402b8be	CarpetaCliente	client-folder	{"amount": 5.00, "paidAt": "2026-11-25T01:55:53.0932393+00:00", "planId": 3, "currency": "BOB", "contractId": "01a2106a-9ff1-727f-99a8-cd96b402b8be", "coverageTo": "2026-11-26T01:55:53.0932393+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-25T01:55:53.0932393+00:00", "contractNumber": "DEP-SEG-2026-VJR4J9YM"}	Pendiente	0	2026-11-24 21:55:53.095789-04	\N	\N	\N	t	check-web	2026-11-24 21:55:53.096468-04	\N	\N
01a2106a-a089-7395-b4ad-12ba4035ac37	01a2106a-9ff1-727f-99a8-cd96b402b8be	PagoConfirmado	\N	{"amount": 5.00, "paidAt": "2026-11-25T01:55:53.0932393+00:00", "planId": 3, "currency": "BOB", "contractId": "01a2106a-9ff1-727f-99a8-cd96b402b8be", "coverageTo": "2026-11-26T01:55:53.0932393+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-25T01:55:53.0932393+00:00", "contractNumber": "DEP-SEG-2026-VJR4J9YM"}	Registrado	0	\N	\N	\N	\N	t	check-web	2026-11-24 21:55:53.096468-04	\N	\N
01a2106a-a089-7a18-8cd4-83c3a9680e72	01a2106a-9ff1-727f-99a8-cd96b402b8be	CorreoBienvenida	policy-welcome-email	{"amount": 5.00, "paidAt": "2026-11-25T01:55:53.0932393+00:00", "planId": 3, "currency": "BOB", "contractId": "01a2106a-9ff1-727f-99a8-cd96b402b8be", "coverageTo": "2026-11-26T01:55:53.0932393+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-25T01:55:53.0932393+00:00", "contractNumber": "DEP-SEG-2026-VJR4J9YM"}	Pendiente	0	2026-11-24 21:55:53.095789-04	\N	\N	\N	t	check-web	2026-11-24 21:55:53.096468-04	\N	\N
01a2106f-c4e7-7132-9626-09a8d1110c11	01a2106f-0c1f-7416-b234-a46063d2d6dd	CarpetaCliente	client-folder	{"amount": 5.00, "paidAt": "2026-11-25T02:01:30.082952+00:00", "planId": 3, "currency": "BOB", "contractId": "01a2106f-0c1f-7416-b234-a46063d2d6dd", "coverageTo": "2026-11-26T02:01:30.082952+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-25T02:01:30.082952+00:00", "contractNumber": "DEP-SEG-2026-SGPMNM4T"}	Pendiente	0	2026-11-24 22:01:30.085466-04	\N	\N	\N	t	check-web	2026-11-24 22:01:30.086077-04	\N	\N
01a2106f-c4e7-7950-b270-03bd035ad2ac	01a2106f-0c1f-7416-b234-a46063d2d6dd	CorreoBienvenida	policy-welcome-email	{"amount": 5.00, "paidAt": "2026-11-25T02:01:30.082952+00:00", "planId": 3, "currency": "BOB", "contractId": "01a2106f-0c1f-7416-b234-a46063d2d6dd", "coverageTo": "2026-11-26T02:01:30.082952+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-25T02:01:30.082952+00:00", "contractNumber": "DEP-SEG-2026-SGPMNM4T"}	Pendiente	0	2026-11-24 22:01:30.085466-04	\N	\N	\N	t	check-web	2026-11-24 22:01:30.086077-04	\N	\N
01a2106f-c4e7-7bf9-a752-732a5e641b8b	01a2106f-0c1f-7416-b234-a46063d2d6dd	PagoConfirmado	\N	{"amount": 5.00, "paidAt": "2026-11-25T02:01:30.082952+00:00", "planId": 3, "currency": "BOB", "contractId": "01a2106f-0c1f-7416-b234-a46063d2d6dd", "coverageTo": "2026-11-26T02:01:30.082952+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-25T02:01:30.082952+00:00", "contractNumber": "DEP-SEG-2026-SGPMNM4T"}	Registrado	0	\N	\N	\N	\N	t	check-web	2026-11-24 22:01:30.086077-04	\N	\N
01a2221c-afe0-78a9-ad5e-bd2bd86c9d4b	01a2221c-48f8-7ad4-b3b9-447d147b0bc9	PagoConfirmado	\N	{"amount": 5.00, "paidAt": "2026-11-28T12:23:55.05554+00:00", "planId": 3, "currency": "BOB", "contractId": "01a2221c-48f8-7ad4-b3b9-447d147b0bc9", "coverageTo": "2026-11-29T12:23:55.05554+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-28T12:23:55.05554+00:00", "contractNumber": "DEP-SEG-2026-Q0TKGV94"}	Registrado	0	\N	\N	\N	\N	t	check-web	2026-11-28 08:23:55.083113-04	\N	\N
01a2221c-afe1-78ea-b733-940d012799d9	01a2221c-48f8-7ad4-b3b9-447d147b0bc9	CorreoBienvenida	policy-welcome-email	{"amount": 5.00, "paidAt": "2026-11-28T12:23:55.05554+00:00", "planId": 3, "currency": "BOB", "contractId": "01a2221c-48f8-7ad4-b3b9-447d147b0bc9", "coverageTo": "2026-11-29T12:23:55.05554+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-28T12:23:55.05554+00:00", "contractNumber": "DEP-SEG-2026-Q0TKGV94"}	Pendiente	0	2026-11-28 08:23:55.076414-04	\N	\N	\N	t	check-web	2026-11-28 08:23:55.083113-04	\N	\N
01a2221c-afe1-7b15-8539-839eda76dacd	01a2221c-48f8-7ad4-b3b9-447d147b0bc9	CarpetaCliente	client-folder	{"amount": 5.00, "paidAt": "2026-11-28T12:23:55.05554+00:00", "planId": 3, "currency": "BOB", "contractId": "01a2221c-48f8-7ad4-b3b9-447d147b0bc9", "coverageTo": "2026-11-29T12:23:55.05554+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-28T12:23:55.05554+00:00", "contractNumber": "DEP-SEG-2026-Q0TKGV94"}	Pendiente	0	2026-11-28 08:23:55.076414-04	\N	\N	\N	t	check-web	2026-11-28 08:23:55.083113-04	\N	\N
01a22a4f-6de0-753f-b448-8250b347b483	01a22a4e-b2d4-78d5-9bfe-cc12f65724f7	PagoConfirmado	\N	{"amount": 5.00, "paidAt": "2026-11-30T02:36:18.2164856+00:00", "planId": 3, "currency": "BOB", "contractId": "01a22a4e-b2d4-78d5-9bfe-cc12f65724f7", "coverageTo": "2026-12-01T02:36:18.2164856+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-30T02:36:18.2164856+00:00", "contractNumber": "DEP-SEG-2026-5NQ39H7Y"}	Registrado	0	\N	\N	\N	\N	t	check-web	2026-11-29 22:36:18.246689-04	\N	\N
01a22a4f-6de1-72a8-acb4-5316d041a484	01a22a4e-b2d4-78d5-9bfe-cc12f65724f7	CarpetaCliente	client-folder	{"amount": 5.00, "paidAt": "2026-11-30T02:36:18.2164856+00:00", "planId": 3, "currency": "BOB", "contractId": "01a22a4e-b2d4-78d5-9bfe-cc12f65724f7", "coverageTo": "2026-12-01T02:36:18.2164856+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-30T02:36:18.2164856+00:00", "contractNumber": "DEP-SEG-2026-5NQ39H7Y"}	Pendiente	0	2026-11-29 22:36:18.239865-04	\N	\N	\N	t	check-web	2026-11-29 22:36:18.246689-04	\N	\N
01a22a4f-6de1-7864-911c-c1e1b2c1a090	01a22a4e-b2d4-78d5-9bfe-cc12f65724f7	CorreoBienvenida	policy-welcome-email	{"amount": 5.00, "paidAt": "2026-11-30T02:36:18.2164856+00:00", "planId": 3, "currency": "BOB", "contractId": "01a22a4e-b2d4-78d5-9bfe-cc12f65724f7", "coverageTo": "2026-12-01T02:36:18.2164856+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-11-30T02:36:18.2164856+00:00", "contractNumber": "DEP-SEG-2026-5NQ39H7Y"}	Pendiente	0	2026-11-29 22:36:18.239865-04	\N	\N	\N	t	check-web	2026-11-29 22:36:18.246689-04	\N	\N
01a22f0d-4784-7ecd-9b92-ae5b35882f68	01a22f0c-9137-7cd2-aa9b-4b64000a2c00	PagoConfirmado	\N	{"amount": 10.00, "paidAt": "2026-12-01T00:42:09.1041858+00:00", "planId": 9, "currency": "BOB", "contractId": "01a22f0c-9137-7cd2-aa9b-4b64000a2c00", "coverageTo": "2026-12-02T00:42:09.1041858+00:00", "productCode": "VIS-SEG", "coverageFrom": "2026-12-01T00:42:09.1041858+00:00", "contractNumber": "VIS-SEG-2026-30S8TJD8"}	Registrado	0	\N	\N	\N	\N	t	check-web	2026-11-30 20:42:09.134139-04	\N	\N
01a22f0d-4785-721b-8806-655f5a1b798a	01a22f0c-9137-7cd2-aa9b-4b64000a2c00	CorreoBienvenida	policy-welcome-email	{"amount": 10.00, "paidAt": "2026-12-01T00:42:09.1041858+00:00", "planId": 9, "currency": "BOB", "contractId": "01a22f0c-9137-7cd2-aa9b-4b64000a2c00", "coverageTo": "2026-12-02T00:42:09.1041858+00:00", "productCode": "VIS-SEG", "coverageFrom": "2026-12-01T00:42:09.1041858+00:00", "contractNumber": "VIS-SEG-2026-30S8TJD8"}	Pendiente	0	2026-11-30 20:42:09.127506-04	\N	\N	\N	t	check-web	2026-11-30 20:42:09.134139-04	\N	\N
01a22f0d-4785-7588-83de-90817e68c5cb	01a22f0c-9137-7cd2-aa9b-4b64000a2c00	CarpetaCliente	client-folder	{"amount": 10.00, "paidAt": "2026-12-01T00:42:09.1041858+00:00", "planId": 9, "currency": "BOB", "contractId": "01a22f0c-9137-7cd2-aa9b-4b64000a2c00", "coverageTo": "2026-12-02T00:42:09.1041858+00:00", "productCode": "VIS-SEG", "coverageFrom": "2026-12-01T00:42:09.1041858+00:00", "contractNumber": "VIS-SEG-2026-30S8TJD8"}	Pendiente	0	2026-11-30 20:42:09.127506-04	\N	\N	\N	t	check-web	2026-11-30 20:42:09.134139-04	\N	\N
01a22f82-112b-77a1-a45d-f7cf0a4d77bf	01a22f81-e2dd-70d7-958f-fd4466b9f6bd	PagoConfirmado	\N	{"amount": 120.00, "paidAt": "2026-12-01T02:49:42.9503862+00:00", "planId": 5, "currency": "BOB", "contractId": "01a22f81-e2dd-70d7-958f-fd4466b9f6bd", "coverageTo": "2027-05-30T02:49:42.9503862+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-12-01T02:49:42.9503862+00:00", "contractNumber": "DEP-SEG-2026-ZENZBD0T"}	Registrado	0	\N	\N	\N	\N	t	check-web	2026-11-30 22:49:42.953912-04	\N	\N
01a22f82-112b-7c6b-8793-90742ed8149b	01a22f81-e2dd-70d7-958f-fd4466b9f6bd	CorreoBienvenida	policy-welcome-email	{"amount": 120.00, "paidAt": "2026-12-01T02:49:42.9503862+00:00", "planId": 5, "currency": "BOB", "contractId": "01a22f81-e2dd-70d7-958f-fd4466b9f6bd", "coverageTo": "2027-05-30T02:49:42.9503862+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-12-01T02:49:42.9503862+00:00", "contractNumber": "DEP-SEG-2026-ZENZBD0T"}	Pendiente	0	2026-11-30 22:49:42.952832-04	\N	\N	\N	t	check-web	2026-11-30 22:49:42.953912-04	\N	\N
01a22f82-112b-7da7-b43d-f7362eff8d6d	01a22f81-e2dd-70d7-958f-fd4466b9f6bd	CarpetaCliente	client-folder	{"amount": 120.00, "paidAt": "2026-12-01T02:49:42.9503862+00:00", "planId": 5, "currency": "BOB", "contractId": "01a22f81-e2dd-70d7-958f-fd4466b9f6bd", "coverageTo": "2027-05-30T02:49:42.9503862+00:00", "productCode": "DEP-SEG", "coverageFrom": "2026-12-01T02:49:42.9503862+00:00", "contractNumber": "DEP-SEG-2026-ZENZBD0T"}	Pendiente	0	2026-11-30 22:49:42.952832-04	\N	\N	\N	t	check-web	2026-11-30 22:49:42.953912-04	\N	\N
\.


--
-- TOC entry 4060 (class 0 OID 33883)
-- Dependencies: 275
-- Data for Name: contract_parties; Type: TABLE DATA; Schema: sales; Owner: ivancho
--

COPY sales.contract_parties (id, contract_id, person_id, role, agent_id, pep_declaration_id, document_number, document_complement, document_extension, names, paternal_lastname, maternal_lastname, birthdate, address, cellphone, email, gender, nationality_id, city, marital_status, occupation, economic_activity, monthly_income_range, is_active, created_by, created_at, updated_by, updated_at, birth_place, relationship_id) FROM stdin;
68	01a21062-da02-7c8b-88b9-29c5600d65f0	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	10	\\xd499adc106abf7e158dfd18384fa95ed0a8ce33cd9874a8bf53dfd9ad12bf716fc93dc	\N	\N	\\x83c08bc1e6cf536c185ad1e10f1fea38522f7ecf4052fcb58cdb73262a565ea5f9	\\xf73b1263ed08f4fca14f2948bd90ff33ae3e3a1df4328061b8afa5771c55de64d3	\\x7ac3fb18f2f07ab8b192dfd0e077f377fa1f34264be6678dd06bfa7399a4bb39ba	\\x67a45995dd1813923dccc502831ea06144b58d1bea544a67bbadb3f6d02aa1ff2ed265b97b6b	\\x87aedfe28954b1ce2f7bc3b5c678406abb85ca7ed163b8801223bb2f7564d38b0a0a06	\\x3cf14b34d29a9007de0e8f9543ccf0fa565f61beec361e944ace30415a4ea364e89a02b8	\\x306e3b66d1de345436dc7ada059b80dcdffc4d5ed93ee3fdd9b94b8a5f644e93506c7c53fb9b4e37e5cd6d53	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 21:47:23.532539-04	check-web	2026-11-24 21:47:23.660766-04	\\x906ffa372a417a9ed2352ffbc4a941ca07b5b85fb61ba671ea31616f504e2a83ea83	\N
69	01a21062-da02-7c8b-88b9-29c5600d65f0	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	10	\\xd89838bdf5d0569a85b8dd304946e6082c1500671f89753d814b7800dba9498932fadd	\N	\N	\\x8eff70314ebac6db6a7fda46aec0fdde07522e00f8059c37c710e8268c58eefb50	\\x4ffcb89d415bca769ec8ab40d208b014cdc1ca720cb35193b452525cb33ae02079	\\x6de91bd85958e1fd930f0ae4062021d91e0c11b307bdeae1bbdc9aef5282cc8a98	\\x28afbd00ec4666b936db07ee75f66f5d08274c73de6394b400897d4859259d3e1527b74d2e32	\\xfb4ada7e9e92d9cd52f32feff0c84bea84118a373f8f1a987b4c237d25eeff8107d9ed	\\x412390e209c3bb6aae8d3ae779f53de3aa6816d734ec2f3c904e555fbd105b63d14383b0	\\x0135565c182acd6a6742054908f1d9d7fb63bed595953290ff17715faab66ff8aa6a2e0c8d3e3a227c0a89e1	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 21:47:23.532539-04	check-web	2026-11-24 21:47:23.660766-04	\\xdc892a3fe93ed2dc9ce991973f480869f059996de28b11413aaeada154bf1c85cf59	\N
5	01a20da5-de3f-7edb-b69f-c0d3d7682b82	01a20da5-de54-74f8-ba98-b8e45a84e8db	Contratante	\N	\N	\\x8b4579056c7959347edd5df86b90017c7a112d5fb53b8d9a6a03ac1f1cb637c1afa970	\N	LP	\\x12a6e612ccf6bafa34778ee693d1ebf05005a5a2bbeddc9b92d9717d451dce65824c863be9e48e8b2a	\\xde40b2b47d1790764ef737da71fd25cfbd74130f1dfac2952d5dbdd7bc8dad7a949d	\\x62767bb4c2a96c4ed590e43e16fc046cca5fac72c4c32cb6109699ec436c5a5259	\\x7a0e9603c316f8d64c22a3a834b4a3a03fb70ef7621e9760c361de8b848e312e9fba5901e93e	\\x2d32c0689e585afe408986ba92db10cc78892c4faee198d24c2d5b6c7d74bcaba02f85c87ca08b46b04126b9d7e06f3abf0d55	\\x64d91725ceeb34b6c48d088fbf0d4a73b1945727444c6390294da9f8e9996184d6decf13	\\xcfd1bd7ab4768b6b78adb1e3cc3801196d24df22098450071c725347f4ad63cb21960a3de01f7e0312981ae39e92e0f88bd4f34ebad3dd86414f	Masculino	1	La Paz	Soltero(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 09:01:44.53679-04	\N	\N	\\x173023372f058e9aabbf73e34df7e5464b2d5499688fe97ae14ae2f781ec2af5e59182f6db0429266946df	\N
6	01a20da5-de3f-7edb-b69f-c0d3d7682b82	01a20da5-de54-74f8-ba98-b8e45a84e8db	Asegurado	\N	\N	\\x0113b28570243d3a8b15de737e4561c1fc81cff213272f600b2820f66857a2d0f11f15	\N	LP	\\xfe9e81458dc473dfad927a6489d42cb5ec46bbb4fe1a7a1a22000a37e09164396d641865f341a31039	\\xe81b39bbf9ad85462a397a3308d8030f899ec412c0cfc281e8426a54a843ec665b9d	\\xc810d92d5250003e91af2edae82197088dd5a83ce5d31dfe81e8bcacb8a4fb05b6	\\x1bd5f5557bec56ad0fb1089ae40ef73f9185ae5465d5fd89f120faab7ed767ad3cb4b646b044	\\x1b62faf22e633ef6f7233437c601e067459633d4691bd00718912c3b3d6af33269d804aa1ff62ec7990c992844a45aa24f977e	\\x70e562dd45ab8851dfbcbd01ea6779c18ad3620f9625c54a4290603b942d7d85d46f7dae	\\xbe76bff5d6be47776476361cd7cfaa5d5a626be5c9ccde5380e3b80ce9a99c6f6b2e4b93877105eb059a23a19475ef57c224eb178f3d35a1b41a	Masculino	1	La Paz	Soltero(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 09:01:44.53679-04	\N	\N	\\xf1ff5d56679db12a0f72eb70371ed9b6d99566e0f57194bb6ef9eab5abc51aded408fd31de1e6e22ec667b	\N
70	01a21062-dcb7-7f84-ba64-ff5636de426d	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	\N	\\x604bf2e76b1f87935f337ecf81618bc3c642d124cd9cec4ab609e22caf0982fbdcb02c	\N	\N	\\x3a0a9f14da3cb5d28f0775ca9b7548c9490306b08a7c4e9d0e3a74ef85227e9b91	\\x61f17291ecd1de9100f86da375eb9e606637f4ffe303739a87f01128bd86d337be	\\xea3c509cfa9033e8184e0cf218f817ff2d3262fd98e5416a5ac7157d52a992baee	\\xd0ce64cc61e6e9cecf7a8559d7ec1376717da193eb25321ecb34866cad54c0e2ebe8d822267f	\\x6ffa5aeea0ca8047811a373cd8cebdfd9db72d23078a28be832ff526b5c99b55eabcaa	\\xb83613576a3496722e35657e93707ece60b4cbf2496da9355c15fe08c7a7ab7b9a990b2d	\\x95a917ad1da52d5190467876f73e4d019d93e9660a6d09e1eeb158e5cc61196193e2bb08e20f89773011e01d	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 21:47:24.250486-04	\N	\N	\\x24f7a11733862b6bb262c99063080c737deeeccc1913e1264d42e9c9582f2d797006	18
71	01a21062-dcb7-7f84-ba64-ff5636de426d	01a21062-dcb8-7a47-a1bd-ab3203aec653	Asegurado	\N	\N	\\x6c897c4188f245836ecb20db28ef16a1ecdb66c5e9dfd3a1073c78e897bad57ec67cd3	\N	\N	\\x0fb3ea13bda2128984e104490a33dc529f8c3496df06d5337d1ff161c078bc65da	\\x68f0d555e2ebf10b8b0e42c67ff9c9c7342839bfd56be65d214922d9551822d0f6	\\x1885d6816d9b7a5a7031949ebc2723f91a84864e81f41594fa45ab1da82fab0b38	\\xe05662d72f3dd5a9b1fe1ab55d887f23fb6e7a1caa49e0938346e70500f5036897cf2ddb9d0b	\\x0770c9e65da7cd42fc7bd067e029eadd89c53d4d7e68bb4385c27e9979278cf13d7b0a	\\x2209de2336c415e73275b20cdb4359fee840ae95f9cdb6b200762fa727de1feaccd5bf8a	\\x1791e76ba3f56e50f6fb7c145d9de4411c3dc65f02f8e23d8f3a88f58b2cb52787c73bd91bf960532500a51a	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 21:47:24.250486-04	\N	\N	\\x4a1b0445b43cfcfd2387b367b90e17c4d91b87c1f6b0030570c812c3712fad077421	\N
73	01a21063-1eeb-7e27-b96b-7b4627ca7b14	01a21062-dcb8-7a47-a1bd-ab3203aec653	Asegurado	\N	\N	\\x6539c333025446ccc09f789277b883d84efb8ab4f05deea673e13fef9a7c2f60650bbd	\N	\N	\\x139168009e4927389413d94927d2a1f1b46e0eb68a2b7a6508a49180fc5325c8a2	\\x0a0446eedb9aa53a8c26f44acf9bdba2542792b2f4f280152ddffebcd854897675	\\xb935d89584843542b92b11a2bb0333580253d33018d7e9218f6d6fd22ba6bc0b44	\\x8a8691736edd96fc63f1877bd5efe5edf296420cfbd9326192798ac21b680e39d181c4884591	\\x221c75b1e72b8173b3585a7f9baf0209c2b889f7c414c88c9196066db14a0402944320	\\x41bb3ecfca1aab3e2e15390933c6419c5ae081a39b069c50ac9c19cdfe82cb61d8d2899a	\\xec71dcddecfcfb6519781273e49227612219d64b6d66ecef816e85567be796123bf78d7f6bfea8cddd060c84	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 21:47:41.177819-04	\N	\N	\\xde64254cc30fc5d392e16d83219b24914f123676e3af4b6a61002c7fd37a84a97828	\N
72	01a21063-1eeb-7e27-b96b-7b4627ca7b14	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	11	\\x15cc038c8b3e49a3a02f895abba14e4a8780f08b8be122d05efeaa9505af2047c10168	\N	\N	\\xb47c5a0ea5dfaa58d6e35cfbac45303bc5769f9de33aec599f92d69f1f0dec5f14	\\x9a0f9d7cb2b8ed04e1389eab3a57667ab749a7921a10561e7207ce3c91a6bbdaeb	\\x4eff1748c53fc095bcc4af34458abee90fafad6074155995e452143b5ffdf0a52a	\\x423a0b7f593aabd71e5278e04e51ed2160383aa315eef1f9385d1717bb9c8aa540e7e87b8de6	\\x04ada1af5797be5bd3731cab30f5b5e20463c0f597bb3e0aa667987562eb82750d6495	\\x1a5b2482cb6aa62d8b491c76a40e89713eb9e41f94138c1711c925bdf6424a0107261db2	\\x1ca81e4e21ef3d75d295e3b129211acbb1ca4703c756c50bd3e98c42939ac3a0c522ec0c2d7cdd6619c49adb	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 21:47:41.177819-04	check-web	2026-11-24 21:47:41.269108-04	\\x16e27ff16ede592fe2c8fe7ced2f356fb10af31d7e0dc66c80b541d14a6599b4882c	18
74	01a21069-ab05-7709-9cf8-51e0b74387ed	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	12	\\x9969f3a372b5b3322cbf022837abeb6b1d387d26838a71946fd539d4f13aa0ae40bec0	\N	\N	\\x9af4771741d0025d7f69c571683df48832fede50bccd6b530b04a2c7ccdb97445b	\\x61ac472015f1fcf36eb01ec043772c8f768192f7d05d5cc783cc6a2e1d6d787f9b	\N	\\x2d456b3dc1e5d2393e410d2ced9ad7de652bf3b6fcba6aecc68a34f5479336e51089b08f5ca3	\\x8c52435f38756d2c8f08396f4e0972fa8dcce5bab18b80defbcc8bb0fec32dc1f62f20	\\xf46d93d71fdc3fcaf0e3aa1509f45cc2b8f5b216f4dbd51ecf31eff4961d95fc16f34214	\\xc4bba4fd01b1eb972373a93dd3cf1a67e347143ba659f6ded9de2da5c65fe82b3a699ca0d59ce51950528a0d	Femenino	1	La Paz	Soltero(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 21:54:50.252774-04	check-web	2026-11-24 21:54:50.312151-04	\\xb923a6cbfd5c5b6d8cbedc704482ac91a37378da026ca34d8aaabc98a3ca678a58db	\N
75	01a21069-ab05-7709-9cf8-51e0b74387ed	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	12	\\x83914cf4d1beb6d409fe0fbcfe59bae6da16415be8a63638baab406187d2679b6ce490	\N	\N	\\x6e6e84e8114f37c2e10e4c28028837a00ae41be6c13bc13c8e48187efbb4fb67d8	\\x7247c9d57ae8e1017c07f3e861c547aa18cd024e5733bf7035e88546f47aa2b114	\N	\\x06beae4419fa44cc57064e94c14da4b8b8c51e326f4f3350d3f2ba0ee9cb148b09884f53a49c	\\x80ca92dd01863e0a8a46e7a96d00137705fbafb7193ae2bef4dff91d268388f0911abd	\\x15edf0033a1957a0dc31cebaad7833be82e74ecd4a6f2805a10392a6014b717b13eb7059	\\x1c5ee0f1d3adcccddc5a9b41ac93b3a3f1f53f1cba3957c3c9e6f7595f9dd795aec2b6004da55c863d418556	Femenino	1	La Paz	Soltero(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 21:54:50.252774-04	check-web	2026-11-24 21:54:50.312151-04	\\x6f0247c0af2a53c29186e6d68492629d6ce5e33174947e99c4272da33aec9935746c	\N
76	01a2106a-9d9c-7d87-9f9c-0a47aa1db24d	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	13	\\x60921f8d6f92a9374fdca58399cba1d3b28cd2780b3b4e5c7358e0218795b99afc06a5	\N	\N	\\xd41df0a99ac9a3e17ccf81baf7b93c4ae62ff759878fab7e748df51a95da23305d	\\x60a99f303abc6fabaebd82679f18476836d275e372466825c952935a86e6cac151	\\xf695ad0c9d352dd840220e780ce575d4d2830a714032390710df056ad1ff2b0249	\\x339175ce9555cddabae539359911bc4bbaa633356b40ba7adecf52e0b9420a2a0eab719d3666	\\x0cf2fe42296257d9b2d3b3b7ce7b74dfefbf7a6af77b17fde8446b5baf9cac21ee3a50	\\x21fd99bef1dab155a537dc6e89a0dd88a18966e87e561a58acbc4dd086f873bd3d7051ec	\\xd15af3f972d8ce19106bd37c2bd89237ef03090d7e015c10ec87c34f2389004e6bf3b1982a99f2f79057decf	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 21:55:52.354793-04	check-web	2026-11-24 21:55:52.450759-04	\\x0299c0672f2edf99cc1fa302290bf293cde713e49f09b55ed2452e3e96bc12e7eefb	\N
66	01a20e20-3df3-7c74-bb04-b3b7db22d0d1	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	9	\\x2a25c36d82c27417a49fd5bf49f1e8542e2612a9f3ceb1374f146ce1ca5f92b7a8f773	\N	\N	\\x80106eeb5cc606170d4a88e92585638366bc420a4287c2261b1f6e552e185cd2a2	\\x7900cb44769f90104a2634fb8d0b2ee6afdbb173813d75b18b570b6bb2aef5eb6c	\\xe46d1b4a21f70cfcec9b4a1cf6803a1c775fd101d2eba5dd7bbc18364e3734f771	\\xe109d1cd55416b4cdfebc064f6a46eb5bd198892bde2a94bc66f0feba52a68607fdd1597372a	\\xbd0f5a3c2fc091832f86ec38e1ff1e7a776f21561d289d89aff52dc7f05f85c4bb12f1	\\xb1ec2d6f327570b19770c25ec837f1950b238d8afb0aa08e4a5dbd87cb336ba4c2b25718	\\x8a7de938f011cff636f7a8946e574ae4bb02375694a11bbf74a7cf4794abaf5a86fedda3629f685b37338e60	Femenino	1	Sucre	Soltero(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 11:15:24.376697-04	check-web	2026-11-24 11:15:41.799247-04	\\x7633b20febaa64137dfb3d3725d6c336a9efa5884d487d30b770814dc70ebcfb5ff6	\N
67	01a20e20-3df3-7c74-bb04-b3b7db22d0d1	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	9	\\xf9b6e5b949d780cf4cb2dccef7f572166a2e96e439d03061c11ab6ed94da79a6da334d	\N	\N	\\xc899ed87ae3fc2e088cc39e2d875be21f9c40ab75277cab31ed697f58bac7b3a13	\\x3d21fdc5c726a24c66694ecbb845ae67fa171d19096593bef485273ae578206d70	\\x11c753861f7ad3bbe19d4d4e812e38a2355f48f738a2d71ea25f01d14396fe58f6	\\x78583866b9834cc629d5c1909b7bbc46919111fe08d2c79238af5a0cb8aecfa13497cb1501e3	\\xd0cf5a3350be18af271acce1cfa7d266fc31e92e2beb76bc4fb52eadd8baf111b9d5de	\\x6ff46724f484ea7fef82dbd04cc81cba5fd7cf154342200661f9e9eef161b27a90268315	\\x7fb54941afc5532ebd64dea036408a4a4d0603f03aa07fd0b349c26afddc6f07058f25de30f77a31493e4a5a	Femenino	1	Sucre	Soltero(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 11:15:24.376697-04	check-web	2026-11-24 11:15:41.799247-04	\\x4a622f0ad02b184583f6f530f10a6fcc44e72f9995e33e4a5ea573a5658017e9dc0f	\N
77	01a2106a-9d9c-7d87-9f9c-0a47aa1db24d	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	13	\\x489d65866f12b3f5cff3246be8ec6d02dc07f29894c54828d3ef8f9de167842c2674dc	\N	\N	\\x471bdeb2b656aa6c79bd3a8bf327d12cefeb508191dde12fd5b54947ba1a891211	\\x3af9338235bfa1099155a185d02d75f1b1dab47b2cd00dd27e1096a5d554b1aad5	\\x417af27f508f262ebd1b5a1647310ec303b38567b82cb175474a6dd86e3c0a1c34	\\x7174534a825c85fa4f2b255d62089ec8a73a2a01871334d2e7f455e2f7fd92486f37930400b0	\\x9885e3e349dab19c811a2e05a2ba81bc2472a2bbb0cf331a4ea9d4f3cafe0d37179991	\\x2dfe41d53f48656ee37dde7e8df029044fb87a3b1ee475e24bdf2fc99b43310f8cd08a53	\\x4c1f8262bcdf5131826bf8f1544629d52733f04fbba249b0e6bdecb10f8c035597cde8d311c80af3df80a765	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 21:55:52.354793-04	check-web	2026-11-24 21:55:52.450759-04	\\xa7ece176823b5982c8efaffe3e084dbe223c1474ea0858c4c05c89967e4c74c25dd3	\N
79	01a2106a-9ff1-727f-99a8-cd96b402b8be	01a21062-dcb8-7a47-a1bd-ab3203aec653	Asegurado	\N	\N	\\x627948568c7c00ec2814bce77e25a28c6975f6215bb3f9ae844b2d7b7aff41b60fb140	\N	\N	\\x9e4302cbaced74eb76b85a0cfc06c511b08310626f37b9f0117c48cd6e5b0c7ed7	\\x420606d1eb59b68a77c8528ade958cfdf60d477b1529438d8a7907dc82f348c709	\\x78bd157676d1b798064059fca08bcefb9106e866b5fabe4e8483481c61c3f09bf9	\\x3e98358b1cb97852396c3f670590b49fefdb217c21723f17778abac50bc9a7d06f5a7ce69d4f	\\x7fc11b48e0dd74eb56414db0ddc091a0605f3a9469b4bd5e625c016313ccef2614c010	\\x9f95e2030ca8d1120843828411b29a5259d308f2cb5652855be97678798b4db8084f194a	\\x9f78ada4c31c5f58fa3c7f4aac1c58139451ea62b9506610c12c4e8e4f91357cb78a1ad1741319404fad55c8	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 21:55:52.953573-04	\N	\N	\\xaf1337e131df4a424cd1545865d901ced777b796c8f94ba1f414aaadabbd739ac31e	\N
78	01a2106a-9ff1-727f-99a8-cd96b402b8be	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	14	\\x0e92178e59e3c3bba69ec112bc95d16aaabf9ed2e8de18d367664e71a21ca037534315	\N	\N	\\x134d6209b6a3959db1c8d6a5306a200f0c8c925a98337879b7d68f8e4f42416d56	\\xef4a8b43e9de849a31f2cc97bdf7cd92fdf0ffa6ca6b7deb6a2c814b4d61caf170	\\x8e9a323fcca19612fb047e6b2702d269eca9a6eab3a509a6eeb878edb5763fd5ba	\\xb774299714532dddbddc0aa3ed8e8810532a1c1ce3cca90f3b3b28cdae1b8c8afa9f250e1f5a	\\x53ea58dc8adbf2ecb4d3f6ab52d1599af9f3cfa432c34911d11f605e20d44463739297	\\xbb196b41d829f26a0290d6eddb85e9f6eca2d2cd24a85287be3c941e41f1c77943e790ea	\\xf93b416cd3ef016fa84a1c0f6e88e3d5557bf81134982dfb1d1aef52f4257330136590930c0b292b8a652422	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-24 21:55:52.953573-04	check-web	2026-11-24 21:55:53.04281-04	\\x2be4e2c48b26d03df00be918a883112045498d95ba4cffe769ea2aeae86e21ada76f	18
80	01a2106f-0c1f-7416-b234-a46063d2d6dd	01a2106f-0c25-7651-b181-3723b1057552	Contratante	\N	15	\\x64162fba8ebed01828978ca0318da29239e350e3da6d0310191e93c488997a6d6c6e60	\N	\N	\\xf917efebef16de715d726985256a4d842b6695a00d20bf86eaaf8840cc2935d57d90387e66bde1	\\x5755690260feab21073e189d918c5cc19a7d70ef62fa4c0a41c42d78f553615f7648be	\\xabd80a32a60059bd8f5649a1c0dcd1ca32d615778c8eee64f8bf18a1860a6d58f7b527d9	\\x34d4babc33c8963a0493fded3a9646e4dda33415ef5a3e0e303ff67c1de803eb76076779317d	\\x4f8536131114e6c51f65b831889b1dca18d9655076a4bfdc5923d89c0403986f456773da6863186fd21214382478c515f9dda82f590e5172dd78ebf5460f55dcda	\\xb5c6bb5a98904e095a8d69617c368e52279220b6b61482679839a9c5ec0ac894dd996136	\\x2282715903ebe98b98647ad5dff6e12ba9ccdf8875a1443398591b97cbd4c9eec37e72eedfb661248302dec725152024b3db8d33244bb8e941df	Masculino	1	Achacachi	Soltero(a)	Actor o Actriz	\N	\N	t	check-web	2026-11-24 22:00:42.830274-04	check-web	2026-11-24 22:01:24.757788-04	\\x2658e26908c998da5b8d0774eec8e4cd6c75a91c1dff8789c8f29a3a14fe97f576dc0dbbb0a47ce705cef8dc02a909b0cd05b1e38277f8d8d0817ffbd1ad5a7b879d2a44ca7438f5	\N
81	01a2106f-0c1f-7416-b234-a46063d2d6dd	01a2106f-0c25-7651-b181-3723b1057552	Asegurado	\N	15	\\xde80f50353d628980084dcf309556f06537db881971c22bb41811e607348aa0679e553	\N	\N	\\xffe5d4bb92bbe6e22690a2226dce1adf79a85733de83c4bf3ecec4dc30c867fd824e0fd54526be	\\x2ab62506ee1e8b7047513bdfafedf9a23da8d428c169c86ef4eae0fe612144aa1aa837	\\xd452784505f1aab9f423941834f7609e89d9fffec46a4e36ae746b6b5985f2beef37a33d	\\x3ea5aff2f17fa8fa0e2f8eac23dcae330f17c708d37f493024b3b111291b3a559d83a476d68d	\\x5c612286f93979bce3f9ef22ea083287f8985ead1e73c163332d0933f7008e6a033922b723a3eaee2bf4f4e91e2e03f7824357b4680571a9ee339cd82e0fc6084f	\\x3c331f0b5dfcaddc2d608e5fc941f3407d443d9d7a673f1a1d47fac9ac0f0d3b1c5cda52	\\x70725d834974fe544f186a5b2ffd8e8a56cb4a153571ba7dcb9ccc1eb7316846ca8984af5d20751d600e38c29af3efb5e6c8069913cf67e6ca03	Masculino	1	Achacachi	Soltero(a)	Actor o Actriz	\N	\N	t	check-web	2026-11-24 22:00:42.830274-04	check-web	2026-11-24 22:01:24.757788-04	\\xaa7af4f8961a2a0608b7f71337f8b9fe4a57b95f1cb252c39c40296db9979dbb34ac2a5049db2e70be3ea675440f4f49bb2399c74cb21b4348779747833a7762e19a357759990315	\N
82	01a21ade-ae1f-7a2f-8e6e-3413fc3ee933	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	16	\\x1bd0f4044159c1baadad83adbece4aa764fc0aa70558f7749a1423cbcb3ce3c5f77bbc	\N	\N	\\xaf47808937ce3f9bd5b3f614d7ed7fa4abd5cba90f13884834817275690d6e6decef	\\x33e6052db6d345f16d3ff1d0a54600758f73b59f25c6d6464a58c7440c3752c43918	\\xad26c3c499639a7df8572b39501594dc4687ef6a9ccfe3f98047b4a9d04bcb97e4	\\x2a5dee6432061accd09abaa9e04789bf1d80078187cb74cfe3e4c55dbb8218075914edbf9a92	\\xc2844a7ab28cec0ed00edc41387d31786faa17d97171d171138d471afb86427287c70a	\\xd7317639a1a23cf0e36b1f956d392bf3245856dea70988526a8808c5225ea423993d7290	\\x8e82d89e0b473f69448a674683a7b41e56ecf1fa273199fa8f2c98b6820fffe6f7b2b0efc14baa78cc8fa6b2	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:38:51.556392-04	check-web	2026-11-26 22:38:52.039787-04	\\x61ee8275b9fde89aafaf96bbedc4345f4c255ddea894988c60a5c12ed376d8232252	\N
83	01a21ade-ae1f-7a2f-8e6e-3413fc3ee933	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	16	\\x3d758e588804821206a974b874bafa36358225568a95221ed47ddc226da479495c16ef	\N	\N	\\x8dc7bbb1fbde82b12e42f37f32553b583f088929705e4689646707d454e074ffe37a	\\x744100b1eae4a445892b4791d9e053619c52ea6d3d78f8d6c75806bfe2800cf6394a	\\xd3327fe789d9fb41d8d146828145356ee313e7efcc916af1784c26bb38b0608af5	\\x100feb5bf0c07588dd09fa80a5c6e36013f2731dd802985cc0e3a8a86ed7d672c063efccae02	\\xda839e6efc41519be96eb4c157095ac698015088ea95c6e807af81a64bf3aa6ef672ad	\\xb795d8d66a3b891bd41a1878a2a99765f193283ca2c1bf999bf2f09bd9042bc6272316cb	\\xd9234033ec95b80b6a3a5b5a33a7dd8b012e52ac18f195d10da0f99dd134b9d7e7a84ff1d8a0a3478c18579c	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:38:51.556392-04	check-web	2026-11-26 22:38:52.039787-04	\\x10f4c9ff0d0a5b3ca892492e88928c7ddfdc5e734acc1bafce0fd762a709f4cf8490	\N
84	01a21ade-b560-7de8-b793-f4b0fe43e32e	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	17	\\x961a5f1a758f2f112ec88569ef4b6d6f974aa9cc93f927e2308c3d23b03b848e098ed2	\N	\N	\\x52cd295672e73ec9c72bb1456b7ad692b742594804b241802f9a20b761f7c20966a2	\\x813156467d83f6e5c9801915637f248714cc32e645992bbd6d3c73672d55e23da7d0	\\x14b9128a7431d9964b48190423513873fa6c197ac1b5a72b912cbed76fc8e46bea	\\x8ea24195de86ef35c29a1ad5de9a277b199a37ace7b230437c7caf9566864502b40fc4c21900	\\xdda446726ea2f922721b09eacb2769d70fe809df489b241e7441ce561360de3730f087	\\xb18575f4ee771061c5ba320739a82b351000b1cb330338955e30532cefe170c6f79106fd	\\x05ce8cb67d9dc71bf5e1d26e31cc5239933a8ba49761753d17e45be61580138a87fb572a24192d5b01c686ef	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:38:52.775932-04	check-web	2026-11-26 22:38:52.817107-04	\\xe745d3607f4e2ce9567bd99b14dd99a262d69683d5c598a56880671294a201436dcc	\N
85	01a21ade-b560-7de8-b793-f4b0fe43e32e	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	17	\\x4f562622f1a1299d7c592c5fd767eba951185ad4f29f9b6c0cdfeb01e6bb8da5744728	\N	\N	\\x47a42eb126c4bccc17789235363cb2890f7fc2cc4b3e256178c51681fb1b8d797c95	\\x17e1881e54e71602822d9cc83d18c4dc1e9c0bc215000756b01c19a17c8ebebac3fe	\\x843a660916311b2252ac680d30a5b276e26e8f75fbb8702202ac365fae8541131f	\\x1c3b7186cd56d0f1b546e106f2c7bf28df0d91b78bc55568e5aae7d07286c3d8ef60a98ee191	\\xcfefe42240fa04a3519ecebb69a5892d3af8f42be7534b8db80f1f23af7dad039be3cb	\\x8b2f25f07b7c9c54efc5393bf94ae87c3ef4935580bf5de0db94c72feb620fda2f765b0c	\\x49aa43ccfad09915e7358b32c3776db92e59e64c6eb2dd7d485a3a04f8f2b4f00a3b9c78ad31a0e57148423a	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:38:52.775932-04	check-web	2026-11-26 22:38:52.817107-04	\\xfeaf856790389a156d86fdb3b8ddffc15214f5248d92497c3f36571d078c4b23de12	\N
86	01a21ade-b789-7444-b0fa-8119e2c2b075	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	18	\\x48e11891494b88f83e3ca25c227ae6a86858f9f9f634a72cbef7b080fb015dd8f4e7a1	\N	\N	\\xfe992a3d4e3c198bb1681e662fe9c48c72757697dd66f21e8185c451ae4a4d08434d	\\x8ac4fd6153b25c40df4c35b731658a102afddcf6e285c8470483d9db0915799f9a9c	\\xa6eb06516435ce60c17cc309d54225c6a05c48fb0914aa72ba952ed627d61a5474	\\x3d144ac84a4961bbbb93e02f208ec266392caa77702e2af2dcb32a8d6f5220b3e4cb20a53d07	\\xb2e802f03d2782635b7a13b0246b7b5f93b3a2c08806ab05504d6103dab285f5d2358a	\\x860d0bc58d0a7a5954b2066ef06a848fbb3621bd5ddb9ca9dc207e59a09c13dac00ce033	\\x355a51bbd575e657c4fcb2f9be73fe4102f1bbbc24e6f97bca74e41c6d15dda35b44ac3096ec89d2b428551d	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:38:53.329352-04	check-web	2026-11-26 22:38:53.383208-04	\\x40f4851715a679dfd91b88b666beaed25e18ef07dc3c4b00db0e3749f767084d83d0	\N
87	01a21ade-b789-7444-b0fa-8119e2c2b075	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	18	\\xe29d95272ec6184c6eb686f33224610869e35eb9b6cfd243f581c5c53ba6a17ea93f8d	\N	\N	\\x72d65a12bb86d7a41a4cbedf28fcfe23cd14e33393d16f6e5b1d81efc49e28ddf70b	\\xf8bbf681274ba78588d463063cce9f14247f6a0aa98c9b1ef299394ca1a2c641138b	\\x39c576ddf3f99d96fb8f5f39e5fb7932965156f42fb92c3eb5ddaf7aee721d3672	\\xce671a2347bcbe93d64ab3455f94a4993819c0f3346b4bdef1080a284774c890e5a641b51740	\\x8541d428fb36e4ce0e6c16c57e1e2d80f360817fe8cd4606488d43da3739155174963e	\\xeabafe71e284d65c69c5822bcd4aa26c26846e67495ec728b10f6bae388f570d1bda8ea5	\\xa52f48688ab56ae46352a153e162ea3e99ef1006fced89fba7fe56e8cc39b65cfa5269e10b9c2663b49637ac	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:38:53.329352-04	check-web	2026-11-26 22:38:53.383208-04	\\x8d02605c3c28e64b5a6753e5d4d93799174d0711585f775faaaddcd372d546891110	\N
88	01a21ade-b842-7182-bbc0-406bc46a732e	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	19	\\x5b69a5fe28382ac63a7f47b0a3f1a08fb9fdad79902ffc856a64dfc447bdf86e09f243	\N	\N	\\xba1f65203e6f11054cfbcd7d4cafca9ebf5d4aba4bd430888ef1bd41c48eee062b02	\\xf927279216e61e9f9756e25ae9b5e0e27d51a87ce92e9300620ee3b314e451601ac3	\\x47303a7304f0563b55b68b2b451758bbff02c7a98adbc4435a4f2297172dc62c95	\\xb044cee216f0e37085ab447dbf4f8e90129101422c5b17ff5670f8b562049c1b45be7e1e970c	\\xef8c10778b00b67ba586ceafd9f75cb00f737f10487833ba20402fc84246fb21d5a3bb	\\xe6274bfd661e0afd2ac54436afaf503a4e028307e83d46671dfefdfd8d700e815f31d67e	\\x3a7a58303315baf2835318b00e7b19d601fa076c87925e55d7edef8bb9c9d4d805666b2520045f719cbb0d03	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:38:53.514436-04	check-web	2026-11-26 22:38:53.555046-04	\\x542f8e0f99633a9bfd7a44987d57d78de3e936caae91ba6566100d228e26631181ce	\N
89	01a21ade-b842-7182-bbc0-406bc46a732e	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	19	\\x6ef25b50e75b6860210fdd3f016bfefed9b78e8c86bf5070183ce1afefb6c8d5113de2	\N	\N	\\xdaff9813d539a8d7dcceadbe91799810c1b07c40d4fe68617df7dcdf0e118ce8deae	\\x35ce7c999cba3618772db09d26689fd697a8382dbf17acd32a63cea243d13cd214e1	\\xd8fc6293deced1b728e32ba9f1611f996d713b9bd6a66d9e4c6a48132b2a2fe05a	\\xf8adabf5ffcf68663b87c5153f5c18804eeb57dd56ff93db01a9dbe9d72470041beac0df89ce	\\x8085b9b4fe6e2912cb071edb4f265e192d174dd52be5f3d718aecbce6b1b2b8e65397e	\\x1fd72b974295b9e10652cb248218edd38d1b333269571cabf7489b5fd883438f242cdd3b	\\x18196d24c748094502637aade4d726430305d14f00263f204414d35d37dd23158728b7670cc78d01d6a8c633	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:38:53.514436-04	check-web	2026-11-26 22:38:53.555046-04	\\x17c4030b90ea446a3431c55abf4a6a46dda7a1428c278b48b1c9c48a26d4f2e91635	\N
90	01a21adf-72c0-78aa-aa2a-49705ed6622e	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	20	\\x20273156cd0c81732192db41bc7e3ae397e88035a05b43718d416ec09e426d661fbfb8	\N	\N	\\xd89e25f8c08050b009825d1dd976787bacd772c7295bd4ba3a99504df4cdf20ced3a	\\xc001236972994359e62defcc878aef526009f121abc6313559959af92bb8f8983614	\\x3d07c59aec85a3b9d89dbe1720fdd4250877abb8e5723be5d35bd3241c5e9a4165	\\xbfe7d0437c505a900a9af8d9e7576d87dec32122b356c5f993de8e0e634f81ab9b219b511711	\\xd6a88442684982c4ad970d6c62849d590f916e7713f9acfe0790ea5a85fb404877d963	\\x2ad00cce444aa9a805bc03497a35b1bdbdc660bd74d3c2b63822719dd8d2295c8358a34b	\\xa0bf466d4675ae31597fd0153af3717a15fa944ce0fc6d2402d6752bc4df0c9bd2e0192919fd6cccd6dd6bf2	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:39:41.258848-04	check-web	2026-11-26 22:39:41.328124-04	\\x3ca8bd2f8ff3b6c5ec363b6b0b8ee99806952d02303fc1258fab844e348e103370a8	\N
91	01a21adf-72c0-78aa-aa2a-49705ed6622e	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	20	\\xa95eefbc8b97d4f21da6d847ee223989d31e3ad6acec2219bd91eaa3cd5ff6c0b086ce	\N	\N	\\x27c94e53b283d9401ee5f9017f5b8496d99ca2fb5cbb76f3db466ea2c2a2013d11fb	\\x4620043f19d13bc494e373d2f924f1ebd48fa3d714f173c8ae4a37341d0b67924f9a	\\x0ea0c447fb483a3f0ecfc8ea0d6a675aed8a9bd9cac816811d539bc955dc7ed0ee	\\x1b8e4086e262cda75607f18843a6bf638378f3be496197c9288390be3bb1a9b3f1c56a7c170c	\\x91f2f7028611f2a7c2c97ad5a4c79d26bcf26af1d92ca3b64ab3ea5745f3535a4f61aa	\\x581e20452142d4c7d30aa2ffb61913894776aa639719af94453cd12c0602f7ab3c181008	\\xc8397021842e8431b9d0830d5a2f01f8f11fbebed5eb1dc74190021a7c56d9ce9dcdffe5b75df5d7775ca3f1	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:39:41.258848-04	check-web	2026-11-26 22:39:41.328124-04	\\xfcd914094e77f997be1e436e46f9118baced5314af8dde77afaed4efb92cdd7367ee	\N
92	01a21adf-745c-71fc-8b96-1f7bf5c04144	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	21	\\x3d50a7310c455d5fae9ae3ab50f151e3fda47eeb271f5f8a03b8eaea903897f2ca7cfc	\N	\N	\\x7ac553c73ffa112816b1f94005c4c644a7b0be79969d19aed4da64702783f422c873	\\x76c57d9ed235f58d48efc34ff9409370960d7c50b8051b4e065b002c6e9086b572be	\\xb6f692a417cf3267c1737ab7a8c10e84aea7701eb5071294bbb70be0fe106382a2	\\xc6e2c690cbf5f43b163c0a91dcf257cce14b61a03e0701ad542f9bffdc04538d079122d42ebd	\\x708765eaaf88adac0ba2c458cd7e2546226d8b2d54631a7804ff9485dd5238d6a8bce9	\\xf410cc4461922b7600eb64d575e788266d5a082641e882758a6fea73306eb04d24fa0cc8	\\xa7abf819c67db66d5af3f1f38773ac535beb43366bb733954a118459b1a0a07aab9c401bfee1bd3deaf39f1f	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:39:41.670469-04	check-web	2026-11-26 22:39:41.71617-04	\\x03813de8f524b224fb9d3ea78060db426287eb787241acf50800f9be786d707f0061	\N
93	01a21adf-745c-71fc-8b96-1f7bf5c04144	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	21	\\x72945756872d9579e5b36c51b69012997d13a63ff2f966b47712a42980376439512e2d	\N	\N	\\x2bb293c0614b046f9703bd786818d09fd0d48e2ab8f960910c5f686306172fc44890	\\x86ae50a18ad6a4301366216a0cf9082d8147c6784614e0bd71834aad4b0a5f81fdec	\\x6d41c93f01ee4fad162829bddd60249cfd5483be7b9257c0402c10071d795c0721	\\x0df29811fdf211b612ff764e172cf81cb9039dba615ae4e14a17a471c22d0b7b4ad2f6e7068a	\\xd649988140c24f13d1a7d608e5607a1c6463448c7ae3e57acabe2943cb12f8afaa6c57	\\x4c0b9b315d3bd20e4a4db6fe95654476cdb9e449c475bc6fa6f51940e09ec7dbb5859e0b	\\xf723d444e655f921ada0ebe0ebde25c2dc4a86e19ee4995d4aaac0637dd8a493942dc88eb23a7c98c11a51a8	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:39:41.670469-04	check-web	2026-11-26 22:39:41.71617-04	\\xefea7bd381ecc23a46dbc07509ac89c34c9695b80b331bd673377f19d5b064297fb4	\N
94	01a21adf-7684-7648-a670-64d5b813cd05	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	22	\\xb7ceb4c539b6036f888bed35562740d5b04fe7b5160195b134e3486f0bd1d0c86f0528	\N	\N	\\xbf004838ad9d60476e99989a3862e24e0e5b9d1c6e6f32830beb45cbe84bbf34e83b	\\x47b84fae70d3a8e8c69a004355ad047c2f6d13ccbdf9d62075ca427a970ab7952e6a	\\xdb7307c2ddbbaecd5d6f2ac37faf6171fc4eef90695340d7a8097fb84869dc453b	\\x179008040409e7934dae0b5bd3de0ee2d733cfd8eb28b2f98acf7f20249d4406cb1a0c39fc7c	\\xe30551b52f60f371d6491fbcfc58ca47340ba21ac8367d61d4826f489a89b1aba8a434	\\x9a4e9103b0b14a459ae19c7e94f0c219eef5d6174ee936f9eb4ae6926101c1c705ea8060	\\x22a4253ba1b7541dc1a530c7cf96fa20da2c3869b2a482a0e77ec413b5a93f9cfb9e4604a0c2ca6c0a1520e0	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:39:42.218451-04	check-web	2026-11-26 22:39:42.258373-04	\\x27e6211adb7dcad3ca5f4f5c3d0d47f5291366cf17510ee2d3da092d3f1e9c039e99	\N
95	01a21adf-7684-7648-a670-64d5b813cd05	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	22	\\x79a7265974107d68b168152c7b6000f2d68ab93f8e10a0d9dd3ddc2e17f2b40a3ac0ff	\N	\N	\\x3ca634243b8bf29d9e9cf91e98ef0732fcec7ea0fa39b5b36978d87572d0ee7e795d	\\xd04a8a155f1d2585a02c7fffe91346a22daba22eedbd43590eba386cb11cf76635df	\\x5503ec6557f1544a428a383c720bc4d2ad3adcbf08c9f22de263465730ed18161a	\\xcdc1028f506bd06319e666b34d52982870bbb8068c3571ab9e727d7e7686836c7a60230f8dd7	\\xab8423356e8badb58d4af339e36f06730aa36c9410878ac79459328fe6b482d9d47d24	\\x5e123e263b5319b9938f66afba803604d09dcf712698d0849cafd357352829b2b1194c51	\\xabd7f74aadc045884ba2b789c95df30d4de0c43805a02d03b92e4bfb69cce7e15ff606f4d5e10b10f4905651	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:39:42.218451-04	check-web	2026-11-26 22:39:42.258373-04	\\x00b45392f9df60416d8343518ba52a49ca154f7cccd514959e63e46cb85cc54642ad	\N
96	01a21adf-7732-7aec-85e3-200704037977	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	23	\\xd0d55cef24b9e04ad033f0d2490b1618fd6d9ef3db0eb21aeefcc951186f44a1276fe2	\N	\N	\\xcff001a41ba4418d4f8fa36ddd4e0b52528f1127390117434745deb7169c40858452	\\xb484ee7424b23874ed8bcc1ded7499de9b901a2fab0476ec564443acd4cef453aefb	\\x3cad9ac80903ac8e64af2311b1b0849043f99237eccfc3c37723911e956ff0ffea	\\x88123c890986a199a32c6812116d88dd53545cbb3a4b3fc00fa1059e061a660a70326ccc784d	\\xc72746c36b0daa1187491390caaee46dc4844d605f8ce27eb6b20ca49babdd10ebbf47	\\x64e7dd4c361193ee03960933495ec01ede5e4ee561567f4b4800bcf84582d6a7ff2e4220	\\xbeafa3168b746dc175d0811846fa740ce0d0619ae29038e699c8e328f806a7cec90b3b5e6d9c68606d999315	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:39:42.392193-04	check-web	2026-11-26 22:39:42.44245-04	\\x9e1389aaa414c1ce390cd3af115f2f3c735fc3f7e1a233fae16bcb2ce15b6a3edebe	\N
97	01a21adf-7732-7aec-85e3-200704037977	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	23	\\xd544533b89eb2bd4cfb4643c81eec923cfd96ec742618aece0df2725e53c67a28348ed	\N	\N	\\x8a5936f37dd03d26ac0573c924295b1c0c0a76a8d28f1ed770c9f4409a3caf75e1b6	\\x35d033209c0047285b21d3225660f1ab7f881057b8164bf210f75112fa4930d44687	\\x804b7380f030a1bbe85c96e3c1ff46a1fa31b0208837ecfcea1f26745993afa8fd	\\x21fe8d906647abacca0a156fc42b2b0ffdaffd10d94168c4cb2aaa646e2266275bc65189894a	\\x515503b1693c6f24574b2001834208b76f9c88adcf78a7b0463fc1b79ec948a59193c4	\\xf17cf3c44fb8c4044829f9b96d416a85850e96273ac8dd1fbef431a775cece80324f24b1	\\x968102ce452ce728bd6f1ad0871994c007ea9199e3bf6300de6202955b66adb7a0881fef05a21a222d8d11bd	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:39:42.392193-04	check-web	2026-11-26 22:39:42.44245-04	\\x8213d70c973f2cbf9123bd530f9383d2b37ad7395a32115201e45d253870273d3a31	\N
98	01a21adf-bec2-761f-be0a-003098b81181	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	24	\\x772dfb40de2ff16ce49581d9be85ce8d856f729a098f8fb2a512bbd0a1d6ac383217be	\N	\N	\\x151630cdaf55948fe9759153ab567adf58f60affc74b5dd5f6ee6dca971f026605d1	\\xd5231827457378d13832bb94ea3f2d16347bd4f02511a33d3d61c7ba37590399faf5	\\x4d7bc9f965a0aac37d48cb1a5fc05a86d141495310d6d970e421752e3d96aaa6e0	\\xa0ce92e5a1df0dcb9a407bac23df157a33ff1bc225234b87342c123cb0a734a3c9cf9c769c76	\\x64f1d0322e244084b3791e888a1bfdd68690635a8199f5edc80683dff3e06718c84054	\\x87b1e9cd69aae8babcce492afaf77a7667f1999bc69ad49fea5f849a8363d9138fbb473b	\\x5d447880f63dbc162e8a2c03aececf100adcddfe87007a5f884da73f8d14821335e8532cdbd235be5648b166	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:40:00.714839-04	check-web	2026-11-26 22:40:00.785627-04	\\xb8812d47c83ce9422e4c01e9ff2067501fa1d043432e873489c685aca65e595ada77	\N
99	01a21adf-bec2-761f-be0a-003098b81181	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	24	\\xc3b1711bfdcb35ea5ed61a612c506cdefc0b190e37ed266adc5e6d81979e6a21433f4e	\N	\N	\\xbb046fd69eb4c44d4912bbd3f75fe1917bb226e5b83578e6b6b0b72e0dcc7e3f80da	\\xc3814b046f2e72376fd6d5cefc07da7c7eeec4e516163119151da159f7ddf835b6b8	\\x15b6adcf5ffa7bbfd5406c15f16b9d3a794ec991d68f36e2a6e6c14d25fbeba0d7	\\x07b197ff2f59c5e52361797627dd28fe8da9a5db8592a7a6099d87774d53744cc06a5f8b1366	\\x458861eb921c0f030f027c8e2ac89c4f3c20c216b86287d39e781bd7f898dd3c1acf84	\\xc372aae9ab216d001a8960f4cfc278650aaf3ba4dde83829f4fcc3ff709d0274a39a64ab	\\x3cdfaf73467b7f86a964d95b3e75855a639c56dcbe8963a8de9a53c00cb38929ce79883fcd54ba6e846c9637	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:40:00.714839-04	check-web	2026-11-26 22:40:00.785627-04	\\x101e8417e7d7e70afc509edef8bdcb92888f63442734828ae08879b9cece440868df	\N
100	01a21adf-c099-7e02-9db0-42313e01b062	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	25	\\x923074c90baa89aaac0b766409925daefe1061ba013bf746e1726ff9cb7c8cc3594c12	\N	\N	\\x2981850672d401492a985e4f46e00f64c24af6d27c9a3ce6f8ac6d7c13bdbef6969f	\\x23f0cde07c8776cb8fc7f904714f472c405ed14cc18a5c33ac682e50e16dff6cd9c8	\\x8aa7519fa1049af4ebd05f8b502b358207049bb27c7ec77cc0bfa4e337137677c4	\\x105c169cdf571704271bc415fd52629fcd4a86613a349a319fc433e14df7668c4e1d3276578e	\\x8987d290681219479a702e09d13b569768aae7d44843965764ac5872f863081500e434	\\xe2299a4f27ed2f74c4d817089ebe825a2b2a08eec105f5c73a6a1e5fadf36e3b2526fa99	\\x40c0018ef9aa340b9a9fc1340ba113e31c1162e3c17b1433bb0d2c9da8325b2227a6d9740629f25553f20f32	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:40:01.185535-04	check-web	2026-11-26 22:40:01.232053-04	\\x2505a37cb9f2a1975c38c76502baf089c6023cd10e62da7b59f48feec5930c2fa9a5	\N
101	01a21adf-c099-7e02-9db0-42313e01b062	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	25	\\x0fe641f5c71c6daed7d93e9d56867bdb493f10a03554f1be7f887d7d8c2c3fe96dcf73	\N	\N	\\xd23feb2a94b0d141456d909cd7b99503c52c5a0e5d1c7d8e93ede63b778a44099282	\\x34ee289aeb59f5529afb1e6c791cddfdbbf8fdf14c3ea138c45aa353bd6c01322394	\\x58b105c8b1cebc111ba972901026560ecddc27935d5708690c803992f062f92e68	\\x6d5ce3a9fc1c2cf2e128a882bb7ad665f4f2b72d0171f7cbd673ea79757b122a1d06278b650b	\\xf315201b3ec364eb3becaba21da778cc0e619ec47e78661f8d1d15cccff790f44ecc0b	\\xad3efe41eaefc268df8e326280d19e902c3d57eb65500faf9ce30c1aeea4983fd510c083	\\x8694434c2bc7165d542f44a14162986b65c45a0f57140bc03ed8ab1d5ee0f3c51d968e4d79610f762a4652b3	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 22:40:01.185535-04	check-web	2026-11-26 22:40:01.232053-04	\\xd767c55bafec5b6fdc1f892b54cc4bef3f3a2ef7d1dccb82d40e7b026b1a3fd04427	\N
102	01a21af5-5326-7569-a910-44dcf06043dd	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	\N	\\xe0eba17d1be1e5ca7bf9368f2048055ce857168b208e376883f3a8cf74c65a5cc1f35a	\N	\N	\\x58bf3eb9357eacdb3b24e9a172cb8d8bf316dbd5514a6a5afec695ef58963e9fe5ce2c514333d961	\\xacb4d1ace4c585e13272e58296ab92ebde1bfe88d3aae11bfc9a313a3c8909b0bacb178993	\\x94595616bb7022706280c8e515fda835efac8d8a440cbb77e50c557b01d2e111429dedd0	\\x64f57b91d53d0f13c93d13314b7c91786760e6baa053ce5451e4d7db2e31785963ef4de29a98	\\x32021c798beb2d9478cfb9fa5db394c0ee2d5335f95eda303839482255391dfe37192f7cd66823b32ce68626fbf1e84024e3ff0bf5f042c56dcf2f0ce76758ef	\\x8302b6811fb837830ea84a5fb7bced43d776795ac45f69b37f92026e7b934f99466c69a0	\\xd58f0d1b2eba0c6d4f9f579f58e08a54b5cc526f0a16f69955a769448eb420dc6dcc45105ffb189436f22d163c9433f120d02f5e1178a324f749	Femenino	1	Achacachi	Divorciado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 23:03:35.001002-04	\N	\N	\\xf96cfa79265583ac3324ca447b8bb63cd262e6b144c9df2ed85e3077a527056d99205edb4b26e80b8e02b6dd63d69fba985cfd4a4a4e797744924b08c70ffbbb757c261482bfb97ce3625fd3	\N
103	01a21af5-5326-7569-a910-44dcf06043dd	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	\N	\\x80bc06232001eb07f178edbc0fdb3070f5bc1e6ad8ee3a89388bc26b31cda80c7a5e1d	\N	\N	\\xa4264fb7290b6ac461939ffb12bdab198af69e361eb3d8868a4503ba39ffd587e111512eb8fc853f	\\xc873cf28e6f50bd2516130baa4e4ede822f600d113c56d40f3525ec5bddae9b16a1f5208cb	\\x36e91373f9cad75daf8f77bdce8b6478fdc7294dddfe20ef8bee0a25f69f4e8f7ca94d6d	\\xb17d0b5612ef1e99394ced937a84137c6872ea0413e9b1cebf6963ba0abde45c8c87a1f1cff8	\\x572ab20b0a24ddf0ee42fd7e9a6e0dd4911baf4838f3de8e83a5e81abb1a5acfa4e19b8c9efa819cd518fc3855baaff5c08f21f8c7069ab2d8c9b97eab442401	\\x44e1b526d7d91887918da17b79db7b1e7f5d10658947e1d3058773c2227c8a05db3fc219	\\xc355e9077464408fdbd4809b4aa050e09886f9598e2f1ab16f93415f99c22a8b4bbcb4c5d91afcb05ee6540cf1080fcbb7f098b9d40d89d1f2ae	Femenino	1	Achacachi	Divorciado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-26 23:03:35.001002-04	\N	\N	\\x806fec8cae3f6ee670b3450b41c97044c86767350113d48fee33f9b29e52f59042b93634b78c08780c8bcd03a95d23a730def79b5bd9b307aedcc7e34e99180eee88cde7d753f8615303623a	\N
104	01a2221c-48f8-7ad4-b3b9-447d147b0bc9	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	26	\\xae4ebfdc710a85b9f50bd22d9b0a311e15ee950b6dc706583ea18d7d2bc5273602f695	\N	\N	\\xdec6dfe5c31c99973581f419e82874883450ea81985077775d0a58d3da7bc4a0a6aeec0fd0a1574e	\\x06eb09ebc560e212457c97ed084c020cc1dd9241ebbc389831be728079412da10cf341c6ba	\\x0cacefe7322b9a391cd37d003cea65a3f43d5e332f83e1df22871c85d8d089695e04a7e1	\\x0032005c002b026e233bdbeb30319168b6f3cb6b73d79fb2d10d46e2d01a3fcf9460c80c08d5	\\x2bee5065028c948bf9106eeef2f78768f2697b45c9cac3dcef6a379e361e349974aa4bef00aa430ced7c815c69312f49f4462325dbc1c75340d3af22fc3f8a8f	\\x8d46d62f6756272341b26c27db8f2c2eeed853db5031ff348008f31e747a450454dd8ea2	\\x1e3c275941305b16f3fec19412da58b1202306f61211ccf341035f44bb13496efca9785198e959526dc81b7c2b1523a86f3bbd7db81786f974dd	Femenino	1	Acasio	Divorciado(a)	Estudiante	\N	\N	t	check-web	2026-11-28 08:23:29.175336-04	check-web	2026-11-28 08:23:45.050717-04	\\x80ff6e4af8a85a0fd46afc7d13081fb6faa7c80a3bd1c5dd4b84fa51bb2579e70a3b5bdb7a35343b2bae9026825af67a102c3c17a9de42d17ccec44017d68a3b1885a33e4a693293fc28eee4	\N
105	01a2221c-48f8-7ad4-b3b9-447d147b0bc9	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	26	\\xe9129b9bf2bdaa24e1c5c0352df000e3b6c4548388b721741ad0265afd71388645df10	\N	\N	\\xa6bcc837601f1486c5e87a06cd6b6e167e7b32fd8b49caf3d147a1d9a077c97776934464c9ff7067	\\xa4a65e9a0b970d9091d9bebcdf211447af8ef38be2790a590abfbc6d18576435db21d04aef	\\xc020b4d1f27c0cd2dc6d2f588077860a81049e184b4c9070800c219c350c5ca8315bdd20	\\xb98f0611dbec5ad17f4dd2449331a59ca2c93890286e18175e8c3ee9cc8ae51b3592e9acee16	\\x8f28a344af791b6bc7d1aaabb4fc1abc76441ce75cb6d56e90d415c717dd22efbf39ee2978e084961f66726e5fa6fffc0cc5923127571cc499fe3a1d15c64368	\\x14414f66b1f1717bc3dfbb839074d88d5cf9bd5174d85cd15618e3e7a825d047fa4fbb70	\\xef1de0186229c039dd8b0ecf9d9bb036864d788f7b0e134b41a41a98e1f98a746a88142ff5673758c0346ae0b2faa7a7a77942022d6a207f6a18	Femenino	1	Acasio	Divorciado(a)	Estudiante	\N	\N	t	check-web	2026-11-28 08:23:29.175336-04	check-web	2026-11-28 08:23:45.050717-04	\\x5c0e52fd4320c703409db143db4c3031174239f8b450880f7b12bbcbef42ce33c40a33e5388d3c748892033b4f951d4a2cbdac25484418bdb3e2234a3986424c622c79a86ff0f083586411c8	\N
106	01a22a4e-b2d4-78d5-9bfe-cc12f65724f7	01a22a4e-b2e7-78ab-9445-5a548cc19566	Contratante	\N	27	\\x8e451724fd3f017a9a55f62e47e75672daf658142f775c9df7fcdac3d6bf7aacb48e5c	\N	\N	\\xe9e5f1f0198e6d5c475dd91789dc768797fcf22115908e0be05614e07d9c0c8ce4b152e5370aaae8	\\xc181a8f664ea903dbdf3e548ec974a8f7a7c125af1954ca5902bfbd57d9e91ccba9a5bbf22	\\x6c5074af497f9c338acb526368eaebb71bfad953566a0ac78e4b6b1a76cfb80dd5d37c23	\\x3eabfb2d8003213376ad153a7f82fc76c49d7f57914557ae4f4587ddb052de806ed861654386	\\xf010b9f28377d1d5a94163aae578d57d0c2dd19525a00b3efed8ad3d7e5d97c575768a2651064aaccbbca9db92edb05eb8551b27c632c9fc4653b354d71e9671	\\x5249ed9db0480c179c182b48fe205ef53a8e96112089d3d63953f43b86a090655fa3ff8c	\\x34b3d63c17bde319fc21b72d112d8c938b230895ea12962a26b18f32e61347ab275e48c4ecdbbd762a8396ef37a6e3530b80fe6ff45590621e6e	Masculino	135	Aiquile	Soltero(a)	Ingeniero(a) Agrónomo(a)	\N	\N	t	check-web	2026-11-29 22:35:30.995134-04	check-web	2026-11-29 22:35:55.731839-04	\\xf679d7aa92cf9c429148f72763190ee986865a4811227224235f52edbb5b096da45dc257fa09caaeecb38b9cc210042085bfc58550cf1b228e5fd5dc0d18cb7b80185222961d333b047f7f62	\N
107	01a22a4e-b2d4-78d5-9bfe-cc12f65724f7	01a22a4e-b2e7-78ab-9445-5a548cc19566	Asegurado	\N	27	\\x2d076ba773f44e162fe997f029331513a6abab370e396bbdcf8bcc85edc7bb32b6aa5c	\N	\N	\\xbef53fd21a698376519f08b80011726ae0a937d1c763390d3ab9a474059da3f4f7c19a1080db2541	\\x44fa52c0f92b3e9bd176d6599adb9032c252e6ea5ec79787adba6d0dd20b2d25feed2968b8	\\xa599a947ff3fa567c9a06e47bb24cb0ed80a22c6105498887da9d82fb9085c3f69f4c2f3	\\xa9b751cbca2e6e2c50b24e7a4b91ace8c4b4de322649f6c821cc902613b84a6df03ea0f6d3e3	\\x30e6d46a840b1fd59cf3e87d0660fe25993c214856cb976150e02ff28a469d9d3186043240db70a28961b20b76ff4c7b350cd03aee2a040b051949dbdb3d0875	\\x650bf838fea86da42553387a488d08d27f7d5327dbf300fcbcac7b389b0bd8a81cc5c19f	\\xee2f8685630f54961b359dacf5744b3ed40c891542567cbbeb7334334c919b64d9d24d94bb6e9df660e52fe062da272417a5e75478f9ee0d25d2	Masculino	135	Aiquile	Soltero(a)	Ingeniero(a) Agrónomo(a)	\N	\N	t	check-web	2026-11-29 22:35:30.995134-04	check-web	2026-11-29 22:35:55.731839-04	\\xa9482b88860702dcdf7cdd9da17c7181638eee9589c5ac33026cd3ae8d7a87d3946cbbb7f0d37332bf2c614cb318a24be4b44a3d1a9a917b9f1d7b71123f47c31ff076d6aeaefcc498fde124	\N
108	01a22f0c-9137-7cd2-aa9b-4b64000a2c00	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	28	\\x4c04c52e90752176893b5a9c6d2a391c8cd119f747f92931f96ec90428cd4fdd33d11a	\N	\N	\\x35760920bf05b7d5f48976de00f29a5a199cce84fb375190b46c8ad6a803bb3a35114b5033f18981	\\x0826c472ae4587db009f4c73fef4ce963ca9043bc2e499b61ec5239f1b87d633ce9164dc9b	\\x1f63e9cdb3573d7b74ad4f07c8bd0b04253b8508717f8a3538b69f7dd135a19b4257a610	\\x3afd49dc5f529c3539c94c2637c1d787ee427d412144a482a11607983f73e94e6db7442d6ebe	\\xae805867f1a37551e328efcbb7db992f43ecc032d5488f97b67eeec2e7ecf291d922208f8c7218ef7df08b769984da0e643c8c65e9b9d061a6d5e64f247d3f57	\\xd485560193849d90917b54f2a244149c6e4ffc41787d8624be55b21ed592c5c2532fe203	\\x38a09e239f3a0b189d69301d7888cf9144677ce303a279cb90eba013ff9a8a50443ee7f0175730dafe35a6cb81f0e8fdbd65659f71a5da495e6d55cf	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-30 20:41:23.08449-04	check-web	2026-11-30 20:41:36.205796-04	\\xc38a91e8de4ba1248890b59d2bad3569e2a50df3418d942d762e671b72d0c72a44182cadc124f72870d154687af0180b8f8f4b91e12ed05957bf2eb82b8d88a663cf48d570e0ae8e05a84a50	\N
109	01a22f0c-9137-7cd2-aa9b-4b64000a2c00	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	28	\\x9fc7292cbd4df3687bb5a02e05f2a95c2899edfc057f2cb852aee13cc3a36dc773352c	\N	\N	\\x80cbc5dcef9c30819e3ea4b23d4ec0c965afe260a8bd87de993ef929a2a24c66c7c77cab9ad05d17	\\x4827ad075f47b422d43070c58ad7f7ba89fb88daa0107b4f076aabac4f7ade5ba5253e2f7a	\\xbd68c96270149d834f9489ef469b4d8fd872931ea5ee7a9d3566b97580577cde8815c603	\\x370177ab1f644def1d290297f4abdbc2c586f924f9485342a38cf7ebfae1595e516efc45094a	\\x3b1f6cda2208cfd74e13383aad851b0fbeeb80099713c3581fb269a067ff84cc169d646f1fb500b20b8e6323e898d2ef8b8ddf4e39c0b16f8988b081938c7039	\\xbf14441a0aead71b84d2d6b518744b66d24d34599a75c776ce29d6414251983cec5dbfd7	\\x246d53aee06fe3dc5ac542c4ab82ebb952e22a2d2ce89224e8a64354df34fe5ba5666eb537fa22dc8bdf2974e731b00765639869fe212a251505fa51	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-30 20:41:23.08449-04	check-web	2026-11-30 20:41:36.205796-04	\\x4b904c968407ccf12a2eeeba28ad988116962ca8070bd9620ee91964e0f6c0f4fc53365ec4511da4979f37bb765287c7648ca0a63654cbcf689d06c4d60166ec46a34bae543a936c85e2db54	\N
110	01a22f6f-1452-7182-9938-42cde7b357e7	01a20e20-3e01-71d6-a8dd-301bb81d639b	Contratante	\N	\N	\\xd0a85449c578f045d8badbd61a4ddbf59cc375e3197bac97193c8529987b4b5d09688f	\N	\N	\\xf474b37a5b596000946ac294e000a10025e97ab9d30ce6176972078080f0ea041b97e22bfd9a0c4572	\\xa69847fa1fc661f65e4b0ca69d5d13c08d2aa34e0ac094872dd41441d0818d161d0b	\\xe92351ae0c8e80b08e7af462d0d44966e841da8ba5569410ca809f0a52ed48bbf8	\\x22671f708b0d959d0fb7e46aec876e402770c95f978854fc837960c87683e5f29c1c1d410916	\\x4a6105020f0c72cb72ee5e15ce22ef0608e35d37a53df9465f621ecf52e05f3228860ee9a5ea0e66ac92bbad1365a48dc388c8728314d7c526f5abd3952a271d	\\x15040c0f88e6e7f0e4fe2743fbbe25db6518ab757fd1ad2cc8d01efa53a51ffc64f88589	\\x667f861dbed4881578d38f865ff413c8d9e7ac06a316dc7f29a9218e230bed4da47edfbc3b095ac517106777c3395fe41225522085fa158928e152fe	Femenino	2	Achacachi	Soltero(a)	Abogado(a)	\N	\N	t	check-web	2026-11-30 22:28:58.604514-04	\N	\N	\\xf875e7ff75593d2478be15a02e0605331a8275c78e126ed50a73a1feda194d989eebf94ed699adb4f6620cee16e6aba93cc211c44026f4521ef2fd9e8d023d2fbecb91bc738dcf0f5f0f43bf	\N
111	01a22f6f-1452-7182-9938-42cde7b357e7	01a20e20-3e01-71d6-a8dd-301bb81d639b	Asegurado	\N	\N	\\x9d695513274c42f9ce894e752230405096c2cb0351b25ba80edc72550427019316803b	\N	\N	\\xee108829cc8f54d254516ca924ca8ac0810efa0d404c466be8fb3023621473f2cf261c8afde1580f0a	\\xa4eb42387bf7e15a34b22c4b0c95537871de7a358189539e82927e2c8025c40e4bc7	\\x9e73a0613c2e13505ab56b1ce5ae5bb3f5d5e06c85cc9f7c6e3f3cb51742589ec3	\\x00a28902602ea7076a1987ac765bd137943d39e011d1c8527c89c418fcbd7261f21b1edf5fce	\\x6ed5f31bd5a4fa61f2e27ba4caa3cc5a24f3d42d0efaf85aab5be3ef495e7721a42d17a269ea45ce2204e3b3b41ee382ad8a18c4285bc0ec0eaf79794341d845	\\x63030a5c003a695edd1f972097b3601520bf1153cd727b44b8dc4e6b45489c794b8778c5	\\xc09f48e3811d47d3153bc6e0162c4f5ea0671b0e8a6e15cb801b197db9b011b478a4f1943003ca794b898ea00396818623f4cc6e853619ee6dcf43cb	Femenino	2	Achacachi	Soltero(a)	Abogado(a)	\N	\N	t	check-web	2026-11-30 22:28:58.604514-04	\N	\N	\\xe0a4958b0119a63baa64c4d6615760baa4da0c4dcdb42e301d30917e278c0365680512820fbe879cf7b68d475c0d6e09fe7898a3fc4994bd73bd9f0ba3303dd89238667aeebb3e935c31d4c9	\N
112	01a22f81-e2dd-70d7-958f-fd4466b9f6bd	01a22a4e-b2e7-78ab-9445-5a548cc19566	Contratante	\N	29	\\xdb6fb484f7e4266bfbfe6bfbd4180aeda50ae7c0d3893079e697efe74b98483ab60ed8	\N	\N	\\xecc91f243182dd1fbe2a77c53158f34ae51c217daf381091c48436b439fac0cbd449d8bef300f574	\\xb860bc28e0738810b916094589f62e7a6c9b3c03466d327ebc7dd77319cd1df94675c74e94	\\x4b5c7aba679dad2d2fe0d626df5af64c5cdf0a0f928725b994725b1b16c2c1e8657972c2	\\xe8e4d7e86a2ca756b359b4b0b9de2c0f96492a7126e9a45420401261834d98bed7f260b192c6	\\x91da657e9e70ecbb47d380fb73342d8dd4f90cc0c82a6ccf230262a1c0d6b4a71a99da253767601b358e6d1ed5ed20bd5e5a9da5067a611ef1ab27ced7d0da32	\\xe21a4f48c104221eddfc539234ae55925a6e11f907ed43ad6eb7b648cc36fa9e4ff40d87	\\x82a0d5c8402d04ac19b44f7bd07043e56688561a539101dc29caf7c47581ff04cc8c8ae1b9175ce5ca9fa9a82d0ca7d5a4ec16f92a685c863c48c91c	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-30 22:49:31.108792-04	check-web	2026-11-30 22:49:40.050527-04	\\x73792147b91d014df50b800919bcf9b220cc035670fb2f3a6381f572871010f5fc96620a2d3b3fa9f027714e7b11829b6122d117568a28405e3838ad5f0a9ef4d78ad5c6996d9f06a5c3c0fb	\N
113	01a22f81-e2dd-70d7-958f-fd4466b9f6bd	01a22a4e-b2e7-78ab-9445-5a548cc19566	Asegurado	\N	29	\\x9fd8aa296f46635671aa75ea0944b686a84cde53b32466b68c2b8410c7378578cc6584	\N	\N	\\x72555da72a497c098239dc6932c4076bd6551c3e458254462250a9441905304364fc5d67eb217d85	\\x565eb4751b8c5131e8111b1326b9e9ed4b77d6c16379d86dc82d545e6e20edd52b0aa0dd01	\\x93ba16c01db2e5b760085b3673d4c988e26617c1d21b8bbc5ad9aa4f92eb94810554810f	\\x3b8b27845b005ee06cde8e73bd19b5605c859d9d6d16cae7e8c6a34bf66a667b07c9c5aea95a	\\xc4ad4ffa6039d649ddfbb91d4675f69f3085ca08a882d18d1141d5c974bae5877f331fb69a358e68635113bd9cf7002bf985bdfacef52a466afe99978d24eea4	\\xe0c1b5885aeeec016733071a7d359560cb0245b81e36e1af33de47075946131b3358111a	\\x280754d33e8e16a2a3643ea1efb9620d99537101877a0a63125accefd17678d4793fb359057b6f141649947a8a6c2b2e0c19c028733d86e1c91c7bcd	Femenino	1	Acasio	Casado(a)	Abogado(a)	\N	\N	t	check-web	2026-11-30 22:49:31.108792-04	check-web	2026-11-30 22:49:40.050527-04	\\x3a01ed1954844b4ed2505f391e2ea3174e222be494092bb6fe78ba715c2c9be1cbd33b6a11748718a852ede2407e1bba6bb78496b45f207e33d657c19067cf5a65c228ef1ac3e7d9eda3a248	\N
\.


--
-- TOC entry 4058 (class 0 OID 33846)
-- Dependencies: 273
-- Data for Name: contracts; Type: TABLE DATA; Schema: sales; Owner: ivancho
--

COPY sales.contracts (id, number, plan_id, status, rejection_reason, premium_amount, currency, coverage_from, coverage_to, channel, client_ip, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
01a20da5-de3f-7edb-b69f-c0d3d7682b82	\N	3	Iniciado	\N	5.00	BOB	\N	\N	Web	::1	t	check-web	2026-11-24 09:01:44.53679-04	\N	\N
01a21af5-5326-7569-a910-44dcf06043dd	\N	3	Verificado	\N	5.00	BOB	\N	\N	Web	127.0.0.1	t	check-web	2026-11-26 23:03:35.001002-04	check-web	2026-11-26 23:03:47.515911-04
01a21062-da02-7c8b-88b9-29c5600d65f0	\N	3	PendientePago	\N	5.00	BOB	\N	\N	Web	127.0.0.1	t	check-web	2026-11-24 21:47:23.532539-04	check-web	2026-11-24 21:47:23.77285-04
01a21062-dcb7-7f84-ba64-ff5636de426d	\N	3	Verificado	\N	5.00	BOB	\N	\N	Web	127.0.0.1	t	check-web	2026-11-24 21:47:24.250486-04	check-web	2026-11-24 21:47:24.314748-04
01a2221c-48f8-7ad4-b3b9-447d147b0bc9	DEP-SEG-2026-Q0TKGV94	3	Activo	\N	5.00	BOB	2026-11-28 08:23:55.05554-04	2026-11-29 08:23:55.05554-04	Web	127.0.0.1	t	check-web	2026-11-28 08:23:29.175336-04	check-web	2026-11-28 08:23:55.076414-04
01a21063-1eeb-7e27-b96b-7b4627ca7b14	\N	3	PendientePago	\N	5.00	BOB	\N	\N	Web	127.0.0.1	t	check-web	2026-11-24 21:47:41.177819-04	check-web	2026-11-24 21:47:41.293119-04
01a22a4e-b2d4-78d5-9bfe-cc12f65724f7	DEP-SEG-2026-5NQ39H7Y	3	Activo	\N	5.00	BOB	2026-11-29 22:36:18.216485-04	2026-11-30 22:36:18.216485-04	Web	127.0.0.1	t	check-web	2026-11-29 22:35:30.995134-04	check-web	2026-11-29 22:36:18.239865-04
01a21069-ab05-7709-9cf8-51e0b74387ed	DEP-SEG-2026-11SW5BR0	3	Activo	\N	5.00	BOB	2026-11-24 21:54:50.374414-04	2026-11-25 21:54:50.374414-04	Web	::1	t	check-web	2026-11-24 21:54:50.252774-04	check-web	2026-11-24 21:54:50.393066-04
01a2106a-9d9c-7d87-9f9c-0a47aa1db24d	DEP-SEG-2026-C7B7HVZ2	3	Activo	\N	5.00	BOB	2026-11-24 21:55:52.500437-04	2026-11-25 21:55:52.500437-04	Web	127.0.0.1	t	check-web	2026-11-24 21:55:52.354793-04	check-web	2026-11-24 21:55:52.503494-04
01a22f0c-9137-7cd2-aa9b-4b64000a2c00	VIS-SEG-2026-30S8TJD8	9	Activo	\N	10.00	BOB	2026-11-30 20:42:09.104185-04	2026-12-01 20:42:09.104185-04	Web	127.0.0.1	t	check-web	2026-11-30 20:41:23.08449-04	check-web	2026-11-30 20:42:09.127506-04
01a22f6f-1452-7182-9938-42cde7b357e7	\N	8	Verificado	\N	23.20	BOB	\N	\N	Web	127.0.0.1	t	check-web	2026-11-30 22:28:58.604514-04	check-web	2026-11-30 22:29:04.651813-04
01a2106a-9ff1-727f-99a8-cd96b402b8be	DEP-SEG-2026-VJR4J9YM	3	Activo	\N	5.00	BOB	2026-11-24 21:55:53.093239-04	2026-11-25 21:55:53.093239-04	Web	127.0.0.1	t	check-web	2026-11-24 21:55:52.953573-04	check-web	2026-11-24 21:55:53.095789-04
01a22f81-e2dd-70d7-958f-fd4466b9f6bd	DEP-SEG-2026-ZENZBD0T	5	Activo	\N	120.00	BOB	2026-11-30 22:49:42.950386-04	2027-05-29 22:49:42.950386-04	Web	127.0.0.1	t	check-web	2026-11-30 22:49:31.108792-04	check-web	2026-11-30 22:49:42.952832-04
01a2106f-0c1f-7416-b234-a46063d2d6dd	DEP-SEG-2026-SGPMNM4T	3	Activo	\N	5.00	BOB	2026-11-24 22:01:30.082952-04	2026-11-25 22:01:30.082952-04	Web	127.0.0.1	t	check-web	2026-11-24 22:00:42.830274-04	check-web	2026-11-24 22:01:30.085466-04
01a21ade-ae1f-7a2f-8e6e-3413fc3ee933	\N	3	PendientePago	\N	5.00	BOB	\N	\N	Web	127.0.0.1	t	check-web	2026-11-26 22:38:51.556392-04	check-web	2026-11-26 22:38:52.375232-04
01a21ade-b560-7de8-b793-f4b0fe43e32e	\N	3	PendientePago	\N	5.00	BOB	\N	\N	Web	127.0.0.1	t	check-web	2026-11-26 22:38:52.775932-04	check-web	2026-11-26 22:38:52.844399-04
01a21ade-b789-7444-b0fa-8119e2c2b075	\N	3	PendientePago	\N	5.00	BOB	\N	\N	Web	127.0.0.1	t	check-web	2026-11-26 22:38:53.329352-04	check-web	2026-11-26 22:38:53.404358-04
01a21ade-b842-7182-bbc0-406bc46a732e	\N	3	PendientePago	\N	5.00	BOB	\N	\N	Web	127.0.0.1	t	check-web	2026-11-26 22:38:53.514436-04	check-web	2026-11-26 22:38:53.575908-04
01a21adf-72c0-78aa-aa2a-49705ed6622e	\N	3	PendientePago	\N	5.00	BOB	\N	\N	Web	127.0.0.1	t	check-web	2026-11-26 22:39:41.258848-04	check-web	2026-11-26 22:39:41.351898-04
01a20e20-3df3-7c74-bb04-b3b7db22d0d1	\N	3	PendientePago	\N	5.00	BOB	\N	\N	Web	::1	t	check-web	2026-11-24 11:15:24.376697-04	check-web	2026-11-24 11:15:42.130255-04
01a21adf-745c-71fc-8b96-1f7bf5c04144	\N	3	PendientePago	\N	5.00	BOB	\N	\N	Web	127.0.0.1	t	check-web	2026-11-26 22:39:41.670469-04	check-web	2026-11-26 22:39:41.736772-04
01a21adf-7684-7648-a670-64d5b813cd05	\N	3	PendientePago	\N	5.00	BOB	\N	\N	Web	127.0.0.1	t	check-web	2026-11-26 22:39:42.218451-04	check-web	2026-11-26 22:39:42.279771-04
01a21adf-7732-7aec-85e3-200704037977	\N	3	PendientePago	\N	5.00	BOB	\N	\N	Web	127.0.0.1	t	check-web	2026-11-26 22:39:42.392193-04	check-web	2026-11-26 22:39:42.464052-04
01a21adf-bec2-761f-be0a-003098b81181	\N	3	PendientePago	\N	5.00	BOB	\N	\N	Web	127.0.0.1	t	check-web	2026-11-26 22:40:00.714839-04	check-web	2026-11-26 22:40:00.808228-04
01a21adf-c099-7e02-9db0-42313e01b062	\N	3	PendientePago	\N	5.00	BOB	\N	\N	Web	127.0.0.1	t	check-web	2026-11-26 22:40:01.185535-04	check-web	2026-11-26 22:40:01.251392-04
\.


--
-- TOC entry 4066 (class 0 OID 34000)
-- Dependencies: 281
-- Data for Name: otp_challenges; Type: TABLE DATA; Schema: sales; Owner: ivancho
--

COPY sales.otp_challenges (id, contract_id, channel, destination, code_hash, expires_at, attempts, max_attempts, verified_at, is_active, created_by, created_at, updated_by, updated_at, provider_hash) FROM stdin;
45	01a21069-ab05-7709-9cf8-51e0b74387ed	Multicanal	\\x88ec23e4ac68e9bf4b2efa16b9ce0ccd68cf6da0e38bae33e773da2b8d2570bcd48b9335ece03f1718779d7db73874ff1ad25fa92650b9f244a7a9e7ab32f3230fe7bff782fe72473f641897f9b00e	\\xf4c8bccd5de3a7bd9fa56c22b10e5313400feee9f1f770147324ef7095bcf69e	2026-11-24 21:59:50.283581-04	1	3	2026-11-24 21:54:50.29561-04	t	check-web	2026-11-24 21:54:50.284626-04	check-web	2026-11-24 21:54:50.29561-04	8131716348
46	01a2106a-9d9c-7d87-9f9c-0a47aa1db24d	Multicanal	\\x0beec39fd61b8b97ee2b16abc10e1136fa2be62809ad89825f1ee1f3d510f0e785466c60f3e4f3c0673e2aa05c9e76b0f524cf956acc5ab4c5f9461a40e942df64ad960b2368641c9670c435eafdc1	\\x553307ef47e5018961d5dad4422b7ec8aae77e64c15149620a1cdf2eb8fd0d10	2026-11-24 22:00:52.383629-04	2	3	2026-11-24 21:55:52.419277-04	t	check-web	2026-11-24 21:55:52.384644-04	check-web	2026-11-24 21:55:52.419277-04	5004879271
58	01a21adf-c099-7e02-9db0-42313e01b062	Multicanal	\\x4b70cfe619c21974b373ce46eb00cd87fdded675e6d15ebb1328915782a42d1b11d8542a74dc2e67766a158ab040927e2f313699a47952a784e9ced9e9bc87e426310252ec6f820df9a7093d2ab9a2	\\x3d6fbb5844689580517a454d9ea7b2e4f2b204aa64003f4ede8e029e8617371a	2026-11-26 22:45:01.209297-04	1	3	2026-11-26 22:40:01.217904-04	t	check-web	2026-11-26 22:40:01.210073-04	check-web	2026-11-26 22:40:01.217904-04	8703305524
47	01a2106a-9ff1-727f-99a8-cd96b402b8be	Multicanal	\\xbf8fd5de88f203c338447b911930e6c266e0fab141d9747c5de8b5bfc5dc5a68a71ceca42c40c0d6808e7740d378128af259552b8258d0b9b5a6161ca551b679226a446432ca1c8707895f0cb083b2	\\x10ef7f91f2698fa0207f407b90ae21cb724cb7e21c9bd0eaf9fdd1a0da79536c	2026-11-24 22:00:52.987368-04	2	3	2026-11-24 21:55:53.018128-04	t	check-web	2026-11-24 21:55:52.988185-04	check-web	2026-11-24 21:55:53.018128-04	8412654882
48	01a2106f-0c1f-7416-b234-a46063d2d6dd	Multicanal	\\x9b5202905dcb386b88b14fd7fdd24d348a0cebcfbf1a4e775542c565873319319d5f3168714c790ddf194faadd7e409e450f1686a764a66813ac134f035ec43219144980707320ea5040630d0a18631eb3dd8b95b58fc57b532457f099	\\x9ee0d4c257804ada4747e3c459dddc0a78ea3bb557b2ea64261056984ca61984	2026-11-24 22:05:42.86276-04	1	3	2026-11-24 22:00:51.350895-04	t	check-web	2026-11-24 22:00:42.863442-04	check-web	2026-11-24 22:00:51.350895-04	8750884344
49	01a21ade-ae1f-7a2f-8e6e-3413fc3ee933	Multicanal	\\x80f8a0b90531669b11d16ac7c093383e8bae9092d59c317c63171187f22073e8b5842493988c66c1973a342415dc8fd06c09284e8f65fa27fcab8ba37780eef6d22ed93c92089f6d5b2b9cda543d26	\\xd3f74952a6f836e17df403f9ff7993e5f074393b54df89eb2f04f214d492f689	2026-11-26 22:43:51.847032-04	1	3	2026-11-26 22:38:51.928057-04	t	check-web	2026-11-26 22:38:51.889493-04	check-web	2026-11-26 22:38:51.928057-04	9477684268
50	01a21ade-b560-7de8-b793-f4b0fe43e32e	Multicanal	\\xd6b049bc35ef4e3fe7774ea198fb6061ecd90c181ebf7c02402d3c21a2d6441943e2d6ef5c449ddcb28173aaa64a906e395028affafcb91b096642daa844bf90eaec9b174fdd4d1cfa8701a4b3950f	\\x7a0a2ecf4b5a9e4708a932f4d0e9c4a8711c4335dff301d20ccdc8f8cb78e0e9	2026-11-26 22:43:52.793771-04	1	3	2026-11-26 22:38:52.802194-04	t	check-web	2026-11-26 22:38:52.794839-04	check-web	2026-11-26 22:38:52.802194-04	1766443525
41	01a20e20-3df3-7c74-bb04-b3b7db22d0d1	Multicanal	\\xb1b6fed9913af78e547db722ef45c41880816825d46d034ad6222d69b6dddee54c7dd10c78abb577412bc8e4dc3dd0e6b3405969108a73b56ccfac365192ecaa256840f943d6624a4d38e543110901	\\xd7ebdc4b61c07d8c6e277c9699c93178249cc100ccd80cd0ff4805deb263ab2c	2026-11-24 11:20:24.769963-04	2	3	2026-11-24 11:15:41.650099-04	t	check-web	2026-11-24 11:15:24.808154-04	check-web	2026-11-24 11:15:41.650099-04	4031278795
51	01a21ade-b789-7444-b0fa-8119e2c2b075	Multicanal	\\x75fc2ef68856154adf224cbc8c2518ea6343ee83a8380cbe6deffe8adab57ca259e4a24827dfdc42fd4ec374e23ddbe170d23be05058f1a1c7f817a80c8fd58f73ba885e97c413634a96ad2d8f7211	\\x725f4eeb76b6239458c87d51fe75fada83abc69b7f10e145d54a34543473a4e6	2026-11-26 22:43:53.352475-04	1	3	2026-11-26 22:38:53.364942-04	t	check-web	2026-11-26 22:38:53.353373-04	check-web	2026-11-26 22:38:53.364942-04	7200310642
42	01a21062-da02-7c8b-88b9-29c5600d65f0	Multicanal	\\x4b97d8b4e0c61776c6cbcb411cc78f7b2090cc0a20c842a674548fb9fc740cceebeb92a82580c7c66732f575865c0cb118a8384c3f53577916be0d8cf2af989094af21a497cac9be8602efadce4e57	\\x66397c478c8089bd2a58c85f8c1bf04b36bcae9f89c166ac2f3168d4d6fa761c	2026-11-24 21:52:23.577485-04	2	3	2026-11-24 21:47:23.620134-04	t	check-web	2026-11-24 21:47:23.578242-04	check-web	2026-11-24 21:47:23.620134-04	1793968832
43	01a21062-dcb7-7f84-ba64-ff5636de426d	Multicanal	\\x6a5505ddc8d2a4fd65b49710150380322bb7d16e5dd2b45a095a96ce7861250387e39e32bcecb0f3d261d2d6b95b515b2a2468cad4b18cbd969028f5cc5c48d9e1177579cdc8d42daefd72aedaa775	\\x6c4c0e40e0348ee0655c08d656cdb00bb54fd02f3882edca5f2372dba34a641c	2026-11-24 21:52:24.284688-04	2	3	2026-11-24 21:47:24.314748-04	t	check-web	2026-11-24 21:47:24.285399-04	check-web	2026-11-24 21:47:24.314748-04	6139154179
52	01a21ade-b842-7182-bbc0-406bc46a732e	Multicanal	\\xca8b7895af924c78d5a7f3e70414e46539c13bd58fe7beca8cd452101846b53017e5d78ab524ad7faf0d4bbb9525f55eeae111a82e3b5cf191c1ee0c084e2c65dce1aa4104acb389fc2d97a0e8aacc	\\x714a6c4e844ca651df3089616f35938c430b42f8f806b22d24988d3d1f5a778e	2026-11-26 22:43:53.531315-04	1	3	2026-11-26 22:38:53.538919-04	t	check-web	2026-11-26 22:38:53.53197-04	check-web	2026-11-26 22:38:53.538919-04	2907934359
44	01a21063-1eeb-7e27-b96b-7b4627ca7b14	Multicanal	\\x9ceb70938389e427cd3414f45b0dbf294599f157f713d7416da4f8ce9c17ae14e14d847addd309c6f17738648c7e193c990f88f1c18ba67bc9795689feb6f085ef3b1bdba9d10fc45a54165bef30e5	\\x8b42b52ec5dab66fee90cf291d2117f5c5a7c0e8bac416b6908e6c598febd273	2026-11-24 21:52:41.212705-04	2	3	2026-11-24 21:47:41.24292-04	t	check-web	2026-11-24 21:47:41.21402-04	check-web	2026-11-24 21:47:41.24292-04	5172936488
53	01a21adf-72c0-78aa-aa2a-49705ed6622e	Multicanal	\\xaf0fd739000d552b2bbb2aafb0318d58247b8c853dbf33d511e38c1e159ff41092035c82a9ee8ff44a43697ccb65c5704d11f5df3558979ffb6c68cd4672a5da9e4f9dde1bfdcfc8672f4a9a6cfe05	\\x7b396c526b761ee78662932d0685e040e865e0ffbc2cabefb47d35980d463dec	2026-11-26 22:44:41.288223-04	1	3	2026-11-26 22:39:41.302926-04	t	check-web	2026-11-26 22:39:41.288868-04	check-web	2026-11-26 22:39:41.302926-04	1380690566
54	01a21adf-745c-71fc-8b96-1f7bf5c04144	Multicanal	\\xfca8fe4eb90440b880c2d8e57a45814a871c2b0300590a2b5b9f6656c02ba60034f71173d21f62d5cdf5b738b721a67d7400fa0347374efb15c9b7d6a1504e0380f2f7df861b6217a85727d4bd3eab	\\x091ad8fa3417477cf86eeac1209a3d7fb6758656fc9405a84f9d87f102c1bbec	2026-11-26 22:44:41.690345-04	1	3	2026-11-26 22:39:41.699117-04	t	check-web	2026-11-26 22:39:41.691154-04	check-web	2026-11-26 22:39:41.699117-04	9478014844
55	01a21adf-7684-7648-a670-64d5b813cd05	Multicanal	\\x0768b1df6829a6934866ab4d832047aa1306642dfe62b7a507f73f2abee9c116f6a74a692e53b9c08cb85bd1587e92715e53c4c41c66ba531a6fa0ffa4ef97b40da05caeca647de0f4053ce2bd0e94	\\xebfd04d05c5badcc0869733cc98b9a1334add65286f3cfc835ba17ea490359be	2026-11-26 22:44:42.236095-04	1	3	2026-11-26 22:39:42.243966-04	t	check-web	2026-11-26 22:39:42.236737-04	check-web	2026-11-26 22:39:42.243966-04	4868324190
56	01a21adf-7732-7aec-85e3-200704037977	Multicanal	\\xe2d976bccf18f1138f92dbd6ffcb6c8386a60c6a107b654b01c15b29305c623b51d2a37f2e8e674de0d22fa45cbadd0f7d020446b8963b02a82eaddf03d63305b31ff8cd6cc0ec14e39fb875746734	\\xb8cec8d502ac51db0fc3d8588e9fdcd7058b536177d3e04f77a8fb4eae6503ee	2026-11-26 22:44:42.420184-04	1	3	2026-11-26 22:39:42.428889-04	t	check-web	2026-11-26 22:39:42.421215-04	check-web	2026-11-26 22:39:42.428889-04	7478740359
57	01a21adf-bec2-761f-be0a-003098b81181	Multicanal	\\xa2cad58f4dd2415830b101219265927971ac06983d1f216ba7f0cc1b29a466861067b2b02e2ad7d766710478a91a73bbc7d7a5a9a57934a63501981ab5188df31fea99308f256ab5d56805af37e948	\\xc06d2fcf1a7c8a85b9d19f339153fa1a795f06b1befb4a73388b2d6dbb8ec216	2026-11-26 22:45:00.744617-04	1	3	2026-11-26 22:40:00.760793-04	t	check-web	2026-11-26 22:40:00.74534-04	check-web	2026-11-26 22:40:00.760793-04	3423802191
59	01a21af5-5326-7569-a910-44dcf06043dd	Multicanal	\\x51f67bb9474c0dff067975498ae2bba0a44c5567158d6010686c45fdf56d60ba3fe2a268781a5fd7d5a6c88caeb0fee0cfa0c4defc8d504b8130b7f9daf851f223eedf164630de4292efb677ffe55492200ceda211bf1e7719669688b4	\\x7ae36ed723e8293ab813092f12831ae4c7d01cfd18b235283ee5a8aba6db4abb	2026-11-26 23:08:35.037084-04	1	3	2026-11-26 23:03:47.515911-04	t	check-web	2026-11-26 23:03:35.037784-04	check-web	2026-11-26 23:03:47.515911-04	1906302824
60	01a2221c-48f8-7ad4-b3b9-447d147b0bc9	Multicanal	\\xa1ea797e82c788458c97d4b24fc0d33b94d90936945ce6ef3bbf268d63de26033a4b0ab55e44cc2782792d804f06edbf9cac56dcd7b89704a96928c10c9ac9685e2265c44e47addcf1bce856dae733c1b8c6a38fc4e302fb7ceb99db11	\\xbb4e751948f5e120b2d4ce4a8f029e60f0ff311053ac2d4cecf5450fdca03eaf	2026-11-28 08:28:29.440848-04	1	3	2026-11-28 08:23:33.843853-04	t	check-web	2026-11-28 08:23:29.485548-04	check-web	2026-11-28 08:23:33.843853-04	4445039317
61	01a22a4e-b2d4-78d5-9bfe-cc12f65724f7	Multicanal	\\x649ff872c4c80b1625679c947f4581ce908af2547dcd8450a61f5f97c096377dfa05d466945e54f0dee45118ab7c5bdc0c00a633e4c76f5559581316b160a58a10bad830f91bbbb3e8f4f0202ed8f7aa1817d75786c5e2b0d7ec61fe15	\\x7388ed639a98c7de0ecbd77c2a17d738f62555cfd5385168718e09d6b1435e0e	2026-11-29 22:40:31.306735-04	1	3	2026-11-29 22:35:36.012927-04	t	check-web	2026-11-29 22:35:31.349284-04	check-web	2026-11-29 22:35:36.012927-04	5824414944
62	01a22f0c-9137-7cd2-aa9b-4b64000a2c00	Multicanal	\\x97b50e0c600db49a076512ff8d1ffb81cfd20adabf3d92e89ec6c175a38b005326182fe3c872c3bb9a8c75a2be2985dabbe1e02f8814f4516f9becb92edb22af19cbc11c69fbccbc404af08391fa31d5fcfe5e02a4c60fd647857f26d2ef0d	\\x1305ddf8f2a45a7eb829e47ce34561e5db86939cdd6117fc4199a0de2ac17fd8	2026-11-30 20:46:23.386899-04	1	3	2026-11-30 20:41:27.723307-04	t	check-web	2026-11-30 20:41:23.4268-04	check-web	2026-11-30 20:41:27.723307-04	1807122090
63	01a22f6f-1452-7182-9938-42cde7b357e7	Multicanal	\\x1b57251977e09844eb51f86d8c080b13a61929d224342bdef314066e2f9538f37080848046e68aa1f63da898a6ed64d3748412982fe512bc34531a061482a91124da02d4bd61bd6815f743329f4707967e4e53a5c5124f636c5176aecab746	\\x4442e6528c74aa837cbf41338a5097fbf3d0b1b5b142a2fda205acb09283925b	2026-11-30 22:33:58.64853-04	1	3	2026-11-30 22:29:04.651813-04	t	check-web	2026-11-30 22:28:58.649365-04	check-web	2026-11-30 22:29:04.651813-04	5018727735
64	01a22f81-e2dd-70d7-958f-fd4466b9f6bd	Multicanal	\\xbac4ee17e8d853702c99a25abbe51d87f84e4d3c6719a203bd92c10bf0179b5b34bc6970a86a1d12b57350a08bd49532cbf9023179dc35d45af42030bf2626d5b8d9ccf1f2adc72eb55e8500e995c7d7dba89c27d429ba55b5fd43510465e9	\\x81b1722a15299de7a53121f2e70bd4a32143de51f20a9c22c2c57bf696b759d3	2026-11-30 22:54:31.150227-04	1	3	2026-11-30 22:49:35.072692-04	t	check-web	2026-11-30 22:49:31.150916-04	check-web	2026-11-30 22:49:35.072692-04	9629078010
\.


--
-- TOC entry 4071 (class 0 OID 34101)
-- Dependencies: 286
-- Data for Name: payment_notifications; Type: TABLE DATA; Schema: sales; Owner: ivancho
--

COPY sales.payment_notifications (id, qr_payment_id, bank_transaction_id, raw_payload, received_at, result, created_by, created_at) FROM stdin;
8	01a21069-ab5a-7b13-a74e-b5289dd78ffd	FAKE-20261125015450-290574	{"amount": 5.00, "paidAt": null, "currency": "BOB", "description": "Tu Deporte Seguro - Plan Diario", "bankTransactionId": "FAKE-20261125015450-290574"}	2026-11-24 21:54:50.396624-04	Aplicado	check-web	2026-11-24 21:54:50.396624-04
9	01a2106a-9e11-7ec8-8b33-68dc6e367c16	FAKE-20261125015552-260841	{"amount": 5.00, "paidAt": null, "currency": "BOB", "description": "Tu Deporte Seguro - Plan Diario", "bankTransactionId": "FAKE-20261125015552-260841"}	2026-11-24 21:55:52.504283-04	Aplicado	check-web	2026-11-24 21:55:52.504283-04
10	01a2106a-a060-78fa-9b59-bf8fa6c25364	FAKE-20261125015553-832146	{"amount": 5.00, "paidAt": null, "currency": "BOB", "description": "Tu Deporte Seguro - Plan Diario", "bankTransactionId": "FAKE-20261125015553-832146"}	2026-11-24 21:55:53.096468-04	Aplicado	check-web	2026-11-24 21:55:53.096468-04
11	01a2106f-b02a-7ecc-9cb8-a62cc5f23b94	FAKE-20261125020124-376647	{"amount": 5.00, "paidAt": null, "currency": "BOB", "description": "Tu Deporte Seguro - Plan Diario", "bankTransactionId": "FAKE-20261125020124-376647"}	2026-11-24 22:01:30.086077-04	Aplicado	check-web	2026-11-24 22:01:30.086077-04
12	01a2221c-8968-7428-97d9-03b745742278	FAKE-20261128122345-809226	{"amount": 5.00, "paidAt": null, "currency": "BOB", "description": "Tu Deporte Seguro - Plan Diario", "bankTransactionId": "FAKE-20261128122345-809226"}	2026-11-28 08:23:55.083113-04	Aplicado	check-web	2026-11-28 08:23:55.083113-04
13	01a22a4f-16f9-7c91-a375-5453d600e6b3	FAKE-20261130023556-160975	{"amount": 5.00, "paidAt": null, "currency": "BOB", "description": "Tu Deporte Seguro - Plan Diario", "bankTransactionId": "FAKE-20261130023556-160975"}	2026-11-29 22:36:18.246689-04	Aplicado	check-web	2026-11-29 22:36:18.246689-04
14	01a22f0c-c7df-7e74-8992-fce2a8e61f50	FAKE-20261201004136-744096	{"amount": 10.00, "paidAt": null, "currency": "BOB", "description": "Tu Visita Segura - Plan Standard", "bankTransactionId": "FAKE-20261201004136-744096"}	2026-11-30 20:42:09.134139-04	Aplicado	check-web	2026-11-30 20:42:09.134139-04
15	01a22f82-05eb-7afc-946e-710ec1f15efd	FAKE-20261201024940-832968	{"amount": 120.00, "paidAt": null, "currency": "BOB", "description": "Tu Deporte Seguro - Plan Semestral", "bankTransactionId": "FAKE-20261201024940-832968"}	2026-11-30 22:49:42.953912-04	Aplicado	check-web	2026-11-30 22:49:42.953912-04
\.


--
-- TOC entry 4069 (class 0 OID 34069)
-- Dependencies: 284
-- Data for Name: qr_payments; Type: TABLE DATA; Schema: sales; Owner: ivancho
--

COPY sales.qr_payments (id, contract_id, amount, currency, bank_transaction_id, expires_at, status, paid_at, is_active, created_by, created_at, updated_by, updated_at) FROM stdin;
01a20e20-8561-7dae-ba15-a7006e34ca7d	01a20e20-3df3-7c74-bb04-b3b7db22d0d1	5.00	BOB	FAKE-20261124151542-113501	2026-11-24 11:45:42.049838-04	Pendiente	\N	t	check-web	2026-11-24 11:15:42.133787-04	\N	\N
01a21062-daf6-720c-9045-54727735ca27	01a21062-da02-7c8b-88b9-29c5600d65f0	5.00	BOB	FAKE-20261125014723-980450	2026-11-24 22:17:23.766398-04	Pendiente	\N	t	check-web	2026-11-24 21:47:23.773794-04	\N	\N
01a21063-1f66-7d38-a165-9c7ba23b4e9d	01a21063-1eeb-7e27-b96b-7b4627ca7b14	5.00	BOB	FAKE-20261125014741-939502	2026-11-24 22:17:41.286853-04	Pendiente	\N	t	check-web	2026-11-24 21:47:41.294677-04	\N	\N
01a21069-ab5a-7b13-a74e-b5289dd78ffd	01a21069-ab05-7709-9cf8-51e0b74387ed	5.00	BOB	FAKE-20261125015450-290574	2026-11-24 22:24:50.330789-04	Pagado	2026-11-24 21:54:50.374414-04	t	check-web	2026-11-24 21:54:50.339199-04	check-web	2026-11-24 21:54:50.393066-04
01a2106a-9e11-7ec8-8b33-68dc6e367c16	01a2106a-9d9c-7d87-9f9c-0a47aa1db24d	5.00	BOB	FAKE-20261125015552-260841	2026-11-24 22:25:52.46555-04	Pagado	2026-11-24 21:55:52.500437-04	t	check-web	2026-11-24 21:55:52.472617-04	check-web	2026-11-24 21:55:52.503494-04
01a2106a-a060-78fa-9b59-bf8fa6c25364	01a2106a-9ff1-727f-99a8-cd96b402b8be	5.00	BOB	FAKE-20261125015553-832146	2026-11-24 22:25:53.056518-04	Pagado	2026-11-24 21:55:53.093239-04	t	check-web	2026-11-24 21:55:53.064644-04	check-web	2026-11-24 21:55:53.095789-04
01a2106f-b02a-7ecc-9cb8-a62cc5f23b94	01a2106f-0c1f-7416-b234-a46063d2d6dd	5.00	BOB	FAKE-20261125020124-376647	2026-11-24 22:31:24.778018-04	Pagado	2026-11-24 22:01:30.082952-04	t	check-web	2026-11-24 22:01:24.787189-04	check-web	2026-11-24 22:01:30.085466-04
01a21ade-b38a-765a-a0a1-7e251bc1d93d	01a21ade-ae1f-7a2f-8e6e-3413fc3ee933	5.00	BOB	FAKE-20261127023852-573482	2026-11-26 23:08:52.298808-04	Pendiente	\N	t	check-web	2026-11-26 22:38:52.378823-04	\N	\N
01a21ade-b5a5-7f86-a090-b8e49f8a7cc5	01a21ade-b560-7de8-b793-f4b0fe43e32e	5.00	BOB	FAKE-20261127023852-945108	2026-11-26 23:08:52.837284-04	Pendiente	\N	t	check-web	2026-11-26 22:38:52.846526-04	\N	\N
01a21ade-b7d6-73a1-97e3-393becbe4c6f	01a21ade-b789-7444-b0fa-8119e2c2b075	5.00	BOB	FAKE-20261127023853-330285	2026-11-26 23:08:53.398196-04	Pendiente	\N	t	check-web	2026-11-26 22:38:53.405576-04	\N	\N
01a21ade-b881-7a84-a0ac-8d02e042812f	01a21ade-b842-7182-bbc0-406bc46a732e	5.00	BOB	FAKE-20261127023853-490527	2026-11-26 23:08:53.569775-04	Pendiente	\N	t	check-web	2026-11-26 22:38:53.576703-04	\N	\N
01a21adf-7321-7cf6-adab-ee4b93b74235	01a21adf-72c0-78aa-aa2a-49705ed6622e	5.00	BOB	FAKE-20261127023941-526724	2026-11-26 23:09:41.345666-04	Pendiente	\N	t	check-web	2026-11-26 22:39:41.352899-04	\N	\N
01a21adf-74a2-70aa-97bd-7d7f51b93a5c	01a21adf-745c-71fc-8b96-1f7bf5c04144	5.00	BOB	FAKE-20261127023941-386725	2026-11-26 23:09:41.730497-04	Pendiente	\N	t	check-web	2026-11-26 22:39:41.738267-04	\N	\N
01a21adf-76c1-78ee-a921-cfa23241447b	01a21adf-7684-7648-a670-64d5b813cd05	5.00	BOB	FAKE-20261127023942-176378	2026-11-26 23:09:42.27303-04	Pendiente	\N	t	check-web	2026-11-26 22:39:42.281175-04	\N	\N
01a21adf-7779-7ad3-abef-cff7e0b1daed	01a21adf-7732-7aec-85e3-200704037977	5.00	BOB	FAKE-20261127023942-575448	2026-11-26 23:09:42.457649-04	Pendiente	\N	t	check-web	2026-11-26 22:39:42.464958-04	\N	\N
01a21adf-bf22-7adf-b19f-ec537328b600	01a21adf-bec2-761f-be0a-003098b81181	5.00	BOB	FAKE-20261127024000-699736	2026-11-26 23:10:00.802061-04	Pendiente	\N	t	check-web	2026-11-26 22:40:00.80962-04	\N	\N
01a21adf-c0dd-78d7-8041-1b01a71e51ab	01a21adf-c099-7e02-9db0-42313e01b062	5.00	BOB	FAKE-20261127024001-157858	2026-11-26 23:10:01.245204-04	Pendiente	\N	t	check-web	2026-11-26 22:40:01.252267-04	\N	\N
01a2221c-8968-7428-97d9-03b745742278	01a2221c-48f8-7ad4-b3b9-447d147b0bc9	5.00	BOB	FAKE-20261128122345-809226	2026-11-28 08:53:45.257449-04	Pagado	2026-11-28 08:23:55.05554-04	t	check-web	2026-11-28 08:23:45.346949-04	check-web	2026-11-28 08:23:55.076414-04
01a22a4f-16f9-7c91-a375-5453d600e6b3	01a22a4e-b2d4-78d5-9bfe-cc12f65724f7	5.00	BOB	FAKE-20261130023556-160975	2026-11-29 23:05:56.026494-04	Pagado	2026-11-29 22:36:18.216485-04	t	check-web	2026-11-29 22:35:56.121674-04	check-web	2026-11-29 22:36:18.239865-04
01a22f0c-c7df-7e74-8992-fce2a8e61f50	01a22f0c-9137-7cd2-aa9b-4b64000a2c00	10.00	BOB	FAKE-20261201004136-744096	2026-11-30 21:11:36.480326-04	Pagado	2026-11-30 20:42:09.104185-04	t	check-web	2026-11-30 20:41:36.561206-04	check-web	2026-11-30 20:42:09.127506-04
01a22f82-05eb-7afc-946e-710ec1f15efd	01a22f81-e2dd-70d7-958f-fd4466b9f6bd	120.00	BOB	FAKE-20261201024940-832968	2026-11-30 23:19:40.075443-04	Pagado	2026-11-30 22:49:42.950386-04	t	check-web	2026-11-30 22:49:40.085229-04	check-web	2026-11-30 22:49:42.952832-04
\.


--
-- TOC entry 4085 (class 0 OID 0)
-- Dependencies: 267
-- Name: pep_declarations_id_seq; Type: SEQUENCE SET; Schema: compliance; Owner: ivancho
--

SELECT pg_catalog.setval('compliance.pep_declarations_id_seq', 29, true);


--
-- TOC entry 4086 (class 0 OID 0)
-- Dependencies: 271
-- Name: pep_partners_id_seq; Type: SEQUENCE SET; Schema: compliance; Owner: ivancho
--

SELECT pg_catalog.setval('compliance.pep_partners_id_seq', 5, true);


--
-- TOC entry 4087 (class 0 OID 0)
-- Dependencies: 269
-- Name: pep_relatives_id_seq; Type: SEQUENCE SET; Schema: compliance; Owner: ivancho
--

SELECT pg_catalog.setval('compliance.pep_relatives_id_seq', 5, true);


--
-- TOC entry 4088 (class 0 OID 0)
-- Dependencies: 290
-- Name: screening_items_id_seq; Type: SEQUENCE SET; Schema: compliance; Owner: ivancho
--

SELECT pg_catalog.setval('compliance.screening_items_id_seq', 1, false);


--
-- TOC entry 4089 (class 0 OID 0)
-- Dependencies: 288
-- Name: screenings_id_seq; Type: SEQUENCE SET; Schema: compliance; Owner: ivancho
--

SELECT pg_catalog.setval('compliance.screenings_id_seq', 76, true);


--
-- TOC entry 4090 (class 0 OID 0)
-- Dependencies: 240
-- Name: catalogs_id_seq; Type: SEQUENCE SET; Schema: core; Owner: ivancho
--

SELECT pg_catalog.setval('core.catalogs_id_seq', 34, true);


--
-- TOC entry 4091 (class 0 OID 0)
-- Dependencies: 238
-- Name: cities_id_seq; Type: SEQUENCE SET; Schema: core; Owner: ivancho
--

SELECT pg_catalog.setval('core.cities_id_seq', 340, true);


--
-- TOC entry 4092 (class 0 OID 0)
-- Dependencies: 234
-- Name: nationalities_id_seq; Type: SEQUENCE SET; Schema: core; Owner: ivancho
--

SELECT pg_catalog.setval('core.nationalities_id_seq', 197, true);


--
-- TOC entry 4093 (class 0 OID 0)
-- Dependencies: 236
-- Name: occupations_id_seq; Type: SEQUENCE SET; Schema: core; Owner: ivancho
--

SELECT pg_catalog.setval('core.occupations_id_seq', 127, true);


--
-- TOC entry 4094 (class 0 OID 0)
-- Dependencies: 242
-- Name: relationships_id_seq; Type: SEQUENCE SET; Schema: core; Owner: ivancho
--

SELECT pg_catalog.setval('core.relationships_id_seq', 7, true);


--
-- TOC entry 4095 (class 0 OID 0)
-- Dependencies: 247
-- Name: screening_exceptions_id_seq; Type: SEQUENCE SET; Schema: core; Owner: ivancho
--

SELECT pg_catalog.setval('core.screening_exceptions_id_seq', 1, false);


--
-- TOC entry 4096 (class 0 OID 0)
-- Dependencies: 293
-- Name: survey_responses_id_seq; Type: SEQUENCE SET; Schema: feedback; Owner: ivancho
--

SELECT pg_catalog.setval('feedback.survey_responses_id_seq', 5, true);


--
-- TOC entry 4097 (class 0 OID 0)
-- Dependencies: 261
-- Name: assistances_id_seq; Type: SEQUENCE SET; Schema: offer; Owner: ivancho
--

SELECT pg_catalog.setval('offer.assistances_id_seq', 1, false);


--
-- TOC entry 4098 (class 0 OID 0)
-- Dependencies: 257
-- Name: contract_field_definitions_id_seq; Type: SEQUENCE SET; Schema: offer; Owner: ivancho
--

SELECT pg_catalog.setval('offer.contract_field_definitions_id_seq', 1, false);


--
-- TOC entry 4099 (class 0 OID 0)
-- Dependencies: 259
-- Name: coverages_id_seq; Type: SEQUENCE SET; Schema: offer; Owner: ivancho
--

SELECT pg_catalog.setval('offer.coverages_id_seq', 15, true);


--
-- TOC entry 4100 (class 0 OID 0)
-- Dependencies: 263
-- Name: exclusions_id_seq; Type: SEQUENCE SET; Schema: offer; Owner: ivancho
--

SELECT pg_catalog.setval('offer.exclusions_id_seq', 1, false);


--
-- TOC entry 4101 (class 0 OID 0)
-- Dependencies: 265
-- Name: faqs_id_seq; Type: SEQUENCE SET; Schema: offer; Owner: ivancho
--

SELECT pg_catalog.setval('offer.faqs_id_seq', 8, true);


--
-- TOC entry 4102 (class 0 OID 0)
-- Dependencies: 251
-- Name: plans_id_seq; Type: SEQUENCE SET; Schema: offer; Owner: ivancho
--

SELECT pg_catalog.setval('offer.plans_id_seq', 9, true);


--
-- TOC entry 4103 (class 0 OID 0)
-- Dependencies: 249
-- Name: products_id_seq; Type: SEQUENCE SET; Schema: offer; Owner: ivancho
--

SELECT pg_catalog.setval('offer.products_id_seq', 3, true);


--
-- TOC entry 4104 (class 0 OID 0)
-- Dependencies: 253
-- Name: rule_definitions_id_seq; Type: SEQUENCE SET; Schema: offer; Owner: ivancho
--

SELECT pg_catalog.setval('offer.rule_definitions_id_seq', 9, true);


--
-- TOC entry 4105 (class 0 OID 0)
-- Dependencies: 255
-- Name: subscription_rules_id_seq; Type: SEQUENCE SET; Schema: offer; Owner: ivancho
--

SELECT pg_catalog.setval('offer.subscription_rules_id_seq', 65, true);


--
-- TOC entry 4106 (class 0 OID 0)
-- Dependencies: 278
-- Name: beneficiaries_id_seq; Type: SEQUENCE SET; Schema: sales; Owner: ivancho
--

SELECT pg_catalog.setval('sales.beneficiaries_id_seq', 7, true);


--
-- TOC entry 4107 (class 0 OID 0)
-- Dependencies: 282
-- Name: consents_id_seq; Type: SEQUENCE SET; Schema: sales; Owner: ivancho
--

SELECT pg_catalog.setval('sales.consents_id_seq', 1, false);


--
-- TOC entry 4108 (class 0 OID 0)
-- Dependencies: 276
-- Name: contract_details_id_seq; Type: SEQUENCE SET; Schema: sales; Owner: ivancho
--

SELECT pg_catalog.setval('sales.contract_details_id_seq', 1, false);


--
-- TOC entry 4109 (class 0 OID 0)
-- Dependencies: 274
-- Name: contract_parties_id_seq; Type: SEQUENCE SET; Schema: sales; Owner: ivancho
--

SELECT pg_catalog.setval('sales.contract_parties_id_seq', 113, true);


--
-- TOC entry 4110 (class 0 OID 0)
-- Dependencies: 280
-- Name: otp_challenges_id_seq; Type: SEQUENCE SET; Schema: sales; Owner: ivancho
--

SELECT pg_catalog.setval('sales.otp_challenges_id_seq', 64, true);


--
-- TOC entry 4111 (class 0 OID 0)
-- Dependencies: 285
-- Name: payment_notifications_id_seq; Type: SEQUENCE SET; Schema: sales; Owner: ivancho
--

SELECT pg_catalog.setval('sales.payment_notifications_id_seq', 15, true);


--
-- TOC entry 3821 (class 2606 OID 34236)
-- Name: identity_readings identity_readings_pkey; Type: CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.identity_readings
    ADD CONSTRAINT identity_readings_pkey PRIMARY KEY (id);


--
-- TOC entry 3754 (class 2606 OID 33771)
-- Name: pep_declarations pep_declarations_pkey; Type: CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.pep_declarations
    ADD CONSTRAINT pep_declarations_pkey PRIMARY KEY (id);


--
-- TOC entry 3760 (class 2606 OID 33834)
-- Name: pep_partners pep_partners_pkey; Type: CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.pep_partners
    ADD CONSTRAINT pep_partners_pkey PRIMARY KEY (id);


--
-- TOC entry 3757 (class 2606 OID 33800)
-- Name: pep_relatives pep_relatives_pkey; Type: CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.pep_relatives
    ADD CONSTRAINT pep_relatives_pkey PRIMARY KEY (id);


--
-- TOC entry 3816 (class 2606 OID 34207)
-- Name: screening_items screening_items_pkey; Type: CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.screening_items
    ADD CONSTRAINT screening_items_pkey PRIMARY KEY (id);


--
-- TOC entry 3814 (class 2606 OID 34175)
-- Name: screenings screenings_pkey; Type: CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.screenings
    ADD CONSTRAINT screenings_pkey PRIMARY KEY (id);


--
-- TOC entry 3706 (class 2606 OID 33459)
-- Name: agencies agencies_code_uk; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.agencies
    ADD CONSTRAINT agencies_code_uk UNIQUE (code);


--
-- TOC entry 3708 (class 2606 OID 33457)
-- Name: agencies agencies_pkey; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.agencies
    ADD CONSTRAINT agencies_pkey PRIMARY KEY (id);


--
-- TOC entry 3710 (class 2606 OID 33480)
-- Name: agents agents_agency_person_uk; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.agents
    ADD CONSTRAINT agents_agency_person_uk UNIQUE (agency_id, person_id);


--
-- TOC entry 3712 (class 2606 OID 33478)
-- Name: agents agents_code_uk; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.agents
    ADD CONSTRAINT agents_code_uk UNIQUE (code);


--
-- TOC entry 3715 (class 2606 OID 33476)
-- Name: agents agents_pkey; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.agents
    ADD CONSTRAINT agents_pkey PRIMARY KEY (id);


--
-- TOC entry 3694 (class 2606 OID 33379)
-- Name: catalogs catalogs_pkey; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.catalogs
    ADD CONSTRAINT catalogs_pkey PRIMARY KEY (id);


--
-- TOC entry 3696 (class 2606 OID 33381)
-- Name: catalogs catalogs_topic_code_uk; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.catalogs
    ADD CONSTRAINT catalogs_topic_code_uk UNIQUE (topic, code);


--
-- TOC entry 3690 (class 2606 OID 33359)
-- Name: cities cities_name_uk; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.cities
    ADD CONSTRAINT cities_name_uk UNIQUE (department, province, name);


--
-- TOC entry 3692 (class 2606 OID 33357)
-- Name: cities cities_pkey; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.cities
    ADD CONSTRAINT cities_pkey PRIMARY KEY (id);


--
-- TOC entry 3675 (class 2606 OID 33314)
-- Name: nationalities nationalities_country_uk; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.nationalities
    ADD CONSTRAINT nationalities_country_uk UNIQUE (country);


--
-- TOC entry 3677 (class 2606 OID 33310)
-- Name: nationalities nationalities_iso_uk; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.nationalities
    ADD CONSTRAINT nationalities_iso_uk UNIQUE (iso);


--
-- TOC entry 3679 (class 2606 OID 33312)
-- Name: nationalities nationalities_name_uk; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.nationalities
    ADD CONSTRAINT nationalities_name_uk UNIQUE (name);


--
-- TOC entry 3681 (class 2606 OID 33308)
-- Name: nationalities nationalities_pkey; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.nationalities
    ADD CONSTRAINT nationalities_pkey PRIMARY KEY (id);


--
-- TOC entry 3683 (class 2606 OID 33335)
-- Name: occupations occupations_code_uk; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.occupations
    ADD CONSTRAINT occupations_code_uk UNIQUE (code);


--
-- TOC entry 3685 (class 2606 OID 33337)
-- Name: occupations occupations_name_uk; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.occupations
    ADD CONSTRAINT occupations_name_uk UNIQUE (name);


--
-- TOC entry 3687 (class 2606 OID 33333)
-- Name: occupations occupations_pkey; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.occupations
    ADD CONSTRAINT occupations_pkey PRIMARY KEY (id);


--
-- TOC entry 3702 (class 2606 OID 33426)
-- Name: people people_document_hash_uk; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.people
    ADD CONSTRAINT people_document_hash_uk UNIQUE (document_hash);


--
-- TOC entry 3704 (class 2606 OID 33424)
-- Name: people people_pkey; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.people
    ADD CONSTRAINT people_pkey PRIMARY KEY (id);


--
-- TOC entry 3698 (class 2606 OID 33400)
-- Name: relationships relationships_code_uk; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.relationships
    ADD CONSTRAINT relationships_code_uk UNIQUE (code);


--
-- TOC entry 3700 (class 2606 OID 33398)
-- Name: relationships relationships_pkey; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.relationships
    ADD CONSTRAINT relationships_pkey PRIMARY KEY (id);


--
-- TOC entry 3718 (class 2606 OID 33513)
-- Name: screening_exceptions screening_exceptions_pkey; Type: CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.screening_exceptions
    ADD CONSTRAINT screening_exceptions_pkey PRIMARY KEY (id);


--
-- TOC entry 3823 (class 2606 OID 34264)
-- Name: survey_responses survey_responses_pkey; Type: CONSTRAINT; Schema: feedback; Owner: ivancho
--

ALTER TABLE ONLY feedback.survey_responses
    ADD CONSTRAINT survey_responses_pkey PRIMARY KEY (id);


--
-- TOC entry 3825 (class 2606 OID 34266)
-- Name: survey_responses survey_responses_type_uk; Type: CONSTRAINT; Schema: feedback; Owner: ivancho
--

ALTER TABLE ONLY feedback.survey_responses
    ADD CONSTRAINT survey_responses_type_uk UNIQUE (contract_id, type);


--
-- TOC entry 3744 (class 2606 OID 33699)
-- Name: assistances assistances_pkey; Type: CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.assistances
    ADD CONSTRAINT assistances_pkey PRIMARY KEY (id);


--
-- TOC entry 3737 (class 2606 OID 33639)
-- Name: contract_field_definitions contract_field_definitions_pkey; Type: CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.contract_field_definitions
    ADD CONSTRAINT contract_field_definitions_pkey PRIMARY KEY (id);


--
-- TOC entry 3739 (class 2606 OID 33641)
-- Name: contract_field_definitions contract_field_definitions_uk; Type: CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.contract_field_definitions
    ADD CONSTRAINT contract_field_definitions_uk UNIQUE (product_id, code);


--
-- TOC entry 3741 (class 2606 OID 33671)
-- Name: coverages coverages_pkey; Type: CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.coverages
    ADD CONSTRAINT coverages_pkey PRIMARY KEY (id);


--
-- TOC entry 3747 (class 2606 OID 33723)
-- Name: exclusions exclusions_pkey; Type: CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.exclusions
    ADD CONSTRAINT exclusions_pkey PRIMARY KEY (id);


--
-- TOC entry 3750 (class 2606 OID 33748)
-- Name: faqs faqs_pkey; Type: CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.faqs
    ADD CONSTRAINT faqs_pkey PRIMARY KEY (id);


--
-- TOC entry 3724 (class 2606 OID 33558)
-- Name: plans plans_code_uk; Type: CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.plans
    ADD CONSTRAINT plans_code_uk UNIQUE (code);


--
-- TOC entry 3726 (class 2606 OID 33556)
-- Name: plans plans_pkey; Type: CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.plans
    ADD CONSTRAINT plans_pkey PRIMARY KEY (id);


--
-- TOC entry 3720 (class 2606 OID 33538)
-- Name: products products_code_uk; Type: CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.products
    ADD CONSTRAINT products_code_uk UNIQUE (code);


--
-- TOC entry 3722 (class 2606 OID 33536)
-- Name: products products_pkey; Type: CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- TOC entry 3729 (class 2606 OID 33586)
-- Name: rule_definitions rule_definitions_code_uk; Type: CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.rule_definitions
    ADD CONSTRAINT rule_definitions_code_uk UNIQUE (code);


--
-- TOC entry 3731 (class 2606 OID 33584)
-- Name: rule_definitions rule_definitions_pkey; Type: CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.rule_definitions
    ADD CONSTRAINT rule_definitions_pkey PRIMARY KEY (id);


--
-- TOC entry 3735 (class 2606 OID 33605)
-- Name: subscription_rules subscription_rules_pkey; Type: CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.subscription_rules
    ADD CONSTRAINT subscription_rules_pkey PRIMARY KEY (id);


--
-- TOC entry 3784 (class 2606 OID 33987)
-- Name: beneficiaries beneficiaries_pkey; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.beneficiaries
    ADD CONSTRAINT beneficiaries_pkey PRIMARY KEY (id);


--
-- TOC entry 3791 (class 2606 OID 34051)
-- Name: consents consents_document_uk; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.consents
    ADD CONSTRAINT consents_document_uk UNIQUE (contract_id, document_type);


--
-- TOC entry 3795 (class 2606 OID 34049)
-- Name: consents consents_pkey; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.consents
    ADD CONSTRAINT consents_pkey PRIMARY KEY (id);


--
-- TOC entry 3779 (class 2606 OID 33957)
-- Name: contract_details contract_details_field_uk; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contract_details
    ADD CONSTRAINT contract_details_field_uk UNIQUE (contract_id, field_definition_id);


--
-- TOC entry 3781 (class 2606 OID 33955)
-- Name: contract_details contract_details_pkey; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contract_details
    ADD CONSTRAINT contract_details_pkey PRIMARY KEY (id);


--
-- TOC entry 3809 (class 2606 OID 34149)
-- Name: contract_events contract_events_pkey; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contract_events
    ADD CONSTRAINT contract_events_pkey PRIMARY KEY (id);


--
-- TOC entry 3769 (class 2606 OID 33909)
-- Name: contract_parties contract_parties_contract_uk; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contract_parties
    ADD CONSTRAINT contract_parties_contract_uk UNIQUE (id, contract_id);


--
-- TOC entry 3774 (class 2606 OID 33905)
-- Name: contract_parties contract_parties_pkey; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contract_parties
    ADD CONSTRAINT contract_parties_pkey PRIMARY KEY (id);


--
-- TOC entry 3776 (class 2606 OID 33907)
-- Name: contract_parties contract_parties_role_uk; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contract_parties
    ADD CONSTRAINT contract_parties_role_uk UNIQUE (contract_id, role);


--
-- TOC entry 3762 (class 2606 OID 33874)
-- Name: contracts contracts_number_uk; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contracts
    ADD CONSTRAINT contracts_number_uk UNIQUE (number);


--
-- TOC entry 3764 (class 2606 OID 33872)
-- Name: contracts contracts_pkey; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contracts
    ADD CONSTRAINT contracts_pkey PRIMARY KEY (id);


--
-- TOC entry 3787 (class 2606 OID 34024)
-- Name: otp_challenges otp_challenges_contract_uk; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.otp_challenges
    ADD CONSTRAINT otp_challenges_contract_uk UNIQUE (id, contract_id);


--
-- TOC entry 3789 (class 2606 OID 34022)
-- Name: otp_challenges otp_challenges_pkey; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.otp_challenges
    ADD CONSTRAINT otp_challenges_pkey PRIMARY KEY (id);


--
-- TOC entry 3803 (class 2606 OID 34117)
-- Name: payment_notifications payment_notifications_pkey; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.payment_notifications
    ADD CONSTRAINT payment_notifications_pkey PRIMARY KEY (id);


--
-- TOC entry 3797 (class 2606 OID 34092)
-- Name: qr_payments qr_payments_bank_tx_uk; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.qr_payments
    ADD CONSTRAINT qr_payments_bank_tx_uk UNIQUE (bank_transaction_id);


--
-- TOC entry 3801 (class 2606 OID 34090)
-- Name: qr_payments qr_payments_pkey; Type: CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.qr_payments
    ADD CONSTRAINT qr_payments_pkey PRIMARY KEY (id);


--
-- TOC entry 3818 (class 1259 OID 34248)
-- Name: identity_readings_contract_idx; Type: INDEX; Schema: compliance; Owner: ivancho
--

CREATE INDEX identity_readings_contract_idx ON compliance.identity_readings USING btree (contract_id) WHERE (contract_id IS NOT NULL);


--
-- TOC entry 3819 (class 1259 OID 34247)
-- Name: identity_readings_person_idx; Type: INDEX; Schema: compliance; Owner: ivancho
--

CREATE INDEX identity_readings_person_idx ON compliance.identity_readings USING btree (person_id) WHERE (person_id IS NOT NULL);


--
-- TOC entry 3752 (class 1259 OID 33782)
-- Name: pep_declarations_current_uk; Type: INDEX; Schema: compliance; Owner: ivancho
--

CREATE UNIQUE INDEX pep_declarations_current_uk ON compliance.pep_declarations USING btree (person_id) WHERE (superseded_at IS NULL);


--
-- TOC entry 3758 (class 1259 OID 33845)
-- Name: pep_partners_declaration_idx; Type: INDEX; Schema: compliance; Owner: ivancho
--

CREATE INDEX pep_partners_declaration_idx ON compliance.pep_partners USING btree (pep_declaration_id);


--
-- TOC entry 3755 (class 1259 OID 33816)
-- Name: pep_relatives_declaration_idx; Type: INDEX; Schema: compliance; Owner: ivancho
--

CREATE INDEX pep_relatives_declaration_idx ON compliance.pep_relatives USING btree (pep_declaration_id);


--
-- TOC entry 3817 (class 1259 OID 34213)
-- Name: screening_items_screening_idx; Type: INDEX; Schema: compliance; Owner: ivancho
--

CREATE INDEX screening_items_screening_idx ON compliance.screening_items USING btree (screening_id);


--
-- TOC entry 3810 (class 1259 OID 34191)
-- Name: screenings_contract_idx; Type: INDEX; Schema: compliance; Owner: ivancho
--

CREATE INDEX screenings_contract_idx ON compliance.screenings USING btree (contract_id, person_id, provider);


--
-- TOC entry 3811 (class 1259 OID 34193)
-- Name: screenings_exception_idx; Type: INDEX; Schema: compliance; Owner: ivancho
--

CREATE INDEX screenings_exception_idx ON compliance.screenings USING btree (exception_id) WHERE (exception_id IS NOT NULL);


--
-- TOC entry 3812 (class 1259 OID 34192)
-- Name: screenings_person_idx; Type: INDEX; Schema: compliance; Owner: ivancho
--

CREATE INDEX screenings_person_idx ON compliance.screenings USING btree (person_id, created_at DESC);


--
-- TOC entry 3713 (class 1259 OID 33491)
-- Name: agents_person_idx; Type: INDEX; Schema: core; Owner: ivancho
--

CREATE INDEX agents_person_idx ON core.agents USING btree (person_id);


--
-- TOC entry 3688 (class 1259 OID 33360)
-- Name: cities_department_idx; Type: INDEX; Schema: core; Owner: ivancho
--

CREATE INDEX cities_department_idx ON core.cities USING btree (department) WHERE is_active;


--
-- TOC entry 3716 (class 1259 OID 33519)
-- Name: screening_exceptions_lookup_idx; Type: INDEX; Schema: core; Owner: ivancho
--

CREATE INDEX screening_exceptions_lookup_idx ON core.screening_exceptions USING btree (person_id, provider) WHERE is_active;


--
-- TOC entry 3745 (class 1259 OID 33705)
-- Name: assistances_plan_idx; Type: INDEX; Schema: offer; Owner: ivancho
--

CREATE INDEX assistances_plan_idx ON offer.assistances USING btree (plan_id) WHERE is_active;


--
-- TOC entry 3742 (class 1259 OID 33677)
-- Name: coverages_plan_idx; Type: INDEX; Schema: offer; Owner: ivancho
--

CREATE INDEX coverages_plan_idx ON offer.coverages USING btree (plan_id) WHERE is_active;


--
-- TOC entry 3748 (class 1259 OID 33729)
-- Name: exclusions_plan_idx; Type: INDEX; Schema: offer; Owner: ivancho
--

CREATE INDEX exclusions_plan_idx ON offer.exclusions USING btree (plan_id) WHERE is_active;


--
-- TOC entry 3751 (class 1259 OID 33754)
-- Name: faqs_product_idx; Type: INDEX; Schema: offer; Owner: ivancho
--

CREATE INDEX faqs_product_idx ON offer.faqs USING btree (product_id) WHERE is_active;


--
-- TOC entry 3727 (class 1259 OID 33564)
-- Name: plans_product_idx; Type: INDEX; Schema: offer; Owner: ivancho
--

CREATE INDEX plans_product_idx ON offer.plans USING btree (product_id);


--
-- TOC entry 3732 (class 1259 OID 33617)
-- Name: subscription_rules_definition_idx; Type: INDEX; Schema: offer; Owner: ivancho
--

CREATE INDEX subscription_rules_definition_idx ON offer.subscription_rules USING btree (definition_id);


--
-- TOC entry 3733 (class 1259 OID 33616)
-- Name: subscription_rules_lookup_idx; Type: INDEX; Schema: offer; Owner: ivancho
--

CREATE INDEX subscription_rules_lookup_idx ON offer.subscription_rules USING btree (plan_id, definition_id, valid_from) WHERE is_active;


--
-- TOC entry 3782 (class 1259 OID 33998)
-- Name: beneficiaries_contract_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX beneficiaries_contract_idx ON sales.beneficiaries USING btree (contract_id);


--
-- TOC entry 3792 (class 1259 OID 34068)
-- Name: consents_otp_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX consents_otp_idx ON sales.consents USING btree (otp_challenge_id) WHERE (otp_challenge_id IS NOT NULL);


--
-- TOC entry 3793 (class 1259 OID 34067)
-- Name: consents_party_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX consents_party_idx ON sales.consents USING btree (contract_party_id);


--
-- TOC entry 3777 (class 1259 OID 33968)
-- Name: contract_details_field_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX contract_details_field_idx ON sales.contract_details USING btree (field_definition_id);


--
-- TOC entry 3806 (class 1259 OID 34155)
-- Name: contract_events_contract_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX contract_events_contract_idx ON sales.contract_events USING btree (contract_id, created_at);


--
-- TOC entry 3807 (class 1259 OID 34156)
-- Name: contract_events_pending_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX contract_events_pending_idx ON sales.contract_events USING btree (next_attempt_at) WHERE (status = 'Pendiente'::text);


--
-- TOC entry 3767 (class 1259 OID 33937)
-- Name: contract_parties_agent_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX contract_parties_agent_idx ON sales.contract_parties USING btree (agent_id) WHERE (agent_id IS NOT NULL);


--
-- TOC entry 3770 (class 1259 OID 33935)
-- Name: contract_parties_insured_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX contract_parties_insured_idx ON sales.contract_parties USING btree (person_id) WHERE (role = 'Asegurado'::text);


--
-- TOC entry 3771 (class 1259 OID 33938)
-- Name: contract_parties_pep_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX contract_parties_pep_idx ON sales.contract_parties USING btree (pep_declaration_id) WHERE (pep_declaration_id IS NOT NULL);


--
-- TOC entry 3772 (class 1259 OID 33936)
-- Name: contract_parties_person_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX contract_parties_person_idx ON sales.contract_parties USING btree (person_id);


--
-- TOC entry 3765 (class 1259 OID 33881)
-- Name: contracts_plan_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX contracts_plan_idx ON sales.contracts USING btree (plan_id);


--
-- TOC entry 3766 (class 1259 OID 33880)
-- Name: contracts_status_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX contracts_status_idx ON sales.contracts USING btree (status, updated_at);


--
-- TOC entry 3785 (class 1259 OID 34030)
-- Name: otp_challenges_contract_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX otp_challenges_contract_idx ON sales.otp_challenges USING btree (contract_id, created_at DESC);


--
-- TOC entry 3804 (class 1259 OID 34124)
-- Name: payment_notifications_qr_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX payment_notifications_qr_idx ON sales.payment_notifications USING btree (qr_payment_id) WHERE (qr_payment_id IS NOT NULL);


--
-- TOC entry 3805 (class 1259 OID 34123)
-- Name: payment_notifications_tx_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX payment_notifications_tx_idx ON sales.payment_notifications USING btree (bank_transaction_id);


--
-- TOC entry 3798 (class 1259 OID 34099)
-- Name: qr_payments_contract_idx; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE INDEX qr_payments_contract_idx ON sales.qr_payments USING btree (contract_id, created_at DESC);


--
-- TOC entry 3799 (class 1259 OID 34098)
-- Name: qr_payments_one_pending_uk; Type: INDEX; Schema: sales; Owner: ivancho
--

CREATE UNIQUE INDEX qr_payments_one_pending_uk ON sales.qr_payments USING btree (contract_id) WHERE (status = 'Pendiente'::text);


--
-- TOC entry 3869 (class 2606 OID 34242)
-- Name: identity_readings identity_readings_contract_id_fkey; Type: FK CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.identity_readings
    ADD CONSTRAINT identity_readings_contract_id_fkey FOREIGN KEY (contract_id) REFERENCES sales.contracts(id);


--
-- TOC entry 3870 (class 2606 OID 34237)
-- Name: identity_readings identity_readings_person_id_fkey; Type: FK CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.identity_readings
    ADD CONSTRAINT identity_readings_person_id_fkey FOREIGN KEY (person_id) REFERENCES core.people(id);


--
-- TOC entry 3840 (class 2606 OID 33777)
-- Name: pep_declarations pep_declarations_exercise_country_id_fkey; Type: FK CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.pep_declarations
    ADD CONSTRAINT pep_declarations_exercise_country_id_fkey FOREIGN KEY (exercise_country_id) REFERENCES core.nationalities(id);


--
-- TOC entry 3841 (class 2606 OID 33772)
-- Name: pep_declarations pep_declarations_person_id_fkey; Type: FK CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.pep_declarations
    ADD CONSTRAINT pep_declarations_person_id_fkey FOREIGN KEY (person_id) REFERENCES core.people(id);


--
-- TOC entry 3845 (class 2606 OID 33835)
-- Name: pep_partners pep_partners_pep_declaration_id_fkey; Type: FK CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.pep_partners
    ADD CONSTRAINT pep_partners_pep_declaration_id_fkey FOREIGN KEY (pep_declaration_id) REFERENCES compliance.pep_declarations(id);


--
-- TOC entry 3846 (class 2606 OID 33840)
-- Name: pep_partners pep_partners_relationship_id_fkey; Type: FK CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.pep_partners
    ADD CONSTRAINT pep_partners_relationship_id_fkey FOREIGN KEY (relationship_id) REFERENCES core.catalogs(id);


--
-- TOC entry 3842 (class 2606 OID 33811)
-- Name: pep_relatives pep_relatives_nationality_id_fkey; Type: FK CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.pep_relatives
    ADD CONSTRAINT pep_relatives_nationality_id_fkey FOREIGN KEY (nationality_id) REFERENCES core.nationalities(id);


--
-- TOC entry 3843 (class 2606 OID 33801)
-- Name: pep_relatives pep_relatives_pep_declaration_id_fkey; Type: FK CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.pep_relatives
    ADD CONSTRAINT pep_relatives_pep_declaration_id_fkey FOREIGN KEY (pep_declaration_id) REFERENCES compliance.pep_declarations(id);


--
-- TOC entry 3844 (class 2606 OID 33806)
-- Name: pep_relatives pep_relatives_relationship_id_fkey; Type: FK CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.pep_relatives
    ADD CONSTRAINT pep_relatives_relationship_id_fkey FOREIGN KEY (relationship_id) REFERENCES core.catalogs(id);


--
-- TOC entry 3868 (class 2606 OID 34208)
-- Name: screening_items screening_items_screening_id_fkey; Type: FK CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.screening_items
    ADD CONSTRAINT screening_items_screening_id_fkey FOREIGN KEY (screening_id) REFERENCES compliance.screenings(id);


--
-- TOC entry 3865 (class 2606 OID 34181)
-- Name: screenings screenings_contract_id_fkey; Type: FK CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.screenings
    ADD CONSTRAINT screenings_contract_id_fkey FOREIGN KEY (contract_id) REFERENCES sales.contracts(id);


--
-- TOC entry 3866 (class 2606 OID 34186)
-- Name: screenings screenings_exception_id_fkey; Type: FK CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.screenings
    ADD CONSTRAINT screenings_exception_id_fkey FOREIGN KEY (exception_id) REFERENCES core.screening_exceptions(id);


--
-- TOC entry 3867 (class 2606 OID 34176)
-- Name: screenings screenings_person_id_fkey; Type: FK CONSTRAINT; Schema: compliance; Owner: ivancho
--

ALTER TABLE ONLY compliance.screenings
    ADD CONSTRAINT screenings_person_id_fkey FOREIGN KEY (person_id) REFERENCES core.people(id);


--
-- TOC entry 3829 (class 2606 OID 33481)
-- Name: agents agents_agency_id_fkey; Type: FK CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.agents
    ADD CONSTRAINT agents_agency_id_fkey FOREIGN KEY (agency_id) REFERENCES core.agencies(id);


--
-- TOC entry 3830 (class 2606 OID 33486)
-- Name: agents agents_person_id_fkey; Type: FK CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.agents
    ADD CONSTRAINT agents_person_id_fkey FOREIGN KEY (person_id) REFERENCES core.people(id);


--
-- TOC entry 3826 (class 2606 OID 33432)
-- Name: people people_city_id_fkey; Type: FK CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.people
    ADD CONSTRAINT people_city_id_fkey FOREIGN KEY (city_id) REFERENCES core.cities(id);


--
-- TOC entry 3827 (class 2606 OID 33427)
-- Name: people people_nationality_id_fkey; Type: FK CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.people
    ADD CONSTRAINT people_nationality_id_fkey FOREIGN KEY (nationality_id) REFERENCES core.nationalities(id);


--
-- TOC entry 3828 (class 2606 OID 33437)
-- Name: people people_occupation_id_fkey; Type: FK CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.people
    ADD CONSTRAINT people_occupation_id_fkey FOREIGN KEY (occupation_id) REFERENCES core.occupations(id);


--
-- TOC entry 3831 (class 2606 OID 33514)
-- Name: screening_exceptions screening_exceptions_person_id_fkey; Type: FK CONSTRAINT; Schema: core; Owner: ivancho
--

ALTER TABLE ONLY core.screening_exceptions
    ADD CONSTRAINT screening_exceptions_person_id_fkey FOREIGN KEY (person_id) REFERENCES core.people(id);


--
-- TOC entry 3871 (class 2606 OID 34267)
-- Name: survey_responses survey_responses_contract_id_fkey; Type: FK CONSTRAINT; Schema: feedback; Owner: ivancho
--

ALTER TABLE ONLY feedback.survey_responses
    ADD CONSTRAINT survey_responses_contract_id_fkey FOREIGN KEY (contract_id) REFERENCES sales.contracts(id);


--
-- TOC entry 3837 (class 2606 OID 33700)
-- Name: assistances assistances_plan_id_fkey; Type: FK CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.assistances
    ADD CONSTRAINT assistances_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES offer.plans(id);


--
-- TOC entry 3835 (class 2606 OID 33642)
-- Name: contract_field_definitions contract_field_definitions_product_id_fkey; Type: FK CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.contract_field_definitions
    ADD CONSTRAINT contract_field_definitions_product_id_fkey FOREIGN KEY (product_id) REFERENCES offer.products(id);


--
-- TOC entry 3836 (class 2606 OID 33672)
-- Name: coverages coverages_plan_id_fkey; Type: FK CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.coverages
    ADD CONSTRAINT coverages_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES offer.plans(id);


--
-- TOC entry 3838 (class 2606 OID 33724)
-- Name: exclusions exclusions_plan_id_fkey; Type: FK CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.exclusions
    ADD CONSTRAINT exclusions_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES offer.plans(id);


--
-- TOC entry 3839 (class 2606 OID 33749)
-- Name: faqs faqs_product_id_fkey; Type: FK CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.faqs
    ADD CONSTRAINT faqs_product_id_fkey FOREIGN KEY (product_id) REFERENCES offer.products(id);


--
-- TOC entry 3832 (class 2606 OID 33559)
-- Name: plans plans_product_id_fkey; Type: FK CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.plans
    ADD CONSTRAINT plans_product_id_fkey FOREIGN KEY (product_id) REFERENCES offer.products(id);


--
-- TOC entry 3833 (class 2606 OID 33611)
-- Name: subscription_rules subscription_rules_definition_id_fkey; Type: FK CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.subscription_rules
    ADD CONSTRAINT subscription_rules_definition_id_fkey FOREIGN KEY (definition_id) REFERENCES offer.rule_definitions(id);


--
-- TOC entry 3834 (class 2606 OID 33606)
-- Name: subscription_rules subscription_rules_plan_id_fkey; Type: FK CONSTRAINT; Schema: offer; Owner: ivancho
--

ALTER TABLE ONLY offer.subscription_rules
    ADD CONSTRAINT subscription_rules_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES offer.plans(id);


--
-- TOC entry 3856 (class 2606 OID 33988)
-- Name: beneficiaries beneficiaries_contract_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.beneficiaries
    ADD CONSTRAINT beneficiaries_contract_id_fkey FOREIGN KEY (contract_id) REFERENCES sales.contracts(id);


--
-- TOC entry 3857 (class 2606 OID 33993)
-- Name: beneficiaries beneficiaries_relationship_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.beneficiaries
    ADD CONSTRAINT beneficiaries_relationship_id_fkey FOREIGN KEY (relationship_id) REFERENCES core.relationships(id);


--
-- TOC entry 3859 (class 2606 OID 34052)
-- Name: consents consents_contract_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.consents
    ADD CONSTRAINT consents_contract_id_fkey FOREIGN KEY (contract_id) REFERENCES sales.contracts(id);


--
-- TOC entry 3860 (class 2606 OID 34062)
-- Name: consents consents_otp_fk; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.consents
    ADD CONSTRAINT consents_otp_fk FOREIGN KEY (otp_challenge_id, contract_id) REFERENCES sales.otp_challenges(id, contract_id);


--
-- TOC entry 3861 (class 2606 OID 34057)
-- Name: consents consents_party_fk; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.consents
    ADD CONSTRAINT consents_party_fk FOREIGN KEY (contract_party_id, contract_id) REFERENCES sales.contract_parties(id, contract_id);


--
-- TOC entry 3854 (class 2606 OID 33958)
-- Name: contract_details contract_details_contract_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contract_details
    ADD CONSTRAINT contract_details_contract_id_fkey FOREIGN KEY (contract_id) REFERENCES sales.contracts(id);


--
-- TOC entry 3855 (class 2606 OID 33963)
-- Name: contract_details contract_details_field_definition_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contract_details
    ADD CONSTRAINT contract_details_field_definition_id_fkey FOREIGN KEY (field_definition_id) REFERENCES offer.contract_field_definitions(id);


--
-- TOC entry 3864 (class 2606 OID 34150)
-- Name: contract_events contract_events_contract_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contract_events
    ADD CONSTRAINT contract_events_contract_id_fkey FOREIGN KEY (contract_id) REFERENCES sales.contracts(id);


--
-- TOC entry 3848 (class 2606 OID 33920)
-- Name: contract_parties contract_parties_agent_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contract_parties
    ADD CONSTRAINT contract_parties_agent_id_fkey FOREIGN KEY (agent_id) REFERENCES core.agents(id);


--
-- TOC entry 3849 (class 2606 OID 33910)
-- Name: contract_parties contract_parties_contract_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contract_parties
    ADD CONSTRAINT contract_parties_contract_id_fkey FOREIGN KEY (contract_id) REFERENCES sales.contracts(id);


--
-- TOC entry 3850 (class 2606 OID 33930)
-- Name: contract_parties contract_parties_nationality_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contract_parties
    ADD CONSTRAINT contract_parties_nationality_id_fkey FOREIGN KEY (nationality_id) REFERENCES core.nationalities(id);


--
-- TOC entry 3851 (class 2606 OID 33925)
-- Name: contract_parties contract_parties_pep_declaration_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contract_parties
    ADD CONSTRAINT contract_parties_pep_declaration_id_fkey FOREIGN KEY (pep_declaration_id) REFERENCES compliance.pep_declarations(id);


--
-- TOC entry 3852 (class 2606 OID 33915)
-- Name: contract_parties contract_parties_person_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contract_parties
    ADD CONSTRAINT contract_parties_person_id_fkey FOREIGN KEY (person_id) REFERENCES core.people(id);


--
-- TOC entry 3853 (class 2606 OID 34275)
-- Name: contract_parties contract_parties_relationship_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contract_parties
    ADD CONSTRAINT contract_parties_relationship_id_fkey FOREIGN KEY (relationship_id) REFERENCES core.catalogs(id);


--
-- TOC entry 3847 (class 2606 OID 33875)
-- Name: contracts contracts_plan_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.contracts
    ADD CONSTRAINT contracts_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES offer.plans(id);


--
-- TOC entry 3858 (class 2606 OID 34025)
-- Name: otp_challenges otp_challenges_contract_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.otp_challenges
    ADD CONSTRAINT otp_challenges_contract_id_fkey FOREIGN KEY (contract_id) REFERENCES sales.contracts(id);


--
-- TOC entry 3863 (class 2606 OID 34118)
-- Name: payment_notifications payment_notifications_qr_payment_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.payment_notifications
    ADD CONSTRAINT payment_notifications_qr_payment_id_fkey FOREIGN KEY (qr_payment_id) REFERENCES sales.qr_payments(id);


--
-- TOC entry 3862 (class 2606 OID 34093)
-- Name: qr_payments qr_payments_contract_id_fkey; Type: FK CONSTRAINT; Schema: sales; Owner: ivancho
--

ALTER TABLE ONLY sales.qr_payments
    ADD CONSTRAINT qr_payments_contract_id_fkey FOREIGN KEY (contract_id) REFERENCES sales.contracts(id);


-- Completed on 2026-11-30 23:22:53 -04

--
-- PostgreSQL database dump complete
--

\unrestrict BNMCZwfd1b78HRjQbEaKbFLDxZb9kHeTfuN6lfv1ERoeUTnTVGvbHZX45WocYhg

