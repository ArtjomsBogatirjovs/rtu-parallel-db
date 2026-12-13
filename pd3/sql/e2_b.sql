-- E2: B1 (node1), pd3_lab, Tx:Manual.
-- Atsevišķas sesijas SQL; A/B kopīgā hronoloģija dokumentēta atskaitē.

-- Sesijas izolācija, replikācijas saskaņotība un savienojuma identitāte.
set session transaction isolation level read committed;
set session group_replication_consistency = 'AFTER';
set session wait_timeout = 600;
set session innodb_lock_wait_timeout = 15;
set session lock_wait_timeout = 30;
select @@hostname as mezgls,
       @@server_uuid as server_uuid,
       connection_id() as connection_id,
       @@session.transaction_isolation as izolacija,
       @@session.group_replication_consistency as gr_consistency,
       @@session.autocommit as autocommit;

-- B tranzakcija: esošās rindas atjauninājums un atbilstošas rindas ievietošana.
start transaction;
update pd3.krajumi set daudzums = 150
where id = 1;
insert into pd3.krajumi (id, grupa, daudzums)
values (4, 1, 400);

-- B izmaiņu apstiprināšana pēc A lasījuma R1.
commit;
