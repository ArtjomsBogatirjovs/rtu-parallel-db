# PD4 - NewSQL datu bāzes sistēmas

Artjoms Bogatirjovs, 171RDB112. Praktiskajā daļā izveidots trīs mezglu YugabyteDB klasteris ar YSQL, divas saistītas tabulas (5 + 5 rindas) un izpildīti trīs biznesa vaicājumi. Faktiskās replikas, Master lomas un rezultāti dokumentēti atskaitē.

[Atskaite Word formātā](ArtjomsBogatirjovs171RDB112_4pd.docx). Sistēmas arhitektūra aprakstīta tekstā un repliku izvietojuma tabulā; atsevišķa detalizēta arhitektūras shēma nav iekļauta.

## Sastāvs un vide

- `compose.yaml` - trīs mezglu lokālais klasteris.
- `sql/` - datubāzes, lomas, shēmas un tabulu definīcijas, dati, vaicājumi un metadatu atlases.
- `images/`, `results/` - autora ekrānattēli, faktiskās komandu izvades un no ekrānattēliem pārnestie CSV.

Windows 11 Pro x64, Docker Desktop Linux/WSL 2, IntelliJ IDEA Ultimate. Attēls `yugabytedb/yugabyte:2026.1.3.2-b1`, platforma `linux/amd64`; manifests fiksēts Compose. Katram mezglam 2 CPU un 4 GB RAM limits. RF=3; visi trīs mezgli vienā fiziskā datorā. Datu sējumi `pd4-yb-1-data`, `pd4-yb-2-data`, `pd4-yb-3-data`, datu katalogs `/mnt/disk0/yb_data`, tīkls `pd4-yb-net`.

## Instalēšana un palaišana

Sākotnējai instalēšanai `pd4/` katalogā izveido lokālu `.env` pēc `.env.example` un norāda savu `YSQL_PASSWORD`. Paroles repozitorijā neglabā. Pirms palaišanas nepieciešami brīvi porti un pietiekami resursi.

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

Sējumu īpašnieks ir `yugabyte`; otrais un trešais mezgls pievienojas pirmajam ar `--join`. Jau izveidotu konteineru kopīgai palaišanai izmanto `docker compose start --wait --wait-timeout 600`, apturēšanai - `docker compose stop`. Dati paliek sējumos. Šis ir lokāls mācību izvietojums, nevis ražošanas konfigurācija.

## Savienojums

| Pakalpojums | Hosta adrese / ports | Konteinera ports |
|---|---|---|
| YSQL | 127.0.0.1:54331 / 54332 / 54333 | 5433 |
| Klastera UI | http://127.0.0.1:15433 | 15433 |
| Master UI | 127.0.0.1:7001 / 7002 / 7003 | 7000 |
| TServer UI | 127.0.0.1:9001 / 9002 / 9003 | 9000 |

IntelliJ izmanto PostgreSQL JDBC draiveri; visi darba savienojumi uz pirmo mezglu (54331). `PD4_ADMIN`: `yugabyte` / `yugabyte`; `PD4_ADMIN_DB`: `yugabyte` / `pd4`; `PD4`: `pd4_lab` / `pd4` (shēma `pd4`). Darba URL: `jdbc:postgresql://localhost:54331/pd4`. DDL - autocommit; DML - `begin`/`commit`. SQL un UI porti publicēti tikai localhost; TLS nav izmantots. RPC 7100/9100 - iekšējā tīklā.

Dokumentācija: [YugabyteDB](https://docs.yugabyte.com/stable/).
