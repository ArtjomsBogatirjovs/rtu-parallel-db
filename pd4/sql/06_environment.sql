-- Jaunās vides versija, sesijas galapunkts un datu bāzes colocation.
select version() as versija,
       current_database() as datu_baze,
       current_user as lietotajs,
       inet_server_addr() as servera_adrese,
       inet_server_port() as servera_ports,
       yb_is_database_colocated() as datubaze_colocated;

-- YSQL redzamie klastera mezgli; šī nav biznesa datu atlase.
select host, port, node_type, cloud, region, zone, uuid
from yb_servers()
order by host;

-- Pilns darba shēmas lietotāja tabulu saraksts un colocation statuss.
-- Tablet skaitu, RF un replikas dokumentē yb-admin izvade.
select c.relname as tabula, p.is_colocated
from pg_catalog.pg_class c
join pg_catalog.pg_namespace n on n.oid = c.relnamespace
cross join lateral yb_table_properties(c.oid) p
where n.nspname = 'pd4'
  and c.relkind = 'r'
order by c.relname;
