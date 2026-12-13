-- Node1, root: datu bāzes inicializācija grupā ar trim ONLINE PRIMARY mezgliem.
-- @LAB_PASSWORD@ ir lokālās PD3_LAB_PASSWORD vērtības vietturis.
-- Inicializācijas un attālo mezglu sinhronizācijas bloki ir atsevišķi.
set session wait_timeout = 600;
set session group_replication_consistency = 'AFTER';
create database pd3 character set utf8mb4;
create table pd3.krajumi (
    id int not null primary key,
    grupa int not null,
    daudzums int not null,
    constraint ck_daudzums check (daudzums >= 0)
) engine=innodb;
create user 'pd3_lab'@'%'
    identified with caching_sha2_password by '@LAB_PASSWORD@'
    require ssl;
grant select, insert, update, delete on pd3.* to 'pd3_lab'@'%';
grant select on performance_schema.replication_group_members
    to 'pd3_lab'@'%';
start transaction;
insert into pd3.krajumi (id, grupa, daudzums) values
    (1, 1, 100), (2, 1, 200), (3, 2, 300);
commit;

-- Iegūst node1 GTID kopu pēc sākuma datu apstiprināšanas.
select @@global.gtid_executed as gtid_executed;

-- Node2 un node3: @GTID_EXECUTED@ apzīmē node1 iegūto GTID kopu.
-- 0 - sekmīga sinhronizācija, 1 - gaidīšanas laiks pārsniegts.
select wait_for_executed_gtid_set('@GTID_EXECUTED@', 60) as sync_status;
