# PD4 — NewSQL datu bāzes sistēmas

Artjoms Bogatirjovs, 171RDB112.

[Atskaite Word formātā](ArtjomsBogatirjovs171RDB112_4pd.docx)

Praktiskajā darbā izveidots trīs mezglu YugabyteDB klasteris ar YSQL saskarni. Datubāzē `pd4` izveidotas saistītas tabulas `pd4.klienti` un `pd4.pasutijumi`, katrā ievadot piecas rindas. Izpildīti trīs vaicājumi ar tabulu savienošanu, grupēšanu, CTE, logu funkcijām un korelētiem apakšvaicājumiem.

## Rezultāti

- Katrai tabulai ir trīs lietotāja tablets; RF=3 nodrošina kopā 18 šo tablets replikas.
- Q1 atgriež piecu klientu pasūtījumu kopsavilkumu.
- Q2 atgriež trīs apmaksātus pasūtījumus, to uzkrājumu un īpatsvaru; kopējā apmaksātā summa ir 550 EUR.
- Q3 atgriež trīs klientus bez apmaksātiem pasūtījumiem.
- Gala klastera pārskatā ir trīs aktīvi mezgli, 0 under-replicated un 0 unavailable tablets.

## Faili

| Fails vai katalogs | Saturs |
|---|---|
| `ArtjomsBogatirjovs171RDB112_4pd.docx` | Darba atskaite, analīze un secinājumi. |
| `compose.yaml` | Faktiski izmantotā trīs mezglu klastera konfigurācija. |
| `.env.example` | Konfigurācijā izmantotā `YSQL_PASSWORD` mainīgā veidne bez paroles. |
| `sql/` | Lomas, datubāzes, shēmas un tabulu definīcijas; ievadītie dati; Q1–Q3 un metadatu vaicājumi. |
| `images/` | Darba ekrānattēli un to avotu saraksts. |
| `results/` | Sākotnējās komandu izvades un no ekrānattēliem pārnestie rezultāti. |

## Izpildes vide

Windows 11 Pro x64, Docker Desktop Linux/WSL 2 un IntelliJ IDEA Ultimate. Izmantots attēls `yugabytedb/yugabyte:2026.1.3.2-b1`, platforma `linux/amd64`; manifests fiksēts Compose konfigurācijā. Katram mezglam noteikts 2 CPU un 4 GB RAM limits. Visi trīs mezgli darbojas vienā fiziskā datorā ar atsevišķiem datu sējumiem.

YSQL hosta porti ir `54331`, `54332` un `54333`; klastera UI ports ir `15433`. Publicētie porti piesaistīti `127.0.0.1`. Darba savienojums izmanto lietotāju `pd4_lab`, datubāzi un shēmu `pd4`. Paroles mainīgā vērtība nav iekļauta konfigurācijas failos.

Sistēmas uzbūve un faktiskais repliku izvietojums aprakstīts atskaitē; atsevišķa detalizēta arhitektūras shēma nav pievienota. Darbā nav veikti mērogošanas veiktspējas vai atteices eksperimenti.

[YugabyteDB dokumentācija](https://docs.yugabyte.com/stable/)
