-- Vienreiz node1, root, kad visi trīs grupas mezgli ir ONLINE PRIMARY.
set session wait_timeout = 600;
set session group_replication_consistency = 'AFTER';
create database pd3 character set utf8mb4;
create table pd3.krajumi (
    id int not null primary key,
    grupa int not null,
    daudzums int not null,
    constraint ck_daudzums check (daudzums >= 0)
) engine=innodb;
create user 'pd3_lab'@'%'
    identified with caching_sha2_password by '@LAB_PASSWORD@'
    require ssl;
grant select, insert, update, delete on pd3.* to 'pd3_lab'@'%';
grant select on performance_schema.replication_group_members
    to 'pd3_lab'@'%';
start transaction;
insert into pd3.krajumi (id, grupa, daudzums) values
    (1, 1, 100), (2, 1, 200), (3, 2, 300);
commit;
