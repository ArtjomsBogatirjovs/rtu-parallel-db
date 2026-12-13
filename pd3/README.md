# 3. praktiskais darbs - Tranzakcijas

**Statuss:** darba vide sagatavota, E1 un E2 izpildīti. E3-E4 vēl jāizpilda.

**Turpinājums:** esošajā vidē neatkārto inicializāciju, E1 un E2. Izpilda `05_reset.sql` A1 un sāk E3 ar `e3_a.sql`/`e3_b.sql` atbilstoši 4. sadaļai. Pirms 1. un 2. soļa abās konkrētajās konsolēs ieslēdz Tx:Manual; pēc iestatījumu bloka abām sesijām jāuzrāda autocommit=0. Ja autocommit=1, ieslēdz Manual un atkārto tikai sesijas iestatījumu bloku pirms start transaction.

MySQL Community Server 8.4.13 (attēls `mysql:8.4.13.1`), InnoDB, Group Replication multi-primary, XCom. Trīs aktīvi SQL serveri ar atsevišķiem datu sējumiem vienā datorā.

## 1. MySQL palaišana

Mapē `pd3` izveido `.env` pēc `.env.example` un norāda trīs atšķirīgas lokālās paroles (20-64 burti, cipari vai `_`). Paroles neiekļauj Git.

Pirmreizējai palaišanai:

```sh
docker compose pull
docker compose up -d --wait
```

Jau izveidotu konteineru palaišanai:

```sh
docker compose start
```

Compose failā ir fiksēts MySQL linux/amd64 attēla digest. Pēc serveru pilnīgas apturēšanas grupas atjaunošanai jāizmanto [Restarting a Group](https://dev.mysql.com/doc/refman/8.4/en/group-replication-restarting-group.html). Sākotnējo inicializāciju neatkārto. Eksperimentu laikā konteinerus neaptur.

## 2. Datu bāzes inicializācija ar SQL

Šīs darbības nepieciešamas tikai jaunas, vēl neinicializētas PD3 grupas izveidei. Ja grupa un tabula jau izveidota, pāriet uz 3. sadaļu.

Administrēšanai izmanto lokālo MySQL klientu attiecīgajā konteinerā:

```sh
docker compose exec node1 mysql -uroot -p
docker compose exec node2 mysql -uroot -p
docker compose exec node3 mysql -uroot -p
```

Katru komandu izpilda atsevišķā terminālī. Root parole - `PD3_ROOT_PASSWORD`. SQL failu priekšrakstus izpilda attiecīgajā MySQL sesijā; paroles vietturus aizstāj tikai lokālajā izpildāmajā tekstā: `@RECOVERY_PASSWORD@` ar `PD3_RECOVERY_PASSWORD`, `@LAB_PASSWORD@` ar `PD3_LAB_PASSWORD`.

| SQL fails | Izpildes vieta un kārtība |
|---|---|
| `sql/01_recovery.sql` | Vienreiz katrā mezglā (root). Izveido atkopšanas lietotāju. |
| `sql/02_start_group.sql` | A bloks tikai node1; pēc tam B bloks node2 un node3 secīgi. Pirms nākamā mezgla pievienošanas sagaida 1, 2 un 3 ONLINE PRIMARY rindas no `04_group.sql`. |
| `sql/03_schema.sql` | A bloks vienreiz node1, kad visi trīs mezgli ir ONLINE PRIMARY. Izveido datu bāzi, tabulu, darba lietotāju un sākuma datus. B bloks node2 un node3 pēc A bloka commit (sync_status=0). |
| `sql/06_config.sql` | Katram mezglam iegūst konfigurāciju; saglabā `results/config_node1.tsv`, `config_node2.tsv`, `config_node3.tsv`. |

Ja `start group_replication` node1 atgriež kļūdu, obligāti izslēdz bootstrap karodziņu ar `set global group_replication_bootstrap_group = off;` un neturpina, kamēr kļūda nav novērsta. Neveido otru grupu un nedzēš sējumus.

## 3. Savienojumi un dati

IntelliJ IDEA Ultimate: MySQL datu avots, SQL dialekts MySQL, `sslMode=REQUIRED`, `connectTimeout=10000`, `autoReconnect=false`, `socketTimeout=0`. Izmanto atsevišķus datu avotus un konsoles ar **Tx:Manual**.

| Konsole | Host | Ports | Database | User |
|---|---|---:|---|---|
| PD3_A1 (A1) | 127.0.0.1 | 33061 | pd3 | pd3_lab |
| PD3_B1 (B1) | 127.0.0.1 | 33061 | pd3 | pd3_lab |
| PD3_B2 (B2) | 127.0.0.1 | 33062 | pd3 | pd3_lab |

Parole - `PD3_LAB_PASSWORD`. Trešais mezgls pieejams portā 33063. Pirms E1 izpilda `04_group.sql` A1, saglabā grupas stāvokli (3 ONLINE PRIMARY, atšķirīgi member_id), tad `rollback;`.

Tabulā `pd3.krajumi` ir trīs sākotnējās rindas:

| id (PK) | grupa | daudzums |
|---:|---:|---:|
| 1 | 1 | 100 |
| 2 | 1 | 200 |
| 3 | 2 | 300 |

B atjaunina id=1 līdz 150 un ievieto (4,1,400). A visos lasījumos lieto vienādu predikātu `grupa = 1` un `order by id`. E4 A papildus atjaunina id=3 līdz 350.

## 4. Eksperimentu izpilde

| Eksperiments | A fails / konsole | B fails / konsole | A izolācijas līmenis | B izolācijas līmenis |
|---|---|---|---|---|
| E1 | e1_a.sql / A1 | e1_b.sql / B1 | READ UNCOMMITTED | READ COMMITTED |
| E2 | e2_a.sql / A1 | e2_b.sql / B1 | READ COMMITTED | READ COMMITTED |
| E3 | e3_a.sql / A1 | e3_b.sql / B1 | REPEATABLE READ | READ COMMITTED |
| E4 | e4_a.sql / A1 | e4_b.sql / B2 | READ COMMITTED | READ COMMITTED |

Pirms E2, E3 un E4 izpilda `05_reset.sql` A1 tikai pēc abu iepriekšējo tranzakciju pabeigšanas. Pirms E1 dati jau ievadīti ar `03_schema.sql`. Izpilda tikai numurētos SQL blokus norādītajā secībā (ne visu A vai B failu uzreiz). Saglabā vienu fizisku sesiju katrai konsolei; neizmanto automātisku commit vai reconnect. Pēc iestatījumu blokiem pārbauda autocommit=0, izolācijas līmeni un sesiju identitāti: E1-E3 vienāds server_uuid, atšķirīgi connection_id; E4 atšķirīgi server_uuid.

### E1-E3

| Solis | Konsole | Darbība |
|---:|---|---|
| 1 | A1 | Sesijas iestatījumi |
| 2 | B1 | Sesijas iestatījumi |
| 3 | A1 | start transaction; R0 |
| 4 | B1 | start transaction; update un insert bez commit |
| 5 | A1 | R1 pirms B commit |
| 6 | B1 | commit |
| 7 | A1 | R2 pēc B commit, pirms A commit |
| 8 | A1 | commit |
| 9 | A1 | Jauna tranzakcija, R3, commit |

### E4

| Solis | Konsole | Darbība |
|---:|---|---|
| 1 | A1 | Sesijas iestatījumi |
| 2 | B2 | Sesijas iestatījumi |
| 3 | A1 | start transaction; R0 |
| 4 | B2 | start transaction; update id=1, insert id=4 bez commit |
| 5 | A1 | update id=3 bez commit |
| 6 | B2 | select id=3 pirms A commit |
| 7 | A1 | R1 pirms B commit |
| 8 | B2 | commit |
| 9 | A1 | R2 pēc B commit, pirms A commit |
| 10 | A1 | commit |
| 11 | A1 | Jauna tranzakcija, R3, commit |
| 12 | A1 | Jauna tranzakcija, gala dati id=1-4, commit |
| 13 | B2 | Jauna tranzakcija, gala dati id=1-4, commit |

Sagaida katra commit sekmīgu pabeigšanu. E1-E3 mainās tikai A izolācijas līmenis; B ir RC ar AFTER. E4 abām sesijām RC un AFTER, rakstīšana notiek atšķirīgām primārajām atslēgām. AFTER nosaka replikācijas sinhronizāciju, nevis SQL izolācijas līmeni. Pēc E4 izpilda `04_group.sql` A1 un `rollback;`.

Ja rodas kļūda, pārtrauc eksperimentu un saglabā soli, kļūdas kodu un tekstu. Ja abas sesijas pieejamas un nav aktīvas gaidīšanas komandas, izpilda `rollback;` abās. Ja commit iznākums nav zināms, noskaidro faktisko stāvokli pirms reset. Neatkārto sekmīgi izpildītu inicializāciju. Sesijas nedrīkst atstāt dīkstāvē ilgāk par 600 sekundēm.

## 5. Rezultāti

E1 un E2 faktiskie dati ir saglabāti `results/`, visi 27 iesniegtie attēli - `images/`. CSV izveidoti no ekrānattēliem, skatīt `results/CSV_AVOTI.md`. Word atskaitē dokumentēti E1 un E2; pārējās sadaļas papildina pēc E3-E4.


Saglabā SELECT rezultātus pirms nākamā soļa (CSV ar virsrakstiem un visām rindām):
- `results/eN_r0.csv`, `eN_r1.csv`, `eN_r2.csv`, `eN_r3.csv` (N=1-4).
- `results/e4_b_id3.csv`, `e4_final_a.csv`, `e4_final_b.csv`.
- `results/novērojumi.md` - faktiskais DML ietekmēto rindu skaits un commit iznākumi.

| Attēls mapē `images/` | Saturs |
|---|---|
| 01_docker.png (ja pieejams) | Trīs MySQL konteineri un to porti; pirms E1 grupas topoloģiju jau pierāda 02_group.png |
| 02_group.png | Trīs ONLINE PRIMARY pirms E1 |
| eN_sessions.png | A/B sesiju UUID, connection_id, izolācijas līmenis, consistency, autocommit |
| e1_r0.png | Sākotnējais SELECT |
| eN_r1.png | A lasījums pirms B commit |
| eN_r2.png | A lasījums pēc B commit, A vēl atvērta |
| e4_final.png | Abu mezglu gala dati |
| 03_group_after.png | Grupas stāvoklis pēc E4 |
| eN_error.png | Tikai faktiska konflikta vai kļūdas gadījumā |

Ja abi rezultāti nav salasāmi vienā attēlā, saglabā atsevišķi A un B attēlus. Paroles neiekļauj. Konfigurācijas TSV un manifesta JSON saglabāti atsevišķi no eksperimentu rezultātiem.

## 6. Avoti

- [MySQL Docker Official Image](https://hub.docker.com/_/mysql)
- [MySQL 8.4 - Group Replication](https://dev.mysql.com/doc/refman/8.4/en/group-replication.html)
- [Group Replication - User Credentials](https://dev.mysql.com/doc/refman/8.4/en/group-replication-user-credentials.html)
- [Group Replication - Transaction Consistency Guarantees](https://dev.mysql.com/doc/refman/8.4/en/group-replication-configuring-consistency-guarantees.html)
- [InnoDB - Transaction Isolation Levels](https://dev.mysql.com/doc/refman/8.4/en/innodb-transaction-isolation-levels.html)
