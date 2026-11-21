-- 1. praktiskais darbs. Divas saistītas kaudzes tipa tabulas.
-- Savienojums: PD1; lietotājs PD1; pakalpojums FREEPDB1.

-- A. Tabulu izveide. Klientam var būt vairāki pasūtījumi.
create table pd1.klienti_heap (
    klienta_id number(6) not null,
    nosaukums varchar2(60 char) not null,
    pilseta varchar2(20 char) not null,
    constraint pk_klienti_heap primary key (klienta_id)
)
organization heap
pctfree 10
tablespace users;

create table pd1.pasutijumi_heap (
    klienta_id number(6) not null,
    pasutijuma_nr number(6) not null,
    pasutijuma_datums date not null,
    summa number(10, 2) not null,
    statuss varchar2(12 char) not null,
    piezime varchar2(100 char) not null,
    constraint pk_pasutijumi_heap
        primary key (klienta_id, pasutijuma_nr),
    constraint fk_pasutijumi_heap_klienti
        foreign key (klienta_id)
        references pd1.klienti_heap (klienta_id),
    constraint ck_pasutijumi_heap_summa check (summa >= 0),
    constraint ck_pasutijumi_heap_statuss
        check (statuss in ('JAUNS', 'APMAKSATS', 'IZSUTITS', 'ATCELTS'))
)
organization heap
pctfree 10
tablespace users;

-- B. Sintētiski testa dati, nevis reālu klientu informācija.
-- Izvēlētais apjoms: 2000 klientu un 100000 pasūtījumu.

insert into pd1.klienti_heap (klienta_id, nosaukums, pilseta)
select level,
       'Klients ' || to_char(level, 'FM0000'),
       case mod(level - 1, 5)
           when 0 then 'Rīga'
           when 1 then 'Jelgava'
           when 2 then 'Liepāja'
           when 3 then 'Daugavpils'
           else 'Valmiera'
       end
from dual
connect by level <= 2000;

-- Katram klientam paredzēti 50 pasūtījumi ar numuriem 1..50.
-- Ģenerēšanas secībā klienta_id mainās cikliski: 1..2000.

insert into pd1.pasutijumi_heap (
    klienta_id, pasutijuma_nr, pasutijuma_datums,
    summa, statuss, piezime
)
select mod(level - 1, 2000) + 1,
       trunc((level - 1) / 2000) + 1,
       date '2025-01-01' + mod((level - 1) * 17, 365),
       20 + mod(level * 37, 100000) / 100,
       case mod(trunc((level - 1) / 2000), 4)
           when 0 then 'JAUNS'
           when 1 then 'APMAKSATS'
           when 2 then 'IZSUTITS'
           else 'ATCELTS'
       end,
       rpad('Testa pasutijums ' || to_char(level, 'FM000000'), 80, '.')
from dual
connect by level <= 100000;

commit;

-- Q15. Tabulu apskate un faktiskais rindu skaits.
-- Apskatei pietiek ar pirmo rezultātu lapu; visas rindas ielādēt nav vajadzīgs.
select * from pd1.klienti_heap;

select * from pd1.pasutijumi_heap;

select 'KLIENTI_HEAP' as tabula, count(*) as rindu_skaits
from pd1.klienti_heap
union all
select 'PASUTIJUMI_HEAP' as tabula, count(*) as rindu_skaits
from pd1.pasutijumi_heap;

-- Q16. Pasūtījumu sadalījuma pārbaude pa klientiem.
select * from pd1.pasutijumi_heap;

select count(*) as klientu_skaits,
       min(pasutijumu_skaits) as min_pasutijumi,
       max(pasutijumu_skaits) as max_pasutijumi,
       sum(pasutijumu_skaits) as kopa_pasutijumi
from (
    select klienta_id, count(*) as pasutijumu_skaits
    from pd1.pasutijumi_heap
    group by klienta_id
);

-- Q17. Abu primāro atslēgu un ārējās atslēgas pārbaude.
-- P = primārā atslēga; R = atsauces integritātes ierobežojums.
select * from user_constraints;

select table_name, constraint_name, constraint_type,
       status, validated, r_constraint_name
from user_constraints
where table_name in ('KLIENTI_HEAP', 'PASUTIJUMI_HEAP')
  and constraint_type in ('P', 'R')
order by table_name, constraint_type;
