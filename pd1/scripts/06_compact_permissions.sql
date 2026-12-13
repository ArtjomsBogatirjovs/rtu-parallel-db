-- PD1_SYS_PDB: SYS AS SYSDBA, FREEPDB1.

-- Tikai faktisko plānu un segmentu metadatu iegūšanai vajadzīgās tiesības.
grant select on sys.v_$sql to pd1;
grant select on sys.v_$sql_plan to pd1;
grant select on sys.v_$sql_plan_statistics_all to pd1;
grant select on sys.v_$session to pd1;
grant execute on sys.dbms_xplan to pd1;
grant execute on sys.dbms_space to pd1;
grant execute on sys.dbms_stats to pd1;
