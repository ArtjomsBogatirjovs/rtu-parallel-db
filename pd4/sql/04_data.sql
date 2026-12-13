-- Fiksēti sintētiski dati; abas ievades ir viena DML tranzakcija.
begin;

insert into pd4.klienti (id, nosaukums, segments, pilseta)
values
    (1, 'Baltijas serviss', 'uznemums', 'Rīga'),
    (2, 'Daugavas tirdzniecība', 'uznemums', 'Daugavpils'),
    (3, 'Anna Liepa', 'privatpersona', 'Rīga'),
    (4, 'Kurzemes darbnīca', 'uznemums', 'Liepāja'),
    (5, 'Jānis Ozols', 'privatpersona', 'Jelgava');

insert into pd4.pasutijumi
    (id, klienta_id, pasut_datums, summa, statuss)
values
    (101, 1, date '2026-10-01', 120.00, 'apmaksats'),
    (102, 1, date '2026-10-08', 180.00, 'apmaksats'),
    (103, 2, date '2026-10-03', 250.00, 'apmaksats'),
    (104, 3, date '2026-10-07',  90.00, 'gaida'),
    (105, 4, date '2026-10-10',  60.00, 'atcelts');

commit;

-- Abas sakārtotās atlases dokumentē uzdevumā prasītās 5 + 5 rindas.
select id, nosaukums, segments, pilseta
from pd4.klienti
order by id;

select id, klienta_id, pasut_datums, summa, statuss
from pd4.pasutijumi
order by id;
