# PD4 - NewSQL datu bāzes sistēmas

Artjoms Bogatirjovs, 171RDB112. YugabyteDB ar relāciju YSQL saskarni.

**Statuss:** trīs mezgli palaisti; izveidoti savienojumi PD4_ADMIN, PD4_ADMIN_DB un PD4, loma pd4_lab, datubāze/shēma pd4. Abās tabulās ievadītas un atlasītas piecas rindas; Q1-Q3 izpildīti un pārbaudīti. Saņemta ERD, sesijas un colocation metadati, klienti tablet replikas. Abu tabulu tablet replikas, Master lomas, gala klastera stāvoklis un HBA faila kārtulas apstiprinātas. Vēl jāpievieno autora arhitektūras shēma. Aktuālais melnraksts: `ArtjomsBogatirjovs171RDB112_4pd_draft_v5.docx`.

## Sastāvs un vide

`compose.yaml` - atsevišķs trīs mezglu klasteris; `sql/` - datu bāze, loma, shēma, divas tabulas, fiksēti dati, trīs vaicājumi un vides metadati; `07_authentication.sql` - atsevišķa tikai lasāma administratora HBA metadatu atlase; `images/` un `results/` - faktiskajiem darba materiāliem. Tajos saglabāti autora sekmīgās izpildes ekrānattēli un no tiem pārnestās rezultātu tabulas; tiešie SQL eksporti vēl nav saņemti.

Windows 11 Pro x64, Docker Desktop Linux/WSL 2, IntelliJ IDEA Ultimate. Attēls `yugabytedb/yugabyte:2026.1.3.2-b1`, platforma `linux/amd64`, Compose fiksē konkrēto šīs platformas manifestu:

```text
sha256:b989632c4a8caac17b8da0fd0333abcc7f9dd923a1787d4dea740a64b81df8b3
```

Katram mezglam: 2 CPU un 4 GB RAM limits; kopā 6 CPU un 12 GB. 1 MB = 1 048 576 baiti; 1 GB = 1 073 741 824 baiti. Tie ir konfigurēti limiti, nevis izmērīts patēriņš. Pirms pirmās palaišanas nepieciešami brīvi izvēlētie porti, pietiekama Docker VM atmiņa un diska vieta. Gala UI: RF=3, 3 Running, 0 under-replicated un 0 unavailable. Abām darba tabulām ir pa trim tablets ar vienu līderi un diviem sekotājiem katrā grupā; kopā sešas lietotāja datu grupas un 18 replikas.

Docker izvietojums ar yugabyted dokumentācijā ir atzīmēts kā EA; šis komplekts paredzēts mācībām, nevis production videi.

## Sākotnējā instalēšana

Komandas izpilda šajā `pd4/` katalogā. Lokālu `.env` veido pēc `.env.example`, norādot neatklājamu `YSQL_PASSWORD`. Paroles un `.env` nav repozitorija saturs. `.env` paroles maiņa pēc inicializācijas pati par sevi nemaina datu bāzes paroli.

```text
docker compose config --quiet
docker compose pull
docker compose run --rm --no-deps --user 0:0 --entrypoint chown yb1 -v yugabyte: /mnt/disk0
docker compose run --rm --no-deps --user 0:0 --entrypoint chown yb2 -v yugabyte: /mnt/disk0
docker compose run --rm --no-deps --user 0:0 --entrypoint chown yb3 -v yugabyte: /mnt/disk0
docker compose up -d --wait --wait-timeout 600 yb1
docker compose up -d --wait --wait-timeout 600 yb2
docker compose up -d --wait --wait-timeout 600 yb3
```

Sējuma īpašnieka iestatīšana attiecas tikai uz trim jaunajiem PD4 sējumiem. Pieraksts `yugabyte:` izmanto šī lietotāja primāro grupu, nevis pieņem vienāda nosaukuma grupas esamību. Serveri darbojas kā `yugabyte`, nevis root. Otrā un trešā mezgla `--join` norāda pirmo mezglu. Healthcheck izmanto `pg_isready`; tas pārbauda SQL savienojumu pieņemšanu, bet neaizstāj RF un topoloģijas apstiprinājumu. Nekāda SQL inicializācija nav paslēpta konteinera palaišanas komandā.

## Atkārtota palaišana un dati

Jau izveidoto konteineru palaišana notiek kopā, lai atjaunotos Master kvorums:

```text
docker compose start --wait --wait-timeout 600
```

Darba beigās aptur tikai šo projektu:

```text
docker compose stop
```

Dati, žurnāli un mezglu konfigurācija saglabājas sējumos `pd4-yb-1-data`, `pd4-yb-2-data`, `pd4-yb-3-data`, zem `/mnt/disk0/yb_data`. Sējumi netiek dzēsti. Tīkls: `pd4-yb-net`. `/mnt/disk1` ir neizmantots neliels tmpfs, nevis datu sējums. Iepriekšējo darbu resursi netiek mainīti.

## Savienojums

| Pakalpojums | Windows adrese | Konteinera ports |
|---|---|---|
| YSQL, mezgli 1/2/3 | `127.0.0.1:54331` / `54332` / `54333` | 5433 |
| YugabyteDB UI, mezgls 1 | `http://127.0.0.1:15433` | 15433 |
| Master UI, mezgli 1/2/3 | `http://127.0.0.1:7001` / `7002` / `7003` | 7000 |
| TServer UI, mezgli 1/2/3 | `http://127.0.0.1:9001` / `9002` / `9003` | 9000 |

IntelliJ izmanto PostgreSQL JDBC draiveri; atsevišķs PostgreSQL serveris nav nepieciešams. Administrators: `yugabyte`, sākuma datu bāze `yugabyte`; darba loma pēc SQL izveides: `pd4_lab`, datu bāze/shēma `pd4`. Faktiski izmantotais darba JDBC URL: `jdbc:postgresql://localhost:54331/pd4`. Savienojuma tests: SSL no. Connection Manager ir izslēgts. DDL izpildei izmanto autocommit; DML ievadei SQL satur skaidru `begin`/`commit` bloku.

HBA faila atlasē TCP savienojumiem norādīta scram-sha-256 metode (host all all all), bet UNIX ligzdai ir atsevišķa local all yugabyte trust kārtula. Abām error ir null. Šis ir faila satura novērojums, nevis pēdējās ielādes žurnāls vai negatīvs paroles tests. Šis ir lokāls mācību izvietojums bez TLS; tas nav ražošanas drošības konfigurācijas paraugs. RPC 7100/9100 ir pieejami tikai Docker tīklā, UI un SQL hosta porti piesaistīti localhost. Visi trīs mezgli atrodas vienā fiziskā datorā un nav neatkarīgas fiziskas atteices zonas.

## Tehniskie avoti

- [YugabyteDB 2026.1 izlaidumi](https://docs.yugabyte.com/stable/releases/ybdb-releases/v2026.1/)
- [Oficiālā attēla linux/amd64 manifests](https://hub.docker.com/layers/yugabytedb/yugabyte/2026.1.3.2-b1/images/sha256-b989632c4a8caac17b8da0fd0333abcc7f9dd923a1787d4dea740a64b81df8b3)
- [yugabyted konfigurācija](https://docs.yugabyte.com/stable/reference/configuration/yugabyted/)
- [YSQL API](https://docs.yugabyte.com/stable/api/ysql/)

- [GNU Coreutils - chown](https://github.com/coreutils/coreutils/blob/master/man/chown.x)
