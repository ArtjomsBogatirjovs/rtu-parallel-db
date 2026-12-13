-- PD2: sākotnējās nesadalītās tabulas un datu ievade.
create table klienti (
    id number(6) not null,
    reg_datums date not null,
    atlaide number(2) not null,
    constraint pk_klienti primary key (id)
        using index tablespace pd2_ts2
) tablespace pd2_ts2;

create table pasutijumi (
    id number(9) not null,
    klienta_id number(6) not null,
    pasut_datums date not null,
    summa number(10,2) not null,
    constraint pk_pasutijumi primary key (id)
        using index tablespace pd2_ts3,
    constraint fk_pasutijumi foreign key (klienta_id)
        references klienti (id)
) tablespace pd2_ts1;

-- Vienreiz ģenerējam sintētiskus datus ar fiksētu sākumvērtību.
-- Klientu reģistrācijas datumi ir 2024. gadā, pasūtījumi – 2025. gadā.
begin
    dbms_random.seed(202602);
    for i in 1..1000 loop
        insert into klienti (id, reg_datums, atlaide)
        values (i, date '2024-01-01' + trunc(dbms_random.value(0, 366)),
                trunc(dbms_random.value(0, 16)));
    end loop;
    for i in 1..100000 loop
        insert into pasutijumi (id, klienta_id, pasut_datums, summa)
        values (i, trunc(dbms_random.value(1, 1001)),
                date '2025-01-01' + trunc(dbms_random.value(0, 365)),
                trunc(dbms_random.value(100, 100001)) / 100);
    end loop;
end;
/
commit;
