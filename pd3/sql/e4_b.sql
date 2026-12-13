-- E4: B2 (node2), pd3_lab, Tx:Manual.
-- Izpildīt TIKAI pa numurētiem blokiem, pamīšus ar A.

-- 2. B: iestatījumi pirms tranzakcijas; saglabāt sesijas rezultātu.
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

-- 4. B: sākums, esošās rindas izmaiņa un jauna rinda. Bez commit!
start transaction;
update pd3.krajumi set daudzums = 150
where id = 1;
insert into pd3.krajumi (id, grupa, daudzums)
values (4, 1, 400);

-- 6. B: A vēl neapstiprinātās rindas pārbaude.
select id, grupa, daudzums
from pd3.krajumi
where id = 3;

-- 8. B: apstiprināt tikai pēc A R1 nolasīšanas.
commit;

-- 13. B: gala dati pēc A sekmīga commit (jauns konteksts).
start transaction;
select id, grupa, daudzums
from pd3.krajumi
where id in (1, 2, 3, 4)
order by id;
commit;
