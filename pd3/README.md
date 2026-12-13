# 3. praktiskais darbs - Tranzakcijas

**Statuss:** izpildes komplekts, faktiskie rezultāti vēl nav iegūti. SQL un konfigurācija pārbaudīti statiski pēc MySQL 8.4 dokumentācijas; Docker un MySQL šajā sagatavošanas vidē netika palaisti.

## 1. Darba vide un uzdevuma segums

MySQL Community Server 8.4 LTS, InnoDB, Group Replication multi-primary, XCom. Trīs `mysqld` procesi trīs Linux/amd64 konteineros vienā datorā. Katrai instancei savs datu sējums. Tā ir viena loģiski replicēta datu bāze, nevis koplietots Oracle RAC disks un nevis trīs nesaistītas datu bāzes. PD1/PD2 un to sējumi netiek mainīti. Nav jāinstalē cita DBS.

| Uzdevuma punkts | Darbība | Faktiskais pierādījums |
|---|---|---|
| Ievads | ACID un zaudētā atjaunojuma skaidrojums; B izmaiņas vienā tranzakcijā | DDL, commit, teorētiskā analīze, nevis nepārbaudīts avāriju tests |
| 1 | E1-E3: RU/RC/RR, B vienmēr RC | Četri A lasījumi katrā eksperimentā un abu sesiju identitāte |
| 2 | E1-E4 hronoloģiskie protokoli | Četru kolonnu tabulas Word dokumentā |
| 3 | B update un insert; A R0-R3 ar vienādu predikātu | Pirms/pēc B commit un pēc A commit; triju parādību novērtējums |
| 4.1 | Divas fiziski neatkarīgas sesijas node1 | Atšķirīgi connection_id, vienāds server_uuid |
| 4.2 | E4: A node1, B node2 | Trīs ONLINE PRIMARY; atšķirīgi UUID, abas rakstīšanas un abu mezglu gala dati |
| 5 | InnoDB MVCC, grupas sertifikācija un AFTER | Konfigurācija, A/B soļi, skaidrojums |
| 6 | Rezultātu salīdzinājums, analīze, secinājumi | Faktiskie dati, attēli, sešu kritēriju pašvērtējums |

4.2. punkts interpretēts kā atsevišķa vairāku instanču demonstrācija. Pasniedzējs šo interpretāciju nav atsevišķi apstiprinājis. Ja prasība ir precizēta (piem., katrs eksperiments dažādās instancēs vai koplietota fiziskā krātuve), pirms instalēšanas jāsaskaņo risinājums. SERIALIZABLE nav nepieciešams; stingrās multi-primary pārbaudes paliek ieslēgtas.

## 2. Vienreizēja instalēšana (Windows PowerShell)

Atver PowerShell mapē `pd3` (tajā atrodas `compose.yaml`). Docker Desktop jau darbojas Linux konteineru režīmā. Nelieto citu praktisko darbu Compose failus.

```powershell
Copy-Item .env.example .env
notepad .env
```

Aizpilda visas trīs vērtības ar **atšķirīgām nejaušām 20-64 simbolu parolēm**, izmantojot burtus, ciparus un `_` (bez pēdiņām, atstarpēm). Piemēram, katrai parolei var lokāli ģenerēt jaunu vērtību ar `[guid]::NewGuid().ToString('N')`. Paroles neiekļauj rezultātos, ekrānattēlos vai Git. Pēc saglabāšanas:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

Skripts pārbauda jauno nosaukumu un portu pieejamību un precīzo `mysql:8.4.13.1` manifesta digest. Tas neizdzēš esošus objektus. Compose fiksē linux/amd64 manifestu `sha256:d749cff259216c79bc22f77d1f1cbbe8a4673cfa22d9ad810fa4119b03e183e1`. Oficiālā taga indekss un arhitektūras manifests nav viens un tas pats digest. Ja tags mainījies, skripts apstājas pirms instalēšanas; nemaina versiju automātiski.

Skripts secīgi izpilda:
1. `docker compose pull` un `up -d --wait --wait-timeout 240` (gatavs SQL ports, pēc tam root autentifikācija).
2. `01_recovery.sql` uz katra mezgla ar lokālo root caur Unix ligzdu. `sql_log_bin=0` tikai lokālā recovery konta izveidei; pēc tam atkal 1. XCom neprasa GROUP_REPLICATION_STREAM; clone spraudnis netiek izmantots, tāpēc BACKUP_ADMIN nav vajadzīgs.
3. Node1: īslaicīgi `set global group_replication_bootstrap_group = on`, `02_start_group.sql`, `finally` blokā `set global ... = off`. Gaida 1 ONLINE PRIMARY.
4. Node2, tad node3: `02_start_group.sql` ar bootstrap OFF. Pārbauda grupas dalībnieku skaitu un stāvokli, pirms pievieno nākamo. Gaidīšanas cikls (līdz 180 s) izmanto faktiskus stāvokļus, nevis patvaļīgu pauzi kā sinhronizācijas pierādījumu.
5. Tikai node1: `03_schema.sql`, replicēta DDL un sākuma datu ievade, `AFTER` pirms rakstīšanas, GTID gaidīšana node2/node3 (līdz 60 s; 0 nozīmē sekmes). Katram mezglam saglabā `results/config_nodeN.tsv`, manifesta JSON un parāda `docker compose ps`.

Root pieejams tikai konteinerā. MYSQL_INITDB_SKIP_TZINFO=1 izlaiž katra mezgla neatkarīgu laika joslu tabulu aizpildīšanu; eksperimentā tās nav vajadzīgas. `pd3_recovery` ir atsevišķs tehniskais konts ar `replication slave`, `connection_admin`; `pd3_lab` ir darba konts ar DML un vajadzīgo grupas metadatu lasīšanas tiesībām. Lieto `caching_sha2_password`, TLS šifrēšanu (pašparakstīti sertifikāti, bez CA/hosta identitātes verifikācijas; uzticama lokālā laboratorija, nevis produkcijas konfigurācija). XCom lieto iekšēju portu 33061, private bridge tīkla automātisko atļauto adrešu sarakstu; iekšējais ports netiek publicēts. Recovery akreditācijas dati tiek nodoti ar `start group_replication ...`, glabājas atmiņā, nevis persistētā kanāla parolē. `.env` root parole atrodas konteinera vides mainīgajā; nedalīties ar `docker inspect` pilnu izvadi.

Group Replication palaišanas parametriem Compose failā izmanto `--loose-group-replication-...`: sākotnējā datu direktorija inicializācijas laikā MySQL neielādē spraudni, tādēļ šos parametrus var ignorēt ar brīdinājumu. Normālā servera palaišanā ielādē `group_replication.so` un piemēro atpazītos parametrus. Tas nemaina `group_replication_enforce_update_everywhere_checks=ON` vai bootstrap kārtību. [MySQL 8.4: Program Option Modifiers](https://dev.mysql.com/doc/refman/8.4/en/option-modifiers.html).

Ja instalēšana apstājas, **nepalaist skriptu atkārtoti**, nesākt otru grupu, nedzēst sējumus. Saglabāt konkrēto kļūdu un attiecīgā mezgla žurnāla fragmentu (`docker compose logs --tail 100 nodeN`), aizklājot paroles, un nosūtīt pārbaudei. Ja neizdevās bootstrap OFF komanda, neturpināt, līdz pārbaudīts tās stāvoklis. Atsevišķa mezgla zuduma gadījumā, kamēr grupa darbojas, pievienošana ir `start group_replication` ar recovery datiem un OFF; pēc visas grupas apstāšanās jānosaka pilnīgākā GTID/sertificēto tranzakciju kopa saskaņā ar [Restarting a Group](https://dev.mysql.com/doc/refman/8.4/en/group-replication-restarting-group.html). Sākotnējais bootstrap nav restartēšanas procedūra. Eksperimentu laikā konteinerus un Docker neapturēt.

## 3. IntelliJ IDEA Ultimate - savienojumi

Database > Data Source > MySQL (MySQL Connector/J, nepieciešamības gadījumā Download missing driver files). SQL dialect: MySQL. Trīs atsevišķi Data Source, nevis divas cilnes ar vienu fizisku sesiju. Data Source > Advanced: `sslMode=REQUIRED`, `connectTimeout=10000`, `autoReconnect=false`, `socketTimeout=0` (servera gaidīšanas robežas iestatītas SQL). Ja cilnē SSH/SSL ir SSL iestatījums, saskaņot ar `REQUIRED`; neieslēgt CA/hosta verifikāciju pašparakstītajam laboratorijas sertifikātam. Neieslēgt failover/load balancing vai automātisku atkārtotu savienošanos.

| Data Source / konsole | Host | Port | Database | User |
|---|---|---:|---|---|
| PD3_A1 / A1 | 127.0.0.1 | 33061 | pd3 | pd3_lab |
| PD3_B1 / B1 | 127.0.0.1 | 33061 | pd3 | pd3_lab |
| PD3_B2 / B2 | 127.0.0.1 | 33062 | pd3 | pd3_lab |

Visiem parole `PD3_LAB_PASSWORD` no `.env`, nevis root/recovery parole. Node3 aktīvs SQL ports 33063, bet eksperimentos nav nepieciešama trešā darba sesija. Test Connection katram Data Source. Atver atsevišķu Query Console katram. **Tx:Manual** katrā, atspējot Single session mode, ja tas saista citas konsoles ar to pašu sesiju; katra eksperimenta failu izpildīt konkrētajā konsolē (piem., atvērt failu un piesaistīt konkrētajai konsolei/sesijai vai iekopēt blokus konsolē). Nedrīkst izmantot Run SQL Script visam A/B failam, jo tas izpildīs darbības nepareizā secībā. Izolāciju iestata SQL, nevis maina IDE izolācijas izvēlni eksperimenta vidū. Neizmanto tabulu datu redaktora Submit/Commit, auto-commit pārslēgšanu, DDL, reconnect, rollback vai commit ārpus norādītā soļa.

Jaunā konsolē pirms pirmā bloka jābūt bez aktīvas tranzakcijas. `@@session.autocommit` pēc iestatījumu bloka jābūt 0; A/B `connection_id` node1 jāatšķiras. E4 jāsakrīt grupas konfigurācijai, bet A1 un B2 `server_uuid` jāatšķiras. Savienojumu numuri dažādos serveros drīkst sakrist. Ja nepareizs līmenis, autocommit, UUID vai mainījusies sesija, apstājas pirms tālākām darbībām; neizdara secinājumus no nepilnīga eksperimenta.

Pirms E1 izpilda `04_group.sql` konsolē A1. Jābūt trim rindām ar ONLINE, PRIMARY, trim atšķirīgiem `member_id`, vienādu versiju un XCom. Saglabā grupas ekrānattēlu. `rollback;` A1 pēc metadatu lasīšanas (lai nākamais iestatījums noteikti būtu ārpus iepriekšējās tranzakcijas). Pārbaudīt vienreiz saglabātās `config_nodeN.tsv` vērtības: grupas UUID vienāds, server UUID/ID atšķirīgi, bootstrap OFF, single_primary OFF, enforce_update_everywhere_checks ON, read_only un super_read_only OFF, GTID ON, ROW, log_replica_updates ON. Faktisko `version` lietot atskaitē.

## 4. Dati un eksperimenti

Tabula `pd3.krajumi`: `id` - primārā atslēga, `grupa` - atlases kategorija, `daudzums` - krājuma daudzums, vesels nenegatīvs skaitlis. Sākuma rindas: (1,1,100), (2,1,200), (3,2,300). B atjaunina id=1 līdz 150 un ievieto (4,1,400) vienā tranzakcijā; A atlasa tikai `grupa=1` ar `order by id`. E4 A papildus atjaunina id=3 līdz 350 (ārpus predikāta). Nav ārējo atslēgu un sekundāro indeksu. Nav nepieciešams liels datu apjoms vai ER diagramma.

### E1-E3 - divas sesijas vienā mezglā

| Eksperiments | A fails (A1) | B fails (B1) | A izolācija | B izolācija |
|---|---|---|---|---|
| E1 | e1_a.sql | e1_b.sql | RU | RC |
| E2 | e2_a.sql | e2_b.sql | RC | RC |
| E3 | e3_a.sql | e3_b.sql | RR | RC |

Pirms E2 un E3 (un vēlāk E4) izpilda visu `05_reset.sql` tikai A1 pēc abu sesiju sekmīga commit/rollback. Tas atjauno id=1 un id=3 vērtības un dzēš tikai eksperimenta rindu id=4. `AFTER` jāiestata pirms reset tranzakcijas; turpināt tikai pēc sekmīga commit. Pirms E1 reset nav vajadzīgs. Sākuma R0 lasījums katrā eksperimentā ir arī vienādo sākuma datu pierādījums.

Katram E1-E3 izpildīt atzīmētos blokus tieši šādā secībā. Atlasīt bloku (nevis visu failu) un Ctrl+Enter, izpildot atlasītos priekšrakstus secīgi. Ja IDE jautā, izvēlēties atlasīto priekšrakstu izpildi. Pēc katra bloka sagaidīt pabeigšanu, pirms pārslēgties uz otru konsoli. Blokos ar SELECT un tam sekojošu commit izpildīt priekšrakstus secīgi pa vienam: saglabāt SELECT rezultātu pirms commit un tad obligāti pabeigt bloku ar commit.

| Solis | Konsole | Darbība |
|---:|---|---|
| 1 | A1 | Iestatījumi un sesijas rezultāts |
| 2 | B1 | Iestatījumi un sesijas rezultāts |
| 3 | A1 | start transaction; R0 sākuma lasījums |
| 4 | B1 | start transaction; update un insert, **bez commit** |
| 5 | A1 | R1, kamēr B nav apstiprināta |
| 6 | B1 | commit; sagaidīt sekmīgu atgriešanos |
| 7 | A1 | R2, A vēl tajā pašā tranzakcijā |
| 8 | A1 | commit |
| 9 | A1 | start transaction; R3; commit |

A `EVENTUAL`, B `AFTER` visos trijos eksperimentos; mainās tikai A izolācijas līmenis. B `AFTER` nodrošina replicētu sākuma stāvokli nākamajām darbībām, bet lokālās A lasīšanas semantiku nosaka InnoDB. Parastais SELECT nav `for update` vai `for share`. A `RR` R0 nosaka snapshot, līdz A commit. R3 nav anomālija, jo sākas cita tranzakcija.

### E4 - divi aktīvi mezgli

Pēc E3 pabeigšanas atjaunot sākuma datus ar `05_reset.sql` A1. `e4_a.sql` izpilda A1, `e4_b.sql` - B2 (nevis B1). Abi RC un AFTER pirms sākuma. Secība:

| Solis | Konsole | Darbība |
|---:|---|---|
| 1 | A1 | A iestatījumi un identitāte |
| 2 | B2 | B iestatījumi un identitāte |
| 3 | A1 | start transaction; R0 |
| 4 | B2 | start transaction; update id=1, insert id=4; bez commit |
| 5 | A1 | update id=3 (B vēl atvērta) |
| 6 | B2 | select id=3 - vai A izmaiņa pirms commit ir redzama? |
| 7 | A1 | R1, B vēl bez commit |
| 8 | B2 | commit; sagaidīt sekmīgu atgriešanos |
| 9 | A1 | R2 (A vēl atvērta) |
| 10 | A1 | commit; sagaidīt sekmīgu atgriešanos |
| 11 | A1 | start transaction; R3; commit |
| 12 | A1 | Gala dati par id 1-4 jaunā tranzakcijā; commit |
| 13 | B2 | Gala dati par id 1-4 jaunā tranzakcijā; commit |

`AFTER` ir replikācijas sinhronizācijas garantija, nevis SQL izolācijas līmenis. B izmaiņas sāk izplatīties grupā commit fāzē. B commit gaida, līdz izmaiņas ir pielietotas uz pārējiem dalībniekiem. A tajā brīdī jau ir atvērta, bet bloķē tikai id=3; B raksta id=1/4, nav konfliktējošas PK rakstīšanas, un A parastais RC SELECT nebloķē šīs rindas. Tāpēc B commit var pabeigties pirms A commit. A R2 kā jauns RC priekšraksts pēc B sekmīga commit var lasīt B apstiprināto versiju. Pēc A commit abi gala lasījumi ietver A un B rakstīšanas. AFTER ietekmē arī citas sesijas, kas sāk tranzakciju commit pielietošanas laikā; šajā grafikā nākamais lasījums sākas tikai pēc sekmīga commit. Nav pieņēmuma par vienu globālu RR snapshot vai globālām InnoDB slēdzenēm. Neizmantot `sleep` replikācijas redzamības pierādīšanai.

Pēc E4 vēlreiz izpildīt `04_group.sql` A1, fiksēt faktisko grupas stāvokli un `rollback;`. Tas pierāda, ka E4 beigās grupa nav zaudējusi dalībnieku.

### Paredzamie rezultāti (NAV mērījumi)

Rindu pieraksts zemāk ir `(id, grupa, daudzums)`. P = (1,1,100), (2,1,200). Q = (1,1,150), (2,1,200), (4,1,400).

| Eksperiments | R0 | R1 pirms B commit | R2 pēc B commit, pirms A commit | R3 jaunā tranzakcijā |
|---|---|---|---|---|
| E1 RU | P | Q | Q | Q |
| E2 RC | P | P | Q | Q |
| E3 RR | P | P | P | Q |
| E4 RC | P | P | Q | Q |

Dirty read: R1 satur B vēl neapstiprinātās izmaiņas. Non-repeatable read: R0 un R2 atšķiras esošās rindas id=1 vērtība. Phantom read: R0 un R2 atšķiras atgriezto PK kopa (id=4 parādās). RU gadījumā R1 neapstiprinātā jaunā rinda ir arī netīrs lasījums; klasiskā fantoma pārbaude balstās uz R0/R2. E4 6. solī B sagaida (3,2,300); 12. un 13. solī sagaida Q un (3,2,350), sakārtotus pēc id. Ja faktiskie rezultāti atšķiras, saglabāt tos, neveikt pielāgojumus, lai tie sakristu ar prognozi.

### Kļūdas un gaidīšana

Iestatīti `innodb_lock_wait_timeout=15` s, `lock_wait_timeout=30` s, `wait_timeout=600` s (arī GR sinhronizācijas gaidīšanai). Nenoturēt konsoli dīkstāvē ilgāk par 10 minūtēm. JDBC savienojuma laika limits 10 s; socket timeout 0, lai nepārrautu commit ar nezināmu iznākumu. Negaidīta bloķēšanās, sertifikācijas konflikts, servera kļūda vai atvienošana: apturēt secību, saglabāt soļa numuru un kļūdas kodu/tekstu (ekrānattēlu, ja kļūda ir eksperimenta rezultāts). Ja komanda vēl darbojas, neizpildīt nākamos soļus un sagaidīt tās kļūdu/atgriešanos. Ja savienojumi pieejami un nav aktīvas gaidīšanas komandas, abās attiecīgajās konsolēs `rollback;` (lock timeout var atcelt tikai vienu priekšrakstu). Ja commit atgriezās ar kļūdu vai savienojums pārtrūka, nedrīkst pieņemt, ka nekas nav fiksēts; jānoskaidro faktiskais stāvoklis pirms reset. Neatkārtot sekmīgu instalēšanu, DDL, atsevišķus update/insert vai commit pēc kļūdas. Tikai pēc stāvokļa noskaidrošanas un abu tranzakciju pabeigšanas var atjaunot datus un atkārtot konkrēto eksperimentu. Nav paredzēta mākslīga konflikta vai avārijas izraisīšana.

## 5. Rezultāti un attēli (pirms nākamā soļa)

Saglabāt rezultātus pirms atkārtotas vaicājuma izpildes (neizmantot Refresh, jo tas var izpildīt citu lasījumu). IntelliJ rezultātu režģī Export Data / CSV ar kolonnu virsrakstiem un visām rindām. E1-E4 katram saglabāt R0, R1, R2, R3 attiecīgi `results/eN_r0.csv`, `eN_r1.csv`, `eN_r2.csv`, `eN_r3.csv`. E4 papildus `results/e4_b_id3.csv` (6. solis), `results/e4_final_a.csv` (12), `results/e4_final_b.csv` (13). Aizpildīt `results/novērojumi.md` ar DML ietekmēto rindu skaitu, commit sekmēm un atkāpēm; nefabricēt rezultātus. Pēc instalēšanas saglabāt automātiski iegūtos `manifest.json` un `config_node1.tsv`-`config_node3.tsv`.

| Attēls mapē images/ | Kad un kas redzams |
|---|---|
| `01_docker.png` | Pēc instalēšanas, Docker Desktop Compose pd3 (trīs mysql-pd3 konteineri, porti, stāvoklis) vai PowerShell `docker compose ps` |
| `02_group.png` | Pirms E1, `04_group.sql`: member_host, member_id, state, role, version, stack, visi 3 mezgli |
| `eN_sessions.png` (N=1-4) | Pēc 1.-2. soļa: abu konsolu rezultāti, mezgls, server_uuid, connection_id, izolacija, gr_consistency, autocommit; ja neietilpst vienā attēlā, `eN_session_a.png` un `eN_session_b.png` |
| `e1_r0.png` | E1 3. solis: sākotnējais SELECT un divas rindas pirms B izmaiņām |
| `eN_r1.png` | E1-E3 5. solis, E4 7. solis: SELECT un rezultāts, B vēl nav izpildījusi commit |
| `eN_r2.png` | E1-E3 7. solis, E4 9. solis: tas pats SELECT un rezultāts pēc B commit, A vēl bez commit |
| `e4_final.png` | Pēc 12.-13. soļa: A1 un B2 gala rezultāti, redzami konsolu nosaukumi un visas 4 rindas; ja nepieciešams divi faili `e4_final_a.png`, `e4_final_b.png` |
| `03_group_after.png` | Pēc E4, `04_group.sql`: trīs ONLINE PRIMARY |
| `eN_error.png` (tikai ja bija kļūda) | Faktiskais kļūdas kods/teksts un izpildītais solis |

Vēlams izmantot In-Editor Results un sadalīt konsoles blakus (`Split Right`), lai abu sesiju konteksti būtu redzami. Ja režģis rāda tikai vienas konsoles datus, uzņemt divus attēlus, pirms rezultāts tiek aizvietots. Nav jāfotografē katrs DDL, reset, pārējie R0/R3 vai parole; tiem pietiek ar norādīto CSV un protokolu. Nelietot citu darbu attēlus. Pēc visu četru eksperimentu pabeigšanas nosūtīt `images/` un `results/` vienā ZIP bez `.env` un bez datu sējumiem. Ja kļūda traucē turpināt, nosūtīt nepilnu paketi ar kļūdu, nevis pabeigt ar izdomātiem datiem.

## 6. Avoti

- Kursa aktuālais 2026. gada uzdevums un lekcijas par tranzakcijām, sesijām, izolāciju, bloķēšanu, ACID, paralēlām instancēm un replikāciju. Kļimecas un Lasmanes 2023. gada piemēri izmantoti tikai metodikas un noformējuma salīdzināšanai.
- [Docker Official Image: MySQL](https://hub.docker.com/_/mysql/tags?name=8.4), [linux/amd64 manifests](https://hub.docker.com/layers/amd64/mysql/8.4.13.1/images/sha256-d749cff259216c79bc22f77d1f1cbbe8a4673cfa22d9ad810fa4119b03e183e1).
- [MySQL 8.4: Group Replication Requirements](https://dev.mysql.com/doc/refman/8.4/en/group-replication-requirements.html), [Configuring an Instance](https://dev.mysql.com/doc/refman/8.4/en/group-replication-configuring-instances.html), [User Credentials](https://dev.mysql.com/doc/refman/8.4/en/group-replication-user-credentials.html), [Bootstrap](https://dev.mysql.com/doc/refman/8.4/en/group-replication-bootstrap.html), [Start Group Replication](https://dev.mysql.com/doc/refman/8.4/en/start-group-replication.html).
- [Group Replication System Variables](https://dev.mysql.com/doc/refman/8.4/en/group-replication-system-variables.html), [Limitations](https://dev.mysql.com/doc/refman/8.4/en/group-replication-limitations.html), [Summary](https://dev.mysql.com/doc/refman/8.4/en/group-replication-summary.html), [Consistency Guarantees](https://dev.mysql.com/doc/refman/8.4/en/group-replication-configuring-consistency-guarantees.html), [GTID Functions](https://dev.mysql.com/doc/refman/8.4/en/gtid-functions.html).
- [InnoDB Transaction Isolation Levels](https://dev.mysql.com/doc/refman/8.4/en/innodb-transaction-isolation-levels.html), [START TRANSACTION, COMMIT, ROLLBACK](https://dev.mysql.com/doc/refman/8.4/en/commit.html), [SET TRANSACTION](https://dev.mysql.com/doc/refman/8.4/en/set-transaction.html).
- [IntelliJ IDEA Data Sources and Drivers](https://www.jetbrains.com/help/idea/data-sources-and-drivers-dialog.html), [Configure connection](https://www.jetbrains.com/help/idea/configuring-database-connections.html).
