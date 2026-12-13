# 2. praktiskais darbs - Partīciju jeb nodalījumu izmantošana

**Statuss:** izpildīts.

[Atskaite Word formātā](ArtjomsBogatirjovs171RDB112_2pd.docx) satur metodiku, SQL, faktiskos metadatus, vaicājumu rezultātus, izpildes plānus un analīzi. SQL faili - `scripts/`, rezultāti - `results/`, ekrānattēli un diagrammas - `images/`. Datu izcelsme aprakstīta [AVOTI.md](results/AVOTI.md).

## Datu bāzes vide

Oracle AI Database 26ai Free 23.26.3.0.0; attēls `container-registry.oracle.com/database/free:23.26.3.0-amd64`. Konteiners `oracle-pd2`, datu sējums `oracle-pd2-data`, adrese `127.0.0.1:1522`. Darba shēma - `PD2`, PDB - `FREEPDB1`.

| Savienojums | Lietotājs | Service | Autentifikācija |
|---|---|---|---|
| `PD2_SYS_PDB` | `SYS` | `FREEPDB1` | SYSDBA |
| `PD2` | `PD2` | `FREEPDB1` | User & Password |

SQL klients - IntelliJ IDEA Ultimate, Oracle dialekts. JDBC URL: `jdbc:oracle:thin:@//127.0.0.1:1522/FREEPDB1`.

## Konteinera palaišana

Komandas paredzētas mapei `pd2/`. Jaunai videi nepieciešams lokāls `.env` pēc `.env.example` ar administratora paroli `ORACLE_PWD`.

Jauna konteinera izveide:

```sh
docker compose up -d
```

Esoša konteinera palaišana:

```sh
docker compose start
```

Tabultelpu, darba lietotāja un tiesību definīcija ir `scripts/01_tabultelpas.sql`; `CHANGE_ME_PD2_PASSWORD` ir lokālās darba lietotāja paroles vietturis. Sagatavotajā vidē objekti un dati jau pastāv. Datu sējums un lokālās paroles tiek saglabāti ārpus repozitorija.
