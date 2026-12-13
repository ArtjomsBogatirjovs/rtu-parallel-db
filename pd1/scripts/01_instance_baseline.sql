-- 1. praktiskais darbs. Vadības instances sākotnējā pārbaude.
-- Savienojums: SYS ar SYSDBA tiesībām; pakalpojums FREE; CDB$ROOT.

-- Q1. Sesijas lietotājs, pašreizējais konteiners un pakalpojums.
select * from dual;

select sys_context('USERENV', 'SESSION_USER') as session_user,
       sys_context('USERENV', 'CON_NAME')     as con_name,
       sys_context('USERENV', 'CON_ID')       as con_id,
       sys_context('USERENV', 'SERVICE_NAME') as service_name
from dual;

-- Q2. Vadības instances nosaukums, pilna versija, izdevums un stāvoklis.
select * from v$instance;

select instance_name,
       version_full,
       edition,
       status,
       database_status
from v$instance;

-- Q3. Pievienojamo datu bāzu atvēršanas režīmi.
select * from v$pdbs;

select con_id,
       name,
       open_mode,
       restricted
from v$pdbs
order by con_id;

-- Q4. Izvēlētie aktīvie fona procesi un to operētājsistēmas identifikatori.
select *
from v$bgprocess b, v$process p
where b.paddr = p.addr
order by b.name;

select b.name,
       b.description,
       p.spid as os_pid
from v$bgprocess b, v$process p
where b.paddr = p.addr
  and (b.name in ('PMON', 'SMON', 'LGWR', 'CKPT', 'MMON', 'RECO')
       or b.name like 'DBW%')
order by b.name;

-- Q5. SGA izmēru rādītāji; 1 MB = 1 048 576 baiti.
-- Rindās ir arī kopsavilkuma rādītāji, tādēļ visu vērtību summa nav SGA lielums.
select * from v$sgainfo
order by name;

select name,
       bytes,
       round(bytes / 1024 / 1024, 2) as size_mb,
       resizeable,
       con_id
from v$sgainfo
order by name;

-- Q6. Atlasītie inicializācijas parametri, kas ir spēkā pašreizējā sesijā.
-- Parametra vērtība nav automātiski vienāda ar faktiski piešķirto atmiņu.
select * from v$parameter;

select name,
       value,
       display_value,
       issys_modifiable,
       ispdb_modifiable
from v$parameter
where name in (
    'cpu_count',
    'db_block_size',
    'memory_target',
    'memory_max_target',
    'sga_target',
    'sga_max_size',
    'pga_aggregate_target',
    'pga_aggregate_limit',
    'db_cache_size',
    'shared_pool_size',
    'log_buffer',
    'db_cache_advice',
    'statistics_level'
)
order by name;
