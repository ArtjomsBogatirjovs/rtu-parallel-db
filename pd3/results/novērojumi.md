# Eksperimentu protokols

E1-E4 izpildīti un pārbaudīti pēc faktiskajiem IntelliJ ekrānattēliem. CSV faili ir precīzs attēlos redzamo rezultātu pārraksts, nevis tiešs DB eksports. Sākuma dati ir (1,1,100), (2,1,200), (3,2,300).

| Eksperiments | B update / insert | B commit | A commit / R3 commit |
|---|---|---|---|
| E1 | Abi priekšraksti sekmīgi, redzamas id=1 izmaiņas un id=4 ievietošana; klienta DML rindu skaitītāji attēlā nav redzami | Sekmīgs (6. solis) | Abi sekmīgi (8., 9. solis) |
| E2 | UPDATE: 1 row affected; INSERT: 1 row affected | Sekmīgs (6. solis) | Abi sekmīgi (8., 9. solis) |
| E3 | UPDATE: 1 row affected; INSERT: 1 row affected | Sekmīgs (6. solis) | Abi sekmīgi (8., 9. solis) |
| E4 | UPDATE: 1 row affected; INSERT: 1 row affected | Sekmīgs (8. solis) | Abi sekmīgi (10., 11. solis) |

## E1 - faktiskie novērojumi

A un B: node1, server_uuid `f84bc0e1-f72f-11f1-a51e-524a07926990`; connection_id 533 un 540; abām autocommit=0. A READ-UNCOMMITTED/EVENTUAL, B READ-COMMITTED/AFTER. Pirms E1 visi trīs grupas dalībnieki ONLINE PRIMARY.

| Lasījums | id=1 | id=2 | id=4 | Rindu skaits |
|---|---:|---:|---:|---:|
| R0 pirms B izmaiņām | 100 | 200 | nav | 2 |
| R1 pirms B commit | 150 | 200 | 400 | 3 |
| R2 pēc B commit, pirms A commit | 150 | 200 | 400 | 3 |
| R3 jaunā A tranzakcijā | 150 | 200 | 400 | 3 |

Netīra lasīšana: jā (R1); neatkārtojama lasīšana: jā (R0/R2, id=1: 100 -> 150); fantoma lasīšana: jā (R0/R2, id=4). R3 nav anomālija, jo tā ir jauna tranzakcija. Kļūdas vai gaidīšana E1 iesniegtajos attēlos nav konstatēta.

## E2 - faktiskie novērojumi

Pirms E2 atjaunoti dati ar reset; visi trīs DML priekšraksti un commit sekmīgi. R0 apstiprina id=1 un id=2 sākotnējās vērtības un id=4 neesamību atlasē.

A un B: node1, server_uuid `f84bc0e1-f72f-11f1-a51e-524a07926990`; connection_id 724 un 746. A READ-COMMITTED/EVENTUAL, autocommit=0; B READ-COMMITTED/AFTER. B 2. soļa rezultātā autocommit=1. Pirms 4. soļa IntelliJ žurnālā fiksēts `Manual transaction mode ON` (22:37:03), pēc tam `start transaction` (22:38:14), UPDATE un INSERT katrs ar 1 row affected. Tāpēc režīms pārslēgts pirms rakstīšanas tranzakcijas, nevis starp DML priekšrakstiem. Atsevišķs skaitlisks autocommit mērījums pēc pārslēgšanas nav iesniegts. R1 pirms B commit saglabā vecās vērtības, savukārt pēc B commit R2 redz abas izmaiņas. A un B commit, kā arī R3 jaunās tranzakcijas commit sekmīgi.

| Lasījums | id=1 | id=2 | id=4 | Rindu skaits |
|---|---:|---:|---:|---:|
| R0 pirms B izmaiņām | 100 | 200 | nav | 2 |
| R1 pirms B commit | 100 | 200 | nav | 2 |
| R2 pēc B commit, pirms A commit | 150 | 200 | 400 | 3 |
| R3 jaunā A tranzakcijā | 150 | 200 | 400 | 3 |

Netīra lasīšana: nē (R0=R1). Neatkārtojama lasīšana: jā (R0/R2, id=1: 100 -> 150); fantoma lasīšana: jā (R0/R2, id=4). RC katram konsekventajam lasījumam izveido jaunu lasīšanas skatu. R3 nav anomālija. E2 iesniegtajos attēlos SQL kļūdas nav konstatētas.

## E3 - faktiskie novērojumi

Pirms E3 sākuma dati atjaunoti ar reset; visi trīs DML priekšraksti un commit sekmīgi. R0 apstiprina sākotnējo atlasi.

A un B: node1, server_uuid `f84bc0e1-f72f-11f1-a51e-524a07926990`; connection_id 1054 un 1062. A REPEATABLE-READ/EVENTUAL, B READ-COMMITTED/AFTER. Abām autocommit=0. B UPDATE un INSERT katrs ar 1 row affected; B commit pabeigts 22:54:48.237. A R2 izpildīts 22:55:16.934 pēc B commit, pirms A commit (22:55:26.035 pabeigšanas laiks). B diagnostikas žurnālā redzamais iepriekšējais commit ir pirms 4. soļa start transaction; tas nav rakstīšanas tranzakcijas commit. R3 jaunās tranzakcijas commit sekmīgs.

| Lasījums | id=1 | id=2 | id=4 | Rindu skaits |
|---|---:|---:|---:|---:|
| R0 pirms B izmaiņām | 100 | 200 | nav | 2 |
| R1 pirms B commit | 100 | 200 | nav | 2 |
| R2 pēc B commit, pirms A commit | 100 | 200 | nav | 2 |
| R3 jaunā A tranzakcijā | 150 | 200 | 400 | 3 |

Netīra lasīšana: nē (R0=R1). Neatkārtojama lasīšana: nē (R0/R2, id=1 paliek 100). Fantoma lasīšana: nē (R0/R2, id kopa paliek {1, 2}). RR parastajam SELECT saglabājās pirmā konsekventā lasījuma momentuzņēmums; R3 jaunā tranzakcijā apstiprināja, ka B izmaiņas fiksētas, nevis zaudētas. Kļūdas iesniegtajos E3 attēlos nav konstatētas.

## E4 - faktiskie novērojumi

Reset pirms E4: abi UPDATE priekšraksti uzrāda 1 row affected; DELETE pabeigts (klienta žurnālā tikai completed, bez rindu skaitītāja). Commit sekmīgs. R0 apstiprina sākotnējo atlasi, B sekmīgais INSERT apstiprina id=4 pieejamību un B 6. solī id=3 sākotnējā vērtība ir 300. Reset DELETE rindu skaitītājs nav izdomāts.

A: node1, server_uuid `f84bc0e1-f72f-11f1-a51e-524a07926990`, connection_id 1226; B: node2, server_uuid `f8667ee6-f72f-11f1-9d5c-4a9229f132d8`, connection_id 1211. Abām READ-COMMITTED, AFTER, autocommit=0.

B 4. solī atjaunina id=1 līdz 150 un ievieto (4,1,400); katram DML 1 row affected. A 5. solī atjaunina id=3 līdz 350 (1 row affected) pirms B commit. B 6. solī nolasa (3,2,300), kamēr A nav apstiprināta. A 7. solī R1 neredz B neapstiprinātās izmaiņas. B commit pabeigts 23:02:59.049; A R2 izpildīts 23:03:18.928; A commit pabeigts 23:03:27.711. Agrākais B diagnostikas commit žurnālā ir pirms rakstīšanas tranzakcijas sākuma.

| Lasījums | id=1 | id=2 | id=4 | Rindu skaits |
|---|---:|---:|---:|---:|
| R0 pirms B izmaiņām | 100 | 200 | nav | 2 |
| R1 pirms B commit | 100 | 200 | nav | 2 |
| R2 pēc B commit, pirms A commit | 150 | 200 | 400 | 3 |
| R3 jaunā A tranzakcijā | 150 | 200 | 400 | 3 |

Netīra lasīšana: nē (A R1 un B 6. solis). Neatkārtojama lasīšana: jā (R0/R2, id=1: 100 -> 150). Fantoma lasīšana: jā (R0/R2, id=4). A rakstītā rinda id=3 neietilpst pētāmajā predikātā. R3 nav anomālija.

| id | grupa | daudzums A (node1) | daudzums B (node2) |
|---:|---:|---:|---:|
| 1 | 1 | 150 | 150 |
| 2 | 1 | 200 | 200 |
| 3 | 2 | 350 | 350 |
| 4 | 1 | 400 | 400 |

R3, abu gala lasījumu un abu rakstīšanas tranzakciju commit sekmīgi. Gala lasījumi sakrīt; grupas sastāvs pirms E1 un pēc E4 sakrīt (3 ONLINE PRIMARY, 8.4.13, XCom, tie paši UUID). Kļūdas vai sertifikācijas konflikts E4 iesniegtajos attēlos nav konstatēti. Rakstīšana notika atšķirīgām PK vērtībām, tāpēc šis nav konfliktējošas vienas rindas atjaunināšanas tests. AFTER ir replikācijas sinhronizācijas garantija; novērojumi nepierāda globālu RR vai SERIALIZABLE izolāciju. Trešā mezgla gala tabulas lasījums netika veikts; tā dalību pierāda grupas metadati.
