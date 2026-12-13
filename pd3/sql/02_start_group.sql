-- Pirmoreiz: node1 ar īslaicīgu bootstrap=on; node2 un node3 ar bootstrap=off.
-- Izsauc tikai install.ps1, neizpildīt atsevišķi IntelliJ.
start group_replication
    user='pd3_recovery', password='@RECOVERY_PASSWORD@',
    default_auth='caching_sha2_password';
