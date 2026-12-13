-- Atkopšanas lietotāja definīcija katrā mezglā; root, lokālā ligzda.
-- @RECOVERY_PASSWORD@ ir lokālās PD3_RECOVERY_PASSWORD vērtības vietturis.
set session sql_log_bin = 0;
create user 'pd3_recovery'@'%'
    identified with caching_sha2_password by '@RECOVERY_PASSWORD@'
    require ssl;
grant replication slave on *.* to 'pd3_recovery'@'%';
grant connection_admin on *.* to 'pd3_recovery'@'%';
set session sql_log_bin = 1;
