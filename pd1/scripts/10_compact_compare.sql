-- PD1 / FREEPDB1. Četri salīdzināmi vaicājumi, trīs pilni faktiskie plāni.
-- Izpildīt secīgi C1, P1, C2, P2, C3, P3, C4, M7. Katru vienreiz.
-- COST ir optimizatora novērtējums; buffer_gets ir faktiskie loģiskie lasījumi.
-- Fiziskos lasījumus ietekmē kešatmiņas stāvoklis.

-- C1. Kaudzes tabulas ar indeksa piekļuvi klientam.
select /*+ gather_plan_statistics no_result_cache no_parallel index(k ix_klienti_heap_nos) */ /* pd1f_c1 */
       count(*) as pasutijumu_skaits,
       sum(p.summa) as summa_kopa
from pd1.klienti_heap k, pd1.pasutijumi_heap p
where k.klienta_id = p.klienta_id
  and k.nosaukums = 'Klients 0777';

-- P1. Faktiskais C1 plāns ar pēdējās izpildes statistiku.
select x.plan_table_output
from (
    select sql_id, child_number
    from v$sql
    where parsing_schema_name = 'PD1'
      and lower(ltrim(sql_text)) like 'select /*+%'
      and instr(sql_text, '/* pd1f_c1 */') > 0
      and con_id = to_number(sys_context('USERENV', 'CON_ID'))
    order by last_active_time desc, child_number desc
    fetch first 1 row only
) q,
table(dbms_xplan.display_cursor(q.sql_id, q.child_number,
    'ALLSTATS LAST +COST +PREDICATE')) x;

-- C2. Tabula ar indeksa organizāciju.
select /*+ gather_plan_statistics no_result_cache no_parallel index(k ix_klienti_heap_nos) */ /* pd1f_c2 */
       count(*) as pasutijumu_skaits,
       sum(p.summa) as summa_kopa
from pd1.klienti_heap k, pd1.pasutijumi_iot p
where k.klienta_id = p.klienta_id
  and k.nosaukums = 'Klients 0777';

-- P2. Faktiskais C2 plāns ar pēdējās izpildes statistiku.
select x.plan_table_output
from (
    select sql_id, child_number
    from v$sql
    where parsing_schema_name = 'PD1'
      and lower(ltrim(sql_text)) like 'select /*+%'
      and instr(sql_text, '/* pd1f_c2 */') > 0
      and con_id = to_number(sys_context('USERENV', 'CON_ID'))
    order by last_active_time desc, child_number desc
    fetch first 1 row only
) q,
table(dbms_xplan.display_cursor(q.sql_id, q.child_number,
    'ALLSTATS LAST +COST +PREDICATE')) x;

-- C3. Divu tabulu heš-klasteris.
select /*+ gather_plan_statistics no_result_cache no_parallel index(k ix_klienti_hash_nos) */ /* pd1f_c3 */
       count(*) as pasutijumu_skaits,
       sum(p.summa) as summa_kopa
from pd1.klienti_hash k, pd1.pasutijumi_hash p
where k.klienta_id = p.klienta_id
  and k.nosaukums = 'Klients 0777';

-- P3. Faktiskais C3 plāns ar pēdējās izpildes statistiku.
select x.plan_table_output
from (
    select sql_id, child_number
    from v$sql
    where parsing_schema_name = 'PD1'
      and lower(ltrim(sql_text)) like 'select /*+%'
      and instr(sql_text, '/* pd1f_c3 */') > 0
      and con_id = to_number(sys_context('USERENV', 'CON_ID'))
    order by last_active_time desc, child_number desc
    fetch first 1 row only
) q,
table(dbms_xplan.display_cursor(q.sql_id, q.child_number,
    'ALLSTATS LAST +COST +PREDICATE')) x;

-- C4. Tas pats C1 vaicājums bez indeksu izmantošanas.
select /*+ gather_plan_statistics no_result_cache no_parallel full(k) full(p) no_index(k) no_index(p) */ /* pd1f_c4 */
       count(*) as pasutijumu_skaits,
       sum(p.summa) as summa_kopa
from pd1.klienti_heap k, pd1.pasutijumi_heap p
where k.klienta_id = p.klienta_id
  and k.nosaukums = 'Klients 0777';

-- M7. Viena tabula: četru vaicājumu izmaksas, lasījumi un piekļuves veidi.
-- Lasījumi ņemti no augšējās izpildāmās operācijas, nevis summēti pa plānu.
-- Piekļuves operācijas skaita tikai tad, ja tās tiešām izpildītas (LAST_STARTS > 0).
with q as (
    select sql_id, child_number, con_id,
           regexp_substr(sql_text, 'pd1f_c[1-4]') as tests,
           row_number() over (
               partition by regexp_substr(sql_text, 'pd1f_c[1-4]')
               order by last_active_time desc, child_number desc) as rn
    from v$sql
    where parsing_schema_name = 'PD1'
      and lower(ltrim(sql_text)) like 'select /*+%'
      and regexp_like(sql_text, 'pd1f_c[1-4]')
      and con_id = to_number(sys_context('USERENV', 'CON_ID'))
)
select q.tests,
       max(case when p.id = 0 then p.cost end) as cost,
       max(case when p.id = 1 then p.last_cr_buffer_gets + p.last_cu_buffer_gets end) as buffer_gets,
       max(case when p.id = 1 then p.last_disk_reads end) as physical_reads,
       max(case when p.last_starts > 0 and
                     (p.operation like '%JOIN%' or p.operation = 'NESTED LOOPS')
                then p.operation end) as join_method,
       case when max(p.last_starts) > 0 then
           sum(case when p.last_starts > 0 and p.operation = 'INDEX' then 1 else 0 end)
       end as index_ops,
       case when max(p.last_starts) > 0 then
           sum(case when p.last_starts > 0 and p.operation = 'TABLE ACCESS'
                     and p.options = 'FULL' then 1 else 0 end)
       end as full_scans
from q, v$sql_plan_statistics_all p
where q.rn = 1
  and p.sql_id = q.sql_id
  and p.child_number = q.child_number
  and p.con_id = q.con_id
group by q.tests
order by q.tests;
