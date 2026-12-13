-- A1 (node1), tikai pēc abu iepriekšējo tranzakciju pabeigšanas.
-- Atjauno vienīgi eksperimenta tabulas sākumvērtības.
-- Izpildīt pirms E2, E3 un E4; pirms E1 dati jau ir ievadīti.
set session transaction isolation level read committed;
set session group_replication_consistency = 'AFTER';
set session wait_timeout = 600;
set session innodb_lock_wait_timeout = 15;
set session lock_wait_timeout = 30;
start transaction;
update pd3.krajumi set daudzums = 100 where id = 1;
update pd3.krajumi set daudzums = 300 where id = 3;
delete from pd3.krajumi where id = 4;
commit;
