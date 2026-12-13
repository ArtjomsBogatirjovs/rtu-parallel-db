-- E4: A1 (node1), pd3_lab, Tx:Manual.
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

-- R0: sākotnējā atlase A tranzakcijā.
start transaction;
select id, grupa, daudzums
from pd3.krajumi
where grupa = 1
order by id;

-- A neatkarīgais atjauninājums: id=3 atrodas ārpus predikāta grupa=1.
update pd3.krajumi set daudzums = 350
where id = 3;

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

-- Node1 gala dati jaunā tranzakcijā pēc abām rakstīšanām.
start transaction;
select id, grupa, daudzums
from pd3.krajumi
where id in (1, 2, 3, 4)
order by id;
commit;
