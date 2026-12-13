-- PD2: sākotnējā ekstenta lieluma ietekme uz nodalījumu izmantošanu.
-- 1. Izveido tabulas un ievieto tos pašus testa datus. Izpilda vienu reizi.
create table pasutijumi_range_small (
    id number(9) not null,
    klienta_id number(6) not null,
    pasut_datums date not null,
    summa number(10,2) not null,
    constraint pk_pasutijumi_range_small primary key (id)
        using index tablespace pd2_ts3,
    constraint fk_pasutijumi_range_small foreign key (klienta_id)
        references klienti (id)
)
storage (initial 64k)
partition by range (klienta_id)
(
    partition r1 values less than (251) tablespace pd2_ts1,
    partition r2 values less than (501) tablespace pd2_ts2,
    partition r3 values less than (751) tablespace pd2_ts3,
    partition r4 values less than (maxvalue) tablespace pd2_ts1
);

create table pasutijumi_hash_small (
    id number(9) not null,
    klienta_id number(6) not null,
    pasut_datums date not null,
    summa number(10,2) not null,
    constraint pk_pasutijumi_hash_small primary key (id)
        using index tablespace pd2_ts3,
    constraint fk_pasutijumi_hash_small foreign key (klienta_id)
        references klienti (id)
)
storage (initial 64k)
partition by hash (klienta_id)
(
    partition h1 tablespace pd2_ts1,
    partition h2 tablespace pd2_ts2,
    partition h3 tablespace pd2_ts3,
    partition h4 tablespace pd2_ts1
);

create table klienti_range_small (
    id number(6) not null,
    reg_datums date not null,
    atlaide number(2) not null,
    constraint pk_klienti_range_small primary key (id)
        using index tablespace pd2_ts2
)
storage (initial 64k)
partition by range (reg_datums)
(
    partition q1 values less than (date '2024-04-01') tablespace pd2_ts1,
    partition q2 values less than (date '2024-07-01') tablespace pd2_ts2,
    partition q3 values less than (date '2024-10-01') tablespace pd2_ts3,
    partition q4 values less than (maxvalue) tablespace pd2_ts1
);

-- Atsauces sadalījuma DDL izpilde vienā priekšrakstā.
begin
    execute immediate '
        create table pasutijumi_ref_small (
            id number(9) not null,
            klienta_id number(6) not null,
            pasut_datums date not null,
            summa number(10,2) not null,
            constraint pk_pasutijumi_ref_small primary key (id)
                using index tablespace pd2_ts3,
            constraint fk_pasutijumi_ref_small foreign key (klienta_id)
                references klienti_range_small (id)
        )
        storage (initial 64k)
        partition by reference (fk_pasutijumi_ref_small)
    ';
end;
/

-- Visās kopijās ievieto tieši sākotnējās vērtības.
insert into klienti_range_small (id, reg_datums, atlaide)
select id, reg_datums, atlaide from klienti;

insert into pasutijumi_range_small (id, klienta_id, pasut_datums, summa)
select id, klienta_id, pasut_datums, summa from pasutijumi;

insert into pasutijumi_hash_small (id, klienta_id, pasut_datums, summa)
select id, klienta_id, pasut_datums, summa from pasutijumi;

insert into pasutijumi_ref_small (id, klienta_id, pasut_datums, summa)
select id, klienta_id, pasut_datums, summa from pasutijumi;
commit;

-- Jaunajām tabulām apkopo statistiku ar iepriekš izmantotajiem parametriem.
-- Sākotnējo tabulu un indeksu statistiku nemaina.
begin
    for t in (select table_name from user_tables
              where table_name in ('KLIENTI_RANGE_SMALL', 'PASUTIJUMI_RANGE_SMALL',
                     'PASUTIJUMI_HASH_SMALL', 'PASUTIJUMI_REF_SMALL')) loop
        dbms_stats.gather_table_stats(
            ownname => user, tabname => t.table_name,
            estimate_percent => 100, method_opt => 'for all columns size 1',
            degree => 1, granularity => 'ALL', cascade => true);
    end loop;
end;
/

-- 2. 09_ekstenti.csv: faktiskais pirmā ekstenta un visu piešķirto ekstentu apjoms.
-- BLOCKS no tabulu statistikas un piešķirtie bloki nav viens un tas pats rādītājs.
with apjoms as (
    select segment_name, partition_name, tablespace_name,
           max(case when extent_id = 0 then bytes end) / 1024 as first_extent_kb,
           sum(blocks) as allocated_blocks,
           sum(bytes) / 1048576 as allocated_mb,
           count(*) as extent_count
    from user_extents
    where segment_type in ('TABLE', 'TABLE PARTITION')
      and segment_name in (
          'KLIENTI', 'PASUTIJUMI', 'KLIENTI_RANGE', 'PASUTIJUMI_RANGE',
          'PASUTIJUMI_HASH', 'PASUTIJUMI_REF', 'KLIENTI_RANGE_SMALL',
          'PASUTIJUMI_RANGE_SMALL', 'PASUTIJUMI_HASH_SMALL', 'PASUTIJUMI_REF_SMALL')
    group by segment_name, partition_name, tablespace_name
), statistika as (
    select table_name, cast(null as varchar2(128)) as partition_name,
           num_rows, blocks as stats_blocks
    from user_tables
    where table_name in ('KLIENTI', 'PASUTIJUMI')
    union all
    select table_name, partition_name, num_rows, blocks as stats_blocks
    from user_tab_partitions
    where table_name in (
          'KLIENTI_RANGE', 'PASUTIJUMI_RANGE', 'PASUTIJUMI_HASH', 'PASUTIJUMI_REF',
          'KLIENTI_RANGE_SMALL', 'PASUTIJUMI_RANGE_SMALL',
          'PASUTIJUMI_HASH_SMALL', 'PASUTIJUMI_REF_SMALL')
)
select a.segment_name as table_name, a.partition_name, a.tablespace_name,
       s.num_rows, s.stats_blocks, a.first_extent_kb,
       a.allocated_blocks, a.allocated_mb, a.extent_count
from apjoms a, statistika s
where a.segment_name = s.table_name
  and nvl(a.partition_name, '-') = nvl(s.partition_name, '-')
order by a.segment_name, a.partition_name;

-- 3. Vaicājumu plāni ar mazāku sākotnējo ekstentu.
-- Jaunajām tabulām ir tikai primāro atslēgu indeksi.
-- Heap kontrolvaicājumos un klienti tabulā ar no_index izslēdz tikai
-- iepriekš izveidotos papildu indeksus; primāro atslēgu indeksi paliek pieejami.
-- Nepārslēgt sesiju starp explain plan un abiem noslēguma select vaicājumiem.
alter session set optimizer_mode = all_rows;
alter session disable parallel query;

-- Q1: Klientu identifikatoru diapazons.
explain plan set statement_id = 's_q1_heap' for
select /*+ no_index(p ix_heap_klients ix_heap_datums) */ count(*) as row_count, sum(p.summa) as total
from pasutijumi p
where p.klienta_id >= 251 and p.klienta_id < 501;

explain plan set statement_id = 's_q1_range' for
select count(*) as row_count, sum(p.summa) as total
from pasutijumi_range_small p
where p.klienta_id >= 251 and p.klienta_id < 501;

explain plan set statement_id = 's_q1_hash' for
select count(*) as row_count, sum(p.summa) as total
from pasutijumi_hash_small p
where p.klienta_id >= 251 and p.klienta_id < 501;

-- Q2: Viens klienta identifikators.
explain plan set statement_id = 's_q2_heap' for
select /*+ no_index(p ix_heap_klients ix_heap_datums) */ count(*) as row_count, sum(p.summa) as total
from pasutijumi p
where p.klienta_id = 321;

explain plan set statement_id = 's_q2_hash' for
select count(*) as row_count, sum(p.summa) as total
from pasutijumi_hash_small p
where p.klienta_id = 321;

-- Q3: Pasūtījuma datums.
explain plan set statement_id = 's_q3_heap' for
select /*+ no_index(p ix_heap_klients ix_heap_datums) no_index(k ix_k_heap_reg) */ count(*) as row_count,
       sum(p.summa * (100 - k.atlaide)) / 100 as total
from pasutijumi p, klienti k
where p.klienta_id = k.id
  and p.pasut_datums = date '2025-05-15';

explain plan set statement_id = 's_q3_range' for
select /*+ no_index(k ix_k_heap_reg) */ count(*) as row_count,
       sum(p.summa * (100 - k.atlaide)) / 100 as total
from pasutijumi_range_small p, klienti k
where p.klienta_id = k.id
  and p.pasut_datums = date '2025-05-15';

explain plan set statement_id = 's_q3_hash' for
select /*+ no_index(k ix_k_heap_reg) */ count(*) as row_count,
       sum(p.summa * (100 - k.atlaide)) / 100 as total
from pasutijumi_hash_small p, klienti k
where p.klienta_id = k.id
  and p.pasut_datums = date '2025-05-15';

explain plan set statement_id = 's_q3_ref' for
select count(*) as row_count,
       sum(p.summa * (100 - k.atlaide)) / 100 as total
from pasutijumi_ref_small p, klienti_range_small k
where p.klienta_id = k.id
  and p.pasut_datums = date '2025-05-15';

-- Q4: Klienta reģistrācijas datuma diapazons.
explain plan set statement_id = 's_q4_heap' for
select /*+ no_index(p ix_heap_klients ix_heap_datums) no_index(k ix_k_heap_reg) */ count(*) as row_count,
       sum(p.summa * (100 - k.atlaide)) / 100 as total
from pasutijumi p, klienti k
where p.klienta_id = k.id
  and k.reg_datums >= date '2024-04-01'
  and k.reg_datums < date '2024-07-01';

explain plan set statement_id = 's_q4_ref' for
select count(*) as row_count,
       sum(p.summa * (100 - k.atlaide)) / 100 as total
from pasutijumi_ref_small p, klienti_range_small k
where p.klienta_id = k.id
  and k.reg_datums >= date '2024-04-01'
  and k.reg_datums < date '2024-07-01';

-- 4. 10_cost_mazs.csv: faktiskie agregāti un katra atsevišķā plāna COST.
with jaunakie_plani as (
    select statement_id, max(plan_id) as plan_id
    from plan_table
    where statement_id like 's\_%' escape '\' and id = 0
    group by statement_id
), rezultati as (
    select 's_q1_heap' as statement_id, r.row_count, r.total
    from (
        select /*+ no_index(p ix_heap_klients ix_heap_datums) */ count(*) as row_count, sum(p.summa) as total
        from pasutijumi p
        where p.klienta_id >= 251 and p.klienta_id < 501
    ) r
    union all
    select 's_q1_range' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count, sum(p.summa) as total
        from pasutijumi_range_small p
        where p.klienta_id >= 251 and p.klienta_id < 501
    ) r
    union all
    select 's_q1_hash' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count, sum(p.summa) as total
        from pasutijumi_hash_small p
        where p.klienta_id >= 251 and p.klienta_id < 501
    ) r
    union all
    select 's_q2_heap' as statement_id, r.row_count, r.total
    from (
        select /*+ no_index(p ix_heap_klients ix_heap_datums) */ count(*) as row_count, sum(p.summa) as total
        from pasutijumi p
        where p.klienta_id = 321
    ) r
    union all
    select 's_q2_hash' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count, sum(p.summa) as total
        from pasutijumi_hash_small p
        where p.klienta_id = 321
    ) r
    union all
    select 's_q3_heap' as statement_id, r.row_count, r.total
    from (
        select /*+ no_index(p ix_heap_klients ix_heap_datums) no_index(k ix_k_heap_reg) */ count(*) as row_count,
               sum(p.summa * (100 - k.atlaide)) / 100 as total
        from pasutijumi p, klienti k
        where p.klienta_id = k.id
          and p.pasut_datums = date '2025-05-15'
    ) r
    union all
    select 's_q3_range' as statement_id, r.row_count, r.total
    from (
        select /*+ no_index(k ix_k_heap_reg) */ count(*) as row_count,
               sum(p.summa * (100 - k.atlaide)) / 100 as total
        from pasutijumi_range_small p, klienti k
        where p.klienta_id = k.id
          and p.pasut_datums = date '2025-05-15'
    ) r
    union all
    select 's_q3_hash' as statement_id, r.row_count, r.total
    from (
        select /*+ no_index(k ix_k_heap_reg) */ count(*) as row_count,
               sum(p.summa * (100 - k.atlaide)) / 100 as total
        from pasutijumi_hash_small p, klienti k
        where p.klienta_id = k.id
          and p.pasut_datums = date '2025-05-15'
    ) r
    union all
    select 's_q3_ref' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count,
               sum(p.summa * (100 - k.atlaide)) / 100 as total
        from pasutijumi_ref_small p, klienti_range_small k
        where p.klienta_id = k.id
          and p.pasut_datums = date '2025-05-15'
    ) r
    union all
    select 's_q4_heap' as statement_id, r.row_count, r.total
    from (
        select /*+ no_index(p ix_heap_klients ix_heap_datums) no_index(k ix_k_heap_reg) */ count(*) as row_count,
               sum(p.summa * (100 - k.atlaide)) / 100 as total
        from pasutijumi p, klienti k
        where p.klienta_id = k.id
          and k.reg_datums >= date '2024-04-01'
          and k.reg_datums < date '2024-07-01'
    ) r
    union all
    select 's_q4_ref' as statement_id, r.row_count, r.total
    from (
        select count(*) as row_count,
               sum(p.summa * (100 - k.atlaide)) / 100 as total
        from pasutijumi_ref_small p, klienti_range_small k
        where p.klienta_id = k.id
          and k.reg_datums >= date '2024-04-01'
          and k.reg_datums < date '2024-07-01'
    ) r
)
select r.statement_id, r.row_count, r.total, p.cost
from rezultati r, jaunakie_plani j, plan_table p
where r.statement_id = j.statement_id
  and p.statement_id = j.statement_id
  and p.plan_id = j.plan_id and p.id = 0
order by r.statement_id;

-- 5. 11_plani_mazs.csv: visas plānu darbības un predikāti.
with jaunakie_plani as (
    select statement_id, max(plan_id) as plan_id
    from plan_table
    where statement_id like 's\_%' escape '\' and id = 0
    group by statement_id
)
select p.statement_id, p.id, p.parent_id, p.depth, p.operation, p.options,
       p.object_name, p.cardinality, p.cost,
       p.partition_start as pstart, p.partition_stop as pstop,
       p.access_predicates, p.filter_predicates
from plan_table p, jaunakie_plani j
where p.statement_id = j.statement_id and p.plan_id = j.plan_id
order by p.statement_id, p.id;
