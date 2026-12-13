-- Darba konteksts: pd4_lab, datu bāze pd4; DDL autocommit režīmā.
-- Hash atslēga un trīs sākotnējie tablets ir norādīti tieši.
create table pd4.klienti (
    id integer not null,
    nosaukums varchar(60) not null,
    segments varchar(16) not null,
    pilseta varchar(30) not null,
    constraint klienti_pk primary key (id hash),
    constraint klienti_id_ck check (id > 0),
    constraint klienti_nosaukums_ck
        check (length(trim(nosaukums)) > 0),
    constraint klienti_segments_ck
        check (segments in ('uznemums', 'privatpersona')),
    constraint klienti_pilseta_ck
        check (length(trim(pilseta)) > 0)
) split into 3 tablets;

-- Ārējā atslēga saglabā saiti 1:N; dzēšana netiek kaskadēta.
create table pd4.pasutijumi (
    id integer not null,
    klienta_id integer not null,
    pasut_datums date not null,
    summa numeric(10, 2) not null,
    statuss varchar(10) not null,
    constraint pasutijumi_pk primary key (id hash),
    constraint pasutijumi_id_ck check (id > 0),
    constraint pasutijumi_klients_fk foreign key (klienta_id)
        references pd4.klienti (id) on delete restrict,
    constraint pasutijumi_summa_ck check (summa > 0),
    constraint pasutijumi_statuss_ck
        check (statuss in ('apmaksats', 'gaida', 'atcelts'))
) split into 3 tablets;
