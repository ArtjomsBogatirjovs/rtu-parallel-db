-- A1, pd3_lab. Pirms E1 un pēc E4 (grupas stāvokļa pierādījums).
select member_host, member_port, member_id, member_state,
       member_role, member_version, member_communication_stack
from performance_schema.replication_group_members
order by member_host;
