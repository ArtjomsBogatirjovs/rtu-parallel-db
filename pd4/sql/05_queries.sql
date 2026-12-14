-- Q1. Klientu pasūtījumu skaits un tikai apmaksātā summa EUR.
-- count(p.id) neieskaita left join radīto tukšo pasūtījuma rindu.
select k.id, k.nosaukums,
       count(p.id) as pasutijumu_skaits,
       sum(case when p.statuss = 'apmaksats'
                then p.summa else 0 end) as apmaksats_eur
from pd4.klienti k
left join pd4.pasutijumi p on p.klienta_id = k.id
group by k.id, k.nosaukums
order by k.id;

-- Q2. Apmaksāto pasūtījumu hronoloģija, uzkrājums un daļa kopējā summā.
-- id novērš nenoteiktu secību, ja vairākiem pasūtījumiem sakrīt datums.
with apmaksatie as (
    select p.id, p.pasut_datums, k.nosaukums, p.summa
    from pd4.pasutijumi p
    join pd4.klienti k on k.id = p.klienta_id
    where p.statuss = 'apmaksats'
)
select id, pasut_datums, nosaukums, summa,
       sum(summa) over (
           order by pasut_datums, id
           rows between unbounded preceding and current row
       ) as uzkrajums_eur,
       round(100.0 * summa / sum(summa) over (), 2) as dala_pct
from apmaksatie
order by pasut_datums, id;

-- Q3. Klienti bez apmaksātiem pasūtījumiem un pēdējā pasūtījuma datums.
-- max atgriež null klientam, kuram vēl nav neviena pasūtījuma.
select k.id, k.nosaukums,
       (select max(p.pasut_datums)
        from pd4.pasutijumi p
        where p.klienta_id = k.id) as pedejais_pasutijums
from pd4.klienti k
where not exists (
    select 1
    from pd4.pasutijumi p
    where p.klienta_id = k.id
      and p.statuss = 'apmaksats'
)
order by k.id;
