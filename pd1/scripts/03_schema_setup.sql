-- 1. praktiskais darbs. Darba lietotāja izveide.
-- Savienojums: PD1_SYS_PDB; SYS AS SYSDBA; FREEPDB1.

-- Aizvietot <lokala_parole> ar savu paroli tikai lokālajā SQL konsolē.
create user pd1 identified by "<lokala_parole>"
    default tablespace users
    temporary tablespace temp
    quota 512m on users;

-- Minimālās tiesības savienojumam, savām tabulām un klasteriem.
grant create session, create table, create cluster to pd1;

-- Q12. Izveidotā lietotāja pārbaude.
select * from dba_users;

select username, account_status,
       default_tablespace, temporary_tablespace
from dba_users
where username = 'PD1';

