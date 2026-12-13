-- Root, lokālais MySQL klients. Atsevišķi SQL bloki dažādiem mezgliem.
-- @RECOVERY_PASSWORD@ ir lokālās PD3_RECOVERY_PASSWORD vērtības vietturis.

-- Node1: jaunas grupas vienreizēja bootstrap inicializācija.
set global group_replication_bootstrap_group = on;
start group_replication
    user='pd3_recovery', password='@RECOVERY_PASSWORD@',
    default_auth='caching_sha2_password';
-- Drošības nosacījums: bootstrap karodziņš ir off arī pēc start kļūdas.
set global group_replication_bootstrap_group = off;

-- Node2 un node3: pievienošanās jau darbojošai grupai, bootstrap = off.
set global group_replication_bootstrap_group = off;
start group_replication
    user='pd3_recovery', password='@RECOVERY_PASSWORD@',
    default_auth='caching_sha2_password';
