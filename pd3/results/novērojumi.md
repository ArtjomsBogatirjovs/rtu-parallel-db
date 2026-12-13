# Eksperimentu protokols

E1 un E2 izpildīti un pārbaudīti pēc faktiskajiem IntelliJ ekrānattēliem. E3-E4 vēl nav izpildīti. CSV faili ir precīzs attēlos redzamo rezultātu pārraksts, nevis tiešs DB eksports. Sākuma dati ir (1,1,100), (2,1,200), (3,2,300).

| Eksperiments | B update / insert | B commit | A commit / R3 commit |
|---|---|---|---|
| E1 | Abi priekšraksti sekmīgi, redzamas id=1 izmaiņas un id=4 ievietošana; klienta DML rindu skaitītāji attēlā nav redzami | Sekmīgs (6. solis) | Abi sekmīgi (8., 9. solis) |
| E2 | UPDATE: 1 row affected; INSERT: 1 row affected | Sekmīgs (6. solis) | Abi sekmīgi (8., 9. solis) |
| E3 | | | |
| E4 | | | |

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

E4 A update (ietekmēto rindu skaits):

E4 gala nolasījumu commit A/B:

Atkāpes, kļūdas un neparedzēta gaidīšana (ja bija):
