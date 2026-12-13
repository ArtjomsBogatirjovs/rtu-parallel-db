-- PD2: pēc papildu indeksu izveides.
-- Plāni un noslēguma vaicājumi izmanto vienas sesijas PLAN_TABLE datus.
alter session set optimizer_mode = all_rows;
alter session disable parallel query;

-- Q1: Klientu identifikatoru diapazons (range priekšrocība; hash ierobežojums).
explain plan set statement_id = 'a_q1_heap' for
select count(*) as row_count, sum(p.summa) as total
from pasutijumi p
where p.klienta_id >= 251 and p.klienta_id < 501;

explain plan set statement_id = 'a_q1_range' for
select count(*) as row_count, sum(p.summa) as total
from pasutijumi_range p
where p.klienta_id >= 251 and p.klienta_id < 501;

explain plan set statement_id = 'a_q1_hash' for
select count(*) as row_count, sum(p.summa) as total
from pasutijumi_hash p
where p.klienta_id >= 251 and p.klienta_id < 501;

-- Q2: Viens klienta identifikators (hash priekšrocība).
explain plan set statement_id = 'a_q2_heap' for
select count(*) as row_count, sum(p.summa) as total
from pasutijumi p
where p.klienta_id = 321;

explain plan set statement_id = 'a_q2_hash' for
select count(*) as row_count, sum(p.summa) as total
from pasutijumi_hash p
where p.klienta_id = 321;

-- Q3: Pasūtījuma datums, kas nav tabulu sadalīšanas atslēga (range un reference ierobežojums).
explain plan set statement_id = 'a_q3_heap' for
select count(*) as row_count,
       sum(p.summa * (100 - k.atlaide)) / 100 as total
from pasutijumi p, klienti k
where p.klienta_id = k.id
  and p.pasut_datums = date '2025-05-15';

explain plan set statement_id = 'a_q3_range' for
select count(*) as row_count,
       sum(p.summa * (100 - k.atlaide)) / 100 as total
from pasutijumi_range p, klienti k
where p.klienta_id = k.id
  and p.pasut_datums = date '2025-05-15';

explain plan set statement_id = 'a_q3_hash' for
select count(*) as row_count,
       sum(p.summa * (100 - k.atlaide)) / 100 as total
from pasutijumi_hash p, klienti k
where p.klienta_id = k.id
  and p.pasut_datums = date '2025-05-15';

explain plan set statement_id = 'a_q3_ref' for
select count(*) as row_count,
       sum(p.summa * (100 - k.atlaide)) / 100 as total
from pasutijumi_ref p, klienti_range k
where p.klienta_id = k.id
  and p.pasut_datums = date '2025-05-15';

-- Q4: Klienta reģistrācijas datuma diapazons (reference priekšrocība).
explain plan set statement_id = 'a_q4_heap' for
select count(*) as row_count,
       sum(p.summa * (100 - k.atlaide)) / 100 as total
from pasutijumi p, klienti k
where p.klienta_id = k.id
  and k.reg_datums >= date '2024-04-01'
  and k.reg_datums < date '2024-07-01';

explain plan set statement_id = 'a_q4_ref' for
select count(*) as row_count,
       sum(p.summa * (100 - k.atlaide)) / 100 as total
from pasutijumi_ref p, klienti_range k
where p.klienta_id = k.id
  and k.reg_datums >= date '2024-04-01'
  and k.reg_datums < date '2024-07-01';

-- Rezultāti un COST (no katra atsevišķā vaicājuma plāna).
with rezultati as (
    select 'a_q1_heap' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count, sum(p.summa) as total
        from pasutijumi p
        where p.klienta_id >= 251 and p.klienta_id < 501
    ) r
    union all
    select 'a_q1_range' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count, sum(p.summa) as total
        from pasutijumi_range p
        where p.klienta_id >= 251 and p.klienta_id < 501
    ) r
    union all
    select 'a_q1_hash' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count, sum(p.summa) as total
        from pasutijumi_hash p
        where p.klienta_id >= 251 and p.klienta_id < 501
    ) r
    union all
    select 'a_q2_heap' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count, sum(p.summa) as total
        from pasutijumi p
        where p.klienta_id = 321
    ) r
    union all
    select 'a_q2_hash' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count, sum(p.summa) as total
        from pasutijumi_hash p
        where p.klienta_id = 321
    ) r
    union all
    select 'a_q3_heap' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count,
               sum(p.summa * (100 - k.atlaide)) / 100 as total
        from pasutijumi p, klienti k
        where p.klienta_id = k.id
          and p.pasut_datums = date '2025-05-15'
    ) r
    union all
    select 'a_q3_range' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count,
               sum(p.summa * (100 - k.atlaide)) / 100 as total
        from pasutijumi_range p, klienti k
        where p.klienta_id = k.id
          and p.pasut_datums = date '2025-05-15'
    ) r
    union all
    select 'a_q3_hash' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count,
               sum(p.summa * (100 - k.atlaide)) / 100 as total
        from pasutijumi_hash p, klienti k
        where p.klienta_id = k.id
          and p.pasut_datums = date '2025-05-15'
    ) r
    union all
    select 'a_q3_ref' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count,
               sum(p.summa * (100 - k.atlaide)) / 100 as total
        from pasutijumi_ref p, klienti_range k
        where p.klienta_id = k.id
          and p.pasut_datums = date '2025-05-15'
    ) r
    union all
    select 'a_q4_heap' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count,
               sum(p.summa * (100 - k.atlaide)) / 100 as total
        from pasutijumi p, klienti k
        where p.klienta_id = k.id
          and k.reg_datums >= date '2024-04-01'
          and k.reg_datums < date '2024-07-01'
    ) r
    union all
    select 'a_q4_ref' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count,
               sum(p.summa * (100 - k.atlaide)) / 100 as total
        from pasutijumi_ref p, klienti_range k
        where p.klienta_id = k.id
          and k.reg_datums >= date '2024-04-01'
          and k.reg_datums < date '2024-07-01'
    ) r
)
select r.statement_id, r.row_count, r.total, p.cost
from rezultati r, plan_table p
where p.statement_id = r.statement_id and p.id = 0
order by r.statement_id;

-- Visas plāna darbības pielikumam; pstart/pstop ir nodalījumu robežas.
select statement_id, id, parent_id, depth, operation, options,
       object_name, cardinality, cost,
       partition_start as pstart, partition_stop as pstop,
       access_predicates, filter_predicates
from plan_table
where statement_id like 'a\_%' escape '\'
order by statement_id, id;
