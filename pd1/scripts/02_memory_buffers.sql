-- 1. praktiskais darbs. Atmiņas buferi un kešatmiņas padomnieks.

-- Q7. Datu bloku bufera pūli, to pašreizējais lielums un buferu skaits.
-- CURRENT_SIZE mērvienība Oracle dokumentācijā: MB; BLOCK_SIZE: baiti.
select * from v$buffer_pool;

select name,
       block_size,
       current_size as current_size_mb,
       buffers,
       resize_state
from v$buffer_pool
order by name, block_size;

-- Q8. Desmit lielākās Shared Pool atmiņas pozīcijas.
-- Vienāda nosaukuma pozīcijas apkopo; free memory apzīmē brīvo atmiņu.
select * from v$sgastat;

select s.name,
       sum(s.bytes) as total_bytes,
       round(sum(s.bytes) / 1024 / 1024, 2) as size_mb
from v$sgastat s
where s.pool = 'shared pool'
group by s.name
order by total_bytes desc, s.name
fetch first 10 rows only;

-- Q9. Bufera kešatmiņas un Redo darbības uzkrātā statistika.
-- Tie nav viena mūsu vaicājuma mērījumi; skaitītāji attiecas uz instanci.
select * from v$sysstat;

select name, value
from v$sysstat
where name in (
    'db block gets from cache',
    'consistent gets from cache',
    'physical reads cache',
    'redo entries',
    'redo size',
    'redo writes',
    'redo buffer allocation retries'
)
order by name;

-- Q10. Fizisko lasījumu prognoze dažādiem noklusējuma kešatmiņas lielumiem.
-- 8192 baitu bloka lielums apstiprināts iepriekšējā vaicājumā Q6.
-- SIZE_FACTOR = 1 atbilst pašreizējam kešatmiņas lielumam.
-- ESTD_PHYSICAL_READS ir prognoze, nevis izmērīts eksperimenta rezultāts.
select * from v$db_cache_advice;

select size_for_estimate as cache_size_mb,
       size_factor,
       estd_physical_reads,
       estd_physical_read_factor,
       advice_status
from v$db_cache_advice
where name = 'DEFAULT'
  and block_size = 8192
order by size_for_estimate;
