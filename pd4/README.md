# PD4 - NewSQL datu bāzes sistēmas

Artjoms Bogatirjovs, 171RDB112.

**[Darba atskaite Word formātā](ArtjomsBogatirjovs171RDB112_4pd.docx)**

Praktiskajā darbā izveidots trīs mezglu YugabyteDB klasteris ar YSQL saskarni. Datubāzē `pd4` izveidotas saistītas tabulas `pd4.klienti` un `pd4.pasutijumi`, katrā ievadot piecas rindas. Izpildīti trīs dažādas uzbūves biznesa vaicājumi. Faktiskais instalēšanas un SQL izpildes process, pilns kods, rezultāti un analīze ir atskaitē.

## Rezultāti

Katrai tabulai ir trīs datu fragmenti (tablets) ar RF=3: kopā seši lietotāja fragmenti un 18 replikas. Gala klastera pārskatā redzami trīs aktīvi mezgli, 0 under-replicated un 0 unavailable tablets.

| Vaicājums | Rezultāts |
|---|---|
| Q1 | Piecu klientu kopsavilkums: pasūtījumu skaits 2, 1, 1, 1, 0; apmaksātās summas 300, 250, 0, 0, 0 EUR. |
| Q2 | Trīs apmaksāti pasūtījumi pēc pasūtījuma datuma: 101, 103, 102; uzkrājums 120, 370, 550 EUR un procentuālās daļas. |
| Q3 | Klienti 3, 4 un 5 bez apmaksātiem pasūtījumiem; klientam bez pasūtījumiem pēdējais datums ir NULL. |

Visu piecu pasūtījumu summa ir 700 EUR, bet apmaksāto pasūtījumu summa - 550 EUR.

## Faili un atskaites pielikumi

| Fails vai katalogs | Saturs |
|---|---|
| `ArtjomsBogatirjovs171RDB112_4pd.docx` | Aktuālā 26 lappušu atskaite: 17 lappuses pamatdaļā un 9 lappuses pielikumos. |
| `compose.yaml` | Eksperimentā izmantotā trīs mezglu konfigurācija; pilns saturs arī A pielikumā. |
| `.env.example` | Tukša `YSQL_PASSWORD` mainīgā definīcija; faktiskā parole nav iekļauta. |
| `sql/` | Septiņi faili: datubāze un loma, shēma, tabulas, dati, Q1-Q3, vides metadati un HBA kārtulas. |
| `images/` | Reāli ekrānattēli, ERD, oriģināli un attēlu izcelsmes saraksts. |
| `results/` | Sākotnējās komandu izvades un skaidri marķēti pārnesumi no ekrānattēliem. |

A pielikums dokumentē attēlu, mezglus, datu sējumus, portus un palaišanas parametrus. B pielikumā ir Master lomas, RF, abu tabulu fragmentu izvietojums, YSQL sesijas un autentifikācijas metadati. C pielikumā ir veiksmīgās datu ievades žurnāls un Q1-Q3 rezultātu logu fragmenti. Iepriekšējie `draft` dokumenti saglabāti kā agrākas redakcijas.

## Izmantotā vide

Windows 11 Pro x64, Docker Desktop Linux/WSL 2 un IntelliJ IDEA Ultimate. Attēls `yugabytedb/yugabyte:2026.1.3.2-b1`, platforma `linux/amd64`; manifests fiksēts Compose failā. Katram mezglam noteikts 2 CPU un 4 GB RAM limits. Visi trīs mezgli darbojas vienā fiziskā datorā ar atsevišķiem datu sējumiem.

YSQL hosta porti ir `54331`, `54332`, `54333`; klastera UI ports ir `15433`. Publicētie porti piesaistīti `127.0.0.1`. Darba savienojums izmanto PostgreSQL JDBC, lietotāju `pd4_lab`, datubāzi un shēmu `pd4`; atsevišķs PostgreSQL serveris nav instalēts.

Sistēmas uzbūve un faktiskais repliku izvietojums ir aprakstīti, bet atsevišķa detalizēta arhitektūras shēma nav pievienota. Pašvērtējums ir 8/10. Desmit datu rindas nav izmantotas mērogošanas veiktspējas vai fizisko atteiču noturības pierādīšanai.
