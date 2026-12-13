# Eksperimentu protokols

E1 izpildīts un pārbaudīts pēc faktiskajiem IntelliJ ekrānattēliem. E2-E4 vēl nav izpildīti. CSV faili ir precīzs attēlos redzamo rezultātu pārraksts, nevis tiešs DB eksports. Sākuma dati ir (1,1,100), (2,1,200), (3,2,300).

| Eksperiments | B update / insert | B commit | A commit / R3 commit |
|---|---|---|---|
| E1 | Abi priekšraksti sekmīgi, redzamas id=1 izmaiņas un id=4 ievietošana; klienta DML rindu skaitītāji attēlā nav redzami | Sekmīgs (6. solis) | Abi sekmīgi (8., 9. solis) |
| E2 | | | |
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

E4 A update (ietekmēto rindu skaits):

E4 gala nolasījumu commit A/B:

Atkāpes, kļūdas un neparedzēta gaidīšana (ja bija):
