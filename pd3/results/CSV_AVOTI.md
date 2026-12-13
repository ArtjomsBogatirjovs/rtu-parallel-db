# CSV datu izcelsme

CSV izveidoti no lietotāja iesniegtajiem reālajiem IntelliJ ekrānattēliem; kolonnu secība un vērtības saglabātas. Tie nav tieši no klienta eksportēti faili. Katrs PNG ir iesniegtā WebP attēla pārkodējums bez pikseļu izmaiņām.

| CSV | Avota attēls |
|---|---|
| krajumi_initial.csv | 00_krajumi_initial.png |
| group_before_e1.csv | 02_group.png |
| e1_session_a.csv | e1_session_a.png |
| e1_session_b.csv | e1_session_b.png |
| e1_r0.csv | e1_r0.png |
| e1_r1.csv | e1_r1.png |
| e1_r2.csv | e1_r2.png |
| e1_r3.csv | e1_r3.png |

| e2_session_a.csv | e2_session_a.png |
| e2_session_b.csv | e2_session_b.png (autocommit=1 pirms Tx:Manual ieslēgšanas) |
| e2_r0.csv | e2_r0.png |
| e2_r1.csv | e2_r1.png |
| e2_r2.csv | e2_r2.png |
| e2_r3.csv | e2_r3.png |
| e2_b_dml.csv | e2_b_write.png un e2_b_write_log.png (DML žurnāla rindu skaitītāji) |
| e2_reset_dml.csv | e2_reset.png (DML žurnāla rindu skaitītāji) |
| e3_session_a.csv | e3_session_a.png |
| e3_session_b.csv | e3_session_b.png |
| e3_r0.csv | e3_r0.png |
| e3_r1.csv | e3_r1.png |
| e3_r2.csv | e3_r2.png |
| e3_r3.csv | e3_r3.png |
| e3_b_dml.csv | e3_b_write_log.png un e3_b_commit.png (DML žurnāla rindu skaitītāji) |
| e3_reset_dml.csv | e3_reset_log.png (DML žurnāla rindu skaitītāji) |

`config_node1.tsv`, `config_node2.tsv`, `config_node3.tsv` un `manifest.json` ir iepriekš iegūtie konfigurācijas rezultāti no repozitorija `pd3` atzara, commit `39ff34bd0190ca2066c140798c44c1d06cb89fb9`. Nav no jauna mērīti. E1 DML izpildes attēls neuzrāda affected rows skaitītājus; tie nav izdomāti. E2 B diagnostikā autocommit=1 ir faktiskā vērtība pirms režīma pārslēgšanas; žurnālā pirms start transaction redzams Manual transaction mode ON. Atsevišķs autocommit vaicājums pēc pārslēgšanas nav iesniegts. E2 reset affected rows neapliecina, ka id=3 vērtība mainījās; skaitītājs ir klienta paziņojums.

E3 reset affected rows skaitītāji ir klienta faktiskie paziņojumi; id=3 update skaitītājs nenozīmē, ka tā vērtība mainījās.
