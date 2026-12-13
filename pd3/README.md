# 3. praktiskais darbs - Tranzakcijas

**Statuss:** izpildīts.

[Atskaite Word formātā](ArtjomsBogatirjovs171RDB112_3pd.docx) satur četru eksperimentu metodiku, SQL, faktiskos rezultātus un analīzi. SQL faili - `sql/`, rezultāti - `results/`, oriģinālie ekrānattēli - `images/`. CSV izcelsme aprakstīta [CSV_AVOTI.md](results/CSV_AVOTI.md).

## Datu bāzes vide

MySQL Community Server 8.4.13; attēls `mysql:8.4.13.1`, Linux/amd64. InnoDB, Group Replication multi-primary, XCom. Trīs serveri ar atsevišķiem datu sējumiem vienā datorā. Attēla digest fiksēts `compose.yaml`.

| Mezgls | Konteiners | Adrese |
|---|---|---|
| node1 | `mysql-pd3-1` | `127.0.0.1:33061` |
| node2 | `mysql-pd3-2` | `127.0.0.1:33062` |
| node3 | `mysql-pd3-3` | `127.0.0.1:33063` |

Datu bāze - `pd3`, darba lietotājs - `pd3_lab`. IntelliJ IDEA Ultimate, MySQL dialekts; savienojuma parametri: `sslMode=REQUIRED`, `connectTimeout=10000`, `autoReconnect=false`, `socketTimeout=0`. `PD3_A1` un `PD3_B1` ir atsevišķi node1 savienojumi, `PD3_B2` - node2 savienojums.

## Konteineru palaišana

Komandas paredzētas mapei `pd3/`. Jaunai videi nepieciešams lokāls `.env` pēc `.env.example` ar trim atšķirīgām parolēm: `PD3_ROOT_PASSWORD`, `PD3_RECOVERY_PASSWORD`, `PD3_LAB_PASSWORD`.

Attēla lejupielāde un jaunu konteineru izveide:

```sh
docker compose pull
docker compose up -d --wait
```

Esošu konteineru palaišana:

```sh
docker compose start
```

`group_replication_start_on_boot=OFF`, tādēļ konteineru palaišana pati par sevi neatjauno apturētu replikācijas grupu. Pilnībā apturētas grupas atjaunošana aprakstīta [MySQL dokumentācijā](https://dev.mysql.com/doc/refman/8.4/en/group-replication-restarting-group.html); sākotnējais bootstrap nav parasta restartēšanas komanda.

## Datu bāzes inicializācija

Administrēšana pieejama katra konteinera lokālajā MySQL klientā, piemēram:

```sh
docker compose exec node1 mysql -uroot -p
```

Tā pati komanda ar `node2` vai `node3` atver attiecīgā mezgla klientu. Administratora parole atbilst `PD3_ROOT_PASSWORD`.

| SQL fails | Administrēšanas mērķis un konteksts |
|---|---|
| `sql/01_recovery.sql` | Atkopšanas lietotājs katrā mezglā; root, lokālais savienojums. |
| `sql/02_start_group.sql` | Atsevišķs sākotnējā bootstrap bloks node1 un pievienošanās bloks node2/node3. |
| `sql/03_schema.sql` | Datu bāze, tabula, darba lietotājs un sākuma dati node1; GTID sinhronizācijas bloks node2/node3. |

SQL paroles vietturi `@RECOVERY_PASSWORD@` un `@LAB_PASSWORD@` atbilst lokālajām `.env` vērtībām; SQL klients tos neaizstāj automātiski. `@GTID_EXECUTED@` apzīmē node1 iegūto GTID kopu. Inicializācijas faili paredzēti jaunas vides izveidei; pabeigtajā vidē objekti un dati jau pastāv. Datu sējumi un lokālās paroles nav repozitorija saturs.
