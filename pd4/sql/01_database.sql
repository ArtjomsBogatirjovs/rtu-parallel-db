-- Administratīvais konteksts: yugabyte, datu bāze yugabyte.
-- DDL priekšraksti ir atsevišķas autocommit darbības.
-- Paroles vietturis nav darba paroles vērtība.
set password_encryption = 'scram-sha-256';

create role pd4_lab login nosuperuser nocreatedb nocreaterole
    password '<lokala_pd4_lab_parole>';

create database pd4 with owner = pd4_lab colocation = false;

revoke all on database pd4 from public;
grant connect on database pd4 to pd4_lab;
