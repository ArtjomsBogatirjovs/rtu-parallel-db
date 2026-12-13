-- PD1_SYS_PDB / FREEPDB1.
-- M6. USERS tabultelpa: bloka lielums, segmentiem piešķirtie un brīvie bloki.
select t.tablespace_name, t.block_size, t.segment_space_management,
       (select sum(f.user_blocks) from dba_data_files f
        where f.tablespace_name = t.tablespace_name) as usable_blocks,
       (select nvl(sum(s.blocks), 0) from dba_segments s
        where s.tablespace_name = t.tablespace_name) as allocated_blocks,
       (select nvl(sum(e.blocks), 0) from dba_free_space e
        where e.tablespace_name = t.tablespace_name) as free_extent_blocks
from dba_tablespaces t
where t.tablespace_name = 'USERS';
