--
-- PostgreSQL database cluster dump
--

-- Started on 2026-03-18 22:48:11

\restrict HGJtLbi3aqnwISEFMBT1uwZ1jMgCmazt1mGn9Jy2jdwVFO4cTF7t6UrxRQtpBUj

SET default_transaction_read_only = off;

SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;

--
-- Roles
--

CREATE ROLE postgres;
ALTER ROLE postgres WITH SUPERUSER INHERIT CREATEROLE CREATEDB LOGIN REPLICATION BYPASSRLS PASSWORD 'SCRAM-SHA-256$4096:DM1uNoDRd3l6oo3q3sWmkA==$+2vQXvVm4k1FEAX2iAfreACvXIdTbrBtCBwG1ty0W1c=:x0JtLEjJgM9RF37iCUdgWYG731IYI71RwDwqaM18YLQ=';

--
-- User Configurations
--








\unrestrict HGJtLbi3aqnwISEFMBT1uwZ1jMgCmazt1mGn9Jy2jdwVFO4cTF7t6UrxRQtpBUj

-- Completed on 2026-03-18 22:48:11

--
-- PostgreSQL database cluster dump complete
--

