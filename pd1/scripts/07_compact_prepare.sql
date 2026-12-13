-- PD1 / FREEPDB1; pašreizējā shēma PD1; Tx: Manual.
-- Heš-klastera izveide un aizpildīšana no esošajām heap tabulām.

-- Divu tabulu heš-klasteris. SIZE: vietas plāns vienai heš-vērtībai.
-- 2000 klientu, 50 pasūtījumi katram. HASHKEYS 2003 ir izvēlēts pirmskaitlis.
-- Šis ir hash cluster, nevis indexed cluster: create index ... on cluster nav vajadzīgs.
create cluster pd1.klientu_pasutijumu_hash (klienta_id number(6))
pctfree 10
size 8192
tablespace users
hashkeys 2003;

create table pd1.klienti_hash (
    klienta_id number(6) not null,
    nosaukums varchar2(60 char) not null,
    pilseta varchar2(20 char) not null,
    constraint pk_klienti_hash primary key (klienta_id)
)
cluster pd1.klientu_pasutijumu_hash (klienta_id);

create table pd1.pasutijumi_hash (
    klienta_id number(6) not null,
    pasutijuma_nr number(6) not null,
    pasutijuma_datums date not null,
    summa number(10, 2) not null,
    statuss varchar2(12 char) not null,
    piezime varchar2(100 char) not null,
    constraint pk_pasutijumi_hash primary key (klienta_id, pasutijuma_nr),
    constraint fk_pasutijumi_hash_klienti foreign key (klienta_id)
        references pd1.klienti_hash (klienta_id),
    constraint ck_pasutijumi_hash_summa check (summa >= 0),
    constraint ck_pasutijumi_hash_statuss
        check (statuss in ('JAUNS', 'APMAKSATS', 'IZSUTITS', 'ATCELTS'))
)
cluster pd1.klientu_pasutijumu_hash (klienta_id);

-- Heš-klastera tabulu dati ir esošo testa datu kopija.
select * from pd1.klienti_heap;

insert into pd1.klienti_hash (klienta_id, nosaukums, pilseta)
select klienta_id, nosaukums, pilseta from pd1.klienti_heap;

select * from pd1.pasutijumi_heap;

insert into pd1.pasutijumi_hash (
    klienta_id, pasutijuma_nr, pasutijuma_datums, summa, statuss, piezime
)
select klienta_id, pasutijuma_nr, pasutijuma_datums, summa, statuss, piezime
from pd1.pasutijumi_heap;

commit;

-- Q23. Heš-klastera tabulu rindu skaits.
select * from pd1.klienti_hash;
select * from pd1.pasutijumi_hash;

select 'KLIENTI_HASH' as tabula, count(*) as rindu_skaits from pd1.klienti_hash
union all
select 'PASUTIJUMI_HASH', count(*) from pd1.pasutijumi_hash;

-- Q24. Visu kolonnu salīdzinājums; 0 atšķirīgas rindas apzīmē datu sakritību.
select * from pd1.klienti_heap;
select * from pd1.klienti_hash;
select * from pd1.pasutijumi_heap;
select * from pd1.pasutijumi_hash;

select 'K_HEAP_MINUS_HASH' as parbaude, count(*) as atskirigas_rindas
from (
    select klienta_id, nosaukums, pilseta from pd1.klienti_heap
    minus
    select klienta_id, nosaukums, pilseta from pd1.klienti_hash
)
union all
select 'K_HASH_MINUS_HEAP', count(*)
from (
    select klienta_id, nosaukums, pilseta from pd1.klienti_hash
    minus
    select klienta_id, nosaukums, pilseta from pd1.klienti_heap
)
union all
select 'P_HEAP_MINUS_HASH', count(*)
from (
    select klienta_id, pasutijuma_nr, pasutijuma_datums, summa, statuss, piezime
    from pd1.pasutijumi_heap
    minus
    select klienta_id, pasutijuma_nr, pasutijuma_datums, summa, statuss, piezime
    from pd1.pasutijumi_hash
)
union all
select 'P_HASH_MINUS_HEAP', count(*)
from (
    select klienta_id, pasutijuma_nr, pasutijuma_datums, summa, statuss, piezime
    from pd1.pasutijumi_hash
    minus
    select klienta_id, pasutijuma_nr, pasutijuma_datums, summa, statuss, piezime
    from pd1.pasutijumi_heap
);

-- Papildu indeksu izveide un statistikas apkopošana.
-- Divi papildu indeksi; primāro atslēgu indeksi jau pastāv.
create index pd1.ix_klienti_heap_nos
    on pd1.klienti_heap (nosaukums) tablespace users;
create index pd1.ix_klienti_hash_nos
    on pd1.klienti_hash (nosaukums) tablespace users;

-- Vienādi statistikas vākšanas nosacījumi visām piecām darba tabulām.
begin
    for t in (
        select table_name from user_tables
        where table_name in ('KLIENTI_HEAP', 'PASUTIJUMI_HEAP', 'PASUTIJUMI_IOT',
                             'KLIENTI_HASH', 'PASUTIJUMI_HASH')
        order by table_name
    ) loop
        dbms_stats.gather_table_stats(
            ownname => 'PD1', tabname => t.table_name,
            estimate_percent => 100, method_opt => 'FOR ALL COLUMNS SIZE 1',
            degree => 1, cascade => true, no_invalidate => false);
    end loop;
end;
