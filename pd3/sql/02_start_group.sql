-- Root, lokālais MySQL klients. Izpildīt tikai attiecīgo bloku.
-- Paroles vietturi lokāli aizstāt ar PD3_RECOVERY_PASSWORD.

-- A. Tikai node1, vienreiz jaunas grupas izveidei.
set global group_replication_bootstrap_group = on;
start group_replication
    user='pd3_recovery', password='@RECOVERY_PASSWORD@',
    default_auth='caching_sha2_password';
-- Izpildīt arī tad, ja start group_replication neizdodas.
set global group_replication_bootstrap_group = off;

-- B. Pievienot node2 un node3 secīgi, kad grupa jau darbojas.
set global group_replication_bootstrap_group = off;
start group_replication
    user='pd3_recovery', password='@RECOVERY_PASSWORD@',
    default_auth='caching_sha2_password';
