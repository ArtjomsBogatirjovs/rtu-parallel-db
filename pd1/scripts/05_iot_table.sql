-- 1. praktiskais darbs. Tabula ar indeksa organizāciju (IOT).
-- Savienojums: PD1; lietotājs un shēma PD1; pakalpojums FREEPDB1.

-- IOT kolonnas un atslēga atbilst pasutijumi_heap struktūrai.
-- Atšķirība: organization index, nevis organization heap.
create table pd1.pasutijumi_iot (
    klienta_id number(6) not null,
    pasutijuma_nr number(6) not null,
    pasutijuma_datums date not null,
    summa number(10, 2) not null,
    statuss varchar2(12 char) not null,
    piezime varchar2(100 char) not null,
    constraint pk_pasutijumi_iot
        primary key (klienta_id, pasutijuma_nr),
    constraint fk_pasutijumi_iot_klienti
        foreign key (klienta_id)
        references pd1.klienti_heap (klienta_id),
    constraint ck_pasutijumi_iot_summa check (summa >= 0),
    constraint ck_pasutijumi_iot_statuss
        check (statuss in ('JAUNS', 'APMAKSATS', 'IZSUTITS', 'ATCELTS'))
)
organization index
pctfree 10
tablespace users;

-- Esošās datu kopas pārnešana no pasutijumi_heap uz IOT.
select *
from pd1.pasutijumi_heap;

insert into pd1.pasutijumi_iot (
    klienta_id, pasutijuma_nr, pasutijuma_datums,
    summa, statuss, piezime
)
select klienta_id, pasutijuma_nr, pasutijuma_datums,
       summa, statuss, piezime
from pd1.pasutijumi_heap;

commit;

-- Q19. Abu tabulu apskate un faktiskais rindu skaits.
select * from pd1.pasutijumi_heap;

select * from pd1.pasutijumi_iot;

select 'PASUTIJUMI_HEAP' as tabula, count(*) as rindu_skaits
from pd1.pasutijumi_heap
union all
select 'PASUTIJUMI_IOT' as tabula, count(*) as rindu_skaits
from pd1.pasutijumi_iot;

-- Q20. Visu kolonnu satura salīdzinājums abos virzienos.
-- Primārās atslēgas nepieļauj dublikātus; 0 atšķirīgas rindas apzīmē datu sakritību.
select * from pd1.pasutijumi_heap;

select * from pd1.pasutijumi_iot;

select 'HEAP_MINUS_IOT' as parbaude, count(*) as atskirigas_rindas
from (
    select klienta_id, pasutijuma_nr, pasutijuma_datums,
           summa, statuss, piezime
    from pd1.pasutijumi_heap
    minus
    select klienta_id, pasutijuma_nr, pasutijuma_datums,
           summa, statuss, piezime
    from pd1.pasutijumi_iot
)
union all
select 'IOT_MINUS_HEAP' as parbaude, count(*) as atskirigas_rindas
from (
    select klienta_id, pasutijuma_nr, pasutijuma_datums,
           summa, statuss, piezime
    from pd1.pasutijumi_iot
    minus
    select klienta_id, pasutijuma_nr, pasutijuma_datums,
           summa, statuss, piezime
    from pd1.pasutijumi_heap
);

-- Q21. Tabulas organizācijas veida pārbaude datu vārdnīcā.
-- IOT tabulai tablespace_name šajā skatā var būt null.
select * from user_tables;

select table_name, iot_type, tablespace_name, cluster_name
from user_tables
where table_name in ('PASUTIJUMI_HEAP', 'PASUTIJUMI_IOT')
order by table_name;

-- Q22. Primāro indeksu veids un tabultelpa.
-- IOT - TOP apzīmē IOT pamatstruktūru, nevis papildu sekundāro indeksu.
select * from user_indexes;

select table_name, index_name, index_type,
       uniqueness, tablespace_name, status
from user_indexes
where table_name in ('PASUTIJUMI_HEAP', 'PASUTIJUMI_IOT')
order by table_name, index_name;
