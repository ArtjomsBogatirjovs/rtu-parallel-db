-- PD2: sekundārie indeksi uz iepriekšējo vaicājumu kolonnām.
create index ix_heap_klients on pasutijumi (klienta_id, summa)
    tablespace pd2_ts1;

create index ix_range_klients on pasutijumi_range (klienta_id, summa)
    local;

create index ix_hash_klients on pasutijumi_hash (klienta_id, summa)
    local;

create index ix_ref_klients on pasutijumi_ref (klienta_id, summa)
    local;

create index ix_heap_datums on pasutijumi (pasut_datums, klienta_id, summa)
global partition by range (pasut_datums)
(
    partition g1 values less than (date '2025-04-01') tablespace pd2_ts1,
    partition g2 values less than (date '2025-07-01') tablespace pd2_ts2,
    partition g3 values less than (date '2025-10-01') tablespace pd2_ts3,
    partition g4 values less than (maxvalue) tablespace pd2_ts1
);

create index ix_range_datums on pasutijumi_range (pasut_datums, klienta_id, summa)
global partition by range (pasut_datums)
(
    partition g1 values less than (date '2025-04-01') tablespace pd2_ts1,
    partition g2 values less than (date '2025-07-01') tablespace pd2_ts2,
    partition g3 values less than (date '2025-10-01') tablespace pd2_ts3,
    partition g4 values less than (maxvalue) tablespace pd2_ts1
);

create index ix_hash_datums on pasutijumi_hash (pasut_datums, klienta_id, summa)
global partition by range (pasut_datums)
(
    partition g1 values less than (date '2025-04-01') tablespace pd2_ts1,
    partition g2 values less than (date '2025-07-01') tablespace pd2_ts2,
    partition g3 values less than (date '2025-10-01') tablespace pd2_ts3,
    partition g4 values less than (maxvalue) tablespace pd2_ts1
);

create index ix_ref_datums on pasutijumi_ref (pasut_datums, klienta_id, summa)
global partition by range (pasut_datums)
(
    partition g1 values less than (date '2025-04-01') tablespace pd2_ts1,
    partition g2 values less than (date '2025-07-01') tablespace pd2_ts2,
    partition g3 values less than (date '2025-10-01') tablespace pd2_ts3,
    partition g4 values less than (maxvalue) tablespace pd2_ts1
);

create index ix_k_heap_reg on klienti (reg_datums, id, atlaide)
    tablespace pd2_ts2;

create index ix_k_range_reg on klienti_range (reg_datums, id, atlaide)
    local;

-- Apkopo tikai jauno indeksu statistiku; tabulu statistiku nemaina.
begin
    for i in (select index_name from user_indexes
              where index_name in ('IX_HEAP_KLIENTS', 'IX_RANGE_KLIENTS', 'IX_HASH_KLIENTS', 'IX_REF_KLIENTS', 'IX_HEAP_DATUMS', 'IX_RANGE_DATUMS', 'IX_HASH_DATUMS', 'IX_REF_DATUMS', 'IX_K_HEAP_REG', 'IX_K_RANGE_REG')) loop
        dbms_stats.gather_index_stats(
            ownname => user, indname => i.index_name,
            estimate_percent => 100, degree => 1, granularity => 'ALL');
    end loop;
end;
/

-- 06_indeksi.csv: gan PK, gan eksperimentā pievienotie indeksi.
select i.table_name, i.index_name, i.uniqueness, i.partitioned,
       case when p.locality is not null then p.locality
            when t.partitioned = 'YES' then 'GLOBAL'
            else 'NONPARTITIONED' end as locality,
       p.partitioning_type, p.partition_count, i.status
from user_indexes i
join user_tables t on t.table_name = i.table_name
left join user_part_indexes p on p.index_name = i.index_name
where i.table_name in ('KLIENTI', 'KLIENTI_RANGE', 'PASUTIJUMI', 'PASUTIJUMI_RANGE', 'PASUTIJUMI_HASH', 'PASUTIJUMI_REF')
order by i.table_name, i.index_name;
