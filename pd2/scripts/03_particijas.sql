-- PD2: diapazona, heš un atsauces nodalījumi.
create table pasutijumi_range (
    id number(9) not null,
    klienta_id number(6) not null,
    pasut_datums date not null,
    summa number(10,2) not null,
    constraint pk_pasutijumi_range primary key (id)
        using index tablespace pd2_ts3,
    constraint fk_pasutijumi_range foreign key (klienta_id)
        references klienti (id)
)
partition by range (klienta_id)
(
    partition r1 values less than (251) tablespace pd2_ts1,
    partition r2 values less than (501) tablespace pd2_ts2,
    partition r3 values less than (751) tablespace pd2_ts3,
    partition r4 values less than (maxvalue) tablespace pd2_ts1
);

create table pasutijumi_hash (
    id number(9) not null,
    klienta_id number(6) not null,
    pasut_datums date not null,
    summa number(10,2) not null,
    constraint pk_pasutijumi_hash primary key (id)
        using index tablespace pd2_ts3,
    constraint fk_pasutijumi_hash foreign key (klienta_id)
        references klienti (id)
)
partition by hash (klienta_id)
(
    partition h1 tablespace pd2_ts1,
    partition h2 tablespace pd2_ts2,
    partition h3 tablespace pd2_ts3,
    partition h4 tablespace pd2_ts1
);

create table klienti_range (
    id number(6) not null,
    reg_datums date not null,
    atlaide number(2) not null,
    constraint pk_klienti_range primary key (id)
        using index tablespace pd2_ts2
)
partition by range (reg_datums)
(
    partition q1 values less than (date '2024-04-01') tablespace pd2_ts1,
    partition q2 values less than (date '2024-07-01') tablespace pd2_ts2,
    partition q3 values less than (date '2024-10-01') tablespace pd2_ts3,
    partition q4 values less than (maxvalue) tablespace pd2_ts1
);

-- Atsauces nodalījumu izveide, apejot IDE SQL parsētāja kļūdu.
begin
    execute immediate '
        create table pasutijumi_ref (
            id number(9) not null,
            klienta_id number(6) not null,
            pasut_datums date not null,
            summa number(10,2) not null,
            constraint pk_pasutijumi_ref primary key (id)
                using index tablespace pd2_ts3,
            constraint fk_pasutijumi_ref foreign key (klienta_id)
                references klienti_range (id)
        )
        partition by reference (fk_pasutijumi_ref)
    ';
end;
/

-- Visās kopijās ievieto tieši sākotnējās vērtības.
insert into klienti_range (id, reg_datums, atlaide)
select id, reg_datums, atlaide from klienti;

insert into pasutijumi_range (id, klienta_id, pasut_datums, summa)
select id, klienta_id, pasut_datums, summa from pasutijumi;

insert into pasutijumi_hash (id, klienta_id, pasut_datums, summa)
select id, klienta_id, pasut_datums, summa from pasutijumi;

insert into pasutijumi_ref (id, klienta_id, pasut_datums, summa)
select id, klienta_id, pasut_datums, summa from pasutijumi;
commit;

-- Vienāda statistikas apkopošanas metode visām sešām tabulām.
-- PK indeksu statistika tiek apkopota arī sākotnējā posmā.
begin
    for t in (select table_name from user_tables
              where table_name in ('KLIENTI', 'KLIENTI_RANGE', 'PASUTIJUMI', 'PASUTIJUMI_RANGE', 'PASUTIJUMI_HASH', 'PASUTIJUMI_REF')) loop
        dbms_stats.gather_table_stats(
            ownname => user, tabname => t.table_name,
            estimate_percent => 100, method_opt => 'for all columns size 1',
            degree => 1, granularity => 'ALL', cascade => true);
    end loop;
end;
/

-- 02_tabulas.csv: faktiskais rindu skaits un tabulu metadati.
with skaits as (
    select 'KLIENTI' as table_name, count(*) as row_count from klienti
    union all
    select 'KLIENTI_RANGE' as table_name, count(*) as row_count from klienti_range
    union all
    select 'PASUTIJUMI' as table_name, count(*) as row_count from pasutijumi
    union all
    select 'PASUTIJUMI_RANGE' as table_name, count(*) as row_count from pasutijumi_range
    union all
    select 'PASUTIJUMI_HASH' as table_name, count(*) as row_count from pasutijumi_hash
    union all
    select 'PASUTIJUMI_REF' as table_name, count(*) as row_count from pasutijumi_ref
)
select t.table_name, nvl(p.partitioning_type, 'NONE') as partitioning_type,
       nvl(p.partition_count, 0) as partition_count,
       s.row_count, t.blocks, t.tablespace_name, p.ref_ptn_constraint_name
from skaits s
join user_tables t on t.table_name = s.table_name
left join user_part_tables p on p.table_name = t.table_name
order by t.table_name;

-- 03_nodalijumi.csv: nodalījumu izvietojums un apkopotā statistika.
select table_name, partition_name, partition_position, tablespace_name,
       num_rows, blocks
from user_tab_partitions
where table_name in ('KLIENTI_RANGE', 'PASUTIJUMI_RANGE',
                     'PASUTIJUMI_HASH', 'PASUTIJUMI_REF')
order by table_name, partition_position;
