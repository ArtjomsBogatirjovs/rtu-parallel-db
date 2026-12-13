# 2. praktiskais darbs. Partīciju jeb nodalījumu izmantošana

Statuss: pamatdarbs pabeigts 13.12.2026.; atskaite `ArtjomsBogatirjovs171RDB112_2pd.docx`, pašvērtējums 9/10. Papilduzdevums nav izpildīts.

## 1. Darba vide

Oracle AI Database 26ai Free, versija 23.26.3.0.0 (PD1 izmantotā versija). Attēls: `container-registry.oracle.com/database/free:23.26.3.0-amd64`. PD2 ir savs konteiners `oracle-pd2`, savs datu sējums `oracle-pd2-data`, ports 1522 un shēma `PD2`. PD1 konteineru, sējumu un shēmu nemaina. Oracle Free izdevumā ir pieejama Oracle Partitioning funkcionalitāte.

**PowerShell**, atrodoties repozitorija mapē `pd2/`:

```powershell
Copy-Item .env.example .env
```

Lokālajā `.env` failā aizstājiet `CHANGE_ME` ar izvēlēto administratora paroli. Tad:

```powershell
docker compose up -d
docker compose logs -f oracle
```

Kad parādās paziņojums `DATABASE IS READY TO USE!`, apturiet žurnāla skatīšanu ar Ctrl+C (konteiners turpina darboties). Tālāk visas komandas izpilda IntelliJ IDEA Ultimate Oracle SQL konsolē. Nav jāpieslēdzas CDB saknei `FREE`.

| Savienojums | Host | Ports | Service name | User | Role |
|---|---|---:|---|---|---|
| `PD2_SYS_PDB` | 127.0.0.1 | 1522 | FREEPDB1 | sys | SYSDBA |
| `PD2` | 127.0.0.1 | 1522 | FREEPDB1 | pd2 | Default |

Pirmajam savienojumam izmanto `.env` paroli; otro savienojumu izveido pēc 01. skripta ar tajā lokāli norādīto PD2 paroli. JDBC URL: `jdbc:oracle:thin:@//127.0.0.1:1522/FREEPDB1`.

Abās konsolēs izmanto Oracle dialektu un `Tx:Manual`. Skriptos ir paredzēti nepieciešamie `commit`; DDL veic netiešu apstiprināšanu. Neveido `plan_table` — Oracle nodrošina sesijas privātu plānu tabulu.

## 2. Izpildes secība un saglabājamie rezultāti

Turpmākā izpildes secība paredzēta atkārtošanai jaunā, tukšā PD2 datu bāzē. Pabeigtajā vidē skripti nav jāpalaiž atkārtoti. Katru skriptu izpilda vienreiz un norādītajā secībā. Kļūdas gadījumā apstājas un saglabā kļūdas tekstu; nepalaiž nākamo skriptu. Izmanto atbilstošo vaicājumu konsoli (nevis jaunu sesiju katram priekšrakstam). Failu saturu var pārkopēt uz konsoli, iezīmēt sagatavošanas komandas un izpildīt ar Execute (Ctrl+Enter, izpildīt visus iezīmētos priekšrakstus). PL/SQL bloku izpilda kā vienu priekšrakstu; `/` ir skripta atdalītājs, nevis patstāvīga SQL komanda. Pēc sagatavošanas katru rezultātu `select` izpilda atsevišķi tajā pašā konsolē.

| Secība / fails | Savienojums | Darbība un saglabājamais rezultāts (`results/`) |
|---|---|---|
| `01_tabultelpas.sql` | PD2_SYS_PDB | Tikai konsolē aizstāt `CHANGE_ME_PD2_PASSWORD` ar savu PD2 paroli. Izpildīt DDL, pēc tam pēdējo `select`. Eksportēt `01_tabultelpas.csv` (3 rindas). |
| `02_sakotnejas_tabulas.sql` | PD2 | Izveidot un aizpildīt abas sākotnējās tabulas; rezultātu eksportēt nav nepieciešams. |
| `03_particijas.sql` | PD2 | Izveidot četras sadalītās tabulas, pārkopēt datus, apkopot statistiku. Eksportēt abus rezultātu režģus: `02_tabulas.csv` (6 rindas) un `03_nodalijumi.csv` (16 rindas). |
| `04_vaicajumi_pirms.sql` | PD2 | Izpildīt abus `alter session` un visus 11 `explain plan`, pēc tam abus rezultātu vaicājumus. Eksportēt `04_cost_pirms.csv` (11 rindas) un `05_plani_pirms.csv` (visas plāna rindas). |
| `05_indeksi.sql` | PD2 | Izveidot papildu indeksus un apkopot to statistiku. Eksportēt pēdējo rezultātu `06_indeksi.csv`. |
| `06_vaicajumi_pec.sql` | PD2 | Atkārtot tieši tos pašus 11 vaicājumu variantus. Eksportēt `07_cost_pec.csv` un `08_plani_pec.csv`. |
| `07_nodalijumu_apjoms.sql` | PD2 | Izveidot četras _small kopijas ar 64 KB sākotnējo ekstentu, apkopot statistiku un atkārtot salīdzinājumu. Eksportēt `09_ekstenti.csv` (34 rindas), `10_cost_mazs.csv` (11 rindas), `11_plani_mazs.csv` (67 rindas). |

**Svarīgi:** `explain plan` un abi rezultātu vaicājumi jāizpilda vienā un tajā pašā PD2 konsoles sesijā; nepārslēgt savienojumu un neizmantot atsevišķu Explain Plan pogu. Pirms 05. skripta saglabāt 04. skripta abus rezultātus. `b_` apzīmē noklusētā ekstenta variantu pirms papildu indeksiem, `a_` — pēc tiem, `s_` — 64 KB variantu un heap kontroli bez papildu indeksu izmantošanas. Ja skripts izpildīts daļēji, neatkārtot jau sekmīgi izpildītos DDL vai `explain plan` priekšrakstus.

Katrā rezultātu režģī izmantot Export Data (CSV, UTF-8, kolonnu virsraksti, visas rindas, pilns teksta saturs). Vienpadsmit sakārtotie CSV faili ir pietiekami atskaites pabeigšanai, jo tajos ir faktiskie agregāti, COST, plānu operācijas un predikāti. Ekrānattēli nav jāveido katrai komandai. Ja plānu režģa eksports nav pieejams, saglabāt to kā pilnu tabulētu tekstu; ja izvēlas attēlus, `images/` mapē saglabāt tikai analizējamos plānus ar salasāmiem `statement_id`, COST, PSTART/PSTOP un operācijām. Paroles attēlos neiekļaut. Mapē `results/` ir pabeigtā darba rezultāti.

## 3. Eksperimentu loģika

Divās atšķirīgās tabultelpās ir sākotnējās tabulas: `pasutijumi` (100 000 sintētisku rindu, PD2_TS1) un `klienti` (1 000, PD2_TS2). Dati tiek ģenerēti tikai vienu reizi ar PL/SQL un `dbms_random`; visām sadalītajām tabulām izmanto sākotnējo datu kopijas. Primārās un ārējās atslēgas tiek saglabātas. Klientu un pasūtījumu saite ir 1:N.

| Tabula | Sadalīšana | Atslēga vai saite |
|---|---|---|
| `pasutijumi_range` | range, 4 nodalījumi | `klienta_id`, robežas 251, 501, 751, MAXVALUE |
| `pasutijumi_hash` | hash, 4 nodalījumi | `klienta_id` |
| `klienti_range` | range, 4 nodalījumi | `reg_datums`, 2024. gada ceturkšņi |
| `pasutijumi_ref` | reference, 4 nodalījumi | `fk_pasutijumi_ref` uz `klienti_range(id)` |

Četri nodalījumi izvietoti trīs jaunajās tabultelpās (ceturtajam atkārtoti izmanto PD2_TS1). Četri, nevis trīs nodalījumi hash tabulā izvēlēti kā divnieka pakāpe. Reference tabula manto vecāktabulas sadalījumu. Parastajām un sadalītajām tabulām ir identiskas kolonnas, PK/FK un dati; PK indeksus neizslēdz. Pēc kopēšanas apkopota tabulu, nodalījumu un PK indeksu statistika ar `estimate_percent => 100`, `for all columns size 1`, `granularity => 'ALL'`. Pēc papildu indeksu izveides apkopo tikai jauno indeksu statistiku; datus un tabulu statistiku nemaina.

| Vaicājums | Nosacījums | Salīdzināmie varianti un mērķis |
|---|---|---|
| Q1 | `klienta_id >= 251 and klienta_id < 501` | heap/range/hash — range atzarošana vienam nodalījumam; hash diapazons neļauj tieši atlasīt vienu nodalījumu. |
| Q2 | `klienta_id = 321` | heap/hash — hash atzarošana ar vienādības predikātu. |
| Q3 | Pasūtījums `2025-05-15`, savienojums ar klientu | heap/range/hash/ref — neatkarīgs filtrs, kurš nav tabulu sadalīšanas atslēga. |
| Q4 | Klients reģistrēts 2024. gada 2. ceturksnī, savienojums ar pasūtījumiem | heap/ref — vecāktabulas un atsauces tabulas atzarošanas iespēja. |

Ar nodalījumu atzarošanu iegūta mazāka lasāmo nodalījumu kopa Q1 range, Q2 hash un Q4 reference variantā. Q3 filtra kolonna nav sadalīšanas atslēga nevienai salīdzināmajai tabulai. Q4 priekšrocība ir atkarīga no optimizatora izvēlētās savienojuma metodes; to pārbauda pēc plāna, nevis pieņem kā faktu.

Papildu indeksi pasūtījumu tabulām: vienas un tās pašas indeksētās kolonnas `(klienta_id, summa)` parastajā tabulā (parasts B-koka indekss), sadalītajās tabulās (lokālie indeksi); `(pasut_datums, klienta_id, summa)` visās četrās tabulās (globālie range indeksi ar 4 neatkarīgiem datuma nodalījumiem). Klientu tabulām — `(reg_datums, id, atlaide)` (parasts/lokāls). Šīs kolonnas ļauj izgūt arī agregātam vajadzīgos datus no indeksa, ja optimizators to izvēlas. Lokāls indekss uz nesadalītas tabulas nav iespējams; uz tās tiek izveidots parasts un globāli sadalīts indekss. PK indeksi saglabājas globāli nesadalīti sadalītajās tabulās.

`COST` ir optimizatora izmaksu novērtējums no katra atsevišķā `explain plan` saknes (`id = 0`), nevis izpildes ilgums. Faktiskos rezultātus apkopo ar `union all` vienā eksportējamā režģī; plāni attiecas uz atsevišķajiem vaicājumiem, nevis uz šo apvienoto rezultātu režģi. `row_count` un `total` vienam Q ir jāsakrīt visiem tā variantiem un trim salīdzinājuma grupām. Q1–Q2 `total` ir pasūtījumu summa; Q3–Q4 — summa pēc klienta atlaides. s_ grupā ar no_index izslēdz tikai nosauktos papildu indeksus, saglabājot PK indeksus. Datus atkārtoti neģenerē, izpildes laiku nemēra. Plānos analizē `operation`, `options`, `object_name`, `pstart/pstop` un predikātus; konkrēto operāciju un COST interpretācija ir atskaitē.

Noklusētā varianta nodalījumu pirmais ekstents ir 8 MB (8192 KB); _small tabulās — 64 KB. USER_EXTENTS apstiprina piešķirtās vietas atšķirību. Q1 range un Q2 hash COST ar 64 KB ekstentu = 27 pret heap = 103. Q4 reference COST = 109 pret heap = 106; plāns atlasa otro nodalījumu, taču bērntabulas CARDINALITY aplēse saglabājas 100000.

## 4. Atskaites un rezultātu faili

`ArtjomsBogatirjovs171RDB112_2pd.docx` ietver darba uzdevumu, tabulu un indeksu definīcijas, faktiskos metadatus, visu trīs salīdzinājuma grupu COST un agregātus, 33 pilnus EXPLAIN PLAN plānus ar visām 217 atšķirīgajām operāciju rindām, predikātiem un komentāriem, vaicājumu komandas, datu ievades programmu, secinājumus un pašvērtējumu. Atskaiti var lasīt neatkarīgi no pārējiem failiem.

`results/` satur vienpadsmit sakārtotus CSV, četrus oriģinālos eksportus un to izcelsmes aprakstu. `images/` satur autora oriģinālos SQL konsoles ekrānattēlus un IntelliJ IDEA tabulu saišu diagrammu; atskaitē izmantoti tikai šo attēlu fragmenti. Paroles nav iekļautas.

## 5. Avoti

Kursa prasības: `00_KURSA_PRASIBAS.md`, 7. sadaļa un 4.–5. sadaļa. Lekcijas: `0_l_particijas_pamats_2025_jauns.docx`, `lekcija_1_diapazona_sadalitas_particijas_2025.docx`, `lekcija_3_hash_particijas_2025.docx`, `lekcija_5_atsauces_sadalisanas_particijas_2025.docx`, `30_informacija-par-sadalitajam-tabulam-un-indeksiem.docx`, `all_part_tables.docx`, `all_tab_partitions.docx`, `tabultelpas_2023.docx`, `user_tablespaces.docx`, `dba_data_files.docx`, `plan_table.docx`, `2_indeksu_izmantosana_meklesana_2026-1.docx`.

Oracle AI Database 26ai dokumentācija (pārbaudīta 13.12.2026.):

- [Licensing Information, 1-14. tabula](https://docs.oracle.com/en/database/oracle/oracle-database/26/dblic/Licensing-Information.html) — Partitioning pieejamība Free izdevumā.
- [CREATE TABLESPACE](https://docs.oracle.com/en/database/oracle/oracle-database/26/sqlrf/CREATE-TABLESPACE.html), [Using Oracle Managed Files](https://docs.oracle.com/en/database/oracle/oracle-database/26/admin/using-oracle-managed-files.html) — tabultelpas un OMF.
- [CREATE TABLE](https://docs.oracle.com/en/database/oracle/oracle-database/26/sqlrf/CREATE-TABLE.html) — range/hash/reference, PK/FK prasības.
- [CREATE INDEX](https://docs.oracle.com/en/database/oracle/oracle-database/26/sqlrf/CREATE-INDEX.html), [Partitioning for Availability, Manageability, and Performance](https://docs.oracle.com/en/database/oracle/oracle-database/26/vldbg/partition-availability.html) — atzarošana, lokālie/globālie indeksi.
- [DBMS_RANDOM](https://docs.oracle.com/en/database/oracle/oracle-database/26/arpls/DBMS_RANDOM.html), [DBMS_STATS](https://docs.oracle.com/en/database/oracle/oracle-database/26/arpls/DBMS_STATS.html) — datu ģenerēšana un statistika.
- [PLAN_TABLE Reference](https://docs.oracle.com/en/database/oracle/oracle-database/26/tgsql/optimizer-ref.html), [Explaining and Displaying Execution Plans](https://docs.oracle.com/en/database/oracle/oracle-database/26/tgsql/generating-and-displaying-execution-plans.html) — COST un plāna darbības.
- [Oracle Database Single Instance Container Images](https://github.com/oracle/docker-images/blob/main/OracleDatabase/SingleInstance/README.md) — konteinera konfigurācijas parametri.

- [Managing Space for Schema Objects](https://docs.oracle.com/en/database/oracle/oracle-database/26/admin/managing-space-for-schema-objects.html) — sākotnējā ekstenta lielums.
- [Comments — NO_INDEX Hint](https://docs.oracle.com/en/database/oracle/oracle-database/26/sqlrf/Comments.html) — noteiktu indeksu izslēgšana.
