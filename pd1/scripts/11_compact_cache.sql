-- PD1_SYS_ROOT / FREE (CDB$ROOT). Kešatmiņas padomnieka metadati.
-- K2. Fizisko lasījumu prognoze dažādiem kešatmiņas lielumiem.
-- Kešatmiņas lielumu nemaina; šī ir prognoze, nevis izmērīts ieguvums.
select size_for_estimate as cache_mb, size_factor,
       estd_physical_reads, estd_physical_read_factor, advice_status
from v$db_cache_advice
where name = 'DEFAULT'
  and block_size = 8192
order by size_for_estimate;
