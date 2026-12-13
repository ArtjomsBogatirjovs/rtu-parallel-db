-- PD2_SYS_PDB: sys ar sysdba tiesībām, FREEPDB1.
-- Datu failu nosaukumus un izvietojumu pārvalda Oracle (OMF).
alter session set db_create_file_dest = '/opt/oracle/oradata';

create tablespace pd2_ts1 datafile size 100m autoextend off
    extent management local autoallocate segment space management auto;
create tablespace pd2_ts2 datafile size 100m autoextend off
    extent management local autoallocate segment space management auto;
create tablespace pd2_ts3 datafile size 100m autoextend off
    extent management local autoallocate segment space management auto;

-- CHANGE_ME_PD2_PASSWORD ir lokālās darba lietotāja paroles vietturis.
create user pd2 identified by "CHANGE_ME_PD2_PASSWORD"
    default tablespace pd2_ts1 temporary tablespace temp
    quota 100m on pd2_ts1 quota 100m on pd2_ts2 quota 100m on pd2_ts3;
grant create session, create table to pd2;
grant execute on sys.dbms_random to pd2;

-- 01_tabultelpas.csv: tabultelpu un to datu failu metadati.
select t.tablespace_name, t.status, t.contents, t.block_size,
       t.extent_management, t.allocation_type, t.segment_space_management,
       f.file_name, f.bytes / 1048576 as size_mb, f.autoextensible
from dba_tablespaces t, dba_data_files f
where t.tablespace_name = f.tablespace_name
  and t.tablespace_name in ('PD2_TS1', 'PD2_TS2', 'PD2_TS3')
order by t.tablespace_name;
