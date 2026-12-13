-- PD1 / FREEPDB1. Shēmas objektu un bloku metadati.
-- Izpildīt M1–M4 pa vienam, pēc tam visu B bloku.

-- M1. Heš-klasteris un abas tajā esošās tabulas.

select c.cluster_name, c.cluster_type, c.hashkeys,
       c.key_size, c.pct_free, c.ini_trans,
       c.tablespace_name, t.table_name
from user_clusters c, user_tables t
where c.cluster_name = t.cluster_name
  and c.cluster_name = 'KLIENTU_PASUTIJUMU_HASH'
order by t.table_name;

-- M2. Tabulu organizācija un bloku parametri.
-- IOT un klastera tabulas neuztvert kā atsevišķus TABLE segmentus.

select table_name, iot_type, cluster_name, tablespace_name,
       num_rows, blocks, pct_free, ini_trans
from user_tables
where table_name in ('KLIENTI_HEAP', 'PASUTIJUMI_HEAP', 'PASUTIJUMI_IOT',
                         'KLIENTI_HASH', 'PASUTIJUMI_HASH')
order by table_name;

-- M3. Indeksi, to tipi un bloku parametri.

select table_name, index_name, index_type, tablespace_name,
       blevel, leaf_blocks, pct_free, ini_trans
from user_indexes
where table_name in ('KLIENTI_HEAP', 'PASUTIJUMI_HEAP', 'PASUTIJUMI_IOT',
                         'KLIENTI_HASH', 'PASUTIJUMI_HASH')
order by table_name, index_name;

-- M4. Segmentiem piešķirtā vieta.
-- BLOCKS ir piešķirtie bloki, nevis pilnībā ar datiem aizpildītie bloki.

select segment_name, segment_type, tablespace_name,
       round(bytes / 1024 / 1024, 2) as allocated_mb,
       blocks as allocated_blocks, extents
from user_segments
where tablespace_name = 'USERS'
  and segment_type in ('TABLE', 'INDEX', 'CLUSTER')
order by segment_type, segment_name;

-- B. Segmentu aizņemtā un brīvā vieta.
-- Ieslēgt Enable DBMS_OUTPUT, izpildīt visu declare ... end;.
-- FS1–FS4: attiecīgi 0–25%, 25–50%, 50–75%, 75–100% brīvas vietas.
-- Neizmantotie bloki virs HWM un brīvās vietas kategorijas zem HWM
-- nav viens un tas pats; vadības bloki FS kategorijās nav ieskaitīti.
declare
    total_blocks number;
    total_bytes number;
    unused_blocks number;
    unused_bytes number;
    last_file number;
    last_extent number;
    last_block number;
    unf number; fs1 number; fs2 number; fs3 number; fs4 number;
    full_blocks number;
    unf_bytes number; fs1_bytes number; fs2_bytes number;
    fs3_bytes number; fs4_bytes number; full_bytes number;
    free_list number;
    block_info varchar2(200);
begin
    dbms_output.put_line('segment;allocated;unused_above_hwm;below_hwm;unformatted;fs1;fs2;fs3;fs4;full;freelist');
    for r in (
        select s.segment_name, s.segment_type, t.segment_space_management
        from user_segments s, user_tablespaces t
        where s.tablespace_name = t.tablespace_name
          and s.tablespace_name = 'USERS'
          and s.segment_type in ('TABLE', 'INDEX', 'CLUSTER')
        order by s.segment_type, s.segment_name
    ) loop
        dbms_space.unused_space('PD1', r.segment_name, r.segment_type,
            total_blocks, total_bytes, unused_blocks, unused_bytes,
            last_file, last_extent, last_block);

        if r.segment_space_management = 'AUTO' then
            dbms_space.space_usage('PD1', r.segment_name, r.segment_type,
                unf, unf_bytes, fs1, fs1_bytes, fs2, fs2_bytes,
                fs3, fs3_bytes, fs4, fs4_bytes, full_blocks, full_bytes);
            block_info := unf || ';' || fs1 || ';' || fs2 || ';' || fs3 || ';' ||
                          fs4 || ';' || full_blocks || ';-';
        else
            dbms_space.free_blocks('PD1', r.segment_name, r.segment_type, 0, free_list);
            block_info := '-;-;-;-;-;-;' || free_list;
        end if;

        dbms_output.put_line(r.segment_name || ';' || total_blocks || ';' ||
            unused_blocks || ';' || (total_blocks - unused_blocks) || ';' || block_info);
    end loop;
end;
