-- E1: A1 (node1), pd3_lab, Tx:Manual.
-- Izpildīt TIKAI pa numurētiem blokiem, pamīšus ar B.
-- Neizpildīt visu failu. Neatvienot sesiju.

-- 1. A: iestatījumi pirms tranzakcijas; saglabāt sesijas rezultātu.
set session transaction isolation level read uncommitted;
set session group_replication_consistency = 'EVENTUAL';
set session wait_timeout = 600;
set session innodb_lock_wait_timeout = 15;
set session lock_wait_timeout = 30;
select @@hostname as mezgls,
       @@server_uuid as server_uuid,
       connection_id() as connection_id,
       @@session.transaction_isolation as izolacija,
       @@session.group_replication_consistency as gr_consistency,
       @@session.autocommit as autocommit;

-- 3. A: sākums un sākotnējā lasīšana R0.
start transaction;
select id, grupa, daudzums
from pd3.krajumi
where grupa = 1
order by id;

-- 5. A: atkārtota lasīšana R1, kamēr B nav izpildījusi commit.
select id, grupa, daudzums
from pd3.krajumi
where grupa = 1
order by id;

-- 7. A: R2 pēc sekmīga B commit, bet pirms A commit.
select id, grupa, daudzums
from pd3.krajumi
where grupa = 1
order by id;

-- 8. A: beigas; tikai tagad apstiprināt A.
commit;

-- 9. A: R3 jaunā tranzakcijā.
start transaction;
select id, grupa, daudzums
from pd3.krajumi
where grupa = 1
order by id;
commit;
