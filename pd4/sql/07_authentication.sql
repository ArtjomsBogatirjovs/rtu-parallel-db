-- Administratīvais konteksts: yugabyte, datu bāze pd4; tikai lasīšana.
-- HBA faila kārtulas, bez parolēm un paroļu hešiem.
select line_number, type, database, user_name,
       address, netmask, auth_method, error
from pg_catalog.pg_hba_file_rules
order by line_number;
