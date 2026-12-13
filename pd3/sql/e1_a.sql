-- E1: A1 (node1), pd3_lab, Tx:Manual.
-- Atsevišķas sesijas SQL; A/B kopīgā hronoloģija dokumentēta atskaitē.

-- Sesijas izolācija, replikācijas saskaņotība un savienojuma identitāte.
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

-- R0: sākotnējā atlase A tranzakcijā.
start transaction;
select id, grupa, daudzums
from pd3.krajumi
where grupa = 1
order by id;

-- R1: atlase pirms B izmaiņu apstiprināšanas.
select id, grupa, daudzums
from pd3.krajumi
where grupa = 1
order by id;

-- R2: atlase pēc B commit tajā pašā A tranzakcijā.
select id, grupa, daudzums
from pd3.krajumi
where grupa = 1
order by id;

-- A tranzakcijas apstiprināšana.
commit;

-- R3: kontroles lasījums jaunā A tranzakcijā.
start transaction;
select id, grupa, daudzums
from pd3.krajumi
where grupa = 1
order by id;
commit;
